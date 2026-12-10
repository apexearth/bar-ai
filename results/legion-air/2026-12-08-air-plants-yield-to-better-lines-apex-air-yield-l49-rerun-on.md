<!-- meta {"date": "2026-12-08", "topic": "legion-air", "title": "Air plants yield to better lines (apex_air_yield), L49 rerun on the final arm, paired 8 seeds", "games": 16, "W": 9, "L": 0, "w": 7, "l": 0, "inc20": 6.1, "verdict": "does not repeat L48: air share 0.095 -> 0.123 here against 0.092 -> 0.041 there; arm 1 ran to the time limit in 6 of 8; no loss in either arm"} -->
# Air plants yield to better lines (apex_air_yield), L49 rerun on the final arm, paired 8 seeds

- **Date:** 2026-12-08
- **Topic:** legion-air
- **Game build tested:** test-32018-ad135b9 (BAR.sdd synced 11-21) | **his lobby's build:** test-32189-2da8472 (his newest demo, 12-09)
- **Purpose:** L49: the arm as decided (air exemption (a) only; land and air plants compared on ground-hitting units with the record; water plants keep the old value; gantry terms, linealloc, lineobs and the lag cut unchanged; fac-ppc logged from the memo). Comet Catcher 1v1, Legion vs BARb Legion, +80 v +80, 25 min, seeds 1-8 per arm, hist DLL
- **Result:** 16 games: won 9, lost 0, timeouts ahead 7, behind 0; income at 20 min x6.10 ours/theirs
- **Verdict:** does not repeat L48: air share 0.095 -> 0.123 here against 0.092 -> 0.041 there; arm 1 ran to the time limit in 6 of 8; no loss in either arm
- **Ours:** Apexhist-lane-hist-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexhist-lane-hist-standard = `ea68e61340+fc0d898d1e3b` (16 games); BARb-stable-hard = `?` (16 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Legion; **bonus:** [80, 80]; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 25 --seed 1 --sides Legion,Legion --handicap 80,80 --modoption apex_air_yield=0 --out C:\Users\apexe\WebstormProjects\bar-ai\matches\l49-yield0-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Legion | 1 | 0 | w | 25.0 | x2.65 | ?, ea68e61340+fc0d898d1e3b | `matches/l49-yield0-s1` |
| 1 | Comet Catcher Remake 1.8 | Legion | 2 | 0 | W | 24.07 | x23.72 | ?, ea68e61340+fc0d898d1e3b | `matches/l49-yield0-s2` |
| 2 | Comet Catcher Remake 1.8 | Legion | 3 | 0 | W | 15.65 | - | ?, ea68e61340+fc0d898d1e3b | `matches/l49-yield0-s3` |
| 3 | Comet Catcher Remake 1.8 | Legion | 4 | 0 | W | 21.43 | x9.22 | ?, ea68e61340+fc0d898d1e3b | `matches/l49-yield0-s4` |
| 4 | Comet Catcher Remake 1.8 | Legion | 5 | 0 | W | 23.92 | x3.40 | ?, ea68e61340+fc0d898d1e3b | `matches/l49-yield0-s5` |
| 5 | Comet Catcher Remake 1.8 | Legion | 6 | 0 | W | 21.38 | x37.19 | ?, ea68e61340+fc0d898d1e3b | `matches/l49-yield0-s6` |
| 6 | Comet Catcher Remake 1.8 | Legion | 7 | 0 | W | 21.4 | x11.89 | ?, ea68e61340+fc0d898d1e3b | `matches/l49-yield0-s7` |
| 7 | Comet Catcher Remake 1.8 | Legion | 8 | 0 | W | 18.99 | - | ?, ea68e61340+fc0d898d1e3b | `matches/l49-yield0-s8` |
| 8 | Comet Catcher Remake 1.8 | Legion | 1 | 0 | W | 17.88 | - | ?, ea68e61340+fc0d898d1e3b | `matches/l49-yield1-s1` |
| 9 | Comet Catcher Remake 1.8 | Legion | 2 | 0 | w | 25.0 | x2.01 | ?, ea68e61340+fc0d898d1e3b | `matches/l49-yield1-s2` |
| 10 | Comet Catcher Remake 1.8 | Legion | 3 | 0 | w | 25.0 | x1.18 | ?, ea68e61340+fc0d898d1e3b | `matches/l49-yield1-s3` |
| 11 | Comet Catcher Remake 1.8 | Legion | 4 | 0 | w | 25.0 | x9.42 | ?, ea68e61340+fc0d898d1e3b | `matches/l49-yield1-s4` |
| 12 | Comet Catcher Remake 1.8 | Legion | 5 | 0 | W | 21.61 | x5.16 | ?, ea68e61340+fc0d898d1e3b | `matches/l49-yield1-s5` |
| 13 | Comet Catcher Remake 1.8 | Legion | 6 | 0 | w | 25.0 | x5.44 | ?, ea68e61340+fc0d898d1e3b | `matches/l49-yield1-s6` |
| 14 | Comet Catcher Remake 1.8 | Legion | 7 | 0 | w | 25.0 | x3.71 | ?, ea68e61340+fc0d898d1e3b | `matches/l49-yield1-s7` |
| 15 | Comet Catcher Remake 1.8 | Legion | 8 | 0 | w | 25.0 | x8.00 | ?, ea68e61340+fc0d898d1e3b | `matches/l49-yield1-s8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.57 | 5.93 | - | ok |
| t2->4th moho (min) | 4.99 | 5.93 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.47 | - | 0.00 | n/a |
| adv plant frame x | 2.80 | - | 1.50 | n/a |
| near-done /10k built | 0.60 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.80 | 0.00 | 0.00 | worse, within noise (90% of resamples) |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 24.09 | - | 0.00 | n/a |
| oldest plant order min | 2.21 | - | - | n/a |
| no t2 by minute 20 | 0.00 | 0.08 | - | ok |
| frozen minutes | 0.00 | 0.38 | 0.00 | ok |
| com minutes on their half | 0.03 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.50 | 0.00 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 3.27 | 2.88 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -5.22 | -8.54 | - | worse, within noise (89% of resamples) |
| their army / ours, 8-12 min | 0.14 | - | - | n/a |
| lost per killed | 1.18 | 1.60 | - | ok |
| reclaimed / killed (neg) | -0.28 | -0.10 | - | ok |
| bare-hands minutes | 0.00 | 0.12 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.00 | 0.00 | ok, short of aim |
| army lost outgunned | 0.20 | 0.48 | - | ok |
| army joins fights late | 0.31 | 0.26 | - | ok |
| adv air plant wanted, unbuilt min | 3.04 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.02 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.25 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.86 | - | - | n/a |
| buildings killed unanswered | 0.12 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.34 | 0.07 | 0.00 | FAIL (worse than release, 99% of resamples) |
| army off the line | 0.02 | 0.02 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -3865.00 | -2140.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -11.40 | -13.44 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.13 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 1.25 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.12 | - | 0.00 | n/a |
| army stuck /10min/1k army | 7.64 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.34 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.43 | -1.67 | - | worse, within noise (89% of resamples) |
| army share (neg) | 0.48 | 0.54 | - | worse, within noise (77% of resamples) |
| share of the game stalled on energy | 0.18 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.13 | 0.05 | - | FAIL (worse than release, 92% of resamples) |
| -log income at 20 | -5.72 | -3.83 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.00 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.69 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 27.67 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| same costly building started again unpaid /10min | 1.13 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.53 | -1.11 | - | ok |
| largest unit type, share of army metal | 0.22 | 0.38 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 0.00 | 0.00 | 0.00 | ok |
| games won or ahead | 1.00 | 0.50 | - | ok |

Contract: **FAIL (7)** over 16 games (16 of our seats, 16 release seats); 10 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## By arm (team 0 = our seat; arm 0 = old rule, arm 1 = apex_air_yield=1)

The contract table above pools both arms against BARb's seats. Minute-20 rows are over the games still running then.

| | arm 0 | arm 1 |
|---|---|---|
| results by seat | 7 W, 1 time limit (no clear leader on both metal and kills) | 2 W, 6 time limit (4 leading, 2 no clear leader) |
| air share of army metal built, whole game / by minute 20 | 0.095 / 0.080 | 0.123 / 0.080 |
| standing air share at minute 10 / 20 | 0.00 / 0.066 (6 games) | 0.00 / 0.074 (7 games) |
| ground army standing at minute 10 / 20 | 2,979 / 20,655 | 2,662 / 17,602 |
| air standing at minute 20 | 1,485 | 1,361 |
| games that built aircraft; first aircraft minute (mean) | 8 of 8; 16.4 | 8 of 8; 16.4 |
| built: legfig / legkam / legmos | 188 / 136 / 222 | 228 / 160 / 277 (plus 3 legphoenix, 2 legfort, 1 legvenator) |
| sea share | 0 (no water) | 0 |
| contract: one-way aircraft share | 0.02 (ok, short of aim) | 0.02 (worse within noise) |
| contract: armed units priced with no power | 0.00 | 0.50 |

No loss in either arm, so no loss turn to report.

Against the L48 batch (`2026-12-08-air-plants-yield-to-better-lines-apex-air-yield-paired-8-see.md`, same seeds,
arm 1 there had two code paths since changed that its games never reached): there air share fell 0.092 -> 0.041;
here it rose 0.095 -> 0.123, with the same 0.080 by minute 20 in both arms. The two batches disagree in sign, so
neither measures the arm.

What differs after minute 20 here: in two arm-1 games (s3 at 19.4 min, s7 at 23.5 min) the T2 air plant stood, read
4.9-8.8 on the ground ruler (`legphoenix`, `fac-ppc`) above every ground lab, and the ground labs left it their gap:
`legalab` yield 8,805-9,041 (s3, 24 min), `leglab` 11,029 (s7, 23.9 min). Arm 1 also ran to the time limit in 6 of 8,
so its games had more late minutes.
