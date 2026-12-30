#!/usr/bin/env bash
set -euo pipefail

# Hides the "Screen Edges" group (Hot Corner and Window Resize) on the Multitasking
BIN=${BIN:-/usr/bin/gnome-control-center}
REAL=${REAL:-/usr/libexec/gnome-control-center.real}
UI=${UI:-/usr/share/bluebird/cc-multitasking-panel.ui}
RES=/org/gnome/control-center/multitasking/cc-multitasking-panel.ui

# The wrapper is a text file. Do not wrap the wrapper.
if [[ $(head -c 4 "$BIN" | tail -c 3) != ELF ]]; then
    echo "ERROR: $BIN is not the original program" >&2
    exit 1
fi

mkdir -p "$(dirname "$UI")" "$(dirname "$REAL")"

/usr/bin/python3 - "$BIN" "$RES" "$UI" <<'PY'
import re
import sys
import xml.etree.ElementTree as ET

from gi.repository import Gio, GLib

binary, resource, output = sys.argv[1:]
data = open(binary, "rb").read()

# Each resource bundle in the program starts with this mark
layout = None
for mark in re.finditer(b"GVariant", data):
    try:
        bundle = Gio.Resource.new_from_data(GLib.Bytes.new(data[mark.start():]))
        found = bundle.lookup_data(resource, Gio.ResourceLookupFlags.NONE)
    except GLib.Error:
        continue
    layout = found.get_data().decode()
    break
if layout is None:
    sys.exit(f"ERROR: {resource} not found in {binary}")

# Find the group that contains the two rows. Stop if GNOME moved the rows or added others,
# because this would hide too much.
expected = {"hot_corner_row", "active_screen_edges_row"}
root = ET.fromstring(layout)
groups = [
    group
    for group in root.iter("object")
    if group.get("class") == "AdwPreferencesGroup"
    and expected & {row.get("id") for row in group.findall("child/object")}
]
if len(groups) != 1:
    sys.exit(f"ERROR: expected one group with the screen edge rows, found {len(groups)}")
rows = {row.get("id") for row in groups[0].findall("child/object")}
if rows != expected:
    sys.exit(f"ERROR: the screen edges group changed, review it: {rows}")

visible = ET.Element("property", name="visible")
visible.text = "False"
groups[0].insert(0, visible)
ET.ElementTree(root).write(output, encoding="UTF-8", xml_declaration=True)
PY
chmod 644 "$UI"

mv "$BIN" "$REAL"
cat > "$BIN" <<WRAP
#!/usr/bin/bash
export G_RESOURCE_OVERLAYS="$RES=$UI\${G_RESOURCE_OVERLAYS:+:\$G_RESOURCE_OVERLAYS}"
exec "$REAL" "\$@"
WRAP
chmod 755 "$BIN"
echo "Hid the Screen Edges group in GNOME Settings"
