#!/system/bin/sh

fail() {
    echo "E:fastbootd: $*; switching to ADB" >> /tmp/recovery.log
    setprop sys.usb.config adb
    exit 1
}

tries=0
until [ "$(getprop twrp.fastboot.ready)" = 1 ]; do
    [ "$tries" -lt 300 ] || fail "timed out waiting for postfastboot.sh"
    sleep 0.1
    tries=$((tries + 1))
done

# Check the kernel, not the asynchronously removed /dev/block/mapper links.
# A live snapshot or a busy mount must not be force-deleted to enable writes.
super=$(readlink -f /dev/block/by-name/super) || fail "cannot resolve super"
[ -b "$super" ] || fail "super is not a block device"
holders=/sys/class/block/${super##*/}/holders
[ -r "$holders" ] || fail "cannot inspect super holders"
tries=0
while :; do
    set -- "$holders"/dm-*
    [ -e "$1" ] || break
    [ "$tries" -lt 20 ] || fail "super is still held by ${1##*/}"
    sleep 0.1
    tries=$((tries + 1))
done

exec /system/bin/fastbootd
