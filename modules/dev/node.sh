#!/usr/bin/env bash
set -euo pipefail

dev_node_install() {
  local nvm_dir="$HOME/.nvm"

  if [[ -s "$nvm_dir/nvm.sh" ]]; then
    log "nvm already installed: $nvm_dir"
  else
    warn "nvm is not installed. Install it from https://github.com/nvm-sh/nvm, then rerun this preset."
    return 0
  fi

  # shellcheck source=/dev/null
  source "$nvm_dir/nvm.sh"
  if ! command -v node >/dev/null 2>&1; then
    nvm install --lts
  fi
  nvm alias default 'lts/*'
  success "Node.js via nvm is ready"
}
