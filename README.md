# kali-wsl-forge

`kali-wsl-forge` is a small, maintainable CLI toolkit for preparing a fresh Kali Linux WSL2 environment.

It configures a clean folder layout, modular Zsh, Starship, Tor and ProxyChains, helper commands, developer tooling profiles, Kali lab tools, and ProjectDiscovery tooling. It is designed to be readable, idempotent, and safe to rerun.

## Safety

This project does not run network scans, does not edit `/etc/wsl.conf`, does not install `kali-linux-everything`, and does not use `sudo npm`.

The installer creates timestamped backups before replacing user files. Uninstall is conservative and does not remove packages or user data.

Use this toolkit only on systems and targets you own or are explicitly authorized to test.

## Install

```bash
git clone https://github.com/your-org/kali-wsl-forge.git
cd kali-wsl-forge
./install.sh minimal
```

`install.sh` is a convenience entry point. The main CLI is `./forge`.

## Usage

```bash
./forge check
./forge doctor
./forge install minimal
./forge install shell
./forge install privacy
./forge install dev
./forge install security
./forge install full
./forge uninstall
./forge help
```

## Presets

| Preset | Includes |
| --- | --- |
| `minimal` | checks, folders, base packages, Zsh, Starship config, helper scripts |
| `shell` | Zsh modules and Starship config |
| `privacy` | Tor, ProxyChains user config, privacy helper scripts |
| `dev` | nvm-aware Node setup, pnpm through Corepack, Codex configs |
| `security` | selected Kali lab tools and ProjectDiscovery install helpers |
| `full` | `minimal` + `privacy` + `dev` + `security` |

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
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) and [CONTRIBUTING.md](CONTRIBUTING.md).
