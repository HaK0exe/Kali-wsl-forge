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

## Reruns

Install presets are designed to be rerun. Existing matching files are left unchanged. Changed user files are backed up with a `.bak.YYYYMMDD-HHMMSS` suffix before replacement.
