#!/usr/bin/env python3
"""Replace the bootloader logos (logo.bmp, logo_kernel.bmp) inside boot.img.

On this box U-Boot shows logo.bmp and the kernel keeps logo_kernel.bmp on screen
until Android's boot video starts. Both live in the Rockchip resource image
(RSCE) stored as the boot.img v2 'second' section. The table has no checksums;
each logo is a 1920x1080 24-bit top-down BMP of fixed size, so the new pixels are
written over the old ones in place and every offset stays the same. The boot.img
header id (SHA-1, checked by U-Boot) is then recomputed.

Usage: bootlogo.py <boot.img in> <logo.png 1920x1080> <boot.img out>
"""
import hashlib, os, struct, sys
from PIL import Image


def boot_id(d):
    """boot.img v2 header id: SHA-1 over each section followed by its 32-bit size (same as kernel_memfix.py)."""
    ks, _, rs, _, ss, _, _, pg = struct.unpack_from('<8I', d, 8)
    al = lambda x: (x + pg - 1) // pg * pg
    ros, = struct.unpack_from('<I', d, 1632); ds, = struct.unpack_from('<I', d, 1648)
    ko = pg; ro = ko + al(ks); so = ro + al(rs); rdo = so + al(ss); dto = rdo + al(ros)
    h = hashlib.sha1()
    for o, sz in ((ko, ks), (ro, rs), (so, ss), (rdo, ros), (dto, ds)):
        h.update(d[o:o+sz]); h.update(struct.pack('<I', sz))
    return h.digest()

LOGOS = (b'logo.bmp', b'logo_kernel.bmp')


def main(src, png, dst):
    b = bytearray(open(src, 'rb').read())
    assert b[:8] == b'ANDROID!'
    assert boot_id(b) == bytes(b[576:596]), 'input boot.img header id does not match its contents'
    ks, _, rs, _, ss, _, _, pg = struct.unpack_from('<8I', b, 8)
    al = lambda x: (x + pg - 1) // pg * pg
    so = pg + al(ks) + al(rs)
    assert b[so:so + 4] == b'RSCE', 'second section is not a resource image'
    tbl = b[so + 8] * 512

    im = Image.open(png).convert('RGB')
    assert im.size == (1920, 1080), 'logo must be 1920x1080'
    bgr = im.tobytes('raw', 'BGR')                       # top-down rows, 5760 bytes each (no padding)

    done = []
    i = 0
    while True:
        e = so + tbl + i * 512
        if b[e:e + 4] != b'ENTR': break
        name = bytes(b[e + 4:e + 260]).split(b'\0')[0]
        off, size = struct.unpack_from('<II', b, e + 260)
        if name in LOGOS:
            p = so + off * 512
            sig, fsize, _, _, data_off, hsz, w, h, planes, bpp, comp = struct.unpack_from('<2sIHHIIiiHHI', b, p)
            assert (sig, w, h, bpp, comp) == (b'BM', 1920, -1080, 24, 0), f'{name}: unexpected BMP format'
            assert data_off + len(bgr) == size == fsize, f'{name}: size mismatch'
            b[p + data_off:p + data_off + len(bgr)] = bgr
            done.append(name.decode())
        i += 1
    assert sorted(done) == sorted(x.decode() for x in LOGOS), f'logos found: {done}'
    b[576:608] = boot_id(b) + b'\0' * 12
    open(dst, 'wb').write(b)
    print(dst, 'replaced', ', '.join(done), 'sha256', hashlib.sha256(b).hexdigest())


if __name__ == '__main__':
    main(*sys.argv[1:4])
