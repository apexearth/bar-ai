# Counters and what killing them unlocks (his 12-10)

Plan of record for how the AI sees counters. Memory: `counters-priced-by-unlock`. The air part starts in
[heavy-air-breaks-in](heavy-air-breaks-in.md).

## What he wants

- **Everything has a counter, and a counter can be beaten.** An enemy building that blocks one of our weapons is
  worth its own metal plus everything that weapon could do once it is gone:
  - an anti-nuke blocks our nukes;
  - a shield group blocks our cannons and artillery;
  - their AA blocks our air.
- **A huge price can be cheap.** 50k metal spent killing one anti-nuke is cheap if the nuke volley it unlocks is
  worth more.
- **The AI should see these connections and plan for them.** It picks the counter, picks who kills it, and has the
  follow-up ready when it falls. Order and size are outputs of the price, never rules pairing unit names.

## What exists (12-10)

| System | What it sees of counters |
|---|---|
| Nukes (`brain/nukes.as`) | antis covering a target, sighted and assumed; saves missiles to beat them |
| Air (`air/nnair.as`) | AA over each cell and on the route; their AA is already a bomber target worth the strikes its death unlocks (`NaAACands`). That is the one place the unlock idea is built, for one system and one counter kind. |
| Cannons (`brain/lrpc.as`) | nothing: shields are not read |
| Army push, team ops | defences as strength; no counter-specific value |
| Catalog | every counter kind is readable from stats: `gAntiNuke`, `gShield`, `gShieldR`, `gShieldP`, `gAirDps`, `gAirRange` |

What is missing: one place that knows every counter we have seen, which of our systems each one blocks, what its
death is worth to each system, and who can kill it at what price.

## Design

### 1. The counter map (new module `brain/unlock.as`)

The map is rebuilt every few seconds, spread across frames, from what we have seen or can infer (no hidden
information). Each entry holds:
- position, kind, cover radius and own metal;
- the hit points that stand between our strike and the target: the interceptor's stock, the shield's charge, the
  AA's health.

| Kind | Read from | Blocks |
|---|---|---|
| interceptor | `gAntiNuke` | our nukes landing within its cover |
| shield | `gShield`, `gShieldR`, `gShieldP` | our weapons the shield intercepts, read per weapon from its def (`interceptedByShieldType` against the shield's `interceptType`, a new catalog flag), never assumed by unit name |
| AA | `gAirDps`, `gAirRange` | our aircraft over or across its reach |

Counters that cover each other form one group: two anti-nukes, or shields that overlap. A group is killed whole or
unlocks nothing.

### 2. Each system's yield, with and without a group

Each strike system already prices its best target. It gets one entry point: its best net over the next window,
with a given counter group treated as gone.

| System | Its yield |
|---|---|
| nukes | `NukeBestNet(ignore)`: the best volley's net metal with the group's antis removed from the cover count |
| cannons | `LrpcBestNet(ignore)`: damage that lands per minute on the best target, shield charge subtracted unless removed |
| air | `NaBestNet(ignore)`: the current NaDecide pricing with the group's AA removed (generalizes `NaAACands`) |
| ground push | the team op's target value with the group's guns removed |

The unlock value of a group is the sum over systems of the yield gained, over the window until they could rebuild
it. That window is the group's build time at the build power we have seen near it, or a measured rebuild time once
we have one.

### 3. The kill price, per killer

| Killer | Price |
|---|---|
| air | the NaEval race over the group's cell and route (gunships shoot back since bacc66b1) |
| ground push | the army's power against the defences at the group |
| cannons | the shots to overload a shield, then the generator |
| nukes | cannot kill an anti-nuke; can kill a shield group |

Net = own metal + unlock − expected loss. The best positive (group, killer) is offered to that killer as an ordinary
target in its own decision. It competes there on price like any other cell, never as a hoist.

### 4. The follow-up is ready when the counter falls

An unlock is worth only what is ready to use it before the rebuild. Its value is the follow-up we can deliver
inside that window:
- missiles in stock or done in time;
- cannons in range;
- the wing at home.

So the price itself tells the killer to wait for the follow-up: the same group is worth more once the silos are
stocked. Nukes and air are team-wide (seats hand silos to one director), so the map and the offer live on the team
board, and one seat owns each operation.

### 4b. The same in reverse: our counters to their threats (his 12-10, later the same night)

Every threat of theirs has counters of ours, and each counter is worth the loss it prevents, by the same
arithmetic run from their side. Their strike system's best net against us, with and without our counter:

| Their threat | Our counters | Worth: their best net against us without it, less with it |
|---|---|---|
| nukes | anti-nuke | their best volley on our base (NukeRank run over our own buildings) times the missiles they can field over its life |
| long-range cannons, artillery | shields; killing the guns | their battery's best cell on us (the LrLand arithmetic over our cells, our domes in place) |
| air | fighters, AA | the air answer's prevented loss (`airanswer`), moved onto this scale |
| T3 | pulsars and heavy turrets, our own T3, high-dps units, spam | the T3 exchange per answer (the fights in `results/economy/2026-12-10-t3-equal-metal-fights-mac.md`), against their T3 seen or arriving |

Killing their counter-system is the other answer to each row (raid the silo, shoot the guns), and it competes on
the same scale. What exists today: our anti-nuke and shields are bought on an affordability ladder in
`want_super.as` (gated on their silos seen or a wealth waiver) and as storage, not on what they stop. That is
the first thing this replaces.

### 5. The buy side (later)

When the board holds large unlock values that no killer of ours can take, that is demand for a killer: gunships,
T3, EMP, more cannons. The value goes into the production and gantry prices through the central build brain
([central-build-brain](central-build-brain.md)), not as a separate rule.

## Phases

Each phase gets a scripted scenario that passes before any full game, then paired Mac games against the last release
on big team maps (his 8v8 shape). The code it replaces is deleted in the same commit.

0. **Instrument, no behaviour.**
   - The counter map and the per-system unlock values, logged as `apex: unlock` per group: kind, at, own, unlock by
     system, kill price by killer, best.
   - The catalog flag for which of our weapons a shield stops.
   - Contract checks:
     - our seen interceptors and shields that die to us;
     - the follow-up that lands inside the window after one falls;
     - nuke and cannon fire wasted on intercepted or shielded targets.
1. **Anti-nuke.** Interceptor groups are offered to air (gunships, bombers) at own + nuke unlock. The nuke director
   already lowers its bar when a sighted anti dies.
   - Scenario: our stocked silos and a gunship wing against a base behind one anti.
   - Pass: the anti dies to air, then a nuke lands.
2. **Shields.**
   - Cannon yield is read through shields.
   - Shield groups are offered to cannons (overload), air and the ground push at own + cannon and artillery unlock.
   - Scenario: our cannons against a shielded base.
   - Pass: the shield generators fall first and the shots then land.
   - Status 12-10: built and measured (2dfc4972, then the ledger and spent fixes). shield_unlock (3 Berthas, drain
     under recharge) passes every run: the battery leaves the domes for the bare mexes. shield_break (5 Berthas, two
     overlapping domes) is a coin flip, about as often as v0.5.26's plain fire at the fusions (ours 2 of 6 kill the
     generators, v0.5.26 kills 1-3 fusions every run).
   - Tried and dropped: synchronized volleys, so the first shells drop a dome and the rest land while it is down
     (BAR keeps a drained dome down until the killing shot's overkill regenerates). The drain per second is the
     same either way; 5 runs, 1 pass.
   - Next: gun spread in the landing arithmetic. A Bertha's accuracy is 300 against a 4x4 generator, and a cluster
     of fusions catches the misses, so the battery prices the generator too high. The same term applies to every
     battery target, not only to domes.
3. **AA on the same machinery.** `NaAACands` folds into the counter map, giving one code path for every counter.
4. **Air with the push** (from heavy-air-breaks-in):
   - the ground army arriving at the same time counts in the gunship race;
   - fighter cover for gunships.
5. **The buy side.** Unlock demand prices killers in production.
6. **Reverse, anti-nuke first** (4b). Our anti-nuke is worth their best volley on us, run over our own buildings,
   times the missiles they can field over its life, less what our standing antis already stop. It replaces the
   affordability gate. Scenario: their stocked silo against our base, with and without the anti affordable.
7. **Reverse, shields against their cannons and artillery.** The LrLand arithmetic run over our cells.
   - Status 12-10: built for cannons (0230a059, ShieldStopsCannons); mobile artillery still on the old census
     term. In the scenario the panic now always picks the dome; bought before shells land, the dome still loses the
     draw (net multiplier 0.15-0.2). Kept without the horizon pricing of protect streams (a1d305ee): even with its
     parent where it fires, 3 paired runs (results/counters). A 206 s dome still loses the panic to towers.
8. **Reverse, T3 answers.** Our answers to their T3 priced on the measured exchange (central build brain step 5).

## Rules of the work

- No rule names a pair of units. Counters are read from stats, unlocks from each system's own pricing.
- No hidden information. Only counters seen, or inferred the way the nuke director infers antis.
- Cost: groups are few (tens). Each system's yield is computed only for groups that cover its top targets,
  re-priced every few seconds, spread across frames.
- A system's yield without a group runs its own pricing code, not a copy of it.
