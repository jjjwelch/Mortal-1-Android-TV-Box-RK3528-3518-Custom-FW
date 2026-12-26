# sha256 of (box image + in-place update blocks) without writing anything.
import sys,hashlib
src,d=sys.argv[1:3]
blob=open(d+'/super_blocks.bin','rb').read(); rep={}
for l in open(d+'/super_runs.txt'):
    s,n,k=map(int,l.split())
    for i in range(n): rep[s+i]=blob[(k+i)*4096:(k+i+1)*4096]
f=open(src,'rb'); H=hashlib.sha256(); blk=0
while True:
    b=f.read(4096*2048)
    if not b: break
    n=len(b)//4096
    if any(blk+i in rep for i in range(n)):
        b=b''.join(rep.get(blk+i, b[i*4096:(i+1)*4096]) for i in range(n))
    H.update(b); blk+=n
print(H.hexdigest())
