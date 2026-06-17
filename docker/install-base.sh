#!/usr/bin/env bash
set -euo pipefail

apt-get update
apt-get install -y --no-install-recommends \
  bash \
  ca-certificates \
  coreutils \
  curl \
  dnsutils \
  fd-find \
  findutils \
  fzf \
  gawk \
  git \
  git-lfs \
  gnupg \
  grep \
  iproute2 \
  jq \
  less \
  lsof \
  nano \
  netcat-openbsd \
  openssh-client \
  procps \
  psmisc \
  ripgrep \
  rsync \
  sed \
  tar \
  tree \
  unzip \
  vim \
  wget \
  xz-utils \
  zip \
  zsh \
  zstd

mkdir -p /opt/corepack /opt/pipx /root/.cache /root/.local/bin /usr/local/bin /workspace

curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
apt-get install -y --no-install-recommends nodejs

python -m pip install --no-cache-dir --upgrade pip setuptools wheel
python -m pip install --no-cache-dir \
  uv==0.5.31 \
  pipx==1.7.1 \
  yq==3.4.3

corepack enable
corepack prepare pnpm@10.12.1 --activate
corepack prepare yarn@4.9.2 --activate

if command -v fdfind >/dev/null 2>&1 && ! command -v fd >/dev/null 2>&1; then
  ln -s /usr/bin/fdfind /usr/local/bin/fd
fi

apt-get clean
rm -rf /var/lib/apt/lists/*
