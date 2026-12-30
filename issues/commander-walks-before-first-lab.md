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
