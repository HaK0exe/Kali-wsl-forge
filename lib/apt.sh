#!/usr/bin/env bash
set -euo pipefail

apt_has_package() {
  dpkg -s "$1" >/dev/null 2>&1
}

apt_update_once() {
  if [[ "${FORGE_APT_UPDATED:-0}" != "1" ]]; then
    if is_dry_run; then
      dry_run "run apt-get update"
      export FORGE_APT_UPDATED=1
      return 0
    fi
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
  if is_dry_run; then
    dry_run "install APT packages: ${missing[*]}"
    return 0
  fi
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "${missing[@]}"
}
