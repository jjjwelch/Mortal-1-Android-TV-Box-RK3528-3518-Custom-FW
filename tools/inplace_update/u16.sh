#!/system/bin/sh
# Mortal-1 in-place update v1.5 -> v1.6 (Backdrop screensaver removed; system screensaver switched off). Run as root.
D=/data/local/tmp/u16
SUPER=/dev/block/by-name/super
SUPER_NOW=ce3d049942590a774681790fb6f506160ffb1b4a0f9746c11572ddf79685c6e9
SUPER_NEW=d0b2a46b5f50c28f0ae70f25a084cfe7d4a69ee77bf54185972026189e81f1ec
BLOB=68dd93eada3470d92cbde6e1f7537c44164bc92bad5b88884d712756dfea9873
fail() { echo "STOPPED: $1"; exit 1; }

echo "== Checking the update file"
[ "$(sha256sum $D/super_blocks.bin | cut -d' ' -f1)" = "$BLOB" ] || fail "super_blocks.bin damaged in transfer"
echo "== Checking the box (about 1 minute)"
s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super $s"
if [ "$s" = "$SUPER_NEW" ]; then echo "already updated"; else
  [ "$s" = "$SUPER_NOW" ] || fail "super is not the expected v1.5 image - nothing written"
  echo "== Writing changed system blocks"
  while read st n k; do
    dd if=$D/super_blocks.bin of=$SUPER bs=4096 skip=$k seek=$st count=$n conv=notrunc 2>/dev/null || fail "dd failed at block $st"
  done < $D/super_runs.txt
  sync; echo 3 > /proc/sys/vm/drop_caches
  s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super now $s"
  [ "$s" = "$SUPER_NEW" ] || fail "super verify FAILED - do not reboot, tell Claude"
fi
echo "== Switching off the system screensaver"
settings put secure screensaver_enabled 0
settings put secure screensaver_activate_on_sleep 0
settings put secure screensaver_activate_on_dock 0
settings delete secure screensaver_components
settings delete secure screensaver_default_component
rm -rf $D
echo "OK: updated and verified. Rebooting in 5 seconds..."
sleep 5
reboot
