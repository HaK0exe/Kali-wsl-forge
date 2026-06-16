#!/usr/bin/env bash
set -euo pipefail
# shellcheck disable=SC2154

shell_starship_install() {
  ensure_dir "$HOME/.config"
  copy_file "$ROOT_DIR/config/starship/starship.toml" "$HOME/.config/starship.toml"

  if ! command -v starship >/dev/null 2>&1; then
    warn "Starship binary was not found. Install it from your package manager or https://starship.rs."
  fi

  success "Starship configuration is ready"
}
