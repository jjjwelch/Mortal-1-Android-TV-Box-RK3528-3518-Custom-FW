#!/system/bin/sh
# Records what the display does across real sleeps, until the box restarts. Only watches.
# One file per sleep in /data/local/tmp/wakerec/: hot-plug interrupts from the TV, display
# mode-sets and CPU load. Keeps the last 8.
C=/sys/class/drm/card0-HDMI-A-1
ASLEEP=/dev/mortal1_asleep
O=/data/local/tmp/wakerec
now() { cut -d' ' -f1 /proc/uptime; }
irqs() { grep -iE 'hdmi|hpd' /proc/interrupts | awk '{n=0; for(i=2;i<=5;i++) n+=$i; printf "%s=%d ", $NF, n}'; }
rm -rf /data/local/tmp/wakerec; mkdir -p $O
echo $$ > $O/pid
echo 4 > /sys/module/drm/parameters/debug 2>/dev/null       # log display mode-sets
n=0
while true; do
    while [ ! -e $ASLEEP ]; do sleep 2; done
    n=$((n+1)); F=$O/rec_$n.txt; s0=$(date +%s)
    echo "### $(now) asleep $(date)" > $F
    cat /dev/kmsg > $O/k.txt 2>/dev/null < /dev/null &
    KP=$!
    last=""
    while [ -e $ASLEEP ]; do
        q=$(irqs)
        [ "$q" = "$last" ] || { echo "$(now) irq $q status=$(cat $C/status)" >> $F; last=$q; }
        # keep the raw log small during a long sleep: restart it when it passes 8 MB
        if [ $(stat -c %s $O/k.txt) -gt 8000000 ]; then
            grep -E 'hdmi|vop2_crtc|HDMI-A-1\]|hpd' $O/k.txt >> $O/kf.txt
            kill $KP; cat /dev/kmsg > $O/k.txt & KP=$!
        fi
        sleep 0.5
    done
    echo "### $(now) woken after $(( $(date +%s) - s0 )) s" >> $F
    i=0
    set -- $(head -1 /proc/stat); b0=$(($2+$3+$4+$7+$8)); t0=$(($b0+$5+$6))
    while [ $i -lt 130 ]; do
        set -- $(head -1 /proc/stat); b=$(($2+$3+$4+$7+$8)); t=$(($b+$5+$6))
        d=$((t-t0)); [ $d -gt 0 ] && cpu=$(( (b-b0)*100/d )) || cpu=0
        b0=$b; t0=$t
        echo "$(now) cpu=$cpu% $(irqs)status=$(cat $C/status)" >> $F
        i=$((i+1)); sleep 0.25
    done
    kill $KP 2>/dev/null
    echo "--- kernel" >> $F
    cat $O/kf.txt $O/k.txt 2>/dev/null | grep -E 'hdmi|vop2_crtc|HDMI-A-1\]|hpd|status_store' | grep -vE 'avc:|modeline|epoch' \
        | sed 's/^[0-9]*,[0-9]*,\([0-9]*\),[^;]*;/[\1] /' | uniq | tail -n 400 >> $F
    echo "--- android" >> $F
    logcat -d -v uptime -t 4000 | grep -iE 'hwc|hotplug|hdmi|cec|onDisplay|DisplayManager|mortal1_sleep|fake.shutdown' | grep -v 'avc:' | tail -n 250 >> $F
    rm -f $O/k.txt $O/kf.txt
    [ $n -gt 8 ] && rm -f $O/rec_$((n-8)).txt
done
