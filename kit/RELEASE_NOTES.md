## Mortal-1 Custom Firmware v1.17 — build-it-yourself kit

Clean, honest and tuned Android 14 for the **Mortal T1** TV box (board `XR8223518K-V1.0`, RK3518).

**What changes on your box**
- **Removed:** the hidden `daemon12138` proxy/botnet service, the first-boot pirate-app installer, the hidden app stores and updaters, and the disguised system apps.
- **Guide button works in apps (v1.17):** Android sent the Guide button to Google's Live Channels app, which isn't on the box, so no app ever saw it; now the app on screen gets it (e.g. an IPTV player's programme guide). Also: Mute is no longer offered in *Settings → IR remote*, and banners the launcher draws itself now line up with the icon pack's.
- **Launcher update (v1.16):** the newest launcher is built in: *Settings → IR remote* opens on the first press and has an icon like the other Settings entries, and Back on the Settings gear or sound button goes back to Video Apps.
- **Use another IR remote (v1.15):** *Settings → IR remote* (right after Remotes & Accessories) lets the box's built-in IR receiver work with any NEC-style remote: pick a button (Menu, arrows, OK, colours, playback, channel, digits, Home, Power...), press OK, then press the matching button on your remote. Held buttons repeat, and the box's own remote works as before. A small service (`mortal1_irmapd`) decodes every remote's full code from the IR driver's pulse timings, since the driver itself only understands the box's own remote.
- **Settings sounds stay on (v1.14):** the box's Settings app clears Android's list of accessibility services every time it opens, which switched the launcher's *Solaros menu sounds* service off. The launcher now puts it straight back, and the sleep service grants it the permission for that at every boot, so a fresh flash needs no extra step.
- **SOLAROS (v1.13):** the boot logo and boot video now read **SOLAROS** (same reactor, font, two-tone colours and glitches). The launcher's menu sounds now play in its grid menus, and in **Settings** too (cursor, OK and Back) at the launcher's sound level, through the launcher's *Solaros menu sounds* accessibility service.
- **Fixes (v1.12):** the standby LED is red (not purple) after sleeping with Power; the launcher's interface sounds have three quieter levels plus off.
- **Sleep (v1.11):** after 1 hour without input (or straight away on Power) the picture goes off and the LED turns red; **any** remote button, USB or Bluetooth key brings it back, and Power no longer reboots the box. This vendor's Android ignores every key but Power while asleep and reboots on the second Power press, so Android itself never sleeps: a small service (`mortal1_sleepd`) switches the HDMI output off and on instead, and waits while a video or audio is playing. Idle time: `persist.mortal1.sleep_minutes` (default 60, 0 = never). The launcher pauses while asleep and ignores the key that wakes the box. (v1.10's key-layout and wakelock attempts are removed.)
- **Overlay fix (v1.9):** the product overlay config now lists every overlay. Since v1.4 its presence had switched off the static ones, including the fixed-volume overlay and the OpenGApps ATV overlay.
- **Fixed volume (v1.8):** the box always outputs full volume; the TV controls loudness. Volume keys and the volume panel do nothing on the box (framework overlay `Mortal1SystemTweaks`). For no notification sounds or pop-ups, turn on Do Not Disturb (priority mode) and switch off heads-up notifications; the in-place updater does both.
- **Boot text (v1.7):** the boot video now reads "Initializing Firmware" and "Calibrating System".
- **No Android screensaver (v1.6):** Google's Backdrop ("Ambient Mode") is removed; the launcher has its own burn-in-safe screensaver.
- **See-through Settings (v1.5):** Settings now floats over the home screen (launcher visible behind, dimmed) and uses the launcher's fonts; Google Sans font requests map to light Roboto (`/product/etc/fonts_customization.xml`).
- **Settings theme (v1.4):** the Settings app is recoloured to match the launcher (navy panels, cyan highlights) by a built-in overlay; it can be turned off with `adb shell cmd overlay disable dev.mortal1.settingsoverlay`. The built-in launcher is updated too (Settings button beside the clock, 12-hour clock support).
- **New boot screen (v1.3):** a HUD reactor logo with a glitching boot video replaces the Google TV logo and animation (made by `bootanim/render.py`). Phone ringtones are removed to make room for it.
- **New home screen (v1.2):** the [Mortal-1 sci-fi launcher](https://github.com/jjjwelch/Mortal-1-Custom-TV-Launcher) is built in and is the only home screen. Android TV Home and the vendor "Apps" drawer are removed. For the glitch icons, install the Glitch Reflections TV icon pack (the launcher works without it).
- **Also removed (v1.1):** Calculator, Camera (the box has no camera), Media Center, Home Media Center, the vendor "Dynamic UI" launcher switcher, and Wi-Fi Display.
- **Fixed:** the kernel's fake RAM (8 GB → the real 1.5 GB).
- **Faster:** CPU and GPU at full speed, memory at 928 MHz (tested with memtester: 10/10 passes).
- **Results:** Settings opens 45% faster and the home screen 18% faster.

**Why it's a kit and not a download**
The finished firmware would contain Google's apps, which we can't redistribute. This kit builds the firmware from **your own box's backup**. It contains only our changes:
- a 4.5 MB system patch (includes the launcher and the boot video)
- the 8.6 MB boot patch (patched GPL kernel and the boot logo)
- memory loaders
- the partition table

The builder checks that the result is **byte-identical** to the tested firmware.

**How to use it:** follow the step-by-step guide in the [README](https://github.com/jjjwelch/Mortal-1-Android-TV-Box-RK3528-3518-Custom-FW#readme).

The zip's sha256 is in `Mortal-1-Kit-v1.17.zip.sha256`, attached to this release.
