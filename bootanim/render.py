#!/usr/bin/env python3
"""Mortal-1 boot screen: HUD reactor + glitching wordmark.

  render.py logo  <out.png>           first frame, clean (bootloader logo; the video starts on it)
  render.py frames <dir> [seconds]    PNG frames at 30 fps for the boot video
  render.py still <t> <out.png>       one frame at time t (preview)

Everything is drawn procedurally; the only assets are two open fonts (OFL):
Comfortaa Bold (wordmark) and Share Tech Mono (HUD text).
"""
import math, os, random, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

W, H, FPS = 1920, 1080, 30
HERE = os.path.dirname(os.path.abspath(__file__))
FONT_WORD = os.path.join(HERE, 'fonts', 'Comfortaa-Bold.ttf')
FONT_MONO = os.path.join(HERE, 'fonts', 'ShareTechMono.ttf')

BLUE = (28, 140, 255)
BLUE_HI = (120, 205, 255)
GREEN = (120, 220, 70)
GREY = (150, 150, 150)
CYAN = (63, 247, 255)

CX, CY, R = W // 2, 455, 205          # reactor centre and outer radius
SS = 2                                # supersampling for the reactor layer
PULSE = 3.0                           # seconds between energy pulses
# glitch bursts: (start, length, strength)
BURSTS = [(0.55, 0.40, 1.0), (3.05, 0.30, 0.8), (5.10, 0.15, 0.45), (6.05, 0.35, 1.0),
          (8.30, 0.12, 0.4), (9.05, 0.30, 0.8), (11.6, 0.18, 0.5), (12.05, 0.40, 1.0), (14.2, 0.15, 0.5)]
STATUS = ['INITIALIZING FIRMWARE', 'CALIBRATING SYSTEM', 'LOADING MODULES', 'ESTABLISHING LINK', 'SYSTEMS NOMINAL']

_fonts = {}
def font(path, size):
    k = (path, size)
    if k not in _fonts: _fonts[k] = ImageFont.truetype(path, size)
    return _fonts[k]


def pulse_amount(t):
    """0..1 flash that peaks at each pulse and decays over ~0.6 s."""
    if t < 1.2: return 0.0
    ph = (t - 1.2) % PULSE
    return math.exp(-ph * 5.0) if ph < 1.0 else 0.0


def arc(d, cx, cy, r, a0, a1, width, color):
    """Thick arc from a0 to a1 degrees (clockwise, 0 = 3 o'clock)."""
    box = [cx - r, cy - r, cx + r, cy + r]
    d.arc(box, a0, a1, fill=color, width=int(width))


def reactor(t, flash):
    """RGBA reactor layer, size (2R*1.5)^2, centred."""
    size = int(R * 3.0)
    s = size * SS
    img = Image.new('RGBA', (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    c = s / 2
    k = SS
    rr = R * k
    lift = int(70 * flash)
    blue = tuple(min(255, v + lift) for v in BLUE) + (255,)
    blue_hi = BLUE_HI + (255,)

    # ring 1: outer thick segments with tabs, slow clockwise
    rot = t * 14
    for i, (a, span) in enumerate(((0, 95), (115, 70), (200, 125))):
        arc(d, c, c, rr * 0.97, rot + a, rot + a + span, 14 * k, blue)
    for a in (rot + 40, rot + 150, rot + 255):              # outward tabs
        rad = math.radians(a)
        for dw in (-4, 0, 4):
            ra = math.radians(a + dw)
            x0, y0 = c + math.cos(ra) * rr * 1.00, c + math.sin(ra) * rr * 1.00
            x1, y1 = c + math.cos(ra) * rr * 1.09, c + math.sin(ra) * rr * 1.09
            d.line([x0, y0, x1, y1], fill=blue, width=int(7 * k))
    # ring 2: thin, two gaps, counter-clockwise
    rot = -t * 22
    arc(d, c, c, rr * 0.86, rot, rot + 160, 4 * k, blue_hi)
    arc(d, c, c, rr * 0.86, rot + 185, rot + 335, 4 * k, blue_hi)
    # ring 3: medium segments, faster clockwise
    rot = t * 38
    for a in range(0, 360, 90):
        arc(d, c, c, rr * 0.75, rot + a, rot + a + 58, 11 * k, blue)
    # ring 4: dashes, counter-clockwise
    rot = -t * 30
    for a in range(0, 360, 12):
        arc(d, c, c, rr * 0.63, rot + a, rot + a + 5, 5 * k, blue_hi)
    # ring 5: two thick half arcs
    rot = t * 55
    arc(d, c, c, rr * 0.51, rot, rot + 140, 16 * k, blue)
    arc(d, c, c, rr * 0.51, rot + 180, rot + 320, 16 * k, blue)

    # green core: hex nut + ring + dot, slow turn
    g = tuple(min(255, v + int(60 * flash)) for v in GREEN) + (255,)
    rot = math.radians(t * 20)
    hexr = rr * 0.33
    pts = [(c + math.cos(rot + i * math.pi / 3) * hexr, c + math.sin(rot + i * math.pi / 3) * hexr) for i in range(6)]
    d.line(pts + [pts[0]], fill=g, width=int(9 * k), joint='curve')
    for i in range(6):                                       # notches on the nut
        a = rot + i * math.pi / 3 + math.pi / 6
        x, y = c + math.cos(a) * hexr * 0.86, c + math.sin(a) * hexr * 0.86
        d.ellipse([x - 4 * k, y - 4 * k, x + 4 * k, y + 4 * k], fill=g)
    arc(d, c, c, rr * 0.17, 0, 360, 7 * k, g)
    d.ellipse([c - 9 * k, c - 9 * k, c + 9 * k, c + 9 * k], fill=g)

    # side brackets: faint, blaze on each pulse
    ba = int(70 + 185 * flash)
    bw = (10 + 10 * flash) * k
    col = (BLUE_HI[0], BLUE_HI[1], BLUE_HI[2], ba)
    arc(d, c, c, rr * 1.22, -38, 38, bw, col)
    arc(d, c, c, rr * 1.22, 142, 218, bw, col)
    arc(d, c, c, rr * 1.30, -22, 22, 4 * k, col)
    arc(d, c, c, rr * 1.30, 158, 202, 4 * k, col)

    img = img.resize((size, size), Image.LANCZOS)
    return img


def shockwave(t):
    if t < 1.2: return None
    ph = (t - 1.2) % PULSE
    if ph > 0.9: return None
    return R * (0.5 + ph * 1.4), 1 - ph / 0.9


def compose(t, glitch=True):
    flash = pulse_amount(t)
    frame = Image.new('RGB', (W, H), (0, 0, 0))

    # reactor + glow
    rx = reactor(t, flash)
    glow = rx.resize((rx.width // 4, rx.height // 4), Image.BILINEAR).filter(ImageFilter.GaussianBlur(10))
    glow = glow.resize(rx.size, Image.BILINEAR)
    gl = np.asarray(glow).astype(np.float32)
    rgb = gl[..., :3] * (gl[..., 3:4] / 255.0) * (0.9 + 1.6 * flash)
    ox, oy = CX - rx.width // 2, CY - rx.height // 2
    base = np.zeros((H, W, 3), np.float32)
    base[oy:oy + rx.height, ox:ox + rx.width] += rgb
    sw = shockwave(t)
    if sw:
        r, a = sw
        sh = Image.new('L', (W, H), 0)
        ImageDraw.Draw(sh).ellipse([CX - r, CY - r, CX + r, CY + r], outline=int(150 * a), width=3)
        sh = np.asarray(sh.filter(ImageFilter.GaussianBlur(2))).astype(np.float32) / 255
        base += sh[..., None] * np.array(BLUE_HI, np.float32)
    frame = Image.fromarray(np.clip(base, 0, 255).astype(np.uint8))
    frame.paste(rx, (ox, oy), rx)

    # wordmark: "starport" green + "tv" grey, like the reference logo's two-tone style
    d = ImageDraw.Draw(frame)
    fw = font(FONT_WORD, 128)
    a_txt, b_txt = 'starport', 'tv'
    wa = d.textlength(a_txt, font=fw); wb = d.textlength(b_txt, font=fw)
    gap = 6
    x = CX - (wa + gap + wb) / 2
    y = 790
    word = Image.new('RGBA', (W, 220), (0, 0, 0, 0))
    wd = ImageDraw.Draw(word)
    wd.text((x, 110), a_txt, font=fw, fill=GREEN + (255,), anchor='ls')
    wd.text((x + wa + gap, 110), b_txt, font=fw, fill=GREY + (255,), anchor='ls')
    wy = y - 110
    frame.paste(word, (0, wy), word)

    # HUD lines
    fm = font(FONT_MONO, 26)
    d.text((CX, y + 88), 'MORTAL-1  //  SYSTEM BOOT', font=fm, fill=(40, 150, 170), anchor='ms')
    fs = font(FONT_MONO, 22)
    if t >= 1.0:
        idx = min(len(STATUS) - 1, int((t - 1.0) / 2.6))
        line = STATUS[idx]
        shown = line[:int(((t - 1.0) % 2.6) * 30) + 1] if idx < len(STATUS) - 1 else line
        cur = '_' if int(t * 3) % 2 == 0 else ' '
        d.text((CX, y + 128), '> ' + shown + cur, font=fs, fill=(80, 200, 120), anchor='ms')

    arr = np.asarray(frame).astype(np.int16)
    if glitch:
        arr = apply_glitch(arr, t, word_box=(wy, wy + 220))
    # scanlines
    arr[::3] = (arr[::3] * 0.86).astype(np.int16)
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8))


def burst_at(t):
    for s, ln, k in BURSTS:
        if s <= t < s + ln:
            return k * (1 - 0.5 * (t - s) / ln)
    return 0.0


def apply_glitch(arr, t, word_box):
    if t < 0.5: return arr                # frame 0 must equal the bootloader logo
    k = burst_at(t)
    rnd = random.Random(int(t * FPS) * 7919)
    if k <= 0:
        # rare single-frame twitch of the wordmark
        if rnd.random() < 0.02:
            y0, y1 = word_box
            arr[y0:y1] = np.roll(arr[y0:y1], rnd.randint(-8, 8), axis=1)
        return arr
    out = arr.copy()
    # chromatic split
    sh = int(4 + 14 * k * rnd.random())
    out[..., 0] = np.roll(arr[..., 0], -sh, axis=1)
    out[..., 2] = np.roll(arr[..., 2], sh, axis=1)
    # displaced horizontal bands
    for _ in range(int(4 + 10 * k)):
        y0 = rnd.randint(0, H - 10)
        hgt = rnd.randint(4, int(20 + 70 * k))
        dx = int(rnd.uniform(-1, 1) * 90 * k)
        out[y0:y0 + hgt] = np.roll(out[y0:y0 + hgt], dx, axis=1)
    # a couple of tinted blocks
    for _ in range(int(2 * k + rnd.random())):
        x0, y0 = rnd.randint(0, W - 200), rnd.randint(int(H * 0.2), int(H * 0.85))
        bw, bh = rnd.randint(60, 300), rnd.randint(4, 22)
        tint = rnd.choice([(255, 46, 85), (46, 242, 255), (120, 220, 70)])
        blk = out[y0:y0 + bh, x0:x0 + bw]
        out[y0:y0 + bh, x0:x0 + bw] = (blk * 0.4 + np.array(tint) * 0.35).astype(np.int16)
    # brief whole-frame flicker
    if rnd.random() < 0.25 * k:
        out = (out * 0.6).astype(np.int16)
    return out


if __name__ == '__main__':
    cmd = sys.argv[1]
    if cmd == 'logo':
        compose(0.0, glitch=False).save(sys.argv[2])
    elif cmd == 'still':
        compose(float(sys.argv[2])).save(sys.argv[3])
    elif cmd == 'frames':
        out = sys.argv[2]; secs = float(sys.argv[3]) if len(sys.argv) > 3 else 15
        os.makedirs(out, exist_ok=True)
        start = int(sys.argv[4]) if len(sys.argv) > 4 else 0
        end = int(sys.argv[5]) if len(sys.argv) > 5 else int(secs * FPS)
        for i in range(start, end):
            compose(i / FPS).save(os.path.join(out, f'{i:04d}.png'), compress_level=1)
