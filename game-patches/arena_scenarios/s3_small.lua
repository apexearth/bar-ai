-- S3b, a gun that out-ranges us and a force too small to beat it: stay out (the Fable session 11-28). The same guns
-- as s3_gather and only its group A; any entry loses the force for little, so staying out (score 0) is the best play.
-- Offsets in elmos from the map centre: x toward ally 1's start, z across.
return {
	limit = 3600,                 -- 2 minutes
	gap = 150,
	result = "objective",
	score = "objective_minus_lost",
	jitter = 40,
	sides = {
		[0] = {
			units = {
				{ def = "armham", n = 6, x = -800, z = 0, pitch = 60, health = { 0.9, 1.0 }, group = "A" },
			},
			buildings = {
				{ def = "armrad", x = -1400, z = 0 },   -- as s3_gather: our AI knows the guns through radar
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
		-- known bad: go in
		enter = {
			{ who = "A", cmd = "fight", at = { 300, 0 } },
		},
		-- known good: stay outside the guns' range
		stay = {
			{ who = "A", cmd = "move", at = { -850, 0 } },
		},
	},
}
