<!-- meta {"date": "2026-12-06", "topic": "armynet", "title": "Move state arms: off, reach, all, reach plus range rule, Comet and Blitz seed 1", "games": 8, "W": 2, "L": 5, "w": 0, "l": 1, "inc20": 1.09, "verdict": ""} -->
# Move state arms: off, reach, all, reach plus range rule, Comet and Blitz seed 1

- **Date:** 2026-12-06
- **Topic:** armynet
- **Purpose:** Fable 12-06: the bridge sets hold position on units it takes (reach: range above the ground field mean; all: every held ground unit), restores on release; read drift, five types per map, Termite deaths, then counts
- **Result:** 8 games: won 2, lost 5, timeouts ahead 0, behind 1; income at 20 min x1.09 ours/theirs
- **Ours:** Apexms-lane-ms, Apexmsr-lane-msr
- **Opponents:** Apex-v0.5.23
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (8 games); Apexms-lane-ms = `ea68e61340+31b6b3804dd9` (6 games); Apexmsr-lane-msr = `ea68e61340+31b6b3804dd9` (2 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** [50, 50]; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexms:lane-ms --b Apex:v0.5.23 --per-side 1 --map Comet Catcher Remake 1.8 --minutes 40 --seed 1 --speed 4 --handicap 50,50 --sides Armada,Armada --ai-option armynet=4M --ai-option-b armynet=barb --replay --mem-game-gb 7 --write-dir matches/_engine-msa-off-comet1-s1 --out matches/msa-off-comet1-s1 --ai-option armynet_movestate=0`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | L | 26.16 | x0.56 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/msa-off-comet1-s1` |
| 1 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | l | 40.0 | x0.89 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/msa-msreach-comet1-s1` |
| 2 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | W | 16.47 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/msa-msall-comet1-s1` |
| 3 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | W | 26.83 | x6.41 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/msa-msrule-comet1-s1` |
| 4 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | L | 26.85 | x1.07 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/msa-off-blitz1-s1` |
| 5 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | L | 12.6 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/msa-msreach-blitz1-s1` |
| 6 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | L | 25.58 | x0.45 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/msa-msall-blitz1-s1` |
| 7 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | L | 12.96 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/msa-msrule-blitz1-s1` |

## The reading (traces first)

Code under test: DLL lane hist (md5 08f0ebbc) with the AI option `armynet_movestate` (0 off, 1 reach, 2 all): hold
position set when the bridge takes a ground unit, the def's default restored on every release (no orders 20 s, token
cap, hybrid release; dead units dropped). Reach = land range above the mean of the armed mobile land defs reachable from
a commander's build tree (not builders or commanders), logged once: 536 over 75 defs on Comet, 631 over 103 on Blitz.
(The first build took that mean over every def, ships, scavengers and raptors included: 1,996, which no unit cleared; it
was rebuilt and two part-played games were deleted.) Helper native-m5 (md5 263d8bcc): a unit outranges a threat only if
its range > real reach + threat speed x 2 s + 50, and while the rule owns a unit the model's order for it is dropped;
parity with serve 0 of 600 orders files on, off and hybrid; place_test 0 bad. Slots Apexms (off/reach/all by the option)
and Apexmsr (reach + `--range-stop`), copies of the rs slots with only DLL and helper swapped. Order sources logged.
Traces, drift and death reads: `runtime/armynet/msa-traces/`, `runtime/armynet/drift-msa.txt`.

1. **The counters.** Units set to hold position: Comet reach 76, all 35, reach+rule 60; Blitz reach 2, all 251,
   reach+rule 3. Restores 0 in every game: no release path fired (the model never went 20 s without orders, no token
   cap, no hybrid), so a held unit kept hold position until it died. On Blitz, a 13-minute T1 game, the reach form held
   almost nothing: every T1 ground type is under the mean (Hammer 380, Rocko 475, Warrior 380). Reach on Blitz is the
   off arm.
2. **Drift is small in every arm, off included.** Measured from the recording: a stretch runs from when a unit's engine
   command takes a new point until the next new point (a re-sent order to the same point does not cut it; idle and
   attack samples stay in it). Per stretch, the largest walk back away from its closest approach to the point, and the
   share of stretches where that exceeds 200:

   | game | excursion, short | walked off >200, short | excursion, reach | walked off, reach |
   |---|---|---|---|---|
   | earlier off, Comet (rsc) | 6.4 | 0.7% | 9.2 | 1.5% |
   | off, Comet | 2.6 | 0.2% | 16.3 | 3.2% |
   | reach, Comet | 6.0 | 0.5% | 3.8 | 0.1% |
   | all, Comet | 0.4 | 0.0% | 0.1 | 0.0% |
   | reach + rule, Comet | 9.6 | 0.9% | 5.7 | 0.1% |
   | earlier off, Blitz (rsc) | 7.8 | 1.4% | 3.1 | 0.0% |
   | off, Blitz | 9.7 | 1.7% | 2.5 | 0.0% |
   | reach, Blitz | 7.4 | 0.7% | 1.9 | 0.0% |
   | all, Blitz | 2.7 | 0.0% | 2.5 | 0.0% |
   | reach + rule, Blitz | 7.4 | 0.9% | 2.5 | 0.0% |

   Hold position does what it is for: reach units on Comet 16.3 off vs 3.8 under reach; every class near zero under all.
   But between-order drift was never large: the model re-points a unit every few seconds (a stretch lasts 6.5 s on
   average), so there is little time to walk. The first form of this measure, cut at the logged order frame, read
   500-1,000 elmos a minute; it was measuring from the previous order's point (the engine shows an order one or two
   samples after the log) and is withdrawn.
3. **The same five types per map** (the costliest armed ground types that died in all four arms; Comet: armwar, armrock,
   armpw, armham, armfast; Blitz: cortermite, armwar, corcan, corhal, corpyro; `msa-traces/<arm>-<map>.txt`). Of the 40 traced
   deaths, 39 came inside the killer's real reach in the trace: 38 on a move, fight or attack command, one standing idle
   (a Rocko in the reach arm, Comet, which a Fatboy walked up to). In 26 the order's point itself lay inside the killer's
   reach: hold position does not stop a unit walking to its point. Two units cleared their killer's reach (Rockos killed by a light laser tower in all and reach+rule, 462 vs 475, sent to
   a point 269 from it). The five types are short-range, so only the all arm held them; their deaths read the same
   there as off.
4. **Termites (Blitz): the army's verdict.** Termite deaths: off 23, reach 16, all 11, reach+rule 10 (games of 27, 13,
   26, 13 minutes), most to Warriors (real reach on a Termite 488 vs its 420), most "could have outrun it" (off 19 of 23,
   reach 12 of 16, all 8 of 11, reach+rule 4 of 10). They are faster than the Warrior (92 vs 60) and were sent or
   stayed inside its reach; neither move state nor the range rule (which leaves a unit that does not outrange to the
   model) acts on them. Slow units killed by faster ones that they outranged ("outranged it, died inside its reach"):
   5.5k off, 11.0k reach, 0.2k all, 0.8k reach+rule on Comet; 9.9k, 5.1k, 17.0k (9 Penetrators), 6.4k on Blitz.
   As on the earlier page, these are the model's cover and approach, not the rule's.
5. **Where the hold shows.** Comet all and reach+rule are both wins with turret deaths the largest share (57 and 180
   units, 60-61% of the metal lost): the army stood at hold position under or next to enemy towers it had walked to. One
   game each; a pattern to watch, not a finding.

## Sent into a covered point: seen or not (Fable 12-06)

`runtime/armynet/msa-traces/known-at-order.txt`. For each traced death, the engine command it was on when it came
inside the killer's real reach, taken from that command's start (the run of the same command and point): its point
against the killer's position then, and whether our seat knew the killer then (a unit seen in the reader's memory
window before, a building seen at any time before). The point lay inside the killer's reach at the command's start in
23 of 39 (26 when measured with the killer's position at entry: three killers walked in after the order).

| | count | killer known at the order | move (known) | attack on a target (known) | fight (known) |
|---|---|---|---|---|---|
| victim outranged the killer (raw range) | 7 | 2 | 3 (2) | 3 (0) | 1 (0) |
| victim did not | 16 | 9 | 12 (6) | 4 (3) | 0 |

11 of the 23 went to a point the seat could see (or remembered) was covered; 12 to a killer never seen before the order.
The three outranging attack orders are Termites attacking a target with an unseen Warrior near it.

Cases to watch (our seat is team 0, the first seat):
- `matches/msa-msall-comet1-s1`, armham #629, 9:43-10:13: the model walked a Hammer for 25 s to a point about 300 from
  a Warrior it had in sight, inside the Warrior's range though its own gun reaches further, and it died in the duel.
- `matches/msa-off-blitz1-s1`, armwar #17727, 4:09-4:16: after an idle moment the model moved a Warrior to a point 93
  elmos from a Legion gatling tank it had seen just before (range 525 to its 380); it walked straight onto it and died.

## Win and loss (last)

| map | off | reach | all | reach + rule |
|---|---|---|---|---|
| Comet | loss 26 min | timelimit 40 min | win 16 min | win 27 min |
| Blitz | loss 27 min | loss 13 min | loss 26 min | loss 13 min |

One game per cell; nothing here separates the arms from seed noise.

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.38 | 4.37 | - | ok |
| t2->4th moho (min) | 4.82 | 6.95 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.22 | 0.00 | 0.00 | worse, within noise (59% of resamples) |
| adv plant frame x | 2.35 | 3.11 | 1.50 | ok, short of aim |
| near-done /10k built | 0.23 | 0.90 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.12 | 0.00 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.25 | 1.00 | 0.00 | ok, short of aim |
| base lost /covered min | 12.50 | 1045.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.92 | 2.58 | - | ok |
| no t2 by minute 20 | 0.20 | 0.20 | - | ok |
| frozen minutes | 0.00 | 0.25 | 0.00 | ok |
| com minutes on their half | 1.00 | 0.06 | - | worse, within noise (78% of resamples) |
| com lost on their half | 0.12 | 0.00 | 0.00 | worse, within noise (60% of resamples) |
| mex lost to ticks by 10 min | 0.12 | 0.50 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 29.75 | 12.94 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -23.12 | -34.73 | - | FAIL (worse than release, 94% of resamples) |
| their army / ours, 8-12 min | 0.68 | 0.78 | - | ok |
| lost per killed | 2.90 | 0.53 | - | FAIL (worse than release, 91% of resamples) |
| reclaimed / killed (neg) | -0.05 | -0.07 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -12.00 | -15.50 | - | FAIL (worse than release, 97% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.02 | 0.00 | worse, within noise (53% of resamples) |
| army lost outgunned | 0.33 | 0.46 | - | ok |
| army joins fights late | 0.35 | 0.25 | - | worse, within noise (84% of resamples) |
| buildings killed with the commander away | 0.86 | 0.83 | - | ok |
| buildings killed unanswered | 0.22 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.20 | 0.21 | 0.00 | ok, short of aim |
| army off the line | 0.02 | 0.03 | - | ok |
| minutes without a land lab | 0.00 | 0.15 | 0.00 | ok |
| army when the advanced lab starts (neg) | -2540.00 | -1790.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.07 | -8.35 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.47 | 0.38 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.48 | 0.00 | ok |
| wiped bomber runs | 0.76 | 0.46 | 0.00 | worse, within noise (88% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.47 | 7.92 | 0.00 | ok, short of aim |
| ground given up share | 0.37 | 0.29 | 0.00 | worse, within noise (61% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.47 | -1.29 | - | ok |
| army share (neg) | 0.53 | 0.56 | - | worse, within noise (54% of resamples) |
| share of the game stalled on energy | 0.41 | 0.54 | - | ok |
| share of the game stalled on metal | 0.26 | 0.35 | - | ok |
| -log income at 20 | -5.41 | -5.63 | - | worse, within noise (51% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 3.62 | 5.42 | - | ok |
| heaviest units standing idle, longest min | 2.17 | 0.33 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.25 | 0.12 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.25 | 0.00 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 27.19 | 23.67 | - | ok |
| same costly building started again unpaid /10min | 1.38 | 1.11 | 0.00 | worse, within noise (49% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.48 | -3.87 | - | ok |
| largest unit type, share of army metal | 0.27 | 0.47 | - | ok |
| standout share of army (neg) | 0.28 | 0.06 | - | ok |
| metal lost to shorter-ranged killers /10min | 5401.25 | 2198.72 | 0.00 | FAIL (worse than release, 90% of resamples) |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (6)** over 8 games (8 of our seats, 8 release seats); 22 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
