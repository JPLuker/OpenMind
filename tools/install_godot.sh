#!/usr/bin/env bash
# Installs the official Godot editor and the export templates a job needs, and
# checks each download against the SHA-512 Godot publishes (SECURITY-BASELINE.md).
#   tools/install_godot.sh [linux] [android]
# Puts ./godot in the current folder and templates under $XDG_DATA_HOME.
set -euo pipefail
VERSION="4.7.2"
EDITOR_SHA512="9aa00f7a605200940bce3027a567b782f49bd8e940dd06ae9e987bd65aee1b1467edd56ed84fcdcbdd44354bf613bdbb4e5d2913e925850368e150c59ed54c65"
TEMPLATES_SHA512="ca4d71c4d7b81dfc15d1a98baa07534aa95b03fdda78a0075b06672e1648d2e5f40980c9adc28d23e1b92e732ee7bf3461997aa804af74ec2fcd7a93ccb84079"
BASE="https://github.com/godotengine/godot/releases/download/${VERSION}-stable"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

curl --fail --location --retry 3 --silent --show-error -o "$work/godot.zip" "$BASE/Godot_v${VERSION}-stable_linux.x86_64.zip"
echo "$EDITOR_SHA512  $work/godot.zip" | sha512sum -c -
unzip -q "$work/godot.zip" -d "$work"
mv "$work/Godot_v${VERSION}-stable_linux.x86_64" ./godot
chmod +x ./godot

wanted=("templates/version.txt")
for target in "$@"; do
  case "$target" in
    linux) wanted+=("templates/linux_release.x86_64") ;;
    android) wanted+=("templates/android_release.apk" "templates/android_debug.apk") ;;
    *) echo "Unknown export target: $target" >&2; exit 1 ;;
  esac
done
if [ "$#" -gt 0 ]; then
  curl --fail --location --retry 3 --silent --show-error -o "$work/templates.tpz" "$BASE/Godot_v${VERSION}-stable_export_templates.tpz"
  echo "$TEMPLATES_SHA512  $work/templates.tpz" | sha512sum -c -
  dest="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/${VERSION}.stable"
  mkdir -p "$dest"
  unzip -o -j -q "$work/templates.tpz" "${wanted[@]}" -d "$dest"
  ls -l "$dest"
fi
./godot --version
