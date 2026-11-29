# Clocks and OPP tables (from the stock device tree)

The same DTB is in `boot.img` and in the Rockchip resource image (`second`, `rk-kernel.dtb`). Voltages are picked per chip via PVTM or leakage (`opp-microvolt-L0..L5`).

| Block | OPPs in DT | Running system (baseline) |
|---|---|---|
| CPU (4× A53) | 1200, 1416 MHz | 1200 / 1416 available. `performance` governor since super v2. |
| GPU (Mali-450 MP2, `ff700000.gpu`) | 700, 800 MHz (L0–L5: 962.5–900 mV at 800 MHz) | `simple_ondemand`, 700 MHz at idle. Is 800 MHz reached under load? `devfreq_check.sh` will show. |
| GPU bus | 700, 800 MHz | – |
| DDR (`dmc`) | 324, 666, 780, **1056** MHz; 1184 MHz `status=disabled` | **only 324 / 528 / 780 MHz** offered by the kernel. Usable DDR points seem to come from the loader's DDR init (`ddr-v1.11-56f70fd2ad`), not the DT. |

The CPU table also has `rockchip,video-4k-freq` / `video-1080p-freq` = 1.2 GHz: the CPU is capped at 1.2 GHz during video playback. The vendor `init.rk3528.rc` sets touchboost to 1.608 GHz, but that frequency doesn't exist in this table.

## Measured usage (`devfreq_check.sh`, 2026-11-29)
- **GPU:** during UI load, utilisation was 53 → 83 → 87% but the clock **stayed at 700 MHz**. `simple_ondemand` only steps up above about 90% load. Over the session the GPU spent about 84% of its time at 700 MHz and 16% at 800 MHz. **It's underused.**
- **DDR:** held at 780 MHz (the highest point offered) the whole time. `system_status=0x801`. Only 324/528/780 MHz exist at runtime.
- **CPU:** 1416 MHz with the `performance` governor.
- **Next:** `device-scripts/gpu_ab.sh` measures launcher jank with `simple_ondemand` vs `performance` (fixed 800 MHz, a stock OPP at the stock voltage). If it helps, the vendor `rk_scan_dvfs.sh` line `echo simple_ondemand > .../ff700000.gpu/governor` becomes `performance` in the next super build.
