#!/bin/bash
# FFmpeg 8.x for aarch64 Linux, cross-built with zig cc.
# zig cc has its own sysroot model (ignores --sysroot, resolves -L against its libc tree), so the
# build uses zig's bundled glibc (older symbols, fine on Armada's glibc 2.43). The empty
# ffmpeg-shim/sys/sysctl.h satisfies libavutil/cpu.c's #if HAVE_SYSCTL include: every sysctl()
# call site is BSD/macOS-only (HW_NCPU*, CTL_MACHDEP, __OpenBSD__), dead code on Linux.
set -e
D=$(cd "$(dirname "$0")" && pwd)             # arm64/
ZIG=$D/zig-$(uname -m)-linux-0.17.1
cd $D
V=8.1
if [ ! -d "ffmpeg-$V" ]; then
    curl -sfI "https://ffmpeg.org/releases/ffmpeg-$V.tar.xz" -o /dev/null || V=8.0
    echo "FFmpeg $V"
    curl -sfO "https://ffmpeg.org/releases/ffmpeg-$V.tar.xz"
    tar xf "ffmpeg-$V.tar.xz"
fi
cd "ffmpeg-$V"
mkdir -p /tmp/empty-pkgconfig
PKG_CONFIG_LIBDIR=/tmp/empty-pkgconfig PKG_CONFIG_PATH= \
AR="$ZIG/zig ar" NM="$ZIG/zig nm" \
RANLIB="$ZIG/zig ranlib" STRIP="$ZIG/zig strip" \
./configure \
  --cc=$D/zigcc-aarch64.sh --cxx=$D/zigcxx-aarch64.sh \
  --enable-cross-compile --arch=aarch64 --target-os=linux \
  --extra-cflags="-I$D/ffmpeg-shim" \
  --prefix=$D/ffmpeg-aarch64 \
  --enable-shared --disable-static --disable-doc --disable-programs
make -j"$(nproc)"
make install
echo "FFmpeg build done"
# strip pass: host strip cannot read aarch64; zig objcopy can
for f in $D/ffmpeg-aarch64/lib/lib*.so.*; do
    "$ZIG/zig" objcopy --strip-all "$f" "$f.tmp" && mv "$f.tmp" "$f"
done
