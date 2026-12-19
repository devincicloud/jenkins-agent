#!/usr/bin/env bash
# Turns a non-Jenkins base image (e.g. php:*-cli) into a Jenkins inbound agent.
# Java, agent.jar, jenkins-agent and git-lfs are copied from the inbound-agent image in the
# Dockerfile; this script adds the OS packages, the jenkins user and the directories the
# official inbound-agent image provides.
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends \
    ca-certificates curl fontconfig git less netbase openssh-client patch tzdata unzip
rm -rf /var/lib/apt/lists/*

groupadd --gid 1000 jenkins
useradd --uid 1000 --gid 1000 --create-home --home-dir /home/jenkins --shell /bin/bash jenkins
install -d -o jenkins -g jenkins /home/jenkins/.jenkins /home/jenkins/agent

git lfs install --system --skip-repo
java -jar /usr/share/jenkins/agent.jar -version
