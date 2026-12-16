#!/bin/bash
# Builds the Egg of Time runtime for aarch64 Linux (runtime only; the game library is built
# on the player's machine by kit Zig at first start). Cross-compiles from x86_64 with zig cc,
# or builds natively on an aarch64 machine (the device itself, an arm64 CI runner).
# Needs: fetch-deps.sh, fetch-sysroot.py and build-ffmpeg.sh run first; cmake.
set -e
D=$(cd "$(dirname "$0")/.." && pwd)          # repo root
SYSROOT=$D/arm64/fedora44-sysroot
FFMPEG=$D/arm64/ffmpeg-aarch64
VERSION=${1:-dev}

# SDL3 detects X11/Wayland/audio backends through pkg-config and FindX11; point both at the sysroot.
export PKG_CONFIG_LIBDIR=$SYSROOT/usr/share/pkgconfig:$SYSROOT/usr/lib64/pkgconfig:$SYSROOT/usr/lib/pkgconfig
export PKG_CONFIG_PATH=
export PKG_CONFIG_SYSROOT_DIR=$SYSROOT
rm -rf $D/build-aarch64
cmake -S $D -B $D/build-aarch64 \
  -DCMAKE_BUILD_TYPE=RelWithDebInfo \
  -DCMAKE_C_COMPILER=$D/arm64/zigcc-aarch64.sh \
  -DCMAKE_CXX_COMPILER=$D/arm64/zigcxx-aarch64.sh \
  -DEGG_RUNTIME_ONLY=ON \
  -DEGG_VERSION="$VERSION" \
  -DCMAKE_SYSROOT=$SYSROOT \
  -DCMAKE_FIND_ROOT_PATH=$SYSROOT \
  -DCMAKE_FIND_ROOT_PATH_MODE_INCLUDE=ONLY \
  -DCMAKE_FIND_ROOT_PATH_MODE_LIBRARY=ONLY \
  -DCMAKE_FIND_ROOT_PATH_MODE_PACKAGE=ONLY \
  -DCMAKE_FIND_ROOT_PATH_MODE_PROGRAM=NEVER \
  -DFFMPEG_INCLUDE_DIR=$FFMPEG/include \
  -DFFMPEG_avformat_LIBRARY=$FFMPEG/lib/libavformat.so \
  -DFFMPEG_avcodec_LIBRARY=$FFMPEG/lib/libavcodec.so \
  -DFFMPEG_avutil_LIBRARY=$FFMPEG/lib/libavutil.so \
  -DFFMPEG_swscale_LIBRARY=$FFMPEG/lib/libswscale.so \
  -DFFMPEG_swresample_LIBRARY=$FFMPEG/lib/libswresample.so \
  -DCURL_INCLUDE_DIR=$SYSROOT/usr/include \
  -DCURL_LIBRARY=$SYSROOT/usr/lib64/libcurl.so
cmake --build $D/build-aarch64 -j"$(nproc)" --target eggoftime
file "$D/build-aarch64/Egg of Time" | cut -d: -f2
echo "runtime build done"
