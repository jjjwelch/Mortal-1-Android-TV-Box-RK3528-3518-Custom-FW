#!/system/bin/sh
# Mortal-1 in-place update v1.16 -> v1.17: the Guide button reaches apps (SystemTweaks overlay), launcher with
# Mute dropped from the IR remote list and generated app banners centred. Run as root.
D=/data/local/tmp/u117
SUPER=/dev/block/by-name/super
SUPER_NOW=ae11a0853522ee8fdbed8fcf83b8ec59f772331e9e80afe2094b3f5867e03e0f
SUPER_NEW=6b61df91be78a05aba4924b2ee93b7537598c688679d14064e8c8dd2574006c3
BLOB=915958a36c1fefefc6a99915b109c6d3216ff7200af2a5faed2e2e1acf0931df
APK=616aa1619101db7f5eff885b61c43d6235c37085c7a4e0749d8b5b04c4432ff7
fail() { echo "STOPPED: $1"; exit 1; }

echo "== Checking the update files"
[ "$(sha256sum $D/super_blocks.bin | cut -d' ' -f1)" = "$BLOB" ] || fail "super_blocks.bin damaged in transfer"
[ "$(sha256sum $D/Mortal1-Launcher.apk | cut -d' ' -f1)" = "$APK" ] || fail "launcher APK damaged in transfer"
echo "== Checking the box (about 1 minute)"
s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super $s"
if [ "$s" = "$SUPER_NEW" ]; then echo "already updated"; else
  [ "$s" = "$SUPER_NOW" ] || fail "super is not the expected v1.16 image - nothing written"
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
