#!/usr/bin/env bash
# Run a smoke test inside an image without needing bind mounts.
# Usage: tests/run.sh <image> <base|php|node> [expected version] [platform]
set -euo pipefail
image="${1:?image required}"; name="${2:?base|php|node required}"; version="${3:-}"; platform="${4:-}"

COPYFILE_DISABLE=1 tar --no-xattrs -C "$(dirname "$0")" -c . | docker run --rm -i ${platform:+--platform "$platform"} --entrypoint bash "$image" \
    -c 'mkdir -p /tmp/tests && tar -x -C /tmp/tests && exec /tmp/tests/smoke-'"$name"'.sh '"$version"
