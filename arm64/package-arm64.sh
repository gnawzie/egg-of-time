#!/bin/bash
# Assembles the Egg of Time aarch64 Linux release (tarball + AppImage) with scripts/package.py.
# The kit Zig is aarch64; the probing Zig is the build machine's own: on x86_64 it cross-checks
# aarch64 targets, and on an aarch64 machine the kit zig is the host zig, so package.py's
# kit-zig verification runs normally.
# Needs: fetch-deps.sh, build-runtime.sh, build-dsd.sh, build-librashader.sh,
# build-xdelta.sh and build-ffmpeg.sh done first.
set -e
D=$(cd "$(dirname "$0")/.." && pwd)          # repo root
A=$(uname -m)
V=v1.7.6
if [ "$A" = x86_64 ]; then HOSTZIG=zig-x86_64-linux-0.17.1; else HOSTZIG=zig-aarch64-linux-0.17.1; fi
cd $D
python3 -I scripts/package.py \
  --build build-aarch64 \
  --dsd arm64/src/ds-decomp/target/aarch64-unknown-linux-gnu/release/dsd \
  --dsd-license arm64/src/ds-decomp/LICENSE \
  --zig arm64/zig-aarch64-linux-0.17.1 \
  --zig-host arm64/$HOSTZIG \
  --sdl build-aarch64/_deps/sdl3-src \
  --ffmpeg arm64/ffmpeg-aarch64 \
  --rcheevos build-aarch64/_deps/rcheevos-src \
  --xdelta arm64/xdelta3-aarch64/bin/xdelta3 \
  --xdelta-license arm64/xdelta-3.2.2/xdelta3/LICENSE \
  --librashader arm64/src/librashader/target/aarch64-unknown-linux-gnu/optimized/librashader.so \
  --librashader-license arm64/src/librashader/LICENSE.md \
  --version "$V" \
  --out "dist/Egg of Time" \
  --tar "dist/EggOfTime-$V-linux-arm64.tar.gz" \
  --appimage "dist/EggOfTime-$V-aarch64.AppImage" \
  --appimagetool arm64/appimagetool \
  --appimage-runtime arm64/runtime-aarch64
