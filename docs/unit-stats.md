# Unit stats (v5, 2026-12-21)

The model knows a unit type only by numbers. Until 12-21 it had 33, and the weapon ones were wrong:

- every weapon that was not anti-air counted as damage to ground units: a coastal depth-charge launcher read as a
  240-metal land tower with range 600 (a test game built one 2,065 elmos from water; players build them within 200
  elmos 95% of the time, 120 of 735 sampled games);
- damage was read for armour class 0, which most anti-air weapons leave at the engine's 1: a rocket tower showed 0.6
  air damage a second instead of 66, flak 2 instead of 491, with range 0;
- the d-gun (manual fire), nukes (stockpiled), anti-nuke (interceptor, range 72,000), shields and paralyzers were
  summed into ground damage and range; both guns of a high/low artillery pair were counted;
- an extractor's yield (0.001 vs 0.004) and a converter's efficiency vanished under slog/5.

An agent audit (12-21) listed the rest a player knows and the stats did not say.

## What changed

Same 33 columns, three corrected (range, ground_dps, aa_dps), and 29 new ones after them (62 in all):

| stats | what |
|---|---|
| ground_dps, aa_dps, sea_dps, sub_dps | damage a second against land units (hover included), aircraft, ships, submarines |
| range, aa_range, water_range | the reach of the weapons that do the above |
| emp_dps | paralyzer damage |
| manual_dps, manual_range | manual-fire weapons (the commander's d-gun) |
| fire_energy, aoe | energy a second while firing; largest area of effect |
| stock_time, stock_metal, stock_energy, stock_damage, stock_range | stockpiled weapons (nukes, tactical missiles) |
| intercept_range | anti-nuke coverage |
| shield_radius, shield_power | shields |
| armored | damage taken while closed (pop-up turrets 0.25-0.5) |
| death_damage, death_aoe | the explosion when it dies (fusion 2,650 over 240) |
| transport_cap, transport_size | transports |
| need_geo, resurrect, cloak_cost, cloak_cost_moving | needs a geothermal vent; can resurrect; cloak upkeep |
| hover, ship, sub | how it moves |

Each kind of target is the set of unit types of that kind in the game being played. A weapon hits a kind in the
share of those types its target categories allow. A torpedo that is not a sub-missile never hits land or air, and a
weapon that is not a water weapon never hits submarines. Damage is against the armour class most types of that kind
have. Nothing uses a unit's name: modded and randomized games work the same way.

Before slog, metal_extract is multiplied by 1000 and convert_eff by 100.

## Where

- Recorder: `tools/replay_orders_widget.lua` (`weaponStats`, `fields`). New recordings carry all 63.
- Live AI: `native/ai/reader.cpp` `read_types`, the same in the same order (`native/src/tokens.h` STAT_NAMES).
- Games recorded before v5: `tools/unit_stats.py` plays a few seconds of one game per game version (54) and keeps its
  D lines. `examples.full_stats` gives each older view its version's stats, unit by unit, where the view's own cost,
  health, speed, build power and sight agree with the table. Unit names are only the lookup key, and the model never
  sees them. A unit that disagrees, as in a randomized game, keeps its 33 and zeros.
- Model: input layers widen (`opening_net.widen_stats`). Old weights go to their old columns and the new columns
  start at 0, so the first run continues from the last model.

## Known gaps

- The commander's underwater laser counts toward ground damage (it fires only when he is submerged).
- Geothermal vents are not in the inputs yet (features with no metal or energy are dropped).
- A commander's ground damage includes his underwater laser, which his unit script lets fire only while he is
  submerged. Nothing in the weapon's def says so, and the one rule that would catch it also catches real land guns
  (reviewed 12-21). Left as it is.
- stock_time is in frames (the engine multiplies the def's seconds by 30).
- Older views: a unit type that does not match its version's table keeps its other 30 stats and has no weapon stats
  (the old ones meant something else).
