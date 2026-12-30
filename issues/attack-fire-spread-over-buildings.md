# Attacking units spread their fire over many buildings

Reported 12-29 from hosted games on the beta lane. An attacking group shoots several buildings at once instead of
finishing one. Construction turrets repair what is hit, so a building that takes part of the group's fire survives,
and the attack kills little for the army it costs.

What is wanted: the group's fire goes onto one building until it dies, then the next, chosen so that the damage
landing on it outruns the repair in reach of it.

Not yet traced: which code picks a unit's target once the squad is engaged (stock fight classes since 2026-09-07),
whether units are left on the engine's own target choice, and how to measure it from a game (share of damage dealt
to buildings that then died, or enemy buildings hurt and still standing a minute later).

## 12-29: traced in code (not yet changed)

- One target per squad, and every unit is ordered onto it (`StockFight.inl` `StockAttack`), but the target is picked
  again from nothing on every update (about every 4 s) as the enemy nearest the squad's leader
  (`StockFindTarget`: distance only, no health, no damage already dealt, no memory of the last pick). When the
  leader shifts, another building is nearest and the whole group is moved onto it; the hurt one is left to repair.
- Each unit's order is re-sent every 3 s as move, attack, fight, set-target; the move interrupts the attack, a unit
  out of its own range gets no set-target, and until it reaches its ring point it shoots what is in reach.
- Each squad picks from its own leader, so two squads take two buildings.
- Nothing in either layer reads the enemy's repair near a target. The pieces for time-to-kill exist and are off
  under stock control (`SquadFire`, `FireAt`, `EnemyHp`, `AllocateFire` in `SquadTask.cpp`).
- Missing cost: the choice does not see the seconds of our fire a building needs to die (health left over our
  damage less their repair in reach), nor that fire already spent is refunded by repair once we leave.
- Proposed change (C++, `StockFindTarget`, candidates in contact only): rank by walk time plus health left over
  (our damage on that armour less repair in reach), over worth. A hurt building stays the pick because less is left
  of it; one out-repaired prices itself out and the turret feeding it ranks ahead.
- Against BARb hard the spread barely shows: buildings we killed carry 90-96% of the damage we dealt to buildings in
  two test games, so the fix needs an opponent that builds construction turrets and a new field on the damage log
  (damage that landed on buildings which then died, over all damage to buildings).
