#!/usr/bin/env bats

setup() {
  REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
  TMP_HOME="$BATS_TEST_TMPDIR/home"
  mkdir -p "$TMP_HOME"
}

@test "install entrypoint parses" {
  bash -n install.sh
}

@test "install entrypoint supports dry-run without mutating HOME" {
  run env HOME="$TMP_HOME" "$REPO_ROOT/install.sh" --dry-run minimal

  [[ "$status" -eq 0 ]]
  [[ "$output" == *"Dry-run enabled"* ]]
  [[ "$output" == *"dry-run: create directory: $TMP_HOME/tools"* ]]
  [[ ! -e "$TMP_HOME/tools" ]]
  [[ ! -e "$TMP_HOME/.zshrc" ]]
  [[ ! -e "$TMP_HOME/.local/bin/tools-check" ]]
}

@test "plan reports preset actions without mutating HOME" {
  run env HOME="$TMP_HOME" "$REPO_ROOT/forge" plan minimal

  [[ "$status" -eq 0 ]]
  [[ "$output" == *"# Forge plan: minimal"* ]]
  [[ "$output" == *"## APT packages"* ]]
  [[ "$output" == *"## Managed files"* ]]
  [[ "$output" == *"$TMP_HOME/.zshrc (create with managed block)"* ]]
  [[ ! -e "$TMP_HOME/.zshrc" ]]
  [[ ! -e "$TMP_HOME/.config" ]]
}

@test "plan rejects unknown presets" {
  run "$REPO_ROOT/forge" plan unknown

  [[ "$status" -ne 0 ]]
  [[ "$output" == *"Unknown preset: unknown"* ]]
}

@test "manifest reports missing manifest clearly" {
  run env HOME="$TMP_HOME" "$REPO_ROOT/forge" manifest

  [[ "$status" -eq 0 ]]
  [[ "$output" == *"No manifest found"* ]]
}

@test "manifest verify detects changed managed files" {
  run env HOME="$TMP_HOME" "$REPO_ROOT/forge" install shell
  [[ "$status" -eq 0 ]]

  printf '\n# user edit\n' >>"$TMP_HOME/.config/starship.toml"

  run env HOME="$TMP_HOME" "$REPO_ROOT/forge" manifest verify
  [[ "$status" -ne 0 ]]
  [[ "$output" == *"[modified]"* ]]
  [[ "$output" == *"$TMP_HOME/.config/starship.toml"* ]]
}

@test "cli exposes focused help, presets, and version" {
  run "$REPO_ROOT/forge" help install
  [[ "$status" -eq 0 ]]
  [[ "$output" == *"Usage:"* ]]
  [[ "$output" == *"install minimal|shell|privacy|dev|security|full"* ]]

  run "$REPO_ROOT/forge" presets
  [[ "$status" -eq 0 ]]
  [[ "$output" == *"minimal"* ]]
  [[ "$output" == *"security"* ]]

  run "$REPO_ROOT/forge" version
  [[ "$status" -eq 0 ]]
  [[ "$output" == kali-wsl-forge\ * ]]
}

@test "status supports text and json output" {
  run env HOME="$TMP_HOME" "$REPO_ROOT/forge" status shell
  [[ "$status" -eq 0 ]]
  [[ "$output" == *"# Forge status: shell"* ]]
  [[ "$output" == *"## commands"* ]]

  run env HOME="$TMP_HOME" "$REPO_ROOT/forge" status dev --json
  [[ "$status" -eq 0 ]]
  [[ "$output" == *'"preset":"dev"'* ]]
  [[ "$output" == *'"checks"'* ]]
}

@test "cli rejects unexpected arguments" {
  run "$REPO_ROOT/forge" manifest extra

  [[ "$status" -ne 0 ]]
  [[ "$output" == *"Usage: ./forge manifest [show|verify]"* ]]
}

@test "global no-input keeps conservative uninstall default" {
  zshrc="$TMP_HOME/.zshrc"
  cat >"$zshrc" <<'EOF'
# >>> kali-wsl-forge >>>
[ -r "$HOME/.config/kali-wsl-forge/zsh/init.zsh" ] && source "$HOME/.config/kali-wsl-forge/zsh/init.zsh"
# <<< kali-wsl-forge <<<
EOF

  run env HOME="$TMP_HOME" "$REPO_ROOT/forge" --no-input uninstall

  [[ "$status" -eq 0 ]]
  grep -F '# >>> kali-wsl-forge >>>' "$zshrc"
}

@test "uninstall keeps the managed zsh block when the default answer is used" {
  zshrc="$TMP_HOME/.zshrc"
  cat >"$zshrc" <<'EOF'
# before
# >>> kali-wsl-forge >>>
[ -r "$HOME/.config/kali-wsl-forge/zsh/init.zsh" ] && source "$HOME/.config/kali-wsl-forge/zsh/init.zsh"
# <<< kali-wsl-forge <<<
# after
EOF

  run bash -c 'printf "\n" | HOME="$1" "$2/forge" uninstall' _ "$TMP_HOME" "$REPO_ROOT"

  [[ "$status" -eq 0 ]]
  grep -F '# >>> kali-wsl-forge >>>' "$zshrc"
  grep -F '# <<< kali-wsl-forge <<<' "$zshrc"
  grep -F '# before' "$zshrc"
  grep -F '# after' "$zshrc"

  shopt -s nullglob
  backups=("$zshrc".bak.*)
  [[ "${#backups[@]}" -eq 0 ]]
}

@test "dry-run uninstall reports managed zsh block without changing it" {
  zshrc="$TMP_HOME/.zshrc"
  cat >"$zshrc" <<'EOF'
# before
# >>> kali-wsl-forge >>>
[ -r "$HOME/.config/kali-wsl-forge/zsh/init.zsh" ] && source "$HOME/.config/kali-wsl-forge/zsh/init.zsh"
# <<< kali-wsl-forge <<<
# after
EOF

  run env HOME="$TMP_HOME" "$REPO_ROOT/forge" --dry-run uninstall

  [[ "$status" -eq 0 ]]
  [[ "$output" == *"dry-run: remove forge-managed shell loader"* ]]
  grep -F '# >>> kali-wsl-forge >>>' "$zshrc"
  grep -F '# after' "$zshrc"

  shopt -s nullglob
  backups=("$zshrc".bak.*)
  [[ "${#backups[@]}" -eq 0 ]]
}

@test "new-target sanitizes names and creates the expected workspace tree" {
  run env HOME="$TMP_HOME" "$REPO_ROOT/bin/new-target" "../../etc/passwd:prod west"

  expected="$TMP_HOME/lab/targets/..-..-etc-passwd-prod-west"
  [[ "$status" -eq 0 ]]
  [[ "$output" == "$expected" ]]
  [[ -d "$expected/notes" ]]
  [[ -d "$expected/evidence" ]]
  [[ -d "$expected/reports" ]]
  [[ -f "$expected/notes/README.md" ]]
  [[ ! -e "$TMP_HOME/etc" ]]
}
