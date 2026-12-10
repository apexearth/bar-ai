# Legion air seats build Martyrs by the hundred and almost no Mosquitos

**Since:** 2026-12-07 (his report while hosting v0.5.24). Reads only; no fix written.

## What is wrong

A Legion seat with an air plant spends its strike-plane metal on Martyrs (`legkam`, 65 metal, destroys itself to
attack), which he sees returning little, and builds almost no Mosquitos (`legmos`, 110 metal, a light gunship with
stockpiled rockets), which do better when they are built. The unit-worth logic should see that and does not.

## His last two hosted games (v0.5.24 seat logs, 13 seats with a Legion air plant)

Deaths by type over those logs (`apex: record ... died dealt=`):

| type | deaths | damage dealt per death | deaths with no damage credited |
|---|---|---|---|
| Martyr `legkam` | 1,322 | 0 | 100% |
| fighter `legfig` | 2,634 | 35 mean (hp 220) | 73% |
| Mosquito `legmos` | 4 | 179 mean, 52 median (hp 415) | 50% |

Per seat, `life-stat` dead counts: Martyrs 28-323, fighters 54-520, Mosquitos 0 or 1.

## Why, as far as the logs show

1. **The record cannot see a Martyr's damage.** Every one of 1,322 Martyr deaths has `dealt=0`: the blast of a unit
   that destroys itself is not credited to it. So the record reads the Martyr as worthless and also cannot tell a
   good Martyr run from a wasted one. How much they really return is not measured anywhere.
2. **The record is not what prices the Martyr.** It is the Legion basic strike plane: the air layer's wing demand
   prices it (`legkam:wing=6147` on the air plant's ranking; `nnair-stat need ... legkam:2/290`), and
   `WorthScorable` leaves self-destruct units out of the worth scoring. A zero record therefore changes nothing.
3. **The Mosquito's core worth is near zero.** On the same ranking it prints `legmos=0..36 (p0.000, pc0.000)`: its
   combat per metal is under 0.0005 of the line's yardstick before any other term, against 4.5 for the fighter. Its
   record multiplier is above 1 (`record-mul legmos 1.18 raw=1.28`), but it multiplies a core of nearly nothing.
   The bomber `legcib` reads p0.002 on the same lines. Which term of `UnitCoreRawCalc` collapses (surface dps of a
   stockpiled weapon, alpha, or the air path of the ranking) is not known: the hosted build does not log the terms.

## Checks (tools/contract.py, added 12-07 before any fix)

- `one_way_aircraft_share`: share of a seat's army metal built that went to aircraft that destroy themselves to attack.
- `armed_units_priced_powerless`: armed unit types a seat's factories priced at zero power on every pricing of a game.

Neither has run on a game that reaches the case: no test game on disk has a Legion seat flying a Martyr wing.

## Why the record reads dealt=0 (source read, 12-07; no game run)

How a Martyr attacks (`BAR.sdd/scripts/Units/legkam.bos`): its trigger weapon never fires; `BlockShot1` sets
`detonating` and detonates weapon 2 on itself (1,000 damage to aircraft), so the Martyr kills itself. Its `Killed`
script then drops weapon 3, the real bomb (440 damage, area 200), and sleeps 3 s, a comment there says so the bomb's
damage is still credited to its team. In his v0.5.24 seat logs 1,369 Martyr death lines read `killed-by=-` (itself);
the rest were shot down, which also drops the bomb when the killing blow was weak (severity <= 25).

In the engine (`vendor/engine`, Recoil 2026.09.03):
- `CUnit::ForcedKillUnit` sends the AI its UnitDestroyed event at the start of the death, before the death script runs
  and before any death explosion (`rts/Sim/Units/Unit.cpp:486`; the comment at :484 says the unit may be kept around).
- The dying unit stays in the engine's unit table until its death script ends (`UnitHandler.cpp:265`), so the bomb's
  owner lookup (`CProjectile::owner`, `Projectile.cpp:199-205`) still finds the Martyr, and the hit arrives as
  EnemyDamaged with the Martyr's id as attacker (`EngineOutHandler.cpp:413-431`). It is not attacker-less.

In our C++ (`cpp/src/circuit/CircuitAI.cpp`):
- Damage dealt is summed per unit in `RecordDealt`, called from EVENT_ENEMY_DAMAGED (:533-535); it returns at once when
  `GetTeamUnit(attacker)` is null (:2600-2603).
- Our UnitDestroyed (:1826) runs `RecordFold` on that first event: it reads `recDealt`, erases the entry and writes
  the `record ... died dealt=` line (:2647-2668). The unit then leaves `teamUnits`.
- So the bomb's hits come in with a valid attacker id that our table no longer holds: dropped from the death line,
  from the matchup matrix (`recGame`) and from the per-def yield (`yldGame`).

The same gap covers any damage that lands after our death event: a crawling bomb's death explosion (also after
:486, with `owner = this`) and shells still in flight while a unit's death script runs.

Smallest change that credits it: on the first death, move the unit's entry from `recDealt` into a short after-death
table (id -> def, dealt so far, killer, frame), and let `RecordDealt` fall back to it when `GetTeamUnit` is null; write
the death line when the entry expires (swept once a second). Match by attacker id only: the id is the Martyr's own and
cannot be reused while the engine still holds the unit, and once the unit is deleted the engine sends attacker -1, so
no weapon or explosion def matching is needed. A window of the death script's length plus the bomb's fall (3 s +
about 1 s, 120 frames) covers the Martyr. Pricing is unchanged by it: `WorthScorable` leaves self-destruct units out.

## Measured 12-08 (results/legion-air/2026-12-08-legion-air-air-worth-dump-and-the-after-death-record-l35-l37.md)

- **Mosquito core is zero because its stockpiled rockets read 0.8 dps.** `CircuitDef.cpp:673` and `:688` divide by
  `max(reload s, GetStockpileTime())`, and the engine stores stockpile time in frames (`WeaponDef.cpp:163`,
  `scaleValue(GAME_SPEED)`; CircuitDef's own :429 divides it by FRAMES_PER_SEC). legmos stockpiles in 1.8 s, read
  as 54 s: 44 / 54 = 0.8 dps, against about 24 (44 per 1.8 s). PowerMod also reads 0.010 for it.
- **The after-death credit works** (hist DLL, attacker id, 120 frames, `late=`): on a 22-minute Legion 1v1, 4 of 16
  Martyr deaths carried 469-1,239 damage, all of it late (mean dealt 237 over the 16). 10 Martyrs that destroyed
  themselves still read 0: either the bomb missed, or it hit units no sight or radar of ours covered (the engine
  sends EnemyDamaged only for a target we can see, `EngineOutHandler.cpp:423-428`; the Martyr's own sight ends with
  it). Not resolved. Ground units also gain a little (Goblins 19% of deaths with late damage).

## The stockpile-time fix and what it leaves (12-08)

`CircuitDef.cpp` now reads a stockpile time in seconds for weapons that fire on their own. Weapons fired by command
keep the old frames-as-seconds number on purpose, so their dps reads about 30x low:
- armsilo, corsilo, legsilo (nukes), cortron, legperdition (tactical missiles), and the nuke weapons of
  armseadragon and cordesolator.
- Their dps reaches `Catalog::gDps` and from there `PfSurfDps` (protect_field.as), worth.as, defreclaim.as and
  `gCsFoeDps` (comdecide.as). Pricing them on their true numbers is separate work with its own games.

Moved by the fix (`apex: stockpile-dps` lists every one at init): legmos 0.8 -> 24; armmercury and corscreamer air
1.8 -> 54 (validation.md 138: unmeasured), legrampart and leganavyantinukecarrier 0.6 -> 17; the Evocom commanders'
autofire stockpile missile (+50 to +430 on a D-gun's 111k).

legmineb (the Legion mine-laying aircraft) goes from 0.02 to 0.6 dps and so now counts as an attacker: in the record,
and as an enemy on the threat and hostile paths. Accepted. No test game has built one yet (5 games to 12-08).

## State after the fixes (12-08, one 25-minute Legion 1v1 against BARb, +80 v +80)

Damage dealt by every unit of the type over the game (dead, plus the living, whose record line is written at
release), per metal built, in `matches/l39-legion-narrow`. Damage is hp on targets in our sight or radar:

| type | built | metal | damage dealt | hp per metal |
|---|---|---|---|---|
| Mosquito `legmos` | 113 | 12,430 | 16,463 | 1.32 |
| Martyr `legkam` | 83 | 5,395 | 5,613 | 1.04 |
| fighter `legfig` | 101 | 4,040 | 337 | 0.08 (air targets; BARb flew little) |
| `leggob` | 100 | 3,000 | 2,863 | 0.95 |
| `leglob` | 49 | 2,940 | 14,386 | 4.89 |
| `legcen` | 40 | 5,600 | 24,155 | 4.31 |

The Martyr's two prices disagree. The wing's ledger scored one run in the game: `air run scored def=legkam sent=9
home=0 surv=0.00 lost=9.0 dmg/bomber=1265 plan=51 w=0.12` (structure metal in the target cell per plane). The record
gives a Martyr 68 hp of damage on average (5,613 over 83 built). `legkam:wing=` on the air plant's ranking went from
133,711 to 7,029.

Air against ground, same seat, old pricing (`l36-legion-late2`) then new (`l39-legion-narrow`):
- Air share of army metal built: 0.07 -> 0.24. By minute 20: 0.00 -> 0.15. First aircraft 20.1 -> 16.6 min.
- Ground army built by minute 20: 26,770 -> 24,615 (-8%). Ground army standing at minute 20: 19,890 -> 16,325 (-18%).
- One pair on one seed: a direction, not a measure.
- The ground-first gate only drops an air plant as a candidate (`plant-skip why=ground`: 15 and 12). Nothing gates
  aircraft from a plant already standing.

## What decides an air plant's metal against the ground factories (source read, 12-08; nothing changed)

An air plant never compares its candidates with the ground lines' candidates. Each plant prices and draws only among
its own (`production.as:1820` `ConOrderForInner`, the draw at :3926-3956), and when metal is short the engine splits
it between the lines under construction by build power. An air plant orders nothing only when:
- the whole seat is quiet, every gap shut (`all-quiet`, :1901);
- every one of its candidates prices at or below zero (`no-candidate`, :3751), e.g. `legkam:wing0(...)`;
- its best candidate is under 0.25 of the builder auction's running value while metal is short (`line-floor`, :3989;
  `gWantEmaV` from `decide.as:3678`): a floor against builder jobs, not against ground factories;
- energy stall, a jammed yard, or `FlowEHeld`.

The three ways a factory stands down for a better line all exempt air plants, deliberately:
- better lines spend the army gap first: `yield=off(air)` (:2015-2019);
- the most-owed line class: a plant with no ground fighter never yields (:3854);
- outdated units: an aircraft is outdated only by another aircraft (`lineobs.as:60`).

So any positive price on a Mosquito or a Martyr is built, however far below the ground line it stands.

The army gap the ground lines read:
- Martyrs (`gKamikaze`) are left out of `ArmyValue` (`army.as:838-839`) and of the army on order
  (`PendArmyMWithin`, `facqueue.as:217-219`), so Martyr orders never close it.
- Mosquitos hit the ground (`gSurfT > 0`) and count in both, so Mosquito orders close it. The wing's price through
  the gap (`NaTargetGain` `viaGap`) grows with that gap.

## Known and left in the one-way pricing (12-08)

- Seats that hand their planes to the air lead keep the prior all game: a plane given away arrives through the
  capture event, which never records a death on the giver (`gLifeDead` stays 0).
- The yield record undercounts: damage to targets outside our sight and radar is never reported to us.

## Next (needs a test game, so not while he hosts)

- Log `UnitCoreRawCalc`'s terms for every aircraft once per game; read the Mosquito's.
- Credit a self-destruct unit's blast to it in the record (whether the damage event still names the dead
  unit as the attacker has to be read in the C++ damage hook first).
- Then let the wing's choice of strike plane read the record, so a plane that returns nothing loses to one that does.

## UnitPPC term by term: legmos, legphoenix and the ground labs (12-08, `apex: worth-terms`; nothing changed)

Read from `matches/l53-terms1-s7` and `-s3` (Comet Catcher, Legion v BARb Legion, +80, `apex_air_yield=1`). Core =
dps^1 x alpha^0.5 x hp^1 / cost^1, each over the field's surface means (dps 228.5, alpha 278.3, hp 5,720, cost
1,707); range and aoe exponents are 0, powmod 1 except legfig 0.25, evidence shrink off (evid 1.000).

| def | surf dps | alpha | hp | cost | dps f | alpha f | hp f | cost f | core |
|---|---|---|---|---|---|---|---|---|---|
| legmos | 24.4 | 44 | 415 | 110 | 0.107 | 0.398 | 0.073 | 15.52 | 0.048 |
| legkark | 108.9 | 180 | 1,725 | 310 | 0.477 | 0.804 | 0.302 | 5.51 | 0.636 |
| legcen | 107.1 | 75 | 840 | 140 | 0.469 | 0.519 | 0.147 | 12.19 | 0.436 |
| leglob | 30.0 | 75 | 550 | 60 | 0.131 | 0.519 | 0.096 | 28.45 | 0.186 |
| leginc | 990 | 33 | 9,000 | 2,300 | 4.332 | 0.344 | 1.573 | 0.742 | 1.742 |
| legphoenix | 1,178 | 145 | 2,000 | 450 | 5.156 | 0.722 | 0.350 | 3.793 | 4.936 |
| legfig (AA, air dps) | 120 | 36 | 220 | 40 | 0.525 | 0.360 | 0.038 | 42.67 | 0.078 |

Constant all game: every core factor, wmod, hold, evid. Moving: rangeT through ShieldShare (0 at start, 1 by
minute 6, 0.5-0.7 at 21-23 min); ownT 0.556 on every T1 unit once we field T2 (~16 min); foeT 0.64-0.92 and
outr 0.36-0.89 after ~16-18 min; rec from the start in s3 (legmos 0.48, legkark 1.18 at 0.3 min, while s7 began at
1.00: likely record carry-over between games in the lane).

**legmos against legkark: core 13.3x; 6.5-58x in fac-ppc over the 30 games of L48/L49/L53.** Measured return in
l39 was ~3.5x.

| term | legkark/legmos | true or artefact |
|---|---|---|
| dps 108.9 v 24.4 | 4.46 | true: legmos's 24.4 is its stockpile rate (44 per missile, one per 1.8 s), the right sustained rate |
| alpha^0.5 180 v 44 | 2.02 | artefact: alpha is one missile; the stockpile fires 4 (176) in a volley, which reads ~1.0 |
| hp 1,725 v 415 | 4.16 | the number is true; scoring a plane's hp on ground means ignores that only AA reaches it (understates legmos) |
| cost^1 310 v 110 | 0.355 | ruler choice (`TUNE_WORTH_COST` 1), not air: per metal (cost^2) the stat gap is 2.33x, near the measured 3.5x; cost^1 adds 2.82x for unit size |
| rangeT | ~1.0 (1.47 v 1.50) | true, both short-ranged |
| ownT, foeT | ~1.0 | both T1, both move together |
| outr | <1 | late it hits legkark (0.36 at 16.5 min, s3) more than legmos: narrows the gap |
| rec | 1.2-3.0 | the measurement itself, but stacked on a stat score that already holds the gap: counted twice |

So the 20-100x is 2.33 (true per-metal stats) x 2.82 (cost^1 size ruler) x 2.02 (alpha missing the stockpile
volley) x up to 3 (record over a score that already holds the gap), less what outr takes off legkark late.

**legphoenix against the ground labs: core 4.94 against 0.64 (legkark, 7.8x) and 1.74 (leginc, 2.8x); fac-ppc
4.9-8.8 later.**

| term | v legkark | v leginc | true or artefact |
|---|---|---|---|
| dps 1,178 | 10.8 | 1.19 | artefact: `skybeam` is 145 a tick, swept for 2.17 s (`sweepfire_firetime`, ~65 ticks of 0.033 s) every 8 s reload; every tick is counted as landing on one target and the sweep as sustained, with no pass time for the run |
| alpha 145 | 0.90 | 2.10 | artefact the other way: one tick of the sweep, not the run |
| hp 2,000 | 1.16 | 0.22 | number true; exposure to ground guns is not (only AA reaches it) |
| cost 450 | 0.69 | 5.11 | true |
| range in rangeT, 1,280 | 1.82 at shield 1 (2.68 v 1.47) | 1.37 (v 1.95) | artefact: 1,280 is `legphtarg`, a targeting-only bomb with 0 damage; the beam reaches 950 vertically, and a plane flying over its target is not kept out of reach by range |
| hpdisc | 1 | 1 v 1.24-1.36 | relHp < 1, so no discount; leginc loses 1.24-1.36 |
| ownT | 1.8 late (T1 at 0.556) | 1 | tier policy for every T1 unit, not air-specific |
| rec | 1.06 at start (s3) | | measured; no plane-specific term |

The T2 air plant's lead on the ground ruler is the sweep counted as sustained dps (10.8x of the 7.8x core lead
over legkark) and the targeting bomb's 1,280 range in rangeT (up to 1.8x more), with ownT adding 1.8x over every
T1 lab once T2 stands.

## Score reads: what `apex_score_read` fixes, and what it leaves (12-08)

Under test (validation.md): damage-only reach, volley alpha, an aircraft's sweep per pass. Full list of what moves:
`results/legion-air/2026-12-08-score-reads-l55.md`. Correction to the table above: legmos has no volley (its 4 is the
stockpile limit, one missile per 0.8 s), and legkark fires 2 projectiles a shot (alpha 360), so their alpha ratio is
2.86x, not 2.02x.

Found, not fixed:

- **Projectiles are missing from dps.** `CircuitDef.cpp` reads burst (`GetSalvoSize`) but not `GetProjectilesPerShot`
  for dps outside the sweepfire branch, so 25 defs read part of their rate: legkark (2 a shot), legcar, legbart,
  legvenator, leghades, legstronghold, legspbomber, legeshotgunmech, legeheatraymech, leganavycruiser,
  leganavybattleship, corsb, corkorg, some commanders and scavenger bosses. Left alone because `rawDps` feeds `power`,
  and through it threat, every army sum and the fight layer; a fix there moves all of them. A score-only fix would be a
  `GetScore*Dps` term like the sweep's.
- **EMP and paralyzer units read no damage.** A paralyzer's damage reaches the AI as 0 (armspid, corbw, armdfly, armemp
  read alpha 0 before and after), so under the arm their reach is 0 too and their score stays 0: they are never built
  as army. A true reading needs the stun as worth (stun seconds x the target's dps denied), not as damage.
- **Drone carriers score 0.** legvcarry, legspcarrier, armdronecarry, cordronecarry, leghive/legfhive: the launcher deals
  no damage, so alpha is 0 and the score is 0 with the arm on or off. Their worth is the drones' (`carried_unit`,
  `maxunits` are read into `droneName`/`droneCount`): score the drone def times the count, reach = launch range.
- **Ground and static sweeps** (legbastion, legaheattank, legehovertank, legamph) keep the whole sweep as if it stayed
  on one target; the arc is in the unit scripts, not the weapon defs.

## The record multiplier stacks on the stat score (found, his decision)

`UnitPPC` multiplies the stat score by `RecordMul` (this game's dealt/health record over its class bar, over the
field's mean, 30 s window). The stat score already predicts the exchange, so a type's measured trade is counted on top
of a prediction of the same thing: legmos v legkark reads 13x on stats and up to another 3x on record, against ~3.5x
measured. Design, not built:

- Posterior in the score's own units: ppc = prior^(1-w) x evid^w; prior = UnitPPC without the record; evid = the
  field's mean prior x Y(d)/Ybar, with Y(d) = YieldDealt/YieldSpent for the type and Ybar the army's metal-weighted
  yield; w = S/(S+K), S = metal spent on the type, K = the metal at which the record's noise equals the stat model's
  error, measured from the records.
- The 09-20 finding (the record ranks, it does not shrink the army): renormalise so the metal-weighted geometric mean
  of ppc over what we field stays where the prior puts it.
- The losing-type drop (`production.as` `:losing`, `RecordRaw < 1`) must read the same posterior against its class bar,
  or the record is counted twice again.
- Readers: `UnitPPC` and through it production prices, `FacBestPPC` and the yield block, `want_unit.as`, `want_plant.as`
  plant value; `RecordBar` in `want_plant.as`; earlyball's log.

Standing (12-08, L58): the 24-game first look on `apex_score_read` (results/legion-air/2026-12-08-score-reads-apex-score-read-paired-first-look-3-factions.md)
moved air up as a share of army metal in all three factions and Legion's minute-10 ground army down, direction only.
No more games on it; the arm stays 0 pending his decision on the record redesign above.
