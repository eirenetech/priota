#!/usr/bin/env bash
# Installs Priota for the current user (no sudo):
#   ~/.local/share/priota/          the app (the whole Flutter bundle)
#   ~/.local/bin/priota             a link to start it
#   ~/.local/share/applications/    the menu entry
#   ~/.local/share/icons/hicolor/   the icon, 16 to 512 px and scalable
# Run it from the unpacked release folder: ./install.sh
# Remove again with: ./install.sh --uninstall
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
data="${XDG_DATA_HOME:-$HOME/.local/share}"
bin="$HOME/.local/bin"
app_dir="$data/priota"
desktop="$data/applications/com.eirenetech.priota.desktop"
icons="$data/icons/hicolor"

if [[ "${1:-}" == "--uninstall" ]]; then
  rm -rf "$app_dir" "$bin/priota" "$desktop"
  rm -f "$icons"/*/apps/priota.png "$icons"/scalable/apps/priota.svg
  echo "Priota er fjernet."
  exit 0
fi

if [[ ! -x "$here/bundle/priota" ]]; then
  echo "Fandt ikke bundle/priota ved siden af install.sh." >&2
  exit 1
fi

if ! ldconfig -p 2>/dev/null | grep -q libgstreamer-1.0; then
  echo "Bemærk: GStreamer mangler, så lyd kan ikke afspilles i Priota." >&2
  echo "        Installér den med fx: sudo apt install gstreamer1.0-plugins-good" >&2
fi

if ! ldconfig -p 2>/dev/null | grep -q libsecret-1; then
  echo "Bemærk: libsecret mangler, så Priota kan ikke huske dit login." >&2
  echo "        Installér den med fx: sudo apt install libsecret-1-0" >&2
fi

rm -rf "$app_dir"
mkdir -p "$app_dir" "$bin" "$(dirname "$desktop")" "$icons"
cp -R "$here/bundle/." "$app_dir/"
ln -sf "$app_dir/priota" "$bin/priota"
sed "s|^Exec=.*|Exec=$app_dir/priota|" "$here/com.eirenetech.priota.desktop" > "$desktop"
if [[ -d "$here/icons/hicolor" ]]; then
  cp -R "$here/icons/hicolor/." "$icons/"
else
  mkdir -p "$icons/256x256/apps"
  cp "$here/priota.png" "$icons/256x256/apps/priota.png"
fi
command -v update-desktop-database >/dev/null && update-desktop-database "$data/applications" || true
command -v gtk-update-icon-cache >/dev/null && gtk-update-icon-cache -q "$data/icons/hicolor" || true

echo "Priota er installeret. Start den fra programmenuen eller med: priota"
case ":$PATH:" in *":$bin:"*) ;; *) echo "(Tilføj $bin til PATH for at kunne skrive 'priota'.)";; esac
