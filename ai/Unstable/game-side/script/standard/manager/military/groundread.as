namespace Military {

// What the army layer and the commander read about ground and their groups.

// The margin our force needs over theirs to be sent at it.
const float ANSWER_PARITY = 1.2f;

// nearer our start than theirs
bool OnOurGround(const AIFloat3& in at)
{
	if (!Builder::gHomeSet)
		return false;
	const AIFloat3 foe = Front::FoeAnchor();
	return !OnMap(foe) || (at.distance2D(foe) >= at.distance2D(Builder::gHomePos));
}

// Our guns that reach `at`, units standing there left out.
float GunsAt(const AIFloat3& in at)
{
	return Market::CoverAt(at) - UnitCoverAt(at) * ai.GetTunable("apex_unit_cover", TUNE_UNIT_COVER);
}

const float HUNT_R = 600.f;   // the radius a group is read over

// A group's mobile armed GROUND metal (air and constructors out) and the
// speed of its slowest member.
float GroundArmyOf(int g, float& out slow)
{
	float m = 0.f;
	slow = 0.f;
	const int nU = aiEnemyMgr.GetEnemyGroupUnitCount(g);
	for (int k = 0; k < nU; ++k) {
		const int ud = aiEnemyMgr.GetEnemyGroupUnitDef(g, k);
		if ((ud <= 0) || (ud > Catalog::gDefCount) || !Catalog::gMobile[ud] || Catalog::gFlyer[ud]
			|| Catalog::gBuilder[ud] || (Catalog::gPower[ud] <= 1.f))
			continue;
		m += Catalog::gCostM[ud];
		if ((slow <= 0.f) || (Catalog::gSpeed[ud] < slow))
			slow = Catalog::gSpeed[ud];
	}
	return m;
}

}  // namespace Military
