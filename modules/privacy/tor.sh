#!/usr/bin/env bash
set -euo pipefail

privacy_tor_install() {
  apt_install tor torsocks

  if has_systemd; then
    if is_dry_run; then
      dry_run "enable and start systemd service: tor"
      success "Tor package setup completed"
      return 0
    fi
    sudo systemctl enable --now tor
  else
    warn "systemd is not active. Start Tor manually with: sudo service tor start"
  fi

  success "Tor package setup completed"
}
