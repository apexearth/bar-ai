<!-- meta {"date": "2026-12-08", "topic": "armynet", "title": "M3 zone model, joint decode: head-to-head against the 4M alone (Comet Catcher 1v1)", "games": 8, "W": 2, "L": 0, "w": 2, "l": 4, "inc20": 1.4, "verdict": "2 W, 0 L, 6 caps (independent: 1 W). Not better on trickle (72% of metal arriving in held zones came alone, independent 69%); more metal lost under or just after zone orders (27-51% per game, independent 18-40%); turret-outranged deaths 27% vs 17% on the 4M seat; territory at min 20 ahead of the 4M seat"} -->
# M3 zone model, joint decode: head-to-head against the 4M alone (Comet Catcher 1v1)

- **Date:** 2026-12-08
- **Topic:** armynet
- **Game build tested:** test-32018-ad135b9 (BAR.sdd synced 11-21) | **his lobby's build:** test-32189-2da8472 (his newest demo, 12-09)
- **Purpose:** L69: the zone model with --zone-joint (one keep/order draw per seat and decision; one target per source zone by summed log-probabilities), same 8 seeds and settings as the independent-decode set, against the same binary without --zone
- **Result:** 8 games: won 2, lost 0, timeouts ahead 2, behind 4; income at 20 min x1.40 ours/theirs
- **Verdict:** 2 W, 0 L, 6 caps (independent: 1 W). Not better on trickle (72% of metal arriving in held zones came alone, independent 69%); more metal lost under or just after zone orders (27-51% per game, independent 18-40%); turret-outranged deaths 27% vs 17% on the 4M seat; territory at min 20 ahead of the 4M seat
- **Ours:** Apexhist-lane-hist-standard
- **Opponents:** Apexh4m-lane-h4m-standard
- **Code:** Apexh4m-lane-h4m-standard = `ea68e61340+12711af2524c` (8 games); Apexhist-lane-hist-standard = `ea68e61340+12711af2524c` (8 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** [50, 50]; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist:standard --b Apexh4m:lane-h4m:standard --map Comet Catcher Remake 1.8 --minutes 25 --seed 1 --speed 4 --handicap 50,50 --sides Armada,Armada --replay --out matches\zjh2h-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | W | 20.98 | x23.04 | ea68e61340+12711af2524c | `matches/zjh2h-s1` |
| 1 | Comet Catcher Remake 1.8 | Armada | 2 | 1 | W | 23.67 | x1.47 | ea68e61340+12711af2524c | `matches/zjh2h-s2` |
| 2 | Comet Catcher Remake 1.8 | Cortex | 3 | 0 | w | 25.0 | x1.30 | ea68e61340+12711af2524c | `matches/zjh2h-s3` |
| 3 | Comet Catcher Remake 1.8 | Cortex | 4 | 1 | l | 25.0 | x0.51 | ea68e61340+12711af2524c | `matches/zjh2h-s4` |
| 4 | Comet Catcher Remake 1.8 | Armada | 5 | 0 | l | 25.0 | x0.48 | ea68e61340+12711af2524c | `matches/zjh2h-s5` |
| 5 | Comet Catcher Remake 1.8 | Armada | 6 | 1 | l | 25.0 | x0.87 | ea68e61340+12711af2524c | `matches/zjh2h-s6` |
| 6 | Comet Catcher Remake 1.8 | Cortex | 7 | 0 | w | 25.0 | x2.01 | ea68e61340+12711af2524c | `matches/zjh2h-s7` |
| 7 | Comet Catcher Remake 1.8 | Cortex | 8 | 1 | l | 25.0 | x0.78 | ea68e61340+12711af2524c | `matches/zjh2h-s8` |

## Setup

As `2026-12-08-m3-zone-model-in-play-head-to-head-against-the-4m-alone-come.md` (same seeds, map, sides, bonus, speed,
192 model, keep scale 1), with `--zone-joint` and the binary before the review-1 fixes (helper md5 62c6fc2b on both
sides). Recordings: `runtime/armynet/own-games/zone-m3j/`. Reads by the same scratchpad tools plus `adjacency.py`.
**Reader: memory fix on.**

## Joint against independent (zone seat, 8 games each)

| | independent | joint |
|---|---|---|
| result | 1 W, 7 caps | 2 W (21, 24 min), 6 caps |
| at the cap, zone ahead: army / income / bldg killed | 6 / 3 / 3 of 8 | 5 / 4 / 5 of 8 |
| metal arriving in enemy-held zones that came alone (under 1/3 of its wave), all games | 69% (31,095 of 45,180) | 73% (17,580 of 24,235) |
| per game | 46-88% | 43-83% |
| wave arrival spread (median, mean over games); within 10 s of the first | 17 s; 71% | 13 s; 74% |
| zone seat's lost metal dead under a zone order or within 30 s of its end | 18-40% | 27-51% |
| deaths with the zone order as last order | 20 (4,675 metal) | 58 (12,077) |
| army metal under a zone order, min 8-24 | 26-29% | 26-30% |
| turret outranged it, share of metal lost (zone / 4M seat) | 20.2% / 18.8% | 27.2% / 17.1% |
| went in outclassed with the army (zone / 4M) | 28.1% / 22.3% | 23.1% / 17.7% |

Territory, extractor share of the seat at min 10 / 20, mean over the games in that start seat:

| | independent zone | independent 4M | joint zone | joint 4M |
|---|---|---|---|---|
| team 0 | 53 / 55 | 52 / 62 | 54 / 59 | 51 / 47 |
| team 1 | 48 / 38 | 47 / 46 | 49 / 53 | 46 / 41 |

**Joint orders** (`adjacency.py`, joint seeds 1-6): one per source zone per decision, 3,545. Groups per order: 1 85%,
2 13%, 3 2%. With an order from an adjacent zone in the same decision: same destination 61%, only different
destinations 26%, none 13% (independent: 43% / 27% / 30%).

**Contract** (`contract.py --us lane-hist --them lane-h4m`, no record): FAIL on the zone seat, passing on the 4M
seat: adv air plant wanted, unbuilt min (1.60 vs 0.00) and wiped bomber runs (0.50 vs 0.17), both air/economy lines
the zone layer does not touch. Worse within noise: t2 to first and fourth moho, army joins fights late (0.38 vs
0.30), buildings killed with the commander away, cons per income, factories ordered with no metal, costly building
restarted unpaid.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
