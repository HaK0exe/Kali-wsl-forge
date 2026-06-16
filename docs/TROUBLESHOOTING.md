# Troubleshooting

## `starship` is not found

Install Starship separately, then rerun:

```bash
./forge install shell
```

## Tor does not start

If systemd is disabled in WSL, start Tor manually:

```bash
sudo service tor start
```

## `pnpm` is not available

Ensure Node.js is active through nvm, then rerun:

```bash
./forge install dev
```

## ProjectDiscovery tools are skipped

Install Go, then rerun:

```bash
./forge install security
```
