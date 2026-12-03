#!/bin/sh
export ICAROOT="$HOME/ICAClient/linuxx64"
f="$(mktemp /tmp/launch-XXXXXX.ica)"
cp "$1" "$f"
exec "$ICAROOT/wfica.sh" "$f"
