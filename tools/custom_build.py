#!/usr/bin/env python3
"""Build the custom super.img for the Mortal T1 (RK3528/RK3518) Google_TV box.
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
    '/system/app/ExactCalculator', '/system/app/Camera2',                 # Calculator, Camera (the box has no camera)
    '/system/priv-app/MediaCenter', '/system/priv-app/DLNA',              # Rockchip "Media Center" and "Home Media Center" (DLNA)
    '/system/app/switch', '/system/app/WifiDisplay',                      # vendor "Dynamic UI" launcher switcher, Rockchip Wi-Fi Display
    '/system/priv-app/TVLauncher',                                        # Android TV Home: replaced by the Mortal-1 launcher (added below)
    '/system/app/setkey',                                                 # vendor "Apps" drawer (com.liajt.setkey), starts itself at boot
    '/system/priv-app/Backdrop',                                          # Google "Ambient Mode" screensaver: the launcher has its own
  ],
  'vendor': ['/etc/init/init.box.rc'],                                     # starts preinstall.sh
  'product': ['/media/audio/ringtones'],                                   # 5.9 MB of phone ringtones (makes room for the boot video)
}

HERE = os.path.dirname(os.path.abspath(__file__))
BOOT_VIDEO = os.environ.get('MORTAL1_BOOT_VIDEO', os.path.join(HERE, '..', 'bootanim', 'bootanimation.ts'))
SETTINGS_THEME_APK = os.environ.get('MORTAL1_SETTINGS_THEME_APK', os.path.join(HERE, '..', 'firmware', 'apps', 'Mortal1-SettingsTheme.apk'))
# Overlay states for /product/overlay. Once a partition has a config.xml, Android stops auto-enabling the
# static ("always on") overlays in it, so every overlay there must be listed. Later entries win conflicts.
OVERLAY_CONFIG = '''<?xml version="1.0" encoding="utf-8"?>
<config>
    <overlay package="com.opengapps.atvoverlay" enabled="true" mutable="false" />
    <overlay package="com.android.tv.overlay.lowram" enabled="true" mutable="false" />
    <overlay package="dev.mortal1.systemoverlay" enabled="true" mutable="false" />
    <overlay package="dev.mortal1.settingsoverlay" enabled="true" mutable="true" />
</config>
'''
# Font names TV Settings asks for but this box doesn't have (Google Sans): give them the launcher's light
# Roboto (the system's variable Roboto at weight 300; medium -> 400). Paths are relative to /product/fonts/.
FONTS_CUSTOMIZATION = '''<?xml version="1.0" encoding="utf-8"?>
<!-- Mortal-1: map Google Sans family names to light Roboto, to match the launcher. -->
<fonts-modification version="1">
''' + ''.join(f'''    <family customizationType="new-named-family" name="{name}">
        <font weight="400" style="normal">../../system/fonts/Roboto-Regular.ttf
            <axis tag="ital" stylevalue="0" />
            <axis tag="wdth" stylevalue="100" />
            <axis tag="wght" stylevalue="{w}" />
        </font>
    </family>
''' for name, w in (('google-sans', 300), ('google-sans-text', 300),
                    ('google-sans-medium', 400), ('google-sans-text-medium', 400))) + '''</fonts-modification>
'''
SYSTEM_TWEAKS_APK = os.environ.get('MORTAL1_SYSTEM_TWEAKS_APK', os.path.join(HERE, '..', 'firmware', 'apps', 'Mortal1-SystemTweaks.apk'))
LAUNCHER_APK = os.environ.get('MORTAL1_LAUNCHER_APK', os.path.join(HERE, '..', 'firmware', 'apps', 'Mortal1-Launcher.apk'))

# Folders created in the image: partition -> [(path, selinux label)]
ADD_DIRS = {
  'system': [('/system/app/Mortal1Launcher', 'u:object_r:system_file:s0')],
  'product': [('/overlay/config', 'u:object_r:system_file:s0'),
              ('/fonts', 'u:object_r:system_file:s0')],             # base dir for fonts_customization paths
}

# Sleep: this vendor's Android ignores every key but Power while asleep (PhoneWindowManager clears
# the wake flag in "box" mode) and reboots on the second Power press. So Android never sleeps;
# sleepd.sh switches HDMI off after an idle hour (or on Power) and any key switches it back on.
# See tools/sleep/README.md.
SLEEP_SH = os.path.join(HERE, 'sleep', 'sleepd.sh')
SLEEP_SH = os.environ.get('MORTAL1_SLEEPD', SLEEP_SH)
SLEEP_RC = '''# Mortal-1 sleep service: HDMI off after an idle hour, any key wakes (see /system/etc/mortal1_sleepd.sh)
service mortal1_sleepd /system/bin/sh /system/etc/mortal1_sleepd.sh
    user root
    group root
    seclabel u:r:su:s0
    disabled

on property:sys.boot_completed=1
    start mortal1_sleepd
'''

# IR remote mapping (v1.15): m1irmapd lets the built-in IR receiver work with any NEC-style remote,
# mapped in Settings > IR remote (the launcher). Source: tools/irmap/m1irmapd.c (static ARM build).
IRMAPD_BIN = os.environ.get('MORTAL1_IRMAPD', os.path.join(HERE, '..', 'firmware', 'bin', 'm1irmapd'))
IRMAP_RC = '''# Mortal-1 IR remote mapping helper (see tools/irmap/m1irmapd.c)
service mortal1_irmapd /system/bin/m1irmapd
    user root
    group root input
    seclabel u:r:su:s0
    disabled

on property:sys.boot_completed=1
    start mortal1_irmapd
'''

# Files added to the image: partition -> [(path, content (str or bytes, or a callable returning one), selinux label[, mode])]
ADD = {
  # the Mortal-1 launcher becomes the built-in (and only) home screen; later builds update it like any app
  'system': [('/system/app/Mortal1Launcher/Mortal1Launcher.apk', lambda: open(LAUNCHER_APK, 'rb').read(),
              'u:object_r:system_file:s0'),
             # sleep service: see SLEEP_RC
             ('/system/etc/init/mortal1_sleep.rc', SLEEP_RC, 'u:object_r:system_file:s0'),
             ('/system/etc/mortal1_sleepd.sh', lambda: open(SLEEP_SH, 'rb').read(), 'u:object_r:system_file:s0'),
             # IR remote mapping helper: see IRMAP_RC
             ('/system/bin/m1irmapd', lambda: open(IRMAPD_BIN, 'rb').read(), 'u:object_r:system_file:s0', '0755'),
             ('/system/etc/init/mortal1_irmap.rc', IRMAP_RC, 'u:object_r:system_file:s0')],
  # Mortal-1 boot video (see bootanim/), replacing the Google TV one
  'product': [('/media/bootanimation.ts', lambda: open(BOOT_VIDEO, 'rb').read(), 'u:object_r:system_file:s0'),
              # Settings theme: a resource overlay for TV Settings (only allowed when preinstalled)
              ('/overlay/Mortal1SettingsTheme.apk', lambda: open(SETTINGS_THEME_APK, 'rb').read(), 'u:object_r:system_file:s0'),
              ('/overlay/config/config.xml', OVERLAY_CONFIG, 'u:object_r:system_file:s0'),
              # framework overlay: fixed max volume, no volume UI (static, so always on)
              ('/overlay/Mortal1SystemTweaks.apk', lambda: open(SYSTEM_TWEAKS_APK, 'rb').read(), 'u:object_r:system_file:s0'),
              ('/etc/fonts_customization.xml', FONTS_CUSTOMIZATION, 'u:object_r:system_file:s0')],
}

# In-place text edits: partition -> [(path, old text, new text)]. Mode, owner and
# SELinux label of the original file are kept.
EDIT = {
  'vendor': [
    # Rockchip's boot-completed script switches the CPU back to 'interactive';
    # keep it at full speed (1.416 GHz) instead.
    ('/bin/rk_scan_dvfs.sh',
     'echo interactive > /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor',
     'echo performance > /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor'),
    # ...and the GPU back to simple_ondemand, which keeps it at 700 MHz even at ~87% load.
    # Pin it at its top stock OPP (800 MHz, stock voltage). See docs/CLOCKS.md.
    ('/bin/rk_scan_dvfs.sh',
     'echo simple_ondemand > /sys/class/devfreq/ff700000.gpu/governor',
     'echo performance > /sys/class/devfreq/ff700000.gpu/governor'),
  ],
}


def edit_file(img, path, old, new, work):
    st = dfs(img, f'stat {path}')
    import re
    mode = re.search(r'Mode:\s+(\d+)', st).group(1); uid = re.search(r'User:\s+(\d+)', st).group(1)
    gid = re.search(r'Group:\s+(\d+)', st).group(1)
    label = re.search(r'security.selinux \(\d+\) = "([^"\\]+)', st).group(1)
    content = dfs(img, f'cat {path}')
    if old is None:                              # whole-file transform
        changed = new(content)
        if changed == content: return False
        return add_file(img, path, changed, label, work, mode, uid, gid)
    if old not in content: return False
    return add_file(img, path, content.replace(old, new), label, work, mode, uid, gid)

def add_dir(img, path, label, work):
    lab = os.path.join(work, 'label.tmp')
    open(lab, 'wb').write(label.encode() + b'\0')
    if not exists(img, path): dfs(img, f'mkdir {path}', True)
    for field, val in (('mode', '040755'), ('uid', '0'), ('gid', '0')):
        dfs(img, f'set_inode_field {path} {field} {val}', True)
    dfs(img, f'ea_set -f {lab} {path} security.selinux', True)
    return is_dir(img, path) and label in dfs(img, f'ea_list {path}')

def add_file(img, path, content, label, work, mode='0644', uid='0', gid='0'):
    tmp = os.path.join(work, 'add.tmp'); lab = os.path.join(work, 'label.tmp')
    if callable(content): content = content()
    open(tmp, 'wb').write(content if isinstance(content, bytes) else content.encode()); open(lab, 'wb').write(label.encode() + b'\0')
    if exists(img, path): dfs(img, f'rm {path}', True)
    dfs(img, f'write {tmp} {path}', True)
    for field, val in (('mode', '0100' + mode[-3:]), ('uid', uid), ('gid', gid)):
        dfs(img, f'set_inode_field {path} {field} {val}', True)
    dfs(img, f'ea_set -f {lab} {path} security.selinux', True)
    dump = os.path.join(work, 'check.tmp')
    dfs(img, f'dump {path} {dump}')
    ok = open(dump, 'rb').read() == open(tmp, 'rb').read() and label in dfs(img, f'ea_list {path}')
    return ok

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
        only = os.environ.get('M1_PARTS')         # e.g. "system": build only these partitions this run
        for name in sorted(set(REMOVE) | set(ADD) | set(EDIT) | set(ADD_DIRS)):
            if only and name not in only.split(','): continue
            (sectors, ttype, start, _), = parts[name]
            img = os.path.join(work, name + '.img')
            f.seek(start*512)
            with open(img, 'wb') as w:
                left = sectors*512
                while left:
                    b = f.read(min(left, 8 << 20)); w.write(b); left -= len(b)
            for p in REMOVE.get(name, []):
                if exists(img, p):
                    rm_tree(img, p)
                    log.append(f'{name}: removed {p}' if not exists(img, p) else f'{name}: FAILED {p}')
                else:
                    log.append(f'{name}: not present {p}')
            for path, old, new in EDIT.get(name, []):
                log.append(f'{name}: edited {path}' if edit_file(img, path, old, new, work) else f'{name}: FAILED to edit {path}')
            for path, label in ADD_DIRS.get(name, []):
                log.append(f'{name}: added dir {path}' if add_dir(img, path, label, work) else f'{name}: FAILED to add dir {path}')
            for path, content, label, *mode in ADD.get(name, []):
                ok = add_file(img, path, content, label, work, *mode)
                log.append(f'{name}: added {path}' if ok else f'{name}: FAILED to add {path}')
            fsck = subprocess.run(['e2fsck', '-fn', img], capture_output=True, text=True)
            log.append(f'{name}: e2fsck exit {fsck.returncode}')
    if os.environ.get('M1_NO_ASSEMBLE'):         # stop here; assemble later (lets slow PCs split the work)
        open(os.path.join(work, 'build_log.txt'), 'a').write('\n'.join(log) + '\n')
        print('\n'.join(log)); return
    shutil.copyfile(src, dst)
    with open(dst, 'r+b') as o:
        for name in sorted(set(REMOVE) | set(ADD) | set(EDIT) | set(ADD_DIRS)):
            (sectors, ttype, start, _), = parts[name]
            data = open(os.path.join(work, name + '.img'), 'rb').read()
            assert len(data) == sectors*512
            o.seek(start*512); o.write(data)
    h = hashlib.sha256(open(dst, 'rb').read()).hexdigest()
    log.append(f'{os.path.basename(dst)} sha256 {h}')
    print('\n'.join(log))

if __name__ == '__main__':
    main(*sys.argv[1:4])
