#!/usr/bin/env bash
set -euo pipefail

security_projectdiscovery_install() {
  local go_bin="$HOME/go/bin"
  local tools=(subfinder httpx naabu nuclei dnsx)
  local tool
  declare -A packages=(
    [dnsx]="$(tools_lock_get projectdiscovery.dnsx github.com/projectdiscovery/dnsx/cmd/dnsx@latest)"
    [httpx]="$(tools_lock_get projectdiscovery.httpx github.com/projectdiscovery/httpx/cmd/httpx@latest)"
    [naabu]="$(tools_lock_get projectdiscovery.naabu github.com/projectdiscovery/naabu/v2/cmd/naabu@latest)"
    [nuclei]="$(tools_lock_get projectdiscovery.nuclei github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest)"
    [subfinder]="$(tools_lock_get projectdiscovery.subfinder github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest)"
  )

  if ! is_dry_run && ! command -v go >/dev/null 2>&1; then
    warn "Go is required for ProjectDiscovery tools. Install golang-go, then rerun this preset."
    return 0
  fi

  ensure_dir "$go_bin"

  for tool in "${tools[@]}"; do
    if command -v "$tool" >/dev/null 2>&1 || [[ -x "$go_bin/$tool" ]]; then
      log "ProjectDiscovery tool already installed: $tool"
      continue
    fi
    if is_dry_run; then
      dry_run "install ProjectDiscovery tool: $tool (${packages[$tool]})"
      continue
    fi
    go install -v "${packages[$tool]}"
  done

  success "ProjectDiscovery tools are ready"
}
