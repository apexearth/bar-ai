# The release's late-game issues on the beta

The v0.5.29 fixes session checked its ten issues on four stored beta games (4v4 Comet against BARb hard, 25 minutes:
brj45-s4, brj47-s4, brj48-s2, brj48-s4; 16 of our seats, one map). Its checks are in `tools/contract.py`
(`old_generators_standing`, `energy_full_metal_short`, `turrets_idle_late`, `silos_apart`,
`constructors_standing_late`; the first and last read `[BARAI_POS]` and `[BARAI_CONS]`, because the stats line's
unit counts are units ever built and its T1 constructor count includes resurrection bots).

Present on the beta:

- Old solars and winds stand 5+ minutes after a fusion: 39-63 a seat on 8 of the 9 seats that read (BARb 6-16).
- Energy bank full with metal under a quarter: 52% of snapshots from minute 10 (BARb 39%).
- No seat has an advanced fusion by minute 24 (BARb in 2 of 4 games).
- T1 bombers: about 400 production lines over the four games; no seat ever had an advanced air plant.
- Hover plants on Comet Catcher: one seat built 95 hovers by minute 24; two of three seats in a Red Comet game too.

Mostly not present: constructors from minute 20 average about 13 a seat (highest 43, BARb about 22).
Not readable in these games: silo spacing (no seat had two), idle turrets (few snapshots).

Same trap in our own checks: `_counts()` / `_has()` read the ever-built counts, so `silo_without_anti_minutes` and
`anti_absent_late_minutes` treat an anti-nuke that died as standing.

Who does what: the fixes session keeps the hand-elected reclaim, silos and turret orders, and its commits come to
brain once it sends final ids. On brain, to do in the planner: the plan's own generator and converter scores and its
reclaim of old generators; plant choice in the plan (T1 bombers, the advanced air plant, hover plants on a land map);
the constructor count in `PnConsNeed` only if a seat is seen piling up.

Both builds make 100-230 resurrection bots a game on Comet and lose more than half (13-30k metal for 10-13k
reclaimed, release and beta alike).
