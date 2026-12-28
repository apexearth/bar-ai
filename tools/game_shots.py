#!/usr/bin/env python3
"""Pictures of a finished game from the replay site (port 8770), to look at what was built and where the armies stood: one PNG a moment and a sheet of all.

    python tools/game_shots.py <game folder name> <minute> [<minute> ...] [--out <folder>] [--size 1804x1000] [--panels]     (--panels: the side panels too, not the map alone)

Uses an invisible Chrome with a profile of its own; the pictures go to G:/bar-ai-archive/shots/<game>."""
import json, subprocess, sys, tempfile, urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

SITE, CHROME = "http://127.0.0.1:8770", r"C:\Program Files\Google\Chrome\Application\chrome.exe"
a = sys.argv[1:]
opt = lambda n, d: a[a.index(n) + 1] if n in a else d      # noqa: E731
name, size = a[0], opt("--size", "1804x1000")
mins = [float(x) for i, x in enumerate(a[1:], 1) if not x.startswith("--") and not a[i - 1].startswith("--")]
out = Path(opt("--out", "G:/bar-ai-archive/shots/" + name)); out.mkdir(parents=True, exist_ok=True)
L = json.load(urllib.request.urlopen(SITE + "/games")); L = L if isinstance(L, list) else L.get("games", L)
hit = [x for x in L if name in json.dumps(x)]
if not hit:
    sys.exit("not on the site: " + name + "; a listing row looks like " + json.dumps(L[0])[:300])
tok = hit[0].get("g") or hit[0].get("tok") or hit[0].get("id")


def shot(m):
    f = out / ("%05.1f.png" % m)
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as prof:
        subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--no-first-run", "--user-data-dir=" + prof, "--window-size=" + size.replace("x", ","),
                        "--virtual-time-budget=30000", "--screenshot=" + str(f), "%s/view?g=%s&t=%s" % (SITE, tok, m)], capture_output=True, timeout=90)
    return f


with ThreadPoolExecutor(2) as p:
    F = [f for f in p.map(shot, mins) if f.exists()]
I = []
for f in F:
    x = Image.open(f).convert("RGB")
    if "--panels" not in a:
        x = x.crop((385, 0, x.width - 421, x.height)); ImageDraw.Draw(x).text((14, 10), "minute " + f.stem.lstrip("0"), fill="white", font=ImageFont.truetype("arial.ttf", 34), stroke_width=3, stroke_fill="black"); x.save(f)
    I.append(x)
n = 2 if len(I) > 1 else 1
w, h = I[0].size
S = Image.new("RGB", (n * w, -(-len(I) // n) * h))
for i, x in enumerate(I):
    S.paste(x, (i % n * w, i // n * h))
S.thumbnail((2000, 2000)); S.save(out / "sheet.png"); print(tok, *F, out / "sheet.png")
