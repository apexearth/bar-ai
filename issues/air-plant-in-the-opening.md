# Every seat raises an air plant in the opening

His 12-05, watching a hosted 2v2 at +50: both our seats had a ground lab and an air plant by about minute 4.5. The
plant's metal and build time are ground army and ground not taken, so the seats are weaker on land than they should
be. Every seat does it in every game. An air plant after about minute 10 is fine; in the opening it is wrong.

Contract check: `air_plant_early` ("air plant before min 8, no enemy air seen"): 1 when a seat orders a basic air
plant before minute 8 with no enemy aircraft seen up to then.

## Evidence (his 2v2, v0.5.24 install, 12-05 about 17:28-17:45)

| seat | builder | ordered at | decide line |
|---|---|---|---|
| t3 | commander | minute 2.5 (f 4534) | `produce/plant:armap v=4.27 (gain=14.12 m=1080 t=1199) why=draw over defence/protect v=3.67` |
| t2 | constructor | minute 3.4 (f 6159) | `produce/plant:armap v=18.37 (gain=20.14 m=889 t=1459) why=draw over buildpower/nano v=7.97` |

`airevery-stat` on both seats: `on=1`, `caution 1.00`, no enemy air (`foeAir=0`). At t3's order the plant's
production yield read `strike 0 ftr 0 look 0`, so it was bought on its constructor half (hands and expansion), not on
planes. At t2's: `strike 1.31 look 4.22`.

Not new in v0.5.24: `TUNE_AIR_EVERY = 1` in v0.5.23 too, and `issues/early-t2-no-army.md` (11-28) records an air
plant as every seat's second plant.

## Mechanism so far

- `TUNE_AIR_EVERY` prices an air plant on every seat (`want_plant.as`, `air/every.as`).
- The one term that holds it back for the army, `Air::EvSeatCaution()` (plant worth = the share of the army target
  the army holds), applies only in a 1v1 and to the front seat of a team with a sheltered rear, and only to the
  production half. In a 2v2 it reads 1.00 for both seats.
- The constructor half is never held back (10-20: air constructors raise the turrets). That half alone bought t3's
  plant at minute 2.5.

## Not yet known

- Which part of the constructor half is large at minute 2.5 (build-power gap, spilled metal, expansion): needs one
  game with the candidate breakdown logged (`plant-cand`, con / prod split).
- What army value over army target reads at minutes 2-8 at +50, so whether widening the caution to every seat and
  to the whole price holds the plant until the ground army stands, or barely moves it.

## Fix (built 12-05 in Unstable, not compiled in a game, not measured)

`Air::EvOpeningCaution()` (every.as): for a seat that is not the economy seat and has seen no enemy aircraft, an air
plant's whole price (constructor half and production half, want_plant.as) is multiplied by army standing over one
fill of the army's spend (`ArmyTargetFull - ArmyValue`), capped at 1. Past one fill nothing changes. No minute
threshold. The 1v1 and front-seat caution is as before on the production half.

On his game's figures (army target about 1,000-1,200 at minute 2-3, a few hundred of army) the multiplier would have
read 0.1-0.3: t3's plant 4.27 against defence 3.67, t2's 18.37 against a nano at 7.97; both would have lost.

Owed: one game for the compile and the `airevery-stat caution` reading; a paired set (2v2 and 4v4, +50) with the
contract check, army metal at minutes 5 and 10, the minute of the first air plant, and the head-to-head; a check that
late-game air (issue 129) is unchanged.

## 12-05 evening: second step, and installed in his v0.5.24 at his word

- A price cut alone was not enough: in a first 6-minute headless mirror on the patched v0.5.24 the caution read
  0.06-0.14, and one seat still ordered an air plant at minute 4.1 at v=0.59 over sense v=0.21 (a builder with weak
  alternatives). Same shape as the losing-record ruling of 09-20: a multiplier reorders, a drop stops it.
- Now: while `Air::EvOpeningCaution() < 1` an air plant is not a candidate (`plant-skip why=ground`,
  want_plant.as). Enemy aircraft seen frees a seat's first air plant only.
- Same seed, 12 minutes, 1v1 mirror at +50 (`matches/20261206-015450-...`): 0 script errors, no air plant on either
  seat; the plants ordered were the advanced lab (7.8 and 9.6 min) and a vehicle plant (11.5 min).
- Installed in both v0.5.24 script folders (engine and BAR.sdd) on his instruction, without a contract record or a
  reviewer pass. Originals kept; Unstable carries the same change.

Still owed: the paired set and contract record, a team game (the 1v1 path keeps its older production-half caution
as well), when air does arrive in a healthy game, late-game air unchanged, strike aircraft from a standing plant.

## 12-05 late: kept at his word

After a hosted game on the patched install he said it plays much better and the changes stay in his v0.5.24. In
the install and now in `ai/v0.5.24` (so a redeploy keeps them) and Unstable: the ground-first skip on the plant
route and the tech route, the first-plant-only enemy-air exemption, and the election refusing a want priced at
nothing (`zero-want skip`). Not committed. Originals: `runtime/v0524-airfix-12-05/orig`.
Owed still: the paired set and contract record; the reviewer's items (the bar's measure, aircraft bought from a
standing plant, advanced air plant copies, water maps, a single enemy scout freeing the first plant, the status line).

## 12-06: the kept bar on a poor seat, and a stricter one

Page: results/economy/2026-12-05-ground-before-air-...md. Comet Catcher 2v2 at +50, 24 seat-games per arm: air plant
before minute 8 with the fixes off 13, kept 0; before 12: 19, 3; kept by 14: 12. Income at minute 10: off 57.5, kept
62.4. On Greenest Fields (starved in the harness, income 12 at minute 10) the kept bar let 13 of 24 seats order an air
plant before minute 8: it reads the ground as held once the army stands at half its target, and a poor seat's target is
small. Requiring the army at its full target, its share of spend met and not outmassed gave 0 of 24 on both maps and no
air plant inside 14-16 minutes; when it would allow one is not measured, so it is not in Unstable (every.as is the
kept version). The share of spend alone reads full by minute 3. `air_plant_early` now counts the tech route too.
