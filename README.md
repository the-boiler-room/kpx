# KPX — Kingpin: Life of Crime

Public release and coordination repository for the Boiler Room **KPX** client, launcher, dedicated server, and modular Ragdoll plugin stack for *Kingpin: Life of Crime*.

## Downloads

- Prebuilt Windows packages (`KPX.zip`) are published on [GitHub Releases](https://github.com/the-boiler-room/kpx/releases/latest) and mirrored at [theboilerroom.party](https://theboilerroom.party/).
- See [README-KPX.txt](README-KPX.txt) for drop-in and standalone setup instructions.

## Repository Architecture

KPX coordinates the modular Ragdoll plugin alongside forked upstream components (`upstream` remotes are locked to `no_push`). Note that `deps/kingpin`, `deps/kpded2`, and `deps/monkey-mod` currently remain private while the engine fork is prepared on top of the public `kp-community/Kingpin` history:

| Submodule | Repository | Visibility | Upstream (`no_push`) | Tracking Branch |
| --- | --- | --- | --- | --- |
| `deps/ragdoll` | [`the-boiler-room/Ragdoll`](https://github.com/the-boiler-room/Ragdoll) | Public | — | `main` |
| `deps/kingpin` | `the-boiler-room/kingpin-recomp` | Private | `kp-community/Kingpin` | `kpx` |
| `deps/kpded2` | `the-boiler-room/kpded2` | Private | `MonkeyHarris/kpded2` | `kpx` |
| `deps/monkey-mod` | `the-boiler-room/monkey-mod` | Private | `MonkeyHarris/monkey-mod` | `kpx` |

Layering order:
1. Upstream (`kp-community/Kingpin`, `MonkeyHarris/kpded2`, `MonkeyHarris/monkey-mod`)
2. KPX layer (`the-boiler-room/kingpin-recomp` `kpx`, `the-boiler-room/kpded2` `kpx`, `the-boiler-room/monkey-mod` `kpx`)
3. Modular Ragdoll client plugin (`the-boiler-room/Ragdoll` `main` -> `ragdoll.dll`)

## Scripts

- `scripts/sync-upstreams.ps1`: Ensures `upstream` remotes (`push = no_push`) across all 3 submodules, fetches upstream commits/tags, and prints ahead/behind counts.
- `scripts/build-release.ps1`: Builds `ref_gl`, `engine`, `launcher`, `game_ragdoll`, and all validation tests from `deps/kingpin` plus `ragdoll.dll` and ragdoll tests from `deps/ragdoll`, executes the full offline test suite, packages `KPX.zip`, and prints byte length + SHA-256.
- `scripts/publish-release.ps1`: Copies the release zip into `theboilerroom.party\downloads\kpx\`, writes `manifest.json`, and deploys cleanly to Cloudflare Pages (`theboilerroom`) or outputs Direct Upload instructions if Wrangler is not signed in.

## Versioning, Updater & Server Check

- `kpx_launcher.exe` checks `https://theboilerroom.party/downloads/kpx/manifest.json` on startup, supports 1-click SHA-256 verified updates, and passes `+set kpx_latest_version` to `kingpin_kpx.exe`.
- Servers can optionally set `sets kpx_minversion "<semver>"` (and optional `sets kpx_minversion_msg "<note>"`). Non-semver strings and versions above `kpx_latest_version` are ignored automatically.
