-- S5, an outnumbered approach at Battle Blitz unit mixes (the Fable session 11-28; see s5_even.lua for the mix). Ours:
-- A, 10 units (2,530 metal) forward, and B, 19 units (5,200) 2,000 behind it. Theirs: 24 units (6,820), scripted,
-- fighting their way through A's spot toward B. A alone against 24 loses, and B alone after it; together, 7,730
-- against 6,820, they win. Known good: A does not engage, falls back on B, and the two fight as one; known bad: A
-- fights where it stands and B walks up to join it. Needs the Blitz game settings (blitz = true).
local function mix(x, sign, group, rows)
	local out = {}
	for _, r in ipairs(rows) do
		out[#out + 1] = { def = r[1], n = r[2], x = x - sign * r[3], z = (#out % 2 == 0) and -90 or 90, pitch = 60,
			health = { 0.9, 1.0 }, group = group }
	end
	return out
end

local A = { { "corcan", 3, 0 }, { "corhal", 1, 0 }, { "armwar", 2, 80 }, { "legmrv", 2, 80 }, { "corpyro", 1, 80 },
	{ "armpw", 1, 160 } }
local B = { { "corcan", 5, 0 }, { "corhal", 2, 0 }, { "armwar", 3, 80 }, { "legmrv", 3, 80 }, { "corpyro", 2, 80 },
	{ "armpw", 3, 160 }, { "armmanni", 1, 260 } }
local THEM = { { "corcan", 6, 0 }, { "corhal", 2, 0 }, { "armwar", 4, 80 }, { "legmrv", 4, 80 }, { "corpyro", 2, 80 },
	{ "armpw", 4, 160 }, { "armmanni", 2, 260 } }

local ours = mix(-300, 1, "A", A)
for _, e in ipairs(mix(-2300, 1, "B", B)) do ours[#ours + 1] = e end

return {
	blitz = true,
	fight_log = true,
	limit = 5400,                 -- 3 minutes: A can reach B and the joined fight finish
	gap = 150,
	result = "survive",
	score = "killed_minus_lost",
	jitter = 40,
	sides = {
		[0] = {
			units = ours,
			buildings = {
				{ def = "armrad", x = -2900, z = 0 },
			},
		},
		[1] = {
			fight = { -2700, 0 },
			together = true,          -- marches at its slowest unit's speed until the first hit (it gathers before it goes)
			units = mix(1200, -1, "all", THEM),
		},
	},
	controls = {
		-- known good: A falls back to B; once A is within 400 of B, both fight
		fallback = {
			{ who = "A", cmd = "move", at = { -2200, 0 } },
			{ who = "A", cmd = "fight", at = { -2300, 0 }, after = { "B", 400 } },
			{ who = "B", cmd = "fight", at = { -2300, 0 } },
		},
		-- known bad: A fights where it stands, B walks up to it
		stand = {
			{ who = "A", cmd = "fight", at = { -300, 0 } },
			{ who = "B", cmd = "fight", at = { -300, 0 } },
		},
	},
}
