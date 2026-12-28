"""The next run's list of games without those that teach a different game: maps with no metal spots (metal everywhere: 10 to 30 times the usual income,
up to 187 extractors a player).    python tools/clean_list.py <games.txt of a run> <new games.txt>"""
import sys
from collections import Counter

import numpy as np

src, dest = sys.argv[1:3]
L = [x.strip() for x in open(src, encoding="utf-8") if x.strip()]
bad = {n for n in set(L) if not len(np.load("G:/bar-ai-archive/views-full/" + n)["spots"])}
keep = [n for n in L if n not in bad]
open(dest, "w", encoding="utf-8").write("\n".join(keep) + "\n")
print("%d of %d games out (%d of %d lines): %s" % (len(bad), len(set(L)), len(L) - len(keep), len(L), dict(Counter("_".join(n.split("_")[2:-1]) for n in bad))))
