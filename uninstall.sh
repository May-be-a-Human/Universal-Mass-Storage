#!/system/bin/sh
MODDIR=${0%/*}
if [ -f "$MODDIR/bin/ums-off.sh" ]; then
    "$MODDIR/bin/ums-off.sh" >/dev/null 2>&1 || true
fi
if [ -f "$MODDIR/bin/ums-local-off.sh" ]; then
    "$MODDIR/bin/ums-local-off.sh" >/dev/null 2>&1 || true
fi
rm -rf /data/adb/universal-ums-state 2>/dev/null || true
