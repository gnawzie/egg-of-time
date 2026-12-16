#!/bin/bash
# Fetches the external build dependencies into arm64/ (all gitignored). Idempotent.
# Needs: curl, tar, xz, git. Then run fetch-sysroot.py, build-ffmpeg.sh, build-xdelta.sh,
# build-dsd.sh, build-librashader.sh, build-runtime.sh, package-arm64.sh (see README.md).
set -e
D=$(cd "$(dirname "$0")" && pwd)
A=$(uname -m)
ZIGV=0.17.1
case "$A" in x86_64|aarch64) ;; *) echo "unsupported host arch: $A" >&2; exit 1;; esac
cd "$D"

# Zig: the kit compiler (aarch64, ships inside the release) and, on x86_64 machines, the
# host zig used for cross-compiling. On an aarch64 machine the kit zig is also the host zig.
if [ ! -x "zig-aarch64-linux-$ZIGV/zig" ]; then
    curl -sfLO "https://ziglang.org/download/$ZIGV/zig-aarch64-linux-$ZIGV.tar.xz"
    tar xf "zig-aarch64-linux-$ZIGV.tar.xz"
fi
if [ "$A" = x86_64 ] && [ ! -x "zig-x86_64-linux-$ZIGV/zig" ]; then
    curl -sfLO "https://ziglang.org/download/$ZIGV/zig-x86_64-linux-$ZIGV.tar.xz"
    tar xf "zig-x86_64-linux-$ZIGV.tar.xz"
fi

# appimagetool (the build machine's arch; it is an AppImage, so fuse is needed to run it)
# and the AppImage type2 runtime embedded into the aarch64 AppImage.
if [ ! -x appimagetool ]; then
    curl -sfL "https://github.com/AppImage/appimagetool/releases/latest/download/appimagetool-$A.AppImage" -o appimagetool
    chmod +x appimagetool
fi
[ -f runtime-aarch64 ] || curl -sfL \
    "https://github.com/AppImage/type2-runtime/releases/download/continuous/runtime-aarch64" \
    -o runtime-aarch64

# Upstream sources built into the kit: the DS disassembler and the shader recompiler.
[ -d src/ds-decomp/.git ] || git clone --depth 1 https://github.com/AetiasHax/ds-decomp.git src/ds-decomp
[ -d src/librashader/.git ] || git clone --depth 1 https://github.com/SnowflakePowered/librashader.git src/librashader

echo "deps fetched into $D"
