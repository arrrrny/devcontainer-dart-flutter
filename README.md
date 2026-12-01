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
A manual **Run workflow** (`workflow_dispatch`) always rebuilds, so a change to
the image layers (e.g. the fleet-updater layer below) ships without waiting for a
Dart/Flutter bump.

## Fleet updaters (baked in)

A Codespace has no init/systemd, so the fleet's `herdr-update` and
`kimi-code-update` scripts are baked into `/usr/local/bin` and run through a
**throttled login hook** (`fleet-update-on-login`, at most once per 6h) via
`/etc/profile.d/kimi-fleet.sh` — the same pattern as the iowa reference box. That
snippet also exports `KIMI_CODE_NO_AUTO_UPDATE`, `KIMI_CLI_NO_AUTO_UPDATE`, and
`KIMI_DISABLE_TELEMETRY=1`. The scripts are vendored in `scripts/` from the
fleet's `arrrrny/scripts` source of truth; each verifies the published `.sha256`
and swaps the binary atomically. `sync-skills` is baked in too, so the fleet's
agent skills + `~/.agents/AGENTS.md` refresh on every updater run (3×/day).

## Why

Long test runs shouldn't occupy a shared dev host. A Codespace on this image is
an isolated, right-sized, **warm** machine that absorbs the load and
disappears — the offload target for the forklift pool's heaviest lanes.