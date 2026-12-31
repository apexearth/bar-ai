namespace Military {

// apex_stock_army: every combat unit runs stock BARb's fight code (docs/how-it-works.md, Army control layers).
// Each of our layers that would take or order one asks StockQuiet first and stands down; the C++ bindings
// drop and count whatever still reaches a combat unit (leak= in the stat line, 0 when the census is whole).
int gSaOn = -1;
array<int8> gSaDef;
array<string> gSaTag;
array<int> gSaN;
int gSaNextLog = 0;

bool StockArmy()
{
	if (gSaOn < 0)
		gSaOn = (ai.GetTunable("apex_stock_army", TUNE_STOCK_ARMY) > 0.f) ? 1 : 0;
	return gSaOn > 0;
}

// HOW HARD THE ARMY PICKS ITS FIGHTS (his 10-24: "high aggression values on army"): the threat
// multiplier an attack task counts the enemy at when it chooses a target. behaviour.json counts them at face value
// (1.0), as BARb hard does (its stable and dev configs, checked 12-11). A plan may set its own for a strike.
float gAttackModNow = -1.f;
float gAttackModCfg = -1.f;   // behaviour.json's, read before anything set it
void AttackModSet(float m)
{
	if (gAttackModCfg < 0.f)
		gAttackModCfg = aiMilitaryMgr.GetAttackModMin();
	// a change under 5% is not worth re-tuning every running task (DynMod moves every 5 s)
	if ((m <= 0.f) || ((gAttackModNow > 0.f) && (abs(m - gAttackModNow) < 0.05f * gAttackModNow)))
		return;
	if ((gAttackModNow <= 0.f) || (abs(m - gAttackModNow) > 0.25f * gAttackModNow))
		Market::Say("threat mod " + Market::NnF(m, 2) + ((m < 1.f) ? " (pressing)" : ((m > 1.f) ? " (holding)" : "")));
	gAttackModNow = m;
	aiMilitaryMgr.SetAttackMod(m, m);
	AiLog(Factory::T() + "apex: attack-mod t=" + ai.teamId + " " + Market::NnF(m, 2));
}
// ALL OUT, on order (apex_attack_now): no seat holds a lane, no pool waits, theirs counts for a quarter, the wings go.
// A game already won stood unfinished with 300k of army waiting. Lanes are read from the team values, and the C++
// writes its own back to 0, so it is said again every frame.
bool gAllOut = false;
int gAllOutAt = -1, gAllOutPool = 0;
bool AllOut() { return gAllOut; }
void AllOutTick()
{
	if (gAllOutAt < 0)
		gAllOutAt = ai.frame + 10 * SECOND;
	const bool on = (ai.frame >= gAllOutAt) && (ai.GetTunable("apex_attack_now", TUNE_ATTACK_NOW) > 0.f);
	if (on != gAllOut) {
		gAllOut = on;
		gAllOutPool = 0;
		Market::Say(on ? "all out: every army attacks" : "all out is over");
	}
	if (!on)
		return;
	ai.PublishTeamValue("lnair", 1.f);
	if (ai.frame < gAllOutPool)
		return;
	// one squad of all of it, those already out too: said often it only starts them over
	gAllOutPool = ai.frame + 120 * SECOND;
	AttackModSet(0.25f);
	const uint n = aiMilitaryMgr.LaunchPools();
	AiLog(Factory::T() + "apex: all-out t=" + ai.teamId + " f=" + ai.frame + " pools=" + n);
}

void AttackModTick()
{
	if (AllOut())
		return;
	if ((Market::StrikePhase() != Market::SK_NONE) || (Market::DynModOn() > 0.f))
		return;   // the strike phases or the balance set it (strike.as)
	// 0 means the config's -- restored, not ignored: a strike's mod otherwise stood for the rest of the game
	AttackModSet(gAttackModCfg);
}

// apex_our_air: under the stock army, aircraft stay ours (C++ CCircuitAI::IsOurAir)
int gSaAir = -1;
bool OurAir()
{
	if (gSaAir < 0)
		gSaAir = (StockArmy() && (ai.GetTunable("apex_our_air", TUNE_OUR_AIR) > 0.f)) ? 1 : 0;
	return gSaAir > 0;
}

// the air wing's control: stands down only while aircraft are stock's
bool StockQuietAir(const string &in tag)
{
	return !OurAir() && StockQuiet(tag);
}

// the C++ squad gathering (apex_gather), 0 under the stock army
bool GthOn() { return ai.GetTunable("apex_gather", TUNE_GATHER) > 0.f; }

// the join window as the air wing reads it: under our air its own value, not the stock army's 0
bool AirGthOn()
{
	return OurAir() ? (ai.GetOwnTunable("apex_gather", TUNE_GATHER) > 0.f) : GthOn();
}

// the C++ test is CCircuitAI::IsStockCtlDef: mobile, no builder, no commander, no transport, armed or a scout;
// under apex_our_air, not a flier
bool StockDef(const CCircuitDef@ d)
{
	if (d is null)
		return false;
	const int id = int(d.id);
	if (int(gSaDef.length()) <= id)
		gSaDef.resize(id + 1);
	if (gSaDef[id] == 0) {
		const bool combat = d.IsMobile() && !d.IsBuilder()
			&& !d.IsRoleAny(Unit::Role::COMM.mask | Unit::Role::TRANS.mask)
			&& !Market::IsLiftDef(id)
			&& !(Catalog::gAntiNuke[id] && Market::MobAnOn())   // posted by MobAnElect
			&& ((Catalog::gPower[id] > 0.f) || d.IsRoleAny(Unit::Role::SCOUT.mask) || !d.IsAbleToFly())
			&& !(OurAir() && d.IsAbleToFly());
		gSaDef[id] = combat ? 1 : -1;
	}
	return gSaDef[id] > 0;
}

bool StockCtl(CCircuitUnit@ u)
{
	return StockArmy() && (u !is null) && StockDef(u.circuitDef);
}


// true: the layer stands down, counted under its tag
bool StockQuiet(const string &in tag)
{
	if (!StockArmy())
		return false;
	for (uint i = 0; i < gSaTag.length(); ++i) {
		if (gSaTag[i] == tag) {
			++gSaN[i];
			return true;
		}
	}
	gSaTag.insertLast(tag);
	gSaN.insertLast(1);
	return true;
}

bool StockQuietUnit(CCircuitUnit@ u, const string &in tag)
{
	return StockCtl(u) && StockQuiet(tag);
}

void StockArmyStat()
{
	if (ai.frame < gSaNextLog)
		return;
	gSaNextLog = ai.frame + 60 * SECOND;
	string q;
	for (uint i = 0; i < gSaTag.length(); ++i) {
		q += ((i == 0) ? "" : " ") + gSaTag[i] + "=" + gSaN[i];
		gSaN[i] = 0;
	}
	AiLog(Factory::T() + "apex: stockarmy-stat t=" + ai.teamId + " on=" + (StockArmy() ? 1 : 0)
		+ (OurAir() ? "" : " our_air=off")
		+ " " + aiMilitaryMgr.StockArmyStat() + " quiet=[" + q + "]");
}


// C++ CCircuitDef::IsCharger is the same test; keep the two identical.
bool IsChargerDef(const CCircuitDef@ cdef)
{
	return (cdef !is null)
		&& cdef.IsRoleAny(Unit::Role::HEAVY.mask | Unit::Role::SUPER.mask)
		&& cdef.IsAttrAny(Unit::Attr::MELEE.mask);
}
}  // namespace Military
