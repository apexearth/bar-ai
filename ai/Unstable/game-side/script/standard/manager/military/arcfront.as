namespace Military {

// OUR SIDE OF THE LINE IS OURS (his 12-21). The line is the ground both sides have equally far to walk to (C++ WalkFront.inc);
// where no way joins them, the perpendicular bisector between our start box and theirs.
// Each army waits on the line straight across from its own base and aims straight across it; anything of theirs on our
// side, unit or building, is a defend pool's target (C++ DefendTask), and the nearest seat pays the least walk. Equal
// stretches per seat sent the two seats whose bases share a row walking diagonally to the middle stretches, and one
// shared aim at the centre of their box (the middle of their half on Comet) drew every army there.

const string TV_ARC_HX = "archx", TV_ARC_HZ = "archz", TV_ARC_AT = "arcat";
const string TV_ARC_FX = "arcfx", TV_ARC_FZ = "arcfz";
const float ARC_BACK = 400.f, ARC_FOCUS_R = 1000.f;
int gArcAt = -999999;
int gArcLogAt = -999999;
AIFloat3 gArcFront(-1.f, 0.f, -1.f);
AIFloat3 gArcLine(-1.f, 0.f, -1.f);
AIFloat3 gArcAx(0.f, 0.f, 0.f);
float gArcLaneW = 0.f;

// THE SHARE OF THIS SEAT'S LANE THAT IS DRY: its part of the full width between the sides, water included, halfway to the
// next base on either hand and out to the map edge at the ends. The walkable front leaves water out, so no lane had any.
float gArcDry = 1.f;
float ArcDryShare(const AIFloat3& in M, const AIFloat3& in ax, float axLen, const AIFloat3& in lat, float tMin, float tMax,
		const array<float>& in hx, const array<float>& in hz)
{
	const float mine = (hx[0] - M.x) * lat.x + (hz[0] - M.z) * lat.z;
	float a = tMin, b = tMax;
	for (uint i = 1; i < hx.length(); ++i) {
		const float t = (hx[i] - M.x) * lat.x + (hz[i] - M.z) * lat.z;
		const float half = 0.5f * (t + mine);
		if ((t < mine) && (half > a))
			a = half;
		if ((t > mine) && (half < b))
			b = half;
	}
	int n = 0, dry = 0;
	for (float t = a; t <= b; t += 128.f) {
		for (int r = -1; r <= 1; ++r) {
			const float u = 0.12f * axLen * float(r);
			const AIFloat3 p(M.x + lat.x * t + ax.x * u, 0.f, M.z + lat.z * t + ax.z * u);
			if (!OnMap(p))
				continue;
			++n;
			if (ai.GetElevationAt(p) >= -20.f)
				++dry;
		}
	}
	return (n > 0) ? (float(dry) / float(n)) : 1.f;
}

bool ArcOurSide(const AIFloat3& in p)
{
	if (ai.WalkFrontLen() > 0.f)
		return ai.IsOurGround(p);
	return OnMap(gArcLine) && ((p.x - gArcLine.x) * gArcAx.x + (p.z - gArcLine.z) * gArcAx.z < 0.f);
}

void ArcFrontUpdate()
{
	if ((ai.frame - gArcAt < 5 * SECOND) || !Builder::gHomeSet) {
		if (OnMap(gArcFront)) {
			gLaneAt = gArcFront;
			aiSetupMgr.SetLanePos(gArcFront);
			ai.SetFrontPos(gArcFront);
		}
		return;
	}
	gArcAt = ai.frame;
	double _p = Perf::T0();
	const AIFloat3 me = Builder::gHomePos;
	ai.PublishTeamValue(TV_ARC_HX, me.x);
	ai.PublishTeamValue(TV_ARC_HZ, me.z);
	ai.PublishTeamValue(TV_ARC_AT, float(ai.frame));
	array<float> hx = {me.x}, hz = {me.z};
	array<Id>@ mates = ai.GetTeamIds();
	for (uint m = 0; (mates !is null) && (m < mates.length()); ++m) {
		const int t = int(mates[m]);
		const float at = ai.ReadTeamValue(t, TV_ARC_AT, -1.f);
		if ((t == ai.teamId) || (at < 0.f) || (float(ai.frame) - at > 30.f * float(SECOND)))
			continue;
		hx.insertLast(ai.ReadTeamValue(t, TV_ARC_HX, me.x));
		hz.insertLast(ai.ReadTeamValue(t, TV_ARC_HZ, me.z));
	}
	const float W = float(AiTerrainWidth()), H = float(AiTerrainHeight());
	const AIFloat3 lo = ai.GetNearestEnemyBoxMin(me), hi = ai.GetNearestEnemyBoxMax(me);
	AIFloat3 E, O;
	if ((lo.x >= 0.f) && (lo.z >= 0.f) && (hi.x > lo.x) && (hi.z > lo.z)) {
		E = AIFloat3(0.5f * (lo.x + hi.x), 0.f, 0.5f * (lo.z + hi.z));
		O = AIFloat3(W - E.x, 0.f, H - E.z);
	} else {
		O = me;
		E = AIFloat3(W - me.x, 0.f, H - me.z);
	}
	AIFloat3 ax = E - O;
	const float axLen = sqrt(ax.SqLength2D());
	if (axLen < 1.f) {
		Perf::Add("mil.arc", _p);
		return;
	}
	ax *= (1.f / axLen);
	const AIFloat3 lat(-ax.z, 0.f, ax.x);
	const AIFloat3 M(0.5f * (O.x + E.x), 0.f, 0.5f * (O.z + E.z));
	float tMin = 0.f, tMax = 0.f;
	for (float t = 0.f; t < W + H; t += 64.f) {
		if (!OnMap(AIFloat3(M.x + lat.x * t, 0.f, M.z + lat.z * t)))
			break;
		tMax = t;
	}
	for (float t = 0.f; t > -(W + H); t -= 64.f) {
		if (!OnMap(AIFloat3(M.x + lat.x * t, 0.f, M.z + lat.z * t)))
			break;
		tMin = t;
	}
	if (Market::MapHasWater()) {
		gArcDry = ArcDryShare(M, ax, axLen, lat, tMin, tMax, hx, hz);
		ai.PublishTeamValue(Market::TV_NAVDRY, gArcDry);
	}
	// THE POST STANDS IN FRONT OF WHAT THIS SEAT HOLDS, not of its lab: posts on the base rows left the middle of the line
	// open, their raiders walked through it, and the bottom-middle seat lost 19 extractors on its spots up the left
	// middle, the same spots two and three times (Comet 4v4 12-22). The row is the stake-weighted mean of the base and
	// every finished extractor of ours away from it, each at its capitalized stream.
	const float baseR = 800.f;
	float wS = Market::StakeAt(me, baseR);
	if (wS < 1.f)
		wS = 1.f;
	float sumS = wS * ((me.x - M.x) * lat.x + (me.z - M.z) * lat.z);
	const float T = ai.GetTunable("apex_stake_horizon_s", TUNE_STAKE_HORIZON_S);
	for (uint i = 0; i < Market::gLPos.length(); ++i) {
		if ((i >= Market::gLExtract.length()) || (i >= Market::gLIncome.length()) || (Market::gLExtract[i] <= 0.f))
			continue;
		const AIFloat3 q = Market::gLPos[i];
		if (!OnMap(q) || (q.distance2D(me) <= baseR))
			continue;
		const float w = Market::gLIncome[i] * Market::gLExtract[i] * T;
		sumS += w * ((q.x - M.x) * lat.x + (q.z - M.z) * lat.z);
		wS += w;
	}
	const float myS = sumS / wS;
	const float tr = (myS < tMin) ? tMin : ((myS > tMax) ? tMax : myS);
	AIFloat3 onLine(M.x + lat.x * tr, 0.f, M.z + lat.z * tr);
	// the same share of the walkable front to either side of us as of the straight one, within our own lane's part of it:
	// read on the bases alone, four seats stood within 500 of a front 4,200 long, two of them on one spot (Canis River)
	const float walkW = ai.WalkFrontLen();
	const bool isWalk = (walkW > 0.f) && (tMax > tMin);
	if (isWalk) {
		onLine = ai.WalkFrontAt(ai.LaneShare((tr - tMin) / (tMax - tMin)), lat);
		const AIFloat3 a = ai.WalkTowards(onLine, ARC_BACK, false), b = ai.WalkTowards(onLine, ARC_BACK, true);
		const AIFloat3 way = b - a;
		const float wayLen = sqrt(way.SqLength2D());
		if (wayLen > 1.f)
			ax = way * (1.f / wayLen);
	}
	// ...AND WHERE WE ARE NOT OUTWEIGHED: the line is geometry, and a seat of theirs that starts beside it has its base
	// and towers in reach of the post. The post steps back toward our base row until what we hold there is at least
	// what they do (the test the wounded already use for their heal post): one seat stood 6 of its units, 1,200 of
	// 2,000 metal of army, 600 from their bottom-middle base all game (Comet 4v4 12-28, his watch)
	float back = ARC_BACK;
	const float rowBack = isWalk ? onLine.distance2D(me) : (onLine.x - me.x) * ax.x + (onLine.z - me.z) * ax.z;
	float net = 0.f;
	for (;;) {
		AIFloat3 q(onLine.x - ax.x * back, 0.f, onLine.z - ax.z * back);
		if (isWalk)
			q = ai.WalkTowards(onLine, back, false);
		q.x = (q.x < 0.f) ? 0.f : ((q.x > W) ? W : q.x);
		q.z = (q.z < 0.f) ? 0.f : ((q.z > H) ? H : q.z);
		net = ai.GetNetInflAt(q);
		if ((net >= 0.f) || (back + 300.f >= rowBack))
			break;
		back += 300.f;
	}
	AIFloat3 stand(onLine.x - ax.x * back, 0.f, onLine.z - ax.z * back);
	const float halfAx = 0.5f * axLen;
	AIFloat3 across(onLine.x + ax.x * halfAx, 0.f, onLine.z + ax.z * halfAx);
	if (isWalk) {
		stand = ai.WalkTowards(onLine, back, false);
		across = ai.WalkTowards(onLine, halfAx, true);
	}
	stand.x = (stand.x < 0.f) ? 0.f : ((stand.x > W) ? W : stand.x);
	stand.z = (stand.z < 0.f) ? 0.f : ((stand.z > H) ? H : stand.z);
	across.x = (across.x < 0.f) ? 0.f : ((across.x > W) ? W : across.x);
	across.z = (across.z < 0.f) ? 0.f : ((across.z > H) ? H : across.z);
	aiSetupMgr.SetFoeBase(across);
	aiMilitaryMgr.SetFocus(onLine, ARC_FOCUS_R, 0.f, true, ai.frame + 10 * SECOND);
	gArcFront = stand;
	ai.PublishTeamValue(TV_ARC_FX, stand.x);
	ai.PublishTeamValue(TV_ARC_FZ, stand.z);
	gArcLine = onLine;
	gArcAx = ax;
	gArcLaneW = (isWalk ? walkW : tMax - tMin) / float(hx.length());
	gLaneAt = stand;
	aiSetupMgr.SetLanePos(stand);
	ai.SetFrontPos(stand);
	Perf::Add("mil.arc", _p);
	if (ai.frame >= gArcLogAt) {
		gArcLogAt = ai.frame + 20 * SECOND;
		AiLog(Factory::T() + "apex: front-line t=" + ai.teamId + " mid=" + int(M.x) + "," + int(M.z)
			+ " dir=" + formatFloat(ax.x, "", 0, 2) + "," + formatFloat(ax.z, "", 0, 2) + " seats=" + hx.length()
			+ " stand=" + int(stand.x) + "," + int(stand.z) + " across=" + int(across.x) + "," + int(across.z)
			+ " back=" + int(back) + " net=" + formatFloat(net, "", 0, 1)
			+ " dry=" + formatFloat(gArcDry, "", 0, 2) + " walk=" + int(walkW) + " line=" + int(onLine.x) + "," + int(onLine.z));
	}
}

}  // namespace Military
