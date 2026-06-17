#!/usr/bin/env bash
set -euo pipefail

tools_lock_path() {
  printf '%s\n' "$ROOT_DIR/config/tools.lock"
}

tools_lock_get() {
  local key="$1"
  local default="${2:-}"
  local lock_file

  lock_file="$(tools_lock_path)"
  if [[ -f "$lock_file" ]]; then
    awk -F= -v key="$key" '$1 == key { print substr($0, index($0, "=") + 1); found=1 } END { exit found ? 0 : 1 }' "$lock_file" && return 0
  fi
  printf '%s\n' "$default"
}
