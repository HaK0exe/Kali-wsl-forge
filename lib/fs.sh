#!/usr/bin/env bash
set -euo pipefail

ensure_dir() {
  local dir="$1"
  mkdir -p "$dir"
}

copy_file() {
  local src="$1"
  local dest="$2"
  local dest_dir backup

  [[ -f "$src" ]] || die "Source file not found: $src"
  dest_dir="$(dirname "$dest")"
  ensure_dir "$dest_dir"

  if [[ -f "$dest" ]] && cmp -s "$src" "$dest"; then
    log "Unchanged: $dest"
    return 0
  fi

  if [[ -e "$dest" ]]; then
    backup="$(backup_path "$dest")"
    log "Backup created: $backup"
  fi

  cp "$src" "$dest"
  log "Installed file: $dest"
}

install_bin() {
  local src="$1"
  local dest_dir="$2"
  local dest

  [[ -f "$src" ]] || die "Executable not found: $src"
  ensure_dir "$dest_dir"
  dest="${dest_dir}/$(basename "$src")"
  copy_file "$src" "$dest"
  chmod 0755 "$dest"
}
