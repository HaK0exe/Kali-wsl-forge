# Architecture

`install.sh` is a thin entry point that delegates to `./forge install <preset>`.

`forge` is the real CLI. It loads shared libraries from `lib/` and calls focused modules from `modules/`.

## Libraries

- `log.sh`: user-facing output helpers
- `os.sh`: Kali, WSL, systemd, user, and home detection
- `fs.sh`: directory creation, file copy, executable install
- `backup.sh`: timestamped backups
- `apt.sh`: idempotent APT wrapper
- `prompt.sh`: confirmation helper

## Modules

Modules expose one function named by domain, for example `shell_zsh_install`. Modules should not execute work at source time.

## Config

Static configuration lives under `config/` and is copied into user-owned locations by modules.
