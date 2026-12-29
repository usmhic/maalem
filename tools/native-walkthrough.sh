#!/usr/bin/env bash
# For .github/workflows/mobile-native.yml: walks through the app on the simulator that is running and keeps
# the pictures in walkthrough/. All walks run, so one problem does not hide another.
set -uo pipefail
cd "$(dirname "$0")/.."
curl --silent --show-error --fail --location --output "$RUNNER_TEMP/maestro.zip" \
  "https://github.com/mobile-dev-inc/maestro/releases/download/cli-$MAESTRO_VERSION/maestro.zip"
unzip -q "$RUNNER_TEMP/maestro.zip" -d "$RUNNER_TEMP"
mkdir -p walkthrough && cd walkthrough
# A busy emulator reports its own home screen as frozen, over the app. That is not about the app.
[ "$(uname)" = Linux ] && adb shell settings put global hide_error_dialogs 1
walk() { # name, file, extra options of maestro
  # A busy emulator can drop its connection for a moment.
  [ "$(uname)" = Linux ] && timeout 60 adb wait-for-device
  # The home screen may have frozen before that setting; closing it takes its message away.
  [ "$(uname)" = Linux ] && adb shell am force-stop com.google.android.apps.nexuslauncher
  "$RUNNER_TEMP/maestro/bin/maestro" ${DEVICE:+--device "$DEVICE"} test --debug-output "$PWD/debug-$1" \
    --flatten-debug-output "${@:3}" "$2" && return
  tail -n 30 "$PWD/debug-$1/maestro.log" | cut -c 1-400
  # The connection to the emulator broke, which says nothing about the app: again from the start, twice at most.
  if [ "${again:-0}" -lt 2 ] && grep -q 'device offline' "$PWD/debug-$1/maestro.log"; then
    sleep 5
    again=$((${again:-0} + 1)) walk "$@"
    return
  fi
  return 1
}

# A simulator that has just started keeps the Mac busy for minutes, and then no app answers a tap in time.
settle() {
  [ "$(uname)" = Linux ] && return
  for _ in $(seq 40); do
    load=$(sysctl -n vm.loadavg | awk '{ print int($2) }')
    [ "$load" -lt 8 ] && break
    sleep 15
  done
  echo "The Mac's load is $load."
}
# Maestro can miss its first launch while a phone that just started is still busy, so it warms up first.
printf 'appId: ma.maalem.app\n---\n- launchApp\n' > warm-up.yaml
settle
# The first time someone types, the iPhone explains its keyboard, over the form.
[ "$(uname)" = Linux ] ||
  xcrun simctl spawn "$DEVICE" defaults write com.apple.keyboard.preferences DidShowContinuousPathIntroduction -bool true
for try in 1 2 3; do
  walk "warm-up-$try" warm-up.yaml && break
  sleep 15
done
failed=0
asked() { [[ " ${WALKS:-book arabic pro sizes} " == *" $1 "* ]]; }
for name in book arabic pro; do
  asked "$name" || continue
  walk "$name" "../apps/mobile/walkthrough/$name.yaml" --env PASSWORD="$SEED_DEMO_PASSWORD" || failed=1
done
# The same screens on other sizes: a small phone, a phone on its side, and a tablet both ways up.
sizes=../apps/mobile/walkthrough/sizes.yaml
if ! asked sizes; then
  echo 'Not on other sizes this time.'
elif [ "$(uname)" = Linux ]; then
  size() { # name, pixels, density, night
    adb shell wm size "$2" && adb shell wm density "$3" && adb shell cmd uimode night "$4" && sleep 5
    walk "$1" $sizes --env NAME="$1" --env ORIENTATION= || failed=1
  }
  size small 720x1280 320 no
  size side 2400x1080 420 yes
  size tablet 1600x2560 320 yes
  size wide 2560x1600 320 no
  adb shell wm size reset && adb shell wm density reset && adb shell cmd uimode night no
elif [ -n "${TABLET:-}" ]; then
  walk side $sizes --env NAME=side --env ORIENTATION=landscape || failed=1
  # One simulator at a time: two make the Mac crawl.
  xcrun simctl shutdown "$DEVICE"
  xcrun simctl boot "$TABLET" && xcrun simctl bootstatus "$TABLET" && xcrun simctl install "$TABLET" "$APP"
  settle
  xcrun simctl ui "$TABLET" appearance dark
  for way in portrait landscape; do
    DEVICE=$TABLET walk "ipad-$way" $sizes --env NAME="ipad-$way" --env ORIENTATION="$way" || failed=1
  done
fi
# What the app asked the API, and what it answered.
tail -n 40 "$RUNNER_TEMP/api.log" | cut -c 1-300
# Why the app closed, if it did.
if [ "$(uname)" = Linux ]; then
  adb logcat -b crash -d | tail -n 150
else
  xcrun simctl spawn booted log show --last 10m --style compact --predicate 'process == "Runner"' 2> /dev/null |
    grep -E '\(Flutter\)' | tail -n 150 | cut -c 1-400
  find ~/Library/Logs/DiagnosticReports -name '*.ips' -exec head -c 6000 {} \; 2> /dev/null
fi
# A small contact sheet in the log, for those who cannot download the artifact.
python3 -m venv "$RUNNER_TEMP/py" && "$RUNNER_TEMP/py/bin/pip" install --quiet pillow
"$RUNNER_TEMP/py/bin/python" ../tools/native-contact-sheet.py . || true
exit $failed
