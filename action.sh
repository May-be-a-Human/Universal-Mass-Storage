#!/system/bin/sh
MODDIR=${0%/*}
. "$MODDIR/bin/ums-common.sh"

if is_ums_active; then
    echo "- Turning OFF USB Mass Storage..."
    "$MODDIR/bin/ums-off.sh"
else
    echo "- Turning ON USB Mass Storage..."
    "$MODDIR/bin/ums-on.sh"
fi
