#!/system/bin/sh
# Mortal-1 in-place update v1.10 -> v1.11: sleep that any key wakes.
# This vendor's Android ignores every key but Power while asleep and reboots on the second Power
# press, so Android is never put to sleep: the mortal1_sleepd service switches HDMI off after an
# idle hour (or on Power) and any remote, USB or Bluetooth key switches it back on.
# Also undoes v1.10's sleep attempts (key layout flags, wakelock). Run as root.
D=/data/local/tmp/u111
SUPER=/dev/block/by-name/super
SUPER_NOW=a7afef23b01ecfd5ae6384ba12ca1c7cb4e4e5086e2e967afc824e5d42c81e02
SUPER_NEW=0f14c4f0e86195b47f4e58629681fc81d8c77eef2e9004798f097f6a6280df94
BLOB=5503f41e12156e323731c433ab4b7d56a26c0ce65b8d3bc4f3766f36c9ef8b17
APK=4003b5cac3d6f0e4cc34f6cc3bbcd4d7874dcb4115e532ba21598cb2b0cb2759
fail() { echo "STOPPED: $1"; exit 1; }

echo "== Checking the update files"
[ "$(sha256sum $D/super_blocks.bin | cut -d' ' -f1)" = "$BLOB" ] || fail "super_blocks.bin damaged in transfer"
[ "$(sha256sum $D/Mortal1-Launcher.apk | cut -d' ' -f1)" = "$APK" ] || fail "launcher APK damaged in transfer"
echo "== Checking the box (about 1 minute)"
s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super $s"
if [ "$s" = "$SUPER_NEW" ]; then echo "already updated"; else
  [ "$s" = "$SUPER_NOW" ] || fail "super is not the expected v1.10 image - nothing written"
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
echo "== Android itself never sleeps (the sleep service does it instead)"
settings put global stay_on_while_plugged_in 3
settings put system screen_off_timeout 2147483647
pkill -f 'sleep[d]\.sh'
echo "stay_on=$(settings get global stay_on_while_plugged_in) screen_off_timeout=$(settings get system screen_off_timeout)"
rm -rf $D /data/local/tmp/sleepd.sh /data/local/tmp/sd_start.sh /data/local/tmp/sleepd.log
echo "OK: updated and verified. Rebooting in 5 seconds..."
sleep 5
reboot
