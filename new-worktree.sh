#!/bin/sh
# Prompts for a branch and creates a Herdr worktree next to `.bare`:
#
#   myrepo/
#     .bare/        bare clone
#     .git          "gitdir: ./.bare"
#     main/         existing worktree
#     <branch>/     created here
#
# The worktree is created from the repo's container workspace (myrepo/), so
# Herdr groups it with that workspace like a built-in worktree.
set -eu

herdr="${HERDR_BIN_PATH:-herdr}"

fail() {
  printf '\n%s\n\nPress Enter to close.' "$1"
  read -r _ || true
  exit 1
}

command -v jq >/dev/null 2>&1 || fail "bare-worktrees needs jq on PATH."

ctx="${BARE_WORKTREES_CONTEXT:-${HERDR_PLUGIN_CONTEXT_JSON:-}}"
[ -n "$ctx" ] || fail "No Herdr context available."

ws_id=$(printf '%s' "$ctx" | jq -r '.workspace_id // empty')
cwd=$(printf '%s' "$ctx" | jq -r '.workspace_cwd // .focused_pane_cwd // empty')
[ -n "$ws_id" ] && [ -n "$cwd" ] || fail "No workspace in context."

common=$(git -C "$cwd" rev-parse --path-format=absolute --git-common-dir 2>/dev/null) \
  || fail "Not a Git repository: $cwd"
case "$common" in
  */.bare) container=${common%/.bare} ;;
  *) fail "Not a .bare layout (git common dir: $common)." ;;
esac

# Herdr only creates worktrees from the repo's own (non-linked) workspace.
# When invoked from a linked checkout, use its group's parent workspace.
gitdir=$(git -C "$cwd" rev-parse --path-format=absolute --git-dir)
if [ "$gitdir" != "$common" ]; then
  repo_key=$(printf '%s' "$ctx" | jq -r '.worktree.repo_key // empty')
  [ -n "$repo_key" ] || fail "Open a workspace for $container first."
  ws_id=$("$herdr" workspace list | jq -r --arg key "$repo_key" '
    .result.workspaces[]
    | select(.worktree.repo_key == $key and .worktree.is_linked_worktree == false)
    | .workspace_id' | head -n 1)
  [ -n "$ws_id" ] || fail "Open a workspace for $container first."
fi

printf 'New worktree in %s/\n\nBranch: ' "$container"
read -r branch || exit 0
branch=$(printf '%s' "$branch" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
[ -n "$branch" ] || exit 0

# feature/foo -> feature-foo, so every checkout is a direct child of the container.
slug=$(printf '%s' "$branch" | tr '/' '-')
path="$container/$slug"
[ ! -e "$path" ] || fail "$path already exists."

printf 'Creating %s ...\n' "$path"
if ! out=$("$herdr" worktree create --workspace "$ws_id" --branch "$branch" \
  --path "$path" --focus 2>&1); then
  msg=$(printf '%s' "$out" | jq -r '.error.message // empty' 2>/dev/null || true)
  fail "Create failed: ${msg:-$out}"
fi
