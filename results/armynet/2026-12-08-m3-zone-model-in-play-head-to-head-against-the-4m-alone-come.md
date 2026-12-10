<!-- meta {"date": "2026-12-08", "topic": "armynet", "title": "M3 zone model in play: head-to-head against the 4M alone (Comet Catcher 1v1)", "games": 8, "W": 1, "L": 0, "w": 4, "l": 3, "inc20": 0.99, "verdict": "1 win, 7 caps; not judged on wins. The zone layer moves groups where it says (straight walks), but sends them into enemy-held zones alone (46-88% of arriving metal), loses territory after minute 10 and more metal to turrets; see the reads"} -->
# M3 zone model in play: head-to-head against the 4M alone (Comet Catcher 1v1)

- **Date:** 2026-12-08
- **Topic:** armynet
- **Game build tested:** test-32018-ad135b9 (BAR.sdd synced 11-21) | **his lobby's build:** test-32189-2da8472 (his newest demo, 12-09)
- **Purpose:** L62 (c): the zone model (m3-step3, 192/seat) over the 4M per-unit model, against the same lane without --zone; with Fable's L68 reads (trickle, group size, share moved and territory, loss turn)
- **Result:** 8 games: won 1, lost 0, timeouts ahead 4, behind 3; income at 20 min x0.99 ours/theirs
- **Verdict:** 1 win, 7 caps; not judged on wins. The zone layer moves groups where it says (straight walks), but sends them into enemy-held zones alone (46-88% of arriving metal), loses territory after minute 10 and more metal to turrets; see the reads
- **Ours:** Apexhist-lane-hist-standard
- **Opponents:** Apexh4m-lane-h4m-standard
- **Code:** Apexh4m-lane-h4m-standard = `ea68e61340+228f8c579fda` (8 games); Apexhist-lane-hist-standard = `ea68e61340+228f8c579fda` (8 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** [50, 50]; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist:standard --b Apexh4m:lane-h4m:standard --map Comet Catcher Remake 1.8 --minutes 25 --seed 1 --speed 4 --handicap 50,50 --sides Armada,Armada --replay --out matches\zh2h-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | w | 25.0 | x1.23 | ea68e61340+228f8c579fda | `matches/zh2h-s1` |
| 1 | Comet Catcher Remake 1.8 | Armada | 2 | 1 | w | 25.0 | x0.82 | ea68e61340+228f8c579fda | `matches/zh2h-s2` |
| 2 | Comet Catcher Remake 1.8 | Cortex | 3 | 0 | w | 25.0 | x1.27 | ea68e61340+228f8c579fda | `matches/zh2h-s3` |
| 3 | Comet Catcher Remake 1.8 | Cortex | 4 | 1 | l | 25.0 | x0.59 | ea68e61340+228f8c579fda | `matches/zh2h-s4` |
| 4 | Comet Catcher Remake 1.8 | Armada | 5 | 0 | l | 25.0 | x0.71 | ea68e61340+228f8c579fda | `matches/zh2h-s5` |
| 5 | Comet Catcher Remake 1.8 | Armada | 6 | 1 | W | 13.29 | - | ea68e61340+228f8c579fda | `matches/zh2h-s6` |
| 6 | Comet Catcher Remake 1.8 | Cortex | 7 | 0 | l | 25.0 | x1.74 | ea68e61340+228f8c579fda | `matches/zh2h-s7` |
| 7 | Comet Catcher Remake 1.8 | Cortex | 8 | 1 | w | 25.0 | x0.96 | ea68e61340+228f8c579fda | `matches/zh2h-s8` |

## Setup

Zone side: the helper built from `cpp/armynet` with `zones.cpp`/`zone_serve.cpp` (uncommitted), 4M (s1-30k) plus its
stand head as in v0.5.24's launch line, plus `--zone m3-step3.onnx` (the Mac's release-192, md5 f0483a06) at
`--zone-keep-scale 1`. The 4M side is a copy of the same deployed lane (Apexh4m:lane-h4m, same DLL, scripts and
game-side config) whose launch line has no `--zone`. Zone decisions every 300 frames per seat. Per ground group
(classes 0-2): a draw against the model's own p(keep), seeded per seat, frame and group; an order takes the best
non-keep zone, a fight to its centre, held until arrival or a new order. Units in contact go back to the 4M's lines.
Builder parity: 185 recorded states bit-exact after f16, also when fed through the helper's live history; logits
within 1.2e-5 of the Mac's.
**Reader: memory fix on** (`BARAI_ABSENT=1`, `--absent`). Recordings: `runtime/armynet/own-games/zone-m3/`.

## The reads

Scratchpad tools (not yet in `tools/`): `zone_read.py` (recording), `zone_log_read.py` (serve log),
`group_sizes.py` (m3_data), `cap_score.py`, `death_sum.py`.

**The zone decisions** (8 zone seats, 1,085 decisions). 5,207 orders, 10,516 units; zone distance d0 19%, d1 39%,
d2 17%, d3+ 25%. Chosen-zone p median 0.055 (max 0.48). Live cost per decision: build median 2.8 ms (p95 6.4,
max 9.4), model 8.4 ms. In the 4v4 (four zone seats, Flats and Forests): build 21-27 ms per seat.

**Do groups go there.** Of the units ordered from outside their target zone, 46-66% arrived per game; the rest were
mostly handed back to the 4M on contact first (median 10 s). Closing speed 0.96-0.97 of unit speed: straight walks.

**(1) Trickle.** Waves: units sent to one zone within 30 s. Arrivals of a wave spread a median 2-26 s (64-87%
within 10 s of the first). Metal arriving in enemy-held zones (enemy armed ground units or armed buildings there)
while less than a third of its wave stood in the zone:

| seed | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|
| arrived in held zones (metal) | 8,085 | 4,570 | 9,550 | 1,540 | 8,550 | 3,120 | 2,080 | 7,685 |
| of it alone | 66% | 53% | 75% | 64% | 86% | 88% | 73% | 46% |
| zone seat's lost metal: dead under a zone order or within 30 s of its end | 40% | 26% | 38% | 18% | 37% | 27% | 37% | 25% |

Only 20 deaths had the zone order as their last order; the 30-s window is where the zone layer's losses show.

**(2) Group size.** Minutes 5-25, ground groups (one per unit class per zone, the builder as trained):

| | seat-minutes | groups/seat-min | units/group | singles (groups / units) |
|---|---|---|---|---|
| zone seats | 149 | 16 | 1.80 | 67% / 37% |
| 4M seats | 149 | 18 | 1.71 | 67% / 40% |
| training duels (25 random) | 472 | 11 | 2.73 | 51% / 19% |

Both of our sides spread the army thinner than the players in training; the zone layer does not change it, and the
builder is the trained one (parity), so it is not a live grouping difference.

**(3) Share moved and territory.**

| minutes | zone seat army metal | under a zone order | moved >512 elmos in the minute | 4M seat army metal | moved |
|---|---|---|---|---|---|
| 3-7 | 2,466 | 9% | 22% | 2,585 | 23% |
| 8-12 | 11,427 | 26% | 30% | 11,425 | 26% |
| 13-17 | 18,513 | 29% | 32% | 22,867 | 30% |
| 18-24 | 40,111 | 26% | 30% | 43,770 | 28% |

Extractor share of the seat (of all standing), by start seat; team 0 holds more on this map in every game:

| | zone at min 10 | 4M at min 10 | zone at min 20 | 4M at min 20 |
|---|---|---|---|---|
| team 0 | 53% (4 games) | 52% (4) | 55% (4) | 62% (3) |
| team 1 | 48% (4) | 47% (4) | 38% (3) | 46% (4) |

**(4) When each game turned** (`loss_turn.py`, zone side; behind for good from that minute; ours/theirs then):

| seed | result | army | income | buildings killed |
|---|---|---|---|---|
| 1 | cap | - | - | - |
| 2 | cap | - | 14 (119/119) | 22 (5,380/7,710) |
| 3 | cap | - | - | 18 (2,960/4,295) |
| 4 | cap | 14 (3,460/6,890) | 12 (67/97) | 6 (50/240), never ahead |
| 5 | cap | - | 20 (161/226) | - |
| 6 | **W** 13.3 | - | 10 (93/95) | - |
| 7 | cap | 12 (1,540/3,700) | 24 (312/315) | 22 (5,980/6,520) |
| 8 | cap | - | - | 12 (1,150/1,180) |

At the cap (zone/4M): army ahead in 6 of 8, income 3 of 8, building metal killed 3 of 8.

**Deaths** (`death_read.py`, armed ground, all 8 games; share of metal lost):

| verdict | zone seats | 4M seats |
|---|---|---|
| outclassed in range, went in with the army | 28.1% | 22.3% |
| outranged it, died inside its reach | 21.2% | 18.9% |
| turret outranged it | 20.2% | 18.8% |
| could have outrun it | 12.6% | 14.3% |
| outclassed, no escape | 11.0% | 10.9% |
| killer unseen | 4.8% | 12.8% |
| metal lost | 290,642 | 315,707 |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
