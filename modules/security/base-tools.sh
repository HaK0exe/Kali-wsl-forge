#!/usr/bin/env bash
set -euo pipefail

security_base_tools_install() {
  apt_install \
    dnsutils \
    file \
    gobuster \
    iproute2 \
    libpcap-dev \
    netcat-traditional \
    nmap \
    ripgrep \
    sqlmap \
    tmux \
    whois

  success "Base Kali lab tools are ready"
}
