#!/usr/bin/env bash
set -euo pipefail

confirm() {
  local message="$1"
  local default="${2:-no}"
  local prompt answer

  if [[ "${FORGE_ASSUME_YES:-0}" == "1" ]]; then
    return 0
  fi

  if [[ "${FORGE_NO_INPUT:-0}" == "1" ]]; then
    [[ "$default" == "yes" ]]
    return $?
  fi

  if [[ "$default" == "yes" ]]; then
    prompt='[Y/n]'
  else
    prompt='[y/N]'
  fi

  read -r -p "${message} ${prompt} " answer
  answer="${answer:-$default}"
  [[ "$answer" =~ ^[Yy]([Ee][Ss])?$ ]]
}
