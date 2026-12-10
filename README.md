# KPX Umbrella Workspace

Private coordination repo for the Boiler Room KPX client, launcher, dedicated server, and MonkeyMod stack.

## Repository Architecture

All third-party upstreams live as private forks under `the-boiler-room` with `upstream` remotes locked to `no_push`:

| Submodule | Private Fork | Upstream (`no_push`) | Tracking Branch |
| --- | --- | --- | --- |
| `deps/kingpin` | `the-boiler-room/kingpin-recomp` | `kp-community/Kingpin` | `kpx` |
| `deps/ragdoll` | `the-boiler-room/Ragdoll` | — | `main` |
| `deps/kpded2` | `the-boiler-room/kpded2` | `MonkeyHarris/kpded2` | `kpx` |
| `deps/monkey-mod` | `the-boiler-room/monkey-mod` | `MonkeyHarris/monkey-mod` | `kpx` |

Layering order:
1. Upstream (`kp-community/Kingpin`, `MonkeyHarris/kpded2`, `MonkeyHarris/monkey-mod`)
2. KPX layer (`the-boiler-room/kingpin-recomp` `kpx`, `the-boiler-room/kpded2` `kpx`, `the-boiler-room/monkey-mod` `kpx`)
3. Modular Ragdoll client plugin (`the-boiler-room/Ragdoll` `main` -> `ragdoll.dll`)

## Scripts

- `scripts/sync-upstreams.ps1`: Ensures `upstream` remotes (`push = no_push`) across all 3 submodules, fetches upstream commits/tags, and prints ahead/behind counts.
- `scripts/build-release.ps1`: Builds `ref_gl`, `engine`, `launcher`, `game_ragdoll`, and all validation tests from `deps/kingpin` plus `ragdoll.dll` and ragdoll tests from `deps/ragdoll`, executes the full offline test suite, packages `Kingpin-Joyeuse-Tester.zip`, and prints byte length + SHA-256.
- `scripts/publish-release.ps1`: Copies the release zip into `theboilerroom.party\downloads\kpx\`, writes `manifest.json`, and deploys cleanly to Cloudflare Pages (`theboilerroom`) or outputs Direct Upload instructions if Wrangler is not signed in.

## Versioning, Updater & Server Check

- `joyeuse_launcher.exe` checks `https://theboilerroom.party/downloads/kpx/manifest.json` on startup, supports 1-click SHA-256 verified updates, and passes `+set kpx_latest_version` to `kingpin_joyeuse.exe`.
- Servers can optionally set `sets kpx_minversion "<semver>"` (and optional `sets kpx_minversion_msg "<note>"`). Non-semver strings and versions above `kpx_latest_version` are ignored automatically.
