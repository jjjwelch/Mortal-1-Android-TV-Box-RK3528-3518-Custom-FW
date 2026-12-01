#!/system/bin/sh
# Mortal-1 in-place update v1.3 -> v1.4 (Settings theme built in, newer built-in launcher). Run as root.
D=/data/local/tmp/u14
SUPER=/dev/block/by-name/super
SUPER_NOW=460a08ffb1b7aa8b1d96a2ded77df13d8742f7e50ae3ce01e23e64e940dab82b
SUPER_NEW=49240aa1594a9ce61cdca3a2abffaf0dcad339de8aea84e04e17eb7fee6cf4e7
BLOB=df850e8f590ffff28d7b8c302e047688532ae0028c0828d0fe8be5f19b64452d
fail() { echo "STOPPED: $1"; exit 1; }

echo "== Checking the update file"
[ "$(sha256sum $D/super_blocks.bin | cut -d' ' -f1)" = "$BLOB" ] || fail "super_blocks.bin damaged in transfer"
echo "== Checking the box (about 1 minute)"
s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super $s"
if [ "$s" = "$SUPER_NEW" ]; then echo "already updated"; else
  [ "$s" = "$SUPER_NOW" ] || fail "super is not the expected v1.3 image - nothing written"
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
