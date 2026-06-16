#!/usr/bin/env bash
set -euo pipefail

core_packages_install() {
  apt_install \
    ca-certificates \
    curl \
    git \
    jq \
    less \
    openssh-client \
    unzip \
    vim \
    wget \
    xz-utils \
    zsh
}
