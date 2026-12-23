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
tap 910 2230; shot 09-stopwatch 3
tap 170 2230; sleep 2
adb shell cmd uimode night no; shot 10-alarms-light 4
adb logcat -d > "$out/logcat.txt"
adb shell pidof "$pkg" || { echo "App is not running"; exit 1; }
! grep -E "FATAL EXCEPTION|E/flutter" "$out/logcat.txt"
