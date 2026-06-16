#!/usr/bin/env bash
set -euo pipefail
# shellcheck disable=SC2154

dev_codex_install() {
  local codex_dir="$HOME/.codex"
  local profile

  ensure_dir "$codex_dir"
  for profile in "$ROOT_DIR"/config/codex/*.toml; do
    copy_file "$profile" "$codex_dir/$(basename "$profile")"
  done

  if ! command -v codex >/dev/null 2>&1; then
    warn "Codex CLI was not found. Install it with your normal user-level package flow; do not use sudo npm."
  fi

  success "Codex configuration profiles are ready"
}
