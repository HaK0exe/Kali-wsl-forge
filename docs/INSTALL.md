# Install

Clone the repository and run a preset:

```bash
git clone https://github.com/your-org/kali-wsl-forge.git
cd kali-wsl-forge
./install.sh minimal
```

Equivalent CLI command:

```bash
./forge install minimal
```

The installer may ask for `sudo` only for APT package installation or service management. It does not edit `/etc/wsl.conf`.

## CLI help

List presets and command-specific help:

```bash
./forge presets
./forge help install
./forge help doctor
./forge version
```

Forge validates command arguments strictly. Unexpected extra arguments fail instead of being ignored.

Useful global flags:

```bash
./forge --dry-run install minimal
./forge --no-input uninstall
./forge --yes uninstall
./forge --quiet --dry-run install shell
```

## Plan

Use `plan` before installing to see the expected package, file, directory, command, prerequisite, and note summary for a preset:

```bash
./forge plan minimal
./forge plan security
./forge plan full
```

`plan` does not change the system. It is a concise decision aid; use `--dry-run install` when you need a command-level preview of the installer flow.

## Dry run

Preview install or uninstall actions without changing files, packages, services, Go tools, or Corepack state:

```bash
./forge --dry-run install minimal
./forge --dry-run install full
./install.sh --dry-run minimal
./forge -n uninstall
```

Dry-run mode still performs environment and package presence checks so the report reflects the current machine, but it does not run privileged package or service commands.

## Preset checks

Use `status` for a passive diagnostic report:

```bash
./forge status full
./forge status dev --json
```

Use `doctor` with a preset name to validate only the tools expected for that preset:

```bash
./forge doctor minimal
./forge doctor shell
./forge doctor privacy
./forge doctor dev
./forge doctor security
./forge doctor full
```

This keeps partial installs understandable. For example, a shell-only environment should not report missing ProjectDiscovery tools unless `security` or `full` is checked.

## WSL and systemd

Forge detects WSL and whether systemd is already active. It never enables systemd by editing `/etc/wsl.conf`.

If systemd is active, the privacy preset can manage Tor with `systemctl`. If systemd is not active, the preset installs the Tor package and leaves service startup to the user.

## Dev preset

The dev preset expects `nvm` to be installed by the user. When Node.js is available, it enables pnpm through Corepack.

The default pnpm version is pinned in `config/tools.lock` for deterministic installs. Override it by setting `FORGE_PNPM_VERSION`:

```bash
FORGE_PNPM_VERSION=9.15.4 ./forge install dev
```

Without `FORGE_PNPM_VERSION`, the preset activates the repository's pinned default.

## Security preset

The security preset installs selected Kali lab packages, including `libpcap-dev`, then installs ProjectDiscovery tools through Go module paths pinned in `config/tools.lock`:

```text
github.com/projectdiscovery/dnsx/cmd/dnsx
github.com/projectdiscovery/httpx/cmd/httpx
github.com/projectdiscovery/naabu/v2/cmd/naabu
github.com/projectdiscovery/nuclei/v3/cmd/nuclei
github.com/projectdiscovery/subfinder/v2/cmd/subfinder
```

Go installs these tools into the standard user Go binary directory, normally `~/go/bin`.

## Reruns

Install presets are designed to be rerun. Existing matching files are left unchanged. Changed user files are backed up with a `.bak.YYYYMMDD-HHMMSS` suffix before replacement.
