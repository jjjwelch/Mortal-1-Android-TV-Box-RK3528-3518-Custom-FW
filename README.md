# Mortal T1 (RK3528 / "RK3518") – Custom Firmware

The goal is to get Android 16 running on this box, and to make it faster than the stock firmware.

The box was cleaned of factory malware first. That work is in the companion repo [Mortal-1-Android-TV-Box-RK3528-3518-Clean-FW](https://github.com/jjjwelch/Mortal-1-Android-TV-Box-RK3528-3518-Clean-FW).

## What the hardware actually is
These facts were confirmed from the device and its firmware.

| | Advertised / reported | Actual |
|---|---|---|
| Android | "Android 16" (spoofed fingerprint `google/Google_TV:16`) | **Android 14** (SDK 34, vendor 14, VNDK 34), userdebug build, security patch 2025-01-01 |
| SoC | RK3518 | RK3528A silicon labeled RK3518 (DT: `rockchip,rk3518-evb1-ddr4-v10`), 4× Cortex-A53 |
| GPU | – | Mali-450 MP2, **OpenGL ES 2.0 only** (`ro.opengles.version=131072`), no Vulkan |
| Kernel | – | **Linux 6.1.118, 32-bit ARM** (zImage, `armv7l`, 32-bit .ko modules) |
| Userspace | – | **32-bit only** (`zygote32`, abilist `armeabi-v7a`), `ro.config.low_ram=true` |
| RAM | 8 GB (shown in /proc/meminfo) | To be confirmed with `scripts/tv_baseline.bat`. Probably 2 GB, faked in software. |
| Storage | – | 7.3 GiB eMMC (`super` 2400 MiB, `userdata` 4038 MiB) |
| Wi-Fi/BT | – | AIC8800 (SDIO) |
| Boot | – | Bootloader unlocked, AVB verification disabled, Treble enabled, dynamic partitions |

## The Android 16 question
- **There's no prebuilt Android 16 for this hardware.** Google's Android 16 GSIs are arm64/x86_64 only, and they can't run on a 32-bit kernel. No Rockchip Android 16 BSP for RK3528 is known.
- **The only real route is to build AOSP 16 ourselves** as a 32-bit Android TV system image that runs on the existing Android 14 vendor, kernel and HALs (Treble). That needs a Linux build machine with at least 400 GB free disk and 64 GB RAM (Google's stated minimum). It should also be paired with a kernel/vendor compatibility check.
- **Google TV and the Play Store** are licensed (GMS) and aren't part of AOSP. An AOSP 16 build would be plain Android TV without Google certification.
- **On performance**, Android 16 is heavier than 14. On 4× A53, Mali-450 and roughly 2 GB RAM, it would most likely be *slower*, not faster.

## Plan
1. **Baseline:** confirm real RAM, CPU/GPU governors, zram, thermals and display mode. Measure performance (`scripts/tv_baseline.bat`).
2. **Optimized Android 14 (doable now):** debloat further, use a lighter launcher, tune zram/LMK/dex2oat, fix CPU/GPU governors, and set the correct display mode. Changes are applied with the same in-place image tooling (`tools/`), then measured before and after.
3. **Android 16 (research/experimental):** prepare a 32-bit AOSP 16 TV build configuration that targets the stock vendor. It only builds on suitable hardware.

## Tools
- `tools/lp_extract.py`: reads and extracts `super.img` (LP metadata)
- `tools/clean_build.py`: edits partitions inside `super.img` in place (the base for further image changes)
- `docs/partitions.txt`: GPT partition map
