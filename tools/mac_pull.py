#!/usr/bin/env python3
"""Copy the Mac's finished recordings into the archive, over the home network only.

    python tools/mac_pull.py [--host 192.168.50.49:8766]      the public ones, then the economy ones (to G:/bar-ai-archive/eco-game-recordings)

The Mac serves its recordings folder (python3 -m http.server, LAN address only). A game comes over when its
orders.txt.gz is a V 4 recording the archive lacks; a half-copied file is never left in place.
"""
import gzip
import os
import re
import sys
import urllib.parse
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from replay_orders import PUBLIC, VERSION, version  # noqa: E402


def listing(url):
    with urllib.request.urlopen(url, timeout=20) as r:
        html = r.read().decode("utf-8", "replace")
    return [urllib.parse.unquote(h) for h in re.findall(r'href="([^"?]+)"', html)]


def main(host, folder, rec):
    base = "http://%s/%s/" % (host, folder)
    names = [n.rstrip("/") for n in listing(base) if n.endswith("/")]
    got = skipped = 0
    for name in names:
        dest = rec / name / "orders.txt.gz"
        if version(dest) >= VERSION:
            skipped += 1
            continue
        try:
            files = listing(base + urllib.parse.quote(name) + "/")
        except OSError:
            continue
        if "orders.txt.gz" not in files:
            continue                      # still recording, or not kept
        dest.parent.mkdir(parents=True, exist_ok=True)
        tmp = dest.with_suffix(".part")
        urllib.request.urlretrieve(base + urllib.parse.quote(name) + "/orders.txt.gz", tmp)
        try:
            with gzip.open(tmp, "rt") as f:
                f.readline()
                for _ in f:               # read to the end: a cut file fails here
                    pass
        except (OSError, EOFError):
            tmp.unlink()
            print("bad copy:", name, flush=True)
            continue
        os.replace(tmp, dest)
        got += 1
    print(folder + ": %d listed, %d copied now, %d already here" % (len(names), got, skipped), flush=True)


if __name__ == "__main__":
    a = sys.argv[1:]
    host = a[a.index("--host") + 1] if "--host" in a else "192.168.50.49:8766"
    main(host, "recordings", PUBLIC / "recordings")
    main(host, "eco-recordings", Path("G:/bar-ai-archive/eco-game-recordings"))
