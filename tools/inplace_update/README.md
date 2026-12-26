# In-place updates (for a box already running this firmware)

| Script | Step | What changes |
|---|---|---|
| `u13.sh` + `tv_update_v13.bat` | v1.0 → v1.3 | boot and super |
| `u14.sh` + `tv_update_v14.bat` | v1.3 → v1.4 | Settings theme |
| `u15.sh` + `tv_update_v15.bat` | v1.4 → v1.5 | see-through Settings; 12-hour time |
| `u16.sh` + `tv_update_v16.bat` | v1.5 → v1.6 | Backdrop removed, system screensaver off |
| `u17.sh` + `tv_update_v17.bat` | v1.6 → v1.7 | boot video text |
| `u18.sh` + `tv_update_v18.bat` | v1.7 → v1.8 | fixed full volume; Do Not Disturb (priority) and no pop-up notifications |
| `u19.sh` + `tv_update_v19.bat` | v1.8 → v1.9 | overlay config lists every overlay |
| `u110.sh` + `tv_update_v110.bat` | v1.9 → v1.10 | first sleep attempt (superseded by v1.11) |
| `u111.sh` + `tv_update_v111.bat` | v1.10 → v1.11 | sleep service: picture off after an idle hour or on Power, any key wakes; launcher update |
| `u112.sh` + `tv_update_v112.bat` | v1.11 → v1.12 | red standby LED after a Power sleep; quieter launcher sounds |
| `u113.sh` + `tv_update_v113.bat` | v1.12 → v1.13 | SOLAROS boot logo and video (boot and super); menu sounds in the launcher grids and in Settings (launcher accessibility service on) |
| `u114.sh` + `tv_update_v114.bat` | v1.13 → v1.14 | Settings sounds stay on (launcher re-enables its service; sleep service grants WRITE_SECURE_SETTINGS at boot) |
| `u115.sh` + `tv_update_v115.bat` | v1.14 → v1.15 | IR remote mapping (m1irmapd service; launcher with Settings > IR remote). Runs are in 1 MiB units, made from the box's own checksums (`tv_v115_prep.bat`) |
| `u116.sh` + `tv_update_v116.bat` | v1.15 → v1.16 | Newest launcher built in (IR remote entry fixes, Back to Video Apps) |
| `u117.sh` + `tv_update_v117.bat` | v1.16 → v1.17 | Guide button reaches apps (SystemTweaks overlay drops GUIDE from the global keys), launcher fixes |

Updates a running box without RKDevTool and without wiping it: writes only the
4 KB blocks of `super` that differ from the previous version, as root with `dd`. It checks the
current images first and verifies them afterwards, then reboots. (v1.3 and v1.13 also write `boot.img`, for the boot logo.)

The block data (`super_blocks.bin`, `super_runs.txt`: start block, count, offset in the blob) is made
from the two images on the PC and contains Google/vendor code, so it is not in this repo.
