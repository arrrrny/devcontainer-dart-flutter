# devcontainer-dart-flutter

A warm, fleet-reusable devcontainer image with **Dart + Flutter already on
PATH**. Point a devcontainer's `image:` at it and the Codespace starts with the
toolchains baked in — no post-create download, no cold boot.

```
ghcr.io/arrrrny/devcontainer-dart-flutter:latest
ghcr.io/arrrrny/devcontainer-dart-flutter:dart3.9.0-flutter3.35.0
```

## Use it

`.devcontainer/devcontainer.json`:

```json
{
  "image": "ghcr.io/arrrrny/devcontainer-dart-flutter:latest",
  "features": {
    "ghcr.io/devcontainers/features/sshd:1": { "version": "latest" }
  },
  "remoteUser": "vscode"
}
```

## Keep current

CI (`.github/workflows/build-and-publish.yml`) builds on every `master` push and
on a daily schedule. The schedule resolves the latest stable Dart + Flutter and
**only rebuilds when a newer version exists** (an unchanged day is a no-op), so
`latest` tracks current stable without spamming builds. Versions are build args,
so a rebuild is just `docker build --build-arg DART_VERSION=… --build-arg FLUTTER_VERSION=…`.

## Why

Long test runs shouldn't occupy a shared dev host. A Codespace on this image is
an isolated, right-sized, **warm** machine that absorbs the load and
disappears — the offload target for the forklift pool's heaviest lanes.