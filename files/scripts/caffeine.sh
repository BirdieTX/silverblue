#!/usr/bin/env bash
set -euo pipefail

# Changes the text that Caffeine shows, so that it looks like a system feature.
DIR=${DIR:-/usr/share/gnome-shell/extensions/caffeine@patapon.info}

replace() {
    local file="$DIR/$1" old="$2" new="$3"
    if ! grep -qF -- "$old" "$file"; then
        echo "ERROR: text $old not found in $file" >&2
        exit 1
    fi
    sed -i "s/$old/$new/g" "$file"
    echo "Changed $old to $new"
}

# Quick settings label, timer menu heading and popups
replace extension.js "_('Caffeine')" "_('Disable Sleep')"
replace extension.js "_('Caffeine Timer')" "_('Duration')"
replace extension.js "_('Caffeine enabled')" "_('Automatic sleep has been disabled')"
replace extension.js "_('Caffeine disabled')" "_('Automatic sleep has been enabled')"

# Title of the preferences window
replace metadata.json '"name": "Caffeine"' '"name": "Disable Sleep"'