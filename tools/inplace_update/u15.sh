#!/system/bin/sh
# Mortal-1 in-place update v1.4 -> v1.5 (see-through Settings, launcher fonts, Google Sans -> light Roboto). Run as root.
D=/data/local/tmp/u15
SUPER=/dev/block/by-name/super
SUPER_NOW=49240aa1594a9ce61cdca3a2abffaf0dcad339de8aea84e04e17eb7fee6cf4e7
SUPER_NEW=ce3d049942590a774681790fb6f506160ffb1b4a0f9746c11572ddf79685c6e9
BLOB=34c5f4835cddd37ae4cdf070fa5a00dffa45c7681905bc495f8dfb63d029cc98
fail() { echo "STOPPED: $1"; exit 1; }

echo "== Checking the update file"
[ "$(sha256sum $D/super_blocks.bin | cut -d' ' -f1)" = "$BLOB" ] || fail "super_blocks.bin damaged in transfer"
echo "== Checking the box (about 1 minute)"
s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super $s"
if [ "$s" = "$SUPER_NEW" ]; then echo "already updated"; else
  [ "$s" = "$SUPER_NOW" ] || fail "super is not the expected v1.4 image - nothing written"
  echo "== Writing changed system blocks"
  while read st n k; do
    dd if=$D/super_blocks.bin of=$SUPER bs=4096 skip=$k seek=$st count=$n conv=notrunc 2>/dev/null || fail "dd failed at block $st"
  done < $D/super_runs.txt
  sync; echo 3 > /proc/sys/vm/drop_caches
  s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super now $s"
  [ "$s" = "$SUPER_NEW" ] || fail "super verify FAILED - do not reboot, tell Claude"
fi
echo "== 12-hour time"
settings put system time_12_24 12
rm -rf $D
echo "OK: updated and verified. Rebooting in 5 seconds..."
sleep 5
reboot
