#!/system/bin/sh
# IR probe: can the IR driver report an unknown remote's codes? Run as root. Restores everything.
P=/sys/module/rockchip_pwm_remotectl/parameters
echo "=== driver parameters ==="
ls -l $P 2>&1; for f in $P/*; do echo "$f=$(cat $f)"; done
echo "=== box ==="
echo "abi=$(getprop ro.product.cpu.abilist) kernel=$(uname -r)"
ls -l /dev/uinput 2>&1
echo "printk=$(cat /proc/sys/kernel/printk)"
OLDPK=$(cat /proc/sys/kernel/printk | awk '{print $1}')
echo 1 > $P/code_print 2>/dev/null
echo 7 > /proc/sys/kernel/printk
dmesg -c > /dev/null
timeout 30 getevent -lt /dev/input/event1 > /data/local/tmp/ir_ev.txt 2>&1 &
sleep 30
echo 0 > $P/code_print 2>/dev/null
echo $OLDPK > /proc/sys/kernel/printk
echo "=== kernel log (codes) ==="
dmesg | grep -i -E 'USERCODE|GETDATA|remotectl|pwm' | tail -80
echo "=== key events the driver sent ==="
cat /data/local/tmp/ir_ev.txt | grep EV_KEY | head -60
