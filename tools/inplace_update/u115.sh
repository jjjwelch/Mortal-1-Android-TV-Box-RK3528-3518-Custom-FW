#!/system/bin/sh
# Mortal-1 in-place update v1.14 -> v1.15: IR remote mapping. Adds the m1irmapd service (started at
# boot) and the launcher with Settings > IR remote. Run as root.
# This update was made from the box's own 1 MiB checksums (tv_v115_prep.bat), so its runs are in
# 1 MiB units (start, count, offset in super_blocks.bin).
D=/data/local/tmp/u115
SUPER=/dev/block/by-name/super
SUPER_NOW=d4602059754a2c676af390e9aae33efb7689dd9a62ae15993c0b93a5f9507a4c
SUPER_NEW=000a29548b857b19e2e83e6b1365ecda134ce993076a56569ddf8f3a58f26cf4
BLOB=a7d0e0e1a634701757c575b4aebcb46e34a902b804319cb71906d5ce473339da
APK=3fee3ee12d1344b111633a67f99c1af1fe93d565e8133790f284312af650a726
fail() { echo "STOPPED: $1"; exit 1; }

echo "== Checking the update files"
[ "$(sha256sum $D/super_blocks.bin | cut -d' ' -f1)" = "$BLOB" ] || fail "super_blocks.bin damaged in transfer"
[ "$(sha256sum $D/Mortal1-Launcher.apk | cut -d' ' -f1)" = "$APK" ] || fail "launcher APK damaged in transfer"
echo "== Checking the box (about 1 minute)"
s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super $s"
if [ "$s" = "$SUPER_NEW" ]; then echo "already updated"; else
  [ "$s" = "$SUPER_NOW" ] || fail "super is not the expected v1.14 image - nothing written"
  echo "== Writing changed system blocks"
  while read st n k; do
    dd if=$D/super_blocks.bin of=$SUPER bs=1048576 skip=$k seek=$st count=$n conv=notrunc 2>/dev/null || fail "dd failed at MiB $st"
  done < $D/super_runs.txt
  sync; echo 3 > /proc/sys/vm/drop_caches
  s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super now $s"
  [ "$s" = "$SUPER_NEW" ] || fail "super verify FAILED - do not reboot, tell Claude"
fi
echo "== Launcher update"
cp $D/Mortal1-Launcher.apk /data/local/tmp/m1l.apk && pm install -r /data/local/tmp/m1l.apk; rm -f /data/local/tmp/m1l.apk
pm grant dev.mortal1.launcher android.permission.WRITE_SECURE_SETTINGS
pm enable dev.mortal1.launcher/.SettingsPartner >/dev/null 2>&1
echo "== Removing the IR test helper (the firmware runs its own from now on)"
pkill -f '/data/local/tmp/m1irmap[d]'
rm -f /data/local/tmp/m1irmapd /data/local/tmp/m1irmapd.new /data/local/tmp/m1irmapd.log /data/local/tmp/ir_test.sh
rm -rf $D
echo "OK: updated and verified. Rebooting in 5 seconds..."
sleep 5
reboot
