# In-place updates (for a box already running this firmware)

`u13.sh` + `tv_update_v13.bat`: v1.0 → v1.3 (boot + super). `u14.sh` + `tv_update_v14.bat`: v1.3 → v1.4 (super only). `u15.sh` + `tv_update_v15.bat`: v1.4 → v1.5 (super only, also sets 12-hour time). `u16.sh` + `tv_update_v16.bat`: v1.5 → v1.6 (Backdrop removed, system screensaver off). `u17.sh` + `tv_update_v17.bat`: v1.6 → v1.7 (boot video text). `u18.sh` + `tv_update_v18.bat`: v1.7 → v1.8 (fixed max volume overlay; DND priority + no heads-up). `u19.sh` + `tv_update_v19.bat`: v1.8 → v1.9 (overlay config lists all overlays). `u110.sh` + `tv_update_v110.bat`: v1.9 → v1.10 (first sleep attempt; superseded). `u111.sh` + `tv_update_v111.bat`: v1.10 → v1.11 (sleep service: HDMI off after an idle hour or on Power, any key wakes; launcher update). `u112.sh` + `tv_update_v112.bat`: v1.11 → v1.12 (red standby LED after a Power sleep; quieter launcher sounds).

Updates a running box without RKDevTool and without wiping it: writes the new `boot.img` and only the
4 KB blocks of `super` that differ between v1.0 (`07d9cffe…`) and v1.3 (`460a08ff…`), as root with `dd`.
It checks the current images first and verifies both partitions afterwards, then reboots.

The block data (`super_blocks.bin`, `super_runs.txt`: start block, count, offset in the blob) is made
from the two images on the PC and contains Google/vendor code, so it is not in this repo.
