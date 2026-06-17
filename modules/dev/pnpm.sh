#!/usr/bin/env bash
set -euo pipefail

dev_pnpm_install() {
  local pnpm_version
  pnpm_version="${FORGE_PNPM_VERSION:-$(tools_lock_get pnpm 9.15.4)}"

  if ! command -v node >/dev/null 2>&1 && [[ -s "$HOME/.nvm/nvm.sh" ]]; then
    # shellcheck source=/dev/null
    source "$HOME/.nvm/nvm.sh"
  fi

  command -v node >/dev/null 2>&1 || {
    warn "Node.js is required before enabling pnpm."
    return 0
  }

  if is_dry_run; then
    dry_run "enable Corepack"
    dry_run "activate pnpm through Corepack: pnpm@${pnpm_version}"
    success "pnpm is ready through Corepack: ${pnpm_version}"
    return 0
  fi

  corepack enable
  corepack prepare "pnpm@${pnpm_version}" --activate
  success "pnpm is ready through Corepack: ${pnpm_version}"
}
