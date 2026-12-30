#!/usr/bin/env bash
set -euo pipefail

# This script fixes a problem I was having with the alphabetical-app-grid extension. After doing a
# dconf reset, or installing new software, app folders ended up not actually sorting alphabetically
# unless an app was manually sorted within the folder first. This was a pretty niche issue that I
# had specifically because of the way I was testing updates and creating custom app-folders, but if
# the logic of this ends up working the way I think it does, I might open a PR to get these changes
# upstream to alphabetical-app-grid.

EXT=${EXT:-/usr/share/gnome-shell/extensions/AlphabeticalAppGrid@stuarthayhurst}
FILE="$EXT/extension.js"
ANCHOR='  _patchShell() {'

if [[ ! -f "$FILE" ]]; then
    echo "ERROR: $FILE not found" >&2
    exit 1
fi

if grep -qF 'FolderView' "$FILE"; then
    echo "ERROR: $FILE already changes FolderView. Check if this patch is still needed." >&2
    exit 1
fi

for text in "$ANCHOR" 'this._injectionManager = new InjectionManager();' 'this._extensionSettings = extensionSettings;' \
    "import * as AppDisplay from 'resource:///org/gnome/shell/ui/appDisplay.js';" "get_boolean('sort-folder-contents')"; do
    if [[ $(grep -cF -- "$text" "$FILE") -ne 1 ]]; then
        echo "ERROR: Expected exactly one match in $FILE for: $text" >&2
        exit 1
    fi
done

PATCH=$(mktemp)
cat > "$PATCH" <<'EOF'
    //Bluebird: sort every app in a folder
    this._injectionManager.overrideMethod(AppDisplay.FolderView.prototype,
      '_loadApps', (originalLoadApps) => {
        let extensionSettings = this._extensionSettings;
        return function _loadAppsWrapper() {
          let icons = originalLoadApps.call(this);
          if (extensionSettings.get_boolean('sort-folder-contents')) {
            this._apps.sort((a, b) =>
              a.get_name().toLowerCase().localeCompare(b.get_name().toLowerCase()));
          }
          return icons;
        };
      });

EOF
sed -i "/^  _patchShell() {\$/r $PATCH" "$FILE"
rm -f "$PATCH"

if ! grep -qF 'AppDisplay.FolderView.prototype' "$FILE"; then
    echo "ERROR: The patch was not added to $FILE" >&2
    exit 1
fi

echo "Patched $FILE"
