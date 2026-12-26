# sha256 of (source + kit patch) without writing anything.
import sys,json,lzma,struct,hashlib
src,patch=sys.argv[1:3]
p=open(patch,'rb'); p.read(8)
h=json.loads(p.read(struct.unpack('<I',p.read(4))[0])); d=lzma.decompress(p.read())
rep={}; pos=0
for s,c in h['runs']:
    for i in range(c): rep[s+i]=d[pos:pos+4096]; pos+=4096
f=open(src,'rb'); H=hashlib.sha256(); blk=0
while True:
    b=f.read(4096*2048)
    if not b: break
    n=len(b)//4096
    if any(blk+i in rep for i in range(n)):
        b=b''.join(rep.get(blk+i, b[i*4096:(i+1)*4096]) for i in range(n))
    H.update(b); blk+=n
print(H.hexdigest(), 'expected', h['target_sha256'])
