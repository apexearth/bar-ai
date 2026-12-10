<!-- meta {"date": "2026-12-05", "topic": "armynet", "title": "Comet Catcher 1v1: the s1-30k model army against v0.5.23's rules army", "games": 16, "W": 0, "L": 10, "w": 3, "l": 3, "inc20": 0.8, "verdict": "No win in 16: lost 10, time-capped 6 (3 ahead, 3 behind on income). The losses turn late: income behind for good from minutes 8-36, the army from minutes 20-28 in 8 of the 13 games with a turn, by minutes 2-10 in 4. Comet is the model's better map, but it still does not beat the rules army."} -->
# Comet Catcher 1v1: the s1-30k model army against v0.5.23's rules army

- **Date:** 2026-12-05
- **Topic:** armynet
- **Purpose:** Fable 12-05: held-out own play (s1r523), the model side lane hist (4M s1-30k with its stand head, BARAI_ABSENT=1) against v0.5.23's rules army, +50 both, speed 4, both seatings. The npz (ALL_TEAMS) are in runtime/armynet/own-games-heldout/s1-vs-r523 and in the frozen eval list. Comet Catcher 1v1, 8 seeds.
- **Result:** 16 games: won 0, lost 10, timeouts ahead 3, behind 3; income at 20 min x0.80 ours/theirs
- **Verdict:** No win in 16: lost 10, time-capped 6 (3 ahead, 3 behind on income). The losses turn late: income behind for good from minutes 8-36, the army from minutes 20-28 in 8 of the 13 games with a turn, by minutes 2-10 in 4. Comet is the model's better map, but it still does not beat the rules army.
- **Ours:** Apexhist-lane-hist
- **Opponents:** Apex-v0.5.23
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (16 games); Apexhist-lane-hist = `ea68e61340+31b6b3804dd9` (16 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** [50, 50]; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist --b Apex:v0.5.23 --per-side 1 --map Comet Catcher Remake 1.8 --minutes 40 --seed 1 --speed 4 --handicap 50,50 --sides Armada,Armada --ai-option armynet=4M --ai-option-b armynet=barb --replay --mem-game-gb 7 --write-dir matches/_engine-s1r523-comet1-s1 --out matches/s1r523-comet1-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | w | 40.0 | x1.27 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-comet1-s1` |
| 1 | Comet Catcher Remake 1.8 | Armada | 2 | 0 | l | 40.0 | x0.72 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-comet1-s2` |
| 2 | Comet Catcher Remake 1.8 | Armada | 3 | 0 | L | 35.76 | x0.76 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-comet1-s3` |
| 3 | Comet Catcher Remake 1.8 | Armada | 4 | 0 | L | 32.18 | x0.79 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-comet1-s4` |
| 4 | Comet Catcher Remake 1.8 | Armada | 5 | 0 | w | 40.0 | x0.72 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-comet1-s5` |
| 5 | Comet Catcher Remake 1.8 | Armada | 6 | 0 | L | 26.16 | x0.80 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-comet1-s6` |
| 6 | Comet Catcher Remake 1.8 | Armada | 7 | 0 | L | 29.67 | x0.73 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-comet1-s7` |
| 7 | Comet Catcher Remake 1.8 | Armada | 8 | 0 | L | 31.19 | x0.55 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-comet1-s8` |
| 8 | Comet Catcher Remake 1.8 | Armada | 1 | 1 | L | 36.65 | x0.71 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-comet1-s1swap` |
| 9 | Comet Catcher Remake 1.8 | Armada | 2 | 1 | l | 40.0 | x1.03 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-comet1-s2swap` |
| 10 | Comet Catcher Remake 1.8 | Armada | 3 | 1 | l | 40.0 | x1.42 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-comet1-s3swap` |
| 11 | Comet Catcher Remake 1.8 | Armada | 4 | 1 | L | 30.91 | x0.59 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-comet1-s4swap` |
| 12 | Comet Catcher Remake 1.8 | Armada | 5 | 1 | w | 40.0 | x2.13 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-comet1-s5swap` |
| 13 | Comet Catcher Remake 1.8 | Armada | 6 | 1 | L | 35.41 | x0.54 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-comet1-s6swap` |
| 14 | Comet Catcher Remake 1.8 | Armada | 7 | 1 | L | 27.31 | x0.88 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-comet1-s7swap` |
| 15 | Comet Catcher Remake 1.8 | Armada | 8 | 1 | L | 25.67 | x0.35 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-comet1-s8swap` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.57 | 2.38 | - | ok |
| t2->4th moho (min) | 5.15 | 5.45 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.40 | 0.31 | 0.00 | ok, short of aim |
| adv plant frame x | 2.09 | 2.41 | 1.50 | ok, short of aim |
| near-done /10k built | 0.18 | 0.34 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.62 | 1.12 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 232.50 | 107.50 | 0.00 | ok, short of aim |
| oldest plant order min | 2.85 | 2.70 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.38 | 0.16 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.69 | 1.19 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 20.72 | 7.58 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -13.59 | -21.97 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.82 | 0.45 | - | worse, within noise (87% of resamples) |
| lost per killed | 2.34 | 0.98 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.14 | -0.08 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -6.00 | -6.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.43 | 0.20 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.30 | 0.29 | - | ok |
| buildings killed with the commander away | 0.89 | 0.88 | - | ok |
| buildings killed unanswered | 0.14 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.14 | 0.23 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.03 | - | ok |
| minutes without a land lab | 0.02 | 0.00 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1865.00 | -2482.50 | - | worse, within noise (66% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.20 | -9.08 | - | worse, within noise (46% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.29 | 0.13 | 0.00 | worse, within noise (88% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.02 | 0.00 | ok |
| wiped bomber runs | 0.70 | 0.56 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.12 | 0.00 | ok |
| army stuck /10min/1k army | 3.15 | 1.74 | 0.00 | worse, within noise (88% of resamples) |
| ground given up share | 0.49 | 0.34 | 0.00 | FAIL (worse than release, 92% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.51 | -1.69 | - | worse, within noise (80% of resamples) |
| army share (neg) | 0.44 | 0.45 | - | ok |
| share of the game stalled on energy | 0.52 | 0.39 | - | FAIL (worse than release, 98% of resamples) |
| share of the game stalled on metal | 0.09 | 0.08 | - | ok |
| -log income at 20 | -5.29 | -5.52 | - | worse, within noise (83% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 3.73 | 2.96 | - | ok |
| heaviest units standing idle, longest min | 0.58 | 1.40 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| long-range cannons after the first (neg) | 0.00 | - | - | n/a |
| large sites open, seconds of income | 38.49 | 51.23 | - | ok |
| same costly building started again unpaid /10min | 2.43 | 2.15 | 0.00 | worse, within noise (51% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.98 | -14.65 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.18 | 0.19 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| games won or ahead | 0.19 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (8)** over 16 games (16 of our seats, 16 release seats); 18 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## When each loss turned (model side, `tools/armynet/loss_turn.py`, 2-minute stats, each side summed over its teams; each cell: the minute, then ours/theirs at that minute)

| seed | game | result | min | army behind for good from min | income behind from | buildings killed behind from (each: ours/theirs at that minute) |
|---|---|---|---|---|---|---|
| 1 | `s1r523-comet1-s1` | cap | 40 | - | - | - |
| 1 | `s1r523-comet1-s1swap` | L | 37 | 26 (20035/24805) | 24 (247/283) | 32 (23947/26965) |
| 2 | `s1r523-comet1-s2` | cap | 40 | 26 (21830/23215) | 30 (518/781) | 4 (100/380) never ahead |
| 2 | `s1r523-comet1-s2swap` | cap | 40 | 26 (17120/27075) | 26 (249/408) | 10 (700/746) |
| 3 | `s1r523-comet1-s3` | L | 36 | 28 (16090/28290) | 18 (131/155) | 6 (0/160) never ahead |
| 3 | `s1r523-comet1-s3swap` | cap | 40 | 8 (1770/2830) | 36 (603/722) | 6 (0/110) never ahead |
| 4 | `s1r523-comet1-s4` | L | 32 | 26 (7545/23595) | 16 (152/154) | 10 (270/490) |
| 4 | `s1r523-comet1-s4swap` | L | 31 | 10 (1720/3070) | 20 (123/210) | 4 (0/50) never ahead |
| 5 | `s1r523-comet1-s5` | cap | 40 | - | - | - |
| 5 | `s1r523-comet1-s5swap` | cap | 40 | - | - | 10 (345/360) |
| 6 | `s1r523-comet1-s6` | L | 26 | 4 (270/540) | 14 (100/130) | 10 (515/2025) |
| 6 | `s1r523-comet1-s6swap` | L | 35 | 20 (9260/13030) | 14 (82/101) | 4 (100/160) never ahead |
| 7 | `s1r523-comet1-s7` | L | 30 | 22 (7230/10915) | 8 (66/74) | 10 (210/590) never ahead |
| 7 | `s1r523-comet1-s7swap` | L | 27 | 2 (240/270) never ahead | 16 (134/176) | 14 (1917/1977) |
| 8 | `s1r523-comet1-s8` | L | 31 | 24 (11270/13855) | 16 (111/134) | 6 (630/930) never ahead |
| 8 | `s1r523-comet1-s8swap` | L | 26 | 14 (3420/3625) | 16 (67/141) | 10 (1095/1105) |
