# Codex

The dev preset copies Codex profile examples into `~/.codex/`:

- `config.toml`
- `dev.config.toml`
- `read-only.config.toml`
- `install.config.toml`

The project does not install Codex with `sudo npm`. Use your normal user-level package workflow.

Zsh aliases are provided when `codex` is available:

```bash
codex-readonly
codex-dev
codex-install
```
