#!/usr/bin/env bash
# zig cc cross-compiler wrapper for cc-rs and CMake.
# cc-rs hands zig cargo's rust target triple (aarch64-unknown-linux-gnu), which zig's
# target parser rejects; drop every -target argument and force the zig-style target.
# Uses the host arch's zig (x86_64 host cross-compiles; aarch64 host builds natively).
ZIG="$(dirname "$0")/zig-$(uname -m)-linux-0.17.1/zig"
args=()
skip=0
for a in "$@"; do
    if [ "$skip" = 1 ]; then skip=0; continue; fi
    if [ "$a" = "-target" ]; then skip=1; continue; fi
    case "$a" in --target=*) continue;; esac
    args+=("$a")
done
exec "$ZIG" cc -target aarch64-linux-gnu "${args[@]}"
