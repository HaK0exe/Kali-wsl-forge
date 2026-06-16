#!/usr/bin/env bash
set -euo pipefail

confirm() {
  local message="$1"
  local default="${2:-no}"
  local prompt answer

  if [[ "$default" == "yes" ]]; then
    prompt='[Y/n]'
  else
    prompt='[y/N]'
  fi

  read -r -p "${message} ${prompt} " answer
  answer="${answer:-$default}"
  [[ "$answer" =~ ^[Yy]([Ee][Ss])?$ ]]
}
