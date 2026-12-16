#!/usr/bin/env python3
"""Fetch a Fedora 44 aarch64 sysroot: resolve the package closure of seed -devel packages
from the Everything repo's repodata, download the RPMs, extract them with bsdtar."""
import gzip, io, os, re, subprocess, sys, urllib.request
import xml.etree.ElementTree as ET

REPO = "https://dl.fedoraproject.org/pub/fedora/linux/releases/44/Everything/aarch64/os"
HERE = os.path.dirname(os.path.abspath(__file__))
RPMS = os.path.join(HERE, "rpms")
SYSROOT = os.path.join(HERE, "fedora44-sysroot")
PRIMARY_CACHE = os.path.join(HERE, "primary.xml.zst")

SEEDS = [
    # X11 (SDL3's X11 backend; Armada has Xwayland at runtime)
    "libX11-devel", "libXext-devel", "libXrandr-devel", "libXcursor-devel", "libXfixes-devel",
    "libXi-devel", "libXScrnSaver-devel", "libXtst-devel",
    # Wayland + decorations
    "libxkbcommon-devel", "wayland-devel", "libdecor-devel",
    # GL/EGL/GBM/DRM (SDL3's EGL backend, shader GL)
    "mesa-libEGL-devel", "mesa-libgbm-devel", "mesa-libGL-devel", "libdrm-devel",
    # Input, devices, sound
    "systemd-devel", "alsa-lib-devel", "pulseaudio-libs-devel",
    # RetroAchievements HTTP
    "libcurl-devel",
]

NS = {"c": "http://linux.duke.edu/metadata/common", "rpm": "http://linux.duke.edu/metadata/rpm"}


def fetch(url, dest=None):
    print("fetch", url, flush=True)
    with urllib.request.urlopen(url) as r, open(dest, "wb") as f:
        f.write(r.read())


def primary_xml():
    if os.path.exists(PRIMARY_CACHE):
        raw = open(PRIMARY_CACHE, "rb").read()
    else:
        repomd = urllib.request.urlopen(REPO + "/repodata/repomd.xml").read()
        m = re.search(rb'<location href="([^"]*primary\.xml\.zst)"', repomd)
        href = m.group(1).decode()
        raw = urllib.request.urlopen(REPO + "/" + href).read()
        open(PRIMARY_CACHE, "wb").write(raw)
    import zstandard
    return zstandard.ZstdDecompressor().decompress(raw, max_output_size=2048 * 1024 * 1024)


def main():
    os.makedirs(RPMS, exist_ok=True)
    os.makedirs(SYSROOT, exist_ok=True)
    primary = primary_xml()
    print(f"primary.xml: {len(primary)/1e6:.0f} MB", flush=True)

    # (name, arch) -> (location, requires); provide-name -> packages
    pkgs = {}
    provides = {}
    root = ET.parse(io.BytesIO(primary)).getroot()
    for p in root.findall("c:package", NS):
        name = p.find("c:name", NS).text
        arch = p.find("c:arch", NS).text
        if arch not in ("aarch64", "noarch"):
            continue
        loc = p.find("c:location", NS).attrib["href"]
        req = [e.attrib.get("name", "") for e in p.findall("c:format/rpm:requires/rpm:entry", NS)]
        pkgs[(name, arch)] = (loc, req)
        provides.setdefault(name, []).append((name, arch))
        for pv in {e.attrib.get("name", "") for e in p.findall("c:format/rpm:provides/rpm:entry", NS)}:
            provides.setdefault(pv, []).append((name, arch))
    print(f"packages: {len(pkgs)}", flush=True)

    def pick(name):
        cands = provides.get(name)
        if not cands:
            return None
        for c in cands:
            if c[1] == "aarch64":
                return c
        return cands[0]

    seen, work, missing = set(), list(SEEDS), set()
    while work:
        name = work.pop()
        key = pick(name)
        if key is None:
            missing.add(name)
            continue
        if key in seen:
            continue
        seen.add(key)
        loc, req = pkgs[key]
        fn = os.path.basename(loc.split("#")[0])
        path = os.path.join(RPMS, fn)
        if not os.path.exists(path):
            fetch(REPO + "/" + loc, path)
        for r in req:
            if r and not r.startswith(("rpmlib", "libc.so", "ld-linux", "/")):
                work.append(r)
    print(f"resolved: {len(seen)} packages; unresolved provides: {sorted(missing)[:10]}", flush=True)

    for (name, arch) in sorted(seen):
        loc = pkgs[(name, arch)][0]
        fn = os.path.basename(loc.split("#")[0])
        subprocess.run(["bsdtar", "-Uxf", os.path.join(RPMS, fn), "-C", SYSROOT], check=True)
    print("sysroot ready:", SYSROOT, flush=True)


if __name__ == "__main__":
    main()
