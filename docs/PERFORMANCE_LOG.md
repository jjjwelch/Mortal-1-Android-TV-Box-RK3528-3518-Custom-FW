# Performance log

## Baseline (2026-11-29, clean firmware, Android 14)
- **RAM is faked in the kernel.** `/proc/meminfo` reports MemTotal 8,190,816 kB, exactly 4× LowTotal+HighTotal (2,047,704 kB). There's no bind mount over `/proc/meminfo`, so the patch is inside the kernel's `meminfo_proc_show`. The hardware map (`/proc/iomem`, DT memory node) shows about **1.5 GB** of System RAM (`0x00200000-0x083fffff`, `0x08c00000-0x5fffffff`). `dumpsys meminfo` reports about 4.1 GB "Lost RAM".
- The rest is normal. **Memory management:** lmkd uses PSI (`ro.lmk.use_psi=true`), which measures real pressure, so the low-memory killer isn't fooled by the fake total. `ro.config.low_ram=true`. zram is 1.5 GB lz4.
- **Clocks:** CPU 4× A53 up to 1.416 GHz on the `interactive` governor. GPU (Mali-450) 700/800 MHz with `simple_ondemand`. DDR 324–780 MHz with `dmc_ondemand`.
- **Hardware health:** eMMC sequential read is 86 MB/s. SoC temperature is 43 °C at idle.
- **UI:** 1920x1080 at density 320. Animation scales are window 0.5, transition 0, animator 0.5.
- **No default HOME was set** (`ResolverActivity`), so pressing Home shows a launcher chooser. This is a leftover of the vendor `preinstall.sh` disabling the TV launcher.
- **Cold launch:** Settings takes 1179 ms (TotalTime).
- **Idle PSS (top):** system 109 MB, katniss (Assistant hotword) 80 MB, Play Store 75 MB, GMS persistent 61 MB, `com.liajt.setkey` (vendor remote-key app) 44 MB, Settings 39 MB, SystemUI 38 MB.

## Step 1: default launcher
`device-scripts/tune1.sh` sets Android TV Home (`com.google.android.tvlauncher`) as the default and removes Google TV (`launcherx`) and Leanback for the user (`pm uninstall --user 0`). `tune1_undo.sh` restores them with `install-existing`. `tools/clean_build.py` now also drops both launchers from `/system` in the next image build. Voice search is kept, by choice.

### Step 1 result
- Android TV Home is the default HOME. Google TV and Leanback were uninstalled for user 0.
- **First-run timings (not comparable):** Home cold launch took 6364 ms (the launcher's first ever run). Settings took 1673 ms.
- **Memory:** the TV launcher uses 100 MB PSS. `katniss:search` (62 MB) started alongside it. Used RAM is 1.0 GB.
- **Note:** after the factory reset, apps aren't AOT-compiled yet and run under JIT until background dexopt runs.

## Step 2: compile apps now
`device-scripts/tune2.sh` runs `cmd package bg-dexopt-job` immediately. `device-scripts/bench.sh` does 3 cold launches each of Home and Settings plus a RAM summary, run after a reboot.

### Step 2 result (after reboot, 12 min uptime)
- `bg-dexopt-job` finished in about 65 s. Android TV Home, TV Settings and the Play Store went from `run-from-apk`/`verify` to `speed-profile`. GMS and SystemUI stayed at `verify`.
- **Settings cold launch:** 741 / 736 / 734 ms, down from 1179 ms at baseline (**about −37%**).
- **Used RAM:** 815 MB, down from 1.0 GB after step 1.
- **Home timing:** the first bench version measured 0 ms for Home, because the intent was delivered to the already-running launcher. `bench.sh` now opens Settings first so the Home launch is truly cold.
- The box now has a static IP of 192.168.0.62, and all scripts use it.

## Step 3: compile SystemUI and GMS, run the CPU at full speed
`device-scripts/tune3.sh` does three things:
- compiles SystemUI with `speed`
- compiles GMS with `speed-profile`
- sets every cpufreq policy to the `performance` governor (1.416 GHz)

The governor setting only lasts until the next reboot. It will be made permanent with an init `.rc` in the next image build. `tune3_undo.sh` puts the governor back to `interactive`. `bench.sh` now also logs the governor, frequency and SoC temperature. If temperatures climb long term, the user can add active cooling.

### Step 3 result (22 min uptime)
- **SystemUI** is now `speed`. GMS stayed at `verify`: `speed-profile` compiled nothing because GMS has no usable profile yet. A full `speed` compile of GMS is very large and was skipped.
- **Settings cold launch:** 725 / 750 / 719 ms. That's within noise of step 2 (~737 ms), so the **performance governor gave no measurable gain**. The `interactive` governor already reaches 1.416 GHz during launches. Recommendation: revert to `interactive`.
- **Home cold launch** (first valid measurement): 1795 / 1783 / 1864 ms.
- **Temperature:** 52 °C → 55 °C with the performance governor. **Used RAM:** 816 MB (unchanged).
- **Conclusion:** CPU clock isn't the bottleneck. The remaining levers are memory (the fake 4× MemTotal), launcher weight, and resident vendor/Google services.

## Step 4: fix the fake RAM in the kernel
- **The cause:** `meminfo_proc_show` in the vendor kernel (Image offset `0x3a21a0` and `0x3a21d8`) shifts MemTotal and MemFree by `<< 4` instead of `<< 2`, so both show 4× their real value. Every other field is correct.
- **The fix:** `tools/kernel_memfix.py` patches those 2 bytes and recompresses the LZ4 kernel into the same space (5 bytes to spare). Only the kernel region of `boot.img` changes. Output sha256 (v2, with the corrected header id): `364e0e08e95e144077fc69aec5f3df609cbb913198920ba279a8e6a31bda7cb0`.
- **Flashing:** `scripts/tv_flash_memfix.bat` pushes the image, checks its sha256, `dd`s it to `boot` and verifies the readback. `scripts/tv_memcheck.bat` then compares `/proc/meminfo` with the zone managed pages and `/proc/iomem`.
- **Recovery:** if the box doesn't boot, write `stock_backup/boot.img` at LBA `0x0000C800` with RKDevTool.
- **Open question:** the patched kernel should show about 2.0 GB, but `/proc/iomem` lists only about 1.5 GB of System RAM. `memcheck.sh` will settle this.

### Step 4, first attempt: did not boot
- The first image (sha256 `4eb8dd71…`) stopped at the boot logo. The boot.img v2 header `id` (offset 576) is a SHA-1 over kernel, ramdisk, second, recovery_dtbo and dtb, each followed by its le32 size. **Rockchip U-Boot checks it** and refuses to boot on a mismatch. The stock image's id matches its contents, which confirms U-Boot enforces it.
- `kernel_memfix.py` now recomputes the id (and checks the algorithm against the stock image first), producing v2.
- **Recovery:** the box can't boot, so the ADB route is out. Write `boot_memfix_v2.img` (or `stock_backup/boot.img`) at `0x0000C800` with RKDevTool over USB in loader mode.
- **Lesson:** any future boot/recovery image edit must update the header id.

### Step 4, v2 result (booted)
- **/proc/meminfo:** MemTotal 2,047,704 kB (was 8,190,816). `dumpsys meminfo` Lost RAM went from 4.1 GB to 156 MB.
- **A second fake showed up:** the zone managed pages total 1,523,416 kB (Normal 739,032 + HighMem 784,384), which matches `/proc/iomem` (about 1.5 GB). That's exactly **512 MB less** than MemTotal.
- **Cause:** `si_meminfo()` (Image offset `0x2f4d74`). When totalram is between 1 GB and about 1.6 GB, it adds `0x20000` pages (512 MB) to totalram and freeram and sets a flag. `si_mem_available()` reads that flag and adds 512 MB to MemAvailable.
- **Bench (interactive governor, 3 min uptime):** Home 2090 / 1576 / 1620 ms, Settings 752 / 760 / 736 ms, Used RAM 763 MB.

### Step 4, v3: both fakes removed
- `tools/kernel_memfix.py` now also changes `bls` to `b` at `0x2f4d8c`, so the fake branch is never taken and the flag stays 0.
- The kernel differs from stock in 3 bytes. The recompressed stream fits with 5 bytes to spare, and the header id is recomputed.
- boot image sha256: `fa15e4c769324a095017e26bda544b79a1131b84f8be25d83a20a10a99b846bc`
- Expected after flashing: MemTotal of about 1,523,416 kB.

## Step 5: custom super image v1
`tools/custom_build.py`, built from stock `super.img`:
- all clean-firmware removals
- the Google TV and Leanback launchers removed from `/system`
- a new `vendor/etc/init/init.mortal.perf.rc` (labelled `vendor_configs_file`) that sets the `performance` governor at `sys.boot_completed`, so the CPU boost now survives reboots

The LP metadata is identical and both partitions pass `e2fsck`. sha256 `3050d96de5cd4a2699d23ebb63974d5e06c1167bd93a18d093e8253391707fb1` (log in `builds/`). Flash it at `super` (`0x001FD000`).

### Step 4 v3 + super v1 result (flashed with RKDevTool)
- **Memory is now correct:** MemTotal is 1,523,416 kB, matching the zone managed pages and `/proc/iomem` exactly. LowTotal is 739,032 kB and HighTotal is 784,384 kB. Android reports Total RAM 1.52 GB.
- **zram resized itself** from 1.5 GB to 1.14 GB (about 75% of the now-correct RAM).
- **Bench (9 min uptime):** Home 2041 / 1610 / 1599 ms, Settings 707 / 730 / 718 ms, Used RAM 773 MB, 50.8 °C.
- **The performance governor did not stick.** Vendor `/vendor/bin/rk_scan_dvfs.sh` (service `vendor.scandvfs`, started on `sys.boot_completed` by `init.rk3528.rc`) writes `interactive` back after Rockchip's boot-time boost. It also pins the background cpuset to cores 0-1, switches the GPU from `performance` to `simple_ondemand`, and sets the touchboost to 1.416 GHz for 5 s.

## super v2
`custom_build.py` gained in-place `EDIT`s that keep the original mode, owner and label. `rk_scan_dvfs.sh` now writes `performance` instead of `interactive`. That's a one-line diff of the same size, still 0755 root:shell with label `rk-scandvfs_exec`. The redundant `init.mortal.perf.rc` was dropped. sha256 `0e145798e011d7dce5ceeddd23d23e07e4e5766043f2b4a82148ab3528677aef`.

## super v3
super v2 plus the GPU pinned at 800 MHz. The vendor `rk_scan_dvfs.sh` line `echo simple_ondemand > /sys/class/devfreq/ff700000.gpu/governor` becomes `performance`. The script diff is 2 lines (CPU and GPU governor), with mode 0755 root:shell and label `rk-scandvfs_exec` kept. Both partitions pass `e2fsck`, and the LP metadata is identical to stock. sha256 `07d9cffe2abea3e407f66fdd3c7c36a07433ab83e7c7753d1fff0fff8b69111d`.

## After the DDR change (LPDDR3 780 → 928 MHz), 3 min uptime
- **Home cold launch:** 1640 / 1396 / 1444 ms (avg about 1493). Before the DDR change it was 1986 / 1591 / 1585 (avg about 1721): **−13%**.
- **Settings cold launch:** 655 / 640 / 636 ms (avg about 644). Before it was 680 / 731 / 704 (avg about 705): **−9%**.
- **Used RAM:** 783 MB. **Temperature:** 46.6 °C. **CPU:** performance at 1416 MHz.

### Overall versus the original baseline (clean firmware, before tuning)
| | Baseline | Now | Change |
|---|---|---|---|
| Settings cold launch | 1179 ms | ~644 ms | **−45%** |
| Home cold launch | ~1814 ms (first valid measurement) | ~1493 ms | **−18%** |
| Reported RAM | 8 GB (fake) | 1.52 GB (real) | fixed |
| DDR | 780 MHz | 928 MHz | +19% bandwidth |
