#!/system/bin/sh
MODDIR=${0%/*}
[ "$(cat "$MODDIR/autostart" 2>/dev/null)" = "1" ] || exit 0

while [ "$(getprop sys.boot_completed)" != "1" ]; do
    sleep 2
done
sleep 5

"$MODDIR/bin/ums-on.sh" >/dev/null 2>&1
