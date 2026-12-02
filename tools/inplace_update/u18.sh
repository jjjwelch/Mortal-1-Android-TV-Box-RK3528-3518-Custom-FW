#!/system/bin/sh
# Mortal-1 in-place update v1.7 -> v1.8 (fixed max volume overlay; notifications silenced and hidden). Run as root.
D=/data/local/tmp/u18
SUPER=/dev/block/by-name/super
SUPER_NOW=e2743742bcc9c8ec949d9e4422f00fa70bba07a52a80d9ec44cd7850234ed3f6
SUPER_NEW=5a18a3b4ef1781f30b0c1a921a743caaef2130839bfc9e9e3c43ee20e0ec94c2
BLOB=43619b85a8f9bdbb5612e897d5a6a235f23369db4d98e33bd961bc0b0020e8c8
fail() { echo "STOPPED: $1"; exit 1; }

echo "== Checking the update file"
[ "$(sha256sum $D/super_blocks.bin | cut -d' ' -f1)" = "$BLOB" ] || fail "super_blocks.bin damaged in transfer"
echo "== Checking the box (about 1 minute)"
s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super $s"
if [ "$s" = "$SUPER_NEW" ]; then echo "already updated"; else
  [ "$s" = "$SUPER_NOW" ] || fail "super is not the expected v1.7 image - nothing written"
  echo "== Writing changed system blocks"
  while read st n k; do
    dd if=$D/super_blocks.bin of=$SUPER bs=4096 skip=$k seek=$st count=$n conv=notrunc 2>/dev/null || fail "dd failed at block $st"
  done < $D/super_runs.txt
  sync; echo 3 > /proc/sys/vm/drop_caches
  s=$(sha256sum $SUPER | cut -d' ' -f1); echo "super now $s"
  [ "$s" = "$SUPER_NEW" ] || fail "super verify FAILED - do not reboot, tell Claude"
fi
echo "== Notifications: no pop-ups, no sounds (Do Not Disturb, priority mode keeps media + alarms)"
settings put global heads_up_notifications_enabled 0
settings put system notification_sound ""
cmd notification set_dnd priority
echo "== Volume to maximum now (fixed volume keeps it there from the next boot)"
for st in 3 5 1 4; do cmd media_session volume --stream $st --set 100 >/dev/null 2>&1; done
rm -rf $D
echo "OK: updated and verified. Rebooting in 5 seconds..."
sleep 5
reboot
