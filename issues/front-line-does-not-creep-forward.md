# The tower line should grow forward as the army pushes

Reported 12-29: the front lines look good; they should keep moving toward the enemy as ground is taken.

To check first: whether the line (`military/arcfront.as`, the planner's front slots) is fixed at the cut between the
start boxes or follows ground held. If fixed, its position should follow what the army holds.

## Reading (12-29, code and three PC games 4v4 Comet + one 8v8)

The line does not grow past the middle. Of the gun-site generators only the extractor guard goes past it:
- army line and post (`military/arcfront.as`): the cut between the start boxes, post 400 behind; steps back under
  pressure, never forward.
- planner post guns (`PnLineOffers`) and front rows (`PnFrontLine`, planner.as ~3866): row 0 at the middle, row 1
  halfway back; a slot's worth is the extractor income BEHIND the middle shared over row 0, so income past the middle
  is worth nothing to any row.
- extractor guards (`PnMexGuardRow`): beside each extractor, also past the line. Every forward gun in the logs came
  from here.
- market wall (`protect_wall.as:351`): forced back to halfway.
Side finding: `hold=0.00` on every `pn-front` line of all four games (the weakest slot is always empty), so
`PnLineLets` never discounts ground behind the line.

Evidence (distance past the middle along our start to theirs): p55-s1, minutes 16-20: 26-31% of the army past the
middle, 2-4 of our extractors there, no gun past it (furthest gun -311, furthest extractor +967 by m24). p55-s3: guns
followed extractors one for one (13 and 13 by m24). Median gun placement stays at -370 to -660 from minute 8 to 28
in all three. Cells 8v8: 3 of 344 guns past the line.

Missing value: a row of guns in front of ground held past the middle keeps the income standing between the middle
and that row; no site carries it.

Proposal on file (not applied): a third row one light-tower range ahead of the furthest extractor the team holds,
priced on the income past the middle, and every row slot multiplied by the chance the gun stands (our influence over
ours plus theirs at the site). Contract check drafted: how far the furthest extractor past the middle leads the
furthest gun (673, 871, 389 on the three games). Open: the army's post stays 400 behind the middle, so a forward row
stands ahead of where the army waits unless the post follows it; what the influence reading counts must be checked
before the stand term is trusted.

Checked (`InfluenceMap.cpp:155-165, 362-440`): our influence sums mobile armed units and guns at their power and
every unarmed building at 2; theirs counts only enemies seen. So ours/(ours+theirs) reads 1 beside a lone forward
extractor on quiet ground and does not say whether the army is near. The stand term needs our mobile power within
reach against the wave expected there (`Military::UnitCoverAt` against `ThreatM`), not the influence ratio.
