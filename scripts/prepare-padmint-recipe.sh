#!/bin/sh
# Stage the private recipe and checksum for a local PadMint release rehearsal.
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
. "$ROOT/scripts/pins.sh"
mkdir -p "$ROOT/build/recipes"
OUT=$(mktemp -d "$ROOT/build/recipes/theftpad-v$TP_VERSION.XXXXXX")
NAME="theftpad-v$TP_VERSION-padmint.json"
cp "$ROOT/padmint.json" "$OUT/$NAME"
(cd "$OUT" && shasum -a 256 "$NAME" > SHA256SUMS && shasum -a 256 -c SHA256SUMS >&2)
echo "$OUT"
