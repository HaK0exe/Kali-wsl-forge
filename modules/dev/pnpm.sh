#!/usr/bin/env bash
set -euo pipefail

dev_pnpm_install() {
  if ! command -v node >/dev/null 2>&1 && [[ -s "$HOME/.nvm/nvm.sh" ]]; then
    # shellcheck source=/dev/null
    source "$HOME/.nvm/nvm.sh"
  fi

  command -v node >/dev/null 2>&1 || {
    warn "Node.js is required before enabling pnpm."
    return 0
  }

  corepack enable
  corepack prepare pnpm@latest --activate
  success "pnpm is ready through Corepack"
}
