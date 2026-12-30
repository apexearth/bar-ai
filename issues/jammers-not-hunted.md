# Enemy radar jammers are flown over and left standing

Reported 12-29 from a hosted game: our aircraft pass over enemy jammers without attacking them. A jammer hides
what is under it from radar, so everything it covers is never scored as a target and never bombed.

What is wanted: jammers are high-value targets for bombers, and for raider squads where that can be done without
disturbing how raids already work.

Not traced: whether a jammer is scored at all by the bomber target choice (`CBombTask` scores what is in sight or
remembered; a jammer is cheap, so by metal it ranks low), and what worth to give it: the value of what its
radius hides, which is the same idea as pricing a counter by what it unlocks.
