#!/system/bin/sh
# Mortal-1 in-place update v1.6 -> v1.7 (boot video status text). Run as root.
D=/data/local/tmp/u17
SUPER=/dev/block/by-name/super
SUPER_NOW=d0b2a46b5f50c28f0ae70f25a084cfe7d4a69ee77bf54185972026189e81f1ec
SUPER_NEW=e2743742bcc9c8ec949d9e4422f00fa70bba07a52a80d9ec44cd7850234ed3f6
BLOB=4314f9673d4beb1153c39e6e45ad71d0fba4add0d91a3894d3475cf05a7434a2
fail() { echo "STOPPED: $1"; exit 1; }

echo "== Checking the update file"
[ "$(sha256sum $D/super_blocks.bin | cut -d' ' -f1)" = "$BLOB" ] || fail "super_blocks.bin damaged in transfer"
echo "== Checking the box (about 1 minute)"
s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super $s"
if [ "$s" = "$SUPER_NEW" ]; then echo "already updated"; else
  [ "$s" = "$SUPER_NOW" ] || fail "super is not the expected v1.6 image - nothing written"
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
