#!/usr/bin/env python3
import os, sys, struct, zipfile, subprocess, shutil

BASE_APK = '/Users/imac/vscode/chrome_NUGA_mobile/chrome_pi_mobile/chrome160_pie_cloned_v2.apk'
WORK = '/Users/imac/vscode/chrome_NUGA_mobile/work'
LIBS_PATCHED = os.path.join(WORK, 'libs_patched')
DEX_PATCHED = os.path.join(WORK, 'dex_patched')
ICONS_DIR = os.path.join(WORK, 'icons')
TOOLS = '/Users/imac/vscode/chrome_NUGA_mobile/tools'

OUT_UNSIGNED = os.path.join(WORK, 'chrome160_nuga_unsigned.apk')
OUT_DIR = os.path.join(WORK, 'out')

def patch_manifest(data: bytes) -> bytes:
    buf = bytearray(data)
    cur_min = struct.unpack_from('<I', buf, 0xf3bc)[0]
    assert cur_min == 28, f"Expected minSdkVersion=28 at 0xf3bc, got {cur_min}"
    struct.pack_into('<I', buf, 0xf3bc, 24)
    # Point android:icon & android:roundIcon from API 26 adaptive-icon XML to 0x7f110002 (5-density PNGs)
    assert struct.unpack_from('<I', buf, 0x11018)[0] == 0x7f09042f
    assert struct.unpack_from('<I', buf, 0x110f4)[0] == 0x7f090430
    struct.pack_into('<I', buf, 0x11018, 0x7f110002)
    struct.pack_into('<I', buf, 0x110f4, 0x7f110002)
    print("Patched AndroidManifest.xml: minSdkVersion 28 -> 24, icon/roundIcon -> 0x7f110002")
    return bytes(buf)

def write_aligned(zout: zipfile.ZipFile, name: str, raw: bytes, ctype: int, date_time=(2024, 1, 1, 0, 0, 0)):
    zi = zipfile.ZipInfo(name, date_time=date_time)
    zi.compress_type = ctype
    if ctype == zipfile.ZIP_STORED:
        align = 4096 if name.endswith('.so') else 4
        # Local file header is 30 + len(filename) + len(extra) bytes
        cur_pos = zout.fp.tell()
        hdr_base = 30 + len(name.encode('utf-8'))
        data_pos = cur_pos + hdr_base
        rem = data_pos % align
        if rem != 0:
            pad = align - rem
            zi.extra = b'\x00' * pad
    zout.writestr(zi, raw)

def build():
    os.makedirs(OUT_DIR, exist_ok=True)
    replacements = {}
    if os.path.isdir(LIBS_PATCHED):
        for fn in os.listdir(LIBS_PATCHED):
            if fn.endswith('.so'):
                replacements[f'lib/arm64-v8a/{fn}'] = (os.path.join(LIBS_PATCHED, fn), zipfile.ZIP_STORED)
    if os.path.isdir(DEX_PATCHED):
        for fn in os.listdir(DEX_PATCHED):
            if fn.endswith('.dex'):
                replacements[fn] = (os.path.join(DEX_PATCHED, fn), zipfile.ZIP_DEFLATED)
    if os.path.isdir(ICONS_DIR):
        for fn in ('QtC', 'rps', 'PQv', 'EFE', 'ima'):
            p = os.path.join(ICONS_DIR, fn)
            if os.path.isfile(p):
                replacements[f'res/{fn}'] = (p, zipfile.ZIP_STORED)

    seen = set()
    print(f"Building aligned {OUT_UNSIGNED} ...")
    with zipfile.ZipFile(BASE_APK, 'r') as zin, zipfile.ZipFile(OUT_UNSIGNED, 'w') as zout:
        for info in zin.infolist():
            name = info.filename
            if name.startswith('META-INF/') and (name.endswith('.SF') or name.endswith('.RSA') or name.endswith('.DSA') or name == 'META-INF/MANIFEST.MF'):
                continue
            seen.add(name)
            if name == 'AndroidManifest.xml':
                raw = patch_manifest(zin.read(name))
                write_aligned(zout, name, raw, info.compress_type)
            elif name in replacements:
                path, ctype = replacements[name]
                print(f"  Replacing {name} (compress={ctype})")
                with open(path, 'rb') as f:
                    write_aligned(zout, name, f.read(), ctype)
            else:
                raw = zin.read(name)
                write_aligned(zout, name, raw, info.compress_type, info.date_time)

        for name, (path, ctype) in replacements.items():
            if name not in seen:
                print(f"  Adding NEW {name} (compress={ctype})")
                with open(path, 'rb') as f:
                    write_aligned(zout, name, f.read(), ctype)

    signed_target = os.path.join(OUT_DIR, 'chrome160_nuga_unsigned-debugSigned.apk')
    if os.path.exists(signed_target):
        os.remove(signed_target)
    cmd = [
        'java', '-Xmx2g', '-jar', os.path.join(TOOLS, 'uber-apk-signer.jar'),
        '--apks', OUT_UNSIGNED,
        '--out', OUT_DIR,
        '--skipZipAlign'
    ]
    print("Running uber-apk-signer (--skipZipAlign) ...")
    subprocess.check_call(cmd)
    final_apk = os.path.join(WORK, 'chrome160_nuga.apk')
    shutil.move(signed_target, final_apk)
    print(f"SUCCESS: {final_apk}")

if __name__ == '__main__':
    build()
