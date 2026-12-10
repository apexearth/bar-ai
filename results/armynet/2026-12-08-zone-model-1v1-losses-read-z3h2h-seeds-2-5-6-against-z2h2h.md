<!-- meta {"date": "2026-12-08", "topic": "armynet", "title": "Zone model 1v1 losses read: z3h2h seeds 2, 5, 6 against z2h2h", "games": 3, "W": 0, "L": 3, "w": 0, "l": 0, "inc20": 0.12, "verdict": "Not the zone orders alone: a commander that walks out alone (s2), and an economy that stops spreading while the army goes forward (s5, s6). 1v1 stays out of use."} -->
# Zone model 1v1 losses read: z3h2h seeds 2, 5, 6 against z2h2h

- **Date:** 2026-12-08
- **Topic:** armynet
- **Game build tested:** test-32018-ad135b9 (BAR.sdd synced 11-21) | **his lobby's build:** test-32189-2da8472 (his newest demo, 12-09)
- **Purpose:** L80: why the zone model lost three 1v1 games to the 4M alone (Comet, scout 0 both sides), against the same seeds on the earlier helper
- **Result:** 3 games: won 0, lost 3, timeouts ahead 0, behind 0; income at 20 min x0.12 ours/theirs
- **Verdict:** Not the zone orders alone: a commander that walks out alone (s2), and an economy that stops spreading while the army goes forward (s5, s6). 1v1 stays out of use.
- **Ours:** Apexhist-lane-hist-standard
- **Opponents:** Apexh4m-lane-h4m-standard
- **Code:** Apexh4m-lane-h4m-standard = `ea68e61340+a478b89fdd21` (3 games); Apexhist-lane-hist-standard = `ea68e61340+a478b89fdd21` (3 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** [50, 50]; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexh4m:lane-h4m:standard --b Apexhist:lane-hist:standard --map Comet Catcher Remake 1.8 --minutes 25 --seed 2 --speed 4 --handicap 50,50 --sides Armada,Armada --replay --out matches\z3h2h-s2 --ai-option armynet_scout_attr=0 --ai-option-b armynet_scout_attr=0`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 2 | 1 | L | 8.6 | - | ea68e61340+a478b89fdd21 | `matches/z3h2h-s2` |
| 1 | Comet Catcher Remake 1.8 | Armada | 5 | 0 | L | 21.41 | x0.04 | ea68e61340+a478b89fdd21 | `matches/z3h2h-s5` |
| 2 | Comet Catcher Remake 1.8 | Armada | 6 | 1 | L | 24.6 | x0.41 | ea68e61340+a478b89fdd21 | `matches/z3h2h-s6` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## The read (recordings in runtime/armynet/own-games/*/z3h2h-s*)

Zone side = Apexhist (zone helper of that day), against Apexh4m (the 4M alone); both sides with raiders under the army
models (scout 0). The twins are z2h2h, same seeds, earlier helper, all ran to the cap.

**Seed 2, lost at 8.6 min: the commander.** From 5.7 min our commander built extractors toward the centre (move,
repair, build extractor) and walked alone from (6434, 2961) to (4279, 4258). Our army stayed 1,900-3,000 away on its
own flank with nothing within 800 of the commander. The commander kept moving with 1,000-1,300 metal of enemy within
800 and died to Rocko bots at the centre. In z2h2h seed 2 the commander stayed near home with 500-6,000 metal of our
army within 800 and lived.

**Seeds 5 and 6, lost at 21 and 25 min: the economy first.** Extractors at 10 min:

| seed | z3h2h zone vs 4M | z2h2h zone vs 4M |
|---|---|---|
| 2 | 19 vs 25 | 22 vs 13 |
| 5 | 13 vs 21 | 23 vs 17 |
| 6 | 17 vs 23 | 19 vs 17 |

Losing extractors does not explain it (extractors lost by 14 min, zone vs 4M: s5 13 vs 8, s6 7 vs 13); we built fewer.
In seed 5 our army lost 3,709 metal on the enemy's half at 8-10 min (killed 2,838) while they had 8 towers up. They
then took the middle (26 extractors there and 8 in our home by 22 min) and won the big fights at our home from 14 min
with heavier units. In both games the commander died at home after the army was gone (84 and 410 metal of armed
units left).

The control c3h2h (4M scout 0 against 4M scout 1, 4 seeds) ran to the cap every time; extractor losses there are mixed.

**Reading:** the zone model sends the army into their half early while our builders do not spread, and it puts no army
near the commander or the middle. Next: where the zone army stood against where our builders built, and the raiders'
share of the army. 1v1 stays out of use until that is read.
