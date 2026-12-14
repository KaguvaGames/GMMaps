#!/bin/bash
# Builds libGMMaps.dylib (macos-release preset) and the demo (Igor, VM), then runs the demo's self-test in the YoYo
# runner. Run on the Mac (over SSH is fine: the runner is started with "open" in the logged-in user's session).
#     bash tools/mac/run_autotest.sh [work dir]
# Igor's mac build stops at code signing over SSH (the keychain is locked), but the game data is made by then.
# Every YoYo-runner game shares one save folder on the Mac: the self-test's files are prefixed gmmaps_autotest_.
set -u
export PATH="$HOME/tools/bin:$PATH"
REPO="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="${1:-/tmp/gmx_maps}"
SRC="$REPO/source/GMMaps_gml/extensions/GMMaps/source"
(cd "$SRC" && cmake --preset macos-release > /dev/null && cmake --build --preset macos-release 2>&1 | grep -E "error|warning:|FAILED")
echo "dylib: $(lipo -info "$SRC/../libGMMaps.dylib" 2>&1 | sed 's/.*are: //')"
RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
IGOR="$RT/bin/igor/osx/arm64/Igor"
UF=$(dirname "$(ls -t "$HOME/Library/Application Support/GameMakerStudio2"/*/licence.plist | head -1)")
BIN="$WORK/bin"; OUT="$WORK/out"
rm -rf "$WORK/cache" "$WORK/temp" "$BIN"; mkdir -p "$BIN" "$OUT"; rm -f "$OUT"/*
echo "runtime: $RT"
cd "$WORK"
"$IGOR" -j=8 "--project=$REPO/source/GMMaps_gml/GMMaps.yyp" --config=Default "--rp=$RT" "--uf=$UF" \
    "--cache=$WORK/cache" "--temp=$WORK/temp" "--of=$BIN/game.ios" "--tf=$BIN/game.zip" -r=VM -- mac PackageZip > "$OUT/igor.log" 2>&1
DATA="$BIN/assets/game.ios"
if [ ! -f "$DATA" ]; then echo "COMPILE FAILED"; grep -E "Error|error" "$OUT/igor.log" | head -30; tail -15 "$OUT/igor.log"; exit 1; fi
echo "build ok"
cp "$DATA" "$BIN/game.ios"; DATA="$BIN/game.ios"
SAVE="$HOME/Library/Application Support/com.yoyogames.macyoyorunner"
rm -f "$SAVE"/gmmaps_autotest_*
open -n -a "$RT/mac/YoYo Runner.app" --args -game "$DATA" -maps_autotest
sleep 3
SECS=0
while pgrep -f "game $DATA" > /dev/null && [ $SECS -lt 300 ]; do
    sleep 1; SECS=$((SECS + 1))
    # a screen picture while the map is up (needs Screen Recording permission for sshd; empty otherwise)
    if [ $SECS -eq 75 ]; then screencapture -x "$OUT/gmmaps_screen_75s.png" 2>/dev/null; fi
done
if pgrep -f "game $DATA" > /dev/null; then pkill -f "game $DATA"; echo "TIMEOUT"; fi
cp "$SAVE"/gmmaps_autotest_* "$OUT/" 2>/dev/null
if [ -f "$OUT/gmmaps_autotest_log.txt" ]; then cat "$OUT/gmmaps_autotest_log.txt"; else echo "NO gmmaps_autotest_log.txt (did the runner start? is someone logged in?)"; fi
