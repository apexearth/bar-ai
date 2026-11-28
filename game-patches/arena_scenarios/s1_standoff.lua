-- S1, long range against a defended cluster (results/armynet/2026-11-27-scenario-gym-design.md).
-- Ours: six Shellshockers (artillery, range 710). Theirs: an economy cluster covered by two Sentries (430) and a
-- Beamer (490), holding still. Standing outside the towers' range kills them from there, then the economy; walking in
-- loses the artillery. Offsets in elmos from the map centre: x toward ally 1's start, z across.
-- The Shellshocker sees 364, less than a Sentry's 430: without the radar tower behind it, every attack walked it in
-- until it saw its target, inside the towers' range (11-28 control runs: walkin and standoff both killed nothing).
return {
	limit = 5400,                 -- 3 minutes
	gap = 150,
	result = "objective",         -- the try is won when every objective building is dead
	score = "objective_minus_lost",
	jitter = 60,
	sides = {
		[0] = {
			units = {
				{ def = "armart", n = 6, x = -1100, z = 0, pitch = 70, health = { 0.9, 1.0 }, group = "art" },
			},
			buildings = {
				{ def = "armrad", x = -1300, z = 0 },   -- radar 2,100: the whole cluster on radar from outside its range
			},
		},
		[1] = {
			hold = true,
			seen = true,    -- scouted: the cluster stays in ally 0's sight (the model knows only what it has seen)
			buildings = {
				{ def = "armllt", x = 0, z = -160 },
				{ def = "armllt", x = 0, z = 160 },
				{ def = "armbeamer", x = 60, z = 0 },
				{ def = "armsolar", n = 4, x = 300, z = 0, pitch = 110, objective = true },
				{ def = "armestor", n = 2, x = 420, z = 0, pitch = 160, objective = true },
				{ def = "armwin", n = 6, x = 520, z = 0, pitch = 70, objective = true },
			},
		},
	},
	controls = {
		-- known bad: walk into the cluster, then fight there (the in-game fault: a move order carries the force inside
		-- the guns' range before it engages; 11-28: a fight order alone stops to shoot from 710, outside the 430-490
		-- towers, so it won every try like the standoff)
		walkin = {
			{ who = "art", cmd = "move", at = { 250, 0 } },
			{ who = "art", cmd = "fight", at = { 350, 0 }, queue = true },
		},
		-- known good: attack the towers in turn (each unit stops at its own range), then the economy
		standoff = {
			{ who = "art", cmd = "attack_defences" },
			{ who = "art", cmd = "attack_objective", queue = true },
		},
	},
}
