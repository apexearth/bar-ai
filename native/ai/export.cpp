// The library's entry points, as SSkirmishAILibrary.h names them: init, release, handleEvent.
#include <exception>
#include <map>
#include <memory>

#include "ExternalAI/Interface/AISEvents.h"
#include "ExternalAI/Interface/SSkirmishAILibrary.h"
#include "ai.h"

namespace {
std::map<int, std::unique_ptr<bl::AI>> g_ais;
}

EXPORT(int) init(int skirmishAIId, const struct SSkirmishAICallback* callback) {
    try {
        g_ais[skirmishAIId] = std::make_unique<bl::AI>(skirmishAIId, callback);
        return 0;
    } catch (const std::exception& ex) {
        callback->Log_log(skirmishAIId, (std::string("[BARLearned] init failed: ") + ex.what()).c_str());
    } catch (...) {
    }
    return 1;
}

EXPORT(int) release(int skirmishAIId) {
    g_ais.erase(skirmishAIId);
    return 0;
}

EXPORT(int) handleEvent(int skirmishAIId, int topic, const void* data) {
    auto it = g_ais.find(skirmishAIId);
    if (it == g_ais.end()) {
        if (topic != EVENT_INIT) return 1;
        auto ev = static_cast<const SInitEvent*>(data);
        return init(skirmishAIId, ev->callback);
    }
    try {
        return it->second->handle(topic, data);
    } catch (...) {
        return 2;   // the engine logs a non-zero return; the AI keeps running
    }
}

// For another AI that has loaded this DLL (12-25): what a player would have this unit build next. It never gives an order and
// changes none; it works with army_only. Game thread only, like handleEvent.
// bl_advise: 1 asked (it is answered with the next look), 0 one is still waited for, -1 no such seat or no network.
EXPORT(int) bl_advise(int skirmishAIId, int unit) {
    auto it = g_ais.find(skirmishAIId);
    if (it == g_ais.end() || !it->second->brain() || unit < 0) return -1;
    return it->second->brain()->ask_advice(unit) ? 1 : 0;
}

// The last answer. Returns how many types were written (at most cap), likeliest first; 0: that unit was not ours or can build
// nothing; -1: no answer yet. defs, chances: arrays of cap. frame: when it was seen; unit: which was asked about.
// p_build: the share of builds among all orders it would be given. place: x, z, chance of the likeliest 512-elmo square for
// the first type (x -1: a lab). Any pointer but defs and chances may be null.
EXPORT(int) bl_advice(int skirmishAIId, int* unit, int* frame, float* p_build, int* defs, float* chances, int cap, float* place) {
    auto it = g_ais.find(skirmishAIId);
    if (it == g_ais.end() || !it->second->brain() || !defs || !chances) return -1;
    bl::Advice a;
    const int f = it->second->brain()->advice(a);
    if (f < 0) return -1;
    if (unit) *unit = (int)a.unit;
    if (frame) *frame = f;
    if (p_build) *p_build = a.p_build;
    if (place) place[0] = a.x, place[1] = a.z, place[2] = a.p_place;
    int n = 0;
    if (a.ok)
        for (; n < cap && n < (int)a.what.size(); n++) defs[n] = a.what[n].first, chances[n] = a.what[n].second;
    return n;
}

// Where a player would send this unit, for another AI's squad (12-26): asked by its leader. Same returns as bl_advise.
EXPORT(int) bl_advise_where(int skirmishAIId, int unit) {
    auto it = g_ais.find(skirmishAIId);
    if (it == g_ais.end() || !it->second->brain() || unit < 0) return -1;
    return it->second->brain()->ask_where(unit) ? 1 : 0;
}

// The newest answer for that unit: places (x, z, chance of a 512-elmo square), at most cap, likeliest first; returns how many, 0 if it was
// not ours in that look, -1 none yet. frame: when it was seen; p_go: the share of its orders that go to a place.
EXPORT(int) bl_where(int skirmishAIId, int unit, int* frame, float* p_go, float* places, int cap) {
    auto it = g_ais.find(skirmishAIId);
    if (it == g_ais.end() || !it->second->brain() || !places) return -1;
    bl::Advice a;
    const int f = it->second->brain()->where(unit, a);
    if (f < 0) return -1;
    if (frame) *frame = f;
    if (p_go) *p_go = a.p_go;
    int n = 0;
    if (a.ok)
        for (; n < cap && n < (int)a.places.size(); n++)
            for (int k = 0; k < 3; k++) places[3 * n + k] = a.places[n][k];
    return n;
}

// The pointer network's last answer for this seat (12-26, pointer.h). what: 0 go, 1 attack, 2 trouble, 3 his army; places: x, z, chance of a square, likeliest first,
// at most cap. nums (5, may be null): forward, trade, fight, hurt, his army. Returns how many places, -1 none yet. cell: a square's side.
EXPORT(int) bl_pointer(int skirmishAIId, int what, int* frame, float* cell, float* nums, float* places, int cap) {
    auto it = g_ais.find(skirmishAIId);
    if (it == g_ais.end() || !it->second->pointer() || !places || what < 0 || what > 3) return -1;
    bl::Pointer& p = *it->second->pointer();
    const int n = p.places((bl::Pointer::What)what, places, cap, frame);
    if (n < 0) return -1;
    const bl::Pointer::Answer a = p.answer();
    if (cell) *cell = a.cell;
    if (nums)
        for (int k = 0; k < bl::Pointer::NUMS; k++) nums[k] = a.nums[k];
    return n;
}
