#!/bin/sh
# Build river-bigbuf.so (see bigbuf.c) into ~/.local/lib.
set -e
mkdir -p "$HOME/.local/lib"
cc -O2 -Wall -fPIC -shared -o "$HOME/.local/lib/river-bigbuf.so" \
    "$(dirname "$0")/bigbuf.c" -ldl
echo "built $HOME/.local/lib/river-bigbuf.so"
