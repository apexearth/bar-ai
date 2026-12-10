<!-- meta {"date": "2026-12-09", "topic": "air", "title": "Bomber targets priced on expected kill against expected plane loss (his 12-09 ruling), one game against the same build without it", "games": 1, "W": 0, "L": 0, "w": 0, "l": 1, "inc20": 0.66, "verdict": "Measured loser, reverted. strike_s sits at its floor of one plane in n (0.33 for a wing of 3, 0.05 for 21), so the expected loss read as nearly the whole wing and up to 207 targets were refused at once: 12 strikes against 173, enemy metal killed by our aircraft 9,552 against 79,198, buildings killed 17,017 against 138,047, aircraft lost 1,783 against 2,028. Strikes at a mobile unit short of a one-pass kill: 0 against 10 of 21. The ruling stands; it needs a survival estimate that matches what wings actually lose before it can be priced."} -->
# Bomber targets priced on expected kill against expected plane loss (his 12-09 ruling), one game against the same build without it

- **Date:** 2026-12-09
- **Topic:** air
- **Purpose:** Rules bomber task: a target that needs more passes than one is discounted by the wing's chance of surviving them, and refused when the metal it is expected to destroy is under the planes the sortie is expected to lose; survival read from the team's strike_s. Apexbomb vs Apexzair (identical but for the DLL), Supreme Isthmus 4v4 vs BARb hard, seed 3, 45 min, air on the rules.
- **Result:** 1 games: won 0, lost 0, timeouts ahead 0, behind 1; income at 20 min x0.66 ours/theirs
- **Verdict:** Measured loser, reverted. strike_s sits at its floor of one plane in n (0.33 for a wing of 3, 0.05 for 21), so the expected loss read as nearly the whole wing and up to 207 targets were refused at once: 12 strikes against 173, enemy metal killed by our aircraft 9,552 against 79,198, buildings killed 17,017 against 138,047, aircraft lost 1,783 against 2,028. Strikes at a mobile unit short of a one-pass kill: 0 against 10 of 21. The ruling stands; it needs a survival estimate that matches what wings actually lose before it can be priced.
- **Game build tested:** not recorded (1 games) | **his lobby's build:** not recorded
- **Ours:** Apexbomb-lane-bomb
- **Opponents:** BARb-stable-hard
- **Code:** Apexbomb-lane-bomb = `ea68e61340+a478b89fdd21` (1 games); BARb-stable-hard = `?` (1 games)
- **Maps:** Supreme Isthmus v2.1
- **Sides:** Armada/Cortex; **bonus:** 0; **time cap:** 45 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexbomb:lane-bomb --b BARb:stable:hard --map Supreme Isthmus v2.1 --per-side 4 --minutes 45 --speed 20 --seed 3 --replay --out matches/bk-bomb-s3`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada/Cortex | 3 | 0 | l | 45.0 | x0.66 | ?, ea68e61340+a478b89fdd21 | `matches/bk-bomb-s3` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.98 | 28.28 | - | ok |
| t2->4th moho (min) | 12.97 | 28.28 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.34 | - | 0.00 | n/a |
| adv plant frame x | 0.90 | - | 1.50 | n/a |
| near-done /10k built | 0.16 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| t2 cons given early | 2.75 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| supers before 4 moho | 2.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 158.61 | - | 0.00 | n/a |
| oldest plant order min | 3.61 | - | - | n/a |
| no t2 by minute 20 | 0.75 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 1.62 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.50 | 0.00 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 6.99 | 0.40 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -1.02 | -5.68 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.23 | - | - | n/a |
| lost per killed | 5.64 | 0.27 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.26 | -0.03 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.08 | 0.00 | ok, short of aim |
| army lost outgunned | 0.73 | 0.35 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.32 | 0.26 | - | FAIL (worse than release, 100% of resamples) |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.84 | - | - | n/a |
| buildings killed unanswered | 0.41 | 0.32 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.43 | 0.36 | 0.00 | ok, short of aim |
| army off the line | 0.07 | 0.09 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -1045.00 | -3057.50 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -20.15 | -13.01 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.18 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.57 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 4.96 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | - | 0.00 | n/a |
| aircraft handed to a ground attack | 0.00 | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| ground given up share | 0.33 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.15 | -1.75 | - | FAIL (worse than release, 100% of resamples) |
| army share (neg) | 0.52 | 0.52 | - | ok |
| share of the game stalled on energy | 0.58 | 0.55 | - | ok |
| share of the game stalled on metal | 0.55 | 0.49 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -3.77 | -4.03 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | 0.00 | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 12.91 | 29.00 | - | ok |
| heaviest units standing idle, longest min | - | 0.58 | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 2.25 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 64.40 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| same costly building started again unpaid /10min | 0.91 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.54 | 0.45 | - | ok |
| their basic towers killed /10min (neg) | -0.11 | -3.30 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.27 | 0.35 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2448.86 | 343.30 | 0.00 | FAIL (worse than release, 100% of resamples) |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (20)** over 1 games (4 of our seats, 4 release seats); 12 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
