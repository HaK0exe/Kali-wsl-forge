#!/usr/bin/env bash
set -euo pipefail

core_check() {
  require_kali_wsl

  command -v sudo >/dev/null 2>&1 || die "sudo is required"
  command -v apt-get >/dev/null 2>&1 || die "apt-get is required"

  if [[ "$(current_user)" == "root" ]]; then
    warn "Running as root is not recommended for daily WSL use."
  fi

  success "Environment checks completed"
}
