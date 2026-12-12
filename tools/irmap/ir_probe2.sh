#!/system/bin/sh
# Does the IR receiver hear the other remote at all? Verbose driver debug for 20 s.
P=/sys/module/rockchip_pwm_remotectl/parameters
echo 1 > $P/code_print
echo 1 > $P/dbg_level
dmesg -c > /dev/null
echo ">>> Use ONLY the other remote now: press OK, Up, 1, Menu - one per second, then repeat (20 seconds)..." >&2
sleep 20
echo 0 > $P/dbg_level
echo 1 > $P/code_print
echo "--- codes"
dmesg | grep -E "USERCODE|RMC_GETDATA" | tail -n 40
echo "--- everything else from the driver (first 150 lines)"
dmesg | grep -vE "USERCODE|RMC_GETDATA|avc:|healthd|binder" | head -n 150
echo "--- ir_last: $(cat /data/misc/mortal1/ir_last)"
