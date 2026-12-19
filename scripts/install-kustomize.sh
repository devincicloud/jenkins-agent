#!/usr/bin/env bash
# kustomize from the official GitHub release, checksum-verified.
# Requires: KUSTOMIZE_VERSION (e.g. 5.8.3)
set -euo pipefail
: "${KUSTOMIZE_VERSION:?KUSTOMIZE_VERSION is required}"

arch="$(dpkg --print-architecture)"
file="kustomize_v${KUSTOMIZE_VERSION}_linux_${arch}.tar.gz"
base="https://github.com/kubernetes-sigs/kustomize/releases/download/kustomize%2Fv${KUSTOMIZE_VERSION}"

tmp="$(mktemp -d)"
cd "$tmp"
curl -fsSLO "${base}/${file}"
curl -fsSLO "${base}/checksums.txt"
grep " ${file}\$" checksums.txt | sha256sum -c -
tar -xzf "${file}" -C /usr/local/bin kustomize
chmod 0755 /usr/local/bin/kustomize
cd /
rm -rf "$tmp"

kustomize version
