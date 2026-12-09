#!/sbin/sh
# Clear BCB "boot-recovery" to avoid bootloop, but KEEP "boot-fastboot"
# so startupArgs still detects it and enters fastbootd mode.
DD=""
for d in /sbin/dd /system/bin/dd /system/xbin/dd /busybox/dd; do
    if [ -x "$d" ]; then DD="$d"; break; fi
done
[ -z "$DD" ] && exit 0
MISC=""
for m in /dev/block/by-name/misc /dev/block/sda3; do
    if [ -b "$m" ]; then MISC="$m"; break; fi
done
[ -z "$MISC" ] && exit 0
CMD=`"$DD" if="$MISC" bs=1 count=13 2>/dev/null`
if [ "$CMD" = "boot-recovery" ]; then
    "$DD" if=/dev/zero of="$MISC" bs=1 count=32 conv=notrunc 2>/dev/null
fi
exit 0
