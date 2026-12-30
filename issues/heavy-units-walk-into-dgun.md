# Heavy units walk into a cloaked commander's D-gun

Reported 12-29 from a hosted game: the first Titan sent forward was killed at once by a D-gun. A heavy unit
advances with nothing cheap ahead of it, so a cloaked commander on its path is found by the heavy unit itself.

What is wanted: cheap units go ahead of the expensive ones and uncover what is cloaked on the way, so the first
thing a hidden commander can shoot is not the most expensive unit we own.

Known in code: `ISquadTask::DGunKeepOut` keeps a unit that outranges and outruns a seen D-gun carrier at a
distance; it does nothing about one that is not seen, and a slow heavy unit does not outrun a commander.
Not traced: how a lone heavy unit is released forward, and what the loss of it to an unseen D-gun is priced at.
