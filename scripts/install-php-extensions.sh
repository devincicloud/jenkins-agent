#!/usr/bin/env bash
# PHP extensions for the php image, using mlocati/php-extension-installer.
# Bundled extensions follow the PHP version. Pin PECL extensions here (e.g. redis-6.3.0).
# Already built into php:*-cli: curl mbstring xml dom sqlite3 pdo_sqlite opcache sodium ...
set -euo pipefail

install-php-extensions \
    gd \
    pcntl \
    zip

# CI-friendly CLI defaults: no memory cap (phpunit/static analysis), UTC timezone.
cat > "$PHP_INI_DIR/conf.d/zz-ci.ini" <<'INI'
memory_limit = -1
date.timezone = UTC
INI

php -m
