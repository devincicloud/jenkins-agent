#!/usr/bin/env bash
# Smoke test for the base image (also sourced by the php and node tests).
set -euo pipefail

echo "== user";       id; test "$(id -un)" = jenkins
echo "== java";       java -version 2>&1
echo "== agent";      java -jar /usr/share/jenkins/agent.jar -version; test -x /usr/local/bin/jenkins-agent
echo "== git";        git --version; git lfs version
echo "== ssh";        ssh -V 2>&1
echo "== docker";     docker --version; docker buildx version; docker compose version
echo "== kustomize";  kustomize version
