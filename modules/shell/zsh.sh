#!/usr/bin/env bash
set -euo pipefail
# shellcheck disable=SC2154

shell_zsh_install() {
  local forge_zsh_dir="$HOME/.config/kali-wsl-forge/zsh"
  local loader="$forge_zsh_dir/init.zsh"
  local zshrc="$HOME/.zshrc"
  local module

  ensure_dir "$forge_zsh_dir/modules"

  for module in "$ROOT_DIR"/config/zsh/modules/*.zsh; do
    copy_file "$module" "$forge_zsh_dir/modules/$(basename "$module")"
  done

  cat >"$loader.tmp" <<'EOF'
# kali-wsl-forge zsh loader
for module in "$HOME"/.config/kali-wsl-forge/zsh/modules/*.zsh; do
  [ -r "$module" ] && source "$module"
done
unset module
EOF
  copy_file "$loader.tmp" "$loader"
  rm -f "$loader.tmp"

  if [[ ! -f "$zshrc" ]]; then
    printf '# ~/.zshrc\n' >"$zshrc"
  fi

  if ! grep -q '# >>> kali-wsl-forge >>>' "$zshrc"; then
    local backup
    backup="$(backup_path "$zshrc")"
    {
      printf '\n# >>> kali-wsl-forge >>>\n'
      printf '[ -r "$HOME/.config/kali-wsl-forge/zsh/init.zsh" ] && source "$HOME/.config/kali-wsl-forge/zsh/init.zsh"\n'
      printf '# <<< kali-wsl-forge <<<\n'
    } >>"$zshrc"
    log "Backup created: $backup"
  fi

  if command -v zsh >/dev/null 2>&1 && [[ "${SHELL:-}" != "$(command -v zsh)" ]]; then
    warn "Zsh is installed. Change the default shell manually with: chsh -s $(command -v zsh)"
  fi

  success "Zsh configuration is ready"
}
