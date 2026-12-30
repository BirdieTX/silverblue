#!/usr/bin/env bash
set -euo pipefail

# Changes the Logo Menu entries: adds Nerd Font icons, changes some names, and
# removes the "Extensions" entry. The build stops if Logo Menu changes one of
# these entries, or adds a new one, so that the change can be reviewed.
FILE=${FILE:-/usr/share/gnome-shell/extensions/logomenu@aryan_k/extension.js}

fail() {
    echo "ERROR: $1 ($FILE)" >&2
    exit 1
}

# Usage: relabel "original name" "new name"
relabel() {
    local old="new MenuItem(_('$1')" new="new MenuItem(_('$2')"
    grep -qF -- "$old" "$FILE" || fail "menu entry '$1' not found"
    # The dots in the original name must not match other characters
    sed -i "s/${old//./\\.}/$new/g" "$FILE"
    echo "Changed '$1' to '$2'"
}

# Usage: remove "original name"
remove() {
    local old="new MenuItem(_('$1')"
    grep -qF -- "$old" "$FILE" || fail "menu entry '$1' not found"
    sed -i "/${old//./\\.}/d" "$FILE"
    echo "Removed '$1'"
}

[[ -f $FILE ]] || fail "file not found"

relabel "About My System"  "  About My System"
relabel "App Grid"         "󱇚  Applications"
relabel "Software Center"  "󰠲  Software Center"
relabel "System Monitor"   "  System Monitor"
relabel "Terminal"         "  Terminal"
relabel "Force Quit App"   "  Force Quit App"
relabel "Sleep"            "  Sleep"
relabel "Restart..."       "󰜉  Reboot"
relabel "Shut Down..."     "󰐥  Power Off"
relabel "Lock Screen"      "  Lock Screen"
relabel "Log Out..."       "  Log Out"

remove "Extensions"

# Finds entries that have no icon. "Activities" has none on purpose, and lines
# that are commented out do not count.
unknown=$(grep -E "new MenuItem\(_\('[A-Za-z]" "$FILE" | grep -vE "^\s*//|_\('Activities'\)" || true)
[[ -z $unknown ]] || fail "new menu entry found, review it: $unknown"
