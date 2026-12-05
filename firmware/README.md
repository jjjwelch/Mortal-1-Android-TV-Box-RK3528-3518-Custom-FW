# Firmware v1.13 (folder package for RKDevTool)

| Image | Source | sha256 |
|---|---|---|
| MiniLoaderAll.bin | `ddr/loaders/MiniLoader_RK3528_lp3_933MHz.bin` (stock DDR v1.11 @ 928 MHz + stock SPL) | 6ffe2965… |
| uboot, dtbo, vbmeta, recovery | stock dump | as in `stock_sha256` |
| misc | stock dump: Rockchip `boot-recovery` / `--wipe_all` at 0x4000, so the first boot factory-resets | 485628a1… |
| boot | `boot_memfix_logo_v5.img` (kernel RAM fakes removed, SOLAROS boot logos, header id fixed) | 9b755e6e… |
| super | `super_custom_v17.img` (malware removed, unused vendor apps, ringtones and the Backdrop screensaver removed, Mortal-1 launcher as the only home screen, see-through Settings theme with launcher fonts, fixed full volume, sleep service, SOLAROS boot video, system sounds mapped to the launcher's cursor sound, CPU and GPU at performance) | 98685c24… |

**Deliberately not included:**
- `security`: Rockchip secure storage (`SSKR`), specific to each device.
- `baseparameter`: per-box display settings.
- `backup`: empty.
- `trust`: empty.
- `cache`, `metadata`, `userdata`: reformatted by the wipe.

The partition table (`parameter.txt`) is taken from the stock GPT.

## Packaging decision
No update.img was built: the official packers (`afptool`, `rkImageMaker`) couldn't be fetched because gitlab.com is blocked here, so the user chose the folder format. The folder is `MortalT1_CustomFW_v1.9/` with `Image/`, `package-file`, `SHA256SUMS` and `FLASHING.txt`. `package-file` and `parameter.txt` are ready if an update.img is packed later.

## Flash (RKDevTool → Download Image, MASKROM or LOADER mode)
| Address | Name | File |
|---|---|---|
| 0x00000000 | Loader | Image/MiniLoaderAll.bin |
| 0x00000000 | Parameter | Image/parameter.txt |
| 0x00004000 | uboot | Image/uboot.img |
| 0x00008000 | misc | Image/misc.img (factory reset on first boot) |
| 0x0000A000 | dtbo | Image/dtbo.img |
| 0x0000C000 | vbmeta | Image/vbmeta.img |
| 0x0000C800 | boot | Image/boot.img |
| 0x0002C800 | recovery | Image/recovery.img |
| 0x001FD000 | super | Image/super.img |
