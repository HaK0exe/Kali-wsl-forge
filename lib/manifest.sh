#!/usr/bin/env bash
set -euo pipefail

manifest_dir() {
  printf '%s\n' "$HOME/.local/state/kali-wsl-forge"
}

manifest_path() {
  printf '%s\n' "$(manifest_dir)/manifest.tsv"
}

manifest_hash() {
  local target="$1"

  if [[ -f "$target" ]] && command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$target" | awk '{print $1}'
  else
    printf '%s' '-'
  fi
}

manifest_record() {
  local kind="$1"
  local src="$2"
  local dest="$3"
  local state_dir state_file tmp hash timestamp

  is_dry_run && return 0

  state_dir="$(manifest_dir)"
  state_file="$(manifest_path)"
  mkdir -p "$state_dir"

  hash="$(manifest_hash "$dest")"
  timestamp="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  tmp="$(mktemp)"

  if [[ -f "$state_file" ]]; then
    awk -F '\t' -v dest="$dest" '$3 != dest { print }' "$state_file" >"$tmp"
  fi

  printf '%s\t%s\t%s\t%s\t%s\n' "$kind" "$src" "$dest" "$hash" "$timestamp" >>"$tmp"
  mv "$tmp" "$state_file"
}

manifest_print() {
  local state_file

  state_file="$(manifest_path)"
  if [[ ! -f "$state_file" ]]; then
    log "No manifest found: $state_file"
    return 0
  fi

  printf '# Forge manifest\n'
  printf '# type\tsource\tdestination\tsha256\tupdated_at\n'
  cat "$state_file"
}

manifest_verify() {
  local state_file kind src dest expected_hash updated_at current_hash failed=0

  state_file="$(manifest_path)"
  if [[ ! -f "$state_file" ]]; then
    log "No manifest found: $state_file"
    return 0
  fi

  printf '# Forge manifest verify\n'
  while IFS=$'\t' read -r kind src dest expected_hash updated_at; do
    [[ -n "${dest:-}" ]] || continue
    if [[ ! -e "$dest" ]]; then
      printf '[missing]  %s\n' "$dest"
      failed=1
      continue
    fi
    current_hash="$(manifest_hash "$dest")"
    if [[ "$expected_hash" == "$current_hash" ]]; then
      printf '[ok]       %s\n' "$dest"
    else
      printf '[modified] %s\n' "$dest"
      failed=1
    fi
  done <"$state_file"

  return "$failed"
}
