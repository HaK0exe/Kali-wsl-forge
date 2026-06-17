#!/usr/bin/env bash
set -euo pipefail

log() {
  [[ "${FORGE_QUIET:-0}" == "1" ]] && return 0
  printf '[forge] %s\n' "$*"
}

is_dry_run() {
  [[ "${FORGE_DRY_RUN:-0}" == "1" ]]
}

dry_run() {
  log "dry-run: $*"
}

verbose() {
  [[ "${FORGE_VERBOSE:-0}" == "1" ]] || return 0
  log "verbose: $*"
}

warn() {
  printf '[forge] warning: %s\n' "$*" >&2
}

error() {
  printf '[forge] error: %s\n' "$*" >&2
}

success() {
  [[ "${FORGE_QUIET:-0}" == "1" ]] && return 0
  printf '[forge] ok: %s\n' "$*"
}

die() {
  error "$*"
  exit 1
}
