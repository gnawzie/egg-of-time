#!/bin/bash
# xdelta3 for aarch64 (zig cc + the Fedora sysroot); the game uses it to apply ROM patches.
set -e
D=$(cd "$(dirname "$0")" && pwd)             # arm64/
cd $D
if [ ! -d xdelta-3.2.2 ]; then
    curl -sfLO https://github.com/jmacd/xdelta/archive/refs/tags/v3.2.2.tar.gz
    tar xf v3.2.2.tar.gz
fi
cd xdelta-3.2.2/xdelta3
SYSROOT=$D/fedora44-sysroot
rm -rf build
cmake -B build -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_C_COMPILER=$D/zigcc-aarch64.sh -DCMAKE_CXX_COMPILER=$D/zigcxx-aarch64.sh \
  -DCMAKE_SYSTEM_NAME=Linux -DCMAKE_SYSTEM_PROCESSOR=aarch64 \
  -DCMAKE_FIND_ROOT_PATH=$SYSROOT \
  -DCMAKE_FIND_ROOT_PATH_MODE_LIBRARY=ONLY -DCMAKE_FIND_ROOT_PATH_MODE_INCLUDE=ONLY \
  -DCMAKE_FIND_ROOT_PATH_MODE_PACKAGE=ONLY
cmake --build build -j$(nproc)
mkdir -p $D/xdelta3-aarch64/bin
cp build/xdelta3 $D/xdelta3-aarch64/bin/xdelta3
file $D/xdelta3-aarch64/bin/xdelta3 | cut -d: -f2
echo "xdelta3 build done"
