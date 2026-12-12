#!/usr/bin/env python3
"""Download my themes and KWin add-ons from the KDE Store and unpack them.

  ./fetch-themes.py DIRECTORY

Each download is checked against the SHA-256 of the version I use. If one does
not match (the author uploaded something else), nothing is installed from it.
"""
import hashlib
import subprocess
import sys
import tarfile
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path

# name: (store content id, file, sha256)
DOWNLOADS = {
    "colors": ("1370679", "Dracula.tar.xz", "217055659ec2fff5ad25acfb88c336b9e539a104d657bcb514810728e6d4645d"),
    "plasma": ("1370687", "Dracula.tar.xz", "fe5f674523c0ec42dcc2fd24c566f3ebd0e873afb292b0a7d3d6a4d36fb6ba07"),
    "icons": ("1541561", "circle.zip", "0204bc4e66a76f8e7fcea84a69b3fa8bd32b86e1e08d92bfb1dbaba47659e5c1"),
    "lookandfeel": ("2177960", "Dracula.tar.xz", "92414d37430cdf09c17ee09eacf122182296be6db9b27d43b53f827c74c7ab7e"),
    "cursors": ("1669262", "Dracula-cursors.tar.xz", "537704ac733a488c7b179f2b3328bb46d8ff035251928284efc4e30d1474520c"),
    "sddm": ("2150918", "Dracula-Plasma6.tar.xz", "21a951d39959e95215d6ac04c8bb94264fb082a533fa04f6116eb436b2f881e1"),
    "geometry": ("2136283", "kwin4-effect-geometry-change-1-5.tar.gz", "76651a24465f83c832eb96dc9d34b3ac12c75d1b71298c2ac461a8a4b2cc0850"),
    "karousel": ("2138856", "karousel-0-19.tar.gz", "dfed1853b2b8229f463cae7dbaff43c17d9111e49018c065b1a7e3985fc706b8"),
}


def get(url):
    request = urllib.request.Request(url, headers={"User-Agent": "kde-init"})
    with urllib.request.urlopen(request, timeout=120) as response:
        return response.read()


def fetch(name, content_id, filename, sha256, out):
    content = ET.fromstring(get(f"https://api.kde-look.org/ocs/v1/content/data/{content_id}")).find("data/content")
    index = next((i for i in range(1, 100) if content.findtext(f"downloadname{i}") == filename), None)
    if index is None:
        raise ValueError(f"{filename} is no longer in the store")
    data = get(content.findtext(f"downloadlink{index}"))
    if hashlib.sha256(data).hexdigest() != sha256:
        raise ValueError(f"{filename} has changed (checksum mismatch)")
    archive = out / f"{name}-{filename}"
    archive.write_bytes(data)
    target = out / name
    target.mkdir(parents=True)
    if filename.endswith(".zip"):
        # zipfile would turn the icon theme's symlinks into text files
        subprocess.run(["unzip", "-q", str(archive), "-d", str(target)], check=True)
    else:
        with tarfile.open(archive) as tar:
            tar.extractall(target, filter="data")


def main():
    out = Path(sys.argv[1])
    failed = []
    for name, spec in DOWNLOADS.items():
        try:
            fetch(name, *spec, out)
            print(f"  ok      {name}")
        except Exception as error:  # report every failure, not just the first
            print(f"  FAILED  {name}: {error}")
            failed.append(name)
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
