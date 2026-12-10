<!-- meta {"date": "2026-11-30", "topic": "team-lab", "title": "Team lab: walk home first, paid asks, crew for extractor upgrades", "games": 8, "W": 2, "L": 0, "w": 2, "l": 4, "inc20": 1.0, "verdict": "Roughly level, not ahead. On the weaker starting side the changed build's army at minute 16 went 84.6k (lab29) -> 148.6k (walk home) -> 185.0k (paid asks in turn) against v0.5.23's 210.9k on that side, and in lab32 it killed 63.2k for 94.5k lost against 54.9k for 130.5k. On the stronger side it was ahead on army but 163k of 277k was air. One game per step: a direction, not a proof. lab31 served one asker twelve times running (tie-break), fixed in lab32. lab33/34 against idle seats: help on an upgrade frame priced 255 -> 2,112 and taken 119 times, advanced extractors at minute 8 13 -> 18, army at 8 42.5k -> 35.8k and banked metal 7.8k -> 18.9k (unexplained). New contract row, costly building metal lost with the army away: 0.26 against v0.5.23's 0.44 in lab32. Not for release."} -->
# Team lab: walk home first, paid asks, crew for extractor upgrades

- **Date:** 2026-11-30
- **Topic:** team-lab
- **Purpose:** After the delayed-lab build lost to v0.5.23: do handed-over constructors that walk to their new owner's base before taking a job (lab30), constructors built for paid asks and served to the asker who has had fewest (lab31 faulty serving order, lab32 corrected), and a cost-derived crew plus walk-along help on extractor upgrades (lab33 instrument, lab34 fix) bring the changed build level with v0.5.23 in an 8v8 with the lobby settings?
- **Result:** 8 games: won 2, lost 0, timeouts ahead 2, behind 4; income at 20 min x1.00 ours/theirs
- **Verdict:** Roughly level, not ahead. On the weaker starting side the changed build's army at minute 16 went 84.6k (lab29) -> 148.6k (walk home) -> 185.0k (paid asks in turn) against v0.5.23's 210.9k on that side, and in lab32 it killed 63.2k for 94.5k lost against 54.9k for 130.5k. On the stronger side it was ahead on army but 163k of 277k was air. One game per step: a direction, not a proof. lab31 served one asker twelve times running (tie-break), fixed in lab32. lab33/34 against idle seats: help on an upgrade frame priced 255 -> 2,112 and taken 119 times, advanced extractors at minute 8 13 -> 18, army at 8 42.5k -> 35.8k and banked metal 7.8k -> 18.9k (unexplained). New contract row, costly building metal lost with the army away: 0.26 against v0.5.23's 0.44 in lab32. Not for release.
- **Ours:** Apexrel520-lane-rel520
- **Opponents:** Apex-v0.5.23, NullAI-stable
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (6 games); Apexrel520-lane-rel520 = `ea68e61340+4dfb8af10a47` (2 games); Apexrel520-lane-rel520 = `ea68e61340+5d02596f41af` (1 games); Apexrel520-lane-rel520 = `ea68e61340+5f6785791e6d` (2 games); Apexrel520-lane-rel520 = `ea68e61340+8d2904733990` (2 games); Apexrel520-lane-rel520 = `ea68e61340+a26a3a0380a9` (1 games); NullAI-stable = `?` (2 games)
- **Maps:** Special Creek 1.0
- **Sides:** Armada/Cortex; **bonus:** [60, 0], [60, 60]; **time cap:** 12, 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexrel520:lane-rel520 --b Apex:v0.5.23 --per-side 8 --map Special Creek 1.0 --minutes 20 --seed 1 --speed 20 --handicap 60,60 --sides Armada,Cortex --ai-option armynet=0 --ai-option-b armynet=0 --modoption experimentalextraunits=1 --modoption scavunitsforplayers=1 --modoption assistdronesenabled=enabled --modoption assistdronescount=3 --modoption assistdronesair=1 --modoption commanderbuildersenabled=enabled --modoption commanderbuildersbuildpower=400 --modoption commanderbuildersrange=1000 --modoption quick_start=enabled --modoption override_quick_start_budget=1200 --modoption override_quick_start_range=600 --modoption multiplier_resourceincome=1.2 --out matches/lab30-8v8-new-vs-0523`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Special Creek 1.0 | Armada/Cortex | 1 | 0 | l | 20.0 | x0.85 | d3bfae73d3+48ed861f3b3c, ea68e61340+8d2904733990 | `matches/lab30-8v8-new-vs-0523` |
| 1 | Special Creek 1.0 | Armada/Cortex | 2 | 1 | w | 20.0 | x2.00 | d3bfae73d3+48ed861f3b3c, ea68e61340+8d2904733990 | `matches/lab30-8v8-0523-vs-new` |
| 2 | Special Creek 1.0 | Armada/Cortex | 1 | 0 | l | 20.0 | x0.87 | d3bfae73d3+48ed861f3b3c, ea68e61340+4dfb8af10a47 | `matches/lab31-8v8-new-vs-0523` |
| 3 | Special Creek 1.0 | Armada/Cortex | 2 | 1 | w | 20.0 | x1.34 | d3bfae73d3+48ed861f3b3c, ea68e61340+4dfb8af10a47 | `matches/lab31-8v8-0523-vs-new` |
| 4 | Special Creek 1.0 | Armada/Cortex | 1 | 0 | l | 20.0 | x0.59 | d3bfae73d3+48ed861f3b3c, ea68e61340+5f6785791e6d | `matches/lab32-8v8-new-vs-0523` |
| 5 | Special Creek 1.0 | Armada/Cortex | 2 | 1 | l | 20.0 | x0.87 | d3bfae73d3+48ed861f3b3c, ea68e61340+5f6785791e6d | `matches/lab32-8v8-0523-vs-new` |
| 6 | Special Creek 1.0 | Armada/Cortex | 1 | 0 | W | 11.12 | - | ?, ea68e61340+a26a3a0380a9 | `matches/lab33-null-s1` |
| 7 | Special Creek 1.0 | Armada/Cortex | 1 | 0 | W | 11.57 | - | ?, ea68e61340+5d02596f41af | `matches/lab34-null-s1` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.78 | 2.32 | - | ok |
| t2->4th moho (min) | 7.24 | 9.24 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.33 | 0.38 | 0.00 | ok, short of aim |
| adv plant frame x | 1.80 | 1.50 | 1.50 | ok, short of aim |
| near-done /10k built | 0.54 | 0.40 | 0.00 | worse, within noise (59% of resamples) |
| t2 cons given early | 5.02 | 2.06 | 0.00 | FAIL (worse than release, 98% of resamples) |
| supers before 4 moho | 0.62 | 1.08 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.14 | 0.12 | 0.00 | ok, short of aim |
| base lost /covered min | 28.00 | 0.00 | 0.00 | ok, short of aim |
| oldest plant order min | 1.70 | 1.79 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 1.00 | 0.00 | ok |
| com minutes on their half | 0.24 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.59 | 1.98 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 2.03 | 1.69 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -6.84 | -7.19 | - | ok |
| their army / ours, 8-12 min | 0.39 | 0.52 | - | ok |
| lost per killed | 1.76 | 2.17 | - | ok |
| reclaimed / killed (neg) | -0.11 | -0.10 | - | ok |
| bare-hands minutes | 0.00 | 0.41 | 0.00 | ok |
| mex done by 3 min (neg) | -8.00 | -7.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.49 | 0.73 | - | ok |
| army joins fights late | 0.24 | 0.22 | - | ok |
| buildings killed with the commander away | 0.92 | 0.86 | - | ok |
| buildings killed unanswered | 0.34 | 0.31 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.33 | 0.30 | 0.00 | ok, short of aim |
| army off the line | 0.09 | 0.11 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -5245.00 | -1680.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.04 | -4.98 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.15 | 0.23 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.41 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.18 | 0.15 | 0.00 | ok, short of aim |
| runs turned back | 0.12 | 0.14 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.00 | 2.70 | 0.00 | worse, within noise (83% of resamples) |
| ground given up share | 0.09 | 0.18 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.32 | -1.29 | - | ok |
| army share (neg) | 0.58 | 0.60 | - | ok |
| share of the game stalled on energy | 0.24 | 0.23 | - | ok |
| share of the game stalled on metal | 0.14 | 0.09 | - | ok |
| -log income at 20 | -4.52 | -4.88 | - | worse, within noise (80% of resamples) |
| games won or ahead | 0.62 | 0.50 | - | ok |

Contract: **FAIL (1)** over 8 games (64 of our seats, 64 release seats); 19 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
