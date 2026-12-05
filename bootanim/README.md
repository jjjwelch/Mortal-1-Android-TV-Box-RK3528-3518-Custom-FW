# Boot screen

A HUD "reactor" (blue ring segments turning at different speeds around a green core, with an energy
pulse every 3 seconds) above a two-tone **SOLAROS** wordmark (`SOLAR` green, `OS` grey), with glitch bursts in the launcher's
style: shifted slices, a red/cyan channel split and scanlines.

| File | Shown | Goes into |
|---|---|---|
| `logo.png` | from power-on until Android starts (U-Boot, then the kernel) | `boot.img` → resource → `logo.bmp` + `logo_kernel.bmp` (`tools/bootlogo.py`) |
| `bootanimation.ts` | while Android boots (15 s, 1080p30) | `/product/media/bootanimation.ts` (`tools/custom_build.py`) |

`logo.png` is exactly the video's first frame, so the hand-off is seamless.

Everything is drawn by `render.py`; `build.sh` rebuilds both files. Fonts: Comfortaa Bold and Share
Tech Mono, both under the SIL Open Font License (see `fonts/`).
