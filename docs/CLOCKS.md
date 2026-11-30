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

## GPU A/B result (`gpu_ab.sh`, first run): inconclusive
| Governor | Frames | Janky | p50 | p90 | p95 | p99 |
|---|---|---|---|---|---|---|
| simple_ondemand (700 MHz) | 247 | 16.6% | 32 ms | 57 ms | 65 ms | 93 ms |
| performance (800 MHz) | 90 | 21.1% | 25 ms | 57 ms | 73 ms | 77 ms |

The median and worst-case frame times improved at 800 MHz, but the second run rendered far fewer frames (the rows were already loaded), so the jank percentages aren't comparable. A repeated, alternating test is needed before changing the default.

## GPU A/B v2 (6 alternating rounds, ABBAAB, cold starts)
Janky-frame % per round (frame-time percentiles weren't captured: the awk also matched Android 14's `gpu percentile` lines. Fixed for next time).

| Round | Governor | Settings list | Home rows | Home frames |
|---|---|---|---|---|
| 1 | stock | 15.1 | 18.6 | 279 |
| 2 | 800 MHz | 14.3 | 10.8 | 333 |
| 3 | 800 MHz | 14.0 | 11.4 | 343 |
| 4 | stock | 11.9 | 13.4 | 322 |
| 5 | stock | 10.7 | 11.5 | 323 |
| 6 | 800 MHz | 12.2 | 10.8 | 333 |

- **Home rows:** 800 MHz is consistently best (10.8–11.4% jank, about 336 frames). Stock reached 11.5–18.6% (12.4% without the cold-start round 1). That's a small but repeatable gain.
- **Settings list:** no benefit. Jank falls over time regardless of governor, which is a warm-up effect.
- **Temperature:** 53.8–56.6 °C over the whole run, with no measurable difference between the governors.
- **Conclusion:** pinning the GPU at 800 MHz (a stock OPP at the stock voltage) gives a modest improvement on the graphics-heavy screen and no downside, so it goes into the next super build. The GPU isn't the main bottleneck. The launcher and CPU are.

## Final state (super v3 + DDR 928 MHz), confirmed by `devfreq_check.sh`
- **GPU:** `performance`, 800 MHz. **DDR:** 928 MHz (`dmc_ondemand`, held at max). **CPU:** `performance`, 1416 MHz.
- **GPU load during the same UI workload:** 0–12%, down from 53–87% at 700 MHz with DDR at 780 MHz. With the faster GPU clock and the higher memory bandwidth, the GPU now has plenty of headroom, so UI rendering on this box was largely limited by memory bandwidth and clock.
