#!/usr/bin/env bats

setup() {
  REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
  TMP_HOME="$BATS_TEST_TMPDIR/home"
  mkdir -p "$TMP_HOME"
  export HOME="$TMP_HOME"
}

@test "libraries parse" {
  bash -n lib/log.sh lib/os.sh lib/fs.sh lib/backup.sh lib/manifest.sh lib/apt.sh lib/tools-lock.sh lib/prompt.sh
}

@test "tools_lock_get reads pinned tool versions" {
  export ROOT_DIR="$REPO_ROOT"
  source "$REPO_ROOT/lib/tools-lock.sh"

  [[ "$(tools_lock_get pnpm fallback)" == "9.15.4" ]]
  [[ "$(tools_lock_get missing.key fallback)" == "fallback" ]]
}

@test "copy_file backs up an existing different destination before overwriting" {
  source "$REPO_ROOT/lib/log.sh"
  source "$REPO_ROOT/lib/backup.sh"
  source "$REPO_ROOT/lib/manifest.sh"
  source "$REPO_ROOT/lib/fs.sh"

  src="$BATS_TEST_TMPDIR/source.conf"
  dest="$BATS_TEST_TMPDIR/config/output.conf"
  mkdir -p "$(dirname "$dest")"
  printf 'old-value\n' >"$dest"
  printf 'new-value\n' >"$src"

  copy_file "$src" "$dest"

  [[ "$(cat "$dest")" == "new-value" ]]
  grep -F "$dest" "$TMP_HOME/.local/state/kali-wsl-forge/manifest.tsv"
  shopt -s nullglob
  backups=("$dest".bak.*)
  [[ "${#backups[@]}" -eq 1 ]]
  [[ "$(cat "${backups[0]}")" == "old-value" ]]
}

@test "copy_file leaves identical destination unchanged without a backup" {
  source "$REPO_ROOT/lib/log.sh"
  source "$REPO_ROOT/lib/backup.sh"
  source "$REPO_ROOT/lib/manifest.sh"
  source "$REPO_ROOT/lib/fs.sh"

  src="$BATS_TEST_TMPDIR/source.conf"
  dest="$BATS_TEST_TMPDIR/config/output.conf"
  mkdir -p "$(dirname "$dest")"
  printf 'same-value\n' >"$src"
  cp "$src" "$dest"

  copy_file "$src" "$dest"

  [[ "$(cat "$dest")" == "same-value" ]]
  grep -F "$dest" "$TMP_HOME/.local/state/kali-wsl-forge/manifest.tsv"
  shopt -s nullglob
  backups=("$dest".bak.*)
  [[ "${#backups[@]}" -eq 0 ]]
}

@test "copy_file dry-run reports overwrite without mutating destination" {
  source "$REPO_ROOT/lib/log.sh"
  source "$REPO_ROOT/lib/backup.sh"
  source "$REPO_ROOT/lib/manifest.sh"
  source "$REPO_ROOT/lib/fs.sh"

  export FORGE_DRY_RUN=1
  src="$BATS_TEST_TMPDIR/source.conf"
  dest="$BATS_TEST_TMPDIR/config/output.conf"
  mkdir -p "$(dirname "$dest")"
  printf 'old-value\n' >"$dest"
  printf 'new-value\n' >"$src"

  run copy_file "$src" "$dest"

  [[ "$status" -eq 0 ]]
  [[ "$output" == *"dry-run: back up existing path"* ]]
  [[ "$output" == *"dry-run: install file: $src -> $dest"* ]]
  [[ "$(cat "$dest")" == "old-value" ]]
  shopt -s nullglob
  backups=("$dest".bak.*)
  [[ "${#backups[@]}" -eq 0 ]]
  [[ ! -e "$TMP_HOME/.local/state/kali-wsl-forge/manifest.tsv" ]]
}
