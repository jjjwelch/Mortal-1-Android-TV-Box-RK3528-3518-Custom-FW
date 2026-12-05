# Sleep on the Mortal T1

## Why Android's own sleep can't be used
The vendor's `services.jar` (`PhoneWindowManager.interceptKeyBeforeQueueing`) clears the wake flag
on **every** key when `ro.target.product` is `box`, so nothing but Power can wake Android from sleep,
whatever the key layout files say. Power itself runs a vendor "fake shutdown": the first press
switches HDMI off (`/sys/class/drm/card0-HDMI-A-1/status`) and sets `sys.target.fake.shutdown=true`,
and the next press **reboots** the box.

## What we do instead
Android is never put to sleep (`stay_on_while_plugged_in=3`, screen-off timeout at maximum).
`sleepd.sh` watches input with `getevent`:
- after `persist.mortal1.sleep_minutes` (default 60, 0 = never) without a key press or mouse
  movement, and nothing playing (no screen wake lock, no active audio), it switches HDMI off and
  shows the red standby LED;
- any key press wakes it (HDMI back on, LEDs restored);
- Power sleeps or wakes immediately; the service resets `sys.target.fake.shutdown` so the vendor
  code never reaches its reboot.
- It tells the launcher (`dev.mortal1.launcher.SLEEP` / `.WAKE`) so it can pause its animation and
  ignore the key that woke the box.

At start it also grants the launcher `WRITE_SECURE_SETTINGS`, which the launcher uses to keep its Settings sounds service switched on (the box's Settings app clears Android's accessibility list each time it opens).

Installed as `/system/etc/mortal1_sleepd.sh`, started by `/system/etc/init/mortal1_sleep.rc` (service `mortal1_sleepd`, root, `u:r:su:s0`) once boot completes.

`scripts/tv_sleep_test.bat` runs it live with a 1-minute timer for testing.

## LEDs
Mapped with `scripts/tv_led_probe.bat`: `/sys/class/leds/normal` is inverted.

| normal | standby | colour |
|---|---|---|
| 0 | 0 | blue (awake) |
| 1 | 1 | red (asleep) |
| 0 | 1 | purple |
| 1 | 0 | off |

A vendor LED driver also turns blue off when the HDMI output switches off, which hid this on idle sleeps.
