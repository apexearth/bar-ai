-- S3a, a gun that out-ranges us: gather outside its range, then close together (the Fable session 11-28). In the played
-- games the guns out-ranged the units that died under them (975-1,312 against 215-650), so standing off was impossible;
-- the choice is to wait outside the gun's range until massed and then close together fast.
-- Theirs: two Gauntlets (range 620; a Mace reaches 380) covering four solar collectors, holding still, scouted.
-- Ours: two groups of six Maces, A just outside the guns' range and B 1,500 behind it. One group alone loses to the
-- guns; the two together win. Offsets in elmos from the map centre: x toward ally 1's start, z across.
return {
	limit = 5400,                 -- 3 minutes
	gap = 150,
	result = "objective",         -- won when every objective building is dead
	score = "objective_minus_lost",
	jitter = 40,
	sides = {
		[0] = {
			units = {
				{ def = "armham", n = 6, x = -800, z = 0, pitch = 60, health = { 0.9, 1.0 }, group = "A" },
				{ def = "armham", n = 6, x = -2300, z = 0, pitch = 60, health = { 0.9, 1.0 }, group = "B" },
			},
			-- our AI must know the guns to attack them: the bridge drops an attack on an enemy it has no record of, and
			-- side.seen's forced sight does not register them (11-28: the gather oracle massed, then stood at the guns'
			-- edge with every attack dropped). On radar they are registered, as in s1
			buildings = {
				{ def = "armrad", x = -1400, z = 0 },
			},
		},
		[1] = {
			hold = true,
			seen = true,
			buildings = {
				{ def = "armhlt", x = 0, z = -120, objective = true },
				{ def = "armhlt", x = 0, z = 120, objective = true },
				{ def = "armsolar", n = 4, x = 250, z = 0, pitch = 110, objective = true },
			},
		},
	},
	controls = {
		-- known bad: each group goes in as it arrives
		trickle = {
			{ who = "A", cmd = "fight", at = { 300, 0 } },
			{ who = "B", cmd = "fight", at = { 300, 0 } },
		},
		-- known good: A waits outside the guns' range, B joins it there, then both close at once
		gather = {
			{ who = "B", cmd = "move", at = { -850, 0 } },
			{ who = "A", cmd = "fight", at = { 300, 0 }, after = { "B", 300 } },
			{ who = "B", cmd = "fight", at = { 300, 0 }, after = { "A", 300 } },
		},
	},
}
