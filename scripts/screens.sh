#!/usr/bin/env bash
# Installs the app on a running 1080x2400 emulator and photographs its screens.
set -euo pipefail
apk="$1"; out="$2"; pkg=org.pyfold.yolochrono
mkdir -p "$out"
shot() { sleep "${2:-3}"; adb exec-out screencap -p > "$out/$1.png"; }
tap() { adb shell input tap "$1" "$2"; }

adb install -r -g "$apk"
adb shell settings put system time_12_24 24
adb shell cmd uimode night yes
adb shell locksettings set-disabled false || true
adb logcat -c
adb shell monkey -p "$pkg" -c android.intent.category.LAUNCHER 1
shot 01-welcome 25
tap 540 2190; shot 02-alarms-empty 5
tap 420 230;  sleep 1
adb shell am start -a android.intent.action.SET_ALARM -p "$pkg" --ei android.intent.extra.alarm.HOUR 7 --ei android.intent.extra.alarm.MINUTES 30 --es android.intent.extra.alarm.MESSAGE Work --ez android.intent.extra.alarm.SKIP_UI true || true
shot 03-alarms 9
tap 990 190; shot 04-settings 4
tap 540 900; shot 05-settings-group 4
adb shell input keyevent BACK; sleep 1; adb shell input keyevent BACK; sleep 1
tap 420 2230; shot 06-clock 3
tap 130 1960; shot 07-night 3
tap 540 1200; sleep 2
tap 660 2230; shot 08-timer 3
tap 910 2230; sleep 2; tap 960 1930; sleep 2; tap 760 1930; sleep 2; shot 09-stopwatch 1
tap 170 2230; sleep 2
adb shell cmd uimode night no; shot 10-alarms-light 4

# A real alarm must ring on the lock screen.
now=$(adb shell date +%H:%M | tr -d '\r'); at=$(date -d "$now 2 minutes" +%H:%M)
adb shell am start -a android.intent.action.SET_ALARM -p "$pkg" --ei android.intent.extra.alarm.HOUR "$((10#${at%:*}))" --ei android.intent.extra.alarm.MINUTES "$((10#${at#*:}))" --es android.intent.extra.alarm.MESSAGE Ring --ez android.intent.extra.alarm.SKIP_UI true
sleep 5; adb shell input keyevent SLEEP
for _ in $(seq 1 40); do
  sleep 4
  adb shell dumpsys audio > "$out/audio.txt"
  if grep -qE "usage=USAGE_ALARM.*state:started|state:started.*usage=USAGE_ALARM" "$out/audio.txt"; then rang=1; break; fi
done
shot 11-ringing 3
adb logcat -d > "$out/logcat.txt"
adb shell pidof "$pkg" || { echo "App is not running"; exit 1; }
[ -n "${rang:-}" ] || { echo "The alarm did not ring"; exit 1; }
! grep -E "Error registering plugin|FATAL EXCEPTION|E/flutter" "$out/logcat.txt"
