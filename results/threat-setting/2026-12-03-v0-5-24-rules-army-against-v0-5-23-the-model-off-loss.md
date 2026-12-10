<!-- meta {"date": "2026-12-03", "topic": "threat-setting", "title": "v0.5.24 rules army against v0.5.23: the model-off loss", "games": 36, "W": 9, "L": 20, "w": 4, "l": 3, "inc20": 0.78, "verdict": "9-20 with 4-3 timeouts on the PC. The one difference that acts with the model off is behaviour.json thr_mod. The Mac's bisect (16 games per arm): as is 3-9-4; all four parts restored 10-4-2; attack 0.25-0.3 kept with defence, mobile and static restored 9-5-2, which ships in rc7"} -->
# v0.5.24 rules army against v0.5.23: the model-off loss

- **Date:** 2026-12-03
- **Topic:** threat-setting
- **Purpose:** Why v0.5.24 with the army model off (BARb mode, explicit or default) lost to v0.5.23 on stock Comet 1v1 +50: three PC batches (r24 rc5 armynet=barb, rec524 rc6 default, rep524 rc6 barb and default interleaved), the full difference list, and the Mac's bisect of behaviour.json thr_mod against the played v0.5.23
- **Result:** 36 games: won 9, lost 20, timeouts ahead 4, behind 3; income at 20 min x0.78 ours/theirs
- **Verdict:** 9-20 with 4-3 timeouts on the PC. The one difference that acts with the model off is behaviour.json thr_mod. The Mac's bisect (16 games per arm): as is 3-9-4; all four parts restored 10-4-2; attack 0.25-0.3 kept with defence, mobile and static restored 9-5-2, which ships in rc7
- **Ours:** Apexarmynet-lane-armynet, Apexblitz2-lane-blitz2, Apexgym3-lane-gym3, Apexhist-lane-hist
- **Opponents:** Apex-v0.5.23
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (36 games); Apexarmynet-lane-armynet = `ea68e61340+488f869dd3be` (7 games); Apexarmynet-lane-armynet = `ea68e61340+a2a689e4ffab` (2 games); Apexblitz2-lane-blitz2 = `ea68e61340+02bf5eb85955` (2 games); Apexblitz2-lane-blitz2 = `ea68e61340+488f869dd3be` (7 games); Apexgym3-lane-gym3 = `ea68e61340+488f869dd3be` (8 games); Apexgym3-lane-gym3 = `ea68e61340+a2a689e4ffab` (3 games); Apexhist-lane-hist = `ea68e61340+02bf5eb85955` (1 games); Apexhist-lane-hist = `ea68e61340+488f869dd3be` (6 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** [50, 50]; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgym3:lane-gym3 --b Apex:v0.5.23 --per-side 1 --map Comet Catcher Remake 1.8 --minutes 40 --seed 1 --speed 4 --handicap 50,50 --sides Armada,Armada --ai-option armynet=barb --out matches/r24-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | W | 26.36 | x1.63 | d3bfae73d3+48ed861f3b3c, ea68e61340+a2a689e4ffab | `matches/r24-s1` |
| 1 | Comet Catcher Remake 1.8 | Armada | 1 | 1 | L | 27.66 | x0.45 | d3bfae73d3+48ed861f3b3c, ea68e61340+02bf5eb85955 | `matches/r24-s1swap` |
| 2 | Comet Catcher Remake 1.8 | Cortex | 2 | 0 | w | 40.0 | x1.48 | d3bfae73d3+48ed861f3b3c, ea68e61340+a2a689e4ffab | `matches/r24-s2` |
| 3 | Comet Catcher Remake 1.8 | Cortex | 2 | 1 | w | 40.0 | x1.02 | d3bfae73d3+48ed861f3b3c, ea68e61340+02bf5eb85955 | `matches/r24-s2swap` |
| 4 | Comet Catcher Remake 1.8 | Armada | 3 | 0 | W | 18.73 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+a2a689e4ffab | `matches/r24-s3` |
| 5 | Comet Catcher Remake 1.8 | Armada | 3 | 1 | W | 27.12 | x1.99 | d3bfae73d3+48ed861f3b3c, ea68e61340+02bf5eb85955 | `matches/r24-s3swap` |
| 6 | Comet Catcher Remake 1.8 | Cortex | 4 | 0 | W | 31.97 | x3.60 | d3bfae73d3+48ed861f3b3c, ea68e61340+a2a689e4ffab | `matches/r24-s4` |
| 7 | Comet Catcher Remake 1.8 | Cortex | 4 | 1 | L | 25.62 | x0.34 | d3bfae73d3+48ed861f3b3c, ea68e61340+a2a689e4ffab | `matches/r24-s4swap` |
| 8 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | l | 40.0 | x1.29 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rec524-s1` |
| 9 | Comet Catcher Remake 1.8 | Armada | 1 | 1 | L | 33.94 | x0.48 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rec524-s1swap` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 2 | 0 | w | 40.0 | x1.18 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rec524-s2` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 2 | 1 | L | 25.5 | x0.18 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rec524-s2swap` |
| 12 | Comet Catcher Remake 1.8 | Armada | 3 | 0 | L | 39.66 | x0.51 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rec524-s3` |
| 13 | Comet Catcher Remake 1.8 | Armada | 3 | 1 | L | 28.12 | x0.59 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rec524-s3swap` |
| 14 | Comet Catcher Remake 1.8 | Cortex | 4 | 0 | L | 31.64 | x0.51 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rec524-s4` |
| 15 | Comet Catcher Remake 1.8 | Cortex | 4 | 1 | L | 27.15 | x0.38 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rec524-s4swap` |
| 16 | Comet Catcher Remake 1.8 | Armada | 5 | 0 | l | 40.0 | x0.47 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rec524-s5` |
| 17 | Comet Catcher Remake 1.8 | Armada | 5 | 1 | L | 37.55 | x0.81 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rec524-s5swap` |
| 18 | Comet Catcher Remake 1.8 | Cortex | 6 | 0 | L | 17.83 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rec524-s6` |
| 19 | Comet Catcher Remake 1.8 | Cortex | 6 | 1 | L | 26.88 | x0.43 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rec524-s6swap` |
| 20 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | L | 27.68 | x0.41 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rep524-barb-s1` |
| 21 | Comet Catcher Remake 1.8 | Armada | 1 | 1 | L | 34.09 | x0.40 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rep524-barb-s1swap` |
| 22 | Comet Catcher Remake 1.8 | Cortex | 2 | 0 | L | 31.73 | x0.41 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rep524-barb-s2` |
| 23 | Comet Catcher Remake 1.8 | Cortex | 2 | 1 | L | 37.74 | x0.82 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rep524-barb-s2swap` |
| 24 | Comet Catcher Remake 1.8 | Armada | 3 | 0 | L | 26.16 | x0.31 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rep524-barb-s3` |
| 25 | Comet Catcher Remake 1.8 | Armada | 3 | 1 | L | 29.81 | x0.26 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rep524-barb-s3swap` |
| 26 | Comet Catcher Remake 1.8 | Cortex | 4 | 0 | W | 37.71 | x1.05 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rep524-barb-s4` |
| 27 | Comet Catcher Remake 1.8 | Cortex | 4 | 1 | W | 34.57 | x1.19 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rep524-barb-s4swap` |
| 28 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | l | 40.0 | x0.93 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rep524-default-s1` |
| 29 | Comet Catcher Remake 1.8 | Armada | 1 | 1 | L | 31.0 | x0.54 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rep524-default-s1swap` |
| 30 | Comet Catcher Remake 1.8 | Cortex | 2 | 0 | W | 25.63 | x2.68 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rep524-default-s2` |
| 31 | Comet Catcher Remake 1.8 | Cortex | 2 | 1 | L | 25.99 | x0.38 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rep524-default-s2swap` |
| 32 | Comet Catcher Remake 1.8 | Armada | 3 | 0 | W | 23.86 | x3.19 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rep524-default-s3` |
| 33 | Comet Catcher Remake 1.8 | Armada | 3 | 1 | w | 40.0 | x2.12 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rep524-default-s3swap` |
| 34 | Comet Catcher Remake 1.8 | Cortex | 4 | 0 | W | 23.11 | x6.23 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rep524-default-s4` |
| 35 | Comet Catcher Remake 1.8 | Cortex | 4 | 1 | L | 30.67 | x0.57 | d3bfae73d3+48ed861f3b3c, ea68e61340+488f869dd3be | `matches/rep524-default-s4swap` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.45 | 2.61 | - | ok |
| t2->4th moho (min) | 5.30 | 5.18 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.41 | 0.29 | 0.00 | worse, within noise (61% of resamples) |
| adv plant frame x | 2.38 | 2.17 | 1.50 | ok, short of aim |
| near-done /10k built | 0.23 | 0.34 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 1.34 | 0.74 | 0.00 | worse, within noise (56% of resamples) |
| lone t2 con minutes | 0.51 | 0.06 | 0.00 | ok, short of aim |
| base lost /covered min | 336.00 | 33.33 | 0.00 | ok, short of aim |
| oldest plant order min | 2.88 | 2.86 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.06 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.25 | 0.44 | - | ok |
| com lost on their half | 0.00 | 0.03 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.94 | 0.64 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 19.08 | 13.31 | 0.00 | FAIL (worse than release, 96% of resamples) |
| their mex killed /10min (neg) | -16.53 | -19.26 | - | worse, within noise (68% of resamples) |
| their army / ours, 8-12 min | 0.61 | 0.76 | - | ok |
| lost per killed | 1.97 | 1.18 | - | worse, within noise (90% of resamples) |
| reclaimed / killed (neg) | -0.20 | -0.12 | - | ok |
| bare-hands minutes | 0.28 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -5.00 | -6.00 | - | worse, within noise (50% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.34 | 0.31 | - | ok |
| army joins fights late | 0.29 | 0.28 | - | ok |
| buildings killed with the commander away | 0.83 | 0.85 | - | ok |
| buildings killed unanswered | 0.13 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.17 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.02 | - | ok |
| minutes without a land lab | 0.07 | 0.00 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1940.00 | -1307.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.80 | -9.31 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.29 | 0.22 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.28 | 0.00 | ok |
| wiped bomber runs | 0.48 | 0.45 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.03 | 0.00 | 0.00 | ok, short of aim |
| army stuck /10min/1k army | 5.25 | 2.32 | 0.00 | FAIL (worse than release, 98% of resamples) |
| ground given up share | 0.36 | 0.33 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.51 | -1.50 | - | ok |
| army share (neg) | 0.46 | 0.41 | - | ok |
| share of the game stalled on energy | 0.54 | 0.47 | - | worse, within noise (68% of resamples) |
| share of the game stalled on metal | 0.14 | 0.10 | - | ok |
| -log income at 20 | -4.93 | -5.41 | - | worse, within noise (81% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 5.14 | 4.54 | - | ok |
| own advanced lab before min 8, team game | - | - | - | n/a |
| long-range cannons after the first (neg) | 0.00 | 0.00 | - | ok |
| large sites open, seconds of income | 37.56 | 47.28 | - | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -7.92 | -13.44 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.21 | 0.20 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| games won or ahead | 0.36 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (4)** over 36 games (36 of our seats, 36 release seats); 20 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## What the three PC batches are

All three batches use the lanes against the installed Apex/v0.5.23. That copy is ai/v0.5.23's working tree: the
release plus the four randomizer-fix files. ai/v0.5.24 carries the same four files byte for byte.

| batch | our DLL | lanes | option on our seat | result |
|---|---|---|---|---|
| r24 | rc5 a18a57e2 | staged by hand | armynet=barb | 4-2, 2-0 timeouts |
| rec524 | rc6 8cc002f4 | deploy --from v0.5.24 | none (default barb) | 0-9, 2-1 |
| rep524 barb | rc6 | the same, interleaved | armynet=barb | 2-6 |
| rep524 default | rc6 | the same, interleaved | none | 3-3, 1-1 |

The explicit option and the default lose alike, so there is no default-path bug. The free checks found the opponent
and settings identical in every batch: md5 of both v0.5.23 copies, start scripts, the first 57 s of build order, no
bridge, sim speed 3.4 in all.

## Every difference between the two trees with the model off

`runtime/armynet/v0524-vs-v0523-model-off.md` has the full list. Only one difference acts:

- behaviour.json `quota.thr_mod`:
  - attack 1.0 to 0.25-0.3 (attack margin 0.8/mod);
  - defence 1.0 to 0.3-0.5;
  - mobile 1.05 to 1.0, static 1.2 to 1.0 (enemy threat and group influence).
  - `apex: attack-mod`: ours 0.25 all game in all 36, v0.5.23 at 1.00.
- Inert:
  - TUNE_AIR_ARMY_CELLS (added, off);
  - the air rosters through `Commanded()` (the same lists with nothing held);
  - CmdClearMoveTo (the same engine order, options 0);
  - the C++ held gate, UnitMoveFailed, BombTask army cells and the bridge bookkeeping.
  - `leak=0` on all 2,271 `stockarmy-stat` lines, both seats.

## First 12 minutes (`tools/armynet/first12.py`, 36 games)

| at 12 min | ours | v0.5.23 | games ours higher |
|---|---|---|---|
| army metal | 8.9k | 8.6k | 18/36 |
| army share of metal built | .45 | .43 | 21/36 |
| extractors | 26 | 30 | 11/36 |
| metal income | 75 | 91 | 13/36 |
| kills / losses | .62 | .97 | 12/36 |
| first enemy mobile killed (s) | 291 | 173 | ours later in 32/36 |

- Even at minute 4.
- Ours loses the early trades, then the expansions; it neither buys less army nor stalls more.

## Bombers, aircraft and raiders (`tools/armynet/airraid.py`, 36 games)

The attack setting also sets the threat margin of raid, scout and bomb tasks: 0.75/mod for raids and 2.0/mod for
bombs, so at 0.25 a bomber accepts about 8x the threat. Metal lost per metal killed, pooled; "ours better" counts the
games where our ratio was lower:

| class | ours | v0.5.23 | ours better |
|---|---|---|---|
| armed aircraft | 3.85 | 2.75 | 9/32 |
| bombers | 2.36 | 1.80 | 10/32 |
| raiders | 1.05 | 0.92 | 14/36 |

These games ran with all four thr_mod parts lowered (arm X). rc7's record batch repeats this read at attack 0.25 alone.

## The Mac's bisect

Native arm64. 16 interleaved games per arm against the played v0.5.23, seeds 1-6 both seatings.

| arm | thr_mod | result |
|---|---|---|
| X, as is | attack 0.25-0.3, defence 0.3-0.5, mobile 1.0, static 1.0 | 3-9-4 |
| A | all four at v0.5.23's | 10-4-2 |
| B | attack 0.25-0.3; defence 1.0, mobile 1.05, static 1.2 | 9-5-2 |

B keeps his decided attack setting and ships in rc7. Lowering defence, mobile and static together with attack was the
loss.
