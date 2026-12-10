<!-- meta {"date": "2026-12-08", "topic": "legion-air", "title": "Score reads (apex_score_read) paired first look, 3 factions", "games": 24, "W": 14, "L": 1, "w": 9, "l": 0, "inc20": 4.37, "verdict": "first look, not a verdict: nothing broken; air share of army metal rose in all three factions with the arm (Armada 0.08->0.12, Cortex 0.07->0.15, Legion 0.04->0.07); Legion lost one game with the arm"} -->
# Score reads (apex_score_read) paired first look, 3 factions

- **Date:** 2026-12-08
- **Topic:** legion-air
- **Game build tested:** test-32018-ad135b9 (BAR.sdd synced 11-21) | **his lobby's build:** test-32189-2da8472 (his newest demo, 12-09)
- **Purpose:** L57: the unit score reads damage-only reach, one volley as alpha and an aircraft's sweep per pass (apex_score_read 1) against today's reads (0). Comet Catcher 1v1 v BARb of the same faction, +80 v +80, 25 min, seeds 1-4 per faction per arm, apex_air_yield 0, hist DLL; recordings build on the other 2 engines
- **Result:** 24 games: won 14, lost 1, timeouts ahead 9, behind 0; income at 20 min x4.37 ours/theirs
- **Verdict:** first look, not a verdict: nothing broken; air share of army metal rose in all three factions with the arm (Armada 0.08->0.12, Cortex 0.07->0.15, Legion 0.04->0.07); Legion lost one game with the arm
- **Ours:** Apexhist-lane-hist-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexhist-lane-hist-standard = `ea68e61340+e7c872760ee7` (24 games); BARb-stable-hard = `?` (24 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** [80, 80]; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 25 --seed 1 --sides Armada,Armada --handicap 80,80 --modoption apex_score_read=0 --modoption apex_air_yield=0 --out C:\Users\apexe\WebstormProjects\bar-ai\matches\l57-read0-arm-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | w | 25.0 | x1.19 | ?, ea68e61340+e7c872760ee7 | `matches/l57-read0-arm-s1` |
| 1 | Comet Catcher Remake 1.8 | Armada | 2 | 0 | w | 25.0 | x3.40 | ?, ea68e61340+e7c872760ee7 | `matches/l57-read0-arm-s2` |
| 2 | Comet Catcher Remake 1.8 | Armada | 3 | 0 | w | 25.0 | x3.30 | ?, ea68e61340+e7c872760ee7 | `matches/l57-read0-arm-s3` |
| 3 | Comet Catcher Remake 1.8 | Armada | 4 | 0 | w | 25.0 | x4.41 | ?, ea68e61340+e7c872760ee7 | `matches/l57-read0-arm-s4` |
| 4 | Comet Catcher Remake 1.8 | Cortex | 1 | 0 | W | 10.38 | - | ?, ea68e61340+e7c872760ee7 | `matches/l57-read0-cor-s1` |
| 5 | Comet Catcher Remake 1.8 | Cortex | 2 | 0 | w | 25.0 | x2.36 | ?, ea68e61340+e7c872760ee7 | `matches/l57-read0-cor-s2` |
| 6 | Comet Catcher Remake 1.8 | Cortex | 3 | 0 | W | 24.72 | x9.42 | ?, ea68e61340+e7c872760ee7 | `matches/l57-read0-cor-s3` |
| 7 | Comet Catcher Remake 1.8 | Cortex | 4 | 0 | W | 10.81 | - | ?, ea68e61340+e7c872760ee7 | `matches/l57-read0-cor-s4` |
| 8 | Comet Catcher Remake 1.8 | Legion | 1 | 0 | W | 20.15 | x6.04 | ?, ea68e61340+e7c872760ee7 | `matches/l57-read0-leg-s1` |
| 9 | Comet Catcher Remake 1.8 | Legion | 2 | 0 | W | 18.12 | - | ?, ea68e61340+e7c872760ee7 | `matches/l57-read0-leg-s2` |
| 10 | Comet Catcher Remake 1.8 | Legion | 3 | 0 | W | 13.54 | - | ?, ea68e61340+e7c872760ee7 | `matches/l57-read0-leg-s3` |
| 11 | Comet Catcher Remake 1.8 | Legion | 4 | 0 | W | 15.05 | - | ?, ea68e61340+e7c872760ee7 | `matches/l57-read0-leg-s4` |
| 12 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | w | 25.0 | x1.31 | ?, ea68e61340+e7c872760ee7 | `matches/l57-read1-arm-s1` |
| 13 | Comet Catcher Remake 1.8 | Armada | 2 | 0 | W | 20.54 | x19.48 | ?, ea68e61340+e7c872760ee7 | `matches/l57-read1-arm-s2` |
| 14 | Comet Catcher Remake 1.8 | Armada | 3 | 0 | w | 25.0 | x3.28 | ?, ea68e61340+e7c872760ee7 | `matches/l57-read1-arm-s3` |
| 15 | Comet Catcher Remake 1.8 | Armada | 4 | 0 | W | 21.37 | x3.78 | ?, ea68e61340+e7c872760ee7 | `matches/l57-read1-arm-s4` |
| 16 | Comet Catcher Remake 1.8 | Cortex | 1 | 0 | W | 23.69 | x2.17 | ?, ea68e61340+e7c872760ee7 | `matches/l57-read1-cor-s1` |
| 17 | Comet Catcher Remake 1.8 | Cortex | 2 | 0 | W | 19.03 | - | ?, ea68e61340+e7c872760ee7 | `matches/l57-read1-cor-s2` |
| 18 | Comet Catcher Remake 1.8 | Cortex | 3 | 0 | W | 23.21 | x13.66 | ?, ea68e61340+e7c872760ee7 | `matches/l57-read1-cor-s3` |
| 19 | Comet Catcher Remake 1.8 | Cortex | 4 | 0 | w | 25.0 | x6.66 | ?, ea68e61340+e7c872760ee7 | `matches/l57-read1-cor-s4` |
| 20 | Comet Catcher Remake 1.8 | Legion | 1 | 0 | W | 24.73 | x4.88 | ?, ea68e61340+e7c872760ee7 | `matches/l57-read1-leg-s1` |
| 21 | Comet Catcher Remake 1.8 | Legion | 2 | 0 | w | 25.0 | x7.35 | ?, ea68e61340+e7c872760ee7 | `matches/l57-read1-leg-s2` |
| 22 | Comet Catcher Remake 1.8 | Legion | 3 | 0 | W | 18.09 | - | ?, ea68e61340+e7c872760ee7 | `matches/l57-read1-leg-s3` |
| 23 | Comet Catcher Remake 1.8 | Legion | 4 | 0 | L | 13.2 | - | ?, ea68e61340+e7c872760ee7 | `matches/l57-read1-leg-s4` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.24 | 8.41 | - | ok |
| t2->4th moho (min) | 4.32 | 8.41 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.30 | - | 0.00 | n/a |
| adv plant frame x | 2.13 | - | 1.50 | n/a |
| near-done /10k built | 0.60 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.62 | 0.00 | 0.00 | worse, within noise (73% of resamples) |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 12.50 | - | 0.00 | n/a |
| oldest plant order min | 1.86 | - | - | n/a |
| no t2 by minute 20 | 0.00 | 0.19 | - | ok |
| frozen minutes | 0.00 | 0.25 | 0.00 | ok |
| com minutes on their half | 0.25 | 0.00 | - | ok |
| com lost on their half | 0.04 | 0.00 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 0.96 | 0.00 | 0.00 | worse, within noise (90% of resamples) |
| raider repeat kills /10min | 3.81 | 4.53 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -6.48 | -7.31 | - | ok |
| their army / ours, 8-12 min | 0.28 | - | - | n/a |
| lost per killed | 1.26 | 1.46 | - | ok |
| reclaimed / killed (neg) | -0.22 | -0.06 | - | ok |
| bare-hands minutes | 0.00 | 0.08 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.00 | 0.00 | ok, short of aim |
| army lost outgunned | 0.24 | 0.52 | - | ok |
| army joins fights late | 0.27 | 0.25 | - | ok |
| adv air plant wanted, unbuilt min | 0.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.85 | - | - | n/a |
| buildings killed unanswered | 0.11 | 0.11 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.33 | 0.08 | 0.00 | FAIL (worse than release, 97% of resamples) |
| army off the line | 0.01 | 0.01 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -1770.00 | -3135.00 | - | worse, within noise (90% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -10.60 | -12.99 | - | FAIL (worse than release, 92% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.14 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 1.75 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.33 | - | 0.00 | n/a |
| runs turned back | 0.07 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 8.97 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.26 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.47 | -1.54 | - | ok |
| army share (neg) | 0.46 | 0.40 | - | ok |
| share of the game stalled on energy | 0.17 | 0.22 | - | ok |
| share of the game stalled on metal | 0.12 | 0.09 | - | ok |
| -log income at 20 | -5.74 | -4.24 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.17 | 0.00 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.54 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 30.67 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| same costly building started again unpaid /10min | 1.48 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.11 | -1.48 | - | ok |
| largest unit type, share of army metal | 0.22 | 0.34 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 991.67 | 707.29 | 0.00 | worse, within noise (50% of resamples) |
| games won or ahead | 0.96 | 0.50 | - | ok |

Contract: **FAIL (5)** over 24 games (24 of our seats, 24 release seats); 13 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## By faction and arm (team 0 = our seat; arm 0 = today's reads, arm 1 = apex_score_read=1)

The contract table above pools both arms against BARb's seats. Minute-20 rows are over the games still running then.
"Time" = time limit; ahead / even from review.py (leading on both metal and kills, or no clear leader).

| | Armada 0 | Armada 1 | Cortex 0 | Cortex 1 | Legion 0 | Legion 1 |
|---|---|---|---|---|---|---|
| results | 4 time (3 ahead, 1 even) | 2 W, 2 time (1 ahead, 1 even) | 3 W, 1 time (even) | 3 W, 1 time (ahead) | 4 W | 2 W, 1 time (ahead), 1 L |
| air share of army metal, whole game / by min 20 | 0.081 / 0.049 | 0.121 / 0.089 | 0.069 / 0.047 | 0.145 / 0.089 | 0.037 / 0.039 | 0.067 / 0.042 |
| sea share | 0 | 0 | 0 | 0 | 0 | 0 |
| ground standing min 10 | 2,184 | 2,297 | 2,462 | 2,175 | 3,992 | 2,802 |
| ground standing min 20 | 13,911 (4) | 17,391 (4) | 18,687 (2) | 19,873 (3) | 34,525 (1) | 28,899 (2) |
| air standing min 20 | 916 | 2,119 | 1,794 | 2,387 | 2,270 | 1,655 |
| games that flew; first aircraft (mean min) | 3 of 4; 18.5 | 4 of 4; 17.0 | 2 of 4; 18.1 | 4 of 4; 17.0 | 3 of 4; 14.3 | 2 of 4; 16.7 |
| five most built (count) | armflea 349, armpw 164, armfav 127, armthund 115, armham 101 | armpw 311, armfav 201, armflea 134, armham 92, armthund 90 | corak 294, corfav 150, corstorm 89, corshad 82, corthud 78 | corak 791, corshad 170, corstorm 152, corthud 138, corveng 104 | leggob 253, leglob 100, legcen 56, legkark 41, legfig 34 | leggob 239, legmos 147, leglob 78, legfig 73, legcen 58 |
| contract: one-way aircraft share | 0.00 ok | 0.00 ok | 0.00 ok | 0.00 ok | 0.01 ok | 0.01 ok |
| contract: armed units priced with no power | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 |

Loss turn: Legion arm 1 seed 4 (13.2 min, commander-death end, wiped out). Army behind from minute 12 (2,640 v
3,040), buildings lost from minute 10, never ahead. Its pair (arm 0 seed 4) won at 15.1 min.

Air share of army metal rose with the arm in every faction. The bombers' volley alpha (armthund, corshad 5x) and
the reach term lift aircraft; legmos went from outside the top five to 147 built (125 of them in seed 1). Four seeds a
faction cannot separate these from noise; this is a first look for direction and breakage.

## Standing (L58)

Direction only: with the arm on, air rose as a share of army metal in all three factions, and Legion's ground army at
minute 10 fell. No more games on this arm. `apex_score_read` stays 0 until he decides on the record redesign
(`issues/legion-air-martyrs-not-mosquitos.md`, "The record multiplier stacks on the stat score").
