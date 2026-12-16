# Egg of Time on Armada (aarch64)

A native aarch64 Linux build of [Egg of Time](https://github.com/power-pudu/egg-of-time) —
the static-recompilation port of Chrono Trigger (DS) — for Armada, the SteamOS-like
ARM handheld distro (armadaos.dev). Built and verified against Armada's base image
(`fedora-bootc:44`, glibc 2.43): every binary is aarch64 and needs at most GLIBC_2.30.

**You bring your own Chrono Trigger (DS) ROM (`.nds`).** Nothing from the game is
redistributed here.

## Install

The release assets (`v1.7.6-armada1` tag) are the game, ready to run:

| Asset | Use |
| --- | --- |
| `EggOfTime-v1.7.6-linux-arm64.tar.gz` | Extract anywhere — an SD card, or persistent internal storage — and run it |
| `EggOfTime-v1.7.6-aarch64.AppImage` | Single-file alternative |
| `SHA256SUMS` | Checksums |
| `icon-256.png`, `cover-600x900.png`, `hero-1920x600.png` | Steam shortcut artwork |

Or rebuild everything yourself: see [`arm64/README.md`](arm64/README.md).

### Requirements on the device

- Armada on an AYN Thor / Odin 2 / Odin 3 (aarch64).
- A Chrono Trigger (DS) ROM file (`.nds`).
- `python3` — check with `python3 --version`. Armada ships it (steamos-manager is
  a Python service); if it is somehow missing, that is the only thing to install.
- ~600 MB free: the release is 234 MB unpacked, and the first start builds the game
  library from your ROM (a few minutes, with a progress bar). An SD card is fine.

### Install (tarball — recommended)

1. Copy `EggOfTime-v1.7.6-linux-arm64.tar.gz` to the device — anywhere persistent,
   an SD card or internal storage — and extract it:

       tar -xzf EggOfTime-v1.7.6-linux-arm64.tar.gz      # creates "Egg of Time/"

2. First start, with your ROM:

       cd "Egg of Time" && "./Egg of Time" /path/to/ChronoTrigger.nds

   (Without a ROM argument the game opens a file dialog; that needs
   `xdg-desktop-portal` or `zenity`. Armada's KDE stack usually has the portal.)

3. The first start builds the game from your ROM using the bundled `kit/dsd` and
   `kit/zig` plus your system's `python3`. Later starts are instant.

4. Everything the game writes — `rom/CT.nds` (a copy of your ROM), saves, save
   states, `eggoftime.ini`, `mods/` — stays inside the install folder, so the whole
   thing is portable between the SD card and internal storage.

### Install (AppImage)

    chmod +x EggOfTime-v1.7.6-aarch64.AppImage
    ./EggOfTime-v1.7.6-aarch64.AppImage /path/to/ChronoTrigger.nds

If the AppImage complains about FUSE, run it with `--appimage-extract-and-run`, or
use the tarball instead. Note: an AppImage mount is read-only, so the game keeps its
data in `~/.local/share/EggOfTime/` instead of next to the binary (the tarball
install keeps everything in one folder — nicer for backups).

## Adding it to Steam (with artwork)

1. Steam → **Games → Add a Non-Steam Game to My Library** → *Browse…* → pick the
   `Egg of Time` executable (tarball) or the `.AppImage`.
2. Right-click the entry → **Properties → Artwork** and upload the release's
   `icon-256.png`, `cover-600x900.png` and `hero-1920x600.png`.
3. Optional: in the shortcut's launch options, append the ROM path so the game
   starts straight into your game.

The game is SDL3-based and picks the Wayland video driver, which is what Armada's
Game Mode (gamescope) and desktop (KWin) use, so it runs natively under either.
There is no X11 backend in this build; if you ever launch it from a pure-X11
session it will not open a window — use Game Mode or the desktop session.

## RetroAchievements, cheats, mods

Unchanged from upstream: sign in to RetroAchievements in System Settings (the
release links libcurl from the system, as the x86 release does), drop translation
patches / mods into `mods/`. Saves and save states: `rom/CT.sav`, F5/F7.

## Armada Store entry (optional)

[`armada-store-entry.json`](armada-store-entry.json) is ready for the Armada Store
catalog (`decky/armada-store/catalog-v1.json` in the armada repo): its `appimage`
install type fetches from this repo's GitHub Releases, exactly like the catalog's
other entries, and the icon/`releases` URLs already point here. To list it, open a
PR adding the entry to the Armada catalog.
