#!/usr/bin/env bash
set -euo pipefail

privacy_tor_install() {
  apt_install tor torsocks

  if has_systemd; then
    sudo systemctl enable --now tor
  else
    warn "systemd is not active. Start Tor manually with: sudo service tor start"
  fi

  success "Tor package setup completed"
}
