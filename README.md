# Mortal-1 Custom Firmware (Mortal T1 TV box, RK3518)

This is new software for the **Mortal T1** Android TV box.

The box came with some nasty surprises hidden inside:
- A secret program that could rent out your internet connection to strangers and let other people control the box.
- Pirate TV apps that came preinstalled.
- fake "8 GB of RAM" (it really has 1.5 GB) and fake "Android 16" (it's really Android 14).

This firmware removes all that, and tunes it to run as fast as it safely can.

**Related projects**
- **[Mortal-1 Custom TV Launcher](https://github.com/jjjwelch/Mortal-1-Custom-TV-Launcher)**: sci-fi solar-system home screen this firmware ships with, with screenshots.
- **[Mortal-1 Clean Firmware](https://github.com/jjjwelch/Mortal-1-Android-TV-Box-RK3528-3518-Clean-FW)**: the malware investigation and the first clean-up this firmware builds on.

| | Original box | With this firmware |
|---|---|---|
| Hidden spy/proxy program | Yes | **Gone** |
| Pirate apps installed on first boot | Yes | **Gone** |
| RAM it *says* it has | 8 GB | **1.5 GB** |
| Memory speed | 780 MHz | **928 MHz** |
| Graphics chip speed | mostly 700 MHz | **800 MHz** |
| Opening Settings | 1.18 s | **0.64 s** |
| Sleep | Never; Power "turns off", then reboots on the next press | **After 1 hour idle or on Power; any remote button, USB or Bluetooth key wakes it** |
| Other IR remotes | Only the box's own remote | **Any NEC-style IR remote, buttons mapped in Settings** |

**What you get**
- **Cleaned out:** the hidden proxy/botnet service, the pirate-app installer, hidden app stores and updaters, and the junk apps (calculator, camera, media centers, Wi-Fi Display, the vendor launcher switcher).
- **Honest and faster:** the real 1.5 GB of RAM is reported, and memory, CPU and graphics run at their full safe speeds.
- **A new home screen:** the [Mortal-1 sci-fi launcher](https://github.com/jjjwelch/Mortal-1-Custom-TV-Launcher) is built in and is the only home screen, with a burn-in-safe screensaver and interface sounds (three levels or off).
- **Matching look:** a SOLAROS boot logo and glitching boot video, and a see-through Settings app in the launcher's colours and fonts.
- **Quiet:** the box always outputs full volume (the TV controls loudness), and notifications make no sound and don't pop up. Settings plays the launcher's menu sounds at the launcher's sound level.
- **Use your own remote:** *Settings → IR remote* (after Remotes & Accessories) maps another IR remote's buttons to the box's: pick a button, press OK, then press that button on your remote. Holding a mapped button repeats it, and the box's own remote keeps working. Works with NEC-style remotes, the most common kind (see [`tools/irmap`](tools/irmap/README.md)).
- **Sleep that works:** after 1 hour without input, or when you press Power, the picture goes off and the LED turns red. Any remote button, USB or Bluetooth key brings it back, and it stays awake while a video or music is playing. (The vendor's own sleep ignores every button except Power and reboots the box on the second press, so the firmware does its own sleep instead; see [`tools/sleep`](tools/sleep/README.md).)

---

## Before you start: is this the right box?

Firmware is like a key cut for one exact lock. On the wrong box it can stop the box from starting at all. So check first.

1. **Open the box** and look at the circuit board.
2. Look for these words printed on the board and on the chips (Careful not to damage the thermal pad):
   - Board: **`XR8223518K-V1.0`**
   - Main chip: **`RK3518`**
   - Memory chip: **`SK hynix H9TQ64AAETAC`**

✅ **All three match?** Great, keep going.

⚠️ **Board and main chip match, but the memory chip is different?** Your memory may not like the faster speed. Do this one swap before flashing:
- delete `Image\MiniLoaderAll.bin` from the firmware folder
- copy `ddr/loaders/MiniLoader_RK3528_lp3_780MHz.bin` (from this repo) into `Image\`, and rename the copy to `MiniLoaderAll.bin`

That runs the memory at the original safe speed.

❌ **Different board or main chip?** Stop. This firmware isn't for your box.

---

## What you need

| Thing | Why |
|---|---|
| A Windows PC | Runs the flashing program. |
| A **USB-A to USB-A cable** (both ends the big flat plug) | Connects the PC to the box. A normal phone cable won't work. |
| **RKDevTool** (Rockchip's flashing program) and **DriverAssitant** (Rockchip's USB driver, and yes, that's how they spell it) | RKDevTool writes the firmware. The driver lets Windows talk to the box. Get both from Rockchip or a board maker's download page. Install the driver once, then restart the PC. |
| **Python 3** (free, from python.org; tick *"Add python.exe to PATH"* when installing) | Builds the firmware from your own box's backup. |
| **adb** (Google's free "Android SDK Platform-Tools" for Windows) | Lets the PC talk to the box over Wi-Fi to make the backup. |
| The **kit**: download `Mortal-1-Kit-v1.15.zip` from this repo's **Releases** page (right side of the GitHub page) and unzip it | Our changes, plus the two helper scripts. |

---

## Step 1: back up your box, then build your firmware

**Why can't I just download the firmware?** The finished firmware would include Google's apps (Play Store and so on). Google only lets TV makers hand those out, so we can't post them. Instead, the kit **builds the firmware from your own box's software**. You end up with exactly the same result, byte for byte.

1. Put `adb.exe` (from Platform-Tools) in the unzipped kit folder, next to `1_backup_box.bat`.
2. On the box, turn on **Developer options** (Settings → System → About → press **Android TV OS build** 7 times), then **Developer options → Network debugging**. Write down the address it shows, like `192.168.0.59:2025`.
3. Double-click **`1_backup_box.bat`** and type that address. The box may ask "Allow debugging?". Say **Allow**. ☕ The backup takes 10–20 minutes.
4. Double-click **`2_build_firmware.bat`**. It checks your backup, builds your firmware, and checks the result is *exactly* the tested firmware. When it says **DONE**, you have a folder called `MortalT1_CustomFW_v1.15`.
   - It stops if your box has a different software version. Nothing gets built, and nothing is broken.
   - If your box's original memory setup is different from ours, it uses the safe original memory speed automatically.

**Keep the `stock_backup` folder safe and private!** It's your "undo" button. It also holds your box's own secret keys and the original malware, so **never share it**.

---

## Step 2: put the box into "flashing mode"

1. **Unplug the box's power.**
2. Plug the **USB-A to USB-A cable** into the PC and into the box's USB port.
3. Find the **reset button** on the back by the av port.
4. While still holding the button, **plug the power back in**.
5. Count to 3, then let go.
6. Open **RKDevTool**. At the bottom it should say **"Found One LOADER Device"** or **"Found One MASKROM Device"**. Either one is fine.

**Nothing found?**
- Check the driver is installed (restart the PC after installing it).

---

## Step 3: tell RKDevTool what to write

Click the **"Download Image"** tab. You'll see a table of rows.

Each row means "write *this file* at *this address*". Think of the eMMC (the box's storage) as a very long street, and the address as the house number.

Fill in the table so these rows are **ticked** ✅. Leave every other row unticked.

| ✅ | Address | Name | Path (click the box at the end of the row to pick the file) |
|---|---|---|---|
| ✅ | `0x00000000` | Loader | `Image\MiniLoaderAll.bin` |
| ✅ | `0x00000000` | Parameter | `Image\parameter.txt` |
| ✅ | `0x00004000` | uboot | `Image\uboot.img` |
| ✅ | `0x00008000` | misc | `Image\misc.img` |
| ✅ | `0x0000A000` | dtbo | `Image\dtbo.img` |
| ✅ | `0x0000C000` | vbmeta | `Image\vbmeta.img` |
| ✅ | `0x0000C800` | boot | `Image\boot.img` |
| ✅ | `0x0002C800` | recovery | `Image\recovery.img` |
| ✅ | `0x001FD000` | super | `Image\super.img` |

You can add a row by right-clicking the table and choosing **Add Item**.

**Double-check every address.** The same list is in `FLASHING.txt` inside the firmware folder.

**Leave these alone:** `security`, `baseparameter` and `backup`. `security` holds secret keys that belong only to *that* box, so never overwrite it.

---

## Step 4: flash!

1. Click **Run**.
2. Watch the log on the right. Each file gets written, then checked. The big `super` file takes a few minutes.
3. **Don't unplug anything** until the log says it finished successfully.

---

## Step 5: first start

1. Unplug the USB cable, then plug in the box's power.
2. The first start goes into a **recovery screen** by itself and wipes the old user data. It does this on purpose, to clean out anything the old software left behind.
3. Then Android starts and you get the normal setup screens. The first start can take a few minutes. Be patient.
4. Sleep works by itself: after 1 hour without input (or when you press Power) the picture goes off and the LED turns red, and any button brings it back. To change the hour, run [`scripts/tv_sleep_settings.bat`](scripts/tv_sleep_settings.bat) with the minutes, e.g. `tv_sleep_settings.bat 30` (change the IP address in it to your box's).

---

## Step 6: Test
- **Home screen:** the [Mortal-1 space launcher](https://github.com/jjjwelch/Mortal-1-Custom-TV-Launcher) should be the home screen. For its glitch icons, also install the Glitch Reflections TV icon pack. Newer launcher builds install over the built-in one with its `tv_launcher_install.bat`.
- **Settings:** press the gear in the top-right corner. Settings should open see-through over the home screen.
- **Volume:** the box's volume keys do nothing; turn the TV up or down instead.
- **Sleep:** press Power. The picture should go off and the LED turn red. Press any button and it should come straight back, with no boot animation.

---

## Already on the custom firmware? Update in place

[`tools/inplace_update`](tools/inplace_update/README.md) has the scripts that took the test box from one version to the next without reflashing: each checks the box is on the version before, writes only the parts that changed, verifies the result and reboots, keeping apps and settings.

The changed parts themselves contain pieces of Google's and the box maker's software, so they aren't in this repo. To move your own box to a newer version, build the new firmware with the kit from your backup and flash it as above.

---

## Something went wrong

**The box won't start** (black screen, or stuck on the logo):
1. Go back to **Step 2** and get into flashing mode. (You can get into maskrom mode by plugging and un-plugging the usb cable quickly, sometimes by un-plugging it barely. The timing has to be just right so keep trying)
2. Click **Advanced Function**. Next to **Boot**, pick `ddr/loaders/MiniLoader_RK3528_lp3_780MHz.bin` (the safe-speed loader from this repo) and click **Download**.
3. Flash again (Step 3), but use the 780 MHz loader as the **Loader** row.

**Flashing original software back:** flash the files from your `stock_backup` folder, using the same addresses as the table in Step 3. Use the 780 MHz loader.

---

## For the curious: what's inside

| Folder | What's there |
|---|---|
| `docs/HARDWARE.md` | Every chip on the board and what it really is. |
| `docs/PERFORMANCE_LOG.md` | Every speed-up, with before and after measurements. |
| `docs/CLOCKS.md` | CPU, graphics and memory speeds, and how we tested them. |
| `ddr/` | The memory speed work: loaders, test scripts and memtester results (10/10 passes at 928 MHz). |
| `tools/kernel_memfix.py` | Removes the kernel's two fake-RAM tricks (3 bytes!) and fixes the boot image checksum. |
| `tools/custom_build.py` | Builds the clean, tuned system image from an original `super.img`. |
| `firmware/` | Exactly which files go into the firmware folder and why. |
| `kit/` | The build-it-yourself kit: backup script, builder and patches (`tools/make_patch.py` makes the patches). |
| `tools/sleep/` | The sleep service (`sleepd.sh`) and why it's needed: the vendor's Android ignores every key but Power while asleep and reboots on the second Power press. Also the LED colour map. |
| `tools/inplace_update/` | Version-to-version updates for a box that's already on the custom firmware. |
| `scripts/` | Windows helper scripts used along the way: tuning and benchmarks, memory checks, the sleep and wake tests, the LED probe, and `tv_sleep_settings.bat` to change the sleep time. |

The malware investigation and the first clean-up are in the companion repo [Mortal-1-Android-TV-Box-RK3528-3518-Clean-FW](https://github.com/jjjwelch/Mortal-1-Android-TV-Box-RK3528-3518-Clean-FW).
