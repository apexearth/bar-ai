<!-- meta {"date": "2026-12-05", "topic": "armynet", "title": "Battle Blitz 1v1 control: lane hist with the rules army (armynet=barb) against v0.5.23", "games": 8, "W": 1, "L": 7, "w": 0, "l": 0, "inc20": 0.79, "verdict": "Lane hist with the rules army won 1 of 8 (the model lost all 8 on these seeds), so the lane itself loses Blitz to v0.5.23, mostly late (losses at 9-29 min). But the early fights are the model's: in minutes 4-8 the rules army in lane hist traded 1.64 and 1.52 metal killed per metal lost, the model 0.66 and 0.93 on the same seeds, and the control's army stayed level with v0.5.23's to minute 10."} -->
# Battle Blitz 1v1 control: lane hist with the rules army (armynet=barb) against v0.5.23

- **Date:** 2026-12-05
- **Topic:** armynet
- **Purpose:** Fable 12-05: the control for the s1r523 Blitz 0-16 page. Same lane, maps, mode, seeds 1-4 in both seatings, +50 both, speed 4; only the army setting differs (barb instead of the 4M s1-30k model). Says whether the Blitz shortfall is the model's or the lane's.
- **Result:** 8 games: won 1, lost 7, timeouts ahead 0, behind 0; income at 20 min x0.79 ours/theirs
- **Verdict:** Lane hist with the rules army won 1 of 8 (the model lost all 8 on these seeds), so the lane itself loses Blitz to v0.5.23, mostly late (losses at 9-29 min). But the early fights are the model's: in minutes 4-8 the rules army in lane hist traded 1.64 and 1.52 metal killed per metal lost, the model 0.66 and 0.93 on the same seeds, and the control's army stayed level with v0.5.23's to minute 10.
- **Ours:** Apexhist-lane-hist
- **Opponents:** Apex-v0.5.23
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (8 games); Apexhist-lane-hist = `ea68e61340+31b6b3804dd9` (8 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** [50, 50]; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist --b Apex:v0.5.23 --per-side 1 --map Comet Catcher Remake 1.8 --minutes 40 --seed 1 --speed 4 --handicap 50,50 --sides Armada,Armada --ai-option armynet=barb --ai-option-b armynet=barb --replay --mem-game-gb 7 --write-dir matches/_engine-ctlbarb-blitz1-s1 --out matches/ctlbarb-blitz1-s1 --modoption experimentallegionfaction=1 --modoption multiplier_energyconversion=0.5 --modoption multiplier_energyproduction=0.8 --modoption tweakdefs=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakdefs.b64 --modoption tweakunits=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits.b64 --modoption tweakunits1=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits1.b64 --modoption tweakunits2=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits2.b64 --modoption tweakunits3=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits3.b64 --modoption tweakunits4=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits4.b64 --modoption tweakunits5=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits5.b64 --modoption tweakunits6=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits6.b64 --modoption tweakunits7=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits7.b64 --modoption tweakunits8=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits8.b64 --modoption tweakunits9=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits9.b64`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | L | 28.59 | x0.85 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/ctlbarb-blitz1-s1` |
| 1 | Comet Catcher Remake 1.8 | Armada | 2 | 0 | L | 20.14 | x0.73 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/ctlbarb-blitz1-s2` |
| 2 | Comet Catcher Remake 1.8 | Armada | 3 | 0 | L | 11.04 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/ctlbarb-blitz1-s3` |
| 3 | Comet Catcher Remake 1.8 | Armada | 4 | 0 | L | 13.78 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/ctlbarb-blitz1-s4` |
| 4 | Comet Catcher Remake 1.8 | Armada | 1 | 1 | W | 13.63 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/ctlbarb-blitz1-s1swap` |
| 5 | Comet Catcher Remake 1.8 | Armada | 2 | 1 | L | 9.04 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/ctlbarb-blitz1-s2swap` |
| 6 | Comet Catcher Remake 1.8 | Armada | 3 | 1 | L | 16.96 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/ctlbarb-blitz1-s3swap` |
| 7 | Comet Catcher Remake 1.8 | Armada | 4 | 1 | L | 19.59 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/ctlbarb-blitz1-s4swap` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 8.06 | 9.63 | - | ok |
| t2->4th moho (min) | 8.06 | 9.63 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.00 | 0.00 | ok |
| adv plant frame x | 2.08 | - | 1.50 | n/a |
| near-done /10k built | 0.47 | 0.51 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 2.55 | 3.31 | - | ok |
| no t2 by minute 20 | 0.00 | 0.50 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.06 | 0.12 | - | worse, within noise (86% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| raider repeat kills /10min | 41.85 | 26.98 | 0.00 | FAIL (worse than release, 94% of resamples) |
| their mex killed /10min (neg) | -45.46 | -53.83 | - | worse, within noise (87% of resamples) |
| their army / ours, 8-12 min | 0.69 | 0.58 | - | ok |
| lost per killed | 2.27 | 0.60 | - | FAIL (worse than release, 95% of resamples) |
| reclaimed / killed (neg) | -0.02 | -0.01 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -24.00 | -26.00 | - | worse, within noise (52% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.52 | 0.34 | - | FAIL (worse than release, 90% of resamples) |
| army joins fights late | 0.25 | 0.27 | - | ok |
| buildings killed with the commander away | 0.77 | 0.92 | - | ok |
| buildings killed unanswered | 0.20 | 0.26 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.15 | 0.28 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.07 | - | ok |
| minutes without a land lab | 0.00 | 0.10 | 0.00 | ok |
| army when the advanced lab starts (neg) | -3377.50 | -4530.00 | - | worse, within noise (77% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -5.49 | -4.96 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.76 | 0.71 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | - | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 7.66 | 13.46 | 0.00 | ok, short of aim |
| ground given up share | 0.33 | 0.23 | 0.00 | worse, within noise (69% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.18 | -1.23 | - | ok |
| army share (neg) | 0.53 | 0.54 | - | ok |
| share of the game stalled on energy | 0.46 | 0.47 | - | ok |
| share of the game stalled on metal | 0.45 | 0.43 | - | ok |
| -log income at 20 | -5.53 | -5.76 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 1.17 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 13.29 | 16.78 | - | ok |
| same costly building started again unpaid /10min | 0.45 | 1.65 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | 0.00 | 0.00 | - | ok |
| largest unit type, share of army metal | 0.43 | 0.56 | - | ok |
| standout share of army (neg) | 0.14 | 0.11 | - | ok |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (5)** over 8 games (8 of our seats, 8 release seats); 10 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## When each loss turned (lane hist side, `tools/armynet/loss_turn.py`, 2-minute stats; each cell: the minute, then ours/theirs at that minute)

| seed | game | result | min | army behind for good from min | income behind from | buildings killed behind from (each: ours/theirs at that minute) |
|---|---|---|---|---|---|---|
| 1 | `ctlbarb-blitz1-s1` | L | 29 | - | 28 (132/317) | 6 (700/1660) |
| 1 | `ctlbarb-blitz1-s1swap` | W | 14 | - | - | - |
| 2 | `ctlbarb-blitz1-s2` | L | 20 | - | 4 (185/220) | - |
| 2 | `ctlbarb-blitz1-s2swap` | L | 9 | - | 8 (203/243) | 8 (4930/4990) |
| 3 | `ctlbarb-blitz1-s3` | L | 11 | 2 (990/1210) never ahead | 2 (47/55) never ahead | 4 (100/490) never ahead |
| 3 | `ctlbarb-blitz1-s3swap` | L | 17 | 12 (3685/5780) | 8 (173/180) | 10 (5360/14701) |
| 4 | `ctlbarb-blitz1-s4` | L | 14 | 12 (3220/6115) | 8 (191/213) | 4 (400/790) |
| 4 | `ctlbarb-blitz1-s4swap` | L | 20 | - | 4 (127/131) | 8 (3520/3880) |

## Army trade against the model on the same seeds (stats lines, summed over the 8 games; metal killed / lost by mobile units, which includes builders and the commander; army = standing army metal, mean)

| minutes | control: rules army in lane hist, ratio (army) | its v0.5.23 opponent | model (s1r523-blitz1 s1-s4), ratio (army) | its v0.5.23 opponent |
|---|---|---|---|---|
| 4-6 | 1.64 (3.2k) | 1.33 (3.0k) | 0.66 (2.6k) | 2.68 (3.3k) |
| 6-8 | 1.52 (5.4k) | 2.20 (6.1k) | 0.93 (4.9k) | 2.50 (6.5k) |
| 8-10 | 0.82 (6.1k) | 1.94 (5.9k) | 0.50 (5.6k) | 3.61 (6.4k) |
| 10-12 | 0.82 (5.7k) | 2.16 (7.3k) | 0.42 (5.2k) | 3.42 (5.3k) |
| 12-end | 0.45 (6.4k) | 3.08 (8.3k) | 0.21 (2.7k) | 7.04 (7.8k) |

The lane with the rules army wins its first fights and holds an even army to minute 10, then loses the trade; the model loses the trade from the first contact.

## Which measure falls behind first in the control's losses

The loss-turn table's early income turns (minutes 2-8) are single crossings of a noisy curve by small margins, the
same artefact as the withdrawn 12-04 reading, and are not a cause. Raw income (mInc in the periodic stats lines, lane
hist over v0.5.23, summed over the 8 games):

| minute | 2 | 4 | 6 | 8 | 10 | 12 | 14 | 16 |
|---|---|---|---|---|---|---|---|---|
| ratio | 1.44 | 1.13 | 0.87 | 0.91 | 0.83 | 0.88 | 0.61 | 0.53 |

The control is ahead on income to minute 4, within about 10% at minutes 6-12, and far behind only after minute 14,
when the games are being lost. The army stays level until minutes 10-12 and is behind for good in 3 games (from
minutes 2, 12 and 12).

## What differs between the two AIs in the control (deployed folders, engine recoil_2026.09.03)

- **Army behaviour (`config/standard/behaviour.json`):** lane hist attacks at threat 0.25-0.3, v0.5.23 at 1.0. At
  the lower value the rules army takes fights that v0.5.23's avoids. This setting stays.
- **Scripts:** 21 files differ, 324 lines. 299 of them are in `manager/air/`, behind `TUNE_AIR_ARMY_CELLS`, which is
  0 (off) in lane hist. The rest are a few lines each in `brain/yard.as`, `military/unblock.as`, `military/unstick.as`,
  `perf.as`, `stamp.as` and `tunables.as`.
- **DLL:** lane hist runs v0.5.24's stripped DLL (built 12-04 14:00, md5 cb4ffed2); v0.5.23 runs its own build (md5
  9797308). The C++ since v0.5.23 (`git diff ea68e613 -- cpp/`):
  - the army-model bridge: inactive with armynet=barb;
  - BombTask: army cells as bomber targets, only when the script sets `strike_army`, which it does not while
    `TUNE_AIR_ARMY_CELLS` is 0;
  - a unit in a player task is not unstuck by us;
  - a null-task guard in UnitControl;
  - the damage-taken counter and order-log positions (logging only).

  None of these changes the rules army on the ground. `cpp/` has changed since the DLL was built (12-04 17:34), so
  the exact source of the shipped DLL is the 12-04 14:00 build, not today's tree.

The attack-threat setting is the only difference between the two AIs that acts on the ground army. It is his
setting and is not tested here.

## Raid answer, same lane build (`tools/armynet/raid_answer.py`; the 8 games recorded and built into runtime/armynet/own-games-heldout/ctlbarb)

Lane hist's seat on Blitz seeds 1-4, both seatings, against the v0.5.23 seat, with the model's s1r523 games on the same
seeds for comparison:

| lane hist seat | minutes | stretches | time unanswered | never answered | extractors killed (in unanswered) |
|---|---|---|---|---|---|
| rules army (control) | first 8 | 24 | 0.16 | 0.29 | 212 (11) |
| model (s1-30k) | first 8 | 23 | 0.36 | 0.39 | 243 (88) |
| rules army (control) | whole game | 72 | 0.30 | 0.50 | 653 (134) |
| model (s1-30k) | whole game | 59 | 0.43 | 0.61 | 504 (147) |

In the first 8 minutes the same build with its rules army leaves raids unanswered half as long as the model does and
loses an eighth as many extractors in unanswered stretches. The early raid fault is the model's, not the lane's.

## Economy lost and what could have stopped it (`tools/armynet/side_loss.py`, metal per seat-game, Battle Blitz 1v1)

Each economy building the enemy killed. At its death minus 30 s, own army within its speed x 30 s (cap 1500) counts as
in reach. Outweighed: that metal beats the enemy army within 1000 at the death. The rest is split by whether the seat's
whole army then outweighed those attackers (yes: the army existed but stood elsewhere).

| first 8 min | lost | outweighed | smaller, army elsewhere | smaller, no army | none, army elsewhere | none, no army |
|---|---|---|---|---|---|---|
| model (s1-30k) | 17,038 | 4,427 | 6,701 | 930 | 4,759 | 222 |
| control (lane hist, rules army) | 12,785 | 4,176 | 4,273 | 0 | 4,218 | 119 |
| v0.5.23 against the model | 7,357 | 3,187 | 1,610 | 28 | 2,532 | 0 |
| v0.5.23 against the control | 12,607 | 5,369 | 4,676 | 141 | 2,420 | 0 |

The control sits between the model and v0.5.23 in the first 8 minutes, so part of the model's early loss is the lane,
not the model. Of the model's 9.7k over v0.5.23, about 7.3k died where the whole army outweighed the attackers but too
little of it was in reach. "Army elsewhere" compares the whole army with the local attackers only; that army may have
been held by the enemy's main force.
