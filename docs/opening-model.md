# The opening model: design (2026-12-20, revised after his answers)

## What it learns
Every choice a player makes with the units that build (commander, constructors, labs, nano turrets) in the
opening, as the player gave it:
- place a building, queue several, or put one at the front of the queue
- cancel a queued building
- help another build (assist, repair)
- reclaim a tree, rock, wreck or unit, or an area
- move, patrol, fight, stop, wait
- a lab's next units: which, how many (shift ×5, ctrl ×20), repeat on or off

**When** it gives an order is learned too. What happens next (the building is started, finished, destroyed,
or never started) is what it sees afterwards, not something added on top.

From 1v1s and 8v8s, team games first. It will mostly play team games, so it is judged mainly on them, and on
1v1s as well. The seat (front, back, air) is not given. The model sees where its allies and enemies start and
works out its own role.

The team games it trains on are mixed by how often each team size and map is played online, so what it learns
matches the games it will meet.

## What it sees (only what a player could see)
- **The map:**
  - ground height and water on a coarse grid
  - metal spots
  - trees, rocks and wrecks with what reclaiming them gives
  - wind range, tidal strength, map size, start positions
- **Its own side:**
  - every unit and building: stats, position, health, build progress
  - each builder's queue, i.e. its plan as shown on screen
  - metal and energy in store, income and spending
  - the clock
  - its own last ~20 orders
- **Allies:** their units, buildings and queues' results (what allies see of each other).
- **The enemy:** only what has been in sight, with where and how long ago, plus radar dots as "something here".
- **Every unit by its stats**, never its name.

## What it outputs
Every third of a second (the replay's sampling step) it decides whether to give an order now. Most of the time
it doesn't: players give a constructor or lab order about every 1-2 seconds in the opening. When it does, the
order is chosen in parts:
1. **Which units:** one or several of its own. Players often order a few constructors together.
2. **What kind of order** (the list above), and whether it replaces the queue, joins its end or goes in front.
3. **What and where, as needed:**
   - what to build, scored from the stats of each option the units can build
   - where, as a cell on a grid around the units, then the exact spot and facing
   - which unit or feature to help or reclaim, from those in view
   - how many, for a lab

The game carries the order out as given. Nothing of ours edits it. The engine's placement check may refuse a
spot, and then the next most likely spot is taken.

## How it picks, so games differ
- It draws from its predicted chances. Whatever players did 60% of the time in a situation, it does about 60%
  of the time there.
- **One style per game.** Players are consistent: 66% open with their usual lab. Each player with several games
  gets a style learned from them. In play the AI keeps one style for a whole game and draws another the next.
- **Skill is an input.** It learns from every player, told each one's rating. In play the rating is set high,
  so it plays like the stronger players while still learning the common moves from everyone. Every check is
  also reported by skill band, and the setting itself is tested: does a higher rating change what it builds?

## Its shape
- One network reads everything above as a list of items and lets each item weigh the others. The items are
  each unit, building, feature, metal spot and map cell, plus the clock and the economy.
- The parts of the order are read from it in turn.
- A few million weights; one training run should take about an hour on the 4060 Ti.

## How it is checked (step 4)
- **What it's tested on:** team games and 1v1s it never saw, and separately maps it never saw.
- **The comparison:** for each part of the order, always guessing the most common answer. Scored by how often
  its first choice is the player's, and how likely it found what the player actually did.
- **Timing:** does it give orders at the rate players do, and at the same moments (after a building finishes,
  after seeing the enemy)?
- **Map:** same moment, different map. Does the lab or wind versus solar shift the way players' did?
- **Scouting:** same moment with and without the enemy units seen. Does it change, and in the direction players
  changed?

## Data it needs (being recorded)
The recorder now also writes:
- each builder's queue whenever it changes
- what each cancel took out of a queue
- trees, rocks and wrecks with their reclaim value
- every unit's full stats and build options
- the map's wind and tide

All 2,307 downloaded games are being recorded again in this format: the 496 team games on the desktop, the
1,811 1v1s on the Mac.

## Left for later
Army units and scouting with units come in stage 2, with the same order format.
