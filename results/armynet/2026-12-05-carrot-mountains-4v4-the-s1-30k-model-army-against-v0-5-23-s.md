<!-- meta {"date": "2026-12-05", "topic": "armynet", "title": "Carrot Mountains 4v4: the s1-30k model army against v0.5.23's rules army", "games": 8, "W": 0, "L": 5, "w": 0, "l": 3, "inc20": 0.88, "verdict": "Lost 5 of 8, the other 3 time-capped behind; income at 20 minutes 0.88 of theirs. Per-game turns are in the loss-turn table (single crossings of 2-minute samples, read with care)."} -->
# Carrot Mountains 4v4: the s1-30k model army against v0.5.23's rules army

- **Date:** 2026-12-05
- **Topic:** armynet
- **Purpose:** Fable 12-05: held-out own play (s1r523), the model side lane hist (4M s1-30k with its stand head, BARAI_ABSENT=1) against v0.5.23's rules army, +50 both, speed 4, both seatings. The npz (ALL_TEAMS) are in runtime/armynet/own-games-heldout/s1-vs-r523 and in the frozen eval list. Carrot Mountains, 4 per side, 4 seeds.
- **Result:** 8 games: won 0, lost 5, timeouts ahead 0, behind 3; income at 20 min x0.88 ours/theirs
- **Verdict:** Lost 5 of 8, the other 3 time-capped behind; income at 20 minutes 0.88 of theirs. Per-game turns are in the loss-turn table (single crossings of 2-minute samples, read with care).
- **Ours:** Apexhist-lane-hist
- **Opponents:** Apex-v0.5.23
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (8 games); Apexhist-lane-hist = `ea68e61340+31b6b3804dd9` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** [50, 50]; **time cap:** 55 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist --b Apex:v0.5.23 --per-side 4 --map Carrot Mountains v2.0 --minutes 55 --seed 1 --speed 4 --handicap 50,50 --sides Armada,Armada --ai-option armynet=4M --ai-option-b armynet=barb --replay --mem-game-gb 12 --write-dir matches/_engine-s1r523-carrot4-s1 --out matches/s1r523-carrot4-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 1 | 0 | l | 55.0 | x0.99 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-carrot4-s1` |
| 1 | Carrot Mountains v2.0 | Armada | 2 | 0 | L | 43.64 | x0.68 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-carrot4-s2` |
| 2 | Carrot Mountains v2.0 | Armada | 3 | 0 | L | 42.95 | x0.90 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-carrot4-s3` |
| 3 | Carrot Mountains v2.0 | Armada | 4 | 0 | l | 55.0 | x1.17 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-carrot4-s4` |
| 4 | Carrot Mountains v2.0 | Armada | 1 | 1 | L | 42.81 | x0.80 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-carrot4-s1swap` |
| 5 | Carrot Mountains v2.0 | Armada | 2 | 1 | L | 36.38 | x0.76 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-carrot4-s2swap` |
| 6 | Carrot Mountains v2.0 | Armada | 3 | 1 | L | 38.94 | x0.66 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-carrot4-s3swap` |
| 7 | Carrot Mountains v2.0 | Armada | 4 | 1 | l | 55.0 | x1.33 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-carrot4-s4swap` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.70 | 2.50 | - | ok |
| t2->4th moho (min) | 6.10 | 5.15 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.45 | 0.45 | 0.00 | ok, short of aim |
| adv plant frame x | 2.16 | 1.93 | 1.50 | ok, short of aim |
| near-done /10k built | 0.17 | 0.17 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 2.12 | 2.59 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.12 | 0.06 | 0.00 | ok, short of aim |
| base lost /covered min | 17.68 | 17.29 | 0.00 | ok, short of aim |
| oldest plant order min | 2.71 | 2.65 | - | ok |
| no t2 by minute 20 | 0.00 | 0.03 | - | ok |
| frozen minutes | 3.62 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| com minutes on their half | 2.58 | 1.27 | - | worse, within noise (87% of resamples) |
| com lost on their half | 0.03 | 0.00 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 0.12 | 0.34 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 9.74 | 3.42 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.30 | -10.00 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.60 | 0.55 | - | ok |
| lost per killed | 3.48 | 0.81 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.13 | -0.10 | - | ok |
| bare-hands minutes | 3.38 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.66 | 0.31 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.27 | 0.28 | - | ok |
| buildings killed with the commander away | 0.83 | 0.83 | - | ok |
| buildings killed unanswered | 0.18 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.15 | 0.19 | 0.00 | ok, short of aim |
| army off the line | 0.17 | 0.23 | - | ok |
| minutes without a land lab | 1.27 | 0.07 | 0.00 | worse, within noise (66% of resamples) |
| army when the advanced lab starts (neg) | -1532.50 | -925.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.14 | -8.87 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.31 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.41 | 1.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.42 | 0.54 | 0.00 | ok, short of aim |
| runs turned back | 0.07 | 0.10 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.12 | 0.44 | 0.00 | ok, short of aim |
| army stuck /10min/1k army | 2.94 | 1.86 | 0.00 | worse, within noise (54% of resamples) |
| ground given up share | 0.38 | 0.27 | 0.00 | FAIL (worse than release, 94% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.52 | -1.62 | - | ok |
| army share (neg) | 0.56 | 0.57 | - | ok |
| share of the game stalled on energy | 0.36 | 0.28 | - | worse, within noise (80% of resamples) |
| share of the game stalled on metal | 0.11 | 0.06 | - | worse, within noise (58% of resamples) |
| -log income at 20 | -5.07 | -5.12 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.16 | 0.03 | 0.00 | ok, short of aim |
| air idle late, longest min | 15.45 | 9.46 | - | FAIL (worse than release, 100% of resamples) |
| heaviest units standing idle, longest min | 0.97 | 1.47 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | 0.38 | 0.44 | - | ok |
| long-range cannons after the first (neg) | -0.12 | -0.58 | - | ok |
| large sites open, seconds of income | 41.48 | 43.51 | - | ok |
| same costly building started again unpaid /10min | 0.88 | 0.62 | 0.00 | worse, within noise (50% of resamples) |
| extractor share, team game, min 8-20 (neg) | 0.48 | 0.51 | - | ok |
| their basic towers killed /10min (neg) | -2.83 | -7.51 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.20 | 0.20 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (11)** over 8 games (32 of our seats, 32 release seats); 26 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## When each loss turned (model side, `tools/armynet/loss_turn.py`, 2-minute stats, each side summed over its teams; each cell: the minute, then ours/theirs at that minute)

| seed | game | result | min | army behind for good from min | income behind from | buildings killed behind from (each: ours/theirs at that minute) |
|---|---|---|---|---|---|---|
| 1 | `s1r523-carrot4-s1` | cap | 55 | 12 (15585/16835) | 50 (1177/1504) | 54 (231246/283769) |
| 1 | `s1r523-carrot4-s1swap` | L | 43 | 12 (12595/13425) | 24 (773/973) | 6 (420/1075) |
| 2 | `s1r523-carrot4-s2` | L | 44 | 8 (4415/5475) | 18 (553/556) | 18 (12048/12213) |
| 2 | `s1r523-carrot4-s2swap` | L | 36 | 16 (28280/34555) | 12 (300/306) | 4 (100/160) never ahead |
| 3 | `s1r523-carrot4-s3` | L | 43 | 30 (129395/130425) | 24 (625/759) | 18 (12564/16577) |
| 3 | `s1r523-carrot4-s3swap` | L | 39 | 14 (16580/21625) | 6 (141/169) | 6 (452/780) never ahead |
| 4 | `s1r523-carrot4-s4` | cap | 55 | 2 (270/540) never ahead | - | 10 (2516/3020) |
| 4 | `s1r523-carrot4-s4swap` | cap | 55 | 32 (112035/117910) | 42 (1085/1278) | 36 (118352/144437) |
