#!/system/bin/sh
# Shared detection & helper library for Universal USB Mass Storage (UMS)

MODDIR="${MODDIR:-$(cd "${0%/*}/.." && pwd)}"
STATE_DIR="/data/adb/universal-ums-state"
mkdir -p "$STATE_DIR" 2>/dev/null || true

# Load optional user overrides (IMG_PATH, MNT_PATH, DRIVE_LABEL)
[ -f "$MODDIR/config.env" ] && . "$MODDIR/config.env"

# Support migrating from legacy /data/openwrt_disk.img if present
if [ -z "$IMG_PATH" ]; then
    if [ -f /data/ums_disk.img ]; then
        IMG_PATH="/data/ums_disk.img"
    elif [ -f /data/openwrt_disk.img ]; then
        IMG_PATH="/data/openwrt_disk.img"
    else
        IMG_PATH="/data/ums_disk.img"
    fi
fi

detect_device_label() {
    local raw clean
    raw=$(getprop ro.product.marketname 2>/dev/null)
    [ -n "$raw" ] || raw=$(getprop ro.product.model 2>/dev/null)
    clean=$(printf '%s' "$raw" | tr -cd 'A-Za-z0-9_-' | cut -c1-16)
    [ -n "$clean" ] && echo "$clean" || echo "UMS_DRIVE"
}

DRIVE_LABEL="${DRIVE_LABEL:-$(detect_device_label)}"
MNT_PATH="${MNT_PATH:-/mnt/$DRIVE_LABEL}"

detect_udc() {
    local u d
    u=$(getprop sys.usb.controller 2>/dev/null)
    if [ -n "$u" ] && [ -e "/sys/class/udc/$u" ]; then
        echo "$u"
        return 0
    fi
    for d in /sys/class/udc/*; do
        if [ -e "$d" ]; then
            basename "$d"
            return 0
        fi
    done
    return 1
}

detect_gadget() {
    local root g cfg lun
    GADGET_MODE=""
    GADGET_DIR=""
    GADGET_CFG=""
    GADGET_FUNC=""
    GADGET_LUN=""

    for root in /config/usb_gadget /sys/kernel/config/usb_gadget; do
        [ -d "$root" ] || continue
        if [ -d "$root/g1" ]; then
            GADGET_DIR="$root/g1"
        else
            for g in "$root"/*; do
                [ -d "$g" ] && { GADGET_DIR="$g"; break; }
            done
        fi
        [ -n "$GADGET_DIR" ] && break
    done

    if [ -n "$GADGET_DIR" ]; then
        GADGET_MODE="configfs"
        if [ -d "$GADGET_DIR/configs/b.1" ]; then
            GADGET_CFG="$GADGET_DIR/configs/b.1"
        else
            for cfg in "$GADGET_DIR/configs"/*; do
                [ -d "$cfg" ] && { GADGET_CFG="$cfg"; break; }
            done
        fi

        if [ -d "$GADGET_DIR/functions/mass_storage.0" ]; then
            GADGET_FUNC="$GADGET_DIR/functions/mass_storage.0"
        elif [ -d "$GADGET_DIR/functions/mass_storage.usb0" ]; then
            GADGET_FUNC="$GADGET_DIR/functions/mass_storage.usb0"
        else
            # Try creating mass_storage.0 if kernel supports CONFIG_USB_CONFIGFS_MASS_STORAGE
            mkdir -p "$GADGET_DIR/functions/mass_storage.0" 2>/dev/null && \
                GADGET_FUNC="$GADGET_DIR/functions/mass_storage.0"
        fi

        if [ -n "$GADGET_FUNC" ]; then
            for lun in "$GADGET_FUNC/lun.0" "$GADGET_FUNC/lun0"; do
                [ -d "$lun" ] && { GADGET_LUN="$lun"; break; }
            done
        fi
        [ -n "$GADGET_CFG" ] && [ -n "$GADGET_LUN" ] && return 0
    fi

    # Legacy android_usb fallback (Android 6-8 / older kernels)
    if [ -d /sys/class/android_usb/android0/f_mass_storage ]; then
        GADGET_MODE="android_usb"
        for lun in /sys/class/android_usb/android0/f_mass_storage/lun /sys/class/android_usb/android0/f_mass_storage/lun0; do
            [ -d "$lun" ] && { GADGET_LUN="$lun"; break; }
        done
        [ -n "$GADGET_LUN" ] && return 0
    fi

    return 1
}

is_ums_active() {
    detect_gadget || return 1
    [ -n "$(cat "$GADGET_LUN/file" 2>/dev/null)" ]
}

sparse_resize_file() {
    local target="$1"
    local size_gb="$2"
    if command -v truncate >/dev/null 2>&1; then
        truncate -s "${size_gb}G" "$target"
    else
        dd if=/dev/zero of="$target" bs=1 count=0 seek="${size_gb}G" 2>/dev/null
    fi
}

make_ext4_image() {
    local target="$1"
    local label="$2"
    if command -v mke2fs >/dev/null 2>&1; then
        mke2fs -t ext4 -L "$label" -F "$target"
    elif command -v mkfs.ext4 >/dev/null 2>&1; then
        mkfs.ext4 -L "$label" -F "$target"
    else
        echo "Error: neither mke2fs nor mkfs.ext4 found"
        return 1
    fi
}
