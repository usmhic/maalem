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
# Maestro can miss its first launch while a phone that just started is still busy, so it warms up first.
printf 'appId: ma.maalem.app\n---\n- launchApp\n' > warm-up.yaml
for try in 1 2 3; do
  "$RUNNER_TEMP/maestro/bin/maestro" test --debug-output "debug-warm-up-$try" --flatten-debug-output \
    warm-up.yaml && break
  tail -n 30 "debug-warm-up-$try/maestro.log" | cut -c 1-400
  sleep 15
done
failed=0
for walk in book arabic; do
  "$RUNNER_TEMP/maestro/bin/maestro" test --env PASSWORD="$SEED_DEMO_PASSWORD" \
    --debug-output "debug-$walk" --flatten-debug-output "../apps/mobile/walkthrough/$walk.yaml" || failed=1
  if [ "$walk" = book ] && [ "$(uname)" = Darwin ]; then
    M="$RUNNER_TEMP/maestro/bin/maestro"
    xcrun simctl io booted screenshot 90-stuck.png
    pid=$(pgrep -f 'Runner.app/Runner' | head -1); ps -o pid,%cpu,stat,command -p "$pid"
    sample "$pid" 3 -file sample.txt > /dev/null 2>&1; grep -vE '^ *$' sample.txt | head -n 90 | cut -c 1-200
    "$M" hierarchy 2> /dev/null > tree.json; wc -c tree.json; grep -oE '"(accessibilityText|text|value|title)" *: *"[^"]+"' tree.json | sort | uniq -c | head -n 70
    printf 'appId: ma.maalem.app\n---\n- tapOn:\n    point: 50%%,90%%\n- waitForAnimationToEnd\n- takeScreenshot: 91-tapped\n' > poke.yaml
    "$M" test poke.yaml
    sleep 10
    xcrun simctl io booted screenshot 92-later.png
    "$M" hierarchy 2> /dev/null | grep -oE '"(accessibilityText|text)" *: *"[^"]+"' | sort | uniq -c | head -n 40
    tail -n 8 "$RUNNER_TEMP/api.log"
  fi
done
# What the app asked the API, and what it answered.
tail -n 60 "$RUNNER_TEMP/api.log" | cut -c 1-300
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
