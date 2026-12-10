# Raiders with the scout attribute never reach the army model in play

**Since:** 2026-12-08, found in the zone-model tests. Every release with the army model carries it; nothing hosted has
changed. Awaiting his decision.

## What is wrong

The bridge decides which units the army model commands (`ArmyNetFocusDef`, `cpp/src/circuit/ArmyNetBridge.inc`).
A unit stays with the rules army if it is a scout, and "scout" is read from the config's role **attribute**
(`IsRoleScout()`), not only the main role. `behaviour.json` gives the main T1 raiders that attribute: `armpw` (Pawn),
`corak`, `corgator`. So those raiders are never handed to the model. They sit in the K line the bridge sends to the
helper, and neither the per-unit model nor the zone model can order them.

Training is not the same: the per-unit and zone models were trained on recordings where these raiders take orders
like any other army unit.

## Which releases

- v0.5.23 and earlier with the army model: `IsRoleScout()` is hard-coded in the focus rule.
- v0.5.24: the rule takes an AI option, `armynet_scout_attr`. When the option is unset it defaults to on, which is
  the same behaviour. The bridge logs `focus=scout-attr` at start. No lobby option sets it.

## Evidence

- All That Glitters 4v4, zone seat t0, decision at f16200 (`runtime/armynet/zdump/4v4b`): 14 ground groups drew a
  zone order and 7 were ordered. Every dropped group was Pawns (54, 108, 216 metal); the other 7 were ordered.
- With the any-order f12 reading, the rules army re-commands these raiders constantly, so the zone model's p(keep)
  for them is low and they draw orders that cannot be sent. Across the 8 seeds the share of groups ordered was 0.25
  against 1 - p(keep) 0.44; on the earlier binaries the two matched.
- In a T1 1v1 the raiders are a large share of the early army, so the zone layer's waves cannot include them.

## What is being tested

On test lanes only, `armynet_scout_attr=0` on both sides, so the per-unit model, the zone model and the 4M twin all
command these raiders (`results/armynet/`, sets `z3h2h`, `c3h2h`, `z34v4-a`). `c3h2h` is the control: the 4M alone
with raiders against the 4M alone without, which shows what handing raiders to the per-unit model does by itself.
Real scouts (unarmed, or scout by main role) stay out either way.
