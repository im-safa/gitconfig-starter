#!/usr/bin/env bash
# Copy the config files into $HOME and record where the values came from.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SETTINGS="${ROOT}/settings.yml"

read_setting() {
  local key="$1"
  python3 - "$SETTINGS" "$key" <<'PY'
import sys

path, wanted = sys.argv[1], sys.argv[2]
for raw in open(path, encoding="utf-8"):
    line = raw.split("#", 1)[0].strip()
    if not line or ":" not in line:
        continue
    name, _, value = line.partition(":")
    if name.strip() == wanted:
        print(value.strip().strip('"'))
        break
PY
}

backup_existing="$(read_setting backup_existing)"
color_ui="$(read_setting color_ui)"
pull_rebase="$(read_setting pull_rebase)"

backup_file() {
  local path="$1"
  [ -e "$path" ] || return 0
  [ "$backup_existing" = "true" ] || return 0
  local stamp
  stamp="$(date +%Y%m%d%H%M%S)"
  cp -p "$path" "${path}.bak.${stamp}"
  printf 'backed up %s\n' "$path"
}

install_file() {
  local src="$1" dest="$2"
  backup_file "$dest"
  mkdir -p "$(dirname "$dest")"
  cp "$src" "$dest"
  printf 'installed %s\n' "$dest"
}

install_file "${ROOT}/.gitconfig" "${HOME}/.gitconfig"
install_file "${ROOT}/git/aliases.gitconfig" "${HOME}/.gitconfig.d/aliases"

cat > "${HOME}/.gitconfig.local" <<EOF
# written by install.sh from settings.yml
[color]
  ui = ${color_ui}
[pull]
  rebase = ${pull_rebase}
EOF
printf 'wrote %s\n' "${HOME}/.gitconfig.local"
