# Contributing

Thanks for improving `kali-wsl-forge`.

## Principles

- Keep scripts idempotent and safe to rerun.
- Back up user files before overwriting them.
- Do not add commands that run scans or mutate system networking without explicit user action.
- Keep modules small and easy to read.
- Prefer user-level installs over global mutation.

## Commit Style

Use Conventional Commits:

- `feat: add proxychains module`
- `fix: preserve existing zshrc content`
- `docs: clarify dev preset`
- `test: add install preset coverage`
- `ci: add shell formatting check`

## Checks

Run before opening a pull request:

```bash
bash -n install.sh forge
bash -n $(find lib modules bin -type f)
shellcheck install.sh forge lib/*.sh modules/*/*.sh bin/*
shfmt -d install.sh forge lib modules bin
```

## Pull Requests

Describe the behavior change, safety impact, and validation performed. Include docs updates for user-visible changes.
