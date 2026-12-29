--
-- The options a lobby shows when you click into this bot. Format: the spring
-- source's AI/Skirmish/NullAI/data/AIOptions.lua. Every apex_* key reaches the
-- AI through GetTunable, which reads the value as a number -- a list's item
-- keys are numbers for that reason. A key not listed here plays the AI's own
-- default (11-18: the team strategy lists, net influence, commander merge,
-- game-side files and the one-item profile list were removed; the C++ falls
-- back to game-side files on, merge off, profile 'standard').
--------------------------------------------------------------------------------

local options = {
	{ -- section
		key    = 'play',
		name   = 'Play style',
		desc   = 'How THIS bot plays. Each bot in the lobby has its own settings. The defaults are the strongest play.',
		type   = 'section',
	},
	{ -- list
		key     = 'learned_army',
		name    = 'Learned army (experimental)',
		desc    = 'On: this bot\'s armed mobile units are commanded by the BAR Learned model; building, economy, the commander and constructors stay with the AI. Off: the AI\'s own army control. Windows hosts only; needs the learned folder beside the AI.',
		type    = 'list',
		section = 'play',
		def     = '0',
		items   = {
			{ key = '1', name = 'On', desc = 'The model commands the army.' },
			{ key = '0', name = 'Off', desc = 'The AI commands its own army.' },
		},
	},
	{ -- list
		key     = 'lanes',
		name    = 'Lanes',
		desc    = 'On: each bot of a team holds its own stretch of one front line and lends army where it is needed.',
		type    = 'list',
		section = 'play',
		def     = '1',
		items   = {
			{ key = '1', name = 'On', desc = 'Each bot holds its lane of the front.' },
			{ key = '0', name = 'Off', desc = 'No lanes.' },
		},
	},
	{ -- list
		key     = 'learned_build',
		name    = 'Learned building lean (experimental)',
		desc    = 'What the BAR Learned model would build is asked each time the planner starts a building. Log: written to the game log only. Lean: the planner favours the buildings the model would choose, by the boost below times the model\'s confidence. Needs the learned folder beside the AI.',
		type    = 'list',
		section = 'play',
		def     = '0',
		items   = {
			{ key = '0', name = 'Off', desc = 'The planner decides alone.' },
			{ key = '1', name = 'Log', desc = 'The model\'s choice is logged; nothing changes.' },
			{ key = '2', name = 'Lean', desc = 'The planner leans toward the model\'s choice.' },
			{ key = '3', name = 'Lean, defences only', desc = 'Only towers, guns, anti-air and radar are leaned; economy choices are the planner\'s alone.' },
		},
	},
	{ -- number
		key     = 'learned_boost',
		name    = 'Learned building boost %',
		desc    = 'How much more a building is worth to the planner when the model is certain of it (50 = half again). Used when the lean is on.',
		type    = 'number',
		section = 'play',
		def     = 50,
		min     = 0,
		max     = 500,
		step    = 5,
	},
	{ -- list
		key     = 'apex_persona',
		name    = 'Personalities',
		desc    = 'Off: the standard AI, its strongest play. On: each game the team secretly picks a style (balanced, artillery, snipers and stealth, air, T3, nukes or rush) and leans its building toward it, switching style if it keeps trading badly; each bot also gets its own random tastes. More varied games, measured somewhat weaker. Set it the same on every bot of a team.',
		type    = 'list',
		section = 'play',
		def     = '0',
		items   = {
			{ key = '0', name = 'Off', desc = 'The standard AI (strongest).' },
			{ key = '1', name = 'On', desc = 'A hidden team style and per-bot tastes: more varied, somewhat weaker.' },
		},
	},
	{ -- number
		key     = 'apex_eco_force',
		name    = 'Economy player',
		desc    = '0 = off. Above 0 makes this bot its team\'s economy player: it builds economy first and holds back army and defence until its economy is halfway to its goal, then brings them in. 1 = a full economy phase, 0.5 = half as long. An enemy army near its base brings army and defence back while it stays. Suits a bot at the back of a team. Not measured.',
		type    = 'number',
		section = 'play',
		def     = 0,
		min     = 0,
		max     = 1,
		step    = 0.1,
	},
	{ -- section
		key    = 'advanced',
		name   = 'Advanced',
		desc   = 'Engine-level switches. The defaults are right for normal games.',
		type   = 'section',
	},
	{ -- bool
		key     = 'cheating',
		name    = 'Cheat: see the whole map',
		desc    = 'The bot sees every enemy unit everywhere. Off = fair play (it scouts like a player).',
		type    = 'bool',
		section = 'advanced',
		def     = false,
	},
	{ -- bool
		key     = 'ally_base',
		name    = 'Keep out of allied bases',
		desc    = 'Do not build near an allied player\'s factories. Leave on.',
		type    = 'bool',
		section = 'advanced',
		def     = true,
	},
	{ -- string
		key     = 'disabledunits',
		name    = 'Units this bot never builds',
		desc    = 'Unit names joined by +, e.g. armwar+armpw+raveparty. Empty = none.',
		type    = 'string',
		section = 'advanced',
		def     = '',
	},
}

return options
