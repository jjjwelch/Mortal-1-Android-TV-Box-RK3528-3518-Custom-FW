#!/system/bin/sh
# Mortal-1 in-place update to firmware v1.3 (boot screen). Run as root.
# Every step is checked: nothing is written unless the box has exactly the expected v1.0 images.
D=/data/local/tmp/u13
BOOT=/dev/block/by-name/boot
SUPER=/dev/block/by-name/super
BOOT_NOW=fa15e4c769324a095017e26bda544b79a1131b84f8be25d83a20a10a99b846bc
BOOT_NEW=dfaf70b62bf000d4094c82d1e7d1ae53dd5af222d0d331e753cc14493437b8a6
SUPER_NOW=07d9cffe2abea3e407f66fdd3c7c36a07433ab83e7c7753d1fff0fff8b69111d
SUPER_NEW=460a08ffb1b7aa8b1d96a2ded77df13d8742f7e50ae3ce01e23e64e940dab82b
BLOB=e143fec93ddc5d2b8a43fac3be8ecad74ac32cb59ca9c6966f0c4dbc5b6cc64a
fail() { echo "STOPPED: $1"; exit 1; }

echo "== Checking the update files"
[ "$(sha256sum $D/boot.img | cut -d' ' -f1)" = "$BOOT_NEW" ] || fail "boot.img damaged in transfer"
[ "$(sha256sum $D/super_blocks.bin | cut -d' ' -f1)" = "$BLOB" ] || fail "super_blocks.bin damaged in transfer"

echo "== Checking the box (about 1-2 minutes)"
b=$(sha256sum $BOOT | cut -d' ' -f1); echo "boot  $b"
s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super $s"
if [ "$s" = "$SUPER_NEW" ]; then echo "super already updated"; else
  [ "$s" = "$SUPER_NOW" ] || fail "super is not the expected v1.0 image - nothing written"
  [ "$b" = "$BOOT_NOW" -o "$b" = "$BOOT_NEW" ] || fail "boot is not the expected image - nothing written"
  echo "== Writing changed system blocks"
  while read s n k; do
    dd if=$D/super_blocks.bin of=$SUPER bs=4096 skip=$k seek=$s count=$n conv=notrunc 2>/dev/null || fail "dd failed at block $s"
  done < $D/super_runs.txt
  sync; echo 3 > /proc/sys/vm/drop_caches
  s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super now $s"
  [ "$s" = "$SUPER_NEW" ] || fail "super verify FAILED - do not reboot, tell Claude"
fi
if [ "$b" != "$BOOT_NEW" ]; then
  echo "== Writing boot (new logos)"
  dd if=$D/boot.img of=$BOOT bs=4M 2>&1 | tail -1
  sync; echo 3 > /proc/sys/vm/drop_caches
  b=$(sha256sum $BOOT | cut -d' ' -f1); echo "boot now $b"
  [ "$b" = "$BOOT_NEW" ] || fail "boot verify FAILED - do not reboot, tell Claude"
fi
rm -rf $D
echo "OK: updated and verified. Rebooting in 5 seconds..."
sleep 5
reboot
