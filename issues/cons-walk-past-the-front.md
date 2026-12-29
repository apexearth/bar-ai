# Constructors walk out past the front line and the army

Reported 12-29 from 8v8 games: groups of constructors ahead of the front line. Expansion itself is wanted; a build
site ahead of our army is priced as if the hand and the frame survive. Defence built at the front belongs there.

To do: contract check (constructor metal lost ahead of the line and our army, per game), then find what the site's
price reads for the ground ahead of the army (`PnRoad`, `ExposeCharge`, the lane line in `military/arcfront.as`).

## Reading (12-29, code + Baryon Tar Lake 8v8 online and p55-s1 4v4 Comet)

A site's danger reaches a planner row through the hand's expected loss (`PnHandRiskM`, planner.as:5045), the trip
risk (`ChargeTrip` / `TripRiskWith`, coverage.as:965), the building's exposure (`ExposeCharge`) and the executor's
refusal on seen threat. None reads where our army stands: the loss rate on unseen ground is discounted by our whole
army's metal (`HazardWith`: foe/(foe + our army + cover), coverage.as:871; `TripShare` = army/(army+assets), one
number for the map). A site at depth 0.6 nobody has shot at reads the same 0.12 loss per 120 s whether the army is
ahead of it or 3,000 behind it. The frame's own risk is multiplied by `TUNE_FRAME_RISK` = 0.

Missing cost: the loss rate of ground our army does not stand in front of.

Evidence. p55-s1: 30 constructor deaths, 3,525 metal; 16 (1,910) past the line, 15 (1,825) 600+ ahead of the army's
centre; last job known for 19: extractor 10, gun 4, reclaim 2, anti-air, radar, energy 1 each. Baryon before minute
35: 138 deaths, 5,245 metal; 100 (2,744) 600+ ahead of the army centre, 96 of them on ground the threat map read
under 1; jobs known: reclaim 15, energy 14, anti-air 9, extractor 7. The metal is small; what is lost is the build
power and the trips. Nearly every one died on a retreat order: the danger was noticed too late.

Proposal on file (not applied): `ArmyScreen(pos)`, the share of our army metal standing level with a site or further
toward them (filled on the pass that already walks the army), replacing "the whole army" in the two terms above.
Behind the army nothing changes. Two steps to measure apart: trip risk first (rises at most x1.3-2), then the hazard
term (up to x5 on bare ground ahead of the whole army). Risk: in the opening the army is at home, so the second step
raises the hand risk of the first forward extractors and of the commander; it must be judged on extractors by minute
10, the commander's forward minutes and defence share. The screen is depth only, so an army deep in one lane screens
the same depth in another; teammates' armies are not counted. Contract check drafted: constructor metal killed while
under a quarter of the seat's army stood level with it or further forward.

Step 1 applied: the trip risk's army share counts only army metal standing level with the site or further toward
them (`ArmyScreen`, filled in `ArmyCoverSample`); the death line carries `scr=`. First PC game (4v4 Comet s2): 53
constructor deaths, 26 where under a quarter of the army stood level or ahead (281 m a seat on the contract row).
No baseline with the reading yet; whether picks moved is not shown. Next: the same reading on the Mac batch before
and after, extractors by minute 10, then step 2 (the hazard term).

Step 2 applied to the planner only (unproven): a hand's loss rate at a site (`HandLossAt`) counts the army level with
the site or ahead instead of all of it; buildings keep the old reading. `apex: hand-risk` shows a forward tower site
with none of the army ahead priced 5x (0.71 -> 3.53 per 1000) and a home extractor unchanged. Contract row on three
PC games: 281, 468, 1,021 (different speeds and outcomes; no comparison yet).
