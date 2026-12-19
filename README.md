# jenkins-agent

Jenkins inbound agent images, built for `linux/amd64` and `linux/arm64` and published to GHCR.

| Image | Contents | Tags |
|---|---|---|
| `ghcr.io/devincicloud/jenkins-agent/base` | inbound-agent (JDK 21), git, git-lfs, docker CLI + buildx + compose, kustomize | `<release>`, `latest` |
| `ghcr.io/devincicloud/jenkins-agent/php` | everything in base + PHP, extensions, Composer | `<release>-<php-version>`, `<php-version>`, `<php-minor>` |
| `ghcr.io/devincicloud/jenkins-agent/node` | everything in base + Node.js, npm | `<release>-<node-version>`, `<node-version>`, `<node-major>` |

> See the [releases page](https://github.com/devincicloud/jenkins-agent/releases) for the current tags, digests and tool versions.

## Layout

```
Dockerfile                    # stages: base, node, php
scripts/                      # one install script per tool
tests/                        # smoke tests, run in CI against every image + platform
.github/workflows/build-image.yml
.github/dependabot.yml
```

## Where versions live

| Version | File |
|---|---|
| PHP, Node (exact patch) | `matrix` in `.github/workflows/build-image.yml` |
| jenkins/inbound-agent, Composer, php-extension-installer | `FROM` lines in `Dockerfile` (Dependabot bumps these) |
| kustomize | `ARG KUSTOMIZE_VERSION` in `Dockerfile` |
| PHP extensions (and PECL versions, if any) | `scripts/install-php-extensions.sh` |

Add another PHP or Node version by adding a matrix line, e.g.
`- { name: php, version: "8.3.30", alias: "8.3" }`.

## Releasing

One version for the whole repo. Every release rebuilds all images.

| Change | Bump |
|---|---|
| PHP/Node/Composer/kustomize patch, inbound-agent update, security rebuild | patch (`0.2.0` → `0.2.1`) |
| New extension, tool, or PHP/Node line | minor (`0.2.1` → `0.3.0`) |
| Removing a version/tool, Java major change, anything that can break pipelines | major |

1. Open a PR with the change. CI builds every image for both platforms and runs the smoke tests (no push).
2. Merge, then tag:
   ```sh
   git tag 0.2.1 && git push origin 0.2.1
   ```
3. CI pushes the images and creates a GitHub Release listing every image tag, digest and tool version.
4. Update the image tags in your Jenkins agent manifests.

## Building locally

```sh
docker buildx build --load --target base -t local/base .
docker buildx build --load --target node --build-arg NODE_VERSION=26.15.1 -t local/node .
docker buildx build --load --target php  --build-arg PHP_VERSION=8.4.29  -t local/php .

tests/run.sh local/php php 8.4.29
```
