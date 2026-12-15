Kingpin KPX (v0.4.25) - Linux Quick Setup
=========================================

KPX for Linux ships a native x86_64 Linux launcher (`kpx_launcher`) paired with
the KPX client, OpenGL renderer, Ragdoll plugin, and extended game DLL
(`kingpin_kpx.exe`, `ref_kpx.dll`, `ragdoll.dll`, `gamex86_kpx.dll`).

The native Linux launcher automatically discovers your Steam (including Steam
Deck SD card libraries and Flatpak Steam), GOG, or Wine Kingpin install and
launches KPX through Steam Proton, GE-Proton, umu-run, or system Wine without
touching any stock Kingpin files or configs.

Requirements
------------
- A Kingpin: Life of Crime 1.21 installation (Steam, GOG, or retail `main/pak0.pak`)
- Steam Proton (e.g. Proton Experimental / Proton 9 / GE-Proton) OR Wine (`wine`)
- Standard X11/XWayland desktop (works on Ubuntu, Debian, Mint, Fedora, Arch,
  SteamOS / Steam Deck, and Wayland desktops via XWayland)

Quick Setup
-----------
1. Extract `KPX-v0.4.25-linux.tar.gz` into a folder such as `~/Games/KPX/`:
      mkdir -p ~/Games/KPX
      tar -xzf KPX-v0.4.25-linux.tar.gz -C ~/Games/KPX
2. Run the native Linux launcher:
      cd ~/Games/KPX
      ./kpx_launcher
   (Or double-click `kpx_launcher` in your file manager.)
3. Verify your **Kingpin Folder** (auto-detected for Steam, GOG, and Wine
   installs; click `Browse...` or type the path if stored elsewhere) and
   select your **Wine / Proton Runner** (`Auto` picks Steam Proton or Wine
   automatically).
4. Click `LAUNCH GAME`.

Notes & CLI Mode
----------------
- Settings and profiles are saved side-by-side (`kpx_launcher.ini` and
  `main/kpx_config.cfg`), leaving your original Kingpin install untouched.
- Built-in 1-click auto-updater checks `manifest.json`, verifies SHA-256
  checksums, and updates both the game binaries and `kpx_launcher` in place.
- Headless / Steam Launch Option CLI usage:
      ./kpx_launcher --help
      ./kpx_launcher --preset full --launch
      ./kpx_launcher --list-runners
      ./kpx_launcher --check-update
- Optional Crash kick keybind: bind any key in console with `bind <key> "+kick"`.
