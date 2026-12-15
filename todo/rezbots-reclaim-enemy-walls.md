# Rezbots reclaim enemy walls when safe (12-11)

Rezbots should take enemy walls (dragon's teeth and fortification walls) when they can do it safely: the metal
comes back to us, and a wall gone opens the lane their wall was closing.

## What exists

- `manager/builder/rules_rezzer.as`: rezbots resurrect and reclaim wrecks; their sites are judged by `InEnemyReach`,
  `RezThreat` and `NearConDeath`. No enemy unit is ever a rezbot target.
- `manager/brain/market/defreclaim.as`: nano turrets reclaim enemy units in their reach (`ai.TurretsReclaimEnemy`).

## To build

- An enemy wall is a reclaim want for a rezbot: its metal plus what the open lane is worth to our army, priced
  through the same risk model the rezbot's wreck sites use (no enemy weapon covering the wall, no recent con death
  there), charged the walk and the reclaim time.
- Check first whether the engine reclaims an enemy unit on a plain reclaim order (the patrol only does it under
  META_KEY; see the defreclaim.as header), and whether a wall can be reclaimed at all in this game version.
- Instrument: a log line per wall taken (metal, time, the bot's survival), and a count of walls taken vs rezbots
  lost on the way.
