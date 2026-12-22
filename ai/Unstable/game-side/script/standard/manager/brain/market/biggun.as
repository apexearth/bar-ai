//------------------------------------------------------------------------------
// apex-patch (local) 178: EVERY FIFTH LONG-RANGE CANNON IS A SUPER ONE (user 2026-12-20: "for big bertha type cannons can you
// have it keep scaling them with every 5th being a ragnarock/calamity/skyfall"). Plain cannons (LrPlain) are bought on price
// as before. The team's standing ones are counted over all seats; after each four the richest seat that can pay is elected
// for one super cannon (IsSuperGun: Ragnarok, Calamity, Starfall), and no other seat is offered any. While it rises its
// seat is the first to get teammates' spare metal (military/holdpush.as HopGift).
// Spec docs/superpowers/specs/2026-12-20-apex-every-fifth-cannon-design.md.
//------------------------------------------------------------------------------
namespace Market {

const string TV_RGNP = "rgnp";     // plain cannons of this seat standing
const string TV_RGNS = "rgns";     // its super cannons, standing, rising or ordered
const string TV_RGNR = "rgnr";     // 1 while one of those is not finished
const string TV_RGNOK = "rgnok";   // 1 when it may build one
const string TV_RGNSEAT = "rgnseat";   // 1 when it holds the role

const int RGN_TRY_S = 240;         // an elected seat that has ordered none steps down after this
const int RGN_REST_S = 600;        // ... for this long

int gRgnAt = 0;
int gRgnLogAt = 0;
int gRgnRestTo = 0;
int gRgnSince = -1;                // frame we got the role
bool gRgnMine = false;             // we are to order the next super cannon, or to take up our own abandoned frame
int gRgnHoldTo = 0;                // just ordered: no second builder orders one before the ledger is read again
int gRgnOrphDef = -1;              // our super cannon's frame that nobody builds, -1 none
AIFloat3 gRgnOrphPos;
int gRgnRise = -1;                 // seat whose super cannon is ordered or rising, -1 none

int RgnEvery()
{
	if (ai.GetTunable("apex_super_gun_auto", TUNE_SUPER_GUN_AUTO) <= 0.f)
		return 0;   // IsSuperGun tells none apart
	const int rgnN = int(ai.GetTunable("apex_super_gun_every", TUNE_SUPER_GUN_EVERY));
	return (rgnN >= 2) ? rgnN : 0;
}

bool RgnOn()
{
	return RgnEvery() > 0;
}

bool RgnMine()
{
	return gRgnMine && (ai.frame >= gRgnHoldTo);
}

int RgnRiseSeat()
{
	return RgnOn() ? gRgnRise : -1;
}

// the cheapest super cannon we can field, or -1
float RgnBill()
{
	float rgnB = -1.f;
	for (int rgnD = 1; rgnD <= Catalog::gDefCount; ++rgnD) {
		if (!Catalog::gAvailable[rgnD] || !IsSuperGun(rgnD))
			continue;
		const float rgnM = SuperBill(rgnD);
		if ((rgnB < 0.f) || (rgnM < rgnB))
			rgnB = rgnM;
	}
	return rgnB;
}

// why we may not build one, "" when we may
string RgnWhyNot(float rgnB)
{
	if (ai.frame < gRgnRestTo)
		return "rest";
	if (TgEcoSeat(ai.teamId) || EcoRoleGrowing())
		return "eco";
	int rgnG = -1;
	if (TgOwnState(rgnG) != 2)
		return "nogantry";
	if ((rgnB <= 0.f) || (SuperBudget() <= 0.f))
		return "nodef";
	TrackIncome();
	float rgnM = ((gIncEma > 0.f) ? gIncEma : Eco::MInc()) * ai.GetTunable("apex_super_gun_pay_s", TUNE_SUPER_GUN_PAY_S)
		+ Eco::MCur();
	array<Id>@ rgnMates = ai.GetTeamIds();
	for (uint rgnI = 0; (rgnMates !is null) && (rgnI < rgnMates.length()); ++rgnI) {
		const int rgnT = int(rgnMates[rgnI]);
		if ((rgnT != ai.teamId) && TtAlive(rgnT))
			rgnM += ai.ReadTeamValue(rgnT, Military::TV_HOPSU, 0.f);
	}
	return (rgnM >= rgnB) ? "" : "poor";
}

void BigGunTick()
{
	if (ai.frame < gRgnAt)
		return;
	gRgnAt = ai.frame + 5 * SECOND;
	if (!RgnOn()) {
		gRgnMine = false;
		gRgnRise = -1;
		gRgnOrphDef = -1;
		return;
	}
	if (gRgnMine && (gRgnSince >= 0) && (ai.frame - gRgnSince > RGN_TRY_S * SECOND))
		gRgnRestTo = ai.frame + RGN_REST_S * SECOND;   // it found no way to order one: the next seat tries
	int rgnP = 0, rgnS = 0;
	bool rgnUp = false;
	gRgnOrphDef = -1;
	for (uint rgnC = 0; rgnC < ComLen(); ++rgnC) {
		const int rgnD = gComDef[rgnC];
		if (LrPlain(rgnD)) {
			if (gComState[rgnC] == CS_FINISHED)
				++rgnP;
		} else if (IsSuperGun(rgnD) && !ComAbandoned(rgnC)) {
			if (ComIsOrphan(rgnC)) {
				// review 178: only a new request for the same def takes up an abandoned frame, so we ask again; when that
				// fails for RGN_TRY_S it counts for nothing and the team elects anew
				if (ai.frame < gRgnRestTo)
					continue;
				gRgnOrphDef = rgnD;
				gRgnOrphPos = gComPos[rgnC];
			}
			++rgnS;
			if (gComState[rgnC] != CS_FINISHED)
				rgnUp = true;
		}
	}
	const float rgnB = RgnBill();
	const string rgnWhy = RgnWhyNot(rgnB);
	const bool rgnOk = (rgnWhy == "");
	const float rgnInc = Eco::MInc();
	ai.PublishTeamValue(TV_RGNP, float(rgnP));
	ai.PublishTeamValue(TV_RGNS, float(rgnS));
	ai.PublishTeamValue(TV_RGNR, rgnUp ? 1.f : 0.f);
	ai.PublishTeamValue(TV_RGNOK, rgnOk ? (1.f + rgnInc) : 0.f);   // the income rides along, so all compare one reading
	int rgnTp = rgnP, rgnTs = rgnS;
	int rgnRiseT = rgnUp ? ai.teamId : -1;
	int rgnBest = rgnOk ? ai.teamId : -1;
	float rgnBestM = rgnOk ? (1.f + rgnInc) : 0.f;
	bool rgnBestHeld = rgnOk && gRgnMine;
	array<Id>@ rgnMates = ai.GetTeamIds();
	for (uint rgnI = 0; (rgnMates !is null) && (rgnI < rgnMates.length()); ++rgnI) {
		const int rgnT = int(rgnMates[rgnI]);
		if ((rgnT == ai.teamId) || !TtAlive(rgnT))
			continue;
		rgnTp += int(ai.ReadTeamValue(rgnT, TV_RGNP, 0.f));
		rgnTs += int(ai.ReadTeamValue(rgnT, TV_RGNS, 0.f));
		if ((ai.ReadTeamValue(rgnT, TV_RGNR, 0.f) > 0.5f) && ((rgnRiseT < 0) || (rgnT < rgnRiseT)))
			rgnRiseT = rgnT;
		const float rgnM = ai.ReadTeamValue(rgnT, TV_RGNOK, 0.f);
		if (rgnM < 0.5f)
			continue;
		// the seat that holds the role keeps it while it may; else the richest, ties to the lower id
		const bool rgnHeld = ai.ReadTeamValue(rgnT, TV_RGNSEAT, 0.f) > 0.5f;
		bool rgnBetter = (rgnBest < 0) || (rgnHeld && !rgnBestHeld);
		if (!rgnBetter && (rgnHeld == rgnBestHeld))
			rgnBetter = (rgnM > rgnBestM) || ((rgnM == rgnBestM) && (rgnT < rgnBest));
		if (rgnBetter) {
			rgnBest = rgnT;
			rgnBestM = rgnM;
			rgnBestHeld = rgnHeld;
		}
	}
	const bool rgnDue = (rgnRiseT < 0) && (rgnTp / (RgnEvery() - 1) > rgnTs);
	const bool rgnWas = gRgnMine;
	gRgnRise = rgnRiseT;
	gRgnMine = (rgnDue && (rgnBest == ai.teamId)) || (gRgnOrphDef > 0);
	if (!gRgnMine)
		gRgnSince = -1;
	else if (gRgnSince < 0)
		gRgnSince = ai.frame;
	ai.PublishTeamValue(TV_RGNSEAT, gRgnMine ? 1.f : 0.f);
	if ((gRgnMine != rgnWas) || (ai.frame >= gRgnLogAt)) {
		gRgnLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: big-gun t=" + ai.teamId + " seat=" + (rgnDue ? ("t" + rgnBest) : "-")
			+ " mine=" + (gRgnMine ? 1 : 0) + " plain=" + rgnP + "/" + rgnTp + " super=" + rgnS + "/" + rgnTs
			+ " due=" + (rgnDue ? 1 : 0) + " rise=" + ((rgnRiseT >= 0) ? ("t" + rgnRiseT) : "-")
			+ " orphan=" + ((gRgnOrphDef > 0) ? 1 : 0)
			+ " bill=" + int(rgnB) + " why=" + (rgnOk ? "ok" : rgnWhy));
	}
}

// decide.as has put our super cannon first. The role stays ours, so the step-down keeps its time when the order fails.
void RgnOrdered()
{
	gRgnHoldTo = ai.frame + 10 * SECOND;
}

}  // namespace Market
