#!/system/bin/sh
# Mortal-1 sleep service.
# This box's vendor Android ignores every key except Power while asleep, and reboots on the
# second Power press ("fake shutdown"). So Android is never put to sleep. Instead, after a period
# without input this service switches the HDMI output off (the TV sees no signal) and shows the
# red standby LED; any key wakes it. Power sleeps or wakes it immediately.
# Idle time: persist.mortal1.sleep_minutes (default 60, 0 = never), or MORTAL1_SLEEP_MINUTES.
HDMI=/sys/class/drm/card0-HDMI-A-1/status
LN=/sys/class/leds/normal/brightness
LS=/sys/class/leds/standby/brightness
LAUNCHER=dev.mortal1.launcher
ASLEEP=/dev/mortal1_asleep          # exists while asleep (tmpfs, gone after a reboot)
rm -f $ASLEEP
# LED colours while awake, recorded once at start and restored on every wake
LED_N=$(cat $LN); LED_S=$(cat $LS)

say() { /system/bin/log -t mortal1_sleep "$*"; echo "$(date +%T) $*"; }

minutes() {
    m=$MORTAL1_SLEEP_MINUTES
    [ -z "$m" ] && m=$(getprop persist.mortal1.sleep_minutes)
    [ -z "$m" ] && m=60
    echo "$m"
}

# Waits for the next key press or mouse movement (key releases and the HDMI switch events
# that switching the output generates don't count). Prints the event line.
# $1 = timeout in seconds, 0 = wait forever. Exit status 0 = input, non-zero = timed out.
next_input() {
    if [ "$1" -gt 0 ]; then
        timeout "$1" sh -c 'getevent -ql | grep -m1 -E "EV_KEY .* DOWN|EV_REL "' 2>/dev/null
    else
        getevent -ql | grep -m1 -E "EV_KEY .* DOWN|EV_REL "
    fi
}

# Something is playing: a video or app holding the screen on, or audio playing.
busy() {
    dumpsys power | sed -n '/^Wake Locks:/,/^$/p' | grep -qE 'SCREEN_BRIGHT|SCREEN_DIM|FULL_WAKE' && return 0
    dumpsys audio | grep -q 'state:started' && return 0
    return 1
}

# LED map (tv_led_probe): normal is inverted. normal/standby 0/0 = blue, 1/1 = red, 0/1 = purple, 1/0 = off
standby_leds() { echo 1 > $LN; echo 1 > $LS; }      # red only
awake_leds() { echo "$LED_N" > $LN; echo "$LED_S" > $LS; }

go_sleep() {
    say "sleep ($1)"
    touch $ASLEEP
    am broadcast -a $LAUNCHER.SLEEP -p $LAUNCHER > /dev/null 2>&1
    echo off > $HDMI
    standby_leds
    # Re-assert red for a few seconds in case vendor code changes the LEDs after a Power press;
    # it runs in the background so a key pressed meanwhile still wakes the box at once.
    ( for i in 1 2 3 4 5 6; do sleep 1; [ -e $ASLEEP ] && standby_leds; done ) &
}

go_wake() {
    rm -f $ASLEEP
    sleep 1.5      # let the vendor's own Power handling finish first, then undo its "fake shutdown"
    setprop sys.target.fake.shutdown false
    echo on > $HDMI
    awake_leds
    ( for i in 1 2 3 4 5 6; do sleep 1; [ -e $ASLEEP ] || awake_leds; done ) &
    am broadcast -a $LAUNCHER.WAKE -p $LAUNCHER > /dev/null 2>&1
    say "wake ($1)"
}

# The launcher keeps its Settings sounds service switched on (the box's Settings app clears the
# accessibility list each time it opens); it needs WRITE_SECURE_SETTINGS for that.
pm grant $LAUNCHER android.permission.WRITE_SECURE_SETTINGS > /dev/null 2>&1

say "started, idle $(minutes) min"
while true; do
    m=$(minutes)
    if [ "$m" -le 0 ] 2>/dev/null; then sleep 60; continue; fi
    ev=$(next_input $((m * 60)))
    if [ -n "$ev" ]; then
        case "$ev" in
            *KEY_POWER*) sleep 1.5; setprop sys.target.fake.shutdown false; go_sleep "power button" ;;
            *) continue ;;
        esac
    else
        if busy; then say "idle but playing - staying on"; continue; fi
        go_sleep "idle ${m} min"
    fi
    ev=$(next_input 0)
    go_wake "$(echo "$ev" | awk '{ if ($NF == "DOWN") print $(NF-1); else print $3 }')"
done
