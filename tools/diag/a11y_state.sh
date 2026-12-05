#!/system/bin/sh
# Launcher process state, taken while Settings is on screen. Run as root.
P=$(pidof dev.mortal1.launcher)
echo "pid=$P"
echo "=== process ==="
dumpsys activity processes dev.mortal1.launcher 2>/dev/null | grep -i -E 'ProcessRecord|curProcState|setProcState|oom|frozen|freez|adj=|schedGroup|cached' | head -20
echo "=== freezer ==="
for f in /sys/fs/cgroup/uid_*/pid_$P/cgroup.freeze /sys/fs/cgroup/frozen/cgroup.procs; do [ -e $f ] && echo "$f: $(cat $f | tr '\n' ' ')"; done
cat /proc/$P/status 2>/dev/null | grep -E 'State'
dumpsys activity | grep -i -E 'freezer|use_freezer|cached_apps_freezer' | head -5
settings get global cached_apps_freezer
echo "=== log ==="
logcat -d | grep -i -E 'M1Sounds|freez|Accessib.*mortal|KeyEventDispatcher' | tail -40
