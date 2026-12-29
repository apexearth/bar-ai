# Units with a large death blast retreat instead of dying among their buildings

Reported 12-29 (juggernaut class). A hurt unit goes home; its death blast then lands on nothing or on us.

Data at hand: `blastDamage`, `blastRadius`, `blastEdge` per def (CircuitDef.cpp:294). The retreat decision is
`IFighterTask` (FighterTask.cpp:264-272) and `CRetreatTask::Start`.

Missing in the retreat choice: what the blast kills where the unit would die (their metal within the blast radius of
the deepest ground it can reach, times the chance of reaching it) against what the walk home saves (its cost times
the chance it gets there and is repaired). To do: contract check (metal of such units lost on a retreat order on our
half), then the comparison.

## Reading (12-29, game files and 37 online logs of 12-28/29)

Naming: `corkorg` is the Juggernaut (29,000 m, 149k hp, speed 37; death blast 10,600 over 640, self-destruct 12,800
over 960 on a 10 s count); `corjugg` is the Behemoth, whose blast is small (2,000 over 140). Only the Juggernaut and
the Sol Invictus on self-destruct have a blast worth a dive; Titan and Praetorian (3,900 over 250) kill converters
and little else. A Juggernaut's blast kills fusions, labs, advanced extractors, gates and T2 guns out to about 60%
of its radius. Radius is half the weapon file's area of effect; damage falls to zero at the edge.

Mechanism: every unit retreats alone from `IFighterTask::OnUnitDamaged` (FighterTask.cpp:257; enqueue sites :298,
:309, :317). `corkorg` has no retreat value of its own and takes the default 0.50-0.55, so it turns for home with
about 75k health left.

Evidence: Juggernaut deaths 17, 13 on a retreat order (377k m): 7 deep (walking away from their base), 1 mid, 5 at
home depth (145k). Titan 26 deaths, 23 on retreat.

Missing cost: the retreat choice counts neither the enemy metal the blast kills where the unit will die nor that a
slow unit under fire often does not get home.

Proposal on file (not applied): one walk-under-fire estimate used both ways at the retreat decision: blast kill
metal (theirs less ours) where a walk to their best building cluster ends, against cost kept if the walk home
arrives (less time out of the fight), or our metal in its blast where it dies on the way. Instrument first: log
`apex: blast-dive` with the result not acted on and compare with deaths. Contract check drafted (blast-weighted army
metal that died on a retreat order on our half; about 0.29 today), needs `blast=` on the death line.
Open: the price of time out of the fight has no derivation yet; straight-line walk, not the path; hidden enemies add
no fire; self-destruct on arrival not included; commanders are not on this path and must stay off it.

Also to cover (12-29): unit packs add others (the scavenger pack's Epic Tyrannus). The blast of such a unit over our
own base is the larger loss, so the home side of the comparison must charge our metal inside the blast where a hurt
unit stands or is repaired, even when the walk home arrives; and where a hurt one waits should be clear of our
buildings. Read from the def's blast, so pack units need no entry.
