#!/bin/sh
# CARGO wrapper for librashader's build-script, which invokes "<cargo> build ...";
# cargo-zigbuild takes no "build" subcommand, so drop it.
if [ "$1" = "build" ]; then shift; fi
exec cargo zigbuild "$@"
