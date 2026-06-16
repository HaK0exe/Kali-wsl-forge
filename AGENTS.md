# Agent Notes

This repository is a Bash-first CLI toolkit for Kali Linux on WSL2.

Rules for automated contributors:

- Do not run network scans.
- Do not edit `/etc/wsl.conf`.
- Do not install `kali-linux-everything`.
- Do not use `sudo npm`.
- Preserve idempotency and backups before overwriting user files.
- Run syntax checks and ShellCheck when available.
