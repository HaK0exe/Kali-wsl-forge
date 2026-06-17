# Privacy

The privacy preset installs Tor and ProxyChains configuration. It does not guarantee anonymity and does not modify system-wide browser settings.

On WSL, Forge uses the systemd state it finds. If systemd is already active, Tor can be enabled and started through `systemctl`. If systemd is not active, Forge does not edit `/etc/wsl.conf`; start Tor manually when needed.

`private-session` starts a child shell with history disabled for that shell process.

`clean-traces` only clears forge session cache and thumbnail cache. It intentionally does not erase shell history, package logs, auth logs, or other forensic system records.

Use privacy tooling legally and with informed consent.
