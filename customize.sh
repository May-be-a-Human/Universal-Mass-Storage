#!/system/bin/sh
# Universal USB Mass Storage (UMS) - Installer

ui_print "- Universal USB Mass Storage (UMS) v1"
ui_print "- Device: $(getprop ro.product.model) (Android $(getprop ro.build.version.release), SDK $(getprop ro.build.version.sdk))"

# Check ConfigFS / legacy UMS support
FOUND_GADGET=0
for g in /config/usb_gadget/* /sys/kernel/config/usb_gadget/*; do
    if [ -d "$g" ]; then
        FOUND_GADGET=1
        break
    fi
done

if [ "$FOUND_GADGET" = "1" ]; then
    ui_print "- USB ConfigFS gadget detected"
elif [ -d /sys/class/android_usb/android0/f_mass_storage ]; then
    ui_print "- Legacy android_usb f_mass_storage detected"
else
    ui_print "! Warning: Neither ConfigFS usb_gadget nor legacy f_mass_storage found right now."
    ui_print "! Module will still install; ensure your kernel supports USB Mass Storage."
fi

# Check required filesystem tools
for bin in e2fsck resize2fs; do
    if ! command -v "$bin" >/dev/null 2>&1; then
        ui_print "! Warning: '$bin' not found in PATH (resize/fsck may be unavailable)"
    fi
done

# Preserve autostart setting across upgrades
OLD_MOD="/data/adb/modules/universal-ums"
if [ -f "$OLD_MOD/autostart" ]; then
    cp -f "$OLD_MOD/autostart" "$MODPATH/autostart"
else
    echo "0" > "$MODPATH/autostart"
fi

if [ -f "$OLD_MOD/config.env" ]; then
    cp -f "$OLD_MOD/config.env" "$MODPATH/config.env"
fi

set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm_recursive "$MODPATH/bin" 0 0 0755 0755
[ -f "$MODPATH/service.sh" ] && set_perm "$MODPATH/service.sh" 0 0 0755
[ -f "$MODPATH/action.sh" ] && set_perm "$MODPATH/action.sh" 0 0 0755
[ -f "$MODPATH/uninstall.sh" ] && set_perm "$MODPATH/uninstall.sh" 0 0 0755

ui_print "- Installation complete. Open WebUI in KernelSU/APatch or tap Action to manage."
