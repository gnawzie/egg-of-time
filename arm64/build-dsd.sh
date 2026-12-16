#!/bin/sh
# Builds dsd, the DS disassembler the kit runs at first start, for aarch64.
# Needs: a Rust toolchain, cargo-zigbuild (cargo install cargo-zigbuild),
# rustup target add aarch64-unknown-linux-gnu, and fetch-deps.sh (zig).
set -e
D=$(cd "$(dirname "$0")" && pwd)
cd "$D/src/ds-decomp"
PATH="$D/zig-$(uname -m)-linux-0.17.1:$PATH" cargo zigbuild --release --target aarch64-unknown-linux-gnu
