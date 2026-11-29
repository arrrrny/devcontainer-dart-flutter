# A warm, fleet-reusable devcontainer image with Dart + Flutter already on
# PATH. A Codespace (or any devcontainer) that points `image:` at this starts
# with the toolchains baked in — no post-create download, no cold boot.
#
# Versions are build args so CI can rebuild "latest" without editing the file:
#   docker build --build-arg DART_VERSION=3.9.0 --build-arg FLUTTER_VERSION=3.35.0 .
# The scheduled workflow resolves the current stable versions and bumps these.
FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

ARG DART_VERSION=3.9.0
ARG FLUTTER_VERSION=3.35.0

ENV DEBIAN_FRONTEND=noninteractive \
    PUB_CACHE=/home/vscode/.pub-cache \
    FLUTTER_HOME=/opt/flutter \
    DART_HOME=/opt/dart-sdk

# System deps Flutter needs for Linux desktop + test tooling, plus unzip/curl/git.
RUN apt-get update -qq \
 && apt-get install -y -qq --no-install-recommends \
      unzip curl git ca-certificates apt-transport-https gnupg \
      libglu1-mesa libgl1-mesa-dev libx11-6 libxcomposite1 libxdamage1 \
      libxext6 libxfixes3 libxrandr2 libxkbcommon0 libgtk-3-0 \
      libasound2t64 libnss3 libnspr4 clang cmake ninja-build pkg-config \
 && rm -rf /var/lib/apt/lists/*

# Dart SDK (pinned by build arg).
RUN set -eux; arch="$(uname -m)"; \
    case "$arch" in x86_64|amd64) a=x64;; aarch64|arm64) a=arm64;; *) echo "bad arch $arch"; exit 1;; esac; \
    curl -fsSL -o /tmp/dart.zip \
      "https://storage.googleapis.com/dart-archive/channels/stable/release/${DART_VERSION}/sdk/dartsdk-linux-${a}-release.zip"; \
    unzip -q /tmp/dart.zip -d /opt; rm /tmp/dart.zip; \
    ln -sf /opt/dart-sdk/bin/dart /usr/local/bin/dart; \
    ln -sf /opt/dart-sdk/bin/dartaotruntime /usr/local/bin/dartaotruntime

# Flutter SDK (pinned by build arg), cloned at the version tag, precache disabled
# so the image stays small — `flutter precache` runs on first use per platform.
RUN set -eux; \
    git clone --depth 1 --branch "${FLUTTER_VERSION}" \
      https://github.com/flutter/flutter.git "${FLUTTER_HOME}"; \
    git config --global --add safe.directory "${FLUTTER_HOME}"; \
    ln -sf "${FLUTTER_HOME}/bin/flutter" /usr/local/bin/flutter; \
    ln -sf "${FLUTTER_HOME}/bin/dart" /usr/local/bin/dart-flutter

ENV PATH="${FLUTTER_HOME}/bin:${DART_HOME}/bin:${PATH}"

# Warm the pub cache and create the vscode-owned cache dirs so the first real
# run does not pay the cost. The SDK trees were cloned as root; hand them to
# vscode first so `flutter --version` can write /opt/flutter/bin/cache.
RUN chown -R vscode:vscode "${FLUTTER_HOME}" "${DART_HOME}"
USER vscode
RUN mkdir -p "${PUB_CACHE}" \
 && flutter --version \
 && dart --version
USER root
RUN chown -R vscode:vscode "${PUB_CACHE}"

USER vscode
CMD ["sleep", "infinity"]