#!/usr/bin/env bats

setup() {
  REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
  TMP_HOME="$BATS_TEST_TMPDIR/home"
  mkdir -p "$TMP_HOME"
}

@test "modules parse" {
  bash -n modules/core/check.sh modules/core/folders.sh modules/core/packages.sh modules/core/plan.sh modules/core/status.sh
  bash -n modules/shell/zsh.sh modules/shell/starship.sh
  bash -n modules/privacy/tor.sh modules/privacy/proxychains.sh
  bash -n modules/dev/node.sh modules/dev/pnpm.sh modules/dev/codex.sh
  bash -n modules/security/base-tools.sh modules/security/projectdiscovery.sh
}

@test "shell_zsh_install appends the managed zsh block only once" {
  export HOME="$TMP_HOME"
  export ROOT_DIR="$REPO_ROOT"
  export SHELL=/bin/sh
  printf '# user zshrc\nalias ll="ls -la"\n' >"$HOME/.zshrc"

  source "$REPO_ROOT/lib/log.sh"
  source "$REPO_ROOT/lib/backup.sh"
  source "$REPO_ROOT/lib/manifest.sh"
  source "$REPO_ROOT/lib/fs.sh"
  source "$REPO_ROOT/modules/shell/zsh.sh"

  shell_zsh_install
  shell_zsh_install

  [[ -f "$HOME/.config/kali-wsl-forge/zsh/init.zsh" ]]
  [[ "$(grep -c '# >>> kali-wsl-forge >>>' "$HOME/.zshrc")" -eq 1 ]]
  [[ "$(grep -c '# <<< kali-wsl-forge <<<' "$HOME/.zshrc")" -eq 1 ]]
  grep -F 'alias ll="ls -la"' "$HOME/.zshrc"
  grep -F 'managed-block' "$HOME/.local/state/kali-wsl-forge/manifest.tsv"
  grep -F "$HOME/.zshrc" "$HOME/.local/state/kali-wsl-forge/manifest.tsv"

  shopt -s nullglob
  backups=("$HOME/.zshrc".bak.*)
  [[ "${#backups[@]}" -eq 1 ]]
  grep -F 'alias ll="ls -la"' "${backups[0]}"
}

@test "shell_zsh_install dry-run reports work without creating files" {
  export HOME="$TMP_HOME"
  export ROOT_DIR="$REPO_ROOT"
  export SHELL=/bin/sh
  export FORGE_DRY_RUN=1

  source "$REPO_ROOT/lib/log.sh"
  source "$REPO_ROOT/lib/backup.sh"
  source "$REPO_ROOT/lib/manifest.sh"
  source "$REPO_ROOT/lib/fs.sh"
  source "$REPO_ROOT/modules/shell/zsh.sh"

  run shell_zsh_install

  [[ "$status" -eq 0 ]]
  [[ "$output" == *"dry-run: write zsh loader"* ]]
  [[ "$output" == *"dry-run: append forge-managed shell loader"* ]]
  [[ ! -e "$HOME/.zshrc" ]]
  [[ ! -e "$HOME/.config/kali-wsl-forge/zsh/init.zsh" ]]
  [[ ! -e "$HOME/.local/state/kali-wsl-forge/manifest.tsv" ]]
}
