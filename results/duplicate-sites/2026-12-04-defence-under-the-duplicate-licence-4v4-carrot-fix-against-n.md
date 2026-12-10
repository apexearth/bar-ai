<!-- meta {"date": "2026-12-04", "topic": "duplicate-sites", "title": "Defence under the duplicate licence, 4v4 Carrot, fix against no fix", "games": 4, "W": 1, "L": 1, "w": 1, "l": 1, "inc20": 0.97, "verdict": "Direction only, 4 games: unpaid restarts of a 400+ metal building 0.35 against 0.68 per seat per 10 min; plasma cannons (armguard, corpun) 2 against 25; won 1, lost 1, 2 at the limit. Base lost per covered minute 20.9 against 7.1, within noise at this size and the thing to watch. Left: corhlt, corerad, armcir still open again unpaid, by a path not yet read."} -->
# Defence under the duplicate licence, 4v4 Carrot, fix against no fix

- **Date:** 2026-12-04
- **Topic:** duplicate-sites
- **Purpose:** A seat short of metal opened several frames of the same costly defence at once, most while its base was attacked: defence skipped the duplicate licence (EffectiveCap) and the concentrate rule. take.as now sends the asker to the standing frame past the licence. Rules army both sides, same library.
- **Result:** 4 games: won 1, lost 1, timeouts ahead 1, behind 1; income at 20 min x0.97 ours/theirs
- **Verdict:** Direction only, 4 games: unpaid restarts of a 400+ metal building 0.35 against 0.68 per seat per 10 min; plasma cannons (armguard, corpun) 2 against 25; won 1, lost 1, 2 at the limit. Base lost per covered minute 20.9 against 7.1, within noise at this size and the thing to watch. Left: corhlt, corerad, armcir still open again unpaid, by a path not yet read.
- **Ours:** Apexrel520-lane-rel520
- **Opponents:** Apexhist-lane-hist
- **Code:** Apexhist-lane-hist = `ea68e61340+f03731d9429f` (4 games); Apexrel520-lane-rel520 = `ea68e61340+31b6b3804dd9` (4 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada, Cortex; **bonus:** [50, 50]; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexrel520:lane-rel520 --b Apexhist:lane-hist --per-side 4 --map Carrot Mountains v2.0 --minutes 40 --seed 1 --speed 4 --handicap 50,50 --sides Armada,Armada --ai-option armynet=barb --ai-option-b armynet=barb --out matches/dupdef-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 1 | 0 | L | 36.54 | x0.72 | ea68e61340+31b6b3804dd9, ea68e61340+f03731d9429f | `matches/dupdef-s1` |
| 1 | Carrot Mountains v2.0 | Armada | 1 | 1 | l | 40.0 | x0.89 | ea68e61340+31b6b3804dd9, ea68e61340+f03731d9429f | `matches/dupdef-s1swap` |
| 2 | Carrot Mountains v2.0 | Cortex | 2 | 0 | W | 39.43 | x1.22 | ea68e61340+31b6b3804dd9, ea68e61340+f03731d9429f | `matches/dupdef-s2` |
| 3 | Carrot Mountains v2.0 | Cortex | 2 | 1 | w | 40.0 | x1.10 | ea68e61340+31b6b3804dd9, ea68e61340+f03731d9429f | `matches/dupdef-s2swap` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

**Withdrawn 12-04.** The change is reverted. Review found it makes towers of one type serial across the whole map, bypasses the defence-short and refill exemptions and breaks the refill ledger. The comparison was also confounded: the fix side ran ai/Unstable, which differs from the control (ai/v0.5.24) in 20 script files, so the counts above do not isolate the change. The contract check stays.
