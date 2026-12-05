#!/system/bin/sh
# Mortal-1 in-place update v1.9 -> v1.10: sleep after 1 hour without input; every remote button,
# USB and Bluetooth key wakes it (remote buttons marked WAKE; light sleep via a kernel wakelock).
# Also updates the built-in launcher. Run as root.
D=/data/local/tmp/u110
SUPER=/dev/block/by-name/super
SUPER_NOW=9447cad5681b829dbc4cebfe8fc288f493070e367201be1a6aaf294347b5bf0b
SUPER_NEW=a7afef23b01ecfd5ae6384ba12ca1c7cb4e4e5086e2e967afc824e5d42c81e02
BLOB=402001e7f05f949c10418e318b962e87e974d2e45d1bfab68bfd2c0bbbbc025a
fail() { echo "STOPPED: $1"; exit 1; }

echo "== Checking the update file"
[ "$(sha256sum $D/super_blocks.bin | cut -d' ' -f1)" = "$BLOB" ] || fail "super_blocks.bin damaged in transfer"
echo "== Checking the box (about 1 minute)"
s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super $s"
if [ "$s" = "$SUPER_NEW" ]; then echo "already updated"; else
  [ "$s" = "$SUPER_NOW" ] || fail "super is not the expected v1.9 image - nothing written"
  echo "== Writing changed system blocks"
  while read st n k; do
    dd if=$D/super_blocks.bin of=$SUPER bs=4096 skip=$k seek=$st count=$n conv=notrunc 2>/dev/null || fail "dd failed at block $st"
  done < $D/super_runs.txt
  sync; echo 3 > /proc/sys/vm/drop_caches
  s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super now $s"
  [ "$s" = "$SUPER_NEW" ] || fail "super verify FAILED - do not reboot, tell Claude"
fi
echo "== Sleep after 1 hour without input"
settings put global stay_on_while_plugged_in 0
settings put system screen_off_timeout 3600000
settings put secure sleep_timeout -1
echo "stay_on=$(settings get global stay_on_while_plugged_in) screen_off_timeout=$(settings get system screen_off_timeout)"
rm -rf $D
echo "OK: updated and verified. Rebooting in 5 seconds..."
sleep 5
reboot
