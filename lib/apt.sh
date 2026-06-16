#!/usr/bin/env bash
set -euo pipefail

apt_has_package() {
  dpkg -s "$1" >/dev/null 2>&1
}

apt_update_once() {
  if [[ "${FORGE_APT_UPDATED:-0}" != "1" ]]; then
    sudo apt-get update
    export FORGE_APT_UPDATED=1
  fi
}

apt_install() {
  local missing=()
  local package

  for package in "$@"; do
    if ! apt_has_package "$package"; then
      missing+=("$package")
    fi
  done

  if ((${#missing[@]} == 0)); then
    log "APT packages already installed: $*"
    return 0
  fi

  apt_update_once
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "${missing[@]}"
}
