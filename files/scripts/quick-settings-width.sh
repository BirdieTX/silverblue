#!/usr/bin/env bash
set -euo pipefail

# Makes the quick settings buttons wider, so that long labels fit. GNOME Shell loads
# this style sheet with Caffeine, but the style applies to all the buttons.
# The GNOME default is 12em. Increase WIDTH if a label is still cut off.
WIDTH=${WIDTH:-13em}
DIR=${DIR:-/usr/share/gnome-shell/extensions/caffeine@patapon.info}
FILE="$DIR/stylesheet.css"

if [[ ! -d $DIR ]]; then
    echo "ERROR: $DIR not found" >&2
    exit 1
fi

# Caffeine has no style sheet of its own now. Stop if an update adds one.
if compgen -G "$DIR/*.css" > /dev/null; then
    echo "ERROR: Caffeine now has its own style sheet in $DIR, review it" >&2
    exit 1
fi

cat > "$FILE" <<CSS
.quick-toggle,
.quick-toggle-has-menu {
    min-width: $WIDTH;
    max-width: $WIDTH;
}

/* The part of a button to the left of its arrow must keep its automatic width */
.quick-toggle-has-menu .quick-toggle {
    min-width: auto;
    max-width: auto;
}

/* The battery button must keep its small size */
.quick-settings-system-item .power-item {
    min-width: 0;
}
CSS
chmod 644 "$FILE"
echo "Set the quick settings button width to $WIDTH"
