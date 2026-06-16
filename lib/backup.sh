#!/usr/bin/env bash
set -euo pipefail

backup_path() {
  local target="$1"
  local timestamp backup

  [[ -e "$target" ]] || return 0
  timestamp="$(date +%Y%m%d-%H%M%S)"
  backup="${target}.bak.${timestamp}"
  cp -a "$target" "$backup"
  printf '%s\n' "$backup"
}
