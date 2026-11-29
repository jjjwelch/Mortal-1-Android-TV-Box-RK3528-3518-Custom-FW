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
