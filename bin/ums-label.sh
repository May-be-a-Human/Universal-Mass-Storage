#!/system/bin/sh
MODDIR="${0%/*}/.."
. "$MODDIR/bin/ums-common.sh"

NEW_LABEL=$(printf '%s' "$1" | tr -cd 'A-Za-z0-9_-' | cut -c1-16)
[ -n "$NEW_LABEL" ] || { echo "Invalid label (use 1-16 alphanumeric, _ or - characters)"; exit 1; }
[ -f "$IMG_PATH" ] || { echo "Image not found at $IMG_PATH"; exit 1; }

if is_ums_active; then
    echo "Turn OFF USB Mass Storage first before renaming the volume label."
    exit 1
fi
"$MODDIR/bin/ums-local-off.sh" || exit 1

if command -v tune2fs >/dev/null 2>&1; then
    tune2fs -L "$NEW_LABEL" "$IMG_PATH" || exit 1
elif command -v e2label >/dev/null 2>&1; then
    e2label "$IMG_PATH" "$NEW_LABEL" || exit 1
else
    echo "Error: neither tune2fs nor e2label found"
    exit 1
fi

# Persist custom label & matching local mount path
TMP_CFG="$MODDIR/config.env.tmp"
grep -v -E '^(DRIVE_LABEL|MNT_PATH)=' "$MODDIR/config.env" 2>/dev/null > "$TMP_CFG" || true
printf 'DRIVE_LABEL="%s"\nMNT_PATH="/mnt/%s"\n' "$NEW_LABEL" "$NEW_LABEL" >> "$TMP_CFG"
mv -f "$TMP_CFG" "$MODDIR/config.env"

echo "Volume label updated to $NEW_LABEL (/mnt/$NEW_LABEL)"
