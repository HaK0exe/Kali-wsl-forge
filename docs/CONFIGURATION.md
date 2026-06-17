# Configuration

## Zsh

Forge installs modular Zsh files into:

```text
~/.config/kali-wsl-forge/zsh/modules/
```

It adds a managed loader block to `~/.zshrc` if missing. Existing `~/.zshrc` content is preserved.

## Starship

Starship configuration is copied to:

```text
~/.config/starship.toml
```

## ProxyChains

The user-level ProxyChains template is copied to:

```text
~/.config/kali-wsl-forge/proxychains/proxychains4.conf
```

Use it explicitly:

```bash
proxychains4 -f ~/.config/kali-wsl-forge/proxychains/proxychains4.conf curl https://check.torproject.org/
```

## Tor on WSL

Forge does not edit `/etc/wsl.conf` and does not enable systemd. Tor service handling depends on the WSL environment that already exists:

- with systemd active, Forge may use `systemctl enable --now tor`
- without systemd, Forge leaves startup manual and expects `sudo service tor start`

## pnpm and Corepack

The dev preset enables pnpm through Corepack after Node.js is available from nvm.

Forge pins a default pnpm version. Set `FORGE_PNPM_VERSION` to activate a different version:

```bash
FORGE_PNPM_VERSION=9.15.4 ./forge install dev
```

## ProjectDiscovery

ProjectDiscovery binaries are installed with `go install` into the normal Go user binary directory:

```text
~/go/bin
```

Keep `~/go/bin` on `PATH` for `subfinder`, `httpx`, `naabu`, `nuclei`, and `dnsx` to be discoverable by `doctor security` or `doctor full`.

Tool versions and Go module paths are pinned in:

```text
config/tools.lock
```

## Manifest

Forge records files and managed blocks it controls in:

```text
~/.local/state/kali-wsl-forge/manifest.tsv
```

Print it with:

```bash
./forge manifest
```

Verify tracked destinations with:

```bash
./forge manifest verify
```

The manifest is tab-separated with: type, source, destination, SHA-256 hash, and update timestamp. It is intended to support safer status and uninstall workflows.
