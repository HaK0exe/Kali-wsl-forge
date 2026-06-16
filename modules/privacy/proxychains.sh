#!/usr/bin/env bash
set -euo pipefail
# shellcheck disable=SC2154

privacy_proxychains_install() {
  apt_install proxychains4
  ensure_dir "$HOME/.config/kali-wsl-forge/proxychains"
  copy_file "$ROOT_DIR/config/proxychains/proxychains4.conf.template" "$HOME/.config/kali-wsl-forge/proxychains/proxychains4.conf"
  success "ProxyChains user configuration is ready"
}
