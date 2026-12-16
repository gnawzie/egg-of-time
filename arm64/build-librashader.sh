#!/bin/sh
# Builds librashader (the optional shader-recompiler library) for aarch64.
# Its build-script re-invokes cargo, so CARGO points at a wrapper that drops the
# "build" subcommand (cargo-zigbuild takes no "build").
# Needs: a Rust toolchain, cargo-zigbuild, and fetch-deps.sh (zig).
set -e
D=$(cd "$(dirname "$0")" && pwd)
export PATH="$D/zig-$(uname -m)-linux-0.17.1:$PATH"
export CARGO="$D/cargo-zigbuild-wrapper.sh"
cd "$D/src/librashader"
cargo zigbuild --release --target aarch64-unknown-linux-gnu
