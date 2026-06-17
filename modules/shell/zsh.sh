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

  if is_dry_run; then
    dry_run "write zsh loader: $loader"
  else
    cat >"$loader.tmp" <<'EOF'
# kali-wsl-forge zsh loader
for module in "$HOME"/.config/kali-wsl-forge/zsh/modules/*.zsh; do
  [ -r "$module" ] && source "$module"
done
unset module
EOF
    copy_file "$loader.tmp" "$loader"
    rm -f "$loader.tmp"
    manifest_record "generated-file" "kali-wsl-forge:zsh-loader" "$loader"
  fi

  if [[ ! -f "$zshrc" ]] || ! grep -q '# >>> kali-wsl-forge >>>' "$zshrc"; then
    local backup=""
    if [[ -f "$zshrc" ]]; then
      backup="$(backup_path "$zshrc")"
    else
      if is_dry_run; then
        dry_run "create file: $zshrc"
      else
        printf '# ~/.zshrc\n' >"$zshrc"
      fi
    fi
    if is_dry_run; then
      [[ -n "$backup" ]] && dry_run "back up existing path: $zshrc -> $backup"
      dry_run "append forge-managed shell loader to: $zshrc"
    else
      {
        printf '\n# >>> kali-wsl-forge >>>\n'
        printf '[ -r "$HOME/.config/kali-wsl-forge/zsh/init.zsh" ] && source "$HOME/.config/kali-wsl-forge/zsh/init.zsh"\n'
        printf '# <<< kali-wsl-forge <<<\n'
      } >>"$zshrc"
      [[ -n "$backup" ]] && log "Backup created: $backup"
    fi
  fi

  if [[ -f "$zshrc" ]] && grep -q '# >>> kali-wsl-forge >>>' "$zshrc"; then
    manifest_record "managed-block" "kali-wsl-forge:zsh-loader" "$zshrc"
  fi

  if command -v zsh >/dev/null 2>&1 && [[ "${SHELL:-}" != "$(command -v zsh)" ]]; then
    warn "Zsh is installed. Change the default shell manually with: chsh -s $(command -v zsh)"
  fi

  success "Zsh configuration is ready"
}
