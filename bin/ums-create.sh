#!/system/bin/sh
MODDIR="${0%/*}/.."
. "$MODDIR/bin/ums-common.sh"

SIZE_GB="$1"
case "$SIZE_GB" in
    ""|*[!0-9]*) echo "Invalid size in GB"; exit 1 ;;
esac
[ "$SIZE_GB" -ge 1 ] && [ "$SIZE_GB" -le 2048 ] || { echo "Size must be 1-2048 GB"; exit 1; }

if [ -f "$IMG_PATH" ]; then
    echo "Image already exists at $IMG_PATH. Use Resize instead."
    exit 1
fi

mkdir -p "$(dirname "$IMG_PATH")" 2>/dev/null || true
sparse_resize_file "$IMG_PATH" "$SIZE_GB" || { echo "Failed to allocate sparse file"; exit 1; }
make_ext4_image "$IMG_PATH" "$DRIVE_LABEL" || { rm -f "$IMG_PATH"; exit 1; }
chmod 0666 "$IMG_PATH" 2>/dev/null || true
chcon u:object_r:system_data_root_file:s0 "$IMG_PATH" 2>/dev/null || true

echo "Created ${SIZE_GB}G sparse ext4 image at $IMG_PATH"
