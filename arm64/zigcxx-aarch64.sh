#!/usr/bin/env bash
# zig c++ cross-compiler wrapper; see zigcc-aarch64.sh for why -target is rewritten.
ZIG="$(dirname "$0")/zig-$(uname -m)-linux-0.17.1/zig"
args=()
skip=0
for a in "$@"; do
    if [ "$skip" = 1 ]; then skip=0; continue; fi
    if [ "$a" = "-target" ]; then skip=1; continue; fi
    case "$a" in --target=*) continue;; esac
    args+=("$a")
done
exec "$ZIG" c++ -target aarch64-linux-gnu "${args[@]}"
