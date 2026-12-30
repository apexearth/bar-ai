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

## 12-29: the lost plant jobs, traced (three removers, not one)

- Late order lays a stray frame: an extractor order still in flight lands after the commander is on the plant job;
  the frame is not the plant's, so `BuilderManager.cpp:581-595` reads it as lost and reassigns him to it with no log
  line. Fix is C++: finish the frame as a repair job and keep the plant, and label the reassign.
- Stuck watch aborts the plant (`stuck.as:160`, "no engine order, re-electing"), 10 s after the start, three times
  on one seat. Why the engine holds no order is not known; the same commanders needed a build re-send on the solar
  before. Needs a game with `apex_task_trace=1`.
- A lone commander's small energy job is moved to where he stands (`EnergyTask.cpp:87-107`, stock), ignoring the
  site the planner priced; two solars moved this way penned one commander in. The planner then reads such a project
  as failed (done is counted within 96 of the asked spot only; `planner.as:4938`), though the building stands.
- A wall that pens a unit is asked about once: the id was recorded before the blast-damage verdict, so a spared
  solar was never weighed again as the wait grew. Fixed in the script (`unstick.as`), not yet run in a game.
- Still unpriced: a penned commander is charged his own metal over 300 s, not the plant he owes.
