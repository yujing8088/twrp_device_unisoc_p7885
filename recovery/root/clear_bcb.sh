#!/sbin/sh
# Clear the bootloader control block (BCB) "boot-recovery" command on recovery
# entry, to prevent the Unisoc UMS9620 recovery bootloop. BUT preserve the
# "boot-fastboot" command: TWRP writes it before rebooting into fastbootd, and
# startupArgs needs to still see it after reboot to enter fastboot mode.
# Clearing it made "adb reboot fastboot" fall back to the normal TWRP UI.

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

# Read only the 13-byte command prefix. "boot-recovery" and "boot-fastboot"
# are both 13 chars, so an exact match reliably distinguishes the two.
CMD=`"$DD" if="$MISC" bs=1 count=13 2>/dev/null`
if [ "$CMD" = "boot-recovery" ]; then
    "$DD" if=/dev/zero of="$MISC" bs=1 count=32 conv=notrunc 2>/dev/null
fi
exit 0
