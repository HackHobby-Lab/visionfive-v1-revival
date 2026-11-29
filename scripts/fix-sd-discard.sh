#!/bin/sh
# Stop Ubuntu on the VisionFive V1 from sending discard (TRIM) commands to the
# SD card. With some cards they stall the controller: "Card stuck being busy"
# and I/O errors on DISCARD in the kernel log, and apt hangs.
#
# usage: sudo sh fix-sd-discard.sh

set -e
[ "$(id -u)" = 0 ] || { echo "run it with sudo" >&2; exit 1; }

# now
mount -o remount,nodiscard /

# for future boots (the original is kept as /etc/fstab.bak)
sed -i.bak -E 's/(\s)discard,/\1/; s/,discard(\s|,)/\1/' /etc/fstab

# the weekly trim sends the same command
systemctl disable --now fstrim.timer 2>/dev/null || true

echo "root mount options now: $(findmnt -no OPTIONS /)"
echo "stalls logged so far this boot: $(dmesg | grep -c 'stuck being busy' || true)"
