#!/system/bin/sh
MODDIR="${0%/*}/.."
. "$MODDIR/bin/ums-common.sh"

DEVICE=$(getprop ro.product.marketname 2>/dev/null)
[ -n "$DEVICE" ] || DEVICE=$(getprop ro.product.model 2>/dev/null)
ANDROID_VER=$(getprop ro.build.version.release 2>/dev/null)
SDK_VER=$(getprop ro.build.version.sdk 2>/dev/null)
UDC_DEV=$(detect_udc 2>/dev/null || echo "none")

detect_gadget >/dev/null 2>&1 || true
GADGET_OK=0
[ -n "$GADGET_MODE" ] && GADGET_OK=1

FILE=""
[ -n "$GADGET_LUN" ] && FILE=$(cat "$GADGET_LUN/file" 2>/dev/null)
UMS_ACTIVE=0
[ -n "$FILE" ] && UMS_ACTIVE=1

LOCAL_MNT=$(nsenter -t 1 -m -- mountpoint -q "$MNT_PATH" 2>/dev/null && echo 1 || echo 0)
AUTOSTART=$(cat "$MODDIR/autostart" 2>/dev/null || echo 0)

# /data capacity in KB and %
DF_LINE=$(df -k /data 2>/dev/null | awk 'NR==2 {print $2, $3, $4, $5}')
DATA_TOTAL_KB=$(printf '%s' "$DF_LINE" | awk '{print $1}')
DATA_USED_KB=$(printf '%s' "$DF_LINE" | awk '{print $2}')
DATA_FREE_KB=$(printf '%s' "$DF_LINE" | awk '{print $3}')
DATA_PCT=$(printf '%s' "$DF_LINE" | awk '{print $4}')

IMG_EXISTS=0
IMG_DU="0"
EXT4_INFO=""
IMG_LABEL="$DRIVE_LABEL"
if [ -f "$IMG_PATH" ]; then
    IMG_EXISTS=1
    IMG_DU=$(du -h "$IMG_PATH" 2>/dev/null | cut -f1)
    TUNE_OUT=$(tune2fs -l "$IMG_PATH" 2>/dev/null)
    VOL_NAME=$(printf '%s\n' "$TUNE_OUT" | awk -F: '/Filesystem volume name:/ {gsub(/^[ \t]+|[ \t]+$/, "", $2); print $2}')
    [ -n "$VOL_NAME" ] && [ "$VOL_NAME" != "<none>" ] && IMG_LABEL="$VOL_NAME"
    EXT4_INFO=$(printf '%s\n' "$TUNE_OUT" | awk -F: '
        /Block count:/ {bc=$2+0}
        /Free blocks:/ {fb=$2+0}
        /Block size:/  {bs=$2+0}
        END {
            if (bc>0 && bs>0) {
                tot = (bc*bs)/(1024*1024*1024);
                used = ((bc-fb)*bs)/(1024*1024*1024);
                free = (fb*bs)/(1024*1024*1024);
                printf "%.1f|%.2f|%.1f", tot, used, free;
            }
        }')
fi

echo "DEVICE=$DEVICE"
echo "ANDROID_VER=$ANDROID_VER"
echo "SDK_VER=$SDK_VER"
echo "UDC_DEV=$UDC_DEV"
echo "GADGET_OK=$GADGET_OK"
echo "GADGET_MODE=${GADGET_MODE:-unsupported}"
echo "UMS_ACTIVE=$UMS_ACTIVE"
echo "LOCAL_MNT=$LOCAL_MNT"
echo "AUTOSTART=$AUTOSTART"
echo "IMG_PATH=$IMG_PATH"
echo "MNT_PATH=$MNT_PATH"
echo "DRIVE_LABEL=$IMG_LABEL"
echo "DATA_TOTAL_KB=${DATA_TOTAL_KB:-0}"
echo "DATA_USED_KB=${DATA_USED_KB:-0}"
echo "DATA_FREE_KB=${DATA_FREE_KB:-0}"
echo "DATA_PCT=${DATA_PCT:-0%}"
echo "IMG_EXISTS=$IMG_EXISTS"
echo "IMG_DU=$IMG_DU"
echo "EXT4_INFO=$EXT4_INFO"
