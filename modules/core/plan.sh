#!/usr/bin/env bash
set -euo pipefail
# shellcheck disable=SC2154

plan_add_unique() {
  local array_name="$1"
  local value="$2"
  local -n target_array="$array_name"
  local current

  for current in "${target_array[@]}"; do
    [[ "$current" == "$value" ]] && return 0
  done
  target_array+=("$value")
}

plan_add_package() {
  plan_add_unique PLAN_PACKAGES "$1"
}

plan_add_file() {
  plan_add_unique PLAN_FILES "$1"
}

plan_add_directory() {
  plan_add_unique PLAN_DIRECTORIES "$1"
}

plan_add_command() {
  plan_add_unique PLAN_COMMANDS "$1"
}

plan_add_prereq() {
  plan_add_unique PLAN_PREREQS "$1"
}

plan_add_note() {
  plan_add_unique PLAN_NOTES "$1"
}

plan_package_status() {
  local package="$1"
  if apt_has_package "$package"; then
    printf 'installed'
  else
    printf 'missing'
  fi
}

plan_file_status() {
  local spec="$1"
  local src dest kind

  IFS='|' read -r kind src dest <<<"$spec"

  case "$kind" in
    copy)
      if [[ -f "$dest" ]] && cmp -s "$src" "$dest"; then
        printf 'unchanged'
      elif [[ -e "$dest" ]]; then
        printf 'replace with backup'
      else
        printf 'create'
      fi
      ;;
    append-zshrc)
      if [[ -f "$dest" ]] && grep -q '# >>> kali-wsl-forge >>>' "$dest"; then
        printf 'managed block present'
      elif [[ -f "$dest" ]]; then
        printf 'append block with backup'
      else
        printf 'create with managed block'
      fi
      ;;
    *)
      printf 'planned'
      ;;
  esac
}

plan_print_section() {
  local title="$1"
  shift

  printf '\n## %s\n' "$title"
  if (($# == 0)); then
    printf '%s\n' '- none'
    return 0
  fi

  printf '%s\n' "$@"
}

plan_add_core_folders() {
  local dir
  for dir in \
    "$HOME/tools" \
    "$HOME/projects" \
    "$HOME/lab" \
    "$HOME/lab/targets" \
    "$HOME/lab/wordlists" \
    "$HOME/lab/reports" \
    "$HOME/.config" \
    "$HOME/.local/bin" \
    "$HOME/.cache/kali-wsl-forge"; do
    plan_add_directory "$dir"
  done
}

plan_add_base_packages() {
  local package
  for package in ca-certificates curl git jq less openssh-client unzip vim wget xz-utils zsh; do
    plan_add_package "$package"
  done
}

plan_add_shell_files() {
  local module
  for module in "$ROOT_DIR"/config/zsh/modules/*.zsh; do
    plan_add_file "copy|$module|$HOME/.config/kali-wsl-forge/zsh/modules/$(basename "$module")"
  done
  plan_add_file "copy|$ROOT_DIR/config/starship/starship.toml|$HOME/.config/starship.toml"
  plan_add_file "append-zshrc||$HOME/.zshrc"
  plan_add_command "warn if zsh is installed but not the default shell"
  plan_add_prereq "starship binary is optional; config is installed either way"
}

plan_add_bins() {
  local script
  for script in "$ROOT_DIR"/bin/*; do
    plan_add_file "copy|$script|$HOME/.local/bin/$(basename "$script")"
  done
}

plan_add_privacy() {
  plan_add_package tor
  plan_add_package torsocks
  plan_add_package proxychains4
  plan_add_file "copy|$ROOT_DIR/config/proxychains/proxychains4.conf.template|$HOME/.config/kali-wsl-forge/proxychains/proxychains4.conf"
  if has_systemd; then
    plan_add_command "sudo systemctl enable --now tor"
  else
    plan_add_note "systemd is not active; Tor startup remains manual with sudo service tor start"
  fi
  plan_add_bins
}

plan_add_dev() {
  local profile
  for profile in "$ROOT_DIR"/config/codex/*.toml; do
    plan_add_file "copy|$profile|$HOME/.codex/$(basename "$profile")"
  done
  plan_add_prereq "nvm at ~/.nvm/nvm.sh for Node.js setup"
  plan_add_prereq "Node.js for pnpm/Corepack activation"
  plan_add_command "nvm install --lts when node is missing"
  plan_add_command "nvm alias default lts/*"
  plan_add_command "corepack enable"
  plan_add_command "corepack prepare pnpm@${FORGE_PNPM_VERSION:-9.15.4} --activate"
  plan_add_prereq "codex CLI is optional; config profiles are installed either way"
}

plan_add_security() {
  local package tool
  for package in dnsutils file gobuster iproute2 libpcap-dev netcat-traditional nmap ripgrep sqlmap tmux whois; do
    plan_add_package "$package"
  done
  plan_add_directory "$HOME/go/bin"
  plan_add_prereq "Go is required for ProjectDiscovery tool installation"
  for tool in \
    "github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest" \
    "github.com/projectdiscovery/httpx/cmd/httpx@latest" \
    "github.com/projectdiscovery/naabu/v2/cmd/naabu@latest" \
    "github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest" \
    "github.com/projectdiscovery/dnsx/cmd/dnsx@latest"; do
    plan_add_command "go install -v $tool"
  done
}

plan_collect() {
  local preset="$1"

  PLAN_PACKAGES=()
  PLAN_FILES=()
  PLAN_DIRECTORIES=()
  PLAN_COMMANDS=()
  PLAN_PREREQS=()
  PLAN_NOTES=()

  case "$preset" in
    minimal)
      plan_add_core_folders
      plan_add_base_packages
      plan_add_shell_files
      plan_add_bins
      ;;
    shell)
      plan_add_shell_files
      ;;
    privacy)
      plan_add_privacy
      ;;
    dev)
      plan_add_dev
      ;;
    security)
      plan_add_security
      ;;
    full)
      plan_collect minimal
      local packages=("${PLAN_PACKAGES[@]}")
      local files=("${PLAN_FILES[@]}")
      local directories=("${PLAN_DIRECTORIES[@]}")
      local commands=("${PLAN_COMMANDS[@]}")
      local prereqs=("${PLAN_PREREQS[@]}")
      local notes=("${PLAN_NOTES[@]}")
      plan_collect privacy
      local privacy_packages=("${PLAN_PACKAGES[@]}")
      local privacy_files=("${PLAN_FILES[@]}")
      local privacy_directories=("${PLAN_DIRECTORIES[@]}")
      local privacy_commands=("${PLAN_COMMANDS[@]}")
      local privacy_prereqs=("${PLAN_PREREQS[@]}")
      local privacy_notes=("${PLAN_NOTES[@]}")
      plan_collect dev
      local dev_packages=("${PLAN_PACKAGES[@]}")
      local dev_files=("${PLAN_FILES[@]}")
      local dev_directories=("${PLAN_DIRECTORIES[@]}")
      local dev_commands=("${PLAN_COMMANDS[@]}")
      local dev_prereqs=("${PLAN_PREREQS[@]}")
      local dev_notes=("${PLAN_NOTES[@]}")
      plan_collect security
      local security_packages=("${PLAN_PACKAGES[@]}")
      local security_files=("${PLAN_FILES[@]}")
      local security_directories=("${PLAN_DIRECTORIES[@]}")
      local security_commands=("${PLAN_COMMANDS[@]}")
      local security_prereqs=("${PLAN_PREREQS[@]}")
      local security_notes=("${PLAN_NOTES[@]}")

      PLAN_PACKAGES=()
      PLAN_FILES=()
      PLAN_DIRECTORIES=()
      PLAN_COMMANDS=()
      PLAN_PREREQS=()
      PLAN_NOTES=()
      local item
      for item in "${packages[@]}" "${privacy_packages[@]}" "${dev_packages[@]}" "${security_packages[@]}"; do plan_add_package "$item"; done
      for item in "${files[@]}" "${privacy_files[@]}" "${dev_files[@]}" "${security_files[@]}"; do plan_add_file "$item"; done
      for item in "${directories[@]}" "${privacy_directories[@]}" "${dev_directories[@]}" "${security_directories[@]}"; do plan_add_directory "$item"; done
      for item in "${commands[@]}" "${privacy_commands[@]}" "${dev_commands[@]}" "${security_commands[@]}"; do plan_add_command "$item"; done
      for item in "${prereqs[@]}" "${privacy_prereqs[@]}" "${dev_prereqs[@]}" "${security_prereqs[@]}"; do plan_add_prereq "$item"; done
      for item in "${notes[@]}" "${privacy_notes[@]}" "${dev_notes[@]}" "${security_notes[@]}"; do plan_add_note "$item"; done
      ;;
    *)
      die "Unknown plan preset: $preset"
      ;;
  esac
}

core_plan() {
  local preset="${1:-minimal}"
  local item kind src dest
  local package_lines=()
  local directory_lines=()
  local file_lines=()
  local command_lines=()
  local prereq_lines=()
  local note_lines=()

  plan_collect "$preset"

  printf '# Forge plan: %s\n' "$preset"
  printf '\nNo changes are made by this command. Use `./forge --dry-run install %s` for a command-level preview.\n' "$preset"

  for item in "${PLAN_PACKAGES[@]}"; do
    package_lines+=("- $item ($(plan_package_status "$item"))")
  done

  for item in "${PLAN_DIRECTORIES[@]}"; do
    if [[ -d "$item" ]]; then
      directory_lines+=("- $item (exists)")
    else
      directory_lines+=("- $item (create)")
    fi
  done

  for item in "${PLAN_FILES[@]}"; do
    IFS='|' read -r kind src dest <<<"$item"
    file_lines+=("- $dest ($(plan_file_status "$item"))")
  done

  for item in "${PLAN_COMMANDS[@]}"; do
    command_lines+=("- $item")
  done

  for item in "${PLAN_PREREQS[@]}"; do
    prereq_lines+=("- $item")
  done

  for item in "${PLAN_NOTES[@]}"; do
    note_lines+=("- $item")
  done

  plan_print_section "APT packages" "${package_lines[@]}"
  plan_print_section "Directories" "${directory_lines[@]}"
  plan_print_section "Managed files" "${file_lines[@]}"
  plan_print_section "External commands" "${command_lines[@]}"
  plan_print_section "Prerequisites and optional tools" "${prereq_lines[@]}"
  plan_print_section "Notes" "${note_lines[@]}"
}
