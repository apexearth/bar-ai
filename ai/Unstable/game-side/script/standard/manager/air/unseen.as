// THE ECONOMY WE HAVE NOT FOUND (unseen.as): what a base like ours says they own, less what we have seen, spread over
// the ground of theirs nobody has looked at. A cell loses its share the moment we have eyes on it, and the rest move
// up, so scouts and bombers go somewhere new every time. A bomber run at such a cell is also the look.
namespace Air {

class UnCell {
	AIFloat3 at;
	float near = 0.f;     // how close to where they live: 1 at their start, falling with distance
	int spots = 0;
	int seenAt = -1;      // frame we last had eyes on it
	int misses = 0;       // looks sent here that showed nothing
	float v = 0.f;
}

array<UnCell@> gUnCells;
int gUnNext = 0, gUnPriceAt = -1, gUnLogAt = 0;
float gUnHidden = 0.f;
int gUnGoal = -1;         // the cell our own scout is flying to

void UnseenBuild()
{
	if ((gUnCells.length() > 0) || !Builder::gHomeSet || (Market::gAllSpots.length() == 0))
		return;
	const AIFloat3 foe = Front::FoeAnchor();
	if (!OnMap(foe))
		return;
	const float r = ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R);
	const float span = Builder::gHomePos.distance2D(foe);
	for (uint s = 0; s < Market::gAllSpots.length(); ++s) {
		const AIFloat3 p = Market::gAllSpots[s];
		const float df = p.distance2D(foe);
		if (!OnMap(p) || (df >= p.distance2D(Builder::gHomePos)))
			continue;
		bool held = false;
		for (uint c = 0; (c < gUnCells.length()) && !held; ++c) {
			if (gUnCells[c].at.distance2D(p) <= r) {
				++gUnCells[c].spots;
				held = true;
			}
		}
		if (held)
			continue;
		UnCell@ n = UnCell();
		n.at = p;
		n.spots = 1;
		n.near = 1.f / (1.f + 2.f * df / ((span > 1.f) ? span : 1.f));
		gUnCells.insertLast(n);
	}
}

float UnseenStale(const UnCell@ c)
{
	const float horizon = ai.GetTunable("apex_ghost_stale_min", TUNE_GHOST_STALE_MIN) * float(MINUTE);
	if ((c.seenAt < 0) || (horizon <= 1.f))
		return 1.f;
	const float f = float(ai.frame - c.seenAt) / horizon;
	return (f > 1.f) ? 1.f : f;
}

// Two cells a tick: a plane is over one for seconds.
void UnseenWatch()
{
	UnseenBuild();
	const uint n = gUnCells.length();
	for (uint k = 0; (k < 2) && (k < n); ++k) {
		gUnNext = (gUnNext + 1) % int(n);
		UnCell@ c = gUnCells[gUnNext];
		if (ai.IsPosInLos(c.at)) {
			c.seenAt = ai.frame;
			c.misses = 0;
		}
	}
}

void UnseenPrice()
{
	if ((gUnPriceAt >= 0) && (ai.frame - gUnPriceAt < SECOND))
		return;
	gUnPriceAt = ai.frame;
	gUnHidden = MirrorPrize() - aiEnemyMgr.GetEnemyStructCost();
	gUnHidden = (gUnHidden > 0.f) ? gUnHidden : 0.f;
	float all = 0.f;
	for (uint i = 0; i < gUnCells.length(); ++i)
		all += gUnCells[i].near * float(gUnCells[i].spots);
	uint top = 0;
	for (uint i = 0; i < gUnCells.length(); ++i) {
		UnCell@ c = gUnCells[i];
		c.v = (all > 0.f) ? gUnHidden * c.near * float(c.spots) * UnseenStale(c) / all : 0.f;
		if (c.v > gUnCells[top].v)
			top = i;
	}
	if ((gUnCells.length() > 0) && (ai.frame >= gUnLogAt)) {
		gUnLogAt = ai.frame + 60 * SECOND;
		int never = 0;
		for (uint i = 0; i < gUnCells.length(); ++i)
			never += (gUnCells[i].seenAt < 0) ? 1 : 0;
		AiLog(Factory::T() + "apex: unseen t=" + ai.teamId + " cells=" + gUnCells.length() + " never=" + never
			+ " hidden=" + int(gUnHidden) + " seen=" + int(aiEnemyMgr.GetEnemyStructCost()) + " top="
			+ int(gUnCells[top].at.x) + "," + int(gUnCells[top].at.z) + " v=" + int(gUnCells[top].v));
	}
}

// Their AA we have not seen stands with the rest we have not seen: the hidden share of what we know of, per cell.
void UnseenCands(float r, array<NaCand@>& cs)
{
	UnseenPrice();
	const float mph = Market::StructureMetalPerHp();
	if ((gUnHidden <= 0.f) || (mph <= 0.f))
		return;
	const float seenM = aiEnemyMgr.GetEnemyStructCost();
	const float grow = (seenM > 1.f) ? gUnHidden / seenM : 1.f;
	float aaT = 0.f, aaL = 0.f, aaH = 0.f, ecoM = 0.f;
	for (uint e = 0; e < gNaAAP.length(); ++e) {
		aaT += gNaAAV[e];
		aaL += gNaAAV[e] * gNaAAR[e];
		aaH += Catalog::gHealth[gNaAAD[e]];
	}
	for (uint e = 0; e < gNaEcoD.length(); ++e)
		ecoM += Catalog::gCostM[gNaEcoD[e]];
	for (uint i = 0; i < gUnCells.length(); ++i) {
		const UnCell@ u = gUnCells[i];
		if (u.v <= 0.f)
			continue;
		NaCand c;
		c.at = u.at;
		c.v = u.v;
		c.hp = u.v / mph;
		const float per = (gNaEcoP.length() > 0) ? (ecoM / float(gNaEcoP.length())) : u.v;
		c.n = (per > 1.f) ? int(u.v / per) + 1 : 1;
		const float sh = grow * u.v / gUnHidden;
		c.aaT = aaT * sh;
		c.aaL = aaL * sh;
		c.aaH = aaH * sh;
		for (uint e = 0; e < gNaAAP.length(); ++e) {
			if (gNaAAP[e].distance2D(c.at) <= gNaAAR[e] + r * 0.5f) {
				c.aaT += gNaAAV[e];
				c.aaL += gNaAAV[e] * gNaAAR[e];
				c.aaH += Catalog::gHealth[gNaAAD[e]];
			}
		}
		cs.insertLast(c);
	}
}

// The cell a scout should look at next: its share, over the looks that died short of it. -1: nothing pays the plane.
int UnseenLook(float planeM)
{
	UnseenPrice();
	array<Id>@ mates = ai.GetTeamIds();
	int best = -1;
	float bestV = planeM;
	for (uint i = 0; i < gUnCells.length(); ++i) {
		const UnCell@ c = gUnCells[i];
		bool taken = false;
		for (uint k = 0; (mates !is null) && (k < mates.length()) && !taken; ++k) {
			const int m = int(mates[k]);
			taken = (m != ai.teamId) && (int(ai.ReadTeamValue(m, "look_x", -1.f)) == int(c.at.x))
				&& (int(ai.ReadTeamValue(m, "look_z", -1.f)) == int(c.at.z));
		}
		const float v = c.v * LookDelivery() / float(1 + c.misses);
		if (!taken && (v > bestV)) {
			bestV = v;
			best = int(i);
		}
	}
	return best;
}

}  // namespace Air
