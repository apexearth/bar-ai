# Plants of different kinds answer the shared army gap by different rules

**Since:** 2026-12-08 (source read; found, not fixed). His 12-08: ground armies matter, most of all on smaller maps,
and the army should keep the intended portion of each kind of unit. Air's main exemption is under test as
`apex_air_yield` (validation.md 141); everything below is left as it is.

Every factory prices its own candidates against the army gap (`ConOrderForInner`, `brain/market/production.as`).
Three rules make a factory stand down for a better one: the better lines spend first (the `yield=` block), the most
owed line class (`linealloc`) and outdated units (`lineobs`). Plant kind is `PlantClass` (`want_plant.as:422`):
water for a floating or sub plant or one needing water, air for a plant whose only mobile output is flying
constructors and aircraft, land for everything else (amphibious complexes and land-built hover plants are land and
follow every rule a bot lab does).

## Air exemptions still standing (his ruling wanted after the `apex_air_yield` batch)

- (b) `linealloc`: only ground combat units define the classes a plant can serve (`production.as:3887`), and a plant
  with none never yields (`:3919`).
- (c) `lineobs`: an aircraft is outdated only by an aircraft (`lineobs.as:60-61`).
- (d) The lag cut, fewer lower-tier units while the host lags, skips air plants (`production.as:2158`, `!airLine`).
- (e) The gantry terms: the T3 spare-metal sink is ground only (`:2036`, `!AirPlant(fid)`); a T3 gantry above a plant
  takes that plant's gap (`gantryOver`, `:2096`) except where the gantry or the asking plant is an air plant.

## Sea (decided: NavyShare stays; nothing here is to be changed without his word)

- (f) A water plant has its own budget: `armyT0 = ArmyTargetFull() x NavyShare()` against `NavyValue()`
  (`production.as:1945-1955`); land plants get the rest. `NavyShare` (`army.as:252-276`) is the water's share of
  the map when land cannot reach the enemy, otherwise 0.75 for the naval lead until it holds the water, then what
  already floats (capped at 0.75): his 09-27/09-28 rulings.
- (g) After the better-lines cut, `WaterArmyGap` (`production.as:2148`, `army.as:639-648`) puts the full navy gap
  back, so with `NavyShare > 0` the cut does not bind a yard (seen in one Supreme Isthmus game, 12-08: `yield=2880
  betterCap=2880`, then `gap=8757 src=water`). With `NavyShare = 0` a yard yields like a land lab.
- (h) `lineobs`: a ship is outdated only by a ship, a land unit only by a land unit (`lineobs.as:62-63`).
- (i) The lag cut applies to T1 yards (`production.as:2158`), after the water restore.
- (j) `linealloc` applies in full: ships count as ground classes, so a yard can get `line-alloc-yield` when a land
  lab can serve the owed class.

## The sea ruler (found, not fixed)

- A torpedo-only ship is scored on its total dps against the field's SURFACE means (`WorthWetOnly`,
  `worth.as:491-493`), so a yard's `FacBestPPC` is not on a land lab's ruler. Sub immunity (`SubImmunityMul`,
  `army.as:620`) and an amphibious walker's water discount (`WaterFightMul`, `army.as:549`) sit in other prices,
  not in `UnitPPC`.
- `ArmyValue` drops units with `gSurfT <= 0.01` (`army.as:843`), torpedo-only ships among them, while `NavyValue`
  (`army.as:532-545`) keeps them. Land plants subtract `NavyValue` from an `ArmyValue` that never counted those
  ships (`production.as:1952-1954`, clamped at 0), so the land army reads smaller than it is while such ships float.

The aircraft ruler (why legphoenix reads above the ground labs and legmos far below legkark) is read term by term in
`legion-air-martyrs-not-mosquitos.md`.
