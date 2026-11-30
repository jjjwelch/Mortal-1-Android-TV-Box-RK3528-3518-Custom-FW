# Mortal-1 Custom Firmware (Mortal T1 TV box, RK3518)

This is new software for the **Mortal T1** Android TV box. It makes the box **safe**, **honest** and **faster**.

The box came with some nasty surprises hidden inside:
- A secret program that could rent out your internet connection to strangers and let other people control the box.
- Pirate TV apps that came preinstalled.
- A fake "8 GB of RAM" (it really has 1.5 GB) and a fake "Android 16" (it's really Android 14).

This firmware removes the bad stuff, tells the truth about the hardware, and tunes it to run as fast as it safely can.

| | Original box | With this firmware |
|---|---|---|
| Hidden spy/proxy program | Yes 😬 | **Gone** |
| Pirate apps installed on first boot | Yes | **Gone** |
| RAM it *says* it has | 8 GB (a lie) | **1.5 GB (the truth)** |
| Memory speed | 780 MHz | **928 MHz** |
| Graphics chip speed | mostly 700 MHz | **800 MHz** |
| Opening Settings | 1.18 s | **0.64 s** |

---

## Before you start: is this the right box?

Firmware is like a key cut for one exact lock. On the wrong box it can stop the box from starting at all. So check first.

1. **Open the box** (a few clips or screws) and look at the green circuit board.
2. Look for these words printed on the board and on the chips:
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
| The **firmware folder** `MortalT1_CustomFW_v1.0` | The firmware itself (2.6 GB, too big to store on GitHub). |
| A toothpick or paperclip | To press the hidden button. |

---

## Step 1 (recommended): save a copy of the original software

This is like taking a photo of a LEGO model before you take it apart: you can always build it back. It only works while the box still has its original software.

1. On the box, turn on **Developer options** and **Network debugging**. Note the box's IP address and port (for example `192.168.0.59:2025`).
2. Use `tv_backup.bat` from the companion repo [Mortal-1-Android-TV-Box-RK3528-3518-Clean-FW](https://github.com/jjjwelch/Mortal-1-Android-TV-Box-RK3528-3518-Clean-FW) (put your box's IP in it).
3. Keep the `stock_backup` folder it makes somewhere safe.

The backup contains the box's original hidden spy program. **Don't share it or put it back on a box** unless you're restoring that exact box.

---

## Step 2: put the box into "flashing mode"

The box has a secret mode where it listens to the PC instead of starting Android.

1. **Unplug the box's power.**
2. Plug the **USB-A to USB-A cable** into the PC and into the box's USB port. If the box has two ports, try the one closest to the power socket first.
3. Find the **reset button**. It's usually hidden inside the **AV hole** (the little round headphone-looking socket), or in a tiny pinhole underneath. Push the toothpick in gently until you feel a click, and **keep holding it**.
4. While still holding the button, **plug the power back in**.
5. Count to 3, then let go.
6. Open **RKDevTool**. At the bottom it should say **"Found One LOADER Device"** or **"Found One MASKROM Device"**. Either one is fine. 🎉

**Nothing found?**
- Try the other USB port.
- Try holding the button longer.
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

**Double-check every address.** One wrong digit is like delivering a letter to the wrong house. The same list is in `FLASHING.txt` inside the firmware folder.

**Leave these alone:** `security`, `baseparameter` and `backup`. `security` holds secret keys that belong only to *that* box, like its own fingerprint, so we never overwrite it.

---

## Step 4: flash!

1. Click **Run**.
2. Watch the log on the right. Each file gets written, then checked. The big `super` file takes a few minutes.
3. **Don't unplug anything** until the log says it finished successfully. Unplugging halfway is like pulling a cake out of the oven too early.

---

## Step 5: first start

1. Unplug the USB cable, then unplug and replug the box's power.
2. The first start goes into a **recovery screen** by itself and wipes the old user data. It does this on purpose, to clean out anything the old software left behind.
3. Then Android starts and you get the normal setup screens. The first start can take a few minutes. Be patient. ⏳

---

## Step 6: make it yours

- Install your apps (Netflix, YouTube, and so on) from the **Play Store**. Apps from the Play Store get checked and updated automatically. Apps from random websites don't.
- **Don't** install "free TV" apps from unknown app stores. That's exactly how the original box got infected.
- Want the sci-fi star-map home screen? See [Mortal-1-Custom-TV-Launcher](https://github.com/jjjwelch/Mortal-1-Custom-TV-Launcher).
- If you turn on **Network debugging** for any reason, **turn it off again** when you're done. While it's on, anyone on your Wi-Fi could control the box.

---

## Uh-oh: something went wrong

**The box won't start** (black screen, or stuck on the logo):
1. Go back to **Step 2** and get into flashing mode again.
2. Click **Advanced Function**. Next to **Boot**, pick `ddr/loaders/MiniLoader_RK3528_lp3_780MHz.bin` (the safe-speed loader from this repo) and click **Download**.
3. Flash again (Step 3), but use the 780 MHz loader as the **Loader** row.

**You want the original software back:** flash the files from your `stock_backup` folder, using the same addresses as the table in Step 3. Use the 780 MHz loader.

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

The malware investigation and the first clean-up are in the companion repo [Mortal-1-Android-TV-Box-RK3528-3518-Clean-FW](https://github.com/jjjwelch/Mortal-1-Android-TV-Box-RK3528-3518-Clean-FW).
