# The release's late-game issues are on the beta too

The v0.5.29 fixes session checked its ten issues on four stored beta games (4v4 Comet against BARb hard, 25 minutes:
brj45-s4, brj47-s4, brj48-s2, brj48-s4; 16 of our seats, one map). Its checks are in `tools/contract.py` on
`fixes-0530` (`old_generators_standing`, `energy_full_metal_short`, `turrets_idle_late`, `silos_apart`,
`constructors_standing_late`); not on brain yet.

Present on the beta:

- Old solars and winds stand 5+ minutes after a fusion: 46-76 a seat on the five seats it can be read on (BARb 15-21).
- Energy bank full with metal under a quarter: 52% of snapshots from minute 10 (BARb 39%).
- No seat has an advanced fusion by minute 24 (BARb in 2 of 4 games).
- T1 bombers: about 400 built over the four games; no seat ever had an advanced air plant.
- Hover plants on Comet Catcher: one seat had 95 hovers at minute 24; two of three seats in a Red Comet game too.
- Constructors from minute 20: up to 57 a seat, five of 16 seats at 30+.

Not readable in these games: silo spacing (no seat had two), idle turrets (few snapshots).

Who does what: the fixes session keeps the hand-elected reclaim, silos and turret orders, and its commits come to
brain once measured (812c33f9 conflicts in `want_energy.as` and `want_reclaim.as`; 5ef59c4c does not reach the beta,
because `ConsNeedAt` returns `PnConsNeed` first when the planner is on). On brain, to do in the planner:

- the constructor count in `PnConsNeed`;
- the plan's own generator and converter scores, and its reclaim of old generators;
- plant choice in the plan: T1 bombers, the advanced air plant, hover plants on a land map.
