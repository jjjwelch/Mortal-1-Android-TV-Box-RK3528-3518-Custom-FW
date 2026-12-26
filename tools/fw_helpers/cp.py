# Plain chunked copy (shutil/sendfile gives bad copies on this shared folder). Prints the sha256.
import sys,hashlib
src,dst=sys.argv[1:3]; h=hashlib.sha256()
with open(src,'rb') as a, open(dst,'wb') as b:
    while True:
        x=a.read(8<<20)
        if not x: break
        b.write(x); h.update(x)
print('copied',h.hexdigest())
