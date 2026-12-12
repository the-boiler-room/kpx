# KPX (Kingpin Extended)

*by Joyeuse*

KPX (Kingpin Extended) is a launcher that allows players to combine or omit features and mods. This includes the ability to use multiple mods at once and also comes with the new ragdoll & multiplayer dismemberment features. It also comes with an optional extended Kingpin exe that removes the limitations of the original game engine (map size, entity count, etc.)

**Comes with 3 presets:**
1. **Vanilla** — Stock Kingpin 1.21
2. **Patched** — Kingpin 1.21 plus the community patch, like we've been using for years
3. **Full KPX** — Extended Kingpin engine that removes engine limitations and stays compatible with legacy servers and classic mods *(default preset)*

## Download

- **Quick Download & Guide:** [theboilerroom.party/kpx](https://theboilerroom.party/kpx)
- **GitHub Releases:** [Latest Release (`KPX-v*.zip`)](https://github.com/the-boiler-room/kpx/releases/latest)
- **More Info & Community:** [Full Guide on The Boiler Room](https://theboilerroom.party/#modding/kpx) · [Ragdoll Plugin (`the-boiler-room/Ragdoll`)](https://github.com/the-boiler-room/Ragdoll) · [Kingpin Players Discord](https://discord.gg/nEusQVDzck)

All MH Community Patch features and fixes are built in—you only need a standard *Kingpin: Life of Crime* 1.21 install (Retail, Steam, or GOG). Every KPX file uses its own name (`kingpin_kpx.exe`, `ref_kpx.dll`, `ragdoll.dll`, `gamex86_kpx.dll`, `kpx_launcher.exe`, and `main\kpx_config.cfg`), so your stock Kingpin files, configs, and existing mods stay untouched.

## Quick Install

1. **Extract all files from `KPX-v<version>.zip` into one folder.**
   Unzip straight into your existing `Kingpin` folder (next to `main\`), or into its own folder like `C:\Games\KPX\`. Stock files and configs are never overwritten.
2. **Open `kpx_launcher.exe`.**
   If you extracted into a separate folder, click **Browse…** and select your Kingpin install folder (the one with `kingpin.exe`).
3. **Click `LAUNCH GAME`.**
   `Full KPX` is the default preset—it includes Community Patch features, ragdolls, and extended engine limits out of the box, and automatically falls back to standard mode when connecting to legacy servers, loading classic mods, or hosting standard maps. Future updates install directly from the launcher (verified with SHA-256 checksums).

See [README-KPX.txt](README-KPX.txt) (also bundled inside the release zip) for additional console cvars and setup notes.

## Troubleshooting (Windows Defender & Steam)

- **SmartScreen warning ("Windows protected your PC"):** Click **More info → Run anyway**, or right-click the downloaded `KPX-v*.zip` → **Properties → Unblock** before extracting.
- **Steam / `Program Files` & Defender quarantine:** Windows permissions and Defender Controlled Folder Access often block extracting or saving inside `C:\Program Files (x86)\...`, `Desktop`, `Documents`, or `Downloads`, and Defender may delete extracted files right after unzipping. Extract KPX to `C:\Games\KPX\` instead, point **Kingpin Folder** to your Steam Kingpin directory, and check Windows Security **Protection history** if files go missing.

## For Server Admins

- `kpx_launcher.exe` checks `https://theboilerroom.party/downloads/kpx/manifest.json` on startup (configurable via the auto-update toggle next to **Check Updates**), supports 1-click SHA-256 verified updates, and passes `+set kpx_latest_version` to `kingpin_kpx.exe`.
- Any Kingpin server (vanilla or `kpded2`) can optionally set `sets kpx_minversion "<semver>"` (and optional `sets kpx_minversion_msg "<note>"`). Older KPX clients show an update prompt; non-KPX clients ignore the variable, and non-semver strings or versions above `kpx_latest_version` are ignored automatically.

## Repository Architecture

This repository coordinates the modular Ragdoll plugin alongside forked upstream components (`upstream` remotes are locked to `no_push`). Note that `deps/kingpin`, `deps/kpded2`, and `deps/monkey-mod` currently remain private while the engine fork is prepared on top of the public `kp-community/Kingpin` history:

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

## Build & Release Scripts

- `scripts/sync-upstreams.ps1`: Ensures `upstream` remotes (`push = no_push`) across all 3 submodules, fetches upstream commits/tags, and prints ahead/behind counts.
- `scripts/build-release.ps1`: Builds `ref_gl`, `engine`, `launcher`, `game_ragdoll`, and all validation tests from `deps/kingpin` plus `ragdoll.dll` and ragdoll tests from `deps/ragdoll`, executes the full offline test suite, packages `KPX-v<version>.zip`, and prints byte length + SHA-256.
- `scripts/publish-release.ps1`: Copies the release zip into `theboilerroom.party\downloads\kpx\`, writes `manifest.json`, and deploys cleanly to Cloudflare Pages (`theboilerroom`) or outputs Direct Upload instructions if Wrangler is not signed in.
