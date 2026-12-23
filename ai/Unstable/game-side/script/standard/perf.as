/*
 * Section self-profiler over ai.ClockUs(). Wrap a hotspot with
 *   double t0 = Perf::T0();  ...  Perf::Add("name", t0);
 * and Flush() (called from AiUpdate) logs one line per section per game-minute:
 *   apex: perf sec <name> calls=N totalMs=X maxMs=Y
 * tools/frametime.py breaks these out. apex_perf=0 turns it all off.
 */

namespace Perf {

bool gInit = false;
bool gOn = false;
array<string> gNames;
dictionary gIndex;  // name -> gNames slot; Add() runs on every scope close
array<double> gTotalUs;
array<double> gMaxUs;
array<uint> gCalls;
int gNextLog = 0;

bool On()
{
	if (!gInit) {
		gInit = true;
		gOn = ai.GetTunable("apex_perf", TUNE_PERF) > 0.5f;
	}
	return gOn;
}

double T0()
{
	return On() ? ai.ClockUs() : 0.0;
}

void Add(const string &in name, double t0)
{
	if (t0 <= 0.0)
		return;
	AddUs(name, ai.ClockUs() - t0);
}

// A duration summed by the caller over many short spans, booked as one call.
void AddUs(const string &in name, double us)
{
	if (!On())
		return;
	int idx = -1;
	int64 slot = 0;
	if (gIndex.get(name, slot)) {
		idx = int(slot);
	} else {
		gNames.insertLast(name);
		gTotalUs.insertLast(0.0);
		gMaxUs.insertLast(0.0);
		gCalls.insertLast(0);
		idx = int(gNames.length()) - 1;
		gIndex.set(name, int64(idx));
	}
	gTotalUs[idx] += us;
	gCalls[idx] += 1;
	if (us > gMaxUs[idx])
		gMaxUs[idx] = us;
}

// Count-only section: an event worth tallying that has no duration.
void Note(const string &in name)
{
	if (!On())
		return;
	const double t0 = ai.ClockUs();
	Add(name, t0);
}

// MEASURED SIM SPEED vs realtime, smoothed -- the AI's own lag detector
// (apexearth 2026-08-18: "if the host can't handle what we're doing we need
// to clean up after ourselves"). Sampled over 3-second windows of game time
// against ai.ClockUs wall time; EMA so one hitch does not flip the state.
// Headless benchmark runs read far above 1x and never trigger it.
float gLagSev = 0.f;
int gNextLagLog = 0;
double gSpeedWall = 0.0;
int gSpeedFrame = -1;
float gSimSpeed = 1.f;
// What each level of the ladder bought, measured: sim speed while held at it (EMA) and the windows read.
array<float> gLvlSpeed = {0.f, 0.f, 0.f, 0.f};
array<int> gLvlN = {0, 0, 0, 0};
int gLagNoGain = 0;

// BEHIND THE SERVER (his 10-31: "we might be 10 seconds behind, and then, at 1x, we'll never catch up"). A host
// that only manages 1x reads as recovered on sim speed; how late our orders land says how far behind it is. Behind
// is the measured order lag past the lowest this game has read (its local floor, the probe's own ~1 s cadence)
// by more than that floor and a second. TUNE_LAG_BEHIND.
// The floor is the lowest of every reading, never under the probe's 1 s cadence, and is used from the 31st reading:
// a single 0.2 s first sample made it, and ordinary 1.7 s medians then read as behind for the rest of the game
// (12-03, mostly the second seat).
float gLagFloor = -1.f;
int gLagReads = 0;
float BehindS()
{
	if (ai.GetTunable("apex_lag_behind", TUNE_LAG_BEHIND) <= 0.f)
		return 0.f;
	const float lag = ai.GetOrderLagSec();
	if (lag <= 0.f)
		return 0.f;
	const float low = (lag < 1.f) ? 1.f : lag;
	if ((gLagFloor < 0.f) || (low < gLagFloor))
		gLagFloor = low;
	if (++gLagReads < 31)
		return 0.f;
	const float over = lag - gLagFloor;
	return (over > gLagFloor + 1.f) ? over : 0.f;
}

void TickSpeed()
{
	if (gSpeedFrame < 0) {
		gSpeedFrame = ai.frame;
		gSpeedWall = ai.ClockUs();
		return;
	}
	const int df = ai.frame - gSpeedFrame;
	if (df < 90)
		return;
	const double now = ai.ClockUs();
	const double wallS = (now - gSpeedWall) / 1.0e6;
	if (wallS > 0.001) {
		const float inst = float((double(df) / 30.0) / wallS);
		gSimSpeed = gSimSpeed * 0.7f + inst * 0.3f;
	}
	gSpeedFrame = ai.frame;
	gSpeedWall = now;
	const int lv = (gLagSev >= 3.f) ? 3 : int(gLagSev);
	gLvlSpeed[lv] = (gLvlN[lv] == 0) ? gSimSpeed : (gLvlSpeed[lv] * 0.7f + gSimSpeed * 0.3f);
	++gLvlN[lv];
	// THE SEVERITY LADDER (apexearth: "keep cutting back until we've caught
	// up"): every window still under the bar climbs it, every recovered
	// window walks it back down. 0 = fine; past 1 the deeper cuts unlock
	// (towers anywhere, surplus builders); past 2 the deepest (T2 army stops
	// when T3 runs). Recovery is measured, not assumed.
	// Lag is the game running slower than 1x, not slower than the host's set speed (his
	// 10-10): a 10x watch game at 97% of its set speed read as lag and cut every lower-tier
	// army line once T3 stood.
	const float bar = (SetSpeed() > 0.f) ? 1.f : 0.f;
	// ...and the cuts hold, and deepen, while we are behind the server, not only while the sim is under 1x
	const float behind = BehindS();
	// apex-patch (local) 169: lag is only a real slowdown (under apex_lag_speed x the bar, 0.3); being behind the server no longer climbs the ladder
	if (gSimSpeed < bar * ai.GetTunable("apex_lag_speed", TUNE_LAG_SPEED)) {
		// A CUT THAT BUYS NO SPEED IS LET GO (his 11-03: 16 seats at 1x sat at 3 for the rest of the game,
		// elections at 417 us, builders waiting 131 s on full banks, while the sim stayed at 0.88-0.97 and our
		// own time did not fall). Behind the server the cuts still hold: there they are catching up.
		bool climb = true;
		if (behind <= 0.f) {
			if ((lv > 0) && (gLvlN[lv] >= 3) && (gLvlN[lv - 1] >= 3) && (gLvlSpeed[lv] <= gLvlSpeed[lv - 1])) {
				gLagSev = float(lv) - 0.01f;
				climb = false;
				++gLagNoGain;
			} else if ((lv < 3) && (gLvlN[lv + 1] >= 3) && (gLvlSpeed[lv + 1] <= gLvlSpeed[lv])) {
				climb = false;
			}
		}
		if (climb) {
			gLagSev += ai.GetTunable("apex_lag_step", TUNE_LAG_STEP);
			if (gLagSev > 3.f)
				gLagSev = 3.f;
		}
	} else {   // apex-patch (local) 169: steps down whenever the speed is at or above the threshold
		gLagSev -= 0.2f;
		if (gLagSev < 0.f)
			gLagSev = 0.f;
	}
	if (!CatchingUp() && HostShort() && (ai.frame >= gNextLagLog)) {
		gNextLagLog = ai.frame + 30 * SECOND;
		AiLog("apex: HOSTSHORT speed=" + formatFloat(gSimSpeed, "", 0, 2) + " factor="
			+ formatFloat(ai.GetSpeedFactor(), "", 0, 2) + " -- elections at their average budget");
	}
	if (CatchingUp() && (ai.frame >= gNextLagLog)) {
		gNextLagLog = ai.frame + 30 * SECOND;
		AiLog("apex: CATCHUP speed=" + formatFloat(gSimSpeed, "", 0, 2) + " set=" + formatFloat(SetSpeed(), "", 0, 1)
			+ " -- elections budgeted per wall second");
	}
	if ((gLagSev > 0.f) && (ai.frame >= gNextLagLog)) {
		gNextLagLog = ai.frame + 30 * SECOND;
		AiLog("apex: LAG speed=" + formatFloat(gSimSpeed, "", 0, 2) + " set=" + formatFloat(SetSpeed(), "", 0, 1)
			+ " severity=" + formatFloat(gLagSev, "", 0, 1) + " behind=" + formatFloat(behind, "", 0, 1)
			+ " orderLag=" + formatFloat(ai.GetOrderLagSec(), "", 0, 1) + " floor=" + formatFloat(gLagFloor, "", 0, 1)
			+ " bought=" + formatFloat(gLvlSpeed[0], "", 0, 2) + "/" + formatFloat(gLvlSpeed[1], "", 0, 2) + "/"
			+ formatFloat(gLvlSpeed[2], "", 0, 2) + "/" + formatFloat(gLvlSpeed[3], "", 0, 2) + " noGain=" + gLagNoGain);
	}
}


// While lagging, the slow update and the builder elections run one second in Stretch() (his 11-25: behind the
// server there is almost nothing to decide; unit movement and fights stay every frame in the C++).
int Stretch()
{
	return 1 + int(gLagSev);
}

float LagSeverity()
{
	return gLagSev;
}

// THE SPEED THE HOST ASKED FOR, and never under realtime (apexearth 2026-10-03:
// watching at 10-20x the realtime bar never fired; "we don't want to let it get
// that bad"). In multiplayer the server's speed control lowers this factor once
// the busiest client's CPU passes ~75% (GameServer.cpp), so measured against
// realtime the first throttle already reads as lag -- before the game is
// visibly slow. Above 40x is a benchmark asking for "as fast as possible".
float SetSpeed()
{
	const float s = ai.GetSpeedFactor();
	if (s > 40.f)
		return 0.f;
	return (s > 1.f) ? s : 1.f;
}

float SimSpeed()
{
	return gSimSpeed;
}

// A HOST BEHIND THE SERVER CATCHES UP FASTER THAN THE GAME'S SPEED (his 10-19: players fall behind the
// server, and the AI host behind it stops operating properly). The lag ladder above reads only "slower
// than 1x", so the replay of the missed frames read as recovered while every one of them paid a full
// frame of AI work -- the backlog fed itself. Faster than the set speed, below a benchmark's, is the
// catch-up. TUNE_CATCHUP_WALL.
int gCuOn = -1;
bool CatchingUp()
{
	if (gCuOn < 0)
		gCuOn = (ai.GetTunable("apex_catchup_wall", TUNE_CATCHUP_WALL) > 0.f) ? 1 : 0;
	const float s = SetSpeed();
	return (gCuOn > 0) && (s > 0.f) && (gSimSpeed > s * 1.15f);
}

// THE HOST IS SHORT OF TIME: the server has lowered the game's speed below realtime (it does so once the
// busiest client's CPU passes ~75%, before anyone sees the game slow), the game already runs below 1x, or the
// host is catching up. A capped election budget costs play strength -- one heavy Odderon 8v8 with it always on
// was lost (army 0.36) where the uncapped one won -- so it is spent only while the host needs the time back.
bool HostShort()
{
	const float s = ai.GetSpeedFactor();
	return CatchingUp() || GameLagging() || ((s > 0.f) && (s < 0.995f));
}

bool GameLagging()
{
	return gSimSpeed < ((SetSpeed() > 0.f) ? 1.f : 0.f) * ai.GetTunable("apex_host_short_speed", TUNE_HOST_SHORT_SPEED);   // apex-patch (local) 169: its own 0.98; it only caps our election CPU budget
}

void Flush()
{
	if (!On() || ai.frame < gNextLog)
		return;
	gNextLog = ai.frame + 1800;
	for (uint i = 0; i < gNames.length(); ++i) {
		if (gCalls[i] == 0)
			continue;
		AiLog("apex: perf sec " + gNames[i] + " calls=" + gCalls[i]
			+ " totalMs=" + formatFloat(gTotalUs[i] / 1000.0, "", 0, 1)
			+ " maxMs=" + formatFloat(gMaxUs[i] / 1000.0, "", 0, 1));
		gTotalUs[i] = 0.0;
		gMaxUs[i] = 0.0;
		gCalls[i] = 0;
	}
}

}  // namespace Perf
