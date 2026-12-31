/*
 * CircuitDef.cpp
 *
 *  Created on: Dec 9, 2014
 *      Author: rlcevg
 */

#include "unit/CircuitDef.h"
#include "CircuitAI.h"
#include "util/GameAttribute.h"
#include "util/Utils.h"

#include "spring/SpringCallback.h"
#include "spring/SpringMap.h"

#include "WeaponMount.h"
#include "WeaponDef.h"
#include "Damage.h"
#include "Shield.h"
#include "MoveData.h"
#include "Map.h"
#include "Log.h"
#include "util/Wind.h"

#include <regex>
//#undef NDEBUG
#include <cassert>

namespace circuit {

using namespace springai;
using namespace terrain;

#define THREAT_MOD		(1.0f / 128.0f)

CCircuitDef::RoleName* CCircuitDef::roleNames;
CCircuitDef::AttrName* CCircuitDef::attrNames;

void CCircuitDef::InitStatic(CCircuitAI* circuit, CMaskHandler* roleMasker, CMaskHandler* attrMasker)
{
	std::vector<std::pair<std::string, CMaskHandler::TypeMask>> roles = {
		{"",           {ROLE_TYPE(NONE),    CCircuitDef::RoleMask::NONE}},
		{"builder",    {ROLE_TYPE(BUILDER), CCircuitDef::RoleMask::BUILDER}},
		{"scout",      {ROLE_TYPE(SCOUT),   CCircuitDef::RoleMask::SCOUT}},
		{"raider",     {ROLE_TYPE(RAIDER),  CCircuitDef::RoleMask::RAIDER}},
		{"riot",       {ROLE_TYPE(RIOT),    CCircuitDef::RoleMask::RIOT}},
		{"assault",    {ROLE_TYPE(ASSAULT), CCircuitDef::RoleMask::ASSAULT}},
		{"skirmish",   {ROLE_TYPE(SKIRM),   CCircuitDef::RoleMask::SKIRM}},
		{"artillery",  {ROLE_TYPE(ARTY),    CCircuitDef::RoleMask::ARTY}},
		{"anti_air",   {ROLE_TYPE(AA),      CCircuitDef::RoleMask::AA}},
		{"anti_sub",   {ROLE_TYPE(AS),      CCircuitDef::RoleMask::AS}},
		{"anti_heavy", {ROLE_TYPE(AH),      CCircuitDef::RoleMask::AH}},
		{"bomber",     {ROLE_TYPE(BOMBER),  CCircuitDef::RoleMask::BOMBER}},
		{"support",    {ROLE_TYPE(SUPPORT), CCircuitDef::RoleMask::SUPPORT}},
		{"mine",       {ROLE_TYPE(MINE),    CCircuitDef::RoleMask::MINE}},
		{"transport",  {ROLE_TYPE(TRANS),   CCircuitDef::RoleMask::TRANS}},
		{"air",        {ROLE_TYPE(AIR),     CCircuitDef::RoleMask::AIR}},
		{"sub",        {ROLE_TYPE(SUB),     CCircuitDef::RoleMask::SUB}},
		{"static",     {ROLE_TYPE(STATIC),  CCircuitDef::RoleMask::STATIC}},
		{"heavy",      {ROLE_TYPE(HEAVY),   CCircuitDef::RoleMask::HEAVY}},
		{"super",      {ROLE_TYPE(SUPER),   CCircuitDef::RoleMask::SUPER}},
		{"commander",  {ROLE_TYPE(COMM),    CCircuitDef::RoleMask::COMM}},
	};
	for (auto& kv : roles) {
		CMaskHandler::TypeMask tm = roleMasker->GetTypeMask(kv.first);
		if ((tm.type != kv.second.type) || (tm.mask != kv.second.mask)) {
			circuit->LOG("RoleError: %s = (%i, 0x%08X) != (%i, 0x%08X)", kv.first.c_str(),
						 kv.second.type, kv.second.mask, tm.type, tm.mask);
		}
	}
	CCircuitDef::roleNames = &roleMasker->GetMasks();

	std::vector<std::pair<std::string, CMaskHandler::TypeMask>> attrs = {
		{"",          {ATTR_TYPE(NONE),      CCircuitDef::RoleMask::NONE}},
		{"melee",     {ATTR_TYPE(MELEE),     CCircuitDef::AttrMask::MELEE}},
		{"boost",     {ATTR_TYPE(BOOST),     CCircuitDef::AttrMask::BOOST}},
		{"no_jump",   {ATTR_TYPE(NO_JUMP),   CCircuitDef::AttrMask::NO_JUMP}},
		{"no_strafe", {ATTR_TYPE(NO_STRAFE), CCircuitDef::AttrMask::NO_STRAFE}},
		{"stockpile", {ATTR_TYPE(STOCK),     CCircuitDef::AttrMask::STOCK}},
		{"siege",     {ATTR_TYPE(SIEGE),     CCircuitDef::AttrMask::SIEGE}},
		{"ret_hold",  {ATTR_TYPE(RET_HOLD),  CCircuitDef::AttrMask::RET_HOLD}},
		{"ret_fight", {ATTR_TYPE(RET_FIGHT), CCircuitDef::AttrMask::RET_FIGHT}},
		{"solo",      {ATTR_TYPE(SOLO),      CCircuitDef::AttrMask::SOLO}},
		{"base",      {ATTR_TYPE(BASE),      CCircuitDef::AttrMask::BASE}},
		{"dg_cost",   {ATTR_TYPE(DG_COST),   CCircuitDef::AttrMask::DG_COST}},
		{"dg_still",  {ATTR_TYPE(DG_STILL),  CCircuitDef::AttrMask::DG_STILL}},
		{"jump",      {ATTR_TYPE(JUMP),      CCircuitDef::AttrMask::JUMP}},
		{"onoff",     {ATTR_TYPE(ONOFF),     CCircuitDef::AttrMask::ONOFF}},
		{"vampire",   {ATTR_TYPE(VAMPIRE),   CCircuitDef::AttrMask::VAMPIRE}},
		{"rare",      {ATTR_TYPE(RARE),      CCircuitDef::AttrMask::RARE}},
		{"fence",     {ATTR_TYPE(FENCE),     CCircuitDef::AttrMask::FENCE}},
		{"rearm",     {ATTR_TYPE(REARM),     CCircuitDef::AttrMask::REARM}},
		{"no_dgun",   {ATTR_TYPE(NO_DGUN),   CCircuitDef::AttrMask::NO_DGUN}},
		{"anti_stat", {ATTR_TYPE(ANTI_STAT), CCircuitDef::AttrMask::ANTI_STAT}},
		{"no_repair", {ATTR_TYPE(NO_REPAIR), CCircuitDef::AttrMask::NO_REPAIR}},
	};
	for (auto& kv : attrs) {
		CMaskHandler::TypeMask tm = attrMasker->GetTypeMask(kv.first);
		if ((tm.type != kv.second.type) || (tm.mask != kv.second.mask)) {
			circuit->LOG("AttrError: %s = (%i, 0x%08X) != (%i, 0x%08X)", kv.first.c_str(),
						 kv.second.type, kv.second.mask, tm.type, tm.mask);
		}
	}
	CCircuitDef::attrNames = &attrMasker->GetMasks();
}

CCircuitDef::CCircuitDef(CCircuitAI* circuit, UnitDef* def, std::unordered_set<Id>& buildOpts,
						 Resource* resM, Resource* resE, const SArmorInfo& armor)
		: def(def)
		, mainRole(ROLE_TYPE(ASSAULT))
		, enemyRole(RoleMask::NONE)
		, respRole(RoleMask::NONE)
		, role(RoleMask::NONE)
		, attr(NONE)
		, buildOptions(buildOpts)
		, goalBuildMod(-1.f)
		, count(0)
		, buildCounts(0)
		, sinceFrame(-1)
		, cooldown(0)
		, dgunDef(nullptr)
		, weaponDef(nullptr)
		, dgunMount(nullptr)
		, shieldMount(nullptr)
		, weaponMount(nullptr)
		, pwrDmg(.0f), pwrMod(1.f)
		, defThrDmg(.0f), defThrMod(1.f)
		, airThrDmg(.0f), airThrMod(1.f)
		, surfThrDmg(.0f), surfThrMod(1.f)
		, waterThrDmg(.0f), waterThrMod(1.f)
		, aoe(.0f)
		, rawDps(.0f), rawDmg(.0f)
		, rawSurfDps(.0f), rawAirDps(.0f), rawWaterDps(.0f)
		, rawSurfDmg(.0f), rawAirDmg(.0f), rawWaterDmg(.0f)
		, power(.0f)
		, defThreat(.0f)
		, minRange(.0f)
		, maxRangeType(RangeType::AIR)
		, shieldRadius(.0f)
		, maxShield(.0f)
		, reloadTime(0)
		, targetCategory(0)
		, targetCategoryDGun(0)
		, immobileTypeId(-1)
		, mobileTypeId(-1)
		, isIgnore(false)
		, isAttacker(false)
		, isAlwaysHit(false)
		, isDumbFire(false)
		, hasSurfToAir(false)
		, hasSurfToLand(false)
		, hasSurfToWater(false)
		, hasSubToAir(false)
		, hasSubToLand(false)
		, hasSubToWater(false)
		, hasSurfToAirDGun(false)
		, hasSurfToLandDGun(false)
		, hasSurfToWaterDGun(false)
		, hasSubToAirDGun(false)
		, hasSubToLandDGun(false)
		, hasSubToWaterDGun(false)
		, isFloater(false)
		, isAmphibious(false)
		, isLander(false)
		, isSurfer(false)
		, isAbleToSwim(false)
		, isAbleToDive(false)
		, isMex(false)
		, isWind(false)
		, isPylon(false)
		, isAssist(false)
		, isRadar(false)
		, isJammer(false)
		, isSonar(false)
		, isDecoy(false)
		, isOnSlow(false)
		, isOn(true)
		, jumpRange(.0f)
		, retreat(-1.f)
		, selfDHP(-1.f)
		, radius(-1.f)
		, height(-1.f)
		, topOffset(-1.f)
{
	thrDmgMod.fill(1.f);
	maxRange.fill(.0f);
	autoRange.fill(.0f);
	dmgRange.fill(.0f);
	autoShellS.fill(1.0e9f);
	threatRange.fill(0);

	id = def->GetUnitDefId();

	buildDistance  = def->GetBuildDistance();
	buildSpeed     = workerTime = def->GetBuildSpeed();
	selfDCountdown = def->GetSelfDCountdown();
	maxThisUnit    = def->GetMaxThisUnit();
	{
		// A unit the lobby disabled (BAR's unit_restrictions_* set customparams.modoption_blocked: no T2, no air,
		// no converters...) can never be built, so it does not exist for us (his 11-25)
		const std::map<std::string, std::string>& cp = def->GetCustomParams();
		auto it = cp.find("modoption_blocked");
		if ((it != cp.end()) && !it->second.empty() && (it->second != "0") && (it->second != "false")) {
			maxThisUnit = 0;
		}
	}

//	maxRange[static_cast<RangeT>(RangeType::MAX)] = def->GetMaxWeaponRange();
	hasDGun         = def->CanManualFire();
	armorType       = def->GetArmorType();
	category        = def->GetCategory();
	noChaseCategory = (def->GetNoChaseCategory() | circuit->GetBadCategory())
					  & ~circuit->GetGoodCategory();

	const int ft = def->GetFireState();
	fireState = (ft < 0) ? FireType::OPEN : ft;
	const int mt = def->GetMoveState();
	moveState = (mt < 0) ? MoveType::MANEUVRE : mt;

	health       = def->GetHealth();
	speed        = def->GetSpeed();  // elmos per second
	losRadius    = def->GetLosRadius();
	sonarRadius  = def->GetSonarRadius();
	radarRadius  = def->GetRadarRadius();
	jammerRadius = def->GetJammerRadius();
	costM        = def->GetCost(resM);
	costE        = def->GetCost(resE);
	upkeepM      = def->GetUpkeep(resM);
	upkeepE      = def->GetUpkeep(resE);
	extractsM    = def->GetExtractsResource(resM);  // FIXME: ZK = 0.001f
	extrRangeM   = def->GetResourceExtractorRange(resM);
	cloakCost    = std::max(def->GetCloakCost(), def->GetCloakCostMoving());
	cloakCostStill = def->GetCloakCost();
	buildTime    = def->GetBuildTime();
	captureSpeed = def->IsAbleToCapture() ? def->GetCaptureSpeed() / TEAM_SLOWUPDATE_RATE : 0.f;
//	altitude     = def->GetWantedHeight();

	COOAICallback* clb = circuit->GetCallback();
	MoveData* md = def->GetMoveData();
	if (md == nullptr) {
		isSubmarine = false;
		moveXSize = def->GetXSize();
		moveZSize = def->GetZSize();
	} else{
		isSubmarine = md->IsSubMarine();
		moveXSize = md->GetXSize();
		moveZSize = md->GetZSize();
	}
	delete md;
	isAbleToFly       = def->IsAbleToFly();
	isPlane           = !def->IsHoverAttack() && isAbleToFly;
	isStealth         = def->IsStealth();
	isSonarStealth    = def->IsSonarStealth();
	turnRate          = def->GetTurnRate();  // apex: COB angle units a frame (65536 a full turn)
	maxAcc            = def->GetMaxAcceleration();  // apex: elmos a frame squared
	isTurnLarge       = (speed / (def->GetTurnRate() + DIV0_SLACK) > 0.09f);  // empirical magic number
	isAbleToCloak     = def->IsAbleToCloak();
	isAbleToRepair    = def->IsAbleToRepair();
	isAbleToReclaim   = def->IsAbleToReclaim();
	isAbleToResurrect = def->IsAbleToResurrect();
	// Factory: def->IsBuilder() && !def->GetYardMap(0).empty() && !def->GetBuildOptions().empty()
	isAbleToAssist    = def->IsAbleToAssist() && !clb->UnitDef_HasYardMap(id);
	isAbleToRestore   = def->IsAbleToRestore();
	isReclaimable     = def->IsReclaimable();
	isCapturable      = def->IsCapturable();

	const std::map<std::string, std::string>& customParams = def->GetCustomParams();

	// Catalog economics, precomputed once while the raw UnitDef is in hand.
	// makeE follows the (pre-strip) CEconomyManager recipe: income_energy
	// custom param, else net resource make, else wind (map-averaged), else
	// tidal. Computed BEFORE upkeepE is inflated by converter capacity below.
	makeM = def->GetResourceMake(resM) - upkeepM;
	needsGeo = def->IsNeedGeo();
	isTargFac = def->IsTargetingFacility();
	isRezAble = def->IsAbleToResurrect();
	isKamikazeD = def->IsAbleToKamikaze()
		|| ((def->GetSelfDCountdown() == 0) && !def->IsBuilder());   // crawling bombs: countdown-0 selfd, no kamikaze flag (corroach)
	{
		// BAR's own group for exploding units. The Epic Tumbleweed (armvadert4)
		// selfds on a 10 s countdown, so the test above missed it: it was priced
		// as army and retreated home to detonate in our base.
		auto ug = customParams.find("unitgroup");
		if ((ug != customParams.end()) && (ug->second == "explo")
			&& (def->GetSpeed() > 0.f) && !def->IsBuilder()) {
			isKamikazeD = true;
		}
	}
	areaCells = (def->GetXSize() / 2) * (def->GetZSize() / 2);
	footX = def->GetXSize() / 2;
	footZ = def->GetZSize() / 2;
	// What this def does to its neighbours when it dies. Read here because the
	// raw UnitDef is in hand; the placement lattice prices chain risk from it.
	springai::WeaponDef* deathWD = def->GetDeathExplosion();
	if (deathWD != nullptr) {
		blastRadius = deathWD->GetAreaOfEffect();
		blastEdge = deathWD->GetEdgeEffectiveness();
		springai::Damage* deathDmg = deathWD->GetDamage();
		if (deathDmg != nullptr) {
			const std::vector<float> dmgTypes = deathDmg->GetTypes();
			if (!dmgTypes.empty()) {
				blastDamage = dmgTypes[0];  // armour index 0 is "default"
			}
			delete deathDmg;
		}
		delete deathWD;
	}
	springai::WeaponDef* selfDWD = def->GetSelfDExplosion();
	if (selfDWD != nullptr) {
		selfDRadius = selfDWD->GetAreaOfEffect();
		selfDEdge = selfDWD->GetEdgeEffectiveness();
		springai::Damage* selfDDmg = selfDWD->GetDamage();
		if (selfDDmg != nullptr) {
			const std::vector<float> dmgTypes = selfDDmg->GetTypes();
			if (!dmgTypes.empty()) {
				selfDDamage = dmgTypes[0];
			}
			delete selfDDmg;
		}
		delete selfDWD;
	}
	storeM = def->GetStorage(resM);
	storeE = def->GetStorage(resE);
	convCapacityE = .0f;
	convRatioM = .0f;
	auto it = customParams.find("income_energy");
	makeE = (it != customParams.end())
			? utils::string_to_float(it->second)
			: def->GetResourceMake(resE) - upkeepE;
	if (makeE < 1.f) {
		const float windGen = def->GetWindResourceGenerator(resE);
		if (windGen >= 1.f) {
			const float avgWind = utils::AverageWind(circuit->GetMap()->GetMinWind(), circuit->GetMap()->GetMaxWind());
			makeE = std::min(avgWind, windGen);
		} else {
			const float tidalGen = def->GetTidalResourceGenerator(resE);
			if (tidalGen > 0.f) {
				makeE = tidalGen * circuit->GetMap()->GetTidalStrength();
			}
		}
	}

	it = customParams.find("energyconv_capacity");
	if (it != customParams.end()) {
		convCapacityE = utils::string_to_float(it->second);
		upkeepE += convCapacityE;
	}
	it = customParams.find("energyconv_efficiency");
	if (it != customParams.end()) {
		convRatioM = utils::string_to_float(it->second);
	}

	it = customParams.find("canjump");
	isAbleToJump = (it != customParams.end()) && (utils::string_to_int(it->second) == 1);
	if (isAbleToJump) {
		it = customParams.find("jump_range");
		jumpRange = (it != customParams.end()) ? utils::string_to_float(it->second) : 400.0f;
	}

	// BAR spells this "drone", not "is_drone". Upstream only looked for
	// "is_drone", which appears NOWHERE in the BAR unit tree -- so this whole
	// branch was dead here and drones were treated as ordinary units: worth
	// chasing, worth shooting, and counted at full cost in the threat map.
	// apexearth: "when fighting enemy legion hives, find the base unit, don't
	// bother stopping to shoot at drones so much... need to kill the base."
	// A legdrone is 15 metal and respawns from a 300-metal leghive, so trading
	// shots with them is unwinnable by construction.
	// Both names accepted: "is_drone" stays for whatever game does use it.
	it = customParams.find("is_drone");
	if (it == customParams.end()) {
		it = customParams.find("drone");
	}
	if ((it != customParams.end()) && (utils::string_to_int(it->second) == 1)) {
		// Bad category feeds noChaseCategory and targetCategory (~bad) below,
		// i.e. "do not divert to chase or target this". Units still return fire
		// at whatever is shooting them; they just stop walking off after chaff.
		category |= circuit->GetBadCategory();
		costM *= 0.1f;  // avoid threat metal
	}

//	if (customParams.find("boost_speed_mult") != customParams.end()) {
//		AddAttribute(ATTR_TYPE(BOOST));
//	}

	bool isDynamic = false;
	if (customParams.find("level") != customParams.end()) {
		isDynamic = customParams.find("dynamic_comm") != customParams.end();
		AddRole(ROLE_TYPE(COMM));
	} else if (customParams.find("iscommander") != customParams.end()) {
		AddRole(ROLE_TYPE(COMM));
	}

	it = customParams.find("midposoffset");
	if (it != customParams.end()) {
		const std::string& str = it->second;
		std::string::const_iterator start = str.begin();
		std::string::const_iterator end = str.end();
		std::regex pattern("([+-]?([0-9]*[.])?[0-9]+)");
		std::smatch section;
		int index = 0;
		while (std::regex_search(start, end, section, pattern) && (index < 3)) {
			midPosOffset[index++] = utils::string_to_float(section[1]);
			start = section[0].second;
		}
	} else {
		midPosOffset = ZeroVector;
	}

	WeaponDef* sd = def->GetShieldDef();
	const bool isShield = (sd != nullptr);
	if (isShield) {
		Shield* shield = sd->GetShield();
		shieldRadius = shield->GetRadius();
		maxShield = shield->GetPower();
		shieldRegen = shield->GetPowerRegen();
		shieldIntercept = shield->GetInterceptType();
		delete shield;
	}
	delete sd;

	WeaponDef* stockDef = def->GetStockpileDef();
	if (stockDef != nullptr) {
		AddAttribute(ATTR_TYPE(STOCK));
		// apex: a stockpiled shot that spawns a unit (the Pawn Launcher's armpw) is a launcher, not a nuke.
		{
			const std::map<std::string, std::string> cp = stockDef->GetCustomParams();
			auto it = cp.find("spawns_name");
			isStockSpawner = (it != cp.end()) && !it->second.empty();
			auto lim = cp.find("stockpilelimit");
			if (lim != cp.end()) {
				try { stockLimit = std::stoi(lim->second); } catch (...) {}
			}
			stockTime = stockDef->GetStockpileTime() / FRAMES_PER_SEC;
		}
		weaponDef = circuit->GetWeaponDef(stockDef->GetWeaponDefId());
		delete stockDef;
	}

	{
		// Nuke interceptors hide behind the !IsAbleToAttack early return below;
		// scan the mounts for them first (init-only cost).
		auto anMounts = def->GetWeaponMounts();
		for (springai::WeaponMount* anMount : anMounts) {
			springai::WeaponDef* anWd = anMount->GetWeaponDef();
			if ((anWd != nullptr) && (anWd->GetInterceptor() & 1)) {
				isAntiNukeW = true;
				antiCover = std::max(antiCover, anWd->GetCoverageRange());
			}
			delete anWd;
			delete anMount;
		}
	}
	if (!def->IsAbleToAttack()) {
		if (isShield) {
			auto mounts = def->GetWeaponMounts();
			for (WeaponMount* mount : mounts) {
				WeaponDef* wd = mount->GetWeaponDef();
				if ((shieldMount == nullptr) && wd->IsShield()) {
					shieldMount = mount;  // NOTE: Unit may have more than 1 shield
				} else {
					delete mount;
				}
				delete wd;
			}
		}
		// NOTE: Aspis (mobile shield) has 10 damage for some reason, break
		return;
	}

	/*
	 * DPS and Weapon calculations
	 */
	std::set<CWeaponDef::Id> allWeaponDefs;
	minRange = std::numeric_limits<float>::max();
	float minReloadTime = std::numeric_limits<float>::max();
	float bestDGunReload = std::numeric_limits<float>::max();
	float bestWpRange = std::numeric_limits<float>::max();
	float airDps = .0f;
	float airDmg = .0f;
	float fireDps = .0f;  // weapons that fire on their own: a D-gun is a command, not a rate
	float fireDmg = .0f;
	float fireSurfDps = .0f, fireAirDps = .0f, fireWaterDps = .0f;
	float fireSurfDmg = .0f, fireAirDmg = .0f, fireWaterDmg = .0f;
	float surfDps = .0f;
	float surfDmg = .0f;
	float waterDps = .0f;
	float waterDmg = .0f;
	float vAir = .0f, vSurf = .0f, vWater = .0f, vFire = .0f, vFireAir = .0f, vFireSurf = .0f;
	float sweepLossAll = .0f, sweepLossSurf = .0f, sweepLossAir = .0f;
	float stockShiftAir = .0f, stockShiftSurf = .0f, stockShiftWater = .0f;  // old (frames-as-seconds) minus new dps
	// apex: the LONGEST land weapon decides whether this unit's reach is real.
	// isAlwaysHit answers a different question -- it gates air targeting, so its
	// bar is "can hit an aircraft", which condemns a Tzar and blesses a Luger.
	float longestLandRange = .0f;
	bool longestLandDumb = false;
	int intercept = 0;  // S7: the raw GetInterceptor, logged once per def below
	bool hasZeroRangeWpn = false;
	float paralyzerRange = 0.f;  // apex: the longest paralyzer weapon, the reach of a launcher no category below names
	CWeaponDef* bestDGunDef = nullptr;
	CWeaponDef* bestWpDef = nullptr;
	WeaponMount* bestDGunMnt = nullptr;
	WeaponMount* bestWpMnt = nullptr;
	bool canSurfTargetAir = false;
	bool canSurfTargetLand = false;
	bool canSurfTargetWater = false;
	bool canSubTargetAir = false;
	bool canSubTargetLand = false;
	bool canSubTargetWater = false;
	auto mounts = def->GetWeaponMounts();
	for (WeaponMount* mount : mounts) {
		WeaponDef* wd = mount->GetWeaponDef();
		const std::map<std::string, std::string>& customParams = wd->GetCustomParams();

		if (customParams.find("fake_weapon") != customParams.end()) {
			delete wd;
			delete mount;
			continue;
		}

		{
			auto cu = customParams.find("carried_unit");
			if (cu != customParams.end()) {
				droneName = cu->second;
				auto mu = customParams.find("maxunits");
				const int mx = (mu != customParams.end())
						? utils::string_to_int(mu->second) : 1;
				droneCount = (mx > 1) ? mx : 1;
			}
		}

		float dps = .0f;
		float dmg = .0f;
		// damage is per projectile: a shot fires salvo x projectiles of them
		const float volMul = (float)wd->GetSalvoSize() * (float)std::max(1, wd->GetProjectilesPerShot());
		bool wDeals = false;  // extra_damage / statsdamage: every domain
		bool dAir = false, dLand = false, dWater = false;

		// FIXME: Paralyzer with extra_damage should have more scale than without.
		// Though extra_damage is Zero-K's feature.
		float scale = wd->IsParalyzer() ? 0.1f : 1.0f;
		auto it = customParams.find("disarmdamageonly");
		if ((it != customParams.end()) && (utils::string_to_int(it->second) == 1)) {
			scale = 0.5f;
		}

		it = customParams.find("timeslow_onlyslow");
		if ((it != customParams.end()) && (utils::string_to_int(it->second) == 1)) {
			scale = 0.5f;
		} else {
			it = customParams.find("timeslow_damagefactor");
			if (it != customParams.end()) {
				scale = utils::string_to_float(it->second);
			}
		}

		it = customParams.find("is_capture");
		if ((it != customParams.end()) && (utils::string_to_int(it->second) == 1)) {
			scale = 2.0f;
		}

		float extraDmg = .0f;
		it = customParams.find("extra_damage");
		if (it != customParams.end()) {
			extraDmg += utils::string_to_float(it->second);
		}

		it = customParams.find("area_damage_dps");
		if (it != customParams.end()) {
			extraDmg += utils::string_to_float(it->second);
			it = customParams.find("area_damage_is_impulse");
			if ((it != customParams.end()) && (utils::string_to_int(it->second) == 1)) {
				scale = 0.02f;
			}
		}

//		if (customParams.find("reammoseconds") != customParams.end()) {
//			AddAttribute(ATTR_TYPE(REARM));
//		}

		float reloadTime = wd->GetReload();  // seconds
		if (minReloadTime > reloadTime) {
			minReloadTime = reloadTime;
		}
		// A sweepfire weapon (Bastion's heat ray) fires continuously once locked; BAR's own unit info
		// reads its rate as damage x sweepfire per second -- the lower of the two it shows (mindps; maxdps
		// divides by minIntensity). Per reload it read a 12th of that.
		float sweepKeep = 1.f;
		it = customParams.find("sweepfire");
		if (it != customParams.end()) {
			const float sweep = utils::string_to_float(it->second);
			if (sweep > 0.f) {
				reloadTime = wd->GetSalvoSize() / sweep;
			}
		}
		// The game later renamed it (common/weapons.lua getBeamFiringCycle): the beam fires for
		// sweepfire_firetime out of sweepfire_reloadtime (else reload), one shot per beam's frames.
		// The old key went silent: legbastion read 52 dps again in a 10-17 game.
		it = customParams.find("sweepfire_firetime");
		if (it != customParams.end()) {
			const float fireS = utils::string_to_float(it->second);
			auto ir = customParams.find("sweepfire_reloadtime");
			const float cycleS = (ir != customParams.end()) ? utils::string_to_float(ir->second) : wd->GetReload();
			const int beamF = std::max(1, (int)std::floor(wd->GetBeamTime() * FRAMES_PER_SEC));
			const int fireF = (int)std::floor(fireS * FRAMES_PER_SEC + 0.5f);
			const float shots = (float)std::max(1, wd->GetProjectilesPerShot()) * fireF / beamF;
			if ((shots > 0.f) && (cycleS > 0.f)) {
				reloadTime = cycleS * volMul / shots;
			}
			// An aircraft's beam moves with it: one target is inside the AoE for 2 x aoe of flight, not the whole sweep.
			if (isAbleToFly && (speed > 0.f) && (wd->GetAreaOfEffect() > 0.f) && (fireF > 0)) {
				const float stepE = speed / FRAMES_PER_SEC * beamF;
				const float on = std::ceil(2.f * wd->GetAreaOfEffect() / stepE);
				sweepKeep = std::min(1.f, on * beamF / (float)fireF);  // per projectile
				circuit->LOG("apex: sweep-pass %s ticks=%.0f of %.1f keep=%.3f", def->GetName(), on, shots, sweepKeep);
			}
			circuit->LOG("apex: sweepfire %s fire=%.2fs cycle=%.2fs shots=%.1f reloadEq=%.3fs",
					def->GetName(), fireS, cycleS, shots, reloadTime);
		}
		for (const auto& kv : customParams) {
			if ((kv.first.rfind("sweepfire", 0) == 0) && (kv.first != "sweepfire")
				&& (kv.first != "sweepfire_firetime") && (kv.first != "sweepfire_reloadtime")) {
				circuit->LOG("apex: sweepfire-unread %s %s=%s", def->GetName(), kv.first.c_str(), kv.second.c_str());
			}
		}
		if (extraDmg > 0.1f) {
			wDeals = true;
			dmg += extraDmg;
			dps += extraDmg * volMul / reloadTime * scale;
		}

		// BAR SAYS "DO NOT SHOOT AT AIR" WITH badtargetcategory, not by leaving
		// VTOL out of onlytargetcategory: armpw declares onlytargetcategory
		// "NOTSUB" (which CONTAINS VTOL) and badtargetcategory "VTOL". Reading
		// only the first made a 180-range cannon bot surface-to-air, and the
		// squad's air filter tests the LEADER's def -- so one Pawn in front
		// pointed the whole row at a bomber it cannot reach.
		int weaponCat = mount->GetOnlyTargetCategory() & ~mount->GetBadTargetCategory();
		targetCategory |= weaponCat;

		const float wdAoe = wd->GetAreaOfEffect();
		aoe = std::max(aoe, wdAoe);

		std::string wt(wd->GetType());  // @see https://springrts.com/wiki/Gamedev:WeaponDefs
		const float projectileSpeed = wd->GetProjectileSpeed();
//		it = customParams.find("truerange");
		const float range = /*(it != customParams.end()) ? utils::string_to_float(it->second) : */wd->GetRange();

		// PER WEAPON, resolving the FIXME on the member: isAlwaysHit accumulates
		// with |= across the whole loop, so once ANY weapon was instant-hit every
		// LATER weapon over 150 range counted as an air weapon whatever its own
		// type or projectile speed. The member keeps its old meaning (ThreatMap
		// reads it as "this def has an always-hit weapon"); only the air test
		// below becomes per-weapon, which is what it always claimed to be.
		const bool wAlwaysHit =
				((((wt == "Cannon") || (wt == "DGun") || (wt == "EmgCannon") || (wt == "Flame") ||
				(wt == "LaserCannon") || (wt == "AircraftBomb")) && (projectileSpeed * FRAMES_PER_SEC >= .8f * range))  // Cannons with fast projectiles
				|| (wt == "BeamLaser") || (wt == "LightningCannon") || (wt == "Rifle")  // Instant-hit
				|| (((wt == "MissileLauncher") || (wt == "StarburstLauncher") || ((wt == "TorpedoLauncher") && wd->IsSubMissile())) && wd->IsTracks()));  // Missiles
		isAlwaysHit |= wAlwaysHit;
		isBombDropper |= isAbleToFly && (wt == "AircraftBomb");
		const bool isAirWeapon = wAlwaysHit && (range > 150.f);
		canSurfTargetAir |= isAirWeapon;

		const bool isLandWeapon = ((wt != "TorpedoLauncher") || wd->IsSubMissile());
		canSurfTargetLand |= isLandWeapon;

		const bool isWaterWeapon = wd->IsWaterWeapon();
		canSurfTargetWater |= isWaterWeapon;

		const bool isFireSubmersed = wd->IsFireSubmersed();
		canSubTargetAir |= (isAirWeapon && isWaterWeapon && isFireSubmersed);
		canSubTargetLand |= (isLandWeapon && isWaterWeapon && isFireSubmersed);
		canSubTargetWater |= (isWaterWeapon && isFireSubmersed);

		it = customParams.find("statsdamage");
		if (it != customParams.end()) {
			float localDmg = utils::string_to_float(it->second);
			localDmg *= std::pow(2.0f, (wd->IsDynDamageInverted() ? 1 : -1) * wd->GetDynDamageExp());
			wDeals |= localDmg > 0.f;
			dmg += localDmg;
			dps += localDmg * volMul / reloadTime * scale;
		} else {
			Damage* damage = wd->GetDamage();
			const std::vector<float>& damages = damage->GetTypes();
			delete damage;
			// stockpile time comes in frames: a 1.8 s Mosquito stockpile read as 54 s gave it 0.8 dps
			// Manual-fire stockpiles (silos, tactical launchers) keep the known-wrong frames-as-seconds on purpose until
			// their pricing is redone (issues/legion-air-martyrs-not-mosquitos.md).
			const float stockS = !wd->IsStockpileable() ? 0.f
					: wd->IsManualFire() ? wd->GetStockpileTime() : wd->GetStockpileTime() / FRAMES_PER_SEC;
			const float stockOldS = wd->IsStockpileable() ? wd->GetStockpileTime() : 0.f;
			auto adjustDamage = [&damages, wd, volMul, reloadTime, scale, stockS, stockOldS](const std::vector<int>& armorTypes, float& outDmg, float& outDps, float& outShift) {
				float localDmg = .0f;
				for (int type : armorTypes) {
					// if the weapon is paralyzer, limit the damage contribution to 100, eg: armthor missle doesnt actually do 80000 damage
					localDmg += wd->IsParalyzer() ? std::min(100.0f, damages[type]) : damages[type];
				}
				localDmg /= armorTypes.size();
				localDmg *= std::pow(2.0f, (wd->IsDynDamageInverted() ? 1 : -1) * wd->GetDynDamageExp());
				outDmg += localDmg;
				// factor in stockpile weapons that take a long time to build, use their build time and assume thats their 'reload' time
				const float d = localDmg * volMul * scale;
				outDps += d / std::max(reloadTime, stockS);
				outShift += d / std::max(reloadTime, stockOldS) - d / std::max(reloadTime, stockS);
			};
			float aD = .0f, aP = .0f, sD = .0f, sP = .0f, wD = .0f, wP = .0f;
			if ((weaponCat & circuit->GetAirCategory()) && isAirWeapon) {
				adjustDamage(armor.airTypes, aD, aP, stockShiftAir);
			}
			if ((weaponCat & circuit->GetLandCategory()) && isLandWeapon) {
				adjustDamage(armor.surfTypes, sD, sP, stockShiftSurf);
				if (dpsByArmor.size() < damages.size()) {
					dpsByArmor.resize(damages.size(), 0.f);
				}
				for (size_t ty = 0; ty < damages.size(); ++ty) {
					float one = wd->IsParalyzer() ? std::min(100.0f, damages[ty]) : damages[ty];
					one *= std::pow(2.0f, (wd->IsDynDamageInverted() ? 1 : -1) * wd->GetDynDamageExp());
					dpsByArmor[ty] += one * volMul / std::max(reloadTime, stockS) * scale;
				}
			}
			if ((weaponCat & circuit->GetWaterCategory()) && isWaterWeapon) {
				adjustDamage(armor.waterTypes, wD, wP, stockShiftWater);
			}
			vAir += aD * volMul; vSurf += sD * volMul; vWater += wD * volMul;
			dAir = aD > 0.f; dLand = sD > 0.f; dWater = wD > 0.f;
			sweepLossAll += std::max(std::max(aP, sP), wP) * (1.f - sweepKeep);
			sweepLossSurf += sP * (1.f - sweepKeep); sweepLossAir += aP * (1.f - sweepKeep);
			if (!wd->IsManualFire()) {
				vFire += std::max(std::max(aD, sD), wD) * volMul;
				vFireAir += aD * volMul; vFireSurf += sD * volMul;
			}
			airDmg += aD; airDps += aP;
			surfDmg += sD; surfDps += sP;
			waterDmg += wD; waterDps += wP;
			if ((wt == "DGun") && (weaponCat & circuit->GetLandCategory()) && isLandWeapon && (range > dgunReach)) {
				dgunReach = range;
				dgunReload = reloadTime;
				const float mul = std::pow(2.0f, (wd->IsDynDamageInverted() ? 1 : -1) * wd->GetDynDamageExp()) * wd->GetSalvoSize();
				dgunShots.assign(damages.begin(), damages.end());
				for (float& s : dgunShots) {
					s *= mul;
				}
			}
			if (!wd->IsManualFire()) {
				fireDps += std::max(std::max(aP, sP), wP);
				fireDmg += std::max(std::max(aD, sD), wD);
				fireAirDps += aP; fireSurfDps += sP; fireWaterDps += wP;
				fireAirDmg += aD; fireSurfDmg += sD; fireWaterDmg += wD;
			}
		}
		if (!wd->IsManualFire()) {
			fireDps += dps;
			fireDmg += dmg;
			fireAirDps += dps; fireSurfDps += dps; fireWaterDps += dps;
			fireAirDmg += dmg; fireSurfDmg += dmg; fireWaterDmg += dmg;
		}
		if (!wd->IsManualFire()) {
			vFire += dmg * volMul; vFireAir += dmg * volMul; vFireSurf += dmg * volMul;
		}
		vAir += dmg * volMul; vSurf += dmg * volMul; vWater += dmg * volMul;
		sweepLossAll += dps * (1.f - sweepKeep); sweepLossSurf += dps * (1.f - sweepKeep); sweepLossAir += dps * (1.f - sweepKeep);
		airDmg += dmg;
		airDps += dps;
		surfDmg += dmg;
		surfDps += dps;
		waterDmg += dmg;
		waterDps += dps;

		// a 0-range footstep "weapon" (Titan, Behemoth, Sumo) set the squad ring
		// radius to 0: the row was ordered onto the target itself
		if (range > 0.f) {
			minRange = std::min(minRange, range);
		} else {
			hasZeroRangeWpn = true;
		}
		if (wd->IsParalyzer()) {
			paralyzerRange = std::max(paralyzerRange, range);
		}
		// apex: a weapon that only answers a fire COMMAND (D-gun, nuke, Juno) or
		// that only hits projectiles (antinuke) never shoots a unit walking past,
		// so its range is not reach. @see GetAutoRange.
		intercept |= wd->GetInterceptor();
		shotShieldMask |= wd->GetInterceptedByShieldType();
		// BAR zeroes the engine's damage to shields so every shot meets the dome and applies its own, customparam
		// shield_damage (gamedata/alldefs_post.lua, unit_shield_behaviour.lua)
		if (wd->GetInterceptedByShieldType() != 0) {
			auto sit = customParams.find("shield_damage");
			if (sit != customParams.end()) {
				shieldDps = std::max(shieldDps, 0.f) + utils::string_to_float(sit->second) * wd->GetSalvoSize()
						* std::max(1, wd->GetProjectilesPerShot()) / std::max(reloadTime, 1.f / FRAMES_PER_SEC);
			}
		}
		const bool isAutoFire = !wd->IsManualFire() && (wd->GetInterceptor() == 0);
		const bool wInstant = (wt == "BeamLaser") || (wt == "LightningCannon") || (wt == "Rifle")
				|| (((wt == "MissileLauncher") || (wt == "StarburstLauncher") || (wt == "TorpedoLauncher")) && wd->IsTracks());
		const float wShellS = (wInstant || (projectileSpeed <= 0.f)) ? 1.0e9f : projectileSpeed * FRAMES_PER_SEC;
		auto noteAuto = [this, wShellS](RangeType rt, float r) {
			float& ar = autoRange[static_cast<RangeT>(rt)];
			if (r > ar) {
				ar = r;
				autoShellS[static_cast<RangeT>(rt)] = wShellS;
			}
		};
		if ((weaponCat & circuit->GetAirCategory()) && isAirWeapon) {
			float& mr = maxRange[static_cast<RangeT>(RangeType::AIR)];
			mr = std::max(mr, range);
			if ((wDeals || dAir) && (wd->GetInterceptor() == 0)) {
				float& dr = dmgRange[static_cast<RangeT>(RangeType::AIR)];
				dr = std::max(dr, range);
			}
			if (mr > maxRange[static_cast<RangeT>(maxRangeType)]) {
				maxRangeType = RangeType::AIR;
			}
			if (isAutoFire) {
				noteAuto(RangeType::AIR, range);
			}
		}
		if ((weaponCat & circuit->GetLandCategory()) && isLandWeapon && (range > longestLandRange)) {
			longestLandRange = range;
			// An unguided rocket flies where it was pointed; a cannon shell is
			// aimed with lead and a tracking missile steers. Only the first
			// misses a mover as a matter of course, which is why its reach is
			// reach against buildings.
			longestLandDumb = ((wt == "MissileLauncher") || (wt == "StarburstLauncher")
					|| (wt == "TorpedoLauncher")) && !wd->IsTracks();
		}
		if ((weaponCat & circuit->GetLandCategory()) && isLandWeapon) {
			const float landRange = (isAbleToFly && (wt == "Cannon")) ? range * 1.25f : range;  // 1.25 - gunship height hax
			float& mr = maxRange[static_cast<RangeT>(RangeType::LAND)];
			mr = std::max(mr, landRange);
			if ((wDeals || dLand) && (wd->GetInterceptor() == 0)) {
				float& dr = dmgRange[static_cast<RangeT>(RangeType::LAND)];
				dr = std::max(dr, landRange);
			}
			if (mr > maxRange[static_cast<RangeT>(maxRangeType)]) {
				maxRangeType = RangeType::LAND;
			}
			if (isAutoFire) {
				noteAuto(RangeType::LAND, landRange);
			}
		}
		if ((weaponCat & circuit->GetWaterCategory()) && isWaterWeapon) {
			float& mr = maxRange[static_cast<RangeT>(RangeType::WATER)];
			mr = std::max(mr, range);
			if ((wDeals || dWater) && (wd->GetInterceptor() == 0)) {
				float& dr = dmgRange[static_cast<RangeT>(RangeType::WATER)];
				dr = std::max(dr, range);
			}
			if (mr > maxRange[static_cast<RangeT>(maxRangeType)]) {
				maxRangeType = RangeType::WATER;
			}
			if (isAutoFire) {
				noteAuto(RangeType::WATER, range);
			}
		}

		// FIXME: hasDGun is actually "manual command to fire required". There's "DGun" weapon type,
		//        but game can make custom weapons and commands and there's no way to tell that it's
		//        secondary manually fired weapon. @see ZK's Krow
		if (hasDGun && wd->IsManualFire() && (reloadTime < bestDGunReload)) {
			// NOTE: Disable commander's dgun, because no usage atm
//			if (customParams.find("manualfire") == customParams.end()) {
				bestDGunReload = reloadTime;
				bestDGunDef = circuit->GetWeaponDef(wd->GetWeaponDefId());
				delete bestDGunMnt;
				bestDGunMnt = mount;
				targetCategoryDGun |= weaponCat;
				hasSurfToAirDGun   |= (weaponCat & circuit->GetAirCategory()) && isAirWeapon;
				hasSurfToLandDGun  |= (weaponCat & circuit->GetLandCategory()) && isLandWeapon;
				hasSurfToWaterDGun |= (weaponCat & circuit->GetWaterCategory()) && isWaterWeapon;
				hasSubToAirDGun    |= (weaponCat & circuit->GetAirCategory()) && (isAirWeapon && isWaterWeapon && isFireSubmersed);
				hasSubToLandDGun   |= (weaponCat & circuit->GetLandCategory()) && (isLandWeapon && isWaterWeapon && isFireSubmersed);
				hasSubToWaterDGun  |= (weaponCat & circuit->GetWaterCategory()) && (isWaterWeapon && isFireSubmersed);
//			} else {  // FIXME: Dynamo com workaround
//				delete mount;
//			}
		} else if (wd->IsShield()) {
			if (shieldMount == nullptr) {
				shieldMount = mount;  // NOTE: Unit may have more than 1 shield
			} else {
				delete mount;
			}
		} else if ((range < bestWpRange) && ((range > 0.f) || (wdAoe > 64.0f))) {
			// NOTE: Weapon with least range considered representative of a unit.
			// TODO: Consider 2 representatives: minRange and maxRange.
			// (Would prefer to avoid arbitrary array of weapons)
			bestWpDef = circuit->GetWeaponDef(wd->GetWeaponDefId());
			delete bestWpMnt;
			bestWpMnt = mount;
			bestWpRange = range;
		} else {
			delete mount;
		}

		allWeaponDefs.insert(wd->GetWeaponDefId());

		delete wd;
	}

	circuit->BindUnitToWeaponDefs(GetId(), allWeaponDefs, IsMobile());

	if ((std::fabs(stockShiftAir) > .01f) || (std::fabs(stockShiftSurf) > .01f) || (std::fabs(stockShiftWater) > .01f)) {
		circuit->LOG("apex: stockpile-dps %s surf=%.2f->%.2f air=%.2f->%.2f water=%.2f->%.2f (weapon sums, before caps)",
				def->GetName(), surfDps + stockShiftSurf, surfDps, airDps + stockShiftAir, airDps,
				waterDps + stockShiftWater, waterDps);
	}

	if (isDynamic) {  // FIXME: Dynamo com workaround
		airDps /= mounts.size();
		airDmg /= mounts.size();
		surfDps /= mounts.size();
		surfDmg /= mounts.size();
		waterDps /= mounts.size();
		waterDmg /= mounts.size();
	}

	if (minReloadTime < std::numeric_limits<float>::max()) {
		reloadTime = minReloadTime * FRAMES_PER_SEC;
	}
	if (bestDGunReload < std::numeric_limits<float>::max()) {
		dgunDef = bestDGunDef;
		dgunMount = bestDGunMnt;
	}
	if (bestWpRange < std::numeric_limits<float>::max()) {
		weaponDef = bestWpDef;
		weaponMount = bestWpMnt;
	}

	isDumbFire = longestLandDumb;
	// apex: A PARALYZER WHOSE ONLY TARGETS ARE ITS OWN CATEGORY (the EMP launcher armemp targets EMPABLE) matched none
	// of the land/air/water categories above, so its reach read 0: never sited, and CSuperTask::AimLauncher's pool (in
	// range of 0) was always empty (11-13 fortress scenario: "outranged(r0<=line620)"). Its paralyzer is its land reach.
	if ((GetMaxRange() <= 0.f) && (paralyzerRange > 0.f)) {
		maxRange[static_cast<RangeT>(RangeType::LAND)] = paralyzerRange;
		maxRangeType = RangeType::LAND;
	}
	if (hasZeroRangeWpn && (minRange == std::numeric_limits<float>::max())) {
		minRange = 0.f;
	}

	// apex/S7: one line for every def whose longest weapon is not reach. Proves
	// IsManualFire/GetInterceptor read live values, and names the defs that used
	// to project a map-wide no-go zone through GetEnemyReachSlack.
	if (GetMaxRange() > GetAutoRange()) {
		circuit->LOG("apex: reach %s maxRange=%.0f autoRange=%.0f interceptor=%i",
				def->GetName(), GetMaxRange(), GetAutoRange(), intercept);
	}
	// The other way a range is not reach: a shell that takes longer than a
	// second to arrive. One line per def whose surface reach shrinks.
	{
		const float lr = GetAutoRange(RangeType::LAND);
		const float ls = GetAutoShellSpeed(RangeType::LAND);
		if ((lr > 0.f) && (ls < lr)) {
			circuit->LOG("apex: reach-mover %s range=%.0f shell=%.0f/s", def->GetName(), lr, ls);
		}
	}

	isAttacker = (airDps > .1f) || (surfDps > .1f) || (waterDps > .1f);
	if (IsMobile() && !IsAttacker()) {  // mobile bomb?
		WeaponDef* wd = def->GetDeathExplosion();
		aoe = wd->GetAreaOfEffect();
		if (aoe > 64.0f) {
			// power
			float localDmg = .0f;
			it = customParams.find("statsdamage");
			if (it != customParams.end()) {
				localDmg = utils::string_to_float(it->second);
			} else {
				Damage* damage = wd->GetDamage();
				const std::vector<float>& damages = damage->GetTypes();
				delete damage;
				localDmg = damages[0];  // default
			}
			float localDps = localDmg * wd->GetSalvoSize();
			airDmg += localDmg;
			airDps = localDps;
			surfDmg += localDmg;
			surfDps = localDps;
			waterDmg += localDmg;
			waterDps = localDps;
			isAttacker = (airDps > .1f) || (surfDps > .1f) || (waterDps > .1f);
			// range
			minRange = aoe;
			for (RangeT rt = 0; rt < static_cast<RangeT>(RangeType::_SIZE_); ++rt) {
				float& mr = maxRange[rt];
				mr = std::max(mr, aoe);
			}
			// category
			targetCategory = wd->GetOnlyTargetCategory();  // 0xFFFFFFFF
			if (~targetCategory == 0) {
				targetCategory = ~circuit->GetBadCategory();
			}
			category |= circuit->GetBadCategory();  // do not chase bombs
		}
		delete wd;
	}

	// NOTE: isTracks filters units with slow weapon (hermit, recluse, rocko)
	hasSurfToAir   = (targetCategory & circuit->GetAirCategory()) && canSurfTargetAir;
	hasSurfToLand  = (targetCategory & circuit->GetLandCategory()) && canSurfTargetLand;
	hasSurfToWater = (targetCategory & circuit->GetWaterCategory()) && canSurfTargetWater;
	hasSubToAir    = (targetCategory & circuit->GetAirCategory()) && canSubTargetAir;
	hasSubToLand   = (targetCategory & circuit->GetLandCategory()) && canSubTargetLand;
	hasSubToWater  = (targetCategory & circuit->GetWaterCategory()) && canSubTargetWater;

	// TODO: Include projectile-speed/range, armor
	//       health /= def->GetArmoredMultiple();
	const float dmg = std::max(std::max(waterDmg, surfDmg), airDmg);
	const float dps = std::max(std::max(waterDps, surfDps), airDps);
	// Captured here, after the mobile-bomb substitution above, so the identity
	// power == sqrt(rawDps)*rawDmg^0.25*THREAT_MOD*sqrt(hp+shield) holds by
	// construction for any def whose power is not later modded.
	// The script values a unit by these; the commander's 111k D-gun "dps"
	// made him read as six pawns once the power mod divided it back out.
	rawDps = (fireDps > .1f) ? std::min(dps, fireDps) : dps;
	rawDmg = (fireDps > .1f) ? std::min(dmg, fireDmg) : dmg;
	// apex_surf_dps: an anti-air missile is no ground gun (armamph read its VTOL-only launcher as land dps)
	const bool fired = fireDps > .1f;
	rawSurfDps = fired ? std::min(surfDps, fireSurfDps) : surfDps;
	rawAirDps = fired ? std::min(airDps, fireAirDps) : airDps;
	rawWaterDps = fired ? std::min(waterDps, fireWaterDps) : waterDps;
	rawSurfDmg = fired ? std::min(surfDmg, fireSurfDmg) : surfDmg;
	rawAirDmg = fired ? std::min(airDmg, fireAirDmg) : airDmg;
	rawWaterDmg = fired ? std::min(waterDmg, fireWaterDmg) : waterDmg;
	const float vAll = std::max(std::max(vWater, vSurf), vAir);
	volDmg = fired ? std::min(vAll, vFire) : vAll;
	volSurfDmg = fired ? std::min(vSurf, vFireSurf) : vSurf;
	volAirDmg = fired ? std::min(vAir, vFireAir) : vAir;
	scoreDps = std::max(0.f, rawDps - sweepLossAll);
	scoreSurfDps = std::max(0.f, rawSurfDps - sweepLossSurf);
	scoreAirDps = std::max(0.f, rawAirDps - sweepLossAir);
	defThrDmg = pwrDmg = sqrtf(dps) * std::pow(dmg, 0.25f) * THREAT_MOD;
	defThreat = power = defThrDmg * sqrtf(health + maxShield * SHIELD_MOD);
	// Without the manual-fire weapons: a D-gun hits nothing that flies, and counted here it kept every air raid off
	// commanders.
	airThrDmg = sqrtf(rawAirDps) * std::pow(rawAirDmg, 0.25f) * THREAT_MOD;
	surfThrDmg = sqrtf(surfDps) * std::pow(surfDmg, 0.25f) * THREAT_MOD;
	waterThrDmg = sqrtf(waterDps) * std::pow(waterDmg, 0.25f) * THREAT_MOD;
#if 0
	circuit->LOG("THREAT %s | def=%f air=%f surf=%f water=%f", def->GetName(), defThreat,
			airThrDmg * sqrtf(health + maxShield * SHIELD_MOD),
			surfThrDmg * sqrtf(health + maxShield * SHIELD_MOD),
			waterThrDmg * sqrtf(health + maxShield * SHIELD_MOD));
#endif
	// apex/S7: an attacker with power but no surface or air threat is invisible
	// to every script-side "can it hit what floats" test; name it once.
	if (IsAttacker() && (surfDps <= .1f) && (airDps <= .1f)) {
		circuit->LOG("apex: threat-blind %s water=%.1f cat=0x%x land=0x%x air=0x%x water=0x%x",
				def->GetName(), waterDps, targetCategory,
				circuit->GetLandCategory(), circuit->GetAirCategory(), circuit->GetWaterCategory());
	}
	if (dgunReach > 0.f) {
		circuit->LOG("apex: dgun-def %s reach=%.0f reload=%.2f shot=%.0f manual=%i dps=%.0f hp=%.0f m=%.0f speed=%.1f",
				def->GetName(), dgunReach, dgunReload, GetDGunShotAt(0), (int)hasDGun, rawDps, health, costM, speed);
	}
}

CCircuitDef::~CCircuitDef()
{
	delete def;
	delete dgunMount;
	delete shieldMount;
	delete weaponMount;
}

void CCircuitDef::Init(CCircuitAI* circuit)
{
	CTerrainData& terrainData = circuit->GetGameAttribute()->GetTerrainData();
	assert(terrainData.IsInitialized());

	if (IsAbleToFly()) {

	} else if (!IsMobile()) {  // for immobile units

		immobileTypeId = terrainData.udImmobileType[GetId()];
		// If a unit can build mobile units then it will inherit mobileType from it's options
		std::map<SMobileType::Id, float> mtUsability;
		for (CCircuitDef::Id buildId : GetBuildOptions()) {
			CCircuitDef* bdef = circuit->GetCircuitDef(buildId);
			if ((bdef == nullptr) || !bdef->IsMobile() || !bdef->IsAttacker()) {
				continue;
			}
			SMobileType::Id mtId = terrainData.udMobileType[bdef->GetId()];
			if ((mtId < 0) || (mtUsability.find(mtId) != mtUsability.end())) {
				continue;
			}
			SMobileType& mt = terrainData.pAreaData.load()->mobileType[mtId];
			mtUsability[mtId] = mt.area.empty() ? 00.0 : mt.areaLargest->percentOfMap;
		}
		float useMost = .0f;
		SMobileType::Id mtId = mobileTypeId;  // -1
		for (auto& mtkv : mtUsability) {
			if (mtkv.second > useMost) {
				mtId = mtkv.first;
				useMost = mtkv.second;
			}
		}
		mobileTypeId = mtId;

	} else {  // for mobile units

		mobileTypeId = terrainData.udMobileType[GetId()];
	}

	auto fillSurface = [this, circuit](const float minElev, const float maxElev) {
		const bool isOnWater = def->IsFloater() && !IsSubmarine() && !IsAbleToFly();
		isFloater = isOnWater && ((minElev < -1.f) && (maxElev < 1.f));
		isLander = (minElev > -100.f) && (maxElev > 100.f);
		isSurfer = isOnWater && ((minElev < -1.f) && (maxElev > 100.f));
		// FIXME: can't filter out hover. This should be floater or walking-ship
		isAbleToSwim = IsFloater();  // isOnWater && ((minElev < -1.f) && (maxElev > -100.f));
		isAbleToDive = ((minElev < -1.f) || (maxElev < 1.f)) && !IsFloater() && !IsSurfer() && !IsLander();
	};
	if (IsMobile()) {
		if (mobileTypeId >= 0) {
			SMobileType& mt = terrainData.pAreaData.load()->mobileType[mobileTypeId];
			fillSurface(mt.minElevation, mt.maxElevation);
		}
	} else {
		if (immobileTypeId >= 0) {
			SImmobileType& it = terrainData.pAreaData.load()->immobileType[immobileTypeId];
			fillSurface(it.minElevation, it.maxElevation);
		}
	}
	isAmphibious = IsAbleToDive() && !IsSubmarine() && !IsSurfer();

	UnitDef* decoyDef = def->GetDecoyDef();
	if (decoyDef != nullptr) {
		circuit->GetCircuitDef(decoyDef->GetUnitDefId())->SetIsDecoy(true);
		delete decoyDef;
	}

	int surface = 0;
	if (isAbleToFly) surface++;
	if (isFloater) surface++;
	if (isSubmarine) surface++;
	if (isAmphibious) surface++;
	if (isLander) surface++;
	if (isSurfer) surface++;
	if (surface != 1) {
		circuit->LOG("ALARM: %s | isAbleToFly: %i | isFloater: %i | isSubmarine: %i | isAmphibious: %i | isLander: %i | isSurfer: %i", def->GetName(),
				isAbleToFly, isFloater, isSubmarine, isAmphibious, isLander, isSurfer);
	}

#ifndef NDEBUG
	assert(pwrDmg >= .0f);
	assert(defThrDmg >= .0f);
	assert(airThrDmg >= .0f);
	assert(surfThrDmg >= .0f);
	assert(waterThrDmg >= .0f);
	assert(aoe >= .0f);
	assert(power >= .0f);
	assert(defThreat >= .0f);
	assert(minRange >= .0f);
	for (RangeT rt = 0; rt < static_cast<RangeT>(RangeType::_SIZE_); ++rt) {
		assert(maxRange[rt] >= 0.f);
	}
	assert(shieldRadius >= .0f);
	assert(maxShield >= .0f);
#endif
}

void CCircuitDef::AddRole(RoleT type, RoleT bindType)
{
	respRole |= GetMask(type);
	role |= GetMask(bindType);
}

void CCircuitDef::RemDGun()
{
	dgunDef = nullptr;
	delete dgunMount;
	dgunMount = nullptr;
	hasDGun = false;
	hasSurfToAirDGun = false;
	hasSurfToLandDGun = false;
	hasSurfToWaterDGun = false;
	hasSubToAirDGun = false;
	hasSubToLandDGun = false;
	hasSubToWaterDGun = false;
	targetCategoryDGun = 0;
}

void CCircuitDef::SetRange(float range)
{
	// TODO: Asserts >= 0?
	minRange = range;
	maxRangeType = RangeType::AIR;
	for (RangeT rt = 0; rt < static_cast<RangeT>(RangeType::_SIZE_); ++rt) {
		maxRange[rt] = range;
		autoRange[rt] = range;
	}
}

void CCircuitDef::SetRange(RangeType type, float range)
{
	// TODO: Asserts >= 0?
	minRange = std::min(minRange, range);
	maxRange[static_cast<RangeT>(type)] = range;
	autoRange[static_cast<RangeT>(type)] = range;
	if (range > maxRange[static_cast<RangeT>(maxRangeType)]) {
		maxRangeType = type;
	}
}

// The air layer keeps its own value: this raises what a D-gun does to ground units (the com and Behemoth berths).
void CCircuitDef::SetThreatKernel(float thrDmg)
{
	// TODO: Asserts >= 0?
	if (defThrDmg < DIV0_SLACK) {
		airThrDmg = thrDmg * airThrMod;
		surfThrDmg = thrDmg * surfThrMod;
		waterThrDmg = thrDmg * waterThrMod;
	} else {
		const float orgDefThrDmg = defThrDmg / defThrMod;
		surfThrDmg = thrDmg * (surfThrDmg / orgDefThrDmg);
		waterThrDmg = thrDmg * (waterThrDmg / orgDefThrDmg);
	}

	const float healthMod = sqrtf(health + maxShield * SHIELD_MOD);
	pwrDmg = thrDmg * pwrMod;
	power = pwrDmg * healthMod;

	defThrDmg = thrDmg * defThrMod;
	defThreat = defThrDmg * healthMod;
}

float CCircuitDef::GetRadius()
{
	if (radius < 0.f) {
		radius = def->GetRadius();  // Forces loading of the unit model
	}
	return radius;
}

float CCircuitDef::GetHeight()
{
	if (height < 0.f) {
		height    = def->GetHeight();  // Forces loading of the unit model
		topOffset = height / 2 - def->GetWaterline();
	}
	return height;
}

bool CCircuitDef::IsInWater(float elevation, float posY) {
	GetHeight();
	return (elevation < -height) && (posY < -topOffset);
}

bool CCircuitDef::IsPredictInWater(float elevation)
{
	return IsAbleToDive() ? IsInWater(elevation, elevation) : false;
}

AIFloat3 CCircuitDef::GetMidPosOffset(int facing) const
{
	switch (facing) {
		default:
		case UNIT_FACING_SOUTH:
			return AIFloat3(-midPosOffset.x, 0, -midPosOffset.z);
		case UNIT_FACING_EAST:
			return AIFloat3(-midPosOffset.z, 0, +midPosOffset.x);
		case UNIT_FACING_NORTH:
			return AIFloat3(+midPosOffset.x, 0, +midPosOffset.z);
		case UNIT_FACING_WEST:
			return AIFloat3(+midPosOffset.z, 0, -midPosOffset.x);
	}
}

} // namespace circuit
