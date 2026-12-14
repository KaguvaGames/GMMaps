#!/bin/bash
# [TAP=x,y] emu_run.sh <apk> [seconds] (TAP presses that point of the 2400x1080 screen 14 s after opening): on the Mac mini. Takes the emulator (one user at a time), installs, opens, waits for an autotest
# result line or the time limit, saves log + screenshot to ~/emu/<package>/, closes and removes the app.
export JAVA_HOME=~/tools/jdk17/Contents/Home ANDROID_HOME=~/Library/Android/sdk; B=$ANDROID_HOME/build-tools/35.0.0; A="$ANDROID_HOME/platform-tools/adb -s emulator-5554"
L=~/emu/.lock; mkdir -p ~/emu
for i in $(seq 1 900); do mkdir $L 2>/dev/null && break; P0=$(cat $L/pid 2>/dev/null); [ -n "$P0" ] && ! kill -0 $P0 2>/dev/null && rm -rf $L; sleep 5; done
[ -d $L ] && [ ! -f $L/pid ] && echo $$ > $L/pid; [ "$(cat $L/pid 2>/dev/null)" = $$ ] || { echo "emulator busy"; exit 9; }
trap 'rm -rf $L' EXIT
bash ~/tools/emu_start.sh </dev/null >/dev/null 2>&1
P=$($B/aapt2 dump packagename "$1"); ACT=$($B/aapt2 dump badging "$1" 2>/dev/null | sed -n "s/^launchable-activity: name='\([^']*\)'.*/\1/p" | head -1); O=~/emu/$P; rm -rf $O; mkdir -p $O
echo "package $P activity $ACT"; $A uninstall $P >/dev/null 2>&1
$A install -r -g "$1" 2>&1 | tail -1
$A logcat -c; $A shell am start -W -n "$P/$ACT" 2>&1 | grep -E 'Status|TotalTime|Error'
for k in $(seq 1 12); do sleep 12; $A logcat -d | grep -q "GMMaps autotest" && break; echo "tap $k"; $A shell input swipe ${TAP/,/ } ${TAP/,/ } 180 </dev/null; done
E=$(( $(date +%s) + ${2:-120} )); R=running
while [ $(date +%s) -lt $E ]; do sleep 3; $A logcat -d > $O/log.txt 2>/dev/null
 grep -qE "checks: [0-9]+ passed" $O/log.txt && R="result line"
 $A shell pidof $P >/dev/null || { R="app gone"; break; }; [ "$R" = "result line" ] && { sleep 4; break; }; done
$A exec-out screencap -p > $O/shot.png; $A logcat -d > $O/log.txt; $A shell run-as $P sh -c '"ls -R files; cat files/*autotest*log*"' > $O/files.txt 2>/dev/null
echo "end: $R"; grep -E 'FATAL|AndroidRuntime|signal [0-9]+ \(SIG|UnsatisfiedLink|dlopen failed' $O/log.txt | head -8
grep -iE 'yoyo' $O/log.txt | grep -v 'Unable to get asset' | grep -iE 'FAIL|pass=|passed|autotest|ERROR|SKIP' | sed 's/^[0-9-]* [0-9:.]* *[0-9]* *[0-9]* //' | tail -${3:-15}
$A shell am force-stop $P; $A uninstall $P >/dev/null
