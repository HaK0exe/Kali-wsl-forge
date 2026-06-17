#!/usr/bin/env bash
set -euo pipefail

declare -gA FORGE_DRY_RUN_DIRS_SEEN=()

ensure_dir() {
  local dir="$1"
  if is_dry_run; then
    if [[ ! -d "$dir" && -z "${FORGE_DRY_RUN_DIRS_SEEN[$dir]+seen}" ]]; then
      dry_run "create directory: $dir"
      FORGE_DRY_RUN_DIRS_SEEN["$dir"]=1
    fi
    return 0
  fi
  mkdir -p "$dir"
}

copy_file() {
  local src="$1"
  local dest="$2"
  local kind="${3:-file}"
  local dest_dir backup

  [[ -f "$src" ]] || die "Source file not found: $src"
  dest_dir="$(dirname "$dest")"
  ensure_dir "$dest_dir"

  if [[ -f "$dest" ]] && cmp -s "$src" "$dest"; then
    log "Unchanged: $dest"
    manifest_record "$kind" "$src" "$dest"
    return 0
  fi

  if [[ -e "$dest" ]]; then
    backup="$(backup_path "$dest")"
    if is_dry_run; then
      dry_run "back up existing path: $dest -> $backup"
    else
      log "Backup created: $backup"
    fi
  fi

  if is_dry_run; then
    dry_run "install file: $src -> $dest"
    return 0
  fi

  cp "$src" "$dest"
  manifest_record "$kind" "$src" "$dest"
  log "Installed file: $dest"
}

install_bin() {
  local src="$1"
  local dest_dir="$2"
  local dest

  [[ -f "$src" ]] || die "Executable not found: $src"
  ensure_dir "$dest_dir"
  dest="${dest_dir}/$(basename "$src")"
  copy_file "$src" "$dest" "bin"
  if is_dry_run; then
    dry_run "set executable mode: $dest"
    return 0
  fi
  chmod 0755 "$dest"
  manifest_record "bin" "$src" "$dest"
}
