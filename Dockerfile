# syntax=docker/dockerfile:1
#
# Three images from one file, selected with --target:
#   base : jenkins inbound agent + docker CLI + kustomize
#   node : base + Node.js            (requires --build-arg NODE_VERSION=x.y.z)
#   php  : official php:*-cli image + jenkins agent + docker CLI + kustomize
#          + extensions + composer   (requires --build-arg PHP_VERSION=x.y.z)
#
# Where versions live:
#   - Shared tools (inbound-agent, composer, kustomize, extension installer): this file.
#   - PHP_VERSION / NODE_VERSION: the build matrix in .github/workflows/build-image.yml.

ARG KUSTOMIZE_VERSION=5.8.3
ARG PHP_VERSION
ARG NODE_VERSION

# Upstream images, referenced by stage name below (kept literal so Dependabot can bump them).
FROM jenkins/inbound-agent:3398.v6017b_7079644-1-jdk21 AS agent
FROM composer:2.11.4 AS composer
FROM mlocati/php-extension-installer:2.13.4 AS php-extension-installer

# --------------------------------------------------------------------------- base
FROM agent AS base
ARG KUSTOMIZE_VERSION
USER root
RUN --mount=type=bind,source=scripts/install-docker.sh,target=/tmp/install.sh /tmp/install.sh
RUN --mount=type=bind,source=scripts/install-kustomize.sh,target=/tmp/install.sh /tmp/install.sh
USER jenkins

# --------------------------------------------------------------------------- node
FROM base AS node
ARG NODE_VERSION
USER root
RUN --mount=type=bind,source=scripts/install-node.sh,target=/tmp/install.sh /tmp/install.sh
USER jenkins

# --------------------------------------------------------------------------- php
# (":-unset" keeps the reference valid when building other targets without PHP_VERSION)
FROM php:${PHP_VERSION:-unset}-cli-trixie AS php
ARG KUSTOMIZE_VERSION

# Same runtime environment as jenkins/inbound-agent
ENV JAVA_HOME=/opt/java/openjdk \
    PATH=/opt/java/openjdk/bin:$PATH \
    AGENT_WORKDIR=/home/jenkins/agent \
    LANG=C.UTF-8 \
    TZ=Etc/UTC \
    USER=jenkins

COPY --from=agent /opt/java/openjdk /opt/java/openjdk
COPY --from=agent /usr/share/jenkins/agent.jar /usr/share/jenkins/agent.jar
COPY --from=agent /usr/local/bin/jenkins-agent /usr/local/bin/jenkins-agent
COPY --from=agent /usr/local/bin/git-lfs /usr/local/bin/git-lfs

RUN --mount=type=bind,source=scripts/setup-agent.sh,target=/tmp/install.sh /tmp/install.sh
RUN --mount=type=bind,source=scripts/install-docker.sh,target=/tmp/install.sh /tmp/install.sh
RUN --mount=type=bind,source=scripts/install-kustomize.sh,target=/tmp/install.sh /tmp/install.sh

COPY --from=php-extension-installer /usr/bin/install-php-extensions /usr/local/bin/
RUN --mount=type=bind,source=scripts/install-php-extensions.sh,target=/tmp/install.sh /tmp/install.sh

COPY --from=composer /usr/bin/composer /usr/local/bin/composer

USER jenkins
WORKDIR /home/jenkins
VOLUME ["/home/jenkins/.jenkins", "/home/jenkins/agent"]
ENTRYPOINT ["/usr/local/bin/jenkins-agent"]
