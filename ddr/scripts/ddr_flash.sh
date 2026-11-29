#!/system/bin/sh
# Writes a DDR idblock to the FIRST IDB copy (eMMC sector 64) only. The 4 other copies stay stock.
# usage: ddr_flash.sh <idblock file on device> <expected sha256 of that file>
F=$1; WANT=$2; DEV=/dev/block/mmcblk0
STOCK=fb86da10d8fbee8729fe774b14d35f0cebd7625039364ff75bc1900cbaaa8d21   # stock / 780 MHz idblock
GOT=$(sha256sum $F | cut -d' ' -f1)
[ "$GOT" != "$WANT" ] && { echo "ERROR: file checksum mismatch - nothing written"; exit 1; }
SZ=$(stat -c %s $F); [ "$SZ" != "321536" ] && { echo "ERROR: unexpected size $SZ - nothing written"; exit 1; }
CUR=$(dd if=$DEV bs=512 skip=64 count=628 2>/dev/null | sha256sum | cut -d' ' -f1)
echo "current sector 64 idblock: $CUR"
case "$CUR" in
  $STOCK) echo "  (stock 780 MHz)";;
  $WANT)  echo "  (already this version - nothing to do)"; exit 0;;
  *)      echo "  (custom version - continuing)";;
esac
for k in 1 2 3 4; do C=$(dd if=$DEV bs=512 skip=$((64+1024*k)) count=628 2>/dev/null | sha256sum | cut -d' ' -f1); echo "backup copy $k: $([ $C = $STOCK ] && echo stock || echo $C)"; done
dd if=$F of=$DEV bs=512 seek=64 conv=notrunc,fsync 2>&1
sync
NOW=$(dd if=$DEV bs=512 skip=64 count=628 2>/dev/null | sha256sum | cut -d' ' -f1)
if [ "$NOW" = "$WANT" ]; then echo "OK: idblock written and verified. Reboot to use it."; else echo "ERROR: readback mismatch ($NOW) - do NOT reboot; tell Claude"; fi
rm -f $F
