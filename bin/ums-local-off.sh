#!/system/bin/sh
MODDIR="${0%/*}/.."
. "$MODDIR/bin/ums-common.sh"

sync
if nsenter -t 1 -m -- mountpoint -q "$MNT_PATH" 2>/dev/null; then
    nsenter -t 1 -m -- umount "$MNT_PATH" || exit 1
    nsenter -t 1 -m -- rmdir "$MNT_PATH" 2>/dev/null || true
    "$MODDIR/bin/ums-notify.sh" "USB Storage Local" "Local mount ($MNT_PATH) unmounted"
else
    nsenter -t 1 -m -- rmdir "$MNT_PATH" 2>/dev/null || true
fi
