# kali-wsl-forge

`kali-wsl-forge` is a small, maintainable CLI toolkit for preparing a fresh Kali Linux WSL2 environment.

It configures a clean folder layout, modular Zsh, Starship, Tor and ProxyChains, helper commands, developer tooling profiles, Kali lab tools, and ProjectDiscovery tooling. It is designed to be readable, idempotent, and safe to rerun.

## Safety

This project does not run network scans, does not edit `/etc/wsl.conf`, does not install `kali-linux-everything`, and does not use `sudo npm`.

The installer creates timestamped backups before replacing user files. Uninstall is conservative and does not remove packages or user data.

Use this toolkit only on systems and targets you own or are explicitly authorized to test.

## Install

```bash
git clone https://github.com/HaK0exe/Kali-wsl-forge.git
cd kali-wsl-forge
./install.sh minimal
```

`install.sh` is a convenience entry point. The main CLI is `./forge`.

## Usage

Daily commands:

```bash
./forge check
./forge plan full
./forge status full
./forge manifest verify
./forge doctor minimal
./forge install minimal
./forge uninstall
```

Planning and diagnostics:

```bash
./forge plan minimal
./forge plan shell
./forge plan privacy
./forge plan dev
./forge plan security
./forge plan full
./forge manifest
./forge manifest verify
./forge status full
./forge status dev --json
./forge doctor minimal
./forge doctor shell
./forge doctor privacy
./forge doctor dev
./forge doctor security
./forge doctor full
```

Install presets:

```bash
./forge install minimal
./forge install shell
./forge install privacy
./forge install dev
./forge install security
./forge install full
```

CLI reference:

```bash
./forge presets
./forge version
./forge help install
```

`plan` summarizes expected packages, directories, managed files, external commands, prerequisites, and notes for a preset without changing the system.

`manifest` prints the files and managed blocks that Forge has recorded under `~/.local/state/kali-wsl-forge/manifest.tsv`; `manifest verify` checks whether tracked files are missing or modified.

`status` provides a passive diagnostic report for a preset. Add `--json` for machine-readable output.

`presets` prints the available install profiles. `help <command>` prints focused command help.

`doctor` accepts the same preset names as `install`, so checks can be scoped to the toolchain a user actually enabled.

Use `--dry-run` or `-n` before a command to preview install or uninstall actions without changing files, packages, services, Go tools, or Corepack state:

```bash
./forge --dry-run install full
./install.sh --dry-run minimal
./forge -n uninstall
```

For automation, use `--no-input` for conservative non-interactive defaults or `--yes` to accept supported confirmations.

## Presets

| Preset | Includes |
| --- | --- |
| `minimal` | checks, folders, base packages, Zsh, Starship config, helper scripts |
| `shell` | Zsh modules and Starship config |
| `privacy` | Tor, ProxyChains user config, privacy helper scripts; uses systemd only when already active |
| `dev` | nvm-aware Node setup, deterministic pnpm through configurable Corepack, Codex configs |
| `security` | selected Kali lab tools, `libpcap-dev`, and ProjectDiscovery install helpers using official Go module paths |
| `full` | `minimal` + `privacy` + `dev` + `security` |

## WSL and systemd

Forge detects Kali on WSL and whether systemd is already PID 1. It does not enable systemd for the user and never edits `/etc/wsl.conf`.

When systemd is active, services such as Tor can be enabled through `systemctl`. When systemd is not active, Forge leaves WSL configuration unchanged and prints the manual service command instead.

## Tooling Notes

ProjectDiscovery tools are installed from their official Go module paths into the standard Go user binary directory, normally `~/go/bin`. Ensure that directory is on `PATH` after installing the `security` preset.

The `security` preset includes `libpcap-dev` because tools such as `naabu` need packet capture headers during build or runtime setup.

The `dev` preset enables pnpm through Corepack. It uses the pinned default in `config/tools.lock`; set `FORGE_PNPM_VERSION` before running the preset to override it.

## Helper Commands

After `minimal`, scripts are installed into `~/.local/bin`:

- `kali-status`: environment status summary
- `tools-check`: check expected tools
- `private-session`: child shell with history disabled
- `clean-traces`: clears only forge session cache and thumbnails
- `new-target <name>`: creates a lab target workspace

## Development

```bash
bash -n install.sh forge
bash -n $(find lib modules bin -type f)
shellcheck install.sh forge lib/*.sh modules/*/*.sh bin/*
shfmt -d install.sh forge lib modules bin
bats tests/bats
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) and [CONTRIBUTING.md](CONTRIBUTING.md).
