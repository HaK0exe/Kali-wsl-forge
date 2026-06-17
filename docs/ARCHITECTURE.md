# Architecture

`install.sh` is a thin entry point that delegates to `./forge install <preset>`.

`forge` is the real CLI. It loads shared libraries from `lib/` and calls focused modules from `modules/`.

## Libraries

- `log.sh`: user-facing output helpers
- `os.sh`: Kali, WSL, systemd, user, and home detection without mutating WSL configuration
- `fs.sh`: directory creation, file copy, executable install
- `backup.sh`: timestamped backups
- `manifest.sh`: tracked managed files and shell blocks
- `apt.sh`: idempotent APT wrapper
- `prompt.sh`: confirmation helper

Shared helpers respect `FORGE_DRY_RUN=1`. Modules should use `ensure_dir`, `copy_file`, `install_bin`, `apt_install`, `dry_run`, and `is_dry_run` instead of open-coding mutation so previews stay accurate and non-destructive.

Managed file writes should go through `copy_file` or `install_bin` so the manifest stays current. Generated or appended content, such as the Zsh loader block, should call `manifest_record` explicitly.

## Modules

Modules expose one function named by domain, for example `shell_zsh_install`. Modules should not execute work at source time.

Preset modules should be independently rerunnable. `./forge doctor <preset>` mirrors the install preset boundaries so validation can stay scoped to the modules a user selected.

`modules/core/plan.sh` owns preset-level planning. Keep it concise and side-effect free: it may inspect files and package presence, but it must not create directories, copy files, install packages, or start services.

The privacy module may manage Tor with systemd only when systemd is already active. It must not enable systemd or edit `/etc/wsl.conf`.

The security module installs selected base packages, including `libpcap-dev`, before installing ProjectDiscovery binaries from official Go module paths into the normal user Go binary directory.

The dev module should keep pnpm activation deterministic and configurable through Corepack, with `FORGE_PNPM_VERSION` as the user-facing version override.

## Config

Static configuration lives under `config/` and is copied into user-owned locations by modules.
