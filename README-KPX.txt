Kingpin KPX Client (v0.4.25) - Quick Setup
=======================================

Nothing in here replaces any existing Kingpin or MH Patch files.
Every filename is separate (`kingpin_kpx.exe`, `ref_kpx.dll`,
`ragdoll.dll`, `gamex86_kpx.dll`, `kpx_crash_stock_arms.pak`, `kpx_crash_gman.pak`,
`kpx_launcher.exe`), so your normal
Kingpin install stays untouched (`main\gamex86.dll`, `main\config.cfg`,
`crash\pak1.pak`, and custom mods are never modified; KPX imports `config.cfg`
once on first run and saves its own settings in `main\kpx_config.cfg`).

Ragdoll Plugin (`v0.4.25`)
- `ragdoll.dll` is a modular client plugin loaded automatically from alongside
  `kingpin_kpx.exe` (`Full KPX` preset, or enable individually in the launcher;
  remove/rename `ragdoll.dll` to run without ragdolls cleanly).
- Ragdolls collide with solid inline BSP brush movers (`func_wall`, `func_train`
  elevators, `func_plat`, `func_door`, `func_rotating`, `func_explosive`).

Option 1 - Drop right into your Kingpin folder (simplest)
1. Unzip all files from `KPX-v0.4.25.zip` straight into your existing Kingpin folder
   (the folder that has your `main` subfolder). No files will be overwritten.
2. Double-click `kpx_launcher.exe` (or `kingpin_kpx.exe` directly).
3. In the game console (press `~`), connect to the server:
      connect SERVER_IP:31510

Option 2 - Keep in its own separate folder
1. Unzip `KPX-v0.4.25.zip` into a brand-new empty folder (for example
   `C:\Games\KPX\`).
2. Double-click `kpx_launcher.exe`.
3. Click `Browse...` next to "Kingpin Folder" and pick your existing Kingpin
   folder (the folder that contains `main`). It remembers this folder.
4. Click `LAUNCH GAME`, then join `SERVER_IP:31510`.

Single-Player, Full KPX Preset & Custom Mods
- `gamex86_kpx.dll` sits alongside `kingpin_kpx.exe` and exports both
  standard v3 (`GetGameAPI`) and KPX v4 (`GetGameAPIEx`), so Vanilla, Patched,
  and Full KPX presets all work out of the box on Base Mod `main` with full
  ragdolls, extended limits (16,384 edicts / 32-bit coordinates), and retail 1.21
  savegame compatibility without replacing `main\gamex86.dll`.
- In Full KPX mode, the engine automatically switches per map between legacy
  protocol 32 (for standard maps, so vanilla/Community Patch clients can join)
  and KPX protocol (for QBSP/oversized maps, maps with `"kpx_only" "1"` in
  `worldspawn`, or `sv_kpx_force 1`), and automatically falls back to standard
  mode when connecting to legacy servers or running classic custom mods.

What happens when you join
- Any extra mods on the server download automatically into their own mod
  folders inside your Kingpin folder. Your `main` folder and existing mods
  stay clean.
- When you want normal MH Patch Kingpin back, just run your usual `kingpin.exe`
  shortcut like always.

1-Click Launcher Updates (v0.3.0+)
- `kpx_launcher.exe` checks automatically for updates on startup (and via
  the update banner / Check button). Click Update Now to download the latest
  package, verify its SHA-256 checksum, update all files, and relaunch.

For Server Admins (`kpx_minversion`)
- Set `sets kpx_minversion "0.4.2"` (and optional `sets kpx_minversion_msg "..."`)
  in your server config if a server requires a newer KPX build. Older KPX
  clients get a clear update message; non-KPX clients ignore the variable.
  (Non-version strings and versions above the latest published KPX release are
  ignored automatically.)

Ragdoll & Community Patch Enhancements (`v0.4.0+`)
- `cl_ragdoll_bullet_impactscale` / `cl_ragdoll_blast_impactscale` (default `"1"`):
  independently scale bullet weapon kicks vs explosion blast throws.
- `cl_ragdoll_blast_z_to_xy` (default `"0.55"`, range `0.0` to `1.0`): redirects
  a fraction of upward (`Z`) explosion velocity into lateral (`XY`) throw distance.
- `cl_demowait` (`1` = pause at demo end; `timedemo 1` exits cleanly),
  `cl_demo_look_angles` (`1`), and `MouseWheel` demo speed/seek controls.
- `screenshot nomsg` / `nohud` / `nogun` clean capture modes.
- `gl_dynamic` 3-way (`0` none / `1` partial / `2` full), `gl_generatemipmap` (`1`),
  `s_reverb` (`2` damped room reverb), `cpusleep` (`1`), `win_priority` (`1`),
  `win_f12quit` (`2`), `con_history` (`1`), `crosshairalpha`, `graphalpha`, `cl_gunalpha`.

Fast Huge-Map Loading & Chunked World Renderer (`v0.4.6+`)
- Incremental 64 KiB `VirtualAlloc` hunk commits eliminate multi-minute load stalls on
  large QBSP maps (`ct_arcade`).
- `r_worldfast` (`1`) / `r_worldtexarray` (`1`): spatially chunked static world +
  static `func_wall` / `SURF_ALPHA` VBO/EBO + 2D texture-array `glMultiDrawElements`
  rendering (`0` reverts to legacy world rendering for A/B comparison).

Visual, HUD, Voting & Gameplay Enhancements (`v0.4.25`)
- Smooth projected spotlight flashlight with real-time dynamic shadows, alpha/trans
  and brush-model illumination, 1st-person Maglite viewmodel with raise/lower
  animation, synchronized 1st/3rd-person movement bounce, and matching volumetric
  beam cone (`cl_flashlight_smooth`, `r_flashlight_projected`, `r_flashlight_shadows`,
  `r_flashlight_fov`, `r_flashlight_cone`).
- Directional hurt indicator (`cl_hurt_indicator`), pinned personal kill/death pills
  (`cl_kill_highlight`), matching multiplayer first-person hands (`cl_mp_hands`),
  3rd-person upper-body reload animations (`cl_reload_anim`), and universal reload/ready
  cancel (`g_weapon_cancel` / `sv_reload_cancel`).
- Non-sticky ladders (`sv_easy_ladders`), silent slow-open doors while holding
  `+activate` (`sv_stealth_doors`), pull-open rotating doors (`+activate` + back,
  `sv_pull_doors`), and between-round/per-map skill team auto-balancing
  (`sv_auto_balance`: `0` Off, `1` Per Map [default], `2` Per Round).
- Crash gameplay & client enhancements: player-model & team/VIP first-person view arms
  (`cl_crash_team_arms`, `kpx_crash_stock_arms.pak`, default ON in Full KPX; credit: `Joyeuse`),
  optional purely client-side HD G-Man VIP model (`cl_crash_gman_vip`, `kpx_crash_gman.pak`,
  default OFF even in Full KPX; credit: `hypov8`), key-number weapon cycling (`crash_weap_order`),
  3-second pre-round spawn hold with live weapon swaps (`crash_round_hold`), tactical kick
  (`crash_kick`, `bind <key> "+kick"`), enlarged Crash vector radar (`cl_crash_radar`),
  optical sniper scope (`cl_crash_scope`), and smooth teammate silhouette outlines
  (`crash_team_outline`) — without modifying stock `crash\pak1.pak`.
- De-wobbled HD player model (`players_v3_reposition+smoothed+de-wobble` by FREDZ)
  dynamic runtime compatibility in `ragdoll.dll` (stock player models remain default).
- Team-colored player names in teamplay death messages (`cl_kill_teamcolor`, excluding
  messages involving you) and GUI-scaled center-screen/voting/system HUD notices.
- Noir/brass F4 voting menu (with server-setting voting & Bot Debug menu) + slide-in
  F1/F2/F3 vote HUD + OS-speed confined UI cursor + legacy console voting (`votemap`,
  `voteserver`, `yes`/`no`), plus automatic demo recording (`sv_autorecord`/`cl_autorecord`)
  and multi-map demo controls.
- Modern multiplayer map entity parity (`dm_lightramp`, `dm_cast_bum`, `dm_jumppad_lock`
  for `trigger_push` spawnflag 2, `dm_props`, `dm_modern_entities`, plus `dm_cast` in Full KPX).
- One-time launcher profile migration (`schema=3`) upgrades older saved profiles cleanly
  to `Full KPX` while preserving game folder, mod stacks, and extra args; retail 1999
  savegame compatibility on standard maps via reverse pointer mapping; dedicated
  `main\kpx_config.cfg` isolation keeps vanilla Kingpin configs completely untouched.

Troubleshooting
- Extract ALL files from `KPX-v0.4.25.zip` into one folder before running
  `kpx_launcher.exe` (do not run it directly from inside the zip window,
  or `kingpin_kpx.exe` and `ref_kpx.dll` won't be found).
- Windows Defender SmartScreen ("Windows protected your PC"): click
  **More info** -> **Run anyway**, or right-click `KPX-v0.4.25.zip` -> **Properties**
  -> check **Unblock** before extracting.
- Windows Defender Controlled Folder Access ("Unauthorized changes blocked"):
  extract KPX outside `Desktop`, `Documents`, and `Downloads` (for example
  `C:\Games\KPX\` or directly in your `Kingpin` folder).
