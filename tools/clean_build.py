#!/usr/bin/env python3
"""Build a cleaned/customized super.img for the Mortal T1 (RK3528/RK3518) Google_TV box.
Removes the daemon12138 proxy/botnet service, the first-boot preinstaller,
vendor app stores/updaters and disguised system apps. Partition sizes are
unchanged, so each modified partition is written back over its own extent.
Usage: clean_build.py <stock super.img> <workdir> <output super_clean.img>"""
import os, shutil, struct, subprocess, sys, hashlib

REMOVE = {
  'system': [
    '/system/bin/daemon12138', '/system/etc/init/vendor.daemon12138.rc',  # proxyware/botnet daemon (root)
    '/system/bin/preinstall.sh', '/system/preinstall',                    # first-boot APK dropper + verifier killer
    '/system/app/AppStore', '/system/app/AppStor-LG',                     # hidden system-UID app stores
    '/system/app/ota', '/system/priv-app/ChihiUpdate', '/system/app/RKUpdateService',  # vendor OTA updaters
    '/system/app/NFXAccessibility', '/system/priv-app/Netflix_shortcut', '/system/app/bt',  # disguised apps
    '/system/app/ft', '/system/app/ftest', '/system/priv-app/StressTest', '/system/app/SkyRocketFly',  # factory test apps
    '/system/priv-app/TVLauncherXPrebuilt', '/system/priv-app/LeanbackLauncher',  # unused launchers (Android TV Home is the default)
  ],
  'vendor': ['/etc/init/init.box.rc'],                                     # starts preinstall.sh
}

def dfs(img, cmd, write=False):
    a = ['debugfs'] + (['-w'] if write else []) + ['-R', cmd, img]
    return subprocess.run(a, capture_output=True, text=True).stdout

def is_dir(img, p):
    return 'Type: directory' in dfs(img, f'stat {p}')

def exists(img, p):
    return 'Inode:' in dfs(img, f'stat {p}')

def rm_tree(img, p):
    if is_dir(img, p):
        for line in dfs(img, f'ls -p {p}').splitlines():
            parts = line.strip('/').split('/')
            if len(parts) < 5 or parts[4] in ('.', '..', ''): continue
            rm_tree(img, f'{p}/{parts[4]}')
        dfs(img, f'rmdir {p}', True)
    else:
        dfs(img, f'rm {p}', True)

def lp_parts(f):
    f.seek(4096*3); h = f.read(4096)
    assert h[:4] == b'0PLA'
    hsize = struct.unpack_from('<I', h, 8)[0]; tsize = struct.unpack_from('<I', h, 44)[0]
    pd = struct.unpack_from('<III', h, 80); ed = struct.unpack_from('<III', h, 92)
    f.seek(4096*3 + hsize); t = f.read(tsize)
    ex = [struct.unpack_from('<QIQI', t, ed[0]+i*ed[2]) for i in range(ed[1])]
    out = {}
    for i in range(pd[1]):
        o = pd[0]+i*pd[2]; name = t[o:o+36].split(b'\0')[0].decode()
        first, n = struct.unpack_from('<II', t, o+40)
        out[name] = [ex[first+j] for j in range(n)]
    return out

def main(src, work, dst):
    os.makedirs(work, exist_ok=True)
    log = []
    with open(src, 'rb') as f:
        parts = lp_parts(f)
        for name in REMOVE:
            (sectors, ttype, start, _), = parts[name]
            img = os.path.join(work, name + '.img')
            f.seek(start*512)
            with open(img, 'wb') as w:
                left = sectors*512
                while left:
                    b = f.read(min(left, 8 << 20)); w.write(b); left -= len(b)
            for p in REMOVE[name]:
                if exists(img, p):
                    rm_tree(img, p)
                    log.append(f'{name}: removed {p}' if not exists(img, p) else f'{name}: FAILED {p}')
                else:
                    log.append(f'{name}: not present {p}')
            fsck = subprocess.run(['e2fsck', '-fn', img], capture_output=True, text=True)
            log.append(f'{name}: e2fsck exit {fsck.returncode}')
    shutil.copyfile(src, dst)
    with open(dst, 'r+b') as o:
        for name in REMOVE:
            (sectors, ttype, start, _), = parts[name]
            data = open(os.path.join(work, name + '.img'), 'rb').read()
            assert len(data) == sectors*512
            o.seek(start*512); o.write(data)
    h = hashlib.sha256(open(dst, 'rb').read()).hexdigest()
    log.append(f'super_clean.img sha256 {h}')
    print('\n'.join(log))

if __name__ == '__main__':
    main(*sys.argv[1:4])
