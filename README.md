# herdr-bare-worktrees

A [Herdr](https://github.com/herdrdev/herdr) plugin that creates worktrees
next to `.bare` for repositories in the bare-repo layout, instead of under
`~/.herdr/worktrees`:

```text
myrepo/
  .bare/          bare clone
  .git            file containing "gitdir: ./.bare"
  main/           worktree
  feature-x/      <- new worktrees are created here
```

New worktrees are created with `herdr worktree create`, so they are normal Herdr
worktrees: grouped with the repo workspace, removable with the built-in remove
action, and announced with the `worktree.created` event.

## Requirements

- Herdr 0.8.2 or newer
- Linux or macOS
- `git` 2.31 or newer and `jq` on `PATH`

## Install

```bash
herdr plugin install JanKaul/herdr-bare-worktrees
```

Or, from a local checkout:

```bash
herdr plugin link /path/to/herdr-bare-worktrees
```

Bind the action in `~/.config/herdr/config.toml`, for example in place of the
built-in "new worktree" key:

```toml
[keys]
new_worktree = ""

[[keys.command]]
key = "prefix+shift+g"
type = "plugin_action"
command = "bare-worktrees.new"
description = "new worktree (bare layout)"
```

## Usage

Open a Herdr workspace on the repo container (`myrepo/`). Trigger the action
from that workspace or from any of its worktree workspaces, type a branch
name, and press Enter.

- If the branch is already checked out in a worktree, that worktree is opened
  (or focused, when it is already open) instead of creating a new one.
- An existing local branch without a worktree is checked out; otherwise the
  branch is created from the container's `HEAD`.
- Slashes in branch names become dashes in the directory name
  (`feature/foo` -> `myrepo/feature-foo`).
- The new worktree is grouped with the container workspace and focused.

The action refuses to run outside a `.bare` layout, asks you to open the
container workspace first when it cannot find one, and refuses when the target
folder exists without the branch checked out.

## License

MIT
