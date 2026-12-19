#!/usr/bin/env bash
# Smoke test for the node image. Usage: smoke-node.sh <expected NODE_VERSION>
set -euo pipefail
expected="${1:?expected node version required}"

"$(dirname "$0")/smoke-base.sh"

echo "== node"; node --version; test "$(node --version)" = "v${expected}"
echo "== npm";  npm --version
node -e 'require("crypto").createHash("sha256"); console.log("node runtime ok")'
