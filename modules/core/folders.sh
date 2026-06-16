#!/usr/bin/env bash
set -euo pipefail

core_folders_install() {
  local dirs=(
    "$HOME/tools"
    "$HOME/projects"
    "$HOME/lab"
    "$HOME/lab/targets"
    "$HOME/lab/wordlists"
    "$HOME/lab/reports"
    "$HOME/.config"
    "$HOME/.local/bin"
    "$HOME/.cache/kali-wsl-forge"
  )
  local dir

  for dir in "${dirs[@]}"; do
    ensure_dir "$dir"
  done

  success "Folder structure is ready"
}
