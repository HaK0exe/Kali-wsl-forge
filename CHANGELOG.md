# Changelog

All notable changes to this project will be documented in this file.

The format follows Keep a Changelog and this project uses Semantic Versioning.

## [Unreleased]

### Added

- Global `--dry-run`/`-n` mode for install and uninstall previews without filesystem, package, service, Go, or Corepack mutation.
- `forge plan <preset>` for concise preset summaries before install.
- `forge manifest verify` plus a TSV manifest for tracked managed files and shell blocks.
- `forge status <preset> [--json]` for passive diagnostics.
- `config/tools.lock` for pinned pnpm and ProjectDiscovery install references.
- Focused CLI help, strict argument validation, `forge presets`, and `forge version`.
- Preset-scoped `doctor` and `tools-check` checks.
- Bats coverage for dry-run behavior, file backups, Zsh loader idempotency, conservative uninstall behavior, and target name sanitization.

### Changed

- ProjectDiscovery installs now use official versioned Go module paths where required.
- The security preset installs `libpcap-dev` for tools such as `naabu`.
- pnpm activation through Corepack now uses a pinned default version with `FORGE_PNPM_VERSION` override support.
- CI now runs the Bats suite.

### Fixed

- Avoid noisy or misleading backup output when creating or removing forge-managed Zsh configuration.

## [0.1.0] - 2026-06-16

### Added

- Initial CLI with `check`, `doctor`, `install`, `uninstall`, and `help`.
- Modular install presets for shell, privacy, dev, and security setup.
- Zsh modules, Starship config, ProxyChains template, Codex config profiles.
- Helper scripts for status, private sessions, trace cleanup, target folders, and tool checks.
- Documentation, issue templates, CI, Scorecard, release workflow, and Dependabot.
