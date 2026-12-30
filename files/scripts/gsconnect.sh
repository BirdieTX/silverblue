#!/usr/bin/env bash
set -euo pipefail

# Shows GSConnect as "KDE Connect".
EXT=${EXT:-/usr/share/gnome-shell/extensions/gsconnect@andyholmes.github.io/extension.js}
APPS=${APPS:-/usr/share/applications}
ID=org.gnome.Shell.Extensions.GSConnect

# Usage: replace FILE "old text" "new text"
replace() {
    local file="$1" old="$2" new="$3"
    if ! grep -qF -- "$old" "$file"; then
        echo "ERROR: text $old not found in $file" >&2
        exit 1
    fi
    sed -i "s/${old//./\\.}/$new/" "$file"
    echo "Changed $old to $new"
}

# Quick settings label and the heading of its menu
replace "$EXT" "title: 'GSConnect'" "title: 'KDE Connect'"
replace "$EXT" "GSConnect-symbolic', 'GSConnect'" "GSConnect-symbolic', 'KDE Connect'"

# App names, which GNOME shows for notifications and windows
replace "$APPS/$ID.desktop" "Name=GSConnect" "Name=KDE Connect"
replace "$APPS/$ID.Preferences.desktop" "Name=GSConnect Preferences" "Name=KDE Connect Settings"
