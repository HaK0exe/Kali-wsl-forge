#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"
if (($# == 0)); then
  exec ./forge install minimal
fi

if [[ "${1:-}" == "--dry-run" || "${1:-}" == "-n" ]]; then
  dry_run_flag="$1"
  shift
  exec ./forge "$dry_run_flag" install "${1:-minimal}"
fi

exec ./forge install "$1"
