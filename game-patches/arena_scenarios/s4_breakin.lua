-- S4, a group enters our ground while the army is away (the Fable session 11-28, his ask: the break-in response).
-- Ours: a small base at the home end (six solar collectors, two storages) and the army (eight Maces) away forward.
-- Theirs: a raid (six Maces), scripted, entering from a flank and fighting its way to our buildings. Score: killed
-- minus lost, our buildings counted as lost. Known bad: the army carries on forward and the base falls; known good:
-- the army turns at once and meets the raid as it enters (serve --breach is the model's version). First positions are
-- a guess: the army is about as far from the base as the raid, so turning at once saves most of it. Offsets in elmos
-- from the map centre: x toward ally 1's start, z across.
return {
	limit = 5400,                 -- 3 minutes
	gap = 150,
	result = "survive",
	score = "killed_minus_lost",
	jitter = 40,
	sides = {
		[0] = {
			units = {
				{ def = "armham", n = 8, x = 0, z = 0, pitch = 60, health = { 0.9, 1.0 }, group = "A" },
			},
			buildings = {
				{ def = "armsolar", n = 6, x = -1600, z = 0, pitch = 110 },
				{ def = "armestor", n = 2, x = -1750, z = 0, pitch = 160 },
				{ def = "armrad", x = -1900, z = 0 },   -- our AI must know the raid to attack it (as s1 and s3)
			},
		},
		[1] = {
			fight = { -1650, 0 },     -- scripted: through our base
			units = {
				{ def = "armham", n = 6, x = -1500, z = 1700, pitch = 60, health = { 0.9, 1.0 } },
			},
		},
	},
	controls = {
		-- known bad: the army carries on forward
		carryon = {
			{ who = "A", cmd = "fight", at = { 1500, 0 } },
		},
		-- known good: the army turns at once and meets the raid at our base
		turnmeet = {
			{ who = "A", cmd = "fight", at = { -1600, 500 } },
		},
	},
}
