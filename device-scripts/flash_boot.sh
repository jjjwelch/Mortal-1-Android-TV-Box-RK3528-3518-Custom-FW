#!/system/bin/sh
# Writes /data/local/tmp/boot_new.img to the boot partition, verifying before and after.
IMG=/data/local/tmp/boot_new.img
WANT="$1"
GOT=$(sha256sum $IMG | cut -d' ' -f1)
echo "image sha256: $GOT"
[ "$GOT" != "$WANT" ] && { echo "ERROR: image checksum mismatch, nothing written"; exit 1; }
SIZE=$(stat -c %s $IMG)
PART=/dev/block/by-name/boot
[ "$SIZE" != "67108864" ] && { echo "ERROR: unexpected image size $SIZE, nothing written"; exit 1; }
echo "current boot sha256: $(sha256sum $PART | cut -d' ' -f1)"
dd if=$IMG of=$PART bs=4194304 conv=fsync 2>&1
sync
NOW=$(sha256sum $PART | cut -d' ' -f1)
echo "boot partition now: $NOW"
if [ "$NOW" = "$WANT" ]; then echo "OK: boot partition written and verified. Reboot to use it."; else echo "ERROR: readback mismatch - do NOT reboot; tell Claude"; fi
rm -f $IMG
