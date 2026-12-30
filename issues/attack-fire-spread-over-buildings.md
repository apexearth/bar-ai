# Attacking units spread their fire over many buildings

Reported 12-29 from hosted games on the beta lane. An attacking group shoots several buildings at once instead of
finishing one. Construction turrets repair what is hit, so a building that takes part of the group's fire survives,
and the attack kills little for the army it costs.

What is wanted: the group's fire goes onto one building until it dies, then the next, chosen so that the damage
landing on it outruns the repair in reach of it.

Not yet traced: which code picks a unit's target once the squad is engaged (stock fight classes since 2026-09-07),
whether units are left on the engine's own target choice, and how to measure it from a game (share of damage dealt
to buildings that then died, or enemy buildings hurt and still standing a minute later).
