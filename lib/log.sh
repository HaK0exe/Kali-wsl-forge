#!/usr/bin/env bash
set -euo pipefail

log() {
  printf '[forge] %s\n' "$*"
}

warn() {
  printf '[forge] warning: %s\n' "$*" >&2
}

error() {
  printf '[forge] error: %s\n' "$*" >&2
}

success() {
  printf '[forge] ok: %s\n' "$*"
}

die() {
  error "$*"
  exit 1
}
