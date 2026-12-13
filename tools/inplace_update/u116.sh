#!/system/bin/sh
# Mortal-1 in-place update v1.15 -> v1.16: newest launcher built in (IR remote entry opens on the first press,
# Settings-style icon, Back from the corner buttons goes to Video Apps). Run as root.
D=/data/local/tmp/u116
SUPER=/dev/block/by-name/super
SUPER_NOW=000a29548b857b19e2e83e6b1365ecda134ce993076a56569ddf8f3a58f26cf4
SUPER_NEW=ae11a0853522ee8fdbed8fcf83b8ec59f772331e9e80afe2094b3f5867e03e0f
BLOB=945ded609eda0ee42822a3e436bf55c22f4ef12854fcd0da46182a071cbb3919
APK=829c410db3faa0ad467ec7fa4cd2013d634d8d123f4f8a6aafcc2de137bf1ac8
fail() { echo "STOPPED: $1"; exit 1; }

echo "== Checking the update files"
[ "$(sha256sum $D/super_blocks.bin | cut -d' ' -f1)" = "$BLOB" ] || fail "super_blocks.bin damaged in transfer"
[ "$(sha256sum $D/Mortal1-Launcher.apk | cut -d' ' -f1)" = "$APK" ] || fail "launcher APK damaged in transfer"
echo "== Checking the box (about 1 minute)"
s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super $s"
if [ "$s" = "$SUPER_NEW" ]; then echo "already updated"; else
  [ "$s" = "$SUPER_NOW" ] || fail "super is not the expected v1.15 image - nothing written"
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
pm enable dev.mortal1.launcher/.SettingsPartner >/dev/null 2>&1
rm -rf $D
echo "OK: updated and verified. Rebooting in 5 seconds..."
sleep 5
reboot
