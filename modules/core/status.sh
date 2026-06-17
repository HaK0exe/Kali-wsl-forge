#!/usr/bin/env bash
set -euo pipefail

CORE_STATUS_MANIFEST="${CORE_STATUS_MANIFEST:-$HOME/.local/state/kali-wsl-forge/manifest.tsv}"

core_status_usage() {
  cat <<'EOF'
Usage:
  core_status [minimal|shell|privacy|dev|security|full] [--json]

Prints a side-effect-free status report for the selected preset. The default
preset is full. Checks are passive and do not use sudo, network access, scans,
or package/service mutations.
EOF
}

core_status_validate_preset() {
  case "$1" in
    minimal | shell | privacy | dev | security | full) return 0 ;;
    *) printf 'core_status: unknown preset: %s\n' "$1" >&2; return 2 ;;
  esac
}

core_status_add() {
  local section="$1"
  local name="$2"
  local state="$3"
  local detail="${4:-}"

  CORE_STATUS_ROWS+=("${section}"$'\t'"${name}"$'\t'"${state}"$'\t'"${detail}")
}

core_status_command_state() {
  local command_name="$1"

  if command -v "$command_name" >/dev/null 2>&1; then
    printf 'ok'
  else
    printf 'missing'
  fi
}

core_status_package_state() {
  local package="$1"

  if command -v dpkg >/dev/null 2>&1 && dpkg -s "$package" >/dev/null 2>&1; then
    printf 'installed'
  else
    printf 'missing'
  fi
}

core_status_file_state() {
  local path="$1"

  if [[ -e "$path" ]]; then
    printf 'present'
  else
    printf 'missing'
  fi
}

core_status_os_release() {
  local pretty_name="unknown"

  if [[ -r /etc/os-release ]]; then
    pretty_name="$(awk -F= '/^PRETTY_NAME=/{gsub(/"/, "", $2); print $2}' /etc/os-release 2>/dev/null || true)"
  fi

  printf '%s' "${pretty_name:-unknown}"
}

core_status_has_systemd() {
  [[ -d /run/systemd/system ]] && command -v systemctl >/dev/null 2>&1
}

core_status_collect_system() {
  core_status_add "system" "user" "info" "$(id -un 2>/dev/null || printf unknown)"
  core_status_add "system" "host" "info" "$(hostname 2>/dev/null || printf unknown)"
  core_status_add "system" "kernel" "info" "$(uname -r 2>/dev/null || printf unknown)"
  core_status_add "system" "distro" "info" "$(core_status_os_release)"
  core_status_add "system" "wsl" "info" "${WSL_DISTRO_NAME:-not detected}"
  core_status_add "system" "shell" "info" "${SHELL:-unknown}"
}

core_status_collect_commands() {
  local command_name

  for command_name in "$@"; do
    core_status_add "commands" "$command_name" "$(core_status_command_state "$command_name")" ""
  done
}

core_status_collect_packages() {
  local package

  for package in "$@"; do
    core_status_add "packages" "$package" "$(core_status_package_state "$package")" ""
  done
}

core_status_collect_files() {
  local path

  for path in "$@"; do
    core_status_add "files" "$path" "$(core_status_file_state "$path")" ""
  done
}

core_status_collect_manifest() {
  local manifest="$CORE_STATUS_MANIFEST"
  local kind src dest hash updated_at actual_hash state detail

  if [[ ! -f "$manifest" ]]; then
    core_status_add "manifest" "$manifest" "missing" "manifest not found"
    return 0
  fi

  core_status_add "manifest" "$manifest" "present" "tracking file"

  while IFS=$'\t' read -r kind src dest hash updated_at; do
    [[ -z "${kind:-}" || "${kind:0:1}" == "#" ]] && continue
    [[ -z "${dest:-}" ]] && continue

    state="present"
    detail="$kind"
    if [[ ! -e "$dest" ]]; then
      state="missing"
      detail="$kind; expected hash ${hash:-unknown}; updated ${updated_at:-unknown}"
    elif [[ -f "$dest" && "${hash:-}" != "-" ]] && command -v sha256sum >/dev/null 2>&1; then
      actual_hash="$(sha256sum "$dest" | awk '{print $1}')"
      if [[ "$actual_hash" == "$hash" ]]; then
        detail="$kind; hash ok; updated ${updated_at:-unknown}"
      else
        state="changed"
        detail="$kind; hash differs; updated ${updated_at:-unknown}"
      fi
    else
      detail="$kind; updated ${updated_at:-unknown}"
    fi

    core_status_add "manifest" "$dest" "$state" "$detail"
  done <"$manifest"
}

core_status_collect_tor() {
  local process_state="stopped"
  local service_state="unknown"

  if command -v pgrep >/dev/null 2>&1 && pgrep -x tor >/dev/null 2>&1; then
    process_state="running"
  fi
  core_status_add "tor" "process" "$process_state" "pgrep -x tor"

  if core_status_has_systemd; then
    if systemctl is-active --quiet tor 2>/dev/null; then
      service_state="active"
    else
      service_state="inactive"
    fi
    core_status_add "tor" "service" "$service_state" "systemctl is-active tor"
  else
    core_status_add "tor" "service" "unknown" "systemd not active"
  fi
}

core_status_collect_shell() {
  core_status_collect_commands bash zsh starship
  core_status_collect_packages zsh
  core_status_collect_files \
    "$HOME/.zshrc" \
    "$HOME/.config/starship.toml" \
    "$HOME/.config/kali-wsl-forge/zsh/modules"
}

core_status_collect_privacy() {
  core_status_collect_commands tor torsocks proxychains4
  core_status_collect_packages tor torsocks proxychains4
  core_status_collect_files "$HOME/.config/kali-wsl-forge/proxychains/proxychains4.conf"
  core_status_collect_tor
}

core_status_collect_dev() {
  core_status_collect_commands git node pnpm codex
  core_status_collect_packages git
  core_status_collect_files \
    "$HOME/.nvm/nvm.sh" \
    "$HOME/.codex/config.toml" \
    "$HOME/.codex/dev.config.toml" \
    "$HOME/.codex/install.config.toml" \
    "$HOME/.codex/read-only.config.toml"
}

core_status_collect_security() {
  core_status_collect_commands nmap nuclei subfinder httpx naabu dnsx
  core_status_collect_packages \
    dnsutils \
    file \
    gobuster \
    iproute2 \
    libpcap-dev \
    netcat-traditional \
    nmap \
    ripgrep \
    sqlmap \
    tmux \
    whois
  core_status_collect_files "$HOME/go/bin"
}

core_status_collect_minimal() {
  core_status_collect_commands bash curl git jq less unzip vim wget xz zsh
  core_status_collect_packages ca-certificates curl git jq less openssh-client unzip vim wget xz-utils zsh
  core_status_collect_files \
    "$HOME/tools" \
    "$HOME/projects" \
    "$HOME/lab" \
    "$HOME/lab/targets" \
    "$HOME/lab/wordlists" \
    "$HOME/lab/reports" \
    "$HOME/.config" \
    "$HOME/.local/bin" \
    "$HOME/.cache/kali-wsl-forge"
  core_status_collect_shell
}

core_status_collect_preset() {
  local preset="$1"

  core_status_collect_system
  case "$preset" in
    minimal)
      core_status_collect_minimal
      ;;
    shell)
      core_status_collect_shell
      ;;
    privacy)
      core_status_collect_privacy
      ;;
    dev)
      core_status_collect_dev
      ;;
    security)
      core_status_collect_security
      ;;
    full)
      core_status_collect_minimal
      core_status_collect_privacy
      core_status_collect_dev
      core_status_collect_security
      ;;
  esac
  core_status_collect_manifest
}

core_status_text() {
  local preset="$1"
  local current_section=""
  local row section name state detail

  printf '# Forge status: %s\n' "$preset"
  printf 'No changes are made by this command.\n'

  for row in "${CORE_STATUS_ROWS[@]}"; do
    IFS=$'\t' read -r section name state detail <<<"$row"
    if [[ "$section" != "$current_section" ]]; then
      printf '\n## %s\n' "$section"
      current_section="$section"
    fi

    if [[ -n "$detail" ]]; then
      printf '%-12s %-42s %s\n' "[$state]" "$name" "$detail"
    else
      printf '%-12s %s\n' "[$state]" "$name"
    fi
  done
}

core_status_json_escape() {
  local value="$1"
  value="${value//\\/\\\\}"
  value="${value//\"/\\\"}"
  value="${value//$'\n'/\\n}"
  value="${value//$'\r'/\\r}"
  value="${value//$'\t'/\\t}"
  printf '%s' "$value"
}

core_status_json() {
  local preset="$1"
  local row section name state detail
  local first=1

  printf '{'
  printf '"preset":"%s",' "$(core_status_json_escape "$preset")"
  printf '"manifest":"%s",' "$(core_status_json_escape "$CORE_STATUS_MANIFEST")"
  printf '"checks":['

  for row in "${CORE_STATUS_ROWS[@]}"; do
    IFS=$'\t' read -r section name state detail <<<"$row"
    if ((first)); then
      first=0
    else
      printf ','
    fi
    printf '{"section":"%s","name":"%s","state":"%s","detail":"%s"}' \
      "$(core_status_json_escape "$section")" \
      "$(core_status_json_escape "$name")" \
      "$(core_status_json_escape "$state")" \
      "$(core_status_json_escape "$detail")"
  done

  printf ']}\n'
}

core_status() {
  local preset="full"
  local output="text"

  while (($# > 0)); do
    case "$1" in
      --json)
        output="json"
        ;;
      -h | --help | help)
        core_status_usage
        return 0
        ;;
      minimal | shell | privacy | dev | security | full)
        preset="$1"
        ;;
      *)
        printf 'core_status: unexpected argument: %s\n' "$1" >&2
        core_status_usage >&2
        return 2
        ;;
    esac
    shift
  done

  core_status_validate_preset "$preset" || return $?

  CORE_STATUS_ROWS=()
  core_status_collect_preset "$preset"

  case "$output" in
    text) core_status_text "$preset" ;;
    json) core_status_json "$preset" ;;
  esac
}
