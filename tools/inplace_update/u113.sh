#!/system/bin/sh
# Mortal-1 in-place update v1.12 -> v1.13: SOLAROS boot logo and boot video; launcher with the
# grid cursor sound fixed. Writes the changed blocks of super and the whole boot partition. Run as root.
D=/data/local/tmp/u113
SUPER=/dev/block/by-name/super
BOOT=/dev/block/by-name/boot
SUPER_NOW=67783aba45612be1249c1bed5eb2b8e6179fde27883018be710e7fcd64e5c4bb
SUPER_NEW=60879b2ddfb8b83b13ed6e3cd8831a915ead856214ff5ef265df263727d54320
BOOT_NOW=dfaf70b62bf000d4094c82d1e7d1ae53dd5af222d0d331e753cc14493437b8a6
BOOT_NEW=9b755e6efb8a8a5b8328eedc72984df9ad997f0c14d5daab93ff2e88865b5bcc
BLOB=e5bb61cb50c4992c78052a2f1104027464118fb44100ffc1b3f028021e5f82ec
APK=589b7dee69d9ebb4d50f2a96a2ecadf9f1864d4f1ae9121e140373e9e277f033
fail() { echo "STOPPED: $1"; exit 1; }

echo "== Checking the update files"
[ "$(sha256sum $D/super_blocks.bin | cut -d' ' -f1)" = "$BLOB" ] || fail "super_blocks.bin damaged in transfer"
[ "$(sha256sum $D/boot.img | cut -d' ' -f1)" = "$BOOT_NEW" ] || fail "boot.img damaged in transfer"
[ "$(sha256sum $D/Mortal1-Launcher.apk | cut -d' ' -f1)" = "$APK" ] || fail "launcher APK damaged in transfer"
echo "== Checking the box (about 1 minute)"
b=$(sha256sum $BOOT | cut -d' ' -f1); echo "boot  $b"
s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super $s"
[ "$b" = "$BOOT_NOW" -o "$b" = "$BOOT_NEW" ] || fail "boot is not the expected v1.12 image - nothing written"
[ "$s" = "$SUPER_NOW" -o "$s" = "$SUPER_NEW" ] || fail "super is not the expected v1.12 image - nothing written"
if [ "$s" != "$SUPER_NEW" ]; then
  echo "== Writing changed system blocks"
  while read st n k; do
    dd if=$D/super_blocks.bin of=$SUPER bs=4096 skip=$k seek=$st count=$n conv=notrunc 2>/dev/null || fail "dd failed at block $st"
  done < $D/super_runs.txt
  sync; echo 3 > /proc/sys/vm/drop_caches
  s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super now $s"
  [ "$s" = "$SUPER_NEW" ] || fail "super verify FAILED - do not reboot, tell Claude"
fi
if [ "$b" != "$BOOT_NEW" ]; then
  echo "== Writing boot (new logo)"
  dd if=$D/boot.img of=$BOOT bs=4M 2>&1 | tail -1
  sync; echo 3 > /proc/sys/vm/drop_caches
  b=$(sha256sum $BOOT | cut -d' ' -f1); echo "boot now $b"
  [ "$b" = "$BOOT_NEW" ] || fail "boot verify FAILED - do not reboot, tell Claude"
fi
echo "== Launcher update"
cp $D/Mortal1-Launcher.apk /data/local/tmp/m1l.apk && pm install -r /data/local/tmp/m1l.apk; rm -f /data/local/tmp/m1l.apk
rm -rf $D
echo "OK: updated and verified. Rebooting in 5 seconds..."
sleep 5
reboot
