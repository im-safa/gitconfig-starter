#!/usr/bin/env bash
# Copy the config files into $HOME.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

install_file() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  cp "$src" "$dest"
  printf 'installed %s\n' "$dest"
}

install_file "${ROOT}/.gitconfig" "${HOME}/.gitconfig"
install_file "${ROOT}/git/aliases.gitconfig" "${HOME}/.gitconfig.d/aliases"
