#!/system/bin/sh
# Mortal-1 in-place update v1.13 -> v1.14: Settings sounds stay on. The box's Settings app clears
# Android's accessibility list each time it opens; the launcher now puts its sound service straight
# back, and the sleep service grants it the permission for that at every boot. Run as root.
D=/data/local/tmp/u114
SUPER=/dev/block/by-name/super
SUPER_NOW=e62b616b826d116828bf79d06cce03a444b96e3f9582a5dd70844f382f4d19cc
SUPER_NEW=d4602059754a2c676af390e9aae33efb7689dd9a62ae15993c0b93a5f9507a4c
BLOB=4aa39dd8020c08a4cdd3efc27fc4c63c10adca3cf2dd48fecd89145db1b6502f
APK=ac8b48adcca6af48061a9519156bfe85ce6a5362e6c5985f00deac23488b2fc8
fail() { echo "STOPPED: $1"; exit 1; }

echo "== Checking the update files"
[ "$(sha256sum $D/super_blocks.bin | cut -d' ' -f1)" = "$BLOB" ] || fail "super_blocks.bin damaged in transfer"
[ "$(sha256sum $D/Mortal1-Launcher.apk | cut -d' ' -f1)" = "$APK" ] || fail "launcher APK damaged in transfer"
echo "== Checking the box (about 1 minute)"
s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super $s"
if [ "$s" = "$SUPER_NEW" ]; then echo "already updated"; else
  [ "$s" = "$SUPER_NOW" ] || fail "super is not the expected v1.13 image - nothing written"
  echo "== Writing changed system blocks"
  while read st n k; do
    dd if=$D/super_blocks.bin of=$SUPER bs=4096 skip=$k seek=$st count=$n conv=notrunc 2>/dev/null || fail "dd failed at block $st"
  done < $D/super_runs.txt
  sync; echo 3 > /proc/sys/vm/drop_caches
  s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super now $s"
  [ "$s" = "$SUPER_NEW" ] || fail "super verify FAILED - do not reboot, tell Claude"
fi
echo "== Launcher update"
cp $D/Mortal1-Launcher.apk /data/local/tmp/m1l.apk && pm install -r /data/local/tmp/m1l.apk; rm -f /data/local/tmp/m1l.apk
pm grant dev.mortal1.launcher android.permission.WRITE_SECURE_SETTINGS
rm -rf $D
echo "OK: updated and verified. Rebooting in 5 seconds..."
sleep 5
reboot
