#!/usr/bin/env bash
# Node.js from the official nodejs.org tarball, pinned to an exact version and checksum-verified.
# Requires: NODE_VERSION (e.g. 26.15.1)
set -euo pipefail
: "${NODE_VERSION:?NODE_VERSION is required (e.g. 26.15.1)}"

case "$(dpkg --print-architecture)" in
    amd64) arch=x64 ;;
    arm64) arch=arm64 ;;
    *) echo "unsupported architecture: $(dpkg --print-architecture)" >&2; exit 1 ;;
esac

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends ca-certificates curl libatomic1 xz-utils
rm -rf /var/lib/apt/lists/*

file="node-v${NODE_VERSION}-linux-${arch}.tar.xz"
base="https://nodejs.org/dist/v${NODE_VERSION}"

tmp="$(mktemp -d)"
cd "$tmp"
curl -fsSLO "${base}/${file}"
curl -fsSLO "${base}/SHASUMS256.txt"
grep " ${file}\$" SHASUMS256.txt | sha256sum -c -
tar -xJf "${file}" -C /usr/local --strip-components=1 --no-same-owner \
    --exclude='*/CHANGELOG.md' --exclude='*/LICENSE' --exclude='*/README.md'
cd /
rm -rf "$tmp"

node --version
npm --version
