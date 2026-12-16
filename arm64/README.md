# arm64 / Armada build tooling

Everything needed to produce the aarch64 Linux release — `dist/EggOfTime-<version>-linux-arm64.tar.gz`
and `dist/EggOfTime-<version>-aarch64.AppImage` — either on an x86_64 machine (cross-compiled
with zig cc) or natively on an aarch64 machine (the Armada device itself, an arm64 CI runner).

## Requirements

- Linux x86_64 or aarch64 with `curl`, `tar`, `xz`, `git`, `cmake`, `file`
- `python3` (sysroot fetch, packaging, artwork)
- For dsd and librashader: a Rust toolchain, `cargo-zigbuild`
  (`cargo install cargo-zigbuild`), `rustup target add aarch64-unknown-linux-gnu`
- fuse, to run `appimagetool` (it is an AppImage)

## Build

    ./arm64/fetch-deps.sh             # zig, appimagetool, type2 runtime, ds-decomp, librashader
    python3 arm64/fetch-sysroot.py    # Fedora 44 aarch64 sysroot (matches Armada's base image)
    ./arm64/build-ffmpeg.sh           # FFmpeg 8.1 for aarch64
    ./arm64/build-xdelta.sh           # xdelta3 for aarch64
    ./arm64/build-dsd.sh              # dsd disassembler (cargo-zigbuild)
    ./arm64/build-librashader.sh      # optional shader recompiler (cargo-zigbuild)
    ./arm64/build-runtime.sh v1.7.6   # the runtime (CMake + zig cc)
    ./arm64/package-arm64.sh          # assemble the tarball + AppImage into dist/

Everything fetched or generated lives under `arm64/` (gitignored, except the scripts here
and the ffmpeg shim header), plus `build-aarch64/` and `dist/`.

## Notes

- The runtime links the bundled FFmpeg via `$ORIGIN` and the system libcurl/glibc; its
  highest symbol requirement is GLIBC_2.30, well under Armada's 2.43.
- SDL3 picks up the Wayland and kmsdrm video backends from the sysroot; there is no X11
  backend (Armada's Game Mode and desktop are Wayland-based).
- `package-arm64.sh` skips package.py's kit-Zig verification when the kit zig cannot run
  on the build machine (cross-packaging from x86_64); on an aarch64 machine it runs.
- `fetch-sysroot.py` resolves the RPM closure of a seed list of `-devel` packages against
  Fedora 44's aarch64 repo — the same base as Armada's `fedora-bootc:44` image.
- `gen-steam-art.py` regenerates `art/` from `repo/res/icon.png` (needs Pillow; the font
  paths assume DejaVu under `/usr/share/fonts/TTF/` as on Arch — adjust `BOLD`/`REG` on
  other distros).
