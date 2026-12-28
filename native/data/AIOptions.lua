-- BARLearned options. Each can also come from the environment as BL_<KEY> (e.g. BL_DUMP_FRAMES).
local options = {
	{
		key = 'skill', name = 'Skill', type = 'number', def = 55, min = 0, max = 100, step = 0.1,
		desc = 'The player rating this seat plays as (an input of the network).',
	},
	{
		key = 'model', name = 'Model folder', type = 'string', def = '', maxlen = 256,
		desc = 'Folder with encode.onnx and heads.onnx (empty: the model shipped with this AI).',
	},
	{
		key = 'ort_lib', name = 'ONNX Runtime library', type = 'string', def = '', maxlen = 256,
		desc = 'The onnxruntime library file (empty: the one shipped with this AI).',
	},
	{
		key = 'seed', name = 'Seed', type = 'string', def = '0', maxlen = 24,
		desc = 'Seed of this seat\'s draws among the choices the network gives (0: a new one each game).',
	},
	{
		key = 'look_gap', name = 'Frames between quiet looks', type = 'number', def = 0, min = 0, max = 60, step = 1,
		desc = 'How often it looks when it gives no order (0: 10, or 20 with more than 4 players).',
	},
	{
		key = 'think_at_once', name = 'AIs thinking at once', type = 'number', def = 0, min = 0, max = 64, step = 1,
		desc = 'How many of these AIs may think at the same moment (0: no limit up to 4 players, else a fifth of the processor threads).',
	},
	{
		key = 'net', name = 'Network', type = 'bool', def = true,
		desc = 'Testing: off runs the reader and writer with no network.',
	},
	{
		key = 'dump_frames', name = 'Dump frames', type = 'string', def = '', maxlen = 256,
		desc = 'Testing: comma list of game frames at which to save what this seat knows (empty: none).',
	},
	{
		key = 'dump_dir', name = 'Dump folder', type = 'string', def = 'G:/bar-ai-archive/native-dumps', maxlen = 256,
		desc = 'Testing: where those files go.',
	},
	{
		key = 'test_orders', name = 'Test orders', type = 'bool', def = false,
		desc = 'Testing only: send a fixed list of orders to check that they land as given.',
	},
	{
		key = 'drill_list', name = 'Drill list', type = 'string', def = '', maxlen = 1024,
		desc = 'Testing only: a build list the commander starts a drill with (tools/drill.py).',
	},
	{
		key = 'trace', name = 'Trace', type = 'number', def = 0, min = 0, max = 1000, step = 1,
		desc = 'Debugging: log the first this many friendly units the reader sees, with frame and build progress.',
	},
	{
		key = 'pace', name = 'Time to think in fast games', type = 'number', def = 2, min = 0, max = 20, step = 0.5,
		desc = 'A game sped up runs at most this fast while the AI is thinking (0 = never slowed). Only in games without a screen.',
	},
	{
		key = 'sync', name = 'Wait for each decision', type = 'bool', def = false,
		desc = 'Testing only: the game waits for the network at every step, so a sped-up game gets every decision.',
	},
}

return options
