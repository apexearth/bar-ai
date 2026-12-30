// Every economy reading the script prices on, through one seam so a test can
// pose a situation (tools/wanttest.py). Unset, each returns the engine's value.
namespace Eco {

bool gOn = false;
float gMInc = 0.f, gEInc = 0.f, gMCur = 0.f, gECur = 0.f;
float gMPull = 0.f, gEPull = 0.f, gMStor = 0.f, gEStor = 0.f;
float gConvCap = -1.f, gConvUse = -1.f;   // converter capacity and draw, E/s; -1 = the game's

void Pose(float mInc, float eInc, float mCur, float eCur,
		float mPull, float ePull, float mStor, float eStor)
{
	gOn = true;
	gMInc = mInc; gEInc = eInc; gMCur = mCur; gECur = eCur;
	gMPull = mPull; gEPull = ePull; gMStor = mStor; gEStor = eStor;
}

void PoseConverters(float cap, float use) { gConvCap = cap; gConvUse = use; }

void Clear() { gOn = false; gConvCap = -1.f; gConvUse = -1.f; }

// THE COMMANDER'S OWN MAKE COUNTS FROM THE FIRST SECOND, as an extractor's does when it stands: the running average starts
// at nothing and read 0.2 of his 3 metal/s, so with 1,000 banked the lab lost the first election to an extractor or a
// solar, and he walked up to 1,800 before it was begun (Comet, Glacial Gap, 12-30)
const int WARM = 600;   // frames
float ComMake(bool metal)
{
	const int d = Market::gPnComDef;
	return (d > 0) ? (metal ? Catalog::gMakeM[d] : Catalog::gMakeE[d]) : 0.f;
}

float MInc()
{
	if (gOn)
		return gMInc;
	const float inc = aiEconomyMgr.metal.income;
	if (ai.frame >= WARM)
		return inc;
	const float com = ComMake(true);
	return (inc > com) ? inc : com;
}

float EInc()
{
	if (gOn)
		return gEInc;
	const float inc = aiEconomyMgr.energy.income;
	if (ai.frame >= WARM)
		return inc;
	const float com = ComMake(false);
	return (inc > com) ? inc : com;
}
float MCur()  { return gOn ? gMCur  : aiEconomyMgr.metal.current; }
float ECur()  { return gOn ? gECur  : aiEconomyMgr.energy.current; }
float MPull() { return gOn ? gMPull : aiEconomyMgr.metal.pull; }
float EPull() { return gOn ? gEPull : aiEconomyMgr.energy.pull; }
float MStor() { return gOn ? gMStor : aiEconomyMgr.metal.storage; }
float EStor() { return gOn ? gEStor : aiEconomyMgr.energy.storage; }

}  // namespace Eco
