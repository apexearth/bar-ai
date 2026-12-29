# Units with a large death blast retreat instead of dying among their buildings

Reported 12-29 (juggernaut class). A hurt unit goes home; its death blast then lands on nothing or on us.

Data at hand: `blastDamage`, `blastRadius`, `blastEdge` per def (CircuitDef.cpp:294). The retreat decision is
`IFighterTask` (FighterTask.cpp:264-272) and `CRetreatTask::Start`.

Missing in the retreat choice: what the blast kills where the unit would die (their metal within the blast radius of
the deepest ground it can reach, times the chance of reaching it) against what the walk home saves (its cost times
the chance it gets there and is repaired). To do: contract check (metal of such units lost on a retreat order on our
half), then the comparison.
