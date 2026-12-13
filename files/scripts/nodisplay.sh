#!/usr/bin/env bash
set -euo pipefail

# Hides desktop entries from the app grid. Add more file names to this list if needed.
APPS=(
    Alacritty.desktop
    btop.desktop
    htop.desktop
    kvantummanager.desktop
    nvtop.desktop
    org.gnome.Extensions.desktop
    qt5ct.desktop
    qt6ct.desktop
    yazi.desktop
)

for app in "${APPS[@]}"; do
    file="/usr/share/applications/$app"
    if [[ ! -f "$file" ]]; then
        echo "ERROR: $file not found" >&2
        exit 1
    fi
    sed -i '/^NoDisplay=/d' "$file"
    sed -i '/^\[Desktop Entry\]/a NoDisplay=true' "$file"
    echo "Hid $app"
done