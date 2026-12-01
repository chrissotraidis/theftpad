#!/bin/sh
# sim-seed-game-data.sh <GTA2 folder> [simulator name]: copies the owner's GTA2 data/ folder into TheftPad's game
# folder in an installed Simulator app, for automated tests that skip the first-launch import screen.
set -eu
SOURCE=$1
SIMULATOR=${2:-TheftPad iPad Pro 13}
CONTAINER=$(xcrun simctl get_app_container "$SIMULATOR" com.theftpad.TheftPad data)
GAME="$CONTAINER/Library/Application Support/TheftPad/GTA2"
mkdir -p "$GAME"
rsync -a "$SOURCE/data" "$GAME/"
echo "sim-seed-game-data: $GAME"
