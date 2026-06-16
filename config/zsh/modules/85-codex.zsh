if command -v codex >/dev/null 2>&1; then
  alias codex-readonly='codex --config "$HOME/.codex/read-only.config.toml"'
  alias codex-dev='codex --config "$HOME/.codex/dev.config.toml"'
  alias codex-install='codex --config "$HOME/.codex/install.config.toml"'
fi
