#!/usr/bin/env bash
set -euo pipefail

security_projectdiscovery_install() {
  local go_bin="$HOME/go/bin"
  local tools=(subfinder httpx naabu nuclei dnsx)
  local tool

  if ! command -v go >/dev/null 2>&1; then
    warn "Go is required for ProjectDiscovery tools. Install golang-go, then rerun this preset."
    return 0
  fi

  ensure_dir "$go_bin"

  for tool in "${tools[@]}"; do
    if command -v "$tool" >/dev/null 2>&1 || [[ -x "$go_bin/$tool" ]]; then
      log "ProjectDiscovery tool already installed: $tool"
      continue
    fi
    go install "github.com/projectdiscovery/${tool}/cmd/${tool}@latest"
  done

  success "ProjectDiscovery tools are ready"
}
