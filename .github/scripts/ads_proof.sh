#!/usr/bin/env bash
# Runs inside the emulator. The app is built in PROFILE mode with ADMOB_PROOF=true,
# so it serves Google's public test units and every placement is live. The question
# is the one the issue asks: does each of the five formats actually appear?
set +e
PKG=$(sed -n 's/^PKG=//p' apk/package.txt | head -1)
ACT=$(sed -n 's/^ACT=//p' apk/package.txt | head -1)
APK=$(find apk -name '*.apk' | head -1)
mkdir -p proof
adb install -r "${APK}"; echo "install exit: $?"
adb logcat -c
adb shell am start -W -n "${PKG}/${ACT}"
sleep 12

shot() { adb shell screencap -p "/sdcard/$1.png"; adb pull "/sdcard/$1.png" "proof/$1.png" >/dev/null 2>&1; }

# 1 banner + 4 native, on the proof screen itself
shot 01_banner_and_native

tap_text() {
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
  adb pull /sdcard/ui.xml /tmp/ui.xml >/dev/null 2>&1
  local bounds
  bounds=$(python3 - "$1" <<'PY'
import re, sys
want = sys.argv[1]
xml = open('/tmp/ui.xml', encoding='utf-8', errors='ignore').read()
for m in re.finditer(r'text="([^"]*)"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', xml):
    if m.group(1).strip() == want:
        x = (int(m.group(2)) + int(m.group(4))) // 2
        y = (int(m.group(3)) + int(m.group(5))) // 2
        print(f"{x} {y}")
        break
PY
)
  if [ -z "${bounds}" ]; then echo "no button named $1"; return 1; fi
  adb shell input tap ${bounds}
}

for pair in "Interstitial 02_interstitial" "App open 03_app_open" "Rewarded 04_rewarded"; do
  set -- ${pair}
  echo "== tapping $1"
  tap_text "$1"
  sleep 10
  shot "$2"
  # dismiss whatever full-screen ad is showing so the next one can load
  adb shell input keyevent 4
  sleep 3
done

adb logcat -d > proof/logcat.txt
echo "== ads lines"; grep -i -E 'Ads:|AdsInit' proof/logcat.txt | tail -30
echo "== verdict"
for f in 01_banner_and_native 02_interstitial 03_app_open 04_rewarded; do
  test -s "proof/$f.png" && echo "$f: captured" || echo "$f: MISSING"
done
ls -la proof
exit 0
