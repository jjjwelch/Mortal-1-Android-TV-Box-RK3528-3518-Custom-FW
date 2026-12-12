# IR remote mapping (v1.15)

Lets the box's built-in IR receiver work with any NEC-style remote (the most common IR protocol).
Buttons are mapped in **Settings → IR remote**, a screen in the [Mortal-1 launcher](https://github.com/jjjwelch/Mortal-1-Custom-TV-Launcher).

## How it works

The box's IR driver (`rockchip_pwm_remotectl`) only turns the box's own remote (and the other
remotes listed in its device tree) into keys. For anything else it at most prints the last byte of
the code, and only when the remote follows NEC strictly, so most buttons of other remotes looked the
same, and it fires stray keys from the last known remote's table.

`m1irmapd` (started at boot by `/system/etc/init/mortal1_irmap.rc`, as root):

- turns on the driver's `code_print` and `dbg_level` switches, so the driver prints the length of every
  IR pulse to the kernel log, and decodes the full 32-bit frame from those itself
  (leader ~4400, bit 0 ~560, bit 1 ~1670, repeat ~2250, in ~2 µs units);
- grabs the IR input device, passes the box's own remote through unchanged, and drops the driver's
  stray keys for other remotes;
- presses the mapped key for a mapped code (through a uinput device, "Mortal1 IR remote"; held
  buttons repeat after about 1/3 s);
- writes each decoded code to `/data/misc/mortal1/ir_last` for the launcher's mapping screen, and
  `/data/misc/mortal1/ir_ready` while it runs.

Mappings live in the launcher's `files/irmap.txt` (`<usercode> <code> <linux key> <button id>`) and are
re-read whenever they change.

## Settings entry

TV Settings has no way for an app to add an entry inside Remotes & Accessories. Its partner
customization adds the entry to the main list, but this build of Settings crashes if any resource it
reads is missing (it reads seven screens' layouts) and gives the added entry nothing to open. So the
launcher supplies every screen's full layout, and its *Solaros menu sounds* accessibility service opens
the mapping screen when OK or Right is pressed on the "IR remote" entry.

## Build

    python3 -m ziglang cc -target arm-linux-musleabihf -static -Os -o m1irmapd m1irmapd.c

The built binary is `firmware/bin/m1irmapd`. Live test without flashing: `scripts/tv_ir_test.bat`.
