#!/system/bin/sh
MODDIR="${0%/*}/.."
. "$MODDIR/bin/ums-common.sh"

PREV_USB=$(cat "$STATE_DIR/prev_usb_config" 2>/dev/null)
[ -n "$PREV_USB" ] || PREV_USB=$(getprop persist.sys.usb.config 2>/dev/null)
[ -n "$PREV_USB" ] || PREV_USB="mtp,adb"

if detect_gadget; then
    if [ "$GADGET_MODE" = "configfs" ]; then
        echo "" > "$GADGET_DIR/UDC" 2>/dev/null || true
        echo "" > "$GADGET_LUN/file" 2>/dev/null || true
        rm -f "$GADGET_CFG"/function* 2>/dev/null || true
    else
        echo 0 > /sys/class/android_usb/android0/enable 2>/dev/null || true
        echo "" > "$GADGET_LUN/file" 2>/dev/null || true
    fi
fi

setprop sys.usb.config "$PREV_USB"
"$MODDIR/bin/ums-notify.sh" "USB Mass Storage OFF" "Restored USB mode: $PREV_USB"
echo "UMS OFF (restored $PREV_USB)"
