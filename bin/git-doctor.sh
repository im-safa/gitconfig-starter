#!/usr/bin/env bash
# Print the settings this repository cares about, with their current values.
set -euo pipefail

CONFIG_FILE="${1:-$HOME/.gitconfig}"

if [ ! -f "$CONFIG_FILE" ]; then
  printf 'no config at %s\n' "$CONFIG_FILE" >&2
  exit 1
fi

read_value() {
  local key="$1" fallback="$2" value
  value="$(git config --file "$CONFIG_FILE" --get "$key" 2>/dev/null || true)"
  printf '%-24s %s\n' "$key" "${value:-$fallback}"
}

printf 'checking %s\n\n' "$CONFIG_FILE"
read_value pull.rebase "(unset)"
read_value fetch.prune "(unset)"
read_value color.ui "(unset)"
read_value init.defaultBranch "(unset)"
read_value alias.st "(unset)"

printf '\nincludes:\n'
git config --file "$CONFIG_FILE" --get-all include.path 2>/dev/null | sed 's/^/  /' || true
