#!/system/bin/sh
# Lists LED controls and the vendor's LED/fake-shutdown properties.
for d in /sys/class/leds/*; do
    t=$(tr ' ' '\n' < $d/trigger | grep -F '[')
    echo "$d brightness=$(cat $d/brightness) max=$(cat $d/max_brightness) trigger=$t"
done
echo "persist.sys.power_key=$(getprop persist.sys.power_key)"
getprop | grep -i -E 'fake|xiping|led'
ls /sys/devices/platform | grep -i -E 'led|wncc'
dmesg | grep -i -E 'wncc|led' | tail -20
