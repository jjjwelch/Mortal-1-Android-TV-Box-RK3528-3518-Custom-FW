# Writes built partition images (product/system/vendor) into a copy of the stock super.
import sys,os,hashlib
sys.path.insert(0, os.environ['IN'])
import custom_build as cb
src,work,dst=sys.argv[1:4]
with open(src,'rb') as f: parts=cb.lp_parts(f)
with open(dst,'r+b') as o:
    for name in ('product','system','vendor'):
        (sectors,_,start,_),=parts[name]
        data=open(os.path.join(work,name+'.img'),'rb').read()
        assert len(data)==sectors*512
        o.seek(start*512); o.write(data)
        print(name, hashlib.sha256(data).hexdigest())
