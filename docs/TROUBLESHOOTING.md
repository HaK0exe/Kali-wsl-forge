# Troubleshooting

## `starship` is not found

Install Starship separately, then rerun:

```bash
./forge install shell
```

## Tor does not start

Forge does not modify `/etc/wsl.conf`, so it will not enable systemd for you.

If systemd is not active in WSL, start Tor manually:

```bash
sudo service tor start
```

If systemd is active, use the systemd unit:

```bash
sudo systemctl status tor
sudo systemctl enable --now tor
```

## `pnpm` is not available

Ensure Node.js is active through nvm, then rerun the dev preset:

```bash
./forge install dev
```

To pin a specific pnpm version through Corepack, set:

```bash
FORGE_PNPM_VERSION=9.15.4 ./forge install dev
```

## ProjectDiscovery tools are skipped

Install Go, ensure `~/go/bin` is on `PATH`, then rerun:

```bash
./forge install security
```

The security preset uses the official ProjectDiscovery Go module paths and includes `libpcap-dev`, which is needed by tools such as `naabu`.

## `doctor` reports missing tools

Run `doctor` for the preset you installed:

```bash
./forge doctor privacy
./forge doctor dev
./forge doctor security
```

`doctor full` expects every preset's tools to be present.
