#!/system/bin/sh
# Mortal-1 in-place update v1.8 -> v1.9 (overlay config lists every product overlay, so the static ones
# - fixed volume, OpenGApps ATV, low-RAM - are enabled again). Run as root.
D=/data/local/tmp/u19
SUPER=/dev/block/by-name/super
SUPER_NOW=5a18a3b4ef1781f30b0c1a921a743caaef2130839bfc9e9e3c43ee20e0ec94c2
SUPER_NEW=9447cad5681b829dbc4cebfe8fc288f493070e367201be1a6aaf294347b5bf0b
BLOB=5ac3bd12f5625492916281107c547c010853b0fbcf4faafe050319cc3e8ca8ef
fail() { echo "STOPPED: $1"; exit 1; }

echo "== Checking the update file"
[ "$(sha256sum $D/super_blocks.bin | cut -d' ' -f1)" = "$BLOB" ] || fail "super_blocks.bin damaged in transfer"
echo "== Checking the box (about 1 minute)"
s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super $s"
if [ "$s" = "$SUPER_NEW" ]; then echo "already updated"; else
  [ "$s" = "$SUPER_NOW" ] || fail "super is not the expected v1.8 image - nothing written"
  echo "== Writing changed system blocks"
  while read st n k; do
    dd if=$D/super_blocks.bin of=$SUPER bs=4096 skip=$k seek=$st count=$n conv=notrunc 2>/dev/null || fail "dd failed at block $st"
  done < $D/super_runs.txt
  sync; echo 3 > /proc/sys/vm/drop_caches
  s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super now $s"
  [ "$s" = "$SUPER_NEW" ] || fail "super verify FAILED - do not reboot, tell Claude"
fi
rm -rf $D
echo "OK: updated and verified. Rebooting in 5 seconds..."
sleep 5
reboot
