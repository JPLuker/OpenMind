#!/usr/bin/env bash
# Run every test. Fails on a failed check, a non-zero exit, or any script error
# printed along the way (Godot keeps running after those, so they're caught here).
#   GODOT=/path/to/godot tools/run_tests.sh
set -uo pipefail
GODOT="${GODOT:-godot}"
cd "$(dirname "$0")/.."
status=0
if [ ! -d .godot/imported ]; then
  timeout 600 "$GODOT" --headless --path . --import > /dev/null 2>&1 || true
fi
for test in core_test content_test ui_test workout_test; do
  out="$(timeout 180 "$GODOT" --headless --path . --script "res://tests/$test.gd" 2>&1)"
  code=$?
  echo "$out" | grep -E "checks,|FAIL" || true
  if [ $code -ne 0 ] || echo "$out" | grep -qE "SCRIPT ERROR|Parse Error|ERROR:"; then
    echo "$out" | grep -A3 -E "SCRIPT ERROR|Parse Error|ERROR:" | head -40
    echo "== $test FAILED (exit $code)"
    status=1
  fi
done
python3 tools/check_art.py || status=1
python3 tools/check_contrast.py || status=1
python3 tools/check_docs.py || status=1
python3 tools/build_content.py --check || status=1
exit $status
