# A seat orders another factory with no metal for it

His 12-05 hosted game: one seat ordered a second advanced lab (2,960 metal) at minute 11.8 with 2 metal banked,
income 57-73 and pull 68-102. Half a minute earlier the same copy had priced at nothing.

Contract check: `plant_while_broke` (factories ordered with no metal for them, per seat).

## Mechanism (want_plant.as, measured 12-06 with the `advcopy` line)

A copy of a lab the seat runs is priced as one more pad plus the constructors it would make. Neither half asked
whether metal could feed it. One copy priced gain 164 with 374 banked, income 194, pull 360: its constructor half read
332 (the build-power gap, priced while metal was the tighter feed) and `SpareMetalRate` read 34 (it averages
surpluses only). In three 24-minute 2v2 games 34 of 103 factory orders after minute 2 were placed with the bank under
a tenth of storage and pull above income.

## Fix in Unstable (not in his install)

A copy's pad feed and its constructor half are bounded by `FreeMetalFlow()`. Paired on six seeds
(results/economy/2026-12-06-a-copy-of-a-lab-...md): such orders 39 -> 13, all factory orders 124 -> 79; income at
minute 10 equal, at 15 lower (102 -> 86), at 20 higher (151 -> 166).

## Open

- The 14 left in the feed arm, traced 12-06 (scratchpad `broke_list.py`): 7 are a seat's first air plant at minute
  11-16 with the bank near zero (v 10-22; the air yield is bounded by spare metal only when an air plant already
  stands, a ruling of 11-05); 6 are plants won at v 0.6-4.6 over nothing or over a want at 0.01, by a builder with
  no better want; 1 is the advanced lab ordered at minute 5 on income 20. Several are mild (pull 73 on income 66):
  the check reads a seat spending all it earns as short, so it needs a margin before it is a gate.
- Sites in progress: after minute 10 a seat holds a mean 26-31 builds in progress, with free metal under 1 m/s in
  71-96% of readings (three feed-arm games). The price already charges a new build for the jobs and lab lines it
  holds up (`InFlightHoldM`, lab lines included); the low-value plants are bought anyway because a builder that
  cannot join a full crew takes any positive want. The cause to look at is the count of sites, not one more price
  term.
- The income dip at minute 15 on six seeds: noise or a cost; a longer set with army measured.
- His wider ask (every building charged for the army and extractor upgrades it delays): the charge exists
  (price.as `displacedM`: the upgrade stream plus every job and lab line in progress, for the metal free flow
  cannot pay). Not yet measured: how large it is on a plant against the plant's gain, and whether the lab lines'
  return (the army gap at fill speed, zero when nothing threatens) undercounts army.
- `MetalFreeRate` reads the bank over a few seconds' horizon (442 m/s free with 2,092 banked, 1,202 with 374 while
  pull was nearly twice income); the nano want and `MetalShort` read it.
- A seat holding 7-8k metal unspent at minute 20-23 in the same games. Same shape in his hosted game of 12-07
  (issues/adv-air-plant-never-built.md): bank 7,945/8,025 to 10,395/10,500 from minute 17 to 29 while `OverflowM()`
  read 0 on most plant elections. It is income minus pull, and pull is what builders ask for, not what they draw; a
  bank pinned full with pull at or above income reads as no overflow, so the wealth waiver on the one-start rule
  never lifts. The engine's own `metal.usage`, `excess` and `sent` are now on the `advcopy` line to measure it.
