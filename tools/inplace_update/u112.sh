#!/system/bin/sh
# Mortal-1 in-place update v1.11 -> v1.12: red (not purple) standby LED after a Power-button sleep; quieter interface sound levels.
# The sleep service now sets both LED switches for red (the blue one is inverted), so a Power sleep
# no longer shows purple. Also installs the launcher with the new volume levels. Run as root.
D=/data/local/tmp/u112
SUPER=/dev/block/by-name/super
SUPER_NOW=0f14c4f0e86195b47f4e58629681fc81d8c77eef2e9004798f097f6a6280df94
SUPER_NEW=67783aba45612be1249c1bed5eb2b8e6179fde27883018be710e7fcd64e5c4bb
BLOB=6ff796d826d032729fc59ab0c0f1ad25b93038b14cd5725d3a59f86df9bcb1f3
APK=810790c2d8303b911f4d5a84bf687944288c6e5c5c0e85bb38406e603f956e60
fail() { echo "STOPPED: $1"; exit 1; }

echo "== Checking the update files"
[ "$(sha256sum $D/super_blocks.bin | cut -d' ' -f1)" = "$BLOB" ] || fail "super_blocks.bin damaged in transfer"
[ "$(sha256sum $D/Mortal1-Launcher.apk | cut -d' ' -f1)" = "$APK" ] || fail "launcher APK damaged in transfer"
echo "== Checking the box (about 1 minute)"
s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super $s"
if [ "$s" = "$SUPER_NEW" ]; then echo "already updated"; else
  [ "$s" = "$SUPER_NOW" ] || fail "super is not the expected v1.11 image - nothing written"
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
