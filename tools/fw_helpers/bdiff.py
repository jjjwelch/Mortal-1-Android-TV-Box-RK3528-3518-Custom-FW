# 4 KiB block diff old->new: outdir/super_blocks.bin + super_runs.txt ("start count offset" in blocks).
import sys,hashlib
a,b,outdir=sys.argv[1:4]
BS=4096; runs=[]; blob=open(outdir+'/super_blocks.bin','wb'); k=0
ha=hashlib.sha256(); hb=hashlib.sha256()
with open(a,'rb') as x, open(b,'rb') as y:
    blk=0; start=None
    while True:
        p=x.read(BS*2048); q=y.read(BS*2048)
        if not q: break
        ha.update(p); hb.update(q)
        if p==q:
            if start is not None: runs.append((start,blk-start,k0)); start=None
            blk+=len(q)//BS; continue
        for i in range(0,len(q),BS):
            if p[i:i+BS]!=q[i:i+BS]:
                if start is None: start=blk; k0=k
                blob.write(q[i:i+BS]); k+=1
            elif start is not None:
                runs.append((start,blk-start,k0)); start=None
            blk+=1
    if start is not None: runs.append((start,blk-start,k0))
blob.close()
open(outdir+'/super_runs.txt','w').write(''.join(f'{s} {n} {o}\n' for s,n,o in runs))
print('old',ha.hexdigest()); print('new',hb.hexdigest()); print('blocks',k,'runs',len(runs))
