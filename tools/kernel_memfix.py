#!/usr/bin/env python3
"""Remove the fake-RAM patch from the stock Mortal T1 kernel (boot.img).

The vendor kernel (Linux 6.1.118, 32-bit ARM, LZ4-compressed zImage) prints
MemTotal and MemFree in /proc/meminfo as pages << 4 instead of pages << 2, so
both read 4x too high. On top of that, si_meminfo() adds 0x20000 pages
(512 MB) to totalram and freeram whenever the real total is 1-1.6 GB and sets a
flag that makes si_mem_available() add 512 MB too. On this 1.5 GB box that gave
8 GB in /proc/meminfo. In meminfo_proc_show the two
instructions are `lsl r2, r0, #4` (e1a02200) right before the
show_val_kb/seq_put_decimal_ull_width calls for "MemTotal:" and "MemFree:".
Every other field uses #2. This tool changes those two immediates to #2.

Steps: unpack the boot.img v2 kernel, decompress the legacy-LZ4 payload, patch
2 bytes, recompress with LZ4 HC in 8 MiB chunks into the same space, and end the
stream with a zero-length chunk (the kernel's unlz4 treats that as end of
input). The trailing size word, kernel size and everything else in boot.img stay
byte-identical.

Usage: kernel_memfix.py <stock boot.img> <output boot.img>
Requires: pip install lz4
"""
import struct, sys, hashlib
import lz4.block

STOCK_BOOT_SHA = '134d9c62868cbf6abba10cca541614c0ba0647fe7f962829cb777df3f803a736'
PATCHES = {0x3a21a0: ('0022a0e1', '0021a0e1'),   # meminfo_proc_show MemTotal: <<4 -> <<2
           0x3a21d8: ('0022a0e1', '0021a0e1'),   # meminfo_proc_show MemFree:  <<4 -> <<2
           0x2f4d8c: ('1000009a', '100000ea')}   # si_meminfo: 'bls normal' -> 'b normal'; never take the
                                                  # +512 MB fake branch (1-1.6 GB boxes), so the fake flag
                                                  # read by si_mem_available (+512 MB MemAvailable) stays 0
CHUNK = 8 << 20

def boot_id(d):
    ks, _, rs, _, ss, _, _, pg = struct.unpack_from('<8I', d, 8)
    al = lambda x: (x + pg - 1) // pg * pg
    ros, = struct.unpack_from('<I', d, 1632); ds, = struct.unpack_from('<I', d, 1648)
    ko = pg; ro = ko + al(ks); so = ro + al(rs); rdo = so + al(ss); dto = rdo + al(ros)
    h = hashlib.sha1()
    for o, sz in ((ko, ks), (ro, rs), (so, ss), (rdo, ros), (dto, ds)):
        h.update(d[o:o+sz]); h.update(struct.pack('<I', sz))
    return h.digest()

def main(src, dst):
    b = bytearray(open(src, 'rb').read())
    if hashlib.sha256(b).hexdigest() != STOCK_BOOT_SHA:
        print('warning: not the known stock boot.img; offsets are checked anyway')
    assert b[:8] == b'ANDROID!'
    ks, = struct.unpack_from('<I', b, 8); pg, = struct.unpack_from('<I', b, 36)
    k = bytearray(b[pg:pg+ks])
    S = k.find(b'\x02\x21\x4c\x18')                 # legacy LZ4 magic
    p, im = S + 4, b''
    while True:
        n, = struct.unpack_from('<I', k, p)
        if n == 0 or p + 4 + n > len(k): break
        try: d = lz4.block.decompress(bytes(k[p+4:p+4+n]), uncompressed_size=CHUNK)
        except Exception: break
        im += d; p += 4 + n
    E = p
    assert struct.unpack_from('<I', k, E)[0] == len(im), 'size word mismatch'
    im = bytearray(im)
    for off, (old, new) in PATCHES.items():
        assert im[off:off+4].hex() == old, f'unexpected bytes at {off:#x}'
        im[off:off+4] = bytes.fromhex(new)
    stream = b'\x02\x21\x4c\x18'
    for i in range(0, len(im), CHUNK):
        c = lz4.block.compress(bytes(im[i:i+CHUNK]), mode='high_compression', compression=12, store_size=False)
        stream += struct.pack('<I', len(c)) + c
    assert len(stream) + 4 <= E - S, 'recompressed kernel does not fit'
    k[S:E] = stream + b'\0' * (E - S - len(stream))
    b[pg:pg+ks] = k
    # The header 'id' is a SHA-1 over kernel, ramdisk, second, recovery_dtbo and
    # dtb (each followed by its 32-bit size). Rockchip U-Boot checks it and refuses
    # to boot on a mismatch (the box just sits on the logo), so it must be updated.
    assert boot_id(STOCK := open(src, 'rb').read()) == STOCK[576:596], 'id algorithm mismatch'
    b[576:608] = boot_id(b) + b'\0' * 12
    open(dst, 'wb').write(b)
    print(dst, hashlib.sha256(b).hexdigest())

if __name__ == '__main__':
    main(*sys.argv[1:3])
