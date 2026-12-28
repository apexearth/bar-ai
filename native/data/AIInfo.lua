-- BARLearned: plays the orders a network learned from strong players' games (bar-learned, native/).
local infos = {
	{ key = 'shortName', value = 'BARLearned', desc = 'machine conform name.' },
	{ key = 'version', value = '0.1' }, -- AI version - !This comment is used for parsing!
	{ key = 'name', value = 'BAR Learned', desc = 'human readable name.' },
	{ key = 'description', value = 'Plays as strong players did in the same situation, learned from their games.',
		desc = 'this should help noobs to find out whether this AI is what they want' },
	{ key = 'loadSupported', value = 'no', desc = 'whether this AI supports loading or not' },
	{ key = 'interfaceShortName', value = 'C', -- AI Interface name - !This comment is used for parsing!
		desc = 'the shortName of the AI interface this AI needs' },
	{ key = 'interfaceVersion', value = '0.1', -- AI Interface version - !This comment is used for parsing!
		desc = 'the minimum version of the AI interface this AI needs' },
}

return infos
