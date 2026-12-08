#!/usr/bin/env bash
# Makes the screenshots of every skin (build/preview/, which git ignores) and
# copies the set the promo page uses to docs/site/img/ as JPEGs.
#
#   tool/preview/publish.sh          (macOS: uses sips)
set -euo pipefail
cd "$(dirname "$0")/../.."
rm -rf build/preview
flutter test test_preview --update-goldens
out=docs/site/img
rm -f "$out"/*.jpg
mkdir -p "$out"
pick() { # skin page size
  sips -s format jpeg -s formatOptions 72 "build/preview/$1/$2-$3.png" --out "$out/$1-$2-$3.jpg" >/dev/null
}
for skin in klassisk futuristisk tegneserie nordlys blommeklip; do
  for size in desktop mobil; do pick "$skin" feed "$size"; done
done
pick tegneserie gruppe desktop
pick tegneserie udseende mobil
pick futuristisk samtale mobil
du -sh "$out"
