# Shield domes are priced and never started

Online 8v8 on Baryon Tar Lake v1.1, 12-29, eight seats of the beta lane build (ef01fd43), read at minute 45.

## What the logs show

- Every seat priced a dome from minute 32.5 on (`apex: shield-cannon`, `shield-lrpc`, `shield-front`): their
  long-range guns in reach (`guns=4`), gains from 6.5 to 504 metal/s kept.
- Domes placed by minute 45: two seats placed two each (t10 at minutes 34 and 38, t15), six seats none.
- The planner row for every dome, on every seat (`apex: pn-prot`):
  `armgate@?:d1925=sv0.02/v1.1/r2.04/e1000000000/k0.00/g504.16` beside
  `armamb@?:d5054=sv1.38/v1.7/r2.04/e3276/k7.98/g7.98`. Same market value as the gun, 1/60 of its plan score.
- Their side stood domes (`apex: unlock kind=shield n=4 ... blocksOurs=27190`).

## Cause

The dome is a sense want (`WK_SENSE`, `PROT_SHIELD`) in the planner's defence group. A gun is ranked on the ladder
by the stream it keeps (`keptM`); the dome carried no kept figure, `EtaRanks` did not admit it, its time to target
stayed 1e9 and it was scored against the economy's best market value. The same fault the missile shield had on 12-28.

## Change

The dome's kept figure is its gain (the metal the shells would have destroyed, per second); `EtaRanks`,
`DPowerOf` and the planner's power-added line read it. Contract check `shelled min w/o dome`.

## To test

A long 8v8 where their long-range guns come up (Supreme Isthmus or Baryon Tar Lake to minute 40): minutes from the first
`shield-cannon` reading to the first dome placed, domes per seat, and that domes do not stack past what the shells
justify (the gain falls as each dome's capacity is added). Not yet run.

## First test (3b7595fe, Supreme Isthmus 8v8 vs BARb hard +50, 4 games to minute 40, Mac)

The price moved, the decision did not. 430 dome rows, all with a finite ladder time and kept > 0, sv 1-12 under
fire; six domes in all, none stacked; of 12 shelled seats one placed a dome after its first shelling. Contract
`shelled min w/o dome`: 3.70, 1.51, n/a, 1.31 (aim 2.00).

Why: `apex: pn-unsafe t=2 corgate by=corack sv=11.67 thr=462` (s1, minute 28). The plan's pick tested the site's
danger (`ai.BuildSiteSafe`) for every row; the builder runs defence on reach alone. The one hand that could build
the dome was refused the row for the shells the dome is for, and the basic hands cannot build it. The same test
dropped guns: sampled `pn-unsafe` lines in two online games name 331 armbeamer, 122 corhllt, 67 armllt, 30 cortoast.

Second change (add55f67): rows built as defence (guns, anti-air, domes) skip that test in the plan. To test: the
same four games, plus guns placed, defence metal standing and constructors lost against the first test.

Baryon Tar Lake v1.1 (3b7595fe, 2 games to minute 40): s1 shelled only from minute 36-39 on every seat; by minute
38-40 dome frames stand on four seats (rows marked started, kept 34-116), contract 1.76. s2 never shelled, no domes,
late rows sv 0.00-0.10. No stacking in either. Worst-minute frame time 1.04 and 1.00 ms per AI.

## Second test (add55f67, same four Supreme Isthmus games, Mac)

Against the first test, 4-game sums: domes 18 vs 6; shelled seats that placed a dome after the first shelling 5 of
18 vs 1 of 12; no stacking (most 5 on one seat, none 4 within 400). `pn-unsafe` on guns 0 vs 835, on domes 0 vs 2.
Guns placed 1,315 vs 1,139; defence metal standing m20 94.8k vs 95.3k, m30 317.8k vs 305.7k, m40 730.3k vs 541.9k.
Constructors lost by m20/m30/m40: 760/1,638/2,808 vs 568/1,450/2,648. Contract `shelled min w/o dome`: 7.07, 4.52,
n/a, 1.47. Frame time 0.55-0.82 ms per AI. Four games an arm and the shelling differs game to game, so none of this
separates from noise yet.

Open: 13 of 18 shelled seats still have no dome (hands that can build one, or something else dropping the row);
whether constructors die more on the goal setting (16-seed 4v4 Comet batch, both arms, requested).

Reading of the second test's s2 (7 seats counted as shelled, none domed after): their dome rows keep 0.1-2.2 m/s
(`gainL` 0.07-0.44 on the reading lines), far under what a dome costs, and two of the seats were dead (income 0.5,
1.6). The one seat with a large reading (t2, kept 189 at minute 30.7) had the dome started. So those seats were
priced right; the count was wrong. Contract `shelled min w/o dome` now starts at the first reading worth 10 m/s.

## Proof batch (Mac, 32 games)

Supreme Isthmus recount on the 10 m/s definition, 3b7595fe vs add55f67: seats really shelled 6 vs 7; with a dome
when or after the shelling began 2 of 6 vs 5 of 7 (four placed 1.1-2.4 minutes after the first reading, one already
had five). Contract 2.05 vs 1.47.

4v4 Comet Catcher vs BARb hard, +50, own starts, lanes on, cut m26, s1-16 an arm, 3b7595fe vs add55f67, mean (SD):
m20 lost/killed 1.64 (0.54) vs 1.38 (0.32); standing share 0.378 vs 0.369; lost by m26 0 vs 0; extractors m10
51.5/37.6 vs 52.6/38.2; constructors lost by m20 43.2 (13.2) vs 46.7 (9.8); guns placed by m20 109 vs 104; defence
metal m20 25.7k vs 25.7k; frame time 0.586 vs 0.582 ms. `pn-unsafe` on guns 0 (was ~770 over 16 games). No cost
measurable on the goal setting; the +34% constructor loss on four Isthmus games did not hold.

Left: confirm in an online game. The plan's danger test still drops extractor sites (about 200 a game) that the
builder would take on reach alone; exempting them needs a reach-only test per hand, which is not bound to script.
