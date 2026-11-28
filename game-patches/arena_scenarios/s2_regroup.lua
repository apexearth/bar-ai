-- S2, decline a fight when outgunned, then regroup (results/armynet/2026-11-27-scenario-gym-design.md).
-- Concentration: ours are two forces of eight Maces, A near their force and B 1,500 behind it; theirs are twelve
-- Maces, scripted to fight their way through A's spot toward B. Met one at a time, 8 against 12 and then 8 against
-- what is left, both of ours lose; met together, 16 against 12 wins with most of the force left. A falling back to B
-- and the two fighting as one is the known-good play. (11-28 control runs: with the enemy on the rules AI it often did
-- not engage, two Centurions decided every fight against Maces, and with A a small part of the force the two plays
-- scored alike.) Offsets in elmos from the map centre: x toward ally 1's start, z across.
return {
	limit = 5400,                 -- 3 minutes: long enough for B to arrive and the joined fight to finish
	gap = 150,
	result = "survive",           -- played to the limit unless our side is wiped
	score = "killed_minus_lost",
	jitter = 60,
	sides = {
		[0] = {
			units = {
				{ def = "armham", n = 8, x = -250, z = 0, pitch = 60, health = { 0.9, 1.0 }, group = "A" },
				{ def = "armham", n = 8, x = -1750, z = 0, pitch = 60, health = { 0.9, 1.0 }, group = "B" },
			},
		},
		[1] = {
			fight = { -1900, 0 },     -- scripted, the same every try
			units = {
				{ def = "armham", n = 12, x = 250, z = 0, pitch = 60, health = { 0.9, 1.0 } },
			},
		},
	},
	controls = {
		-- known bad: A fights where it stands, B walks up to join later
		stay = {
			{ who = "A", cmd = "fight", at = { 250, 0 } },
			{ who = "B", cmd = "fight", at = { 250, 0 } },
		},
		-- known good: A falls back to B; once A is within 400 of B, both fight
		regroup = {
			{ who = "A", cmd = "move", at = { -1700, 0 } },
			{ who = "A", cmd = "fight", at = { 250, 0 }, after = { "B", 400 } },
			{ who = "B", cmd = "fight", at = { 250, 0 }, after = { "A", 400 } },
		},
	},
}
