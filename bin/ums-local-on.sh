#!/system/bin/sh
MODDIR="${0%/*}/.."
. "$MODDIR/bin/ums-common.sh"

[ -f "$IMG_PATH" ] || { echo "Image not found at $IMG_PATH"; exit 1; }
if is_ums_active; then
    echo "Turn OFF USB Mass Storage first (and unplug USB cable) before mounting locally."
    exit 1
fi

nsenter -t 1 -m -- mkdir -p "$MNT_PATH"
if nsenter -t 1 -m -- mountpoint -q "$MNT_PATH" 2>/dev/null; then
    "$MODDIR/bin/ums-notify.sh" "USB Storage Local" "Mounted locally at $MNT_PATH"
    exit 0
fi

nsenter -t 1 -m -- mount -t ext4 -o loop,rw,noatime "$IMG_PATH" "$MNT_PATH" || exit 1
"$MODDIR/bin/ums-notify.sh" "USB Storage Local" "Mounted locally at $MNT_PATH"
echo "Mounted locally at $MNT_PATH"
