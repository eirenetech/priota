#!/usr/bin/env bash
# Makes the screenshots of every skin and copies a set to docs/preview/ as
# JPEGs (the full PNGs stay in build/preview/, which git ignores).
#
#   tool/preview/publish.sh          (macOS: uses sips)
set -euo pipefail
cd "$(dirname "$0")/../.."
rm -rf build/preview
flutter test test_preview --update-goldens
out=docs/preview
rm -f "$out"/*.jpg
mkdir -p "$out"
pick() { # skin page size
  sips -s format jpeg -s formatOptions 72 "build/preview/$1/$2-$3.png" --out "$out/$1-$2-$3.jpg" >/dev/null
}
for skin in klassisk futuristisk tegneserie; do
  for page in feed gruppe samtale opslag udseende; do
    for size in desktop mobil; do pick "$skin" "$page" "$size"; done
  done
done
for skin in nordlys blommeklip; do
  pick "$skin" feed desktop
  pick "$skin" samtale desktop
done
du -sh "$out"
