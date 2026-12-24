#!/system/bin/sh
TAG="universal_ums_status"
TITLE="${1:-Universal USB Storage}"
BODY="${2:-Status updated}"

if command -v cmd >/dev/null 2>&1; then
    su 2000 -c "cmd notification post -S bigtext -t '$TITLE' '$TAG' '$BODY'" >/dev/null 2>&1 || true
fi
