#!/usr/bin/env python3
"""Mortal-1 Custom Firmware builder (build-it-yourself kit).

Takes the backup of YOUR OWN box (made by 1_backup_box.bat) and builds the custom firmware
folder from it. The kit only contains our changes (small block patches, the memory loader and
the partition table), never Google's or the box maker's software.

usage: build_firmware.py <stock_backup folder> <output folder>
Needs only Python 3 (standard library).
"""
import hashlib, json, lzma, os, shutil, struct, sys

KIT = os.path.dirname(os.path.abspath(__file__))

# Stock images this kit was made from (Mortal T1, XR8223518K-V1.0, vendor build 2026-05-28).
STOCK = {
    'boot.img':  '134d9c62868cbf6abba10cca541614c0ba0647fe7f962829cb777df3f803a736',
    'super.img': 'af2667ce2520f25d20cf06e65757dc2345c98d97f20a01259ca364c60d2998ba',
}
# Results after patching (what was tested on a real box).
RESULT = {
    'boot.img':  'dfaf70b62bf000d4094c82d1e7d1ae53dd5af222d0d331e753cc14493437b8a6',
    'super.img': 'ce3d049942590a774681790fb6f506160ffb1b4a0f9746c11572ddf79685c6e9',
}
# The original memory-setup block (sector 64, 628 sectors) the fast loader was built from.
STOCK_IDB = 'fb86da10d8fbee8729fe774b14d35f0cebd7625039364ff75bc1900cbaaa8d21'
COPY = ['uboot.img', 'misc.img', 'dtbo.img', 'vbmeta.img', 'recovery.img']
ROWS = [('0x00000000', 'Loader', 'MiniLoaderAll.bin'), ('0x00000000', 'Parameter', 'parameter.txt'),
        ('0x00004000', 'uboot', 'uboot.img'), ('0x00008000', 'misc', 'misc.img'),
        ('0x0000A000', 'dtbo', 'dtbo.img'), ('0x0000C000', 'vbmeta', 'vbmeta.img'),
        ('0x0000C800', 'boot', 'boot.img'), ('0x0002C800', 'recovery', 'recovery.img'),
        ('0x001FD000', 'super', 'super.img')]

def sha256(path, limit=None):
    h = hashlib.sha256(); left = limit
    with open(path, 'rb') as f:
        while True:
            n = 8 << 20 if left is None else min(8 << 20, left)
            if n == 0: break
            b = f.read(n)
            if not b: break
            h.update(b)
            if left is not None: left -= len(b)
    return h.hexdigest()

def say(msg): print(msg, flush=True)

def apply_patch(src, patch, dst):
    with open(patch, 'rb') as p:
        assert p.read(8) == b'M1PATCH1', 'not a Mortal-1 patch'
        hdr = json.loads(p.read(struct.unpack('<I', p.read(4))[0]))
        data = lzma.decompress(p.read())
    shutil.copyfile(src, dst)
    bs, pos = hdr['block_size'], 0
    with open(dst, 'r+b') as o:
        for start, count in hdr['runs']:
            o.seek(start * bs); o.write(data[pos:pos + count * bs]); pos += count * bs
    return hdr

def main(backup, out):
    say('== Mortal-1 Custom Firmware builder ==')
    missing = [f for f in list(STOCK) + COPY + ['first_8MB_loader.img'] if not os.path.exists(os.path.join(backup, f))]
    if missing:
        sys.exit(f'ERROR: these files are missing from {backup}: {", ".join(missing)}\nRun 1_backup_box.bat first.')

    say('Checking your backup matches the stock firmware this kit was made for...')
    for name, want in STOCK.items():
        got = sha256(os.path.join(backup, name))
        if got != want:
            sys.exit(f'ERROR: your {name} is different from the stock version this kit knows.\n'
                     f'  yours: {got}\n  kit:   {want}\n'
                     'Your box probably has a different software version. Nothing was built - '
                     'please open an issue on GitHub with these two lines.')
        say(f'  {name}: OK (matches stock)')

    os.makedirs(os.path.join(out, 'Image'), exist_ok=True)
    img = os.path.join(out, 'Image')

    for name in STOCK:
        say(f'Patching {name}...')
        apply_patch(os.path.join(backup, name), os.path.join(KIT, 'patches', name.replace('.img', '.m1patch')),
                    os.path.join(img, name))
        got = sha256(os.path.join(img, name))
        if got != RESULT[name]:
            sys.exit(f'ERROR: patched {name} does not match the tested result ({got}). Nothing usable was built.')
        say(f'  {name}: OK (identical to the tested firmware)')

    for name in COPY:
        shutil.copyfile(os.path.join(backup, name), os.path.join(img, name))
    shutil.copyfile(os.path.join(KIT, 'files', 'parameter.txt'), os.path.join(img, 'parameter.txt'))

    with open(os.path.join(backup, 'first_8MB_loader.img'), 'rb') as f:
        f.seek(64 * 512); idb = hashlib.sha256(f.read(628 * 512)).hexdigest()
    if idb == STOCK_IDB:
        shutil.copyfile(os.path.join(KIT, 'files', 'MiniLoaderAll.bin'), os.path.join(img, 'MiniLoaderAll.bin'))
        say('Memory setup: your box has the known memory chip setup -> using the faster 928 MHz loader.')
    else:
        shutil.copyfile(os.path.join(KIT, 'files', 'MiniLoaderAll_780MHz_safe.bin'), os.path.join(img, 'MiniLoaderAll.bin'))
        say('Memory setup: your box\'s original memory setup is DIFFERENT from ours, so the faster\n'
            '  loader is not safe for it. Using the original-speed (780 MHz) loader instead.\n'
            '  If your box still won\'t start, do not flash: ask on GitHub first.')

    with open(os.path.join(out, 'FLASHING.txt'), 'w', newline='\r\n') as f:
        f.write('Mortal-1 Custom Firmware - flash with RKDevTool -> Download Image (MASKROM or LOADER mode)\n')
        f.write('Tick ONLY these rows:\n\n')
        for addr, name, file in ROWS:
            f.write(f'  {addr}  {name:<10} Image\\{file}\n')
        f.write('\nDo NOT write: security, baseparameter, backup.\nFirst start does a factory reset on purpose.\n')
    with open(os.path.join(out, 'SHA256SUMS'), 'w', newline='\n') as f:
        for name in sorted(os.listdir(img)):
            f.write(f'{sha256(os.path.join(img, name))}  Image/{name}\n')
    say(f'\nDONE. Your firmware folder is ready: {os.path.abspath(out)}\nNext: follow FLASHING.txt (or the README, Step 3).')

if __name__ == '__main__':
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
