#!/usr/bin/env bash
# Smoke test for the php image. Usage: smoke-php.sh <expected PHP_VERSION>
set -euo pipefail
expected="${1:?expected php version required}"

"$(dirname "$0")/smoke-base.sh"

echo "== php"; php --version; test "$(php -r 'echo PHP_VERSION;')" = "${expected}"
echo "== extensions"
modules="$(php -m)"
for ext in curl gd mbstring pdo_sqlite sqlite3 xml zip "Zend OPcache"; do
    grep -qx "$ext" <<<"$modules" || { echo "missing extension: $ext" >&2; exit 1; }
    echo "  ok $ext"
done
echo "== composer"; composer --version
