#!/system/bin/sh
# Lists a sha256 for each 1 MiB of the super partition (for building an exact in-place update).
SUPER=/dev/block/by-name/super
echo "super $(sha256sum $SUPER | cut -d' ' -f1)"
n=$(( $(blockdev --getsize64 $SUPER 2>/dev/null || echo 0) / 1048576 ))
[ "$n" -gt 0 ] || n=2400   # 2516582400-byte super
i=0
while [ $i -lt $n ]; do
  echo "$i $(dd if=$SUPER bs=1048576 skip=$i count=1 2>/dev/null | sha256sum | cut -c1-16)"
  i=$((i+1))
done
echo end
