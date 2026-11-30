#!/usr/bin/env python3
"""Make a block patch (M1PATCH v1) from a stock image to a modified image of the same size.
Only changed 4 KiB blocks are stored (LZMA-compressed), so a patch never carries the
unchanged stock content. Applied by kit/build_firmware.py. Pure Python standard library.

usage: make_patch.py <stock.img> <modified.img> <out.m1patch>
"""
import hashlib, json, lzma, struct, sys

BS = 4096
MAGIC = b'M1PATCH1'

def sha256(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        for chunk in iter(lambda: f.read(8 << 20), b''):
            h.update(chunk)
    return h.hexdigest()

def main(src, dst, out):
    runs, data = [], lzma.LZMACompressor(preset=6)
    payload = []
    with open(src, 'rb') as a, open(dst, 'rb') as b:
        a.seek(0, 2); b.seek(0, 2)
        assert a.tell() == b.tell(), 'images must be the same size'
        size = a.tell(); a.seek(0); b.seek(0)
        blk, start = 0, None
        while True:
            x = a.read(BS * 2048); y = b.read(BS * 2048)
            if not y: break
            if x == y:                      # fast path: whole 8 MiB chunk unchanged
                if start is not None:
                    runs.append([start, blk - start]); start = None
                blk += len(y) // BS
                continue
            for i in range(0, len(y), BS):
                if x[i:i+BS] != y[i:i+BS]:
                    if start is None: start = blk
                    payload.append(data.compress(y[i:i+BS]))
                elif start is not None:
                    runs.append([start, blk - start]); start = None
                blk += 1
        if start is not None: runs.append([start, blk - start])
    payload.append(data.flush())
    header = json.dumps({'block_size': BS, 'size': size, 'source_sha256': sha256(src),
                         'target_sha256': sha256(dst), 'runs': runs}).encode()
    with open(out, 'wb') as o:
        o.write(MAGIC + struct.pack('<I', len(header)) + header)
        for p in payload: o.write(p)
    changed = sum(r[1] for r in runs)
    print(f'{out}: {len(runs)} runs, {changed} blocks ({changed*BS/1048576:.1f} MiB) changed')

if __name__ == '__main__':
    main(*sys.argv[1:4])
