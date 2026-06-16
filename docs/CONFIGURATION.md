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
