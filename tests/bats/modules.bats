#!/usr/bin/env bats

@test "modules parse" {
  bash -n modules/core/check.sh modules/core/folders.sh modules/core/packages.sh
  bash -n modules/shell/zsh.sh modules/shell/starship.sh
  bash -n modules/privacy/tor.sh modules/privacy/proxychains.sh
  bash -n modules/dev/node.sh modules/dev/pnpm.sh modules/dev/codex.sh
  bash -n modules/security/base-tools.sh modules/security/projectdiscovery.sh
}
