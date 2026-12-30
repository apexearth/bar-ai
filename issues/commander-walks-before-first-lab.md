# The commander walks the map for far extractors before the first lab

Reported 12-29 from a watched multiplayer game (beta lane): a seat's commander walked far forward and into water
for single extractors before its lab, building no defence there.

Reading, that seat's log (`com-job` / `pn-assign`): start 2577,6341. Minute 0.1 a wind at home; minute 0.2 an
extractor chosen 2,514 away (`s=0.487 step=-1 src=0`), then ones 1,980 and 1,266 away; built one at about 1,100
from home; minute 0.9 a solar chosen back home, 1,901 away, then an extractor 765 further out; minute 1.4 a second
solar at home and the lab, chosen from 1,448 away. The lab's frame went down after minute 2. No extractor spot lies
near that start, and the far extractors come from a path outside the opening's steps (`src=0`).

Missing cost: the seconds the lab does not stand are its whole output lost, and the far extractor's price carries
none of it.

To do first: contract rows for the minute the first lab is placed and the distance the commander walked before it.

Same report, second part: a commander or constructor walks out, builds the light tower beside an extractor spot and
leaves the spot itself unbuilt. And the general point: some games open very well and others open like this and
never recover; the work is to raise the worst opening, not the average.

## 12-29: the stale plan (76d11c36)

Cause found for the far walk: the plan is repriced in rounds of about 8 s, and the commander's pick after his first
extractor was made on a plan priced before that extractor paid (the lab read 1,098 s to the extractors' 398; one
round later 770 to 1,107). A builder now waits for the next plan when the change in economic power times the walk
exceeds the time to that plan. First plant standing, 4v4 Comet: 1.45-3.55 min before, 0.60-1.54 after (three games,
two seeds). Contract row: "minute the first plant stood" (2.33-2.85 on the old games, 1.04-1.27 on the new).

Still open on this start: a plant job held with no engine order and dropped after 10-20 s (one seat lost 4 min), a
commander penned by its own two solars for over a minute, a solar built where the commander stood while the planner
read its project failed. Not yet reproduced on a start with no spot near.
