# Applies an M1PATCH1 kit patch in place.
import sys,json,lzma,struct
dst,patch=sys.argv[1:3]
p=open(patch,'rb'); p.read(8)
h=json.loads(p.read(struct.unpack('<I',p.read(4))[0])); d=lzma.decompress(p.read())
pos=0
with open(dst,'r+b') as o:
    for s,c in h['runs']:
        o.seek(s*4096); o.write(d[pos:pos+c*4096]); pos+=c*4096
print('patched, target', h['target_sha256'])
