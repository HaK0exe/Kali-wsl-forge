#!/usr/bin/env bash
set -euo pipefail

is_kali() {
  [[ -r /etc/os-release ]] && grep -qiE '^ID="?kali"?$' /etc/os-release
}

is_wsl() {
  grep -qi microsoft /proc/version 2>/dev/null || [[ -n "${WSL_DISTRO_NAME:-}" ]]
}

has_systemd() {
  [[ "$(ps -p 1 -o comm= 2>/dev/null || true)" == "systemd" ]]
}

current_user() {
  id -un
}

user_home() {
  printf '%s\n' "${HOME:?HOME is not set}"
}

require_kali_wsl() {
  is_kali || warn "This project is designed for Kali Linux. Continuing cautiously."
  is_wsl || warn "WSL was not detected. Continuing cautiously."
}
