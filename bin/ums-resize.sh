#!/system/bin/sh
MODDIR="${0%/*}/.."
. "$MODDIR/bin/ums-common.sh"

SIZE_GB="$1"
case "$SIZE_GB" in
    ""|*[!0-9]*) echo "Invalid size in GB"; exit 1 ;;
esac
[ "$SIZE_GB" -ge 1 ] && [ "$SIZE_GB" -le 2048 ] || { echo "Size must be 1-2048 GB"; exit 1; }
[ -f "$IMG_PATH" ] || { echo "Image not found at $IMG_PATH"; exit 1; }

"$MODDIR/bin/ums-local-off.sh" || exit 1

CUR_BYTES=$(stat -c %s "$IMG_PATH" 2>/dev/null || wc -c < "$IMG_PATH")
NEW_BYTES=$((SIZE_GB * 1024 * 1024 * 1024))

WAS_ACTIVE=0
if is_ums_active; then
    WAS_ACTIVE=1
    "$MODDIR/bin/ums-off.sh"
    sleep 1
fi

e2fsck -f -y "$IMG_PATH" || exit 1
if [ "$NEW_BYTES" -ge "$CUR_BYTES" ]; then
    sparse_resize_file "$IMG_PATH" "$SIZE_GB" || exit 1
    resize2fs "$IMG_PATH" || exit 1
else
    resize2fs "$IMG_PATH" "${SIZE_GB}G" || exit 1
    sparse_resize_file "$IMG_PATH" "$SIZE_GB" || exit 1
fi

if [ "$WAS_ACTIVE" = "1" ]; then
    "$MODDIR/bin/ums-on.sh"
fi
echo "Resized to ${SIZE_GB}G"
