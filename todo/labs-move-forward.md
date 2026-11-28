# Labs at the back of the base move to the front

His 11-28, watching a normal game with the army model: a lab at the back of the base costs more than it looks.
Its units have to walk out through the base, so lanes must stay open through ground that economy could fill. The
AI should want to get rid of a rear lab, use that ground for economy, and build its labs at the front.

## What it asks for
- A standing lab is priced by where it stands: the ground its exit lanes keep empty (what economy would yield
  there) and the walk its units make to the front, against a lab at the front edge.
- When that price is paid back by a front lab (the front lab stands or is ordered first: our production never
  drops for the move), the rear lab is reclaimed and its ground and lanes are released to the base.
- New labs go to the front in the first place once the base has depth.

## What exists to build on
- `want_reclaim.as`: `PlantReplaced`, `PlantEnclosure`, `PlantReplaces` already retire a duplicate plant that a
  better-placed one replaces, and measure how enclosed a plant is.
- `base/grid.as` streets (`TUNE_STREETS`): the lanes kept open forward of our ground plants; their cells are the
  ground a rear lab costs.
- `sites.as` `LatheSite`: where a new plant goes (depth, door and forward refusals are logged as `lathe-site`).

## Test
The Mac (his word), so the PC stays free: games with a deep base, counting rear labs standing at minutes 15 and
25, lane cells kept open, units' mean walk from lab to the front, and the usual contract.
