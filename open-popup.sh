#!/bin/sh
# Opens the prompt popup and hands it the context of the workspace the action
# was invoked from, so the popup does not depend on what is focused later.
set -eu

exec "${HERDR_BIN_PATH:-herdr}" plugin pane open \
  --plugin "${HERDR_PLUGIN_ID:-bare-worktrees}" \
  --entrypoint prompt \
  --env "BARE_WORKTREES_CONTEXT=${HERDR_PLUGIN_CONTEXT_JSON:-}" \
  >/dev/null
