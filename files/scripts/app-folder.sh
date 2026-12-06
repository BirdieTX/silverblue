#!/usr/bin/env bash
set -euo pipefail

LISTS=${LISTS:-/usr/share/bluebird/app-folders}
DB_DIR=${DB_DIR:-/etc/dconf/db/distro.d}
BASE="$DB_DIR/10-app-folders"
OUT="$DB_DIR/20-bluebird-app-folders"

to_array() {
    local items joined
    mapfile -t items < <(grep -vE '^\s*(#|$)' "$1" | sed 's/^\s*//; s/\s*$//; /\.desktop$/! s/$/.desktop/')
    if (( ${#items[@]} == 0 )); then
        printf '@as []'
        return
    fi
    printf -v joined "'%s', " "${items[@]}"
    printf '[%s]' "${joined%, }"
}

children=$(sed -n 's/^folder-children=//p' "$BASE")

shopt -s nullglob
for list in "$LISTS"/*; do
    [[ -f $list ]] || continue
    name=$(basename "$list")
    id=${name^}


    if [[ $children != *"'$id'"* ]]; then
        echo "ERROR: Folder '$id' (from $list) is not in folder-children in $BASE" >&2
        exit 1
    fi

    printf '[org/gnome/desktop/app-folders/folders/%s]\n' "$id"
    printf 'apps=%s\n\n' "$(to_array "$list")"
done > "$OUT"

TEST=$(mktemp -d)
dconf compile "$TEST/db" "$DB_DIR"
rm -rf "$TEST"

echo "Wrote $OUT"