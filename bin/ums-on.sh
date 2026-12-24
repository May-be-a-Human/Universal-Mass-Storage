#!/system/bin/sh
MODDIR="${0%/*}/.."
. "$MODDIR/bin/ums-common.sh"

[ -f "$IMG_PATH" ] || { echo "Disk image not found at $IMG_PATH. Create it in the WebUI first."; exit 1; }
detect_gadget || { echo "Kernel does not expose ConfigFS mass_storage or legacy android_usb."; exit 1; }

"$MODDIR/bin/ums-local-off.sh" || exit 1

# Save current USB config before switching so ums-off.sh can restore it
CUR_USB=$(getprop sys.usb.config 2>/dev/null)
if [ -n "$CUR_USB" ] && [ "$CUR_USB" != "none" ] && [ "$CUR_USB" != "mass_storage" ]; then
    echo "$CUR_USB" > "$STATE_DIR/prev_usb_config"
fi

if [ "$GADGET_MODE" = "configfs" ]; then
    UDC_DEV=$(detect_udc)
    [ -n "$UDC_DEV" ] || { echo "No UDC controller found in /sys/class/udc"; exit 1; }

    setprop sys.usb.config none
    sleep 1
    echo "" > "$GADGET_DIR/UDC" 2>/dev/null || true
    rm -f "$GADGET_CFG"/function* 2>/dev/null || true

    echo 0 > "$GADGET_LUN/cdrom" 2>/dev/null || true
    echo 0 > "$GADGET_LUN/ro" 2>/dev/null || true
    echo 1 > "$GADGET_LUN/removable" 2>/dev/null || true
    echo 1 > "$GADGET_LUN/nofua" 2>/dev/null || true
    echo "$IMG_PATH" > "$GADGET_LUN/file" || { echo "Failed to bind $IMG_PATH to $GADGET_LUN/file"; exit 1; }

    ln -s "$GADGET_FUNC" "$GADGET_CFG/function0" || { echo "Failed to link $GADGET_FUNC"; exit 1; }
    echo "$UDC_DEV" > "$GADGET_DIR/UDC" || { echo "Failed to bind UDC $UDC_DEV"; exit 1; }
else
    # Legacy android_usb mode
    echo 0 > /sys/class/android_usb/android0/enable 2>/dev/null || true
    echo "$IMG_PATH" > "$GADGET_LUN/file" || { echo "Failed to bind $IMG_PATH"; exit 1; }
    echo "mass_storage" > /sys/class/android_usb/android0/functions 2>/dev/null || true
    echo 1 > /sys/class/android_usb/android0/enable 2>/dev/null || true
fi

"$MODDIR/bin/ums-notify.sh" "USB Mass Storage ON" "Exposed $IMG_PATH ($DRIVE_LABEL) over USB"
echo "UMS ON ($GADGET_MODE)"
