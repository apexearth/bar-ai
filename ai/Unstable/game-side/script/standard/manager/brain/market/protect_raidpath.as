// WHERE THEY WALK IN. Enemy ground army arriving deep in our ground is remembered by place, and the busiest places are tower
// sites (apex_raid_path). Arrivals, not time spent: standing at the front or shooting at our back is not a way in, and read as
// one it put the towers in the middle while raiders used the edge (Scylla 8v8). A tower there is worth what raiders are destroying deep in the team's ground, by the share of that
// traffic its guns meet and the part of a passing group they stop. Front, rim and extractor sites are all placed by what
// we own, so a path that runs between them was never for sale: three 8v8s lost up to 39k of buildings to light raiders
// through one edge strip with three towers in it.
namespace Market {

const float RP_CELL = 512.f;
const uint RP_TOP = 4;
const float RP_DEEP = 0.35f;   // the ground whose losses are counted is the ground whose visitors are
array<float> gRpM;    // metal arrived, fading over LossTau
array<float> gRpP;    // arrivals, the same
array<float> gRpWas;  // metal there at the last look
array<int>   gRpAt;
int gRpNx = 0, gRpNz = 0, gRpIdx = 0;
int gRpPubAt = 0, gRpLogAt = 0;
int gRpOffered = 0, gRpBest = 0;
float gRpLoss = 0.f;

bool RaidPathOn()
{
	return ai.GetTunable("apex_raid_path", TUNE_RAID_PATH) > 0.f;
}

AIFloat3 RpCentre(int c)
{
	return AIFloat3((float(c % gRpNx) + 0.5f) * RP_CELL, 0.f, (float(c / gRpNx) + 0.5f) * RP_CELL);
}

// One cell an update: the map is read about every ten seconds.
void RaidPathStep()
{
	if (!RaidPathOn() || !Builder::gHomeSet)
		return;
	if (gRpNx == 0) {
		gRpNx = int(float(AiTerrainWidth()) / RP_CELL);
		gRpNz = int(float(AiTerrainHeight()) / RP_CELL);
		if ((gRpNx <= 0) || (gRpNz <= 0)) {
			gRpNx = 0;
			return;
		}
		const uint n = uint(gRpNx * gRpNz);
		gRpM.resize(n);
		gRpP.resize(n);
		gRpWas.resize(n);
		gRpAt.resize(n);
		for (uint i = 0; i < n; ++i) {
			gRpM[i] = 0.f;
			gRpP[i] = 0.f;
			gRpWas[i] = 0.f;
			gRpAt[i] = ai.frame;
		}
	}
	if (gRpIdx >= gRpNx * gRpNz)
		gRpIdx = 0;
	const int c = gRpIdx++;
	const AIFloat3 p = RpCentre(c);
	if (OnMap(p) && (Military::ForwardFraction(p) < RP_DEEP)) {
		float m = ai.GetEnemyArmedCostNear(p, RP_CELL * 0.6f) - ai.GetEnemyAirCostNear(p, RP_CELL * 0.6f);
		if (m < 0.f)
			m = 0.f;
		float k = float(ai.frame - gRpAt[uint(c)]) / 30.f / LossTau();
		if (k > 1.f)
			k = 1.f;
		gRpM[uint(c)] *= 1.f - k;
		gRpP[uint(c)] *= 1.f - k;
		if (m > gRpWas[uint(c)] + 1.f) {
			gRpM[uint(c)] += m - gRpWas[uint(c)];
			gRpP[uint(c)] += 1.f;
		}
		gRpWas[uint(c)] = m;
		gRpAt[uint(c)] = ai.frame;
	}
	if (ai.frame >= gRpPubAt) {
		gRpPubAt = ai.frame + 5 * SECOND;
		DecayLossField();
		float deep = 0.f;
		for (uint i = 0; i < gLossPos.length(); ++i) {
			if (Military::ForwardFraction(gLossPos[i]) < RP_DEEP)
				deep += gLossM[i];
		}
		ai.PublishTeamValue("rploss", deep / LossTau());
		gRpLoss = 0.f;
		const array<Id>@ mates = ai.GetTeamIds();
		for (uint i = 0; i < mates.length(); ++i)
			gRpLoss += ai.ReadTeamValue(int(mates[i]), "rploss", 0.f);
	}
}

void RaidPathSites(array<AIFloat3>& sites, float reach)
{
	if (!RaidPathOn() || (gRpNx == 0) || (gRpLoss <= 0.f))
		return;
	array<AIFloat3> got;
	for (uint n = 0; n < RP_TOP; ++n) {
		int best = -1;
		for (uint c = 0; c < gRpM.length(); ++c) {
			if ((gRpM[c] <= 0.f) || ((best >= 0) && (gRpM[c] <= gRpM[uint(best)])))
				continue;
			const AIFloat3 p = RpCentre(int(c));
			bool near = false;
			for (uint g = 0; (g < got.length()) && !near; ++g)
				near = got[g].distance2D(p) < reach;
			if (!near)
				best = int(c);
		}
		if (best < 0)
			break;
		got.insertLast(RpCentre(best));
		sites.insertLast(got[got.length() - 1]);
	}
	gRpOffered = int(got.length());
}

float RaidPathPrevents(const AIFloat3& in s, float reach, float cover0, float cover1)
{
	const float ff = Military::ForwardFraction(s);
	float met = 0.f, all = 0.f, here = 0.f, hereP = 0.f;
	for (uint c = 0; c < gRpM.length(); ++c) {
		if (gRpM[c] <= 0.f)
			continue;
		const AIFloat3 p = RpCentre(int(c));
		if (abs(Military::ForwardFraction(p) - ff) > 0.08f)
			continue;
		all += gRpM[c];
		if (p.distance2D(s) < reach) {
			met += gRpM[c];
			if (gRpP[c] > hereP) {
				hereP = gRpP[c];
				here = gRpM[c] / gRpP[c];
			}
		}
	}
	if ((all <= 0.f) || (here <= 1.f))
		return 0.f;
	const float a = (cover0 < here) ? (cover0 / here) : 1.f;
	const float b = (cover1 < here) ? (cover1 / here) : 1.f;
	const float v = gRpLoss * (met / all) * (b - a);
	if ((v > 0.f) && (ai.frame >= gRpLogAt)) {
		gRpLogAt = ai.frame + 20 * SECOND;
		AiLog(Factory::T() + "apex: raidpath t=" + ai.teamId + " at=" + int(s.x) + "," + int(s.z) + " loss=" + formatFloat(gRpLoss, "", 0, 2)
			+ " share=" + formatFloat(met / all, "", 0, 2) + " group=" + int(here) + " cover=" + int(cover0) + "->" + int(cover1)
			+ " prev=" + formatFloat(v, "", 0, 3) + " offered=" + gRpOffered);
	}
	return v;
}

}  // namespace Market
