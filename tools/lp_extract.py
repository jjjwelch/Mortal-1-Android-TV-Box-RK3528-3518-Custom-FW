# Minimal Android dynamic-partition (super.img) reader. Read-only on the input.
import struct, sys, os
src, out = sys.argv[1], sys.argv[2]
f = open(src, 'rb')
f.seek(4096); g = f.read(4096)
assert g[:4] == b'gDla', 'no LP geometry'
f.seek(4096 + 2*4096); h = f.read(4096)
assert h[:4] == b'0PLA', 'no LP metadata header'
major, minor, hsize = struct.unpack_from('<HHI', h, 4)
tables_size = struct.unpack_from('<I', h, 44)[0]
def desc(o): return struct.unpack_from('<III', h, o)
parts_d, ext_d, grp_d, bd_d = desc(80), desc(92), desc(104), desc(116)
f.seek(4096 + 2*4096 + hsize); t = f.read(tables_size)
exts = [struct.unpack_from('<QIQI', t, ext_d[0] + i*ext_d[2]) for i in range(ext_d[1])]
print(f'LP metadata v{major}.{minor}')
for i in range(parts_d[1]):
    o = parts_d[0] + i*parts_d[2]
    name = t[o:o+36].split(b'\0')[0].decode()
    attrs, first, n, grp = struct.unpack_from('<IIII', t, o+36)
    total = sum(exts[first+j][0] for j in range(n))*512
    print(f'{name:24s} {total/1048576:9.1f} MiB  extents={n}')
    if total == 0 or (len(sys.argv) > 3 and name not in sys.argv[3:]): continue
    with open(os.path.join(out, name + '.img'), 'wb') as w:
        for j in range(n):
            sectors, ttype, tdata, tsrc = exts[first+j]
            if ttype != 0: w.write(b'\0'*sectors*512); continue
            f.seek(tdata*512); left = sectors*512
            while left:
                b = f.read(min(left, 8<<20)); w.write(b); left -= len(b)
