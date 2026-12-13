#!/usr/bin/env bash
set -euo pipefail

# Hides desktop entries from the app grid. Add more file names to this list if needed.
APPS=(
    kvantummanager.desktop
    Alacritty.desktop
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