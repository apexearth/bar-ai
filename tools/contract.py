"""The behaviour contract: every behaviour he has called wrong, measured per seat in every game, ours against the
release seats playing the same games. His 11-14: "find a way to validate our games so that we don't allow ourselves to
create this sort of problem in the first place ... I keep seeing regressions."

    python tools/contract.py matches/pkg1-v0-*            # table + verdict, exit 1 on any FAIL
    python tools/contract.py matches/pkg1-v0-* --us estall --them v0.5.11

A check FAILS when our seats are worse than theirs over the batch (median per seat for times, totals per seat for
counts), by more than its noise margin. Nothing here is an invented threshold: the release in the same games is the
bar. Add a check = add one function to CHECKS; each names his words in its docstring.
"""
from __future__ import annotations

import argparse
import bisect
import collections
import glob
import json
import math
import random
import re
import statistics
import sys
from pathlib import Path

DEATH_LINE = re.compile(r"\[BARAI_DEATH\] frame=(\d+) team=(\d+) unit=(\w+) .*? atkteam=(-?\d+) atk=(\S+)")
KILLER = re.compile(r" mob=(\d) .*? atkx=(-?[\d.]+) atkz=(-?[\d.]+) .*? atkid=(\d+)")
LINE = re.compile(r"\[f=(-?\d+)\] Skirmish AI <ApexUnstable-([^>]+)>: (?:\[[\d.]+m t(\d+)\] )?apex: (.*)")
T_IN = re.compile(r"\bt=(\d+)\b")
ARMY_LINE = re.compile(r"\[BARAI_ARMY\] frame=(\d+) team=(\d+) n=\d+ part=\S+ (.*)")
POS_LINE = re.compile(r"\[BARAI_POS\] team=(\d+) ally=\d+ frame=(\d+) n=\d+ part=\S+ (.*)")
DEATH_POS = re.compile(r" x=(-?\d+) z=(-?\d+) .*? built=1 mob=(\d)")
DEATH_COST = re.compile(r" unit=(\S+) cost=([\d.]+) .*? uid=(\d+)")
DEATH_XZ = re.compile(r" x=(-?\d+) z=(-?\d+) ")
CON_UNIT = re.compile(r"^(arm|cor|leg)(ck|cv|ca|cs|ch|csa|ack|acv|aca|acsub|ch)$")
ESC_ON = re.compile(r"\w+ #(\d+) escorts \w+ #\d+")
ESC_OFF = re.compile(r"(?:escort-off \w+|rm-by guards) #(\d+)")


BOMBER_NAME = re.compile(r"(?:arm|cor)(?:thund|shad|pnix|hurc|liche|blade)$|legkam$|legphoenix$")


class Seat:
    def __init__(self, match: str, team: int, ai: str):
        self.match, self.team, self.ai = match, team, ai
        self.stats: list[dict] = []
        self.lines: dict[str, list[tuple[int, str]]] = collections.defaultdict(list)
        self.deaths: list[tuple[int, str, str]] = []   # (frame, unit, killer) from [BARAI_DEATH]
        self.bombed: list[tuple[int, float]] = []   # (frame, metal) enemy buildings this seat's bombers killed
        self.home_killed: list[tuple[int, float]] = []   # (frame, metal) buildings and constructors an enemy killed
        self.done_deaths: list[tuple[int, str]] = []   # (frame, unit), finished units only (built=1)
        self.frames_lost: list[tuple[int, str, float]] = []  # (frame, unit, cost), building frames gone unfinished, no attacker
        self.kills: list[tuple[int, str, str]] = []    # (frame, their unit, our killer)
        self.foe_deaths: set[tuple[int, str]] = set()  # (frame, unit) of ours an enemy killed (not our own reclaim)
        self.building_kills: list[tuple[int, int, float, float]] = []  # (frame, killer uid, killer x, z), our buildings
        self.building_lost: list[tuple[int, str, float, float]] = []  # (frame, building, killer x, z), enemy kills
        self.army_snaps: dict[int, list[tuple[int, float, float, int]]] = collections.defaultdict(list)  # frame -> (uid, x, z, fired)
        self.foe_bld_dead: list[tuple[int, float, float]] = []  # (frame, x, z) of enemy buildings that died
        self.army_def: dict[int, str] = {}              # army snapshot uid -> unit name
        self.bld_snaps: dict[int, list[tuple[str, float, float]]] = collections.defaultdict(list)  # frame -> buildings
        self.con_snaps: dict[int, list[str]] = collections.defaultdict(list)  # frame -> unarmed builders standing
        self.mob_deaths: list[tuple[int, float, float, float, int]] = []  # (frame, x, z, cost, uid), finished mobiles
        self.mob_killed: list[tuple[int, str, str, float]] = []  # (frame, unit, killer, cost), finished mobiles an enemy killed
        self.foes: list["Seat"] = []                    # the other side's seats in this game
        self.mates: list["Seat"] = []                   # our side's other seats in this game
        self.cost: dict[str, float] = {}                # unit name -> metal, from this game's death lines
        self.start: tuple[float, float] | None = None   # the commander's first army snapshot
        self.com_track: list[tuple[int, float, float]] = []  # (frame, x, z) of the first commander, every army snapshot
        self.com_uid = -1
        self.built: list[tuple[int, str, str]] = []      # (frame, unit, plant) from [BARAI_PROD]
        self.escort_iv: dict[int, list[list[int]]] = {}  # escort uid -> [paired frame, released frame]
        self.con_killed: list[tuple[int, str, float, float, float]] = []  # (frame, unit, x, z, cost), mobile builders an enemy killed


KEEP = ("budget army=", "com-idle t=", "front-line t=", "lane t=", "atk-arrive t=", "dgun held t=", "com-death t=", "exec t=", "pn-leave t=", "decide t=", "ring-trim ", "congift ", "air run scored", "air run end", "peeled ", "metal cur=", "request new ",
        "facqueue takes ", "facqueue lines=", "placed t=", "latency ", "con-letgo ",
        "unit-destroyed ", "bomb drop ", "defmeasured-stat ", "ecoseat-stat ", "atk-front ", "raid-refused ", "aathreat-stat ", "nnair-go gunships", "unstick-nudge ", "frontline perim",
        "unit-destroyed ", "bomb drop ", "defmeasured-stat ", "ecoseat-stat ", "stock-pick ", "aathreat-stat ", "nnair-go gunships", "unstick-nudge ", "frontline perim",
        "com-pos ", "armyest t=", "AA PANIC", "standout t=", "calib-build ", "airevery-stat ", "air ", "prodrank fac=",
        "lrpc-focus ", "armynet t=", "com-withdraw t=", "NUKE VOLLEY ", "bomb spread ", "def-refuse ", "plot-drop ",
        "volley window closed", "volley landed", "volley complete", "nukemath t=", "escort-diag ", "fightcensus ", "unbuildable t=",
        "stockarmy-stat ", "elect ", "pn-expect t=", "spots t=", "pn-real t=", "shield-cannon t=", "shield-lrpc t=")


CONS_LINE = re.compile(r"\[BARAI_CONS\] frame=(\d+) team=(\d+) n=\d+ part=\S+ (.*)")


def load(match: Path) -> list[Seat]:
    _MATCH_DIRS[match.name] = str(match)
    res = json.loads((match / "result.json").read_text())
    side_ai = {t["team"]: t.get("version") or t["spec"] for t in res.get("teams", [])}
    seats: dict[int, Seat] = {}
    for r in res.get("stats") or []:
        if r.get("reason") != "periodic":
            continue
        t = int(r["team"])
        if t not in seats:
            seats[t] = Seat(match.name, t, side_ai.get(int(r["ally"]), "?"))
        seats[t].stats.append(r)
    for s in seats.values():
        s.stats.sort(key=lambda r: r["frame"])
    ally_of = {int(r["team"]): int(r["ally"]) for r in res.get("stats") or [] if "ally" in r}
    cost_of: dict[str, float] = {}
    esc_raw: list[tuple[int, str, bool]] = []
    with open(match / "infolog.txt", errors="replace") as fh:
        for raw in fh:
            if raw.startswith("[") and "[BARAI_ARMY]" in raw:
                a = ARMY_LINE.search(raw)
                if a and int(a.group(2)) in seats:
                    snap = seats[int(a.group(2))].army_snaps[int(a.group(1))]
                    for it in a.group(3).replace(",", " ").split():
                        p = it.split(":")
                        if len(p) >= 6 and not p[1].endswith("com"):
                            snap.append((int(p[0]), float(p[2]), float(p[3]), int(p[5])))
                            seats[int(a.group(2))].army_def[int(p[0])] = p[1]
                        elif len(p) >= 6:
                            st = seats[int(a.group(2))]
                            if st.start is None:
                                st.start = (float(p[2]), float(p[3]))
                                st.com_uid = int(p[0])
                            if int(p[0]) == st.com_uid:
                                st.com_track.append((int(a.group(1)), float(p[2]), float(p[3])))
                continue
            if raw.startswith("[") and "[BARAI_PROD]" in raw:
                b = PROD_LINE.search(raw)
                if b and int(b.group(1)) in seats:
                    seats[int(b.group(1))].built.append((int(b.group(2)), b.group(3), b.group(4)))
                    if (pc := PROD_COST.search(raw)):
                        seats[int(b.group(1))].cost[b.group(3)] = float(pc.group(1))
                        cost_of.setdefault(b.group(3), float(pc.group(1)))
                continue
            if raw.startswith("[") and "[BARAI_CONS]" in raw:
                a = CONS_LINE.search(raw)
                if a and int(a.group(2)) in seats:
                    seats[int(a.group(2))].con_snaps[int(a.group(1))] += re.findall(r"\d+:([a-z]\w*):", a.group(3))
                continue
            if raw.startswith("[") and "[BARAI_POS]" in raw:
                a = POS_LINE.search(raw)
                if a and int(a.group(1)) in seats:
                    snap = seats[int(a.group(1))].bld_snaps[int(a.group(2))]
                    for it in a.group(3).replace(",", " ").split():
                        p = it.split(":")
                        if len(p) >= 3:
                            snap.append((p[0], float(p[1]), float(p[2])))
                continue
            if raw.startswith("[") and "[BARAI_DEATH]" in raw:
                d = DEATH_LINE.search(raw)
                bp = DEATH_POS.search(raw)
                if d and bp and bp.group(3) == "0":
                    for t_, s_ in seats.items():
                        if ally_of.get(t_, t_) != ally_of.get(int(d.group(2)), int(d.group(2))):
                            s_.foe_bld_dead.append((int(d.group(1)), float(bp.group(1)), float(bp.group(2))))
                c = DEATH_COST.search(raw)
                if c:
                    cost_of[c.group(1)] = float(c.group(2))
                if (d and bp and c and int(d.group(2)) in seats and int(d.group(4)) >= 0
                        and ally_of.get(int(d.group(4)), int(d.group(4))) != ally_of.get(int(d.group(2)), int(d.group(2)))
                        and (bp.group(3) == "0" or EARLY_CON.match(d.group(3)))):
                    seats[int(d.group(2))].home_killed.append((int(d.group(1)), float(c.group(2))))
                if (d and bp and c and bp.group(3) == "0" and int(d.group(4)) in seats and BOMBER_NAME.match(d.group(5))
                        and ally_of.get(int(d.group(4)), int(d.group(4))) != ally_of.get(int(d.group(2)), int(d.group(2)))):
                    seats[int(d.group(4))].bombed.append((int(d.group(1)), float(c.group(2))))
                if d and bp and c and bp.group(3) == "1" and int(d.group(2)) in seats:
                    seats[int(d.group(2))].mob_deaths.append(
                        (int(d.group(1)), float(bp.group(1)), float(bp.group(2)), float(c.group(2)), int(c.group(3))))
                if d and int(d.group(2)) in seats:
                    seats[int(d.group(2))].deaths.append((int(d.group(1)), d.group(3), d.group(5)))
                    if " built=1 " in raw:
                        seats[int(d.group(2))].done_deaths.append((int(d.group(1)), d.group(3)))
                    elif " built=0 mob=0 " in raw and int(d.group(4)) < 0:
                        seats[int(d.group(2))].frames_lost.append(
                            (int(d.group(1)), d.group(3), float(c.group(2)) if c else 0.0))
                    at = int(d.group(4))
                    if at >= 0 and ally_of.get(at, at) != ally_of.get(int(d.group(2))):
                        seats[int(d.group(2))].foe_deaths.add((int(d.group(1)), d.group(3)))
                        if c and CON_UNIT.match(d.group(3)) and (xz := DEATH_XZ.search(raw)):
                            seats[int(d.group(2))].con_killed.append(
                                (int(d.group(1)), d.group(3), float(xz.group(1)), float(xz.group(2)), float(c.group(2))))
                        if bp and c and bp.group(3) == "1":
                            seats[int(d.group(2))].mob_killed.append(
                                (int(d.group(1)), d.group(3), d.group(5), float(c.group(2))))
                        k = KILLER.search(raw)
                        if k and k.group(1) == "0":
                            seats[int(d.group(2))].building_kills.append(
                                (int(d.group(1)), int(k.group(4)), float(k.group(2)), float(k.group(3))))
                            seats[int(d.group(2))].building_lost.append(
                                (int(d.group(1)), d.group(3), float(k.group(2)), float(k.group(3))))
                if d and int(d.group(4)) in seats and int(d.group(4)) != int(d.group(2)):
                    seats[int(d.group(4))].kills.append((int(d.group(1)), d.group(3), d.group(5)))
                continue
            if "apex: " not in raw:
                continue
            m = LINE.search(raw)
            if not m:
                continue
            body = m.group(4)
            if (e := ESC_ON.match(body)) or (e := ESC_OFF.match(body)):
                esc_raw.append((int(m.group(1)), e.group(1), e.re is ESC_ON))
                continue
            key = next((k for k in KEEP if body.startswith(k)), None)
            if key is None:
                continue
            team = m.group(3)
            if team is None:
                tm = T_IN.search(body)
                team = tm.group(1) if tm else None
            if team is None or int(team) not in seats:
                continue
            seats[int(team)].lines[key].append((int(m.group(1)), body))
    apex_seats = [s_ for s_ in seats.values() if "lane-" in str(s_.ai) or "Apex" in str(s_.ai)]
    if len(apex_seats) == 1:
        for f, uid, on in esc_raw:
            iv = apex_seats[0].escort_iv.setdefault(int(uid), [])
            if on:
                iv.append([f, 10 ** 9])
            elif iv and iv[-1][1] == 10 ** 9:
                iv[-1][1] = f
    for s_ in seats.values():
        s_.cost = cost_of
        s_.foes = [o for o in seats.values() if ally_of.get(o.team, o.team) != ally_of.get(s_.team, s_.team)]
        s_.mates = [o for o in seats.values() if o is not s_ and ally_of.get(o.team, o.team) == ally_of.get(s_.team, s_.team)]
    return list(seats.values())


# --- the checks: each returns a number for one seat (lower is better) or None when it does not apply -------------

MOHO_DONE = re.compile(r"latency \w*(moho|uwmme)\w* done=")


def _moho_minutes(s: Seat, k: int):
    """Minutes from T2 to the k-th advanced extractor finished, from the frame of its `latency <moho> done=` line (the
    stats rows come every 2 minutes, coarser than the differences being judged). None before T2; the game's end when
    the k-th never finished."""
    tech = next((r["techFrame"] for r in s.stats if r.get("techFrame", -1) > 0), None)
    if tech is None:
        return None
    done = sorted(f for f, b in s.lines["latency "] if MOHO_DONE.search(b) and f >= tech)
    at = done[k - 1] if len(done) >= k else s.stats[-1]["frame"]
    return (at - tech) / 1800.0


def t2_to_first_moho(s: Seat):
    """His 11-14: income 1x to 4x within ~3 minutes of T2, not ~10. Minutes from T2 to the first advanced extractor."""
    return _moho_minutes(s, 1)


def t2_to_four_moho(s: Seat):
    """The same, to the fourth advanced extractor."""
    return _moho_minutes(s, 4)


PLANTJOB = re.compile(r"exec t=\d+ \w+ #(\d+) (plant|tech|assist):(\w+).*? at=(-?\d+),(-?\d+)")
DECIDE = re.compile(r"decide t=\d+ \w+ #(\d+) -> [\w/]+:([\w-]+)")
PLACED = re.compile(r"placed t=\d+ (\w+) at=(-?\d+),(-?\d+)")
SAME_SITE = 400.0


def _is_plant(d: str) -> bool:
    return "lab" in d or "vp" in d or "ap" in d


def lab_job_leaves(s: Seat):
    """His 11-14: a con on a T2 lab "stops, walks away, and then goes right back ... a pure waste of time". Times a
    builder on a factory's construction was re-decided onto something else before the factory stood, per builder put
    on one. The plant finishing (`placed`) ends every job on it; an assist on a plant already standing is its
    production, not its construction, and is not counted."""
    events = sorted(s.lines["exec t="] + s.lines["decide t="] + s.lines["placed t="],
                    key=lambda e: (e[0], not e[1].startswith("placed")))
    on = {}
    done = []      # (def, x, z, frame) of every plant finished
    left = []      # (def, x, z, frame) of every builder re-decided off a plant job
    jobs = 0

    def near(x, z, a, b):
        return (x - a) ** 2 + (z - b) ** 2 <= SAME_SITE ** 2

    for f, body in events:
        p = PLACED.match(body)
        if p:
            if _is_plant(p.group(1)):
                x, z = float(p.group(2)), float(p.group(3))
                done.append((p.group(1), x, z, f))
                for uid in [u for u, (dd, a, b) in on.items() if dd == p.group(1) and near(x, z, a, b)]:
                    del on[uid]
            continue
        m = PLANTJOB.match(body)
        if m and _is_plant(m.group(3)):
            t = re.search(r"task=(-?\d+),(-?\d+)", body)
            x, z = (float(t.group(1)), float(t.group(2))) if t else (float(m.group(4)), float(m.group(5)))
            if any(dd == m.group(3) and near(x, z, a, b) for dd, a, b, _f in done):
                on.pop(m.group(1), None)
                continue
            if m.group(1) not in on:
                jobs += 1
            on[m.group(1)] = (m.group(3), x, z)
            continue
        d = DECIDE.match(body)
        if d and d.group(1) in on and on[d.group(1)][0] not in d.group(2):
            dd, a, b = on.pop(d.group(1))
            left.append((dd, a, b, f))
    # the plant finished within two seconds of the re-decide: the job was done, not left
    leaves = sum(1 for dd, a, b, f in left
                 if not any(pd == dd and near(a, b, x, z) and f <= pf <= f + 60 for pd, x, z, pf in done))
    return (leaves / jobs) if jobs else None


def near_done_stripped(s: Seat):
    """His 11-14: "something 95% done and then taking a long time to finally 100% complete". Crews cut to one hand on a
    frame already >= 90% done. Per 10k metal built (his 11-16: a raw count failed a seat for out-building the release);
    a seat that built under 10k has too few frames to read."""
    built = s.stats[-1].get("mBuiltReal", 0) if s.stats else 0
    if built < 10000:
        return None
    n = 0
    for _f, body in s.lines["ring-trim "]:
        m = re.search(r"done=([\d.]+)", body)
        if m and float(m.group(1)) >= 0.9:
            n += 1
    return n * 10000.0 / built


def t2_cons_given_early(s: Seat):
    """His 11-14: the first T2 con "walks to some other allies base and then was given away"; our extractors first.
    Advanced cons given away before this seat had four advanced extractors."""
    four = next((r["frame"] for r in s.stats if r.get("t2Mex", 0) >= 4), 10 ** 9)
    return sum(1 for f, _b in s.lines["congift "] if f < four)


TICKS = ("armflea", "armfav", "corfav", "legscout")


def expansion_denied_by_10(s: Seat):
    """His 12-14: the fastest raiders are hard to catch, so they block the enemy's expansion unless its constructors
    are escorted. Enemy extractors and constructors this seat killed before minute 10, in metal."""
    return float(sum(_unit_metal(u) for f, u, k in s.kills
                     if f < 10 * 1800 and ("mex" in u or "moho" in u or u.endswith(("ck", "cv", "ca", "cs")))))


def mex_lost_to_ticks(s: Seat):
    """His 11-16, watching v0.5.14 vs WRDistilled on Carrot Mountains: we lose extractors to Ticks that one turret
    would stop; one turret can guard up to four extractors and pays for itself in about a minute. Extractors of this
    seat killed by a Tick or a scout car before minute 10."""
    return float(sum(1 for f, u, k in s.deaths if (k in TICKS) and ("mex" in u or "moho" in u) and f < 10 * 1800))


def unbuildable_offers(s: Seat):
    """His 12-19: we may only consider buildings we can actually build. The planner had offered Armada's light tower
    to Cortex and Legion seats for every extractor guard and front-line gun, so none ever stood. Offers this seat's
    planner made for a building none of its hands can ever build (the running count on its last unbuildable line)."""
    n = 0
    for _f, body in s.lines["unbuildable t="]:
        for tok in body.split():
            if tok.startswith("n=") and tok[2:].isdigit():
                n = max(n, int(tok[2:]))
    return float(n)


def mex_unguarded_share(s: Seat):
    """His 12-12, watching a base-planner replay against an older release: our extractors kept falling to raids because
    almost none had a turret beside them, while the release's mostly did. Share of this seat's extractor snapshots,
    minutes 4-20, with no building of ours whose ground weapon reaches it."""
    tot = bare = 0
    for f in sorted(s.bld_snaps):
        if not (4 * 1800 <= f <= 20 * 1800):
            continue
        snap = s.bld_snaps[f]
        guns = [(x, z, _air(n)[1]) for n, x, z in snap if _air(n)[1] > 0]
        for n, x, z in snap:
            if "mex" in n or "moho" in n:
                tot += 1
                if not any((gx - x) ** 2 + (gz - z) ** 2 <= r * r for gx, gz, r in guns):
                    bare += 1
    return bare / tot if tot else None


OUTLYING_R = 1500.0


def outlying_mex_unguarded_share(s: Seat):
    """His 12-14: the constructors that go out to build extractors away from the base should build turrets out there,
    covering as many extractors as they can. Share of this seat's extractor snapshots, minutes 4-20, standing more than
    OUTLYING_R from its start, with no building of ours whose ground weapon reaches it."""
    if s.start is None:
        return None
    sx, sz = s.start
    tot = bare = 0
    for f in sorted(s.bld_snaps):
        if not (4 * 1800 <= f <= 20 * 1800):
            continue
        snap = s.bld_snaps[f]
        guns = [(x, z, _air(n)[1]) for n, x, z in snap if _air(n)[1] > 0]
        for n, x, z in snap:
            if ("mex" in n or "moho" in n) and (x - sx) ** 2 + (z - sz) ** 2 > OUTLYING_R ** 2:
                tot += 1
                if not any((gx - x) ** 2 + (gz - z) ** 2 <= r * r for gx, gz, r in guns):
                    bare += 1
    return bare / tot if tot else None


def metal_spilled_share(s: Seat):
    """His 12-14: we cannot spend our metal fast enough; energy lags, and the jump to the advanced tier needs far more
    energy than we plan for. Share of the metal this seat produced by minute 25 that spilled from a full bank."""
    rows = [r for r in s.stats if r.get("frame", 0) <= 25 * 1800 and r.get("metalProduced")]
    if not rows or rows[-1]["metalProduced"] < 1000:
        return None
    return rows[-1].get("metalExcess", 0.0) / rows[-1]["metalProduced"]


ADV_PLANT = re.compile(r"^(arm|cor|leg)(alab|avp|aap|asy|amsub)$")
LAT_START = re.compile(r"^latency (\S+) start=")
LAT_DONE = re.compile(r"^latency (\S+) done=")


def adv_plants_framed_together(s: Seat):
    """His 12-14: an advanced plant is one investment at a time; framing a second while the first is unfinished splits
    the energy and both come late. 1 if a second advanced plant was framed before the first one finished, else 0."""
    open_ = 0
    first = None
    for f, b in sorted(s.lines["latency "]):
        if (m := LAT_START.match(b)) and ADV_PLANT.match(m.group(1)):
            if open_ > 0:
                return 1.0
            open_ += 1
            first = first or f
        elif (m := LAT_DONE.match(b)) and ADV_PLANT.match(m.group(1)):
            open_ = max(0, open_ - 1)
    return 0.0 if first is not None else None


ADV_PLANT_ONLY = re.compile(r"^(arm|cor|leg)(alab|avp|aap|asy|amsub)$")
BASIC_PLANT = re.compile(r"^(arm|cor|leg)(lab|vp|ap|sy)$")


def mohos_before_second_adv_plant_neg(s: Seat):
    """On a map short of metal the first advanced constructor's work is upgrading the extractors, with hands helping;
    a second advanced plant framed while they stand unupgraded comes before the cheap growth, and its units could have
    come from a basic plant. Upgraded extractors finished when the second advanced plant is framed, negated (more is
    better); None without a second."""
    n_adv, mohos = 0, 0
    for f, b in sorted(s.lines["latency "]):
        if MOHO_DONE.search(b):
            mohos += 1
        elif (m := LAT_START.match(b)) and ADV_PLANT_ONLY.match(m.group(1)):
            n_adv += 1
            if n_adv == 2:
                return -float(mohos)
    return None


FUSION_ONLY = re.compile(r"^(arm|cor|leg)(fus|ckfus|dfus|uwfus|afus)$")


def eco_before_second_adv_plant_neg(s: Seat):
    """A second advanced plant is built while the economy it needs is not: its metal belongs in upgrading the
    extractors and in fusion generators first, and against a strong opponent the game turns there. Extractor upgrades
    plus fusions finished when the second advanced plant is framed, negated (more is better); None without a second."""
    n_adv, done = 0, 0
    for f, b in sorted(s.lines["latency "]):
        if MOHO_DONE.search(b):
            done += 1
        elif (m := LAT_DONE.match(b)) and FUSION_ONLY.match(m.group(1)):
            done += 1
        elif (m := LAT_START.match(b)) and ADV_PLANT_ONLY.match(m.group(1)):
            n_adv += 1
            if n_adv == 2:
                return -float(done)
    return None


UPGRADE_ONLY = re.compile(r"^\w*(moho|uwmme)\w*$")


def upgrades_started_beside_open(s: Seat):
    """Extractor upgrades are run several at once while metal is what limits them: each one started tears down a working
    extractor and waits for the same income, where the hands on one would finish it sooner and pay for the next; and a
    started upgrade is left for another. Upgrades started by minute 25 while another upgrade frame stood unfinished."""
    open_, n = {}, 0
    for f, b in sorted(s.lines["latency "]):
        if f > 25 * 1800:
            break
        if (m := LAT_START.match(b)) and UPGRADE_ONLY.match(m.group(1)):
            if open_:
                n += 1
            open_[b.split(" at=")[-1]] = f
        elif (m := LAT_DONE.match(b)) and UPGRADE_ONLY.match(m.group(1)):
            open_.pop(b.split(" at=")[-1], None)
    return float(n)


NANO_ONLY = re.compile(r"^\w*nano\w*$")


def nanos_started_beside_open(s: Seat):
    """Nano turrets are framed many at once instead of a few finished at a time: each open frame waits on the same metal
    and hands, so none adds build power until all are nearly done. Nano turrets started while two or more other nano
    frames stood unfinished, whole game."""
    open_, n = {}, 0
    for f, b in sorted(s.lines["latency "]):
        if (m := LAT_START.match(b)) and NANO_ONLY.match(m.group(1)):
            if len(open_) >= 2:
                n += 1
            open_[b.split(" at=")[-1]] = f
        elif (m := LAT_DONE.match(b)) and NANO_ONLY.match(m.group(1)):
            open_.pop(b.split(" at=")[-1], None)
    return float(n)


def adv_plant_frame_minutes(s: Seat):
    """An advanced plant is built slowly for many minutes on an income that cannot feed it, its metal sunk and earning
    nothing, instead of the metal being saved and put in fast when the time is right (and the frame is often dropped).
    Minutes our advanced plant frames stood unfinished by minute 25, dropped frames included."""
    open_, last, tot = {}, 0, 0.0
    for f, b in sorted(s.lines["latency "]):
        if f > 25 * 1800:
            break
        tot += (f - last) * len(open_)
        last = f
        if (m := LAT_START.match(b)) and ADV_PLANT_ONLY.match(m.group(1)):
            open_[(m.group(1), b.split(" at=")[-1])] = f
        elif (m := LAT_DONE.match(b)) and ADV_PLANT_ONLY.match(m.group(1)):
            k = (m.group(1), b.split(" at=")[-1])
            open_.pop(k, None)
    tot += max(0, 25 * 1800 - last) * len(open_)
    return tot / 1800.0


def basic_plants_by_6(s: Seat):
    """A second basic plant of another kind by minute 6 while there is no metal to spare: the army is split between bots
    and vehicles for nothing. Basic plants framed by minute 6."""
    return float(sum(1 for f, b in s.lines["latency "] if f <= 6 * 1800 and (m := LAT_START.match(b))
                     and BASIC_PLANT.match(m.group(1))))


HOVER_PLANT = re.compile(r"^(arm|cor|leg)f?hp$")


def first_plant_is_hover(s: Seat):
    """The seat's first plant is a hover platform: its constructors build nothing a bot or vehicle constructor does
    not, cost more and lathe slower, and the floating one sends the commander into the water for it. 1 when the first
    plant framed is a hover platform, 0 otherwise, None when the seat framed no plant."""
    first = None
    for f, b in s.lines["latency "]:
        if (m := LAT_START.match(b)) and (BASIC_PLANT.match(m.group(1)) or HOVER_PLANT.match(m.group(1))):
            if first is None or f < first[0]:
                first = (f, m.group(1))
    if first is None:
        return None
    return 1.0 if HOVER_PLANT.match(first[1]) else 0.0


def first_plant_standing_minute(s: Seat):
    """A seat with no plant makes no constructors and no army, so every second before the first plant stands is lost
    by the whole seat; the commander should place it at the start before walking anywhere. Minute the seat's first
    basic plant or hover platform was finished; 5 when none stood, None when the log carries no build timings."""
    if not s.lines["latency "]:
        return None
    done = [f for f, b in s.lines["latency "] if (m := LAT_DONE.match(b))
            and (BASIC_PLANT.match(m.group(1)) or HOVER_PLANT.match(m.group(1)))]
    return min(done) / 1800.0 if done else 5.0


FRONT_STAND = re.compile(r"stand=(-?\d+),(-?\d+)")


def front_line_in_own_base(s: Seat):
    """The army waits, and falls back, on the front line, so that line belongs near the middle of the map between where
    the two sides really started. Share of samples from minute 3 on where the seat's post stands in the quarter of the
    way nearest our own starts; 1 when a seat that priced its plants never had a front line, None without either."""
    ours = [x.start for x in [s, *s.mates] if x.start]
    theirs = [x.start for x in s.foes if x.start]
    if not ours or not theirs:
        return None
    pts = [tuple(map(float, m.groups())) for f, b in s.lines["front-line t="] if f >= 5400 and (m := FRONT_STAND.search(b))]
    if not pts:
        return 1.0 if s.lines["prodrank fac="] else None
    ox, oz = (sum(p[i] for p in ours) / len(ours) for i in (0, 1))
    fx, fz = (sum(p[i] for p in theirs) / len(theirs) for i in (0, 1))
    dx, dz = fx - ox, fz - oz
    way = max(dx * dx + dz * dz, 1.0)
    return sum(((x - ox) * dx + (z - oz) * dz) / way < 0.25 for x, z in pts) / len(pts)


ARRIVE = re.compile(r" n=(\d+) .*near=([\d.]+) .*with=(\d+)")


def attacks_arriving_apart(s: Seat):
    """An attack forms up and arrives together; units that reach the enemy one after another are killed one by one.
    Share of first contacts where a unit came alone, or under 0.7 of the squad's metal was up with its leader."""
    hits = [m for _f, b in s.lines["atk-arrive t="] if (m := ARRIVE.search(b))]
    if not hits:
        return None
    return sum((int(m[1]) == 1 and int(m[3]) == 0) or float(m[2]) < 0.7 for m in hits) / len(hits)


def no_aa_when_air_came(s: Seat):
    """His 12-14: anti-air should stand at the base's edge before enemy air shows up, not after the first bombing run.
    1 if no building of ours could shoot aircraft at the first snapshot after the enemy's first armed aircraft left its
    plant, 0 if one could; None when the enemy built no armed aircraft."""
    first = min((f for o in s.foes for f, u, _p in o.built if _air(u)[0] and _air(u)[1] > 0), default=None)
    if first is None:
        return None
    later = sorted(f for f in s.bld_snaps if f >= first)
    if not later:
        return None
    return 0.0 if any(_air(n)[2] > 0 for n, _x, _z in s.bld_snaps[later[0]]) else 1.0


NUKEMATH = re.compile(r"antis=(\d+) .*volleyMax=(\d+)")


def antis_short_of_volley(s: Seat):
    """His 12-14: they launched volleys of about seven nukes and we stood one anti-nuke; the anti count follows the
    missiles they fire at once. 1 if their biggest volley seen ever outgrew what our standing antis over the base stop
    at once (TUNE_ANTI_AT_ONCE, six each) for a minute or more, else 0; None when no nuke came."""
    rows = [(f, int(m.group(1)), int(m.group(2))) for f, b in s.lines["nukemath t="] if (m := NUKEMATH.search(b))]
    rows = [r for r in rows if r[2] > 0]
    if not rows:
        return None
    short = [f for f, a, v in rows if a * 6 < v]
    return 1.0 if short and short[-1] - short[0] >= 1800 else 0.0


def home_guns_at_5(s: Seat):
    """His 12-14: early on, metal goes to extractors; towers inside the home base before anything threatens it slow the
    opening. Ground guns standing within OUTLYING_R of the start at minute 5."""
    if s.start is None or not s.bld_snaps:
        return None
    sx, sz = s.start
    f = min(s.bld_snaps, key=lambda k: abs(k - 5 * 1800))
    return float(sum(1 for n, x, z in s.bld_snaps[f]
                     if _air(n)[1] > 0 and not _air(n)[0] and (x - sx) ** 2 + (z - sz) ** 2 <= OUTLYING_R ** 2))


def home_gun_metal_at_5(s: Seat):
    """His 12-14: the base builds the heavier T1 turret right away; the light one would save the early economy. Metal in
    ground guns standing within OUTLYING_R of the start at minute 5."""
    if s.start is None or not s.bld_snaps:
        return None
    sx, sz = s.start
    f = min(s.bld_snaps, key=lambda k: abs(k - 5 * 1800))
    return float(sum(_unit_metal(n) for n, x, z in s.bld_snaps[f]
                     if _air(n)[1] > 0 and not _air(n)[0] and (x - sx) ** 2 + (z - sz) ** 2 <= OUTLYING_R ** 2))


MEX_DROP = re.compile(r"^latency \w*mex\w* dropped=")


LETGO_TOTAL = re.compile(r"^con-letgo \w+ #\d+ site=-?\d+,-?\d+ total=(\d+)")


def walkers_called_back_by_15(s: Seat):
    """Constructors sent out to build are pulled off their job before they reach it, and the far extractors are never
    taken. Walkers let go on the way to a site by minute 15 (the let-go log is sampled; its running total is read)."""
    tot = [int(m.group(1)) for f, b in s.lines["con-letgo "] if f <= 15 * 1800 for m in [LETGO_TOTAL.search(b)] if m]
    return float(max(tot)) if tot else 0.0


def mex_trips_dropped_by_5(s: Seat):
    """His 12-14 watch of the opening: extractor trips are cancelled half-way. Extractor jobs ended with no frame
    raised by minute 5."""
    return sum(1 for f, b in s.lines["latency "] if f <= 5 * 1800 and MEX_DROP.search(b))


RAD_DONE = re.compile(r"^latency (?:arm|cor|leg)a?rad\w* done=")
RAD_DEAD = re.compile(r"^unit-destroyed (?:arm|cor|leg)a?rad\w* ")


def guards_before_contact(s: Seat):
    """His 12-14 watch: the opening goes lab, solar, then a radar and light towers long before any enemy could have
    walked to us. Radars and ground guns finished before minute 2."""
    n = sum(1 for f, b in s.lines["latency "] if f < 2 * 1800 and RAD_DONE.search(b))
    if s.bld_snaps:
        f2 = min(s.bld_snaps, key=lambda k: abs(k - 2 * 1800))
        n += sum(1 for name, _x, _z in s.bld_snaps[f2] if _air(name)[1] > 0 and not _air(name)[0])
    return float(n)


def no_radar_share(s: Seat):
    """His 12-14 watch: 18 minutes in we stood no radar, so we could not see where an attack on the base would come
    from. Share of minutes 3-25 with no radar of ours standing."""
    ev = [(f, 1) for f, b in s.lines["latency "] if RAD_DONE.search(b)]
    ev += [(f, -1) for f, b in s.lines["unit-destroyed "] if RAD_DEAD.search(b)]
    ev.sort()
    if not s.lines["latency "]:
        return None
    end = min(25 * 1800, max(f for f, _ in s.lines["latency "]))
    if end <= 3 * 1800:
        return None
    n, off, i, k = 0, 0, 0, 0
    for fr in range(3 * 1800, end, 1800):
        while i < len(ev) and ev[i][0] <= fr:
            n += ev[i][1]
            i += 1
        off += n <= 0
        k += 1
    return off / max(1, k)


LAB_RECLAIM = re.compile(r"^exec t=\d+ \w+ #\d+ reclaim:(?:arm|cor|leg)(?:lab|vp|alab|avp|hp|ap|aap|sy|asy|fhp|amsub)\b")


def plant_reclaims(s: Seat):
    """His 12-14 watch: our only T1 lab was reclaimed and no T1 army came again. Plants of ours sent for reclaim."""
    return sum(1 for f, b in s.lines["exec t="] if LAB_RECLAIM.search(b))


RECLAIM_DEF = re.compile(r"^exec t=\d+ \w+ #\d+ reclaim:(\w+)")


def reclaimed_then_rebuilt(s: Seat):
    """His 12-27 economy watch: a basic solar is reclaimed and the same building is started again a moment later.
    Buildings of ours sent for reclaim whose type we start again within five minutes."""
    starts = collections.defaultdict(list)
    for f, b in s.lines["latency "]:
        if (m := LAT_START.match(b)):
            starts[m.group(1)].append(f)
    for v in starts.values():
        v.sort()
    n = 0
    for f, b in s.lines["exec t="]:
        m = RECLAIM_DEF.match(b)
        if not m or CON_UNIT.match(m.group(1)):
            continue
        v = starts.get(m.group(1))
        if v:
            i = bisect.bisect_left(v, f)
            if i < len(v) and v[i] - f <= 5 * 1800:
                n += 1
    return float(n)


def _snap_near(snaps, minute):
    if not snaps:
        return None
    f = min(snaps, key=lambda k: abs(k - minute * 1800))
    return f if abs(f - minute * 1800) <= 2 * 1800 else None


def basic_ground_cons_beside_adv_air_at_20(s: Seat):
    """His 12-27 economy watch: with enough advanced air constructors we still hold 90+ basic ground constructors,
    standing in the way of what we build. Basic ground constructors standing at minute 20 in a seat that has five or
    more advanced air constructors."""
    f = _snap_near(s.con_snaps, 20)
    if f is None:
        return None
    names = s.con_snaps[f]
    if sum(1 for n in names if re.match(r"^(arm|cor|leg)aca$", n)) < 5:
        return None
    return float(sum(1 for n in names if re.match(r"^(arm|cor|leg)(ck|cv)$", n)))


def basic_solars_added_beside_fusion(s: Seat):
    """His 12-27 economy watch: far too many basic solars, built on while better generators stand. Basic solars started
    after our first fusion finished."""
    done = sorted(f for f, b in s.lines["latency "] if (m := LAT_DONE.match(b)) and "fus" in m.group(1))
    if not done:
        return None
    return float(sum(1 for f, b in s.lines["latency "]
                     if f > done[0] and (m := LAT_START.match(b)) and re.match(r"^(arm|cor|leg)solar$", m.group(1))))


def nanos_short_while_metal_banked(s: Seat):
    """His 12-27 economy watch: not nearly enough nano turrets while the metal bank sits full. Share of the metal made
    by minute 20 that overflowed the bank."""
    rows = [r for r in s.stats if r["frame"] <= 20 * 1800 and r.get("metalProduced", 0.0) > 0.0]
    if not rows:
        return None
    return rows[-1].get("metalExcess", 0.0) / rows[-1]["metalProduced"]


PN_REAL = re.compile(r"pn-real t=\d+ p=\d+ u=\d+ (\w+)")


def hands_sent_to_work_already_done(s: Seat):
    """His 12-27 economy watch: constructors fly across the map to help a build that is finished before they get
    there. Share of the hands the plan sent whose project ended before they reached it."""
    how = [m.group(1) for _, b in s.lines["pn-real t="] if (m := PN_REAL.search(b))]
    n = sum(1 for h in how if h in ("arrived", "ended"))
    return (sum(1 for h in how if h == "ended") / n) if n >= 20 else None


def adv_ground_and_air_lab_together(s: Seat):
    """His 12-27 economy watch: an advanced ground lab and an advanced air plant started at the same time, with no
    need for both. 1 when the seat's first two advanced plants of different kinds start within two minutes."""
    raw = _raw(s)
    if raw is None:
        return None
    first = {}
    for team, f, name, _x, _z in raw[0]:
        if team == s.team and re.match(r"^(arm|cor|leg)(alab|avp|aap)$", name) and name not in first:
            first[name] = f
    t = sorted(first.values())
    return None if len(t) < 2 else (1.0 if t[1] - t[0] <= 2 * 1800 else 0.0)


ESC_DIAG = re.compile(r"escort-diag t=\d+ workers=\d+ short=(\d+) paired=(\d+)")


def escorted_share(s: Seat):
    """His 12-14: one or two Pawns keep a constructor alive; we paired none all game. Share of constructors owed an
    escort that hold one, over the seat's escort samples."""
    v = [min(1.0, int(m.group(2)) / int(m.group(1))) for _, b in s.lines["escort-diag "]
         if (m := ESC_DIAG.search(b)) and int(m.group(1)) > 0]
    return (sum(v) / len(v)) if v else None


def con_metal_lost_their_half_by_20(s: Seat):
    """Constructors walk toward the enemy for extractors before our army has cleared the road, and many die on the way.
    Metal of our constructors the enemy killed nearer an enemy start than ours, by minute 20."""
    if s.start is None or not s.foes:
        return None
    foe = [o.start for o in s.foes if o.start is not None]
    if not foe:
        return None
    lost = 0.0
    for f, _u, x, z, cost in s.con_killed:
        if f > 20 * 1800:
            continue
        do = ((x - s.start[0]) ** 2 + (z - s.start[1]) ** 2) ** 0.5
        dt = min(((x - fx) ** 2 + (z - fz) ** 2) ** 0.5 for fx, fz in foe)
        if dt < do:
            lost += cost
    return lost


WALKER = re.compile(r"^(arm|cor|leg)(ck|cv|ca|ch|ack|acv|aca|necro|rectr|rezbot)$")


def _walkers_lost_share(s: Seat, pat, until=20 * 1800):
    made = sum(1 for f, u, _fac in s.built if f <= until and pat.match(u))
    if made < 4:
        return None
    return sum(1 for f, u, _k in s.deaths if f <= until and pat.match(u)) / made


def walkers_lost_share_by_20(s: Seat):
    """12-27, his online games: constructors and resurrection bots are sent out one after another and die to the
    enemy, who is fed their metal. Constructors and resurrection bots this seat lost by minute 20 over those its
    plants produced by then; None under four produced."""
    return _walkers_lost_share(s, WALKER)


def rez_bots_lost_share_by_20(s: Seat):
    """Same games: the resurrection bots alone, lost by minute 20 over produced."""
    return _walkers_lost_share(s, REZ_WALKER)


REZ_WALKER = re.compile(r"^(cornecro|armrectr|legrezbot)$")


def rez_bots_lost_share(s: Seat):
    """Resurrection bots walk into the enemy's guns one after another for the whole game. Those the seat lost over
    those its plants produced, whole game; None under four produced."""
    return _walkers_lost_share(s, REZ_WALKER, 10 ** 9)


def rez_bot_share_of_plant_metal_by_20(s: Seat):
    """Same games: how much of what the plants make is resurrection bots. Their metal over all plant output by
    minute 20; None when the plants made nothing."""
    tot = sum(s.cost.get(u, 0.0) for f, u, _fac in s.built if f <= 20 * 1800)
    if tot <= 0:
        return None
    return sum(s.cost.get(u, 0.0) for f, u, _fac in s.built if f <= 20 * 1800 and REZ_WALKER.match(u)) / tot


EARLY_CON = re.compile(r"^(arm|cor|leg)(ck|cv|ca|ch|cs|ack|acv|aca)$")


def con_share_of_plant_metal_by_10(s: Seat):
    """The early game goes to constructors and the army is small when the first fights come. Constructor metal over
    all metal the seat's plants turned out by minute 10; None when the plants made nothing."""
    tot = sum(s.cost.get(u, 0.0) for f, u, _fac in s.built if f <= 10 * 1800)
    if tot <= 0:
        return None
    return sum(s.cost.get(u, 0.0) for f, u, _fac in s.built if f <= 10 * 1800 and EARLY_CON.match(u)) / tot


BUDGET_ROWS = re.compile(r"(army|def|aa)=([-\d.]+)/([-\d.]+)")
BUDGET_RAW = re.compile(r" raw=([-\d.]+)/([-\d.]+)/([-\d.]+)/([-\d.]+)/([-\d.]+)")
COM_IDLE = re.compile(r"min=(\d+) idleS=([\d.]+)")


def military_spend_short_of_target(s: Seat):
    """The economy is bought while the army, guns and anti-air are owed. Mean over the minutes from 4 on of the share
    of spending the military rows aim at less the share they got, counting only minutes short of it. None before
    five such readings."""
    gap = []
    for f, body in s.lines["budget army="]:
        rows = BUDGET_ROWS.findall(body)
        if f < 4 * 1800 or len(rows) < 3 or not BUDGET_RAW.search(body):
            continue
        d = sum(float(w) for _n, _h, w in rows[:3]) - sum(float(h) for _n, h, _w in rows[:3])
        gap.append(max(d, 0.0))
    return sum(gap) / len(gap) if len(gap) >= 5 else None


def commander_idle_seconds_by_4(s: Seat):
    """The commander stands with no job while there is work. Seconds a minute over the first four minutes."""
    v = [float(m.group(2)) for _f, b in s.lines["com-idle t="] if (m := COM_IDLE.search(b)) and int(m.group(1)) <= 4]
    return sum(v) / len(v) if len(v) >= 3 else None


def cons_short_of_foe_at_5(s: Seat):
    """The first lab stands with metal in the bank and makes army while few constructors are out, so the extractors go
    to the other side. Constructors the opposing seats' plants made by minute 5, on average, beyond this seat's; None
    when this seat's plants made nothing by then."""
    def made(o: Seat) -> int:
        return sum(1 for f, u, _fac in o.built if f <= 5 * 1800 and EARLY_CON.match(u))

    def live(o: Seat) -> bool:
        return any(f <= 5 * 1800 for f, _u, _fac in o.built)
    theirs = [made(o) for o in s.foes if live(o)]
    if not live(s) or not theirs:
        return None
    return max(0.0, sum(theirs) / len(theirs) - made(s))


def home_killed_by_8(s: Seat):
    """The first raiders walk through our half while the towers stand at the front and the army at home. Metal of
    buildings and constructors enemy units killed before minute 8."""
    if not s.built:
        return None
    return sum(m for f, m in s.home_killed if f <= 8 * 1800)


def bombed_short_of_foe_by_26(s: Seat):
    """Bombers are bought in numbers that destroy bases, not one or two at a time. Metal of enemy buildings the best
    opposing seat's bombers killed by minute 26 beyond what this seat's killed."""
    if not s.built or not s.foes:
        return None

    def killed(seat: Seat):
        return sum(m for f, m in seat.bombed if f <= 26 * 1800)
    return max(0.0, max(killed(o) for o in s.foes) - killed(s))


def mex_short_of_foe_at_5(s: Seat):
    """His 12-14: too slow to the extractors at the start. Extractors the opponent stands at minute 5 beyond ours."""
    if not s.bld_snaps or not s.foes:
        return None

    def mex_at(seat: Seat):
        if not seat.bld_snaps:
            return None
        f = min(seat.bld_snaps, key=lambda k: abs(k - 5 * 1800))
        return sum(1 for n, _x, _z in seat.bld_snaps[f] if "mex" in n or "moho" in n)
    ours = mex_at(s)
    theirs = [m for o in s.foes if (m := mex_at(o)) is not None]
    if ours is None or not theirs:
        return None
    return float(max(0, max(theirs) - ours))


def fus_short_of_foe_at_20(s: Seat):
    """His 12-14: the opponent stands several fusions and we one; we are not trying to make more. Fusion reactors
    (any tier) the opponent stands at minute 20 beyond ours."""
    if not s.bld_snaps or not s.foes:
        return None

    def fus_at(seat: Seat):
        if not seat.bld_snaps:
            return None
        f = min(seat.bld_snaps, key=lambda k: abs(k - 20 * 1800))
        if abs(f - 20 * 1800) > 2 * 1800:
            return None
        return sum(1 for n, _x, _z in seat.bld_snaps[f] if "fus" in n)
    ours = fus_at(s)
    theirs = [m for o in s.foes if (m := fus_at(o)) is not None]
    if ours is None or not theirs:
        return None
    return float(max(0, max(theirs) - ours))


FUS_DONE = re.compile(r"^latency \w*fus\w* done=(\d+)")


def fus_build_seconds(s: Seat):
    """His 12-14: the basic constructors raise solars beside a fusion instead of helping it. Mean seconds a fusion
    reactor (any tier) took from its start to standing, through minute 25."""
    v = [int(m.group(1)) for f, b in s.lines["latency "] if f <= 25 * 1800 and (m := FUS_DONE.search(b))]
    return (sum(v) / len(v)) if v else None


ECO_PART = ("mex","moho", "solar", "advsol", "wind", "tide", "makr", "mmkr", "fus", "geo", "estor", "mstor", "nanotc")


def _eco(n: str) -> bool:
    return any(k in n for k in ECO_PART)


def _guard_snaps(s: Seat):
    """(eco buildings, ground guns) per building snapshot of this seat, minutes 4-20."""
    for f in sorted(s.bld_snaps):
        if 4 * 1800 <= f <= 20 * 1800:
            snap = s.bld_snaps[f]
            yield ([(n, x, z) for n, x, z in snap if _eco(n)],
                   [(n, x, z, _air(n)[1]) for n, x, z in snap if _air(n)[1] > 0 and not _eco(n)])


def eco_unguarded_share(s: Seat):
    """His 12-12, watching a base-planner replay: whether a building got turrets looked arbitrary -- three by a lone
    extractor, none by an extractor with two solars. Share of this seat's economy metal (extractors, generators,
    converters, storage, nano turrets), minutes 4-20, with no ground gun of ours reaching it."""
    tot = bare = 0.0
    for eco, guns in _guard_snaps(s):
        for n, x, z in eco:
            c = _air(n)[3] or s.cost.get(n, 0.0)
            tot += c
            if not any((gx - x) ** 2 + (gz - z) ** 2 <= r * r for _g, gx, gz, r in guns):
                bare += c
    return bare / tot if tot else None


def guns_over_small_stakes(s: Seat):
    """The other half of the same remark: share of this seat's ground-gun metal, minutes 4-20, standing where the
    economy metal in its reach is less than the gun's own cost."""
    tot = over = 0.0
    for eco, guns in _guard_snaps(s):
        for g, gx, gz, r in guns:
            c = _air(g)[3] or s.cost.get(g, 0.0)
            stake = sum(_air(n)[3] or s.cost.get(n, 0.0) for n, x, z in eco if (gx - x) ** 2 + (gz - z) ** 2 <= r * r)
            tot += c
            if stake < c:
                over += c
    return over / tot if tot else None


def raider_repeat_kills(s: Seat):
    """His 11-18, watching the army model's second watch game: "as soon as a unit would go out of sight, we would sort
    of stop chasing after it if we didn't have radar". A raider we let go comes back: our buildings killed by an
    enemy unit that had already killed one of them at least 10 s earlier and has moved since (a turret does not), per
    10 minutes played."""
    if not s.stats:
        return None
    mins = s.stats[-1]["frame"] / 1800.0
    if mins < 5:
        return None
    last = {}
    repeats = 0
    for f, killer, x, z in sorted(s.building_kills):
        if killer in last:
            lf, lx, lz = last[killer]
            if f - lf >= 300 and math.hypot(x - lx, z - lz) >= 150:
                repeats += 1
        last[killer] = (f, x, z)
    return repeats * 10.0 / mins


def their_mex_killed(s: Seat):
    """His 11-16, watching v0.5.14 beat WRDistilled on Carrot Mountains: we won by out-scaling to T2 while they built
    a huge army; we hit their base and did too little raiding of their extractors to choke their economy. Their
    extractors this seat killed per 10 minutes played, negative (more is better)."""
    if not s.stats:
        return None
    mins = s.stats[-1]["frame"] / 1800.0
    if mins < 5:
        return None
    n = sum(1 for f, u, k in s.kills if "mex" in u or "moho" in u)
    return -10.0 * n / mins


def extractor_share_neg(s: Seat):
    """12-02: in team games our side does not let the other side hold the larger part of the map. This seat's
    extractors over its own plus the mean opposing seat's, mean of the samples from minute 8 to 20 (negated); None
    outside games of three or more a side and in games shorter than 10 minutes."""
    if len(s.foes) < 3 or not s.stats or s.stats[-1]["frame"] < 10 * 1800:
        return None
    out = []
    for r in s.stats:
        if not 8 * 1800 <= r["frame"] <= 20 * 1800:
            continue
        theirs = []
        for o in s.foes:
            rows = [x for x in o.stats if x["frame"] <= r["frame"]]
            theirs.append(float(rows[-1].get("mex", 0) or 0) if rows else 0.0)
        mine, foe = float(r.get("mex", 0) or 0), statistics.mean(theirs)
        if mine + foe > 0:
            out.append(mine / (mine + foe))
    return -statistics.mean(out) if out else None


def early_board_share_neg(s: Seat):
    """12-17, his two online team games: the other side walked in and took about two thirds of the map, so a bonus
    cannot make up for it. Ground is taken fast and kept. This seat's extractors over its own plus the mean opposing
    seat's, mean of the samples from minute 4 to 12, any game size (negated)."""
    if not s.stats or not s.foes:
        return None
    out = []
    for r in s.stats:
        if not 4 * 1800 <= r["frame"] <= 12 * 1800:
            continue
        theirs = []
        for o in s.foes:
            rows = [x for x in o.stats if x["frame"] <= r["frame"]]
            theirs.append(float(rows[-1].get("mex", 0) or 0) if rows else 0.0)
        mine, foe = float(r.get("mex", 0) or 0), statistics.mean(theirs)
        if mine + foe > 0:
            out.append(mine / (mine + foe))
    return -statistics.mean(out) if out else None


def foe_buildings_our_half(s: Seat):
    """12-17, his team games: people take ground fast and wall it with light turrets; the enemy standing on our half
    means we are behind and losing more every minute, so it is pushed back hard. Mean count of enemy buildings nearer
    this seat's start than their own, over the building snapshots from minute 5 to 20."""
    if s.start is None or not s.foes:
        return None
    vals = []
    for o in s.foes:
        if o.start is None:
            continue
        for f, snap in o.bld_snaps.items():
            if not 5 * 1800 <= f <= 20 * 1800:
                continue
            vals.append(sum(1 for _n, x, z in snap
                            if (x - s.start[0]) ** 2 + (z - s.start[1]) ** 2 < (x - o.start[0]) ** 2 + (z - o.start[1]) ** 2))
    return statistics.mean(vals) if vals else None


BASIC_TOWERS = ("armllt", "corllt", "leglht", "armbeamer", "corhllt", "armhlt", "corhlt", "legmg", "leghive", "armrl",
                "corrl", "legrl")


def basic_towers_killed_neg(s: Seat):
    """12-02: basic towers are killed, not avoided: units that outrange them take them for nothing. The other side's
    basic towers this seat killed per 10 minutes played (negated); None in games under 10 minutes."""
    if not s.stats or s.stats[-1]["frame"] < 10 * 1800:
        return None
    return -10.0 * sum(1 for f, u, k in s.kills if u in BASIC_TOWERS) / (s.stats[-1]["frame"] / 1800.0)


def trade_lost_per_killed(s: Seat):
    """His 11-16 strategy against a heavy-army opponent: make them trade worse than us (a medium army and strong
    defences they bleed into). Metal we lost per metal we killed, at the end of the seat's game."""
    if not s.stats:
        return None
    r = s.stats[-1]
    killed = r.get("mKillReal", 0) or 0
    return (r.get("mLostReal", 0) or 0) / max(killed, 500.0)


def reclaim_share(s: Seat):
    """The same strategy: resurrection bots eat the reclaim of what they lose. Metal reclaimed (and resurrected) over
    the metal of theirs we killed, negative (more is better); None before 2,000 metal killed."""
    if not s.stats:
        return None
    r = s.stats[-1]
    killed = r.get("mKillReal", 0) or 0
    if killed < 2000:
        return None
    return -((r.get("mReclaim", 0) or 0) + (r.get("mRezSpend", 0) or 0)) / killed


ARMYEST = re.compile(r"armyest t=\d+ ours=(\d+) own=\d+ .*? theirs=(\d+)")


def outarmied(s: Seat):
    """His 11-16, watching WRDistilled 0.4 on Comet Catcher: we do not react properly to an opponent who builds a great
    deal of army (his +50 game: their army 12.3k against our 3.7k at minute 12 with the economies close). Their
    believed ground army over our side's, mean of the samples from minute 8 to 12."""
    r = []
    for f, b in s.lines["armyest t="]:
        if 8 * 1800 <= f <= 12 * 1800 and (m := ARMYEST.search(b)):
            ours, theirs = float(m.group(1)), float(m.group(2))
            r.append(theirs / max(ours, 100.0))
    return sum(r) / len(r) if r else None


COM_POS = re.compile(r"com-pos t=\d+ at=\S+ fwd=(-?[\d.]+)")
COM_DIED = re.compile(r"unit-destroyed (arm|cor|leg)com\S* .*? fwd=(-?[\d.]+)")


def com_their_half_minutes(s: Seat):
    """His 11-16 watch game vs WRDistilled: "we lost because the com got caught out in danger" (he walked extractor to
    extractor to 0.70 of the way to their start, priced at zero risk). Minutes the commander stood past the middle,
    from the 30-s com-pos samples."""
    return 0.5 * sum(1 for _, b in s.lines["com-pos "] if (m := COM_POS.search(b)) and float(m.group(1)) > 0.5)


def com_lost_their_half(s: Seat):
    """The same words: 1 when the seat's commander died past the middle of the map, else 0."""
    return float(any((m := COM_DIED.search(b)) and float(m.group(2)) > 0.5 for _, b in s.lines["unit-destroyed "]))


def com_lost_any(s: Seat):
    """The commander does not keep himself safe and a game (and a player's evening) ends on it: walking deep onto their
    ground for a job or a chase, or going back to work at home when long-range units have only left his sight. 1 when
    the seat's commander died anywhere, else 0."""
    return float(any(COM_DIED.search(b) for _, b in s.lines["unit-destroyed "]))


def com_lost_no_dgun_energy(s: Seat):
    """12-28, his watch: a commander at home died to two light units with the energy bank near zero, his D-gun held
    for lack of its 500 energy. A bank under the D-gun's cost leaves him his light gun only. 1 when the seat's
    commander died within 10 s of a D-gun held for energy, else 0."""
    held = [f for f, b in s.lines["dgun held t="] if "why=energy" in b]
    return float(any(any(0 <= f - h <= 300 for h in held) for f, _ in s.lines["com-death t="]))


def frozen_minutes(s: Seat):
    """His 11-14: "when we lose too much of our base we don't rebuild". Minutes after minute 8 with nothing built while
    the seat still stood."""
    mins = 0.0
    prev = None
    for r in s.stats:
        if prev is not None and r["frame"] >= 8 * 1800 and r.get("mBuiltReal", 0) - prev <= 0:
            mins += 2.0
        prev = r.get("mBuiltReal", 0)
    return mins


LAND_PLANT = re.compile(r"^(arm|cor|leg)(lab|vp|hp|fhp|amsub|alab|avp|gant|shltx)$")
LATENCY_DONE = re.compile(r"^latency (\w+) done=")


CONVERTER = re.compile(r"^(arm|cor|leg)\w*(makr|mmkr|econv)\w*$")


def no_converter_minutes(s: Seat):
    """11-25, a T1-only replay at 44 min: both of our seats had no energy converters on a large energy income. Minutes after the first converter finished, while the seat stood, with none standing."""
    return _none_standing_minutes(s, CONVERTER)


OLD_GENERATOR = re.compile(r"^(arm|cor|leg)(solar|win|advsol)$")
REACTOR = re.compile(r"^(arm|cor|leg)\w*fus\w*$")


def old_generators_standing(s: Seat):
    """12-26, a v0.5.29 online game: solars, advanced solars and winds stay up long after a fusion makes them obsolete,
    and hold the ground the next reactor needs. How many stand on average, from five minutes after the first reactor
    stands. Read from the building positions: the stats line's unitCount is what was ever built, never taken down."""
    first, counts = None, []
    for f in sorted(s.bld_snaps):
        have = [u for u, _, _ in s.bld_snaps[f]]
        if first is None and any(REACTOR.match(u) for u in have):
            first = f
        if first is not None and f >= first + 9000:
            counts.append(sum(bool(OLD_GENERATOR.match(u)) for u in have))
    return sum(counts) / len(counts) if counts else None


def energy_full_metal_short(s: Seat):
    """The same game: energy fills its bank while metal is short, and no converter is built to turn one into the other.
    Share of snapshots from minute 10 with the energy bank over 90% full and the metal bank under a quarter."""
    late = [r for r in s.stats if r["frame"] >= 18000 and r.get("eStore", 0) > 0 and r.get("mStore", 0) > 0]
    if not late:
        return None
    return sum(r["eNow"] >= 0.9 * r["eStore"] and r["mNow"] < 0.25 * r["mStore"] for r in late) / len(late)


def turrets_idle_late(s: Seat):
    """The same game: nano turrets stand with nothing to do while more are ordered. Mean share of the seat's turrets
    not building, from minute 15, over snapshots with at least ten."""
    late = [r for r in s.stats if r["frame"] >= 27000 and r.get("passive", 0) >= 10]
    return sum(1 - r.get("passiveBusy", 0) / r["passive"] for r in late) / len(late) if late else None


SILO = re.compile(r"^(arm|cor|leg)silo$")


def silos_apart(s: Seat):
    """The same game: nuke silos stand scattered over the base with open ground between them. Share of the seat's silos
    with no other within one footprint and a half (168), in the last snapshot with two or more."""
    for f in sorted(s.bld_snaps, reverse=True):
        at = [(x, z) for u, x, z in s.bld_snaps[f] if SILO.match(u)]
        if len(at) >= 2:
            return sum(all(math.dist(a, b) > 168 for j, b in enumerate(at) if j != i)
                       for i, a in enumerate(at)) / len(at)
    return None


BASIC_MEX = re.compile(r"^(arm|cor|leg)mex$")


def tech_start_income_neg(s: Seat):
    """12-13: the advanced lab was started again and again on an economy that could not feed it, and every other build
    starved while its bill stood. Metal income (m/s) at the last stats row before the first advanced plant was started,
    negated (started on a stronger economy is better). None when no advanced plant was started."""
    t0 = next((r["techStart"] for r in s.stats if r.get("techStart", -1) > 0), None)
    if t0 is None:
        return None
    rows = [r for r in s.stats if r["frame"] <= t0]
    return -float(rows[-1].get("mInc", 0.0)) if rows else None


SUPPORT_E = re.compile(r"^placed t=\d+ (?:arm|cor|leg)(?:rad|nanotc\w*) ")
GEN_E = re.compile(r"^placed t=\d+ (?:arm|cor|leg)(?:solar|wind|adsol|advsol|tide)\w* ")


def small_generators_mid(s: Seat):
    """Advanced solars, solars and winds go on being built by the dozen while no fusion is started. Small generators
    placed in minutes 12-22; None when the game ended before minute 22."""
    if max((f for f, _ in s.lines["placed t="]), default=0) < 21 * 1800:
        return None
    return float(sum(1 for f, b in s.lines["placed t="] if 12 * 1800 <= f <= 22 * 1800 and GEN_E.match(b)))


def support_before_gen4(s: Seat):
    """The opening spends its little energy on a radar and a construction turret (630 and 3,200 energy) while the
    generators that would carry them are not built, and the whole economy runs at a third. Radar and construction
    turret frames placed before our fourth generator."""
    n, gens = 0, 0
    for f, b in sorted(s.lines["placed t="]):
        if GEN_E.match(b):
            gens += 1
            if gens >= 4:
                break
        elif SUPPORT_E.match(b):
            n += 1
    return float(n)


LAT_GEN = re.compile(r"^latency ((?:arm|cor|leg)(?:solar|adsol|advsol|wind|fus|afus|tide|geo)\w*) (start|done)=\S* .*?at=(-?\d+),(-?\d+)")


def gen_frames_in_parallel(s: Seat):
    """Generators of one kind are framed several at once and the same hands split across them, so all finish together
    at the end instead of the first making energy a quarter of the way in. Minutes of same-kind generator frames open
    beside a first one, by minute 20."""
    ev = []
    for f, b in s.lines["latency "]:
        m = LAT_GEN.match(b)
        if m and f <= 20 * 1800:
            ev.append((f, m.group(2) == "start", m.group(1), (m.group(3), m.group(4))))
    if not ev:
        return 0.0
    ev.sort()
    open_ = {}
    last, extra = 0, 0.0
    for f, start, d, at in ev:
        extra += (f - last) * sum(max(0, len(v) - 1) for v in open_.values())
        last = f
        if start:
            open_.setdefault(d, set()).add(at)
        else:
            open_.get(d, set()).discard(at)
    return extra / 1800.0


def mex_by_3_neg(s: Seat):
    """11-25: a slow opening, AA and radar before the third extractor, nearby spots left untaken. Extractors finished by
    minute 3, negated (more is better)."""
    if not s.stats:
        return None
    return -float(sum(1 for f, b in s.lines["latency "]
                      if f <= 5400 and (m := LATENCY_DONE.match(b)) and BASIC_MEX.match(m.group(1))))


def aa_panic_unarmed(s: Seat):
    """The same game: the AA panic put an AA tower up at 50 s - 2 min in 17 of 20 seats, on 1 metal of seen enemy air,
    the enemy's assist drones (1 metal each, unarmed). Panics on under 10 metal of seen air: no armed aircraft costs that
    little."""
    if not s.stats:
        return None
    return float(sum(1 for _f, b in s.lines["AA PANIC"] if (m := AA_PANIC_SEEN.match(b)) and float(m.group(1)) < 10.0))


AA_PANIC_SEEN = re.compile(r"^AA PANIC -- seen ([\d.]+) metal")


def army_on_dead_ground(s: Seat):
    """11-27 (results/armynet/2026-11-27-step2-army-instrument.md): the army walks to an enemy base and stands there
    after the buildings are gone; nothing sends it on. Share of army unit snapshots from minute 5 standing still (under
    100 elmos since the last snapshot), not having fired for 10 s, within 500 elmos of where an enemy building died at
    least 30 s before."""
    if not s.army_snaps or not s.foe_bld_dead:
        return None
    dead = sorted(s.foe_bld_dead)
    last: dict[int, tuple[float, float]] = {}
    n = idle = 0
    for f in sorted(s.army_snaps):
        sites = [(x, z) for df, x, z in dead if df <= f - 900]
        for uid, x, z, fired in s.army_snaps[f]:
            prev = last.get(uid)
            last[uid] = (x, z)
            if f < 9000 or prev is None:
                continue
            n += 1
            if fired or (x - prev[0]) ** 2 + (z - prev[1]) ** 2 > 100 ** 2:
                continue
            if any((x - sx) ** 2 + (z - sz) ** 2 <= 500 ** 2 for sx, sz in sites):
                idle += 1
    return idle / n if n else None


COM_AT = re.compile(r"com-pos t=\d+ at=(-?\d+),(-?\d+)")


def com_away_from_breach(s: Seat):
    """11-28, Battle Blitz: the commander hides or runs while his base is killed, though he would win the fight.
    Share of our buildings an enemy killed on our half, from minute 3, with the commander alive and more than
    1,000 elmos from the killer (his nearest 30-s position sample within 30 s of the kill)."""
    starts = [o.start for o in s.foes if o.start is not None]
    pos = sorted((f, int(m.group(1)), int(m.group(2))) for f, b in s.lines["com-pos "] if (m := COM_AT.search(b)))
    if s.start is None or not starts or not pos or not s.building_kills:
        return None
    ex, ez = sum(q[0] for q in starts) / len(starts), sum(q[1] for q in starts) / len(starts)
    fr = [q[0] for q in pos]
    n = away = 0
    for f, _k, x, z in s.building_kills:
        if f < 3 * 1800 or (x - s.start[0]) ** 2 + (z - s.start[1]) ** 2 > (x - ex) ** 2 + (z - ez) ** 2:
            continue
        i = bisect.bisect_left(fr, f)
        near = [pos[j] for j in (i - 1, i) if 0 <= j < len(pos) and abs(pos[j][0] - f) <= 900]
        if not near:
            continue
        n += 1
        away += 0 if any((cx - x) ** 2 + (cz - z) ** 2 <= 1000 ** 2 for _f, cx, cz in near) else 1
    return away / n if n >= 3 else None


def escorts_watched_kills(s: Seat):
    """12-16: an escort on duty does not fight a raider killing our buildings beside it. Share of the building metal
    an enemy unit killed in which an escort of ours stood within 700 of the killer at the last army snapshot and had
    not damaged any enemy in the 30 s before the kill. Weighted by metal."""
    if not s.escort_iv or not s.army_snaps or not s.building_lost:
        return None
    fr = sorted(s.army_snaps)
    tot = idle = 0.0
    for f, unit, x, z in s.building_lost:
        cost = s.cost.get(unit, 0.0)
        if cost <= 0 or x < 0:
            continue
        i = bisect.bisect_right(fr, f) - 1
        if i < 0:
            continue
        tot += cost
        for uid, ux, uz, shot in s.army_snaps[fr[i]]:
            if (ux - x) ** 2 + (uz - z) ** 2 > 700 ** 2:
                continue
            if not any(a <= f <= b for a, b in s.escort_iv.get(uid, [])):
                continue
            if shot < f - 900:
                idle += cost
                break
    return idle / tot if tot > 0 else None


_RAW_CACHE: dict = {}
RAW_BUILD = re.compile(r"\[BARAI_BUILD\] team=(\d+) ally=\d+ frame=(\d+) min=[\d.]+ unit=(\w+) cost=[\d.]+ x=(-?\d+) z=(-?\d+)")
RAW_DEATH = re.compile(r"\[BARAI_DEATH\] frame=(\d+) team=(\d+) unit=(\w+) cost=[\d.]+ x=(-?\d+) z=(-?\d+) .*? built=\d mob=0 "
                       r"atkteam=(-?\d+)")


def _raw(s: Seat):
    """Building starts and finished-building deaths read straight from the infolog, cached per match."""
    m = _MATCH_DIRS.get(s.match)
    if m is None:
        return None
    if m not in _RAW_CACHE:
        builds, deaths = [], []
        with open(Path(m) / "infolog.txt", errors="replace") as fh:
            for raw in fh:
                if "[BARAI_BUILD]" in raw and (b := RAW_BUILD.search(raw)):
                    builds.append((int(b.group(1)), int(b.group(2)), b.group(3), float(b.group(4)), float(b.group(5))))
                elif "[BARAI_DEATH]" in raw and (d := RAW_DEATH.search(raw)):
                    deaths.append((int(d.group(2)), int(d.group(1)), d.group(3), float(d.group(4)), float(d.group(5)),
                                   int(d.group(6))))
        _RAW_CACHE[m] = (builds, deaths)
    return _RAW_CACHE[m]


def _is_gen(u: str) -> bool:
    return any(k in u for k in ("solar", "advsol", "wind", "fus", "geo")) and "makr" not in u


def gens_reclaimed_then_rebought(s: Seat):
    """12-16: a generator we reclaimed is bought again soon after. Generators of ours we took down ourselves that were
    followed by a new generator of the same kind started within 5 minutes, per 10 game-minutes."""
    r = _raw(s)
    if r is None or not s.stats:
        return None
    builds, deaths = r
    mine = [(f, u) for t, f, u, _x, _z, at in deaths if t == s.team and at == s.team and _is_gen(u)]
    starts = [(f, u) for t, f, u, _x, _z in builds if t == s.team]
    n = sum(1 for f, u in mine if any(u2 == u and f < f2 <= f + 5 * 1800 for f2, u2 in starts))
    mins = s.stats[-1]["frame"] / 1800
    return 10 * n / mins if mins > 0 else None


def mex_without_follow_tower(s: Seat):
    """12-16: an extractor should be followed straight away by a tower beside it, as BARb and aggressive players do.
    Share of this seat's extractor starts in minutes 1-20, away from any gun of ours already standing or started in
    reach of it, that get no gun of ours started in reach within 60 s after."""
    r = _raw(s)
    if r is None:
        return None
    builds, _deaths = r
    mine = [(f, u, x, z) for t, f, u, x, z in builds if t == s.team]
    guns = [(f, x, z, _air(u)[1]) for f, u, x, z in mine if _air(u)[1] > 0]
    tot = bare = 0
    for f, u, x, z in mine:
        if not (("mex" in u or "moho" in u) and 1800 <= f <= 20 * 1800):
            continue
        if any(gf <= f and (gx - x) ** 2 + (gz - z) ** 2 <= gr * gr for gf, gx, gz, gr in guns):
            continue
        tot += 1
        if not any(f < gf <= f + 60 * 30 and (gx - x) ** 2 + (gz - z) ** 2 <= gr * gr for gf, gx, gz, gr in guns):
            bare += 1
    return bare / tot if tot else None


def basic_energy_share_late(s: Seat):
    """12-16: we keep buying basic energy when advanced solars give more energy per metal and per second of building,
    and our energy supply grows too slowly. Of this seat's solar-type generator starts in minutes 8-20, the share
    that are basic (solar collectors and wind) rather than advanced solars."""
    r = _raw(s)
    if r is None:
        return None
    builds, _deaths = r
    basic = adv = 0
    for t, f, u, _x, _z in builds:
        if t != s.team or not (8 * 1800 <= f <= 20 * 1800):
            continue
        if u.endswith("advsol"):
            adv += 1
        elif u.endswith("solar") or u.endswith("win"):
            basic += 1
    return basic / (basic + adv) if basic + adv else None


_STATIC: dict = {}


def _static(name: str) -> bool:
    if not _STATIC:
        d = json.loads((REPO / "runtime" / "armynet" / "defs.json").read_text(encoding="utf-8"))
        for n, u in d["units"].items():
            _STATIC[n] = float(u.get("speed", 0) or 0) <= 0.0
    return _STATIC.get(name, False)


RAW_LIFE = re.compile(r"\[BARAI_LIFE\] frame=\d+ team=(\d+) uid=\d+ unit=(\w+) .*?started=(-?\d+) .*?prog=([\d.]+)")
_LIFE_CACHE: dict = {}


def towers_left_unfinished(s: Seat):
    """12-16: a constructor walks off a tower it could have finished when an attacker comes, so the frame and the
    things it would have covered both die. Share of this seat's gun frames started in minutes 1-20 that were never
    finished (killed, reclaimed or still a frame at the end)."""
    m = _MATCH_DIRS.get(s.match)
    if m is None:
        return None
    if m not in _LIFE_CACHE:
        rows = []
        with open(Path(m) / "infolog.txt", errors="replace") as fh:
            for raw in fh:
                if "[BARAI_LIFE]" in raw and (g := RAW_LIFE.search(raw)):
                    rows.append((int(g.group(1)), g.group(2), int(g.group(3)), float(g.group(4))))
        _LIFE_CACHE[m] = rows
    guns = [(u, prog) for t, u, st, prog in _LIFE_CACHE[m]
            if t == s.team and 1800 <= st <= 20 * 1800 and _air(u)[1] > 0 and _static(u)]
    if not guns:
        return None
    return sum(1 for _u, prog in guns if prog < 0.999) / len(guns)


def com_about_turns(s: Seat):
    """12-16 replay: the commander wanders, sent to extractors far up the flank, then flipping between fleeing,
    fighting and working, so he walks one way and back. Times in minutes 0-10 his 10-second leg (each over 150
    elmos) heads more than 120 degrees away from the leg before it."""
    pts = [(x, z) for f, x, z in s.com_track if f <= 10 * 1800]
    if len(pts) < 2:
        return None
    n, prev = 0, None
    for a, b in zip(pts, pts[1:]):
        dx, dz = b[0] - a[0], b[1] - a[1]
        if math.hypot(dx, dz) < 150:
            continue
        h = math.atan2(dz, dx)
        if prev is not None:
            d = abs(h - prev) % (2 * math.pi)
            if min(d, 2 * math.pi - d) > 2 * math.pi / 3:
                n += 1
        prev = h
    return n


def com_forward_neg(s: Seat):
    """12-19: the commander should lead the push for map control, out in front taking ground and putting up towers,
    not stay home and walk back and forth to the lab. Negated mean share of the way from his start to the enemy
    start at which he stood in minutes 4-10 (12-19, four maps: v0.5.28 0.23, ours 0.03)."""
    starts = [o.start for o in s.foes if o.start is not None]
    if s.start is None or not starts:
        return None
    ex, ez = sum(p[0] for p in starts) / len(starts), sum(p[1] for p in starts) / len(starts)
    ax, az = ex - s.start[0], ez - s.start[1]
    L2 = ax * ax + az * az
    pts = [(x, z) for f, x, z in s.com_track if 4 * 1800 <= f <= 10 * 1800]
    if L2 <= 0 or not pts:
        return None
    ks = [((x - s.start[0]) * ax + (z - s.start[1]) * az) / L2 for x, z in pts]
    return -sum(ks) / len(ks)


def com_first_out(s: Seat):
    """12-21: the commanders get to the front late, kept home helping the lab, so the first line is not theirs.
    Minute the commander first stood a quarter of the way from his start to the enemy start; 10 when he never did by
    minute 10."""
    starts = [o.start for o in s.foes if o.start is not None]
    if s.start is None or not starts:
        return None
    ex, ez = sum(p[0] for p in starts) / len(starts), sum(p[1] for p in starts) / len(starts)
    ax, az = ex - s.start[0], ez - s.start[1]
    L2 = ax * ax + az * az
    if L2 <= 0:
        return None
    for f, x, z in s.com_track:
        if f > 10 * 1800:
            break
        if ((x - s.start[0]) * ax + (z - s.start[1]) * az) / L2 >= 0.25:
            return f / 1800.0
    return 10.0


SPOT_XZ = re.compile(r"(-?\d+),(-?\d+)")


def _spots(s: Seat):
    for _f, b in s.lines["spots t="]:
        return [(float(a), float(c)) for a, c in SPOT_XZ.findall(b.split(" n=", 1)[-1].split(" ", 1)[-1])]
    return []


def com_spots_walked_past(s: Seat):
    """12-21: the commanders walk past many extractor spots on their way to the front instead of taking each as they go
    (with a gun beside it). Spots the commander passed within 250 of in minutes 1-8 that no seat of ours had an
    extractor on, and that were still not ours 90 s after he passed. Spots an enemy extractor stood on at the
    snapshot before are not counted."""
    spots = _spots(s)
    trk = [q for q in s.com_track if 1800 <= q[0] <= 8 * 1800]
    if not spots or len(trk) < 2:
        return None
    side = [s] + list(s.mates)
    ours = []
    for o in side:
        for f, b in o.lines["placed t="]:
            m = PLACED.search(b)
            if m and "mex" in m.group(1):
                ours.append((f, float(m.group(2)), float(m.group(3))))
    theirs = []
    for o in s.foes:
        for f, snap in o.bld_snaps.items():
            for u, x, z in snap:
                if "mex" in u:
                    theirs.append((f, x, z))

    def near(a, x, z, r=120.0):
        return (a[1] - x) ** 2 + (a[2] - z) ** 2 <= r * r

    passed = set()
    for (f0, x0, z0), (f1, x1, z1) in zip(trk, trk[1:]):
        dx, dz = x1 - x0, z1 - z0
        L2 = dx * dx + dz * dz
        if L2 < 200.0 ** 2:
            continue
        for i, (sx, sz) in enumerate(spots):
            if i in passed:
                continue
            t = max(0.0, min(1.0, ((sx - x0) * dx + (sz - z0) * dz) / L2))
            px, pz = x0 + t * dx, z0 + t * dz
            if (sx - px) ** 2 + (sz - pz) ** 2 > 250.0 ** 2:
                continue
            f = f0 + t * (f1 - f0)
            if any(a[0] <= f and near(a, sx, sz) for a in theirs):
                continue
            if any(a[0] <= f + 90 * 30 and near(a, sx, sz) for a in ours):
                continue
            passed.add(i)
    return float(len(passed))


def com_lateral_drift(s: Seat):
    """12-21: the commanders drift toward the middle of the map both ways; with the enemy to the right they should
    build their defences rightward in their own strip. Mean sideways distance of the commander from the line through
    his start toward the enemy starts, minutes 1-10."""
    starts = [o.start for o in s.foes if o.start is not None]
    if s.start is None or not starts:
        return None
    ex, ez = sum(q[0] for q in starts) / len(starts), sum(q[1] for q in starts) / len(starts)
    ax, az = ex - s.start[0], ez - s.start[1]
    L = (ax * ax + az * az) ** 0.5
    if L <= 0:
        return None
    d = [abs((x - s.start[0]) * az - (z - s.start[1]) * ax) / L for f, x, z in s.com_track if 1800 <= f <= 10 * 1800]
    return sum(d) / len(d) if d else None


def com_out_by_6(s: Seat):
    """12-21: one commander walked up and the others stayed home; each seat should hold its own lane. 1 when this
    seat's commander stood a quarter of the way to the enemy start by minute 6, else 0 (the mean is the share of
    seats that went)."""
    m = com_first_out(s)
    if m is None:
        return None
    return 1.0 if m <= 6.0 else 0.0


def com_left_base_bare_s(s: Seat):
    """12-21: the commander left his start with no gun placed there, and it stood undefended for a while. Seconds
    from when he first stood 1000 from his start until one of our ground guns was placed within 800 of it (counted to
    minute 10); 0 when one was placed before he left; None when he never left."""
    if s.start is None:
        return None
    sx, sz = s.start
    left = next((f for f, x, z in s.com_track if f <= 10 * 1800 and (x - sx) ** 2 + (z - sz) ** 2 > 1000 ** 2), None)
    if left is None:
        return None
    gun_at = None
    for f, body in sorted(s.lines["placed t="]):
        p = PLACED.match(body)
        if not p:
            continue
        fl, gr, _aa, m = _air(p.group(1))
        if fl or gr <= 0 or m <= 0:
            continue
        if (float(p.group(2)) - sx) ** 2 + (float(p.group(3)) - sz) ** 2 <= 800 ** 2:
            gun_at = f
            break
    if gun_at is not None and gun_at <= left:
        return 0.0
    end = gun_at if gun_at is not None else 10 * 1800
    return max(0.0, (end - left) / 30.0)


LONG_WALK = re.compile(r" start \S+ dist=\d+ walk=(\d+)")


def long_walks(s: Seat):
    """12-19: constructors walk all over the map for extractors, often before the first lab, and are switched to
    another far job before they arrive. Planned starts in minutes 0-10 whose walk is over a minute (4v4 Comet vs BARb
    hard, one game each: today's build 216 over four seats, the build before 108, the end of 12-17 104). Seats with
    no planner lines read None."""
    rows = [(f, b) for f, b in s.lines["pn-expect t="] if f <= 10 * 1800]
    if not rows:
        return None
    return sum(1 for _f, b in rows if (m := LONG_WALK.search(b)) and int(m.group(1)) > 60)


def guns_on_the_middle_neg(s: Seat):
    """12-16: we spread towers beside each extractor and lose half an army pushing into their defences, where a line
    of towers held across the middle of the map keeps them off our half. Negated share of this seat's gun metal
    started in minutes 10-20 that stands 40-60% of the way from its own start to the enemy start (BARb hard on Red
    Comet: about 0.35; us about 0.21)."""
    r = _raw(s)
    starts = [o.start for o in s.foes if o.start is not None]
    if r is None or s.start is None or not starts:
        return None
    ex, ez = sum(p[0] for p in starts) / len(starts), sum(p[1] for p in starts) / len(starts)
    ax, az = ex - s.start[0], ez - s.start[1]
    L2 = ax * ax + az * az
    if L2 <= 0:
        return None
    tot = mid = 0.0
    for t, f, u, x, z in r[0]:
        if t != s.team or not (10 * 1800 <= f < 20 * 1800) or not _static(u) or _air(u)[1] <= 0:
            continue
        m = _air(u)[3]
        k = ((x - s.start[0]) * ax + (z - s.start[1]) * az) / L2
        tot += m
        if 0.4 <= k < 0.6:
            mid += m
    return -(mid / tot) if tot > 0 else None


def converters_eaten_unreplaced(s: Seat):
    """12-16: our own converters are reclaimed with no better converter of ours standing to take their load. Converters
    of ours we took down ourselves before any advanced converter of ours was started, per 10 game-minutes."""
    r = _raw(s)
    if r is None or not s.stats:
        return None
    builds, deaths = r
    adv = min([f for t, f, u, _x, _z in builds if t == s.team and u.endswith("mmkr")] or [10 ** 9])
    n = sum(1 for t, f, u, _x, _z, at in deaths if t == s.team and at == s.team and u.endswith("makr")
            and not u.endswith("mmkr") and f < adv)
    mins = s.stats[-1]["frame"] / 1800
    return 10 * n / mins if mins > 0 else None


def mex_spots_left_lost(s: Seat):
    """12-16: after losing an extractor in the middle and late game, constructors do not go back to rebuild it. For each
    finished extractor of ours an enemy killed from minute 5, the minutes until an extractor of ours was started on
    that spot again (the rest of the game when never). Mean over the losses."""
    r = _raw(s)
    if r is None or not s.stats:
        return None
    builds, deaths = r
    end = s.stats[-1]["frame"]
    lost = [(f, x, z) for t, f, u, x, z, at in deaths
            if t == s.team and at >= 0 and at != s.team and ("mex" in u or "moho" in u) and "amex" not in u and f >= 5 * 1800]
    if not lost:
        return None
    waits = []
    for f, x, z in lost:
        nxt = [f2 for t, f2, u, x2, z2 in builds
               if t == s.team and f2 > f and ("mex" in u or "moho" in u) and (x2 - x) ** 2 + (z2 - z) ** 2 < 80 ** 2]
        waits.append(((min(nxt) if nxt else end) - f) / 1800)
    return sum(waits) / len(waits)


def adv_con_fallback_share(s: Seat):
    """12-16: an advanced constructor wanders the map repairing units because nothing better was found for it. Share of
    the advanced constructors' market elections that went to repair or reclaim."""
    picks = [b for _f, b in s.lines["decide t="] if re.match(r"decide t=\d+ (arm|cor|leg)ack ", b)]
    if len(picks) < 3:
        return None
    low = sum(1 for b in picks if re.search(r"-> [a-z]+/(repair|reclaim)", b))
    return low / len(picks)


def breach_unanswered(s: Seat):
    """11-28, Battle Blitz and hosted games: no front line stands between their army and our buildings, and when
    they break in our army does not come. Share of our buildings an enemy killed on our half (nearer our start than
    theirs), from minute 3, with no army unit of ours within 1,000 elmos of the killer at the kill or in the 30 s
    after it, in games where we had army standing at the time."""
    starts = [o.start for o in s.foes if o.start is not None]
    if s.start is None or not starts or not s.army_snaps or not s.building_kills:
        return None
    ex, ez = sum(p[0] for p in starts) / len(starts), sum(p[1] for p in starts) / len(starts)
    fr = sorted(s.army_snaps)
    n = bare = 0
    for f, _killer, x, z in s.building_kills:
        if f < 3 * 1800:
            continue
        if (x - s.start[0]) ** 2 + (z - s.start[1]) ** 2 > (x - ex) ** 2 + (z - ez) ** 2:
            continue
        i = bisect.bisect_left(fr, f - 150)
        near = had = False
        while i < len(fr) and fr[i] <= f + 900:
            for _u, ux, uz, _ in s.army_snaps[fr[i]]:
                had = True
                if (ux - x) ** 2 + (uz - z) ** 2 <= 1000 ** 2:
                    near = True
                    break
            if near:
                break
            i += 1
        if not had:
            continue
        n += 1
        bare += 0 if near else 1
    return bare / n if n >= 3 else None


def costly_buildings_lost_army_away(s: Seat):
    """11-29: the army does not react while our important buildings come more and more under threat. Share of the
    building METAL an enemy killed on our half, from minute 3, with no army unit of ours within 1,000 elmos of the
    killer at any time in the 30 s before the kill, in games where we had army standing then. Weighted by metal, so
    a lab or a fusion counts for what it cost and an extractor for little."""
    starts = [o.start for o in s.foes if o.start is not None]
    if s.start is None or not starts or not s.army_snaps or not s.building_lost:
        return None
    ex, ez = sum(p[0] for p in starts) / len(starts), sum(p[1] for p in starts) / len(starts)
    fr = sorted(s.army_snaps)
    tot = bare = 0.0
    n = 0
    for f, unit, x, z in s.building_lost:
        cost = s.cost.get(unit, 0.0)
        if f < 3 * 1800 or cost <= 0:
            continue
        if (x - s.start[0]) ** 2 + (z - s.start[1]) ** 2 > (x - ex) ** 2 + (z - ez) ** 2:
            continue
        i = bisect.bisect_left(fr, f - 900)
        near = had = False
        while i < len(fr) and fr[i] <= f + 30:
            for _u, ux, uz, _ in s.army_snaps[fr[i]]:
                had = True
                if (ux - x) ** 2 + (uz - z) ** 2 <= 1000 ** 2:
                    near = True
                    break
            if near:
                break
            i += 1
        if not had:
            continue
        n += 1
        tot += cost
        bare += 0.0 if near else cost
    return bare / tot if n >= 3 and tot > 0 else None


def army_lost_outgunned(s: Seat):
    """11-27 (results/armynet/2026-11-27-odds-in-contact.md): the army goes into fights it is outgunned in and does
    not preserve itself. Share of our army metal lost (finished army units in the army snapshots) where, at the last
    snapshot of both sides before the death, our army metal within 1,000 elmos of the death was under 2/3 of theirs.
    Needs the other side's army snapshots (our AI on both sides); otherwise no reading."""
    snaps_f = [o for o in s.foes if o.army_snaps]
    if not s.army_snaps or not snaps_f or not s.mob_deaths:
        return None
    ours_f = sorted(s.army_snaps)
    lost = out = 0.0
    for f, x, z, cost, uid in s.mob_deaths:
        if uid not in s.army_def:
            continue
        i = bisect.bisect_right(ours_f, f) - 1
        if i < 0:
            continue

        def near(seat, fr):
            return sum(seat.cost.get(seat.army_def.get(u, ""), 0.0) for u, ux, uz, _ in seat.army_snaps[fr]
                       if (ux - x) ** 2 + (uz - z) ** 2 <= 1000 ** 2)
        ours = near(s, ours_f[i])
        theirs = 0.0
        for o in snaps_f:
            of = sorted(o.army_snaps)
            j = bisect.bisect_right(of, f) - 1
            if j >= 0:
                theirs += near(o, of[j])
        lost += cost
        if ours < theirs / 1.5:
            out += cost
    return out / lost if lost else None


def army_in_pieces(s: Seat):
    """11-27 (results/armynet/2026-11-27-fights-in-pieces.md): the army enters fights in pieces; the other side gathers
    first. A fight starts at an army snapshot where one of our army units has fired (in the last 10 s) with none of
    ours firing within 1,500 elmos of it at the snapshot before. Of our army metal within 600 of it then plus what
    came within 600 by the snapshot 60 s later, the share that came later (arrived after the fight began)."""
    if not s.army_snaps:
        return None
    fr = sorted(s.army_snaps)
    known = sorted(v for v in s.cost.values() if v > 0)
    dflt = known[len(known) // 2] if known else 100.0
    there = later = 0.0
    for i0, f in enumerate(fr):
        i1 = bisect.bisect_right(fr, f + 1800) - 1
        if i0 == 0 or i1 <= i0:
            continue
        prev = [(ux, uz) for _u, ux, uz, fired in s.army_snaps[fr[i0 - 1]] if fired]
        starts = []
        for _u, x, z, fired in s.army_snaps[f]:
            if fired and not any((x - px) ** 2 + (z - pz) ** 2 <= 1500 ** 2 for px, pz in prev + starts):
                starts.append((x, z))
        for x, z in starts:
            def near(fi):
                return {u: s.cost.get(s.army_def.get(u, ""), dflt) for u, ux, uz, _ in s.army_snaps[fr[fi]]
                        if (ux - x) ** 2 + (uz - z) ** 2 <= 600 ** 2}
            a0, a1 = near(i0), near(i1)
            there += sum(a0.values())
            later += sum(v for u, v in a1.items() if u not in a0)
    return later / (there + later) if there + later else None


def army_guards_nothing(s: Seat):
    """12-21: the army rests in the middle of the map, in front of no base, while the bases stand open. Share of the
    army's snapshot metal from minute 5 standing farther than 900 from every building our side owns (ours and our
    allies', their latest position snapshot at or before that frame)."""
    if not s.army_snaps:
        return None
    side = [s] + list(s.mates)
    known = sorted(v for v in s.cost.values() if v > 0)
    dflt = known[len(known) // 2] if known else 100.0
    R2 = 900.0 ** 2
    tot = far = 0.0
    for f, units in s.army_snaps.items():
        if f < 9000 or not units:
            continue
        blds = []
        for o in side:
            fs = [g for g in o.bld_snaps if g <= f]
            if fs:
                blds.extend((x, z) for _, x, z in o.bld_snaps[max(fs)])
        if not blds:
            continue
        for u, x, z, _ in units:
            m = s.cost.get(s.army_def.get(u, ""), dflt)
            tot += m
            if all((x - bx) ** 2 + (z - bz) ** 2 > R2 for bx, bz in blds):
                far += m
    return far / tot if tot else None


def _army_metal(s: Seat):
    known = sorted(v for v in s.cost.values() if v > 0)
    return known[len(known) // 2] if known else 100.0


def army_in_the_middle(s: Seat):
    """12-21: the armies walk to the middle of the map; their flank seat's army comes round into our base while ours
    never reaches its base, and both flanks stand open. Share of the army's snapshot metal from minute 5 standing within
    a quarter of the start-to-start distance of the point halfway between our side's starts and theirs."""
    ours = [o.start for o in [s] + list(s.mates) if o.start is not None]
    theirs = [o.start for o in s.foes if o.start is not None]
    if not ours or not theirs or not s.army_snaps:
        return None
    ox, oz = sum(p[0] for p in ours) / len(ours), sum(p[1] for p in ours) / len(ours)
    tx, tz = sum(p[0] for p in theirs) / len(theirs), sum(p[1] for p in theirs) / len(theirs)
    mx, mz = (ox + tx) / 2, (oz + tz) / 2
    R = 0.25 * math.hypot(tx - ox, tz - oz)
    if R < 1:
        return None
    dflt = _army_metal(s)
    tot = mid = 0.0
    for f, units in s.army_snaps.items():
        if f < 9000:
            continue
        for u, x, z, _ in units:
            m = s.cost.get(s.army_def.get(u, ""), dflt)
            tot += m
            mid += m if math.hypot(x - mx, z - mz) <= R else 0.0
    return mid / tot if tot else None


def army_reached_own_foe(s: Seat):
    """12-21 (same ask): the minute this seat's army first stood within 1,500 of the enemy start nearest its own start,
    the game's last snapshot minute when it never did."""
    theirs = [o.start for o in s.foes if o.start is not None]
    if s.start is None or not theirs or not s.army_snaps:
        return None
    fx, fz = min(theirs, key=lambda p: math.hypot(p[0] - s.start[0], p[1] - s.start[1]))
    last = 0
    for f in sorted(s.army_snaps):
        last = f
        if any(math.hypot(x - fx, z - fz) <= 1500.0 for _, x, z, _ in s.army_snaps[f]):
            return f / 1800.0
    return last / 1800.0 if last else None


def army_off_the_line(s: Seat):
    """11-27 (issues/army-off-axis-corner.md): part of the army parks in a far corner, off the line between the bases.
    Share of the army's snapshot metal from minute 5 standing more than 0.3 of the start-to-start distance away from
    the line through the two starts (the enemy start: the mean of the other side's commanders' first snapshots)."""
    starts = [o.start for o in s.foes if o.start is not None]
    if s.start is None or not starts or not s.army_snaps:
        return None
    ex, ez = sum(p[0] for p in starts) / len(starts), sum(p[1] for p in starts) / len(starts)
    ax, az = ex - s.start[0], ez - s.start[1]
    L = math.hypot(ax, az)
    if L < 1:
        return None
    known = sorted(v for v in s.cost.values() if v > 0)
    dflt = known[len(known) // 2] if known else 100.0
    tot = off = 0.0
    for f, units in s.army_snaps.items():
        if f < 9000:
            continue
        for u, x, z, _ in units:
            m = s.cost.get(s.army_def.get(u, ""), dflt)
            across = abs((x - s.start[0]) * az - (z - s.start[1]) * ax) / L   # distance from the line
            tot += m
            off += m if across > 0.3 * L else 0.0
    return off / tot if tot else None


_TOWER_DEATHS: dict = {}
TOWER_DEATH = re.compile(r"\[BARAI_DEATH\] frame=(\d+) team=(\d+) unit=(\w+) cost=([\d.]+) .*? built=1 mob=1 "
                         r"atkteam=(-?\d+) atk=(\S+)")


def _unit_facts(name: str) -> tuple[bool, bool]:
    """(is a building, is a builder) from runtime/armynet/defs.json."""
    if "facts" not in _TOWER_DEATHS:
        d = json.loads((REPO / "runtime" / "armynet" / "defs.json").read_text(encoding="utf-8"))
        _TOWER_DEATHS["facts"] = {n: (bool(u.get("building")), bool(u.get("builder"))) for n, u in d["units"].items()}
    return _TOWER_DEATHS["facts"].get(name, (False, False))


def army_lost_to_towers(s: Seat):
    """12-24: the enemy should lose its army against our towers, not we ours against theirs. Share of this seat's
    army metal lost by minute 20 (finished mobile units that are not builders) whose killer was an enemy building
    with a gun that hits ground."""
    m = _MATCH_DIRS.get(s.match)
    if m is None:
        return None
    if m not in _TOWER_DEATHS:
        rows = []
        with open(Path(m) / "infolog.txt", errors="replace") as fh:
            for raw in fh:
                if "[BARAI_DEATH]" in raw and (d := TOWER_DEATH.search(raw)):
                    rows.append((int(d.group(1)), int(d.group(2)), d.group(3), float(d.group(4)), int(d.group(5)),
                                 d.group(6)))
        _TOWER_DEATHS[m] = rows
    foes = {o.team for o in s.foes}
    tot = tower = 0.0
    for f, team, unit, cost, atkteam, atk in _TOWER_DEATHS[m]:
        if team != s.team or f > 20 * 1800 or atkteam not in foes or _unit_facts(unit)[1]:
            continue
        tot += cost
        if _unit_facts(atk)[0] and _air(atk)[1] > 0:
            tower += cost
    return tower / tot if tot > 0 else None


def army_idle_while_base_raided(s: Seat):
    """His 12-19 Full Metal Plate watch game: enemies were inside our base and our army stood in the middle of it
    without fighting them, packed so tight the commander could not get out. Share of our army metal inside our base
    (within 0.35 of the start-to-start distance of our start) that had not fired in the last 10 s and stood more than
    1,200 elmos from every enemy unit in the base, at snapshots from minute 5 with five or more of theirs inside."""
    starts = [o.start for o in s.foes if o.start is not None]
    if s.start is None or not starts or not s.army_snaps:
        return None
    ex, ez = sum(p[0] for p in starts) / len(starts), sum(p[1] for p in starts) / len(starts)
    R2 = (0.35 * math.hypot(ex - s.start[0], ez - s.start[1])) ** 2
    foe_in: dict[int, list[tuple[float, float]]] = collections.defaultdict(list)
    for o in s.foes:
        for f, snap in o.army_snaps.items():
            if f >= 5 * 1800:
                foe_in[f // 300] += [(x, z) for _u, x, z, _ in snap
                                     if (x - s.start[0]) ** 2 + (z - s.start[1]) ** 2 <= R2]
    tot = idle = 0.0
    for f, snap in s.army_snaps.items():
        pts = foe_in.get(f // 300, [])
        if f < 5 * 1800 or len(pts) < 5:
            continue
        for u, x, z, fired in snap:
            if (x - s.start[0]) ** 2 + (z - s.start[1]) ** 2 > R2:
                continue
            m = _unit_metal(s.army_def.get(u, "")) or 100.0
            tot += m
            idle += 0.0 if (fired or _within(x, z, pts, 1200)) else m
    return idle / tot if tot > 0 else None


def no_land_lab_minutes(s: Seat):
    """11-25, T1-only games: little land army late in the game. His 8 of 10 seats lost the land lab at minute 11-12 and bought only air plants after it. Minutes after the first
    land plant finished, while the seat stood, with none standing."""
    return _none_standing_minutes(s, LAND_PLANT)


def _none_standing_minutes(s: Seat, pat):
    ev = [(f, 1) for f, b in s.lines["latency "] if (m := LATENCY_DONE.match(b)) and pat.match(m.group(1))]
    ev += [(f, -1) for f, u in s.done_deaths if pat.match(u)]
    if not ev or not s.stats:
        return None
    ev.sort()
    first = next((f for f, d in ev if d > 0), None)
    if first is None:
        return None
    end = s.stats[-1]["frame"]
    decided = [f for f, _b in s.lines["decide t="]]
    if decided:
        end = min(end, max(decided))   # a dead seat keeps reporting stats; it stood while its builders decided
    n, at, bare = 0, first, 0
    for f, d in ev:
        if f < first or f > end:
            continue
        if n <= 0:
            bare += f - at
        n = max(0, n + d)
        at = f
    if n <= 0:
        bare += end - at
    return bare / 1800.0


def _our_ground(s: Seat):
    """A test for 'nearer one of our side's starts than any of theirs', or None without starts."""
    ours = [o.start for o in ([s] + (s.foes[0].foes if s.foes else [])) if o.start is not None]
    theirs = [o.start for o in s.foes if o.start is not None]
    if not ours or not theirs:
        return None

    def mine(x, z):
        d = lambda p: (p[0] - x) ** 2 + (p[1] - z) ** 2
        return min(d(p) for p in ours) < min(d(p) for p in theirs)
    return mine


def foe_gun_minutes_our_ground(s: Seat):
    """12-19: their commander walks up beside our base, takes the extractors there and puts a tower or two by each, and
    we leave those towers standing for most of the game. Minutes their ground guns stood on our side's ground (nearer
    one of our starts than any of theirs), summed over guns, by minute 20."""
    mine = _our_ground(s)
    if mine is None:
        return None
    tot = 0.0
    for o in s.foes:
        fr = sorted(f for f in o.bld_snaps if f <= 20 * 1800)
        for i, f in enumerate(fr):
            step = (fr[i + 1] - f) if i + 1 < len(fr) else 0
            n = sum(1 for nm, x, z in o.bld_snaps[f] if _air(nm)[1] > 0 and not _air(nm)[0] and mine(x, z))
            tot += n * step
    return tot / 1800.0


def foe_mex_our_ground_at_10(s: Seat):
    """12-19: the extractors on our half that should be ours are theirs. Their extractors standing on our side's
    ground at minute 10."""
    mine = _our_ground(s)
    if mine is None:
        return None
    n = 0
    for o in s.foes:
        if not o.bld_snaps:
            continue
        f = min(o.bld_snaps, key=lambda k: abs(k - 10 * 1800))
        n += sum(1 for nm, x, z in o.bld_snaps[f] if ("mex" in nm or "moho" in nm) and mine(x, z))
    return float(n)


def bare_hands_minutes(s: Seat):
    """His 11-14: "we'll lose our base and we don't really try to rebuild it even when there's nobody contesting it".
    Minutes after minute 8 with at most one constructor standing (anomaly sweep: 98 seats fell to 0-1 with commander
    and labs alive)."""
    return 2.0 * sum(1 for r in s.stats if r["frame"] >= 8 * 1800 and (r.get("conT1", 0) + r.get("conT2", 0)) <= 1)


MEX_RECLAIM = re.compile(r"exec t=\d+ \w+ #\d+ reclaim:\w*(mex|moho)\w*")


def own_extractors_reclaimed(s: Seat):
    """11-28, Battle Blitz: builders reclaim our own working extractors (there an extractor makes energy and levels
    up by itself, and the levelled one was priced as a weak generator to retire). Reclaim jobs given on our own
    extractors, per game."""
    if not s.lines["exec t="]:
        return None
    return float(sum(1 for _f, b in s.lines["exec t="] if MEX_RECLAIM.search(b)))


def frames_abandoned(s: Seat):
    """12-12, a 2v2 watch game: constructors leave unfinished jobs, extractors most, so they are not done and some
    decay away and have to be started again. Building frames of ours that ended unfinished with no enemy involved
    (decayed or taken back), per game; the releases lose 4-10, the planner build 15-20."""
    if not s.deaths:
        return None
    return float(len(s.frames_lost))


def frames_dropped_share(s: Seat):
    """12-13, Carrot Mountains 1v1: constructors drop what they start so often that much of it is never finished, and
    dropping a job should be rare (that day 2,862 planner extractor starts failed against 1,953 done, and 94 advanced
    lab starts gave 10 labs). Building frames of ours that ended unfinished with no enemy involved, as a share of the
    buildings the seat started (those plus the ones it finished), by their metal (allBuilt carries metal)."""
    if not s.deaths or not s.stats:
        return None
    done = sum(v for n, v in _built(s.stats[-1]).items() if unit_speed(n) == 0.0)
    lost = sum(c for _f, _u, c in s.frames_lost)
    return lost / (done + lost) if done + lost > 0 else None


PN_LEAVE = re.compile(r"done=([0-9.]+) .* here=([0-9]+) all=[0-9]+ ring=([0-9]+) ")


def half_built_left(s: Seat):
    """12-17, Great Divide watch: constructors walk away from an advanced lab 82% built with nobody left building it, and
    jobs given up late are an old fault. Hands leaving a frame at least half built while no other hand at it was
    building and no nano turret reaches it, per game."""
    if not s.lines["pn-leave t="] and not s.lines["exec t="]:
        return None
    n = 0
    for _f, b in s.lines["pn-leave t="]:
        m = PN_LEAVE.search(b)
        if m and float(m.group(1)) >= 0.5 and int(m.group(2)) == 0 and int(m.group(3)) == 0:
            n += 1
    return float(n)


MOHO = re.compile(r"^(arm|cor|leg)moho$")


def upgrades_lost_share(s: Seat):
    """12-17, Great Divide watch: the advanced constructors upgrade the most exposed extractors on the field while the
    ones in the core of the base stay basic, and the upgrades die. Advanced extractors of ours the enemy killed, as a
    share of those we finished."""
    if not s.deaths or not s.stats:
        return None
    built = sum(v for n, v in _built(s.stats[-1]).items() if MOHO.match(n))
    lost = sum(1 for f, u in s.foe_deaths if MOHO.match(u))
    return lost / built if built > 0 else None


SILO = re.compile(r"^(arm|cor|leg)silo$")
ANTI = re.compile(r"^(armamd|corfmd|legabm|armscab|cormabm)$")
SHIELD = re.compile(r"^(armgate|corgate|legdeflector)$")
LONG_GUN = re.compile(r"^(armbrtha|corint|leglrpc|armvulc|corbuzz|legstarfall)$")


def _counts(r: dict) -> dict[str, int]:
    out = {}
    for kv in str(r.get("unitCount", "")).split(","):
        if ":" in kv:
            k, v = kv.split(":", 1)
            try:
                out[k] = int(v)
            except ValueError:
                pass
    return out


def _has(r: dict, pat) -> bool:
    return any(v > 0 for k, v in _counts(r).items() if pat.match(k))


def silo_without_anti_minutes(s: Seat):
    """12-17, his Cortex game on Red Comet: past minute 30 with their nuke silo standing and no anti-nuke of ours.
    Minutes an enemy silo stood while we had no anti-nuke; None when they never built one."""
    if not s.stats or not s.foes:
        return None
    foe_rows = [r for f in s.foes for r in f.stats if _has(r, SILO)]
    if not foe_rows:
        return None
    silo_frames = sorted({r["frame"] for r in foe_rows})
    ours = {r["frame"]: _has(r, ANTI) for r in s.stats}
    bare = sum(1 for f in silo_frames if not ours.get(f, False))
    step = (s.stats[1]["frame"] - s.stats[0]["frame"]) if len(s.stats) > 1 else 1800
    return bare * step / 1800.0


def anti_absent_late_minutes(s: Seat):
    """12-17: nuke risk rises with game length, seen silo or not. Minutes past 30 with no
    anti-nuke of ours standing; None when the game ended before minute 30."""
    rows = [r for r in s.stats if r["frame"] >= 30 * 1800]
    if not rows:
        return None
    step = (s.stats[1]["frame"] - s.stats[0]["frame"]) if len(s.stats) > 1 else 1800
    return sum(1 for r in rows if not _has(r, ANTI)) * step / 1800.0


ANY_PLANT = re.compile(r"^(arm|cor|leg)(lab|vp|ap|hp|fhp|sy|alab|avp|aap|asy|amsub|shltx|gant|shltxuw|gantuw)$")


def _row_at(s: Seat, minute: int):
    rows = [r for r in s.stats if r["frame"] >= minute * 1800]
    return rows[0] if rows else None


def plant_metal_share_at_10(s: Seat):
    """12-28, an 8v8 he watched: seats collect plants of several kinds when they should field a steady army from the
    plants they have and grow the economy. Share of the metal this seat built by minute 10 that went into plants."""
    r = _row_at(s, 10)
    if r is None or r.get("mBuiltReal", 0) <= 0:
        return None
    return r.get("mFactories", 0) / r["mBuiltReal"]


def plant_kinds_at_10(s: Seat):
    """12-28: the same behaviour counted. Different kinds of plant this seat had built by minute 10."""
    r = _row_at(s, 10)
    if r is None:
        return None
    return float(sum(1 for k, v in _counts(r).items() if v > 0 and ANY_PLANT.match(k)))


def build_power_share_at_20(s: Seat):
    """12-28: a seat that is short of metal and energy keeps ordering constructors and construction turrets. Share of
    the metal this seat built by minute 20 that went into build power."""
    r = _row_at(s, 20)
    if r is None or r.get("mBuiltReal", 0) <= 0:
        return None
    return r.get("mBP", 0) / r["mBuiltReal"]


def no_anti_at_25(s: Seat):
    """12-28: 26 minutes into an 8v8 most of our seats had no anti-nuke. 1 if this seat had built none by minute 25,
    else 0; None when the game ended sooner."""
    r = _row_at(s, 25)
    if r is None:
        return None
    return 0.0 if _has(r, ANTI) else 1.0


RAID_UNITS = re.compile(r" raid=\d+/(\d+)/")


def minutes_without_a_raid(s: Seat):
    """12-17: enough fast raiders are built to guard the constructors and raid at once; before this every raider was
    on guard duty and none raided. Minutes 4-12 with no unit of ours on a raid."""
    smp = [(f, int(m.group(1))) for f, b in s.lines["fightcensus "] if 4 * 1800 <= f < 12 * 1800
           and (m := RAID_UNITS.search(b))]
    if not smp:
        return None
    return 8.0 * sum(1 for _f, n in smp if n == 0) / len(smp)


def early_advsol_nano_metal(s: Seat):
    """12-17: advanced solars and nano turrets are started a little too early, ahead of the extractors and the guns that
    keep them. Metal of advanced solars and nano turrets this seat started before minute 5."""
    r = _raw(s)
    if r is None:
        return None
    builds, _deaths = r
    return float(sum(_unit_metal(u) for t, f, u, _x, _z in builds
                     if t == s.team and f < 5 * 1800 and (u.endswith("advsol") or "nanotc" in u)))


def energy_spilled_share_late(s: Seat):
    """12-17, his Cortex game: 12,000 energy a second and 14 basic converters with one advanced; energy is not turned
    into metal. Share of the energy produced after minute 10 that spilled from a full bank."""
    rows = [r for r in s.stats if r["frame"] >= 10 * 1800]
    if len(rows) < 2:
        return None
    made = rows[-1].get("energyProduced", 0.0) - rows[0].get("energyProduced", 0.0)
    spilt = rows[-1].get("energyExcess", 0.0) - rows[0].get("energyExcess", 0.0)
    return spilt / made if made > 0 else None


SMALL_GEN = re.compile(r"^(arm|cor|leg)(win|solar|advsol|wint2)$")
FUS = re.compile(r"^(arm|cor|leg)(fus|ckfus|uwfus)$")
AFUS = re.compile(r"^(arm|cor|leg)(afus|uwafus)$")
AIR_PLANT = re.compile(r"^(arm|cor|leg)(ap|aap|apt3)$")


def small_gens_late(s: Seat):
    """12-17, his 8v8: far into the game wind and advanced solars stand unreclaimed beside fusions; the base's ground is
    wasted. Mean count of wind, solar and advanced solar standing after minute 25 while a fusion or better stands; None
    when no such minute."""
    rows = [r for r in s.stats if r["frame"] >= 25 * 1800 and (_has(r, FUS) or _has(r, AFUS))]
    if not rows:
        return None
    return sum(sum(v for k, v in _counts(r).items() if SMALL_GEN.match(k)) for r in rows) / len(rows)


def fusions_before_afus(s: Seat):
    """12-17, his 8v8: the eco seat built 15+ fusions before its first advanced fusion. Fusions standing when the first
    advanced fusion appears, or the most that stood in a game past minute 30 with none; None otherwise."""
    rows = [r for r in s.stats if _has(r, FUS)]
    if not rows:
        return None
    fus = lambda r: sum(v for k, v in _counts(r).items() if FUS.match(k))
    for r in s.stats:
        if _has(r, AFUS):
            return float(fus(r))
    return float(max(fus(r) for r in rows)) if s.stats[-1]["frame"] >= 30 * 1800 else None


AIREV = re.compile(r"plants=(\d+),(\d+) .*foeAir=(\d+).* ourFtrM=(\d+) ftrWant=(\d+)")


def fighters_owed_no_air_plant(s: Seat):
    """12-17, his 8v8: late in the game too few air plants and rarely a fighter force against their air. Minutes after
    minute 10 with fighters owed (wanted beyond what flies) and no air plant of ours; None when no fighters were owed."""
    rows = [(f, m) for f, b in s.lines["airevery-stat "] if f >= 10 * 1800 and (m := AIREV.search(b))]
    owed = [(f, m) for f, m in rows if int(m.group(5)) > int(m.group(4))]
    if not owed:
        return None
    return float(sum(1 for _f, m in owed if int(m.group(1)) + int(m.group(2)) == 0))


def plants_started_together(s: Seat):
    """12-17, his 8v8: several labs started at once (two advanced and a basic one). Plant frames started within 90 s of
    the previous plant frame, after minute 3, per game."""
    starts = sorted(f for f, b in s.lines["latency "] if (m := LAT_START.match(b)) and (_is_plant(m.group(1)) or AIR_PLANT.match(m.group(1))))
    return float(sum(1 for a, b in zip(starts, starts[1:]) if a >= 3 * 1800 and b - a < 90 * 30))


def shelled_without_shield_metal(s: Seat):
    """12-17, his Cortex game: their long-range plasma cannon shelled our advanced solars and we built no shield.
    Metal of our buildings their long-range guns killed while we had no shield standing, per game; None when no
    long-range gun killed anything of ours."""
    kills = [(f, u) for f, u, k in s.deaths if LONG_GUN.match(k or "") and unit_speed(u) == 0.0]
    if not kills or not s.stats:
        return None
    total = 0.0
    for f, u in kills:
        r = min(s.stats, key=lambda r: abs(r["frame"] - f))
        if not _has(r, SHIELD):
            total += s.cost.get(u, 0.0)
    return total


GANTRY = re.compile(r"^(arm|cor|leg)(gant|shltx|gantuw|shltxuw)$")
ADV_PLANT = re.compile(r"^(arm|cor|leg)(alab|avp|aap|asy)$")


def _first_seen(s: Seat, pat):
    """(name, x, z) -> first building-snapshot frame it stood in, for buildings matching pat."""
    out: dict[tuple[str, int, int], int] = {}
    for f in sorted(s.bld_snaps):
        for n, x, z in s.bld_snaps[f]:
            if pat.match(n):
                out.setdefault((n, int(x) // 32, int(z) // 32), f)
    return out


def rich_no_gantry_minutes(s: Seat):
    """12-13, Carrot Mountains 1v1: the enemy fielded Titans on less economy while we had many advanced labs and no
    gantry. Usually one advanced lab, then economy, then gantries; a seat on 200+ metal a second without one is most
    likely wrong (his example, a tendency and not a rule). Minutes sampled at 200+ metal income with no gantry standing."""
    if not s.stats or not s.bld_snaps:
        return None
    g = sorted(_first_seen(s, GANTRY).values())
    first = g[0] if g else None
    rows = [r for r in s.stats if r.get("mInc", 0) >= 200.0]
    if not rows:
        return 0.0
    step = (s.stats[1]["frame"] - s.stats[0]["frame"]) / 1800.0 if len(s.stats) > 1 else 0.5
    return step * sum(1 for r in rows if first is None or r["frame"] < first)


def adv_plants_before_gantry(s: Seat):
    """Same report: advanced plants standing before the first gantry (all of them when none came)."""
    a = list(_first_seen(s, ADV_PLANT).values())
    if not a:
        return None
    g = sorted(_first_seen(s, GANTRY).values())
    return float(sum(1 for f in a if not g or f < g[0]))


OLD_GEN = re.compile(r"^(arm|cor|leg)(solar|advsol|wind|tide|makr)$")
ADV_GROUND = re.compile(r"^(arm|cor|leg)(alab|avp)$")
OLD_PLANT = re.compile(r"^(arm|cor|leg)(lab|vp|hp|fhp|ap|sy|alab|avp|aap|asy)$")
SILO = re.compile(r"^(arm|cor|leg)silo$")


def _inc_at(s: Seat, frame: int) -> float:
    return min(s.stats, key=lambda r: abs(r["frame"] - frame)).get("mInc", 0.0) if s.stats else 0.0


def _gantry_units(s: Seat):
    return [(f, u, s.cost.get(u, 0.0)) for f, u, fac in s.built if GANTRY.match(fac)]


def cheap_gantry_metal_share(s: Seat):
    """12-25, a very long replay: a rich seat keeps making the cheapest gantry units when its income pays for the
    heavy ones. Share of this seat's gantry-built metal in units costing under 30 seconds of its metal income at the
    time; None when the gantry built nothing."""
    g = [(f, c) for f, _u, c in _gantry_units(s) if c > 0]
    tot = sum(c for _f, c in g)
    if tot <= 0:
        return None
    return sum(c for f, c in g if c < 30.0 * _inc_at(s, f)) / tot


def adv_lab_army_after_gantry_share(s: Seat):
    """Same replay: advanced ground labs keep turning out army long after the economy has outgrown them. Share of
    this seat's ground army metal built by advanced bot and vehicle labs, counted from 5 minutes after its first
    gantry unit; None when no gantry unit was built or nothing followed."""
    g = _gantry_units(s)
    if not g:
        return None
    t0 = min(f for f, _u, _c in g) + 5 * 1800
    rows = [(fac, s.cost.get(u, 0.0)) for f, u, fac in s.built
            if f >= t0 and not CON_UNIT.match(u) and (ADV_GROUND.match(fac) or GANTRY.match(fac))]
    tot = sum(c for _fac, c in rows)
    if tot <= 0:
        return None
    return sum(c for fac, c in rows if ADV_GROUND.match(fac)) / tot


def plant_copies_standing_late(s: Seat):
    """Same replay: once a gantry stands, the older labs are outdated and one of each kind is enough. Basic and
    advanced plants standing at the last snapshot beyond one of each kind, for seats with a gantry."""
    if not s.bld_snaps or not _first_seen(s, GANTRY):
        return None
    n = collections.Counter(b for b, _x, _z in s.bld_snaps[max(s.bld_snaps)] if OLD_PLANT.match(b))
    return float(sum(v - 1 for v in n.values()))


def no_gantry_unit_in_long_game(s: Seat):
    """Same replay: a seat that never fields a gantry unit in a long game (seen on a Cortex seat). 1 when this seat
    built no gantry unit in a game of 30 minutes or more, else 0; None for shorter games."""
    if not s.stats or s.stats[-1]["frame"] < 30 * 1800:
        return None
    return 0.0 if _gantry_units(s) else 1.0


def gantry_metal_short_of_foe(s: Seat):
    """Same replay: the opponent fielded far more gantry metal than we did. Share by which this seat's gantry-built
    metal falls short of the mean opposing seat's; None when the opponents built none."""
    theirs = [sum(c for _f, _u, c in _gantry_units(o)) for o in s.foes]
    mean = sum(theirs) / len(theirs) if theirs else 0.0
    if mean <= 0:
        return None
    ours = sum(c for _f, _u, c in _gantry_units(s))
    return max(0.0, 1.0 - ours / mean)


HEAVY_GUN = re.compile(r"^(armanni|cordoom|legbastion)$")


def foe_gantry_metal_per_heavy_gun(s: Seat):
    """12-25, same replay: late on almost no heavy guns of the Pulsar class stood, so their gantry units were met by
    our army alone. The mean opposing seat's gantry-built metal per heavy gun this seat stands at the last snapshot
    (one gun counted when it stands none); None when the opponents built no gantry unit."""
    theirs = [sum(c for _f, _u, c in _gantry_units(o)) for o in s.foes]
    mean = sum(theirs) / len(theirs) if theirs else 0.0
    if mean <= 0 or not s.bld_snaps:
        return None
    guns = sum(1 for n, _x, _z in s.bld_snaps[max(s.bld_snaps)] if HEAVY_GUN.match(n))
    return mean / max(1, guns)


def old_generators_standing_late(s: Seat):
    """Same replay, and 12-17: basic generators and basic converters still stand long after fusions run, holding
    base ground. Solars, advanced solars, wind, tidal and basic converters standing at the last snapshot, for seats
    whose first fusion stood 10 minutes or more before it."""
    if not s.bld_snaps:
        return None
    fus = sorted(f for (n, _x, _z), f in _first_seen(s, re.compile(r".*fus")).items())
    last = max(s.bld_snaps)
    if not fus or last - fus[0] < 10 * 1800:
        return None
    return float(sum(1 for n, _x, _z in s.bld_snaps[last] if OLD_GEN.match(n)))


def kills_by_silo_share(s: Seat):
    """Same replay: the game was won by nuclear missiles while the army traded worse than theirs. Share of the enemy
    metal this seat killed that its missile silos killed; None when it killed nothing priced."""
    rows = [(k, s.cost.get(u, 0.0)) for _f, u, k in s.kills]
    tot = sum(c for _k, c in rows)
    if tot <= 0:
        return None
    return sum(c for k, c in rows if SILO.match(k)) / tot


def no_constructor_minutes(s: Seat):
    """11-27, Battle Blitz: builders that can make units make none, and the seat runs short of build power (the
    commander and the lab both offer a constructor there; 0 standing for 14 minutes in the 11-26 Blitz games, 3 by
    minute 2 in a normal game). Minutes from minute 2 to minute 10 with no constructor standing."""
    rows = [r for r in s.stats if 2 * 1800 <= r["frame"] < 10 * 1800 + 60]
    if not rows:
        return None
    return 2.0 * sum(1 for r in rows if (r.get("conT1", 0) + r.get("conT2", 0)) <= 0)


def wing_wiped_runs(s: Seat):
    """His 11-14: ~100 fighters met every bombing run; runs must not be fed in to die. Bomber runs with no survivor that
    followed another run with none (`home=`, the run's own survivors; `surv=` is the running estimate), as a share of
    the seat's runs: a count rises with income alone (rc3: 922 bombers sent vs the release's 572, same wiped share)."""
    run = worst = n = 0
    for _f, body in s.lines["air run scored"]:
        m = re.search(r"home=(\d+)", body)
        if not m:
            continue
        n += 1
        run = run + 1 if int(m.group(1)) == 0 else 0
        worst += 1 if run >= 2 else 0
    return worst / n if n >= 2 else None


def bombers_parked(s: Seat):
    """12-30: a bomber wing is used. Two seats held 156 and 183 bombers over their bases while five times the enemy
    economy they could see stood unscouted.

    Share of the seat's minutes with 30 or more bombers in which no strike was released since the minute before."""
    parked = seen = 0
    last = None
    for _f, body in s.lines["airevery-stat "]:
        n = re.search(r"air=\[bomb (\d+)", body)
        g = re.search(r" go=(\d+)/", body)
        if not n or not g:
            continue
        if int(n.group(1)) >= 30 and last is not None:
            seen += 1
            parked += int(g.group(1)) == last
        last = int(g.group(1))
    return parked / seen if seen else None


def scouts_all_lost(s: Seat):
    """12-30: scouts go over ground not yet seen and by different ways: 32 of 34 sent to one place died, one landed.

    Share of the seat's finished looks in which the scout died."""
    ends = [body for _f, body in s.lines["air look "] if body.startswith(("lost", "landed")) or " lost #" in body or " landed #" in body]
    return sum("lost #" in b for b in ends) / len(ends) if len(ends) >= 5 else None


def gunships_sent_to_lose(s: Seat):
    """His 11-15, a hosted 4v4 at minute 78: "50 or more Tyrannus ... just sitting around doing nothing", "they're under
    attack ... not even using them defensively". The stale net turned the rule's WAIT into GO at a cell the wing's own
    price said loses (killF=0, net=-321), every 25 s for 14 minutes, so the wing hovered there instead of holding home.
    Share of the seat's gunship launches made at a negative own price."""
    nets = [int(m.group(1)) for _f, body in s.lines["nnair-go gunships"] if (m := re.search(r"net=(-?\d+)", body))]
    return sum(1 for v in nets if v < 0) / len(nets) if len(nets) >= 2 else None


def army_stuck_per_10(s: Seat):
    """His 11-15 v0.5.13 game: pushes stall because the move order points "right inside of a bunch of things ...
    dead robot bodies", "it continuously retries to move to a place it can't go". Army units the stuck watcher caught
    standing under an order (unstick-nudge without `builder`), per ten game minutes (t4-t7 there: 123-203 by ~40 min),
    per 1,000 metal of standing army (armyReal, mean over the game): per seat alone, a side that wins fields more army
    and reads worse (h07: v0.5.13 41 vs v0.5.07 16 per seat, 4.9 vs 7.2 per 1k army metal)."""
    n = sum(1 for _f, b in s.lines["unstick-nudge "] if " builder" not in b)
    end = max((r["frame"] for r in s.stats), default=0)
    army = [r.get("armyReal", 0) for r in s.stats]
    mean_k = (sum(army) / len(army) / 1000.0) if army else 0.0
    if end <= 1800 * 5 or mean_k < 0.5:
        return None
    return 10.0 * n / (end / 1800.0) / mean_k


def _army_orders(s: Seat):
    from armynet import army_orders
    m = _MATCH_DIRS.get(s.match)
    r = army_orders.cached(m) if m else None
    return r.get(s.team) if r else None


def _early_raid(s: Seat):
    from armynet import early_raid
    m = _MATCH_DIRS.get(s.match)
    r = early_raid.cached(m) if m else None
    return r.get(s.team) if r else None


def _odds(s: Seat):
    from armynet import odds_orders
    m = _MATCH_DIRS.get(s.match)
    r = odds_orders.cached(m) if m else None
    return r.get(s.team) if r else None


def _grouping(s: Seat):
    from armynet import grouping
    m = _MATCH_DIRS.get(s.match)
    r = grouping.cached(m) if m else None
    return r.get(s.team) if r else None


def orders_into_double(s: Seat):
    """Groups are not ordered into fights they cannot win (12-09 BARb watch game: units sent against much larger
    armies, lost for nothing). Share of the metal the zone model ordered whose destination held, within one zone, known
    enemy armed metal at least twice the group's plus ours already there or sent with it; tools/armynet/odds_orders.py.
    Needs the game's recording."""
    r = _odds(s)
    return r["outmatched_metal_share"] if r else None


def orders_into_double_count(s: Seat):
    """The same as orders_into_double, as a share of the orders."""
    r = _odds(s)
    return r["outmatched_order_share"] if r else None


def double_lost_per_killed(s: Seat):
    """Those groups' metal dead within 120 s of the order per enemy metal they killed in that time."""
    r = _odds(s)
    return r["outmatched_lost120"] / max(r["outmatched_killed120"], 1.0) if r and r["outmatched_lost120"] else None


def front_lost_outnumbered(s: Seat):
    """The army holds the enemy-facing edge of its own base (12-09 BARb watch game: enemy units killed buildings there
    while the army was elsewhere). Building metal our side lost in its front base zones while our army within two
    zones was smaller than the enemy's there, per ten minutes (the side's figure, on each of its seats)."""
    r = _odds(s)
    end = max((x["frame"] for x in s.stats), default=0)
    return 10.0 * r["front_lost_outnumbered_metal"] / (end / 1800.0) if r and r["front_lost_outnumbered_metal"] is not None and end > 1800 * 5 else None


def front_answer_s(s: Seat):
    """Seconds from an enemy armed unit entering a front base zone (after a minute with none) to the first zone order
    of this side to within one zone of it; 180 when none came in 3 minutes. Median over the game's incursions."""
    r = _odds(s)
    v = [180 if x is None else x for x in (r or {}).get("front_answer_s") or []]
    return sorted(v)[len(v) // 2] if v else None


def defence_unreplaced(s: Seat):
    """Lost defences are rebuilt with urgency (12-09 BARb watch game: towers destroyed, nothing built, the base left
    open). Share of our side's armed-building metal lost to the enemy whose zone (and the next toward home) did not get
    back to what stood there less half the loss within 3 minutes."""
    r = _odds(s)
    return r["defence_unanswered_3min"] if r else None


def defence_dropped_per_10(s: Seat):
    """Defence elections refused or dropped with nothing built (def-refuse ok=0), per ten minutes; the reasons are on
    the line (grave, take, periodic, interior, shutdown)."""
    n = sum(1 for _f, b in s.lines["def-refuse "] if " ok=0" in b)
    end = max((x["frame"] for x in s.stats), default=0)
    return 10.0 * n / (end / 1800.0) if end > 1800 * 5 else None


def army_enters_outnumbered(s: Seat):
    """The army takes fights it can win (his 12-09 summary: army spent in fights at bad odds). Share of this seat's
    army metal whose engagement (first hit after 60 s without one) began with our army within two zones smaller than
    the enemy's armed metal there (army and armed buildings, actual); tools/armynet/grouping.py. Needs the recording."""
    r = _grouping(s)
    return r["entering_below_1to1"] if r else None


def army_lost_entered_outnumbered(s: Seat):
    """Share of this seat's army metal lost whose last engagement began below 1:1 (as army_enters_outnumbered)."""
    r = _grouping(s)
    return r["lost_entered_below_1to1"] if r else None


def army_spread_neg(s: Seat):
    """The army groups up (his 12-09 summary: units spread all over). Share of this seat's army metal within two zones
    of its largest body, mean over minutes, negative; tools/armynet/grouping.py."""
    r = _grouping(s)
    return -r["conc"] if r and r["conc"] is not None else None


def early_kills_8_neg(s: Seat):
    """Our seats put early pressure on the enemy: their extractors (finished or being built) and constructors that
    this seat's units killed before minute 8, negative (more is better). 12-09, his online games: the early raids the
    rules army made are gone, so human opponents have a comfortable opening; tools/armynet/early_raid.py. Needs the
    game's recording."""
    r = _early_raid(s)
    return -r["kills8"] if r else None


def early_kills_12_neg(s: Seat):
    """The same as early_kills_8_neg, before minute 12."""
    r = _early_raid(s)
    return -r["kills12"] if r else None


def enemy_zone_min_10_neg(s: Seat):
    """Minutes of this seat's armed ground units inside enemy-held zones (an enemy building there and none of ours)
    before minute 10, negative: raiders are on their ground early; tools/armynet/early_raid.py."""
    r = _early_raid(s)
    return -r["enemy_min10"] if r else None


def own_mex_lost_bare_12(s: Seat):
    """If we are not raiding we at least cover the extractors we mean to hold: this seat's extractors an enemy killed
    before minute 12 with no armed ground unit of the seat's own within one zone (512) when it died;
    tools/armynet/early_raid.py."""
    r = _early_raid(s)
    return r["bare12"] if r else None


def waves_collapse(s: Seat):
    """Units the army model sends to one destination keep their spread: a wave must not collapse onto one point
    (12-08 watch game, a bunched army wiped by one area-damage unit). Share of arrived waves (5+ armed ground units
    ordered to one zone centre in one decision) whose spread on arrival is under the enemy's largest blast radius in
    play while it was over it when ordered; tools/armynet/army_orders.py. Needs the game's recording."""
    r = _army_orders(s)
    return r["collapsed"] / r["arrived"] if r and r["arrived"] else None


def armed_idle_share(s: Seat):
    """An armed mobile unit under the army model never stands without a command for longer than one decision (10 s)
    after its target dies or its order completes (12-08 watch game: units stood still, some in enemy range). Share of
    armed ground unit-seconds spent in such stretches; tools/armynet/army_orders.py. Needs the game's recording."""
    r = _army_orders(s)
    return r["idle_long_s"] / r["unit_s"] if r and r["unit_s"] > 600 else None


def armed_idle_safe_share(s: Seat):
    """An army with nothing left to do where it stands heads for the front, gathered (12-08 watch game: a body of
    units sat for minutes where an enemy base had been, then left one by one when an enemy came into view). Share of
    the seat's armed ground army metal-seconds spent with no command for over 10 s while no enemy could hit them;
    tools/armynet/army_orders.py. Needs the game's recording."""
    r = _army_orders(s)
    return r["idle_long_safe_metal_s"] / r["metal_s"] if r and r.get("metal_s") else None


def idle_sent_alone_lost(s: Seat):
    """An idle group is not sent toward the enemy by itself. Share of the metal of idle ground groups that the zone
    model sent out of their zone with no other group going within a zone of the same destination, lost within 120 s
    of the order; tools/armynet/army_orders.py, from the helper's zone-order lines and the game's recording."""
    r = _army_orders(s)
    return r["lone_lost"] / r["lone_sent"] if r and r.get("lone_sent") else None


COM_WITHDRAW = re.compile(r"near=(\d+) arrive=([\d.]+)s")


def com_flees_far(s: Seat):
    """The commander withdraws only from a group that can reach him (issue #3: all seven commanders retreated from
    small groups 4,400-8,400 away, the group's reach taken from a plasma cannon among them). Withdraw decisions that
    read the group as already in reach (arrive 0) from 4,000 or more away, farther than any mobile ground gun shoots."""
    n, seen = 0, False
    for f, b in s.lines["com-withdraw t="]:
        m = COM_WITHDRAW.search(b)
        if m:
            seen = True
            n += int(m.group(1)) >= 4000 and float(m.group(2)) == 0.0
    return n if seen else 0


NUKE_VOLLEY = re.compile(r"NUKE VOLLEY (\d+) missiles in .*? at (-?\d+),(-?\d+) worth (\d+)")


def nuke_kills_nothing(s: Seat):
    """A nuke lands where something is (issue #5: missiles landed on ground an army had left, its value counted from
    every remembered unit). Share of the seat's volleys after which its silos killed nothing within 90 s; an anti-nuke
    intercept reads the same, so compare versions on the same games rather than against zero."""
    vols = [f for f, b in s.lines["NUKE VOLLEY "] if NUKE_VOLLEY.search(b)]
    if not vols:
        return None
    dry = 0
    for f in vols:
        if not any(f <= kf <= f + 2700 and "silo" in killer for kf, _u, killer in s.kills):
            dry += 1
    return dry / len(vols)


VOLLEY_END = re.compile(r"(\d+) of (\d+) fired")


def nuke_fired_past_plan(s: Seat):
    """A nuke volley fires the missiles it planned and stops; once its missiles land, the rest stay in the silos
    (12-11: about ten missiles landed in one zone and the silos kept firing). Missiles fired beyond the volley's
    planned count, per finished volley. Builds before 12-12 do not log the count and read as no data."""
    ends = [b for k in ("volley window closed", "volley landed", "volley complete") for _f, b in s.lines[k]]
    got = [VOLLEY_END.search(b) for b in ends]
    got = [(int(m.group(1)), int(m.group(2))) for m in got if m]
    if not got:
        return None
    return sum(max(0, f - n) for f, n in got) / len(got)


HEAVY_BOMBERS = ("corcrwh", "armliche", "armblade")
HEAVY_ZEROED = re.compile(r"\b(" + "|".join(HEAVY_BOMBERS) + r"):wing0\(worth \d+<\d+ obs=-1\)")


def heavy_bomber_zeroed(s: Seat):
    """A heavy bomber is priced on what it adds to the wing that stands (issue #10: Dragons zeroed by worth 71 times
    with no scored run, every held T2 bomber counted as tough as a Dragon). Plant ranking lines that zeroed a heavy
    bomber on worth before any run of it was scored."""
    n = sum(len(HEAVY_ZEROED.findall(b)) for _f, b in s.lines["prodrank fac="])
    return n if s.lines["prodrank fac="] else None


_UNIT_SPEED: dict[str, float] = {}


def unit_speed(name: str) -> float:
    """The unit file's top-level speed; 0 for a building or a name the game does not have."""
    if not _UNIT_SPEED:
        import bar_env
        for f in (bar_env.load().game_sdd / "units").rglob("*.lua"):
            m = re.search(r"\n\t\tspeed = ([\d.]+)", f.read_text(encoding="utf-8", errors="replace"))
            _UNIT_SPEED[f.stem.lower()] = float(m.group(1)) if m else 0.0
    return _UNIT_SPEED.get(name, 0.0)


BOMB_SPREAD = re.compile(r"primary=(\w+) hp=(\d+) pass=(\d+) need=(\d+) got=(\d+)")


def bomb_mobile_no_kill(s: Seat):
    """A bomber strike at a moving unit is sent only with the planes to kill it in the one pass the wing survives:
    a pass that leaves it alive does a few percent of its metal, it walks on and is repaired, and the planes fly
    deep into its army's anti-air (his Behemoth games). Share of the seat's strikes whose primary target is mobile
    and was given fewer planes than the kill needs."""
    n = bad = 0
    for _f, b in s.lines["bomb spread "]:
        m = BOMB_SPREAD.search(b)
        if not m or unit_speed(m.group(1)) <= 0:
            continue
        n += 1
        bad += int(m.group(5)) < int(m.group(4))
    return bad / n if n else None


AIR_TO_GROUND = re.compile(r"airToGround=(\d+)")


def air_to_ground(s: Seat):
    """An aircraft is owned by the army model or the air layer, never by a ground attack task: the aircraft the bridge
    handed to a stock ground attack when the model let them go (token cap, hybrid release), from its minute line.
    None on a build without the count."""
    n = None
    for f, b in s.lines["armynet t="]:
        m = AIR_TO_GROUND.search(b)
        if m:
            n = int(m.group(1))
    return n


LRPC_FOCUS = re.compile(r"lrpc-focus t=\d+ guns=\d+/\d+ at=-?\d+,-?\d+ value=(\d+) army=(\d+) why=\w+ was=(\d+)/(\d+)")


def lrpc_futile_min(s: Seat):
    """A long-range gun battery does not keep firing at a target that loses nothing: the minutes the seat's battery
    held a building target (no army in it) that had lost under a tenth of its value by the time the battery moved on.
    A target that is gone but still remembered, or one the guns cannot hurt, reads this way. From the battery's own
    switch lines (brain/lrpc.as); the hold still open at game end is not counted."""
    held = 0.0
    prev = None
    for f, b in s.lines["lrpc-focus "]:
        m = LRPC_FOCUS.search(b)
        if not m:
            continue
        if prev is not None:
            f0, v0, army0 = prev
            cur, base = int(m.group(3)), v0   # the line prints its new value after "/": the old one is the previous line's
            if army0 == 0 and base > 0 and cur >= 0.9 * base:
                held += (f - f0) / 1800
        prev = (f, int(m.group(1)), int(m.group(2)))
    return held if prev is not None else None


FRONT_CELLS = re.compile(r"cAlly=(\d+) cFoe=(\d+)")


def ground_given_up(s: Seat):
    """His 11-15 v0.5.13 game: "consistently getting pushed back ... if you keep falling back and getting more and more
    tight into your base, you will definitely not win ... it's just a slow death" (doctrine: push the front back).
    Our share of the held cells (cAlly over cAlly+cFoe) from minute 10: the deepest fall below its own running peak
    (t4 there: 176 of 1001 cells at minute 26, 17 of 1383 by minute 48)."""
    peak = worst = 0.0
    seen = False
    for f, b in s.lines["frontline perim"]:
        m = FRONT_CELLS.search(b)
        if f < 18000 or not m or int(m.group(1)) + int(m.group(2)) == 0:
            continue
        seen = True
        share = int(m.group(1)) / (int(m.group(1)) + int(m.group(2)))
        peak = max(peak, share)
        worst = max(worst, peak - share)
    return worst if seen else None


SENSE_R = {"rad": 2100, "frad": 2100, "arad": 3500, "jamt": 500, "veil": 760, "shroud": 700, "jam": 390}
SENSE_PLACED = re.compile(r"placed t=\d+ ((arm|cor|leg)(rad|frad|arad|jamt|veil|shroud|jam)) at=(-?\d+),(-?\d+)")
SENSE_DIED = re.compile(r"unit-destroyed ((arm|cor|leg)(rad|frad|arad|jamt|veil|shroud|jam)) .*? at=(-?\d+),(-?\d+)")


def stacked_senses(s: Seat):
    """His 11-15 v0.5.13 game: "multiple radar or jammers completely adjacent to each other ... pretty much pointless";
    a jammer hides the buildings around it, one is enough (t4: five Cortex jammers in a row 32 apart, t6: three Veils
    40 apart). Radar or jammer placements within a quarter of their own range of a standing one of the same kind
    (radar with radar, jammer with jammer); a rebuild on a dead one's spot is not stacking."""
    ev = sorted([(f, 0, m) for f, b in s.lines["placed t="] if (m := SENSE_PLACED.search(b))]
                + [(f, 1, m) for f, b in s.lines["unit-destroyed "] if (m := SENSE_DIED.search(b))], key=lambda e: (e[0], e[1]))
    if not ev:
        return None
    standing = {"radar": [], "jam": []}
    stacked = 0
    for _f, died, m in ev:
        kind = "radar" if m.group(3) in ("rad", "frad", "arad") else "jam"
        x, z = float(m.group(4)), float(m.group(5))
        if died:
            near = min(range(len(standing[kind])), default=None,
                       key=lambda i: math.hypot(standing[kind][i][0] - x, standing[kind][i][1] - z))
            if near is not None and math.hypot(standing[kind][near][0] - x, standing[kind][near][1] - z) < 64:
                standing[kind].pop(near)
            continue
        r = SENSE_R[m.group(3)]
        if any(math.hypot(a - x, b - z) < 0.25 * r for a, b in standing[kind]):
            stacked += 1
        standing[kind].append((x, z))
    return float(stacked)


ADV_PLANT = re.compile(r"^(arm|cor|leg)(a(lab|vp|ap|sy)|gant|shltx|haap|halab|havp)")
_SLOW_CACHE: dict = {}


def adv_plant_frame_x(s: Seat):
    """His 11-14: "a 4.5 minute T2 lab turned into a 7 minute T2 lab". Seconds an advanced plant's frame stood, over
    the build seconds it was priced at (median over the seat's advanced plants; tools/slowbuild.py pairs them)."""
    import slowbuild
    key = (s.match, s.ai)
    if key not in _SLOW_CACHE:
        lines, _ = slowbuild.scan(Path(_MATCH_DIRS[s.match]) / "infolog.txt", s.ai)
        _SLOW_CACHE[key] = slowbuild.analyse(Path(_MATCH_DIRS[s.match]), lines, None, 0.0, -1e9)
    # the seat's FIRST advanced plant, the unlock he timed; a later plant is fed its share like any other site
    # a plant whose decision logged no price (calib-build walk=0 build=0, ~1 in 5 for both AIs) has no ratio: the 10 s
    # floor made its 200-s frame read 20x (na7/na8: three such seats failed the check alone)
    xs = sorted((b["start"], b["frame_s"] / max(b["build"], 10), b["build"] + b["walk"]) for b in _SLOW_CACHE[key]
                if b["team"] == s.team and ADV_PLANT.match(b["d"]))
    return xs[0][1] if xs and xs[0][2] > 0 else None


_MATCH_DIRS: dict = {}


def anomalous_seat(s: Seat):
    """His 11-14: an anomaly detector -- "when all of a sudden our AI acts dramatically different from the way it
    normally acts". 1 when any feature of the seat sits >= 5 robust deviations from the release's normal play in the
    same regime (tools/anomaly.py), else 0; None without a baseline."""
    import anomaly
    res = json.loads((Path(_MATCH_DIRS[s.match]) / "result.json").read_text())
    n = anomaly.seat_anomalies(res, s.team, s.stats)
    return None if n < 0 else (1.0 if n > 0 else 0.0)


def runs_turned_back(s: Seat):
    """His 11-14: the bombers "are met by the enemy fighters and then we turn around and we just run ... dying to
    enemy fighters". Bomber runs recalled with survivors before any reached the cell (`apex: air run end arrived=0
    left=N/..` with N > 0; a wave shot down on the way in is a wiped run, not a retreat). None for a build that does not
    log the line (11-14 on), so it never compares against a silent release."""
    ends = s.lines["air run end"]
    if not ends:
        return None
    return float(sum(1 for _f, b in ends if "arrived=0" in b and not re.search(r"left=0/", b)))


def no_t2_by_20(s: Seat):
    """The T2 checks skip a seat that never reaches T2, so a change that stops T2 would pass them. 1 when the seat
    stood past minute 20 with no T2, else 0."""
    if not s.stats or s.stats[-1]["frame"] < 20 * 1800:
        return None
    return 0.0 if any(0 < r.get("techFrame", -1) <= 20 * 1800 for r in s.stats) else 1.0


def lone_t2_minutes(s: Seat):
    """His 11-14: a seat with a T2 air plant "has only one T2 con. Just one." Minutes from two minutes after T2 with at
    most one advanced constructor standing WHILE an advanced plant stands to make more (pkg3-rc-A9501 t0: one from
    minute 14 to 30, no moho finished; rc5's three worst seats had lost every advanced plant first, a lost fight)."""
    tech = next((r["techFrame"] for r in s.stats if r.get("techFrame", -1) > 0), None)
    if tech is None:
        return None
    ev = sorted([(f, 1) for f, b in s.lines["latency "] if ADV_PLANT_DONE.search(b)]
                + [(f, -1) for f, b in s.lines["unit-destroyed "] if ADV_PLANT_DIED.search(b)])
    def standing(frame):
        return sum(d for f, d in ev if f <= frame)
    return 2.0 * sum(1 for r in s.stats if r["frame"] >= tech + 2 * 1800 and r.get("conT2", 0) <= 1
                     and standing(r["frame"]) > 0)


ADV_PLANT_DONE = re.compile(r"latency (arm|cor|leg)a(lab|vp|ap|sy) done=")
ADV_PLANT_DIED = re.compile(r"unit-destroyed (arm|cor|leg)a(lab|vp|ap|sy) ")


DM_STAT = re.compile(r"target=[\d.]+->([\d.]+) have=([\d.]+)")
STRUCT_DIED = re.compile(r"unit-destroyed (\w+) .*?frame=(\d+) .*?cost=([\d.]+) fwd=(-?[\d.]+) .*?built=1 mob=0")


def covered_loss_rate(s: Seat):
    """His 11-15 hosted 4v4: "our base is just dying to spam ... completely predictable", while the defence pricer read
    the stream as one arrival and held its target under what stood (t4: 0 of 63 tower bids won). Metal of our finished
    structures the ENEMY destroyed on our side of the map (forward fraction < 0.5), per minute the pricer read its
    defence as enough. 11-18: the per-game total counted our own reclaims and cancelled frames, and grew with the time
    spent covered (v0.5.17 85 covered minutes vs v0.5.16's 48 over rc17+rc19), so a bot that met its target more often
    read worse: 3.6k vs 1.8k a game, while per covered minute it lost 743 vs 1,011. None under 2 covered minutes."""
    if not s.lines["defmeasured-stat "]:
        return None
    events = sorted([(f, 0, b) for f, b in s.lines["defmeasured-stat "]] + [(f, 1, b) for f, b in s.lines["unit-destroyed "]])
    covered, last, cov_f, lost = False, None, 0, 0.0
    for f, kind, body in events:
        if kind == 0:
            m = DM_STAT.search(body)
            if m:
                if covered and last is not None:
                    cov_f += f - last
                last = f
                covered = float(m.group(2)) >= float(m.group(1)) > 0.0
        elif covered:
            m = STRUCT_DIED.search(body)
            if m and float(m.group(4)) < 0.5:
                u, fr = m.group(1), int(m.group(2))
                if any((fr + d, u) in s.foe_deaths for d in range(-5, 6)):
                    lost += float(m.group(3))
    return None if cov_f < 2 * 1800 else lost / (cov_f / 1800.0)


def defence_short_minutes(s: Seat):
    """11-28, hosted games: after the outer defences fall no new ones go up nearer the base, while the enemy keeps
    killing buildings there (seat 14: defence wanted 14k-53k from minute 32, standing 3-8k and then none; seat 8:
    wanted 9.5k, standing 715). Minutes the defence stood under half of what the pricer itself asked for, counted
    only in spans where the enemy destroyed a finished structure of ours on our half, as a share of the game."""
    if not s.lines["defmeasured-stat "]:
        return None
    events = sorted([(f, 0, b) for f, b in s.lines["defmeasured-stat "]] + [(f, 1, b) for f, b in s.lines["unit-destroyed "]])
    short, last, first, end, hit, bad = False, None, None, 0, False, 0
    for f, kind, body in events:
        if kind == 0:
            m = DM_STAT.search(body)
            if not m:
                continue
            if short and hit and last is not None:
                bad += f - last
            first = f if first is None else first
            last, end, hit = f, f, False
            short = float(m.group(1)) > 0.0 and float(m.group(2)) < 0.5 * float(m.group(1))
        elif short:
            m = STRUCT_DIED.search(body)
            if m and float(m.group(4)) < 0.5:
                u, fr = m.group(1), int(m.group(2))
                if any((fr + d, u) in s.foe_deaths for d in range(-5, 6)):
                    hit = True
    if first is None or end - first < 5 * 1800:
        return None
    return bad / float(end - first)


def army_at_t2_start_neg(s: Seat):
    """11-28 hosted games with scavengers: seats go for the advanced lab with almost no army and die to an early
    push, or lose the map and play from behind (7 of 8 seats ordered the lab by minute 5 with 258-1,405 metal of
    army; one stood at 129 metal of army at minute 8). The lab's metal is army not made; the economy seat may go
    early, the others hold ground first. Standing army metal when the first advanced lab was started, negated so
    lower is worse; None for a seat that never started one."""
    if eco_seat(s):
        return None
    start = max((r.get("techStart", -1) for r in s.stats), default=-1)
    if start <= 0:
        return None
    rows = [r for r in s.stats if r["frame"] <= start + 1800]
    if not rows:
        return None
    return -float(rows[-1].get("armyReal", 0.0))


def eco_seat(s: Seat):
    """The seat plays the economy role (it logs ecoseat-stat with strict=1); going up early is its job."""
    return any("strict=1" in b for _f, b in s.lines["ecoseat-stat "])


def t2_start_minute_neg(s: Seat):
    """11-28, his ask for an 8v8 validation: seats that do not play the economy role must not go for the advanced
    lab early; their job is army and ground. The minute a non-economy seat started its first advanced lab,
    negated so earlier is worse; None for the economy seat and for a seat that never started one."""
    if eco_seat(s):
        return None
    start = max((r.get("techStart", -1) for r in s.stats), default=-1)
    return None if start <= 0 else -start / 1800.0


OLDEST = re.compile(r"facqueue lines=.* oldest=(\d+)s")


def oldest_order_minutes(s: Seat):
    """His 11-14 "only one T2 con. Just one.": a plant order still waiting to be built, longest in the game. Each new
    batch used to jump the queued ones, so on a busy lab a T2 con order waited for ever (rc3-rc2-A9504 t1, 12.8 min on)
    and the floor, counting it pending, ordered no other. None for a build that does not log the age (before 11-15)."""
    ages = [int(m.group(1)) for _f, b in s.lines["facqueue lines="] for m in [OLDEST.search(b)] if m]
    return max(ages) / 60.0 if ages else None


ADV_CON = re.compile(r"exec t=\d+ (arm|cor|leg)(ack|acv|aca|acsub) #\d+ super:")


def supers_before_upgrades(s: Seat):
    """His 11-14: the first T2 con "should be upgrading our metal extractors", 1x to 4x income. Strategic builds
    (silo, anti-nuke, long-range gun, gantry) ordered to advanced constructors before the 4th advanced extractor
    finished (rc2-cm2-C9502 t0: the first T2 con took an anti-nuke at v=2.4 over an upgrade at v=52.8)."""
    tech = next((r["techFrame"] for r in s.stats if r.get("techFrame", -1) > 0), None)
    if tech is None:
        return None
    done = sorted(f for f, b in s.lines["latency "] if MOHO_DONE.search(b) and f >= tech)
    four = done[3] if len(done) >= 4 else 10 ** 9
    return sum(1 for f, b in s.lines["exec t="] if f < four and ADV_CON.search(b))


GANT_DECIDE = re.compile(r"decide t=\d+ \S+ #\d+ -> super/super:(armshltx|corgant|leggant)\b")
ADV_COPY_DECIDE = re.compile(r"decide t=\d+ \S+ #\d+ -> produce/plant:(arm|cor|leg)a(lab|vp)\b")
PROD_LINE = re.compile(r"\[BARAI_PROD\] team=(\d+) .*?frame=(\d+) .*?unit=(\w+) .*?fac=(\w+)")
PROD_COST = re.compile(r" cost=([\d.]+) ")
T1_LAB = {"armlab", "armvp", "corlab", "corvp", "leglab", "legvp"}
BUILDER_UNIT = re.compile(r"^(arm|cor|leg)(ck|cv|ca|ch|cs|necro|rectr|rezbot|beaver|muskrat|otter|mlv)$")


def _end_frame(s: Seat):
    return s.stats[-1]["frame"] if s.stats else None


def adv_copies_before_gantry(s: Seat):
    """His 12-09 watch games: a second and third T2 bot lab went up before any gantry, bought by T1 constructors that
    cannot build one. Advanced-lab copies (plant elections, not the tech unlock) ordered before the first gantry
    order; to the game's end when no gantry was ordered. Seats whose game ended before minute 15 are skipped."""
    end = _end_frame(s)
    if end is None or end < 15 * 1800:
        return None
    g = next((f for f, b in s.lines["decide t="] if GANT_DECIDE.search(b)), end)
    return sum(1 for f, b in s.lines["decide t="] if f < g and ADV_COPY_DECIDE.search(b))


def gantry_order_minute(s: Seat):
    """His 12-09: rich games should see the gantry early; a Juggernaut can reach our base before we have one. Minute
    of the first gantry order, the game's end when none came. Seats whose game ended before minute 15 are skipped."""
    end = _end_frame(s)
    if end is None or end < 15 * 1800:
        return None
    g = next((f for f, b in s.lines["decide t="] if GANT_DECIDE.search(b)), end)
    return g / 1800.0


def ground_cleared_abandoned(s: Seat):
    """His 12-09: no gantry site found while T2 lab sites were plentiful; three times ground was cleared (solars,
    nanos, a radar) and the gantry then did not fit. Plots dropped after clearing."""
    return sum(1 for _f, b in s.lines["plot-drop "] if "cleared-no-fit" in b)


def t1_lab_army_share_neg(s: Seat):
    """His 12-09: spam does not keep coming; after minute 9 the T1 labs made constructors and rez bots. Share of
    the T1 land labs' output from minute 10 that is not a builder ([BARAI_PROD]; the spam line's orders print no
    decide line), negated so lower is better. None with under 10 such units."""
    n = army = 0
    for f, u, fac in s.built:
        if f < 10 * 1800 or fac not in T1_LAB:
            continue
        n += 1
        if not BUILDER_UNIT.match(u):
            army += 1
    return -(army / n) if n >= 10 else None


def early_army_metal_per_unit(s: Seat):
    """The first army from the basic lab comes as a few dear units instead of many cheap ones: a 270-metal Centurion
    second where four or five Pawns or a dozen Ticks would cover more of the base, and its energy cost two
    extractors. Mean metal per army unit from T1 land labs in the first 8 minutes ([BARAI_PROD]). None with under 4."""
    c = [s.cost.get(u, 0.0) for f, u, fac in s.built
         if f < 8 * 1800 and fac in T1_LAB and not BUILDER_UNIT.match(u)]
    c = [x for x in c if x > 0]
    return sum(c) / len(c) if len(c) >= 4 else None


def lab_one_kind_run(s: Seat):
    """12-15: a lab asked for both constructors and army splits its output between them, rather than making one
    kind until the other's rule lets go (Comet +50: six army units in a row at minutes 1.7-3.5 while the planner
    asked for 9-18 constructors and held 2). Longest run of one kind (builder or army) from one T1 land lab in the
    first 10 minutes ([BARAI_PROD]). None with under 6 such units."""
    runs: dict[str, tuple[bool, int]] = {}
    best = n = 0
    for f, u, fac in sorted(s.built):
        if f >= 10 * 1800 or fac not in T1_LAB:
            continue
        n += 1
        kind = bool(BUILDER_UNIT.match(u))
        prev = runs.get(fac)
        run = prev[1] + 1 if prev and prev[0] == kind else 1
        runs[fac] = (kind, run)
        best = max(best, run)
    return best if n >= 6 else None


def mex_at_4_neg(s: Seat):
    """12-15 watch game, Red Comet: the commander left the extractors beside its start half-built for solars and the
    second extractor stood at minute 3 while income sat at 4. Basic extractors standing at minute 4 (the building
    snapshot), negated so lower is better."""
    if not s.bld_snaps:
        return None
    f = min(s.bld_snaps, key=lambda k: abs(k - 4 * 1800))
    if abs(f - 4 * 1800) > 900:
        return None
    return -float(sum(1 for n, _x, _z in s.bld_snaps[f] if BASIC_MEX.match(n)))


def cons_peak(s: Seat):
    """His 11-14 randomizer game: 143-232 constructors a seat and no army. Most constructors standing at once, per the
    seat's best metal income, as a log so the margin is a ratio (his 11-15: a bigger economy with the same army share
    is not this failure; rc5+rc6 121 vs 106 cons on 17% more income)."""
    cons = max((int(r.get("conT1", 0) + r.get("conT2", 0)) for r in s.stats), default=0)
    inc = max((r.get("mInc", 0) for r in s.stats), default=0)
    return math.log(cons / inc) if cons > 0 and inc > 0 else None


REZ_BOT = re.compile(r"^(armrectr|cornecro|legrezbot|armrecl|correcl|legrezsub|legnavyrezsub)$")


def constructors_standing_late(s: Seat):
    """12-26, a v0.5.29 online game: 150-200 constructors stood on three of five seats, where a player keeps about ten.
    Mean constructors standing from minute 20, resurrection bots not counted (conT1 on the stats line counts them)."""
    late = [sum(not REZ_BOT.match(u) for u in us) for f, us in s.con_snaps.items() if f >= 36000]
    return sum(late) / len(late) if late else None


def _stalled_share(s: Seat, key: str):
    rows = [r for r in s.stats if r["frame"] >= 5 * 1800 and "resSamp" in r]
    if len(rows) < 2:
        return None
    n = rows[-1]["resSamp"] - rows[0]["resSamp"]
    return (rows[-1].get(key, 0) - rows[0].get(key, 0)) / n if n > 0 else None


def energy_stalled_share(s: Seat):
    """11-29, a player's report he confirmed as a long-standing fault: the AI starts more than its economy carries,
    runs out of energy, and production stops for minutes while several generators go up at once. Share of the game
    from minute 5 on in which builders asked for more energy than they got (v0.5.23 vs v0.5.18, 12 games: 0.33 and
    0.53 of minutes 10-15, 0.49 and 0.56 of minutes 15-20)."""
    return _stalled_share(s, "eStall")


def opening_energy_stalled_share(s: Seat):
    """12-13, his watch game on Carrot Mountains: the commander set down a lab and two extractors (950 and 500 energy
    each against a 1,000 bank), ran out of energy, then built a wind turbine that itself costs energy, while a solar
    needs none to build. Share of the first 4 minutes in which builders asked for more energy than they got (that
    build: 0.58, v0.5.28 0.03)."""
    rows = [r for r in s.stats if r["frame"] <= 4 * 1800 and "resSamp" in r]
    if not rows or rows[-1]["frame"] < 4 * 1800 or rows[-1]["resSamp"] <= 0:
        return None
    return rows[-1].get("eStall", 0) / rows[-1]["resSamp"]


def metal_stalled_share(s: Seat):
    """The same report for metal: share of the game from minute 5 on in which builders asked for more metal than
    they got."""
    return _stalled_share(s, "mStall")


def income_at_20(s: Seat):
    """His eco target (memory eco-target-750): metal income at minute 20. Negative log, so lower is better and the
    margin is a ratio (0.15 ~ 14% below the release's median seat). None for a seat gone before minute 20."""
    rows = [r for r in s.stats if r["frame"] <= 36060]
    if not rows or rows[-1]["frame"] < 35000 or rows[-1].get("mInc", 0) <= 0:
        return None
    return -math.log(rows[-1]["mInc"])


def army_share(s: Seat):
    """His 11-14: "have an army that is capable of fighting". Share of all metal built that went to army, at the end
    (lower is worse, so negated)."""
    if not s.stats or s.stats[-1].get("mBuiltReal", 0) <= 0:
        return None
    return -s.stats[-1].get("mArmy", 0) / s.stats[-1]["mBuiltReal"]


_UNIT_KIND: dict[str, tuple[bool, bool, bool]] = {}
WEAPON_BLOCK = re.compile(r"\n\t\t\t(\w+) = \{(.*?)\n\t\t\t\},", re.S)


def unit_kind(name: str) -> tuple[bool, bool, bool]:
    """(ship, aircraft, every weapon fires only into water), read from the game's own unit files."""
    if not _UNIT_KIND:
        import bar_env
        for f in (bar_env.load().game_sdd / "units").rglob("*.lua"):
            txt = f.read_text(encoding="utf-8", errors="replace")
            path = str(f.parent).lower()
            wd = txt.lower().split("weapondefs", 1)
            blocks = [b for _n, b in WEAPON_BLOCK.findall(wd[1])] if len(wd) > 1 else []
            armed = [b for b in blocks if "damage" in b]
            wet = bool(armed) and all(re.search(r"waterweapon\s*=\s*true", b) for b in armed)
            flies = bool(re.search(r"\bcanfly\s*=\s*true", txt, re.I))
            _UNIT_KIND[f.stem.lower()] = ("ship" in path or "seaplane" in path, flies, wet)
    return _UNIT_KIND.get(name, (False, False, False))


def _built(r: dict) -> dict[str, float]:
    out: dict[str, float] = {}
    for key in ("allBuilt", "cheapBuilt"):
        for it in (r.get(key) or "").split(","):
            n, _, v = it.partition(":")
            if v:
                out[n] = float(v)
    return out


def no_water_weapons_vs_ships(s: Seat):
    """Units whose weapons fire only into water (torpedo bombers, submarines, torpedo launchers) are built when the
    enemy fields ships. Share of the seat's army metal that went to mobile ones (negated, so lower is better); None
    when the other side built under 1,000 metal of ships. The hosted v0.5.23 built 0-0.07 on water maps."""
    if not s.stats or not s.foes:
        return None
    fleet = sum(v for o in s.foes if o.stats for n, v in _built(o.stats[-1]).items() if unit_kind(n)[0])
    army = s.stats[-1].get("mArmy", 0)
    if fleet < 1000 or army <= 0:
        return None
    return -sum(v for n, v in _built(s.stats[-1]).items() if unit_kind(n)[2] and (unit_kind(n)[0] or unit_kind(n)[1])) / army


def air_stops_late(s: Seat):
    """A seat that built aircraft early keeps building them as its economy grows. 1 when the seat built 500+ metal of
    armed aircraft in the first half of a 20+ minute game and none in the last third, else 0."""
    if not s.stats or s.stats[-1]["frame"] < 20 * 1800:
        return None
    end = s.stats[-1]["frame"]
    def air(frame):
        rows = [r for r in s.stats if r["frame"] <= frame]
        return sum(v for n, v in _built(rows[-1]).items() if unit_kind(n)[1] and not n.endswith(("ca", "aca", "csa"))) if rows else 0.0
    if air(end / 2) < 500:
        return None
    return 1.0 if air(end) - air(end * 2 / 3) <= 0 else 0.0


TECH_DECIDE = re.compile(r"exec t=\d+ \w+ #\d+ tech:")


def air_idle_late_minutes(s: Seat):
    """12-03: aircraft that cannot reach the other side's economy through its anti-air strike what they can reach,
    their front line, instead of standing at home for the rest of the game. For a seat that built 2,000+ metal of
    armed aircraft in a 25+ minute game: the longest stretch after minute 15, in minutes, with no bomber run scored
    and no gunship launch."""
    if not s.stats or s.stats[-1]["frame"] < 25 * 1800:
        return None
    end = s.stats[-1]["frame"]
    air = sum(v for n, v in _built(s.stats[-1]).items() if unit_kind(n)[1] and not n.endswith(("ca", "aca", "csa")))
    if air < 2000:
        return None
    marks = sorted(f for key in ("air run scored", "nnair-go gunships") for f, _b in s.lines[key] if f >= 15 * 1800)
    edges = [15 * 1800] + marks + [end]
    return max(b - a for a, b in zip(edges, edges[1:])) / 1800.0


def own_adv_lab_early(s: Seat):
    """On a team of three or more, the seats do not all start their own advanced lab early: the team keeps making army
    while one lab serves it. 1 when this seat ordered an advanced lab before minute 8, else 0; None outside team games
    and in games shorter than 8 minutes."""
    if len(s.foes) < 3 or not s.stats or s.stats[-1]["frame"] < 8 * 1800:
        return None
    return 1.0 if any(f < 8 * 1800 and TECH_DECIDE.match(b) for f, b in s.lines["exec t="]) else 0.0


AIR_PLANT_DECIDE = re.compile(r"exec t=\d+ \w+ #\d+ (?:plant|tech):(?:arm|cor|leg)ap\b")
FOE_AIR = re.compile(r"foeAir=(\d+)")


def air_plant_early(s: Seat):
    """A seat does not put up an air plant in the opening while no enemy aircraft has been seen: that metal and build
    time are ground army and ground taken. 1 when this seat ordered a basic air plant before minute 8 with no enemy
    air seen up to then, else 0; None in games shorter than 8 minutes."""
    if not s.stats or s.stats[-1]["frame"] < 8 * 1800:
        return None
    first = min((f for f, b in s.lines["exec t="] if f < 8 * 1800 and AIR_PLANT_DECIDE.match(b)), default=None)
    if first is None:
        return 0.0
    seen = any(f <= first and (m := FOE_AIR.search(b)) and int(m.group(1)) > 0 for f, b in s.lines["airevery-stat "])
    return 0.0 if seen else 1.0


AIR_BEAT = re.compile(r"air \d+/\d+ bombers.*plants=(\d+),(\d+) cons=(\d+) want=(\S+)")


def adv_air_plant_wanted_unbuilt(s: Seat):
    """A seat whose air wants the advanced air plant gets one while it has an air constructor to build it, instead of
    flying basic bombers for the rest of the game. The longest run, in minutes, of the air heartbeat naming the advanced
    air plant as wanted with an air constructor alive and no advanced air plant standing; None if never wanted."""
    run, best, start, wanted = 0.0, 0.0, None, False
    for f, b in s.lines["air "]:
        m = AIR_BEAT.match(b)
        if not m:
            continue
        on = m.group(4).endswith("aap") and int(m.group(3)) > 0 and int(m.group(2)) == 0
        wanted |= m.group(4).endswith("aap")
        if on and start is None:
            start = f
        elif not on and start is not None:
            best, start = max(best, (f - start) / 1800.0), None
        if start is not None:
            run = (f - start) / 1800.0
    if not wanted:
        return None
    return max(best, run if start is not None else 0.0)


PLANT_DECIDE = re.compile(r"exec t=\d+ \w+ #\d+ plant:\w+")
METAL_CUR = re.compile(r"metal cur=(\d+)/(\d+) inc=([\d.]+) pull=([\d.]+)")


def plant_while_broke(s: Seat):
    """A seat does not start another factory while it has no metal for it. Counts this seat's factory orders after
    minute 2 placed while its metal bank was under a tenth of storage and it was already spending more than its
    income (the seat's last metal reading before the order); None when the seat logged no metal readings."""
    cur = [(f, m) for f, b in s.lines["metal cur="] if (m := METAL_CUR.search(b))]
    if not cur:
        return None
    n = 0
    for f, b in s.lines["exec t="]:
        if f < 2 * 1800 or not PLANT_DECIDE.match(b):
            continue
        last = None
        for cf, m in cur:
            if cf > f:
                break
            last = m
        if last is None:
            continue
        bank, stor, inc, pull = (float(last.group(i)) for i in (1, 2, 3, 4))
        if stor > 0 and bank < 0.1 * stor and pull > inc:
            n += 1
    return float(n)


_UNIT_METAL: dict[str, float] = {}
CALIB_BUILD = re.compile(r"calib-build t=\d+ def=(\w+) .*?actual=(\d+)")


def _unit_metal(name: str) -> float:
    if not _UNIT_METAL:
        import bar_env
        for f in (bar_env.load().game_sdd / "units").rglob("*.lua"):
            m = re.search(r"metalcost\s*=\s*([\d.]+)", f.read_text(encoding="utf-8", errors="replace"))
            _UNIT_METAL[f.stem.lower()] = float(m[1]) if m else 0.0
    return _UNIT_METAL.get(name, 0.0)


_ONE_WAY_AIR: set[str] = set()


def one_way_aircraft_share(s: Seat):
    """A seat does not put a large part of its army metal into aircraft that destroy themselves to attack while those
    aircraft return little: its own kill record credits them nothing, so no price holds them back. Share of the
    seat's army metal built that went to such aircraft; None when it built no army."""
    if not _ONE_WAY_AIR:
        import bar_env
        for f in (bar_env.load().game_sdd / "units").rglob("*.lua"):
            t = f.read_text(encoding="utf-8", errors="replace").lower()
            if re.search(r"canfly\s*=\s*true", t) and re.search(r"selfdestructcountdown\s*=\s*0\b", t) \
                    and "buildoptions" not in t:
                _ONE_WAY_AIR.add(f.stem.lower())
        _ONE_WAY_AIR.add("")
    if not s.stats:
        return None
    built = _built(s.stats[-1])
    army = sum(v for n, v in built.items() if _unit_army(n))
    if army <= 0:
        return None
    return sum(v for n, v in built.items() if n in _ONE_WAY_AIR) / army


PRODRANK_CAND = re.compile(r" (\w+)=[\d.]+\((?:g[\d.]+,)?p([\d.]+),")


def armed_units_priced_powerless(s: Seat):
    """Every armed unit a factory can build is priced on the damage it does: none reads as having no combat power, or
    it can never win an order however well it fights. Counts the armed unit types this seat's factories priced with
    zero power on every pricing of the game; None when the seat logged no factory pricing."""
    seen: dict[str, float] = {}
    for _f, b in s.lines["prodrank fac="]:
        for n, p in PRODRANK_CAND.findall(b):
            seen[n] = max(seen.get(n, 0.0), float(p))
    if not seen:
        return None
    return float(sum(1 for n, p in seen.items() if p == 0.0 and _unit_army(n)))


_UNIT_ARMY: dict[str, bool] = {}


def _unit_army(name: str) -> bool:
    if not _UNIT_ARMY:
        import bar_env
        for f in (bar_env.load().game_sdd / "units").rglob("*.lua"):
            t = f.read_text(encoding="utf-8", errors="replace").lower()
            sp = re.search(r"\bspeed\s*=\s*([\d.]+)", t)
            _UNIT_ARMY[f.stem.lower()] = bool(sp and float(sp[1]) > 0 and "weapondefs" in t and "buildoptions" not in t)
    return _UNIT_ARMY.get(name, False)


_TOP_TIER: set[str] = set()


def _top_tier() -> set[str]:
    """Armed mobile units only the deepest plants of a commander's own tree make. Plant depth is counted down the
    build tree from each mobile builder nothing builds (a commander): a plant it builds is 1, a plant built by a unit
    of a depth-k plant is k+1. Each tree has its own deepest level."""
    if _TOP_TIER:
        return _TOP_TIER
    import bar_env
    opts: dict[str, list[str]] = {}
    mobile: dict[str, bool] = {}
    for f in (bar_env.load().game_sdd / "units").rglob("*.lua"):
        t = f.read_text(encoding="utf-8", errors="replace").lower()
        b = re.search(r"buildoptions\s*=\s*\{([^}]*)\}", t)
        opts[f.stem.lower()] = re.findall(r'"(\w+)"', b[1]) if b else []
        sp = re.search(r"\bspeed\s*=\s*([\d.]+)", t)
        mobile[f.stem.lower()] = bool(sp and float(sp[1]) > 0)
    built = {o for v in opts.values() for o in v}
    def plant(u):
        return not mobile.get(u) and bool(opts.get(u))
    made_at: dict[str, int] = {}
    reach: dict[str, set[str]] = {}
    for root in [u for u, v in opts.items() if v and mobile.get(u) and u not in built and any(plant(o) for o in v)]:
        dist = {root: 0}
        q = collections.deque([root])
        while q:
            u = q.popleft()
            for o in opts.get(u, []):
                if o not in opts:
                    continue
                w = 1 if (not mobile.get(o) and opts[o]) else 0
                if dist[u] + w < dist.get(o, 1 << 30):
                    dist[o] = dist[u] + w
                    q.appendleft(o) if w == 0 else q.append(o)
        reach[root] = set(dist)
        for p, d in dist.items():
            if plant(p):
                for o in opts[p]:
                    if _unit_army(o):
                        made_at[o] = min(made_at.get(o, d), d)
    for root, seen in reach.items():
        mine = {u: d for u, d in made_at.items() if u in seen}
        top = max(mine.values(), default=0)
        if top >= 3:
            _TOP_TIER.update(u for u, d in mine.items() if d == top)
    return _TOP_TIER


def heavy_army_idle_minutes(s: Seat):
    """12-04: late in a game a group of the heaviest units stands in one spot doing nothing. For a seat holding 5,000+
    metal of armed mobile units that only the deepest plants make: the longest stretch, in minutes, in which the
    centroid of those units stays within 300 elmos of where the stretch began while none of them fires and no enemy
    army unit is within 1,500 elmos of any of them, counted outside 1,500 elmos of the seat's start, and inside it too
    while the game runs (a base group standing at home while the enemy lives is the same idleness). None when the seat
    never held 5,000 metal of them."""
    if not s.army_snaps:
        return None
    top = _top_tier()
    foe_snaps = [o.army_snaps for o in s.foes]
    best = 0
    run_start = run_at = None
    held = False
    for f in sorted(s.army_snaps):
        units = [(x, z, fired, s.cost.get(s.army_def.get(u, ""), 0.0) or _unit_metal(s.army_def.get(u, "")))
                 for u, x, z, fired in s.army_snaps[f] if s.army_def.get(u, "") in top]
        metal = sum(m for *_r, m in units)
        if metal < 5000:
            run_start = None
            continue
        held = True
        cx = sum(x * m for x, _z, _f, m in units) / metal
        cz = sum(z * m for _x, z, _f, m in units) / metal
        foes = [(x, z) for snaps in foe_snaps for _u, x, z, _fd in snaps.get(f, [])]
        contact = any(fired for _x, _z, fired, _m in units) or any(
            (x - fx) ** 2 + (z - fz) ** 2 <= 1500 ** 2 for x, z, _f, _m in units for fx, fz in foes)
        if contact or run_start is None or (cx - run_at[0]) ** 2 + (cz - run_at[1]) ** 2 > 300 ** 2:
            run_start, run_at = (None, None) if contact else (f, (cx, cz))
            continue
        best = max(best, f - run_start)
    return best / 1800.0 if held else None


def armed_air_home_minutes(s: Seat):
    """12-10: armed aircraft the seat built are used, not kept at home for the game: 18 heavy gunships stood in the base
    through minute 38. For a seat holding 2,000+ metal of armed aircraft within 2,000 elmos of its start: the longest
    stretch, in minutes, in which that much stands there with none of it firing and no enemy army unit within 1,500
    elmos of any of it. None when the seat never held that much at home."""
    if s.start is None or not s.army_snaps:
        return None
    foe_snaps = [o.army_snaps for o in s.foes]
    best = 0
    run_start = None
    held = False
    for f in sorted(s.army_snaps):
        home = []
        for u, x, z, fired in s.army_snaps[f]:
            name = s.army_def.get(u, "")
            if not unit_kind(name)[1] or (x - s.start[0]) ** 2 + (z - s.start[1]) ** 2 > 2000 ** 2:
                continue
            home.append((x, z, fired, s.cost.get(name, 0.0) or _unit_metal(name)))
        if sum(m for *_r, m in home) < 2000:
            run_start = None
            continue
        held = True
        foes = [(x, z) for snaps in foe_snaps for _u, x, z, _fd in snaps.get(f, [])]
        contact = any(fired for _x, _z, fired, _m in home) or any(
            (x - fx) ** 2 + (z - fz) ** 2 <= 1500 ** 2 for x, z, _f, _m in home for fx, fz in foes)
        if contact:
            run_start = None
            continue
        if run_start is None:
            run_start = f
        best = max(best, f - run_start)
    return best / 1800.0 if held else None


def one_type_army_share(s: Seat):
    """12-02: the army is made of the units that answer what the other side fields, not of one unit whatever they
    have. The largest single unit type's share of the metal this seat put into armed mobile units, at the end of
    its game; None under 2,000 metal of army built."""
    if not s.stats:
        return None
    by: dict[str, float] = {}
    for key in ("allBuilt", "cheapBuilt"):
        for part in str(s.stats[-1].get(key, "") or "").split(","):
            name, _, metal = part.partition(":")
            if metal.replace(".", "").isdigit() and _unit_army(name):
                by[name] = by.get(name, 0.0) + float(metal)
    total = sum(by.values())
    return max(by.values()) / total if total >= 2000 else None


def large_sites_open_s(s: Seat):
    """12-02: a seat puts its metal into one large building at a time, not into several that each then take several
    times as long. Metal cost of the buildings of 400+ metal under construction at once, in seconds of the seat's
    income, mean over the samples from minute 5. Counts buildings that were finished, from start of work to finish."""
    sites = []
    for f, b in s.lines["calib-build "]:
        m = CALIB_BUILD.match(b)
        if m and _unit_metal(m[1]) >= 400:
            sites.append((f - int(m[2]) * 30, f, _unit_metal(m[1])))
    rows = [r for r in s.stats if r["frame"] >= 5 * 1800 and float(r.get("mInc", 0) or 0) > 0]
    if len(rows) < 5:
        return None
    return statistics.mean(sum(c for a, e, c in sites if a <= r["frame"] <= e) / float(r["mInc"]) for r in rows)


def bank_held_2_15(s: Seat):
    """The guard on pricing a start against keeping its metal: the economy must keep compounding, so metal sitting in
    the bank while hands could be building is a failure of its own. Mean metal banked, minutes 2 to 15."""
    bank = [float(m[1]) for f, b in s.lines["metal cur="]
            if 2 * 1800 <= f <= 15 * 1800 and (m := re.match(r"metal cur=([\d.]+)", b))]
    return statistics.mean(bank) if len(bank) >= 5 else None


def unpaid_duplicate_sites(s: Seat):
    """12-04: a seat with no metal starts several of the same costly building at once, and does it most while its
    base is under attack. Times a new site of a 400+ metal building was opened while another of the same building
    was still unfinished and the metal bank held less than one of them, per 10 minutes of game."""
    bank = [(f, float(m[1])) for f, b in s.lines["metal cur="] if (m := re.match(r"metal cur=([\d.]+)", b))]
    if len(bank) < 5 or not s.stats:
        return None
    n, i = 0, 0
    for f, b in s.lines["request new "]:
        m = re.match(r"request new (\w+) inFlight=(\d+)", b)
        if not m or int(m[2]) < 2:
            continue
        cost = _unit_metal(m[1])
        if cost < 400:
            continue
        while i + 1 < len(bank) and bank[i + 1][0] <= f:
            i += 1
        if bank[i][1] < cost:
            n += 1
    return n * 18000.0 / max(s.stats[-1]["frame"], 18000)


LONG_GUNS = ("armbrtha", "corint", "leglrpc")


def long_guns_after_first_neg(s: Seat):
    """A seat that finished one long-range cannon with 8+ minutes left to play builds more of them. Cannons finished
    after the first (negated); None when the seat built none or its first came in the last 8 minutes."""
    first = None
    for r in s.stats:
        m = sum(v for n, v in _built(r).items() if n in LONG_GUNS)
        if m > 0:
            first = (r["frame"], m)
            break
    if not first or s.stats[-1]["frame"] - first[0] < 8 * 1800:
        return None
    end = sum(v for n, v in _built(s.stats[-1]).items() if n in LONG_GUNS)
    return -(end / first[1] - 1.0)


STANDOUT = re.compile(r"standout t=\d+ (\w+) ")


_GROUND_RANGE: dict[str, float] = {}
_FLIES: set[str] = set()


def _ground_range(name: str) -> float:
    """A unit's longest weapon that hurts ground units (the standard armour class), from runtime/armynet/defs.json."""
    if not _GROUND_RANGE:
        d = json.loads((REPO / "runtime" / "armynet" / "defs.json").read_text(encoding="utf-8"))
        ia = int(d["armor"].get("standard", d["armor"].get("default", 0)))
        for n, u in d["units"].items():
            _GROUND_RANGE[n] = max((float(w.get("range", 0)) for w in u.get("weapons", [])
                                    if not w.get("interceptor") and len(w.get("damages", [])) > ia
                                    and float(w["damages"][ia]) > 1.0), default=0.0)
            if u.get("fly"):
                _FLIES.add(n)
    return _GROUND_RANGE.get(name, 0.0)


def lost_to_outranged(s: Seat):
    """Design (m) (12-05): our units walk into the reach of things they outrange and die there, snipers and artillery
    lost to units and turrets they could have shot from out of reach. Metal of our finished mobile ground units (not
    the commander) killed by an enemy ground unit or turret whose longest ground weapon is shorter than theirs, per 10
    minutes played."""
    if not s.stats:
        return None
    mins = s.stats[-1]["frame"] / 1800.0
    if mins < 5:
        return None
    _ground_range("")
    lost = 0.0
    for _f, unit, killer, cost in s.mob_killed:
        if unit.endswith("com") or unit in _FLIES or killer in _FLIES:
            continue
        own = _ground_range(unit)
        if own > 0 and 0 < _ground_range(killer) < own:
            lost += cost
    return lost * 10.0 / mins


def guns_lost_outranged(s: Seat):
    """His 12-21: a defence the enemy can kill from outside its reach only delays them, which is worth little, so guns
    must be priced against the range they field and will field at T2. Metal of our finished ground guns an enemy ground
    unit or turret with a longer ground weapon killed, per 10 minutes played."""
    if not s.stats:
        return None
    mins = s.stats[-1]["frame"] / 1800.0
    if mins < 5:
        return None
    _ground_range("")
    done = set(s.done_deaths)
    lost = 0.0
    for f, unit, killer in s.deaths:
        if (f, unit) not in done or (f, unit) not in s.foe_deaths or killer in _FLIES:
            continue
        if unit not in ADV_GUNS and not unit.endswith(("llt", "lht", "hlt", "hllt", "rl", "pun", "mg", "dtr", "maw", "claw")):
            continue
        own = _ground_range(unit)
        if own > 0 and _ground_range(killer) > own:
            lost += s.cost.get(unit, 0.0)
    return lost * 10.0 / mins


NANO_TURRET = re.compile(r"^(arm|cor|leg)nanotc(t2)?$")


def guns_unrepaired_share(s: Seat):
    """His 12-21: construction turrets behind the guns keep them healed, so an attack cannot slowly kill a defence and
    has to come in large to break through. Share of our standing ground-gun metal with no construction turret within
    its build reach (400 elmos), minutes 10-20, mean over the building snapshots; None with no gun standing."""
    tot = bare = 0.0
    for f in sorted(s.bld_snaps):
        if f < 10 * 1800 or f > 20 * 1800:
            continue
        snap = s.bld_snaps[f]
        nanos = [(x, z) for n, x, z in snap if NANO_TURRET.match(n)]
        for n, x, z in snap:
            if n not in ADV_GUNS and not n.endswith(("llt", "lht", "hlt", "hllt", "rl", "pun", "mg", "dtr", "maw", "claw")):
                continue
            m = s.cost.get(n, 0.0) or _air(n)[3]
            tot += m
            if not any((x - nx) ** 2 + (z - nz) ** 2 <= 400.0 ** 2 for nx, nz in nanos):
                bare += m
    return bare / tot if tot > 0 else None


_AIR: dict[str, tuple[bool, float, float, float]] = {}   # unit -> (flies, ground range, anti-air range, metal)


def _air(name: str) -> tuple[bool, float, float, float]:
    """From runtime/armynet/defs.json: whether it flies, its longest weapon that hurts ground units, its longest
    weapon that can only shoot aircraft, and its metal."""
    if not _AIR:
        d = json.loads((REPO / "runtime" / "armynet" / "defs.json").read_text(encoding="utf-8"))
        ia = int(d["armor"].get("standard", 0))
        for n, u in d["units"].items():
            ws = [w for w in u.get("weapons", []) if not w.get("interceptor")]
            gr = max((float(w["range"]) for w in ws if "vtol" not in w.get("only", [])
                      and len(w.get("damages", [])) > ia and float(w["damages"][ia]) > 1.0), default=0.0)
            aa = max((float(w["range"]) for w in ws if "vtol" in w.get("only", [])), default=0.0)
            _AIR[n] = (bool(u.get("fly")), gr, aa, float(u.get("metal", 0)))
    return _AIR.get(name, (False, 0.0, 0.0, 0.0))


def _striker(n: str) -> bool:
    f, gr, _aa, _m = _air(n)
    return f and gr > 0


def _fighter(n: str) -> bool:
    f, gr, aa, _m = _air(n)
    return f and aa > 0 and gr == 0


def _snap_at(snaps: dict, frame: int):
    """The army snapshot at or just before a frame (snapshots every 10 s)."""
    ks = sorted(snaps)
    i = bisect.bisect_right(ks, frame) - 1
    return snaps[ks[i]] if i >= 0 else []


def _within(x, z, pts, r):
    return any((px - x) ** 2 + (pz - z) ** 2 <= r * r for px, pz in pts)


def air_trade_share(s: Seat):
    """His 12-09 watch game (air flown by the zone model): the planes died to fighters and anti-air having killed
    little. Metal of our finished aircraft that died (an aircraft's killer is rarely named), as a share of that plus
    the enemy metal our aircraft killed (0 = all gain, 1 = all loss). None when our air neither lost nor killed."""
    lost = sum(_air(u)[3] for _f, u in s.done_deaths if _air(u)[0])
    killed = sum(_air(u)[3] for _f, u, k in s.kills if _air(k)[0])
    return lost / (lost + killed) if lost + killed > 0 else None


def air_kills_cheap(s: Seat):
    """His 12-09 watch game: the planes went after cheap small units. Share of our aircraft's kills whose victim was
    worth less metal than the plane that killed it (kills, not attacks: an attack that killed nothing is not seen)."""
    ks = [(u, k) for _f, u, k in s.kills if _striker(k)]
    return sum(1 for u, k in ks if _air(u)[3] < _air(k)[3]) / len(ks) if len(ks) >= 3 else None


def air_wing_at_contact_neg(s: Seat):
    """His 12-09 watch game: planes went in a few at a time, with no massing before a strike. For each of our strike
    aircraft, the first army snapshot in which it fired; the wing is our strike aircraft that fired in that snapshot
    within that plane's own weapon range of it. Median wing size over the seat's first contacts (negated)."""
    seen: set[int] = set()
    sizes = []
    for f in sorted(s.army_snaps):
        firing = [(u, x, z) for u, x, z, fired in s.army_snaps[f] if fired and _striker(s.army_def.get(u, ""))]
        for u, x, z in firing:
            if u in seen:
                continue
            seen.add(u)
            r = _air(s.army_def[u])[1]
            sizes.append(sum(1 for _u, x2, z2 in firing if (x2 - x) ** 2 + (z2 - z) ** 2 <= r * r))
    return -statistics.median(sizes) if len(sizes) >= 3 else None


def air_lost_to_fighters_alone(s: Seat):
    """His 12-09 watch game: the planes died to fighters. Share of our aircraft metal lost while an enemy fighter stood
    within the distance it flies in 10 s (one snapshot) and no fighter of ours stood within that distance. Aircraft
    deaths rarely name the killer, so the fighter is read from the snapshot before the death."""
    tot = bad = 0.0
    for f, x, z, cost, uid in s.mob_deaths:
        if not _air(s.army_def.get(uid, ""))[0]:
            continue
        tot += cost
        foe = [(x2, z2, 10.0 * _air_speed(o.army_def[u2])) for o in s.foes for u2, x2, z2, _fi in
               _snap_at(o.army_snaps, f) if _fighter(o.army_def.get(u2, ""))]
        near = [fs for x2, z2, fs in foe if (x2 - x) ** 2 + (z2 - z) ** 2 <= fs * fs]
        if not near:
            continue
        r = max(near)
        own = [(x2, z2) for u2, x2, z2, _fi in _snap_at(s.army_snaps, f) if _fighter(s.army_def.get(u2, ""))]
        if not _within(x, z, own, r):
            bad += cost
    return bad / tot if tot > 0 else None


_SPEED: dict[str, float] = {}


def _air_speed(n: str) -> float:
    if not _SPEED:
        d = json.loads((REPO / "runtime" / "armynet" / "defs.json").read_text(encoding="utf-8"))
        _SPEED.update({k: float(u.get("speed", 0)) for k, u in d["units"].items()})
    return _SPEED.get(n, 0.0)


def air_into_known_aa(s: Seat):
    """His 12-09 watch game: the planes flew into known enemy anti-air with no weighing of their own loss, in wings too
    small to finish anything. Share of our strike-aircraft metal lost inside the reach of an enemy anti-air turret
    that already stood at the building snapshot before the death, while the strike aircraft of ours within the dead
    plane's weapon range were worth less metal than the anti-air covering that point (a wing that cannot outlast the
    cover it flew into)."""
    tot = bad = 0.0
    for f, x, z, cost, uid in s.mob_deaths:
        name = s.army_def.get(uid, "")
        if not _striker(name):
            continue
        tot += cost
        cover = [(bx, bz, _air(d)[3]) for o in s.foes for d, bx, bz in _snap_at(o.bld_snaps, f)
                 if _air(d)[2] > 0 and (bx - x) ** 2 + (bz - z) ** 2 <= _air(d)[2] ** 2]
        if not cover:
            continue
        r = _air(name)[1]
        wing = sum(_air(s.army_def.get(u, ""))[3] for u, x2, z2, _fi in _snap_at(s.army_snaps, f)
                   if _striker(s.army_def.get(u, "")) and (x2 - x) ** 2 + (z2 - z) ** 2 <= r * r)
        if wing < sum(c for _x, _z, c in cover):
            bad += cost
    return bad / tot if tot > 0 else None


def standout_share_neg(s: Seat):
    """In a game whose unit stats were changed, the units far better per metal than the field are what the army is made
    of. Share of built metal that went to the units the seat named as standouts (negated); None with none named."""
    names = {m.group(1) for _f, b in s.lines["standout t="] for m in [STANDOUT.match(b)] if m}
    if not names or not s.stats:
        return None
    built = _built(s.stats[-1])
    army = s.stats[-1].get("mArmy", 0)
    return -sum(v for n, v in built.items() if n in names) / army if army > 0 else None


ADV_GUNS = {"corvipe", "cordoom", "cortoast", "corint", "corbuzz", "cortron", "armamb", "armpb", "armanni", "armbrtha",
            "armvulc", "armemp", "legacluster", "legapopupdef", "legbastion", "leglrpc", "legstarfall", "legperdition"}
ADV_LAB = re.compile(r"^(arm|cor|leg)(alab|avp|aap|asy|gant)$")


def adv_gun_share_neg(s: Seat):
    """His 12-19, in an 8v8: no heavy defences in a long game with a big economy. Once this seat has an advanced plant,
    the share of its gun metal placed that went into guns only advanced constructors build (negated, so higher is
    better); None for a seat that never had an advanced plant or placed no gun after it."""
    t2 = None
    adv = tot = 0.0
    for f, body in sorted(s.lines["placed t="]):
        p = PLACED.match(body)
        if not p:
            continue
        n = p.group(1)
        if t2 is None:
            if ADV_LAB.match(n):
                t2 = f
            continue
        fl, gr, _aa, m = _air(n)
        if fl or gr <= 0 or m <= 0 or n not in ADV_GUNS and not n.endswith(("llt", "lht", "hlt", "hllt", "rl", "pun",
                                                                                "mg", "dtr", "maw", "claw")):
            continue
        tot += m
        if n in ADV_GUNS:
            adv += m
    return -adv / tot if tot > 0 else None


def guns_before_first_plant(s: Seat):
    """His 12-21: the commander built two or three light towers before the lab, when no enemy could have reached us,
    and the economy fell behind from the first minutes. Ground guns this seat placed before its first plant; None for a
    seat that never placed a plant."""
    n = 0
    for f, body in sorted(s.lines["placed t="]):
        p = PLACED.match(body)
        if not p:
            continue
        name = p.group(1)
        if re.match(r"^(arm|cor|leg)(lab|vp|ap|sy|hp|fhp|amsub|plat)$", name):
            return n
        fl, gr, _aa, m = _air(name)
        if not fl and gr > 0 and m > 0:
            n += 1
    return None


STOCK_TASKS = re.compile(r"units=(\d+) tasks=\[([A-Z=0-9 ]*)\]")


def attack_share_10_20_neg(s: Seat):
    """His 12-19, in an 8v8: between minutes 10 and 20 the army goes passive, no concentrated large attack, and a human
    left unpressed scales past us. Share of this seat's fighting units in attack groups, minutes 10-20, mean over the
    army census (negated, so higher is better); None with no census in the window."""
    tot = att = 0
    for f, body in s.lines["stockarmy-stat "]:
        if not (10 * 1800 <= f <= 20 * 1800):
            continue
        m = STOCK_TASKS.search(body)
        if not m:
            continue
        tot += int(m.group(1))
        for kv in m.group(2).split():
            k, _, v = kv.partition("=")
            if k == "ATTACK":
                att += int(v)
    return -att / tot if tot else None


ELECT_N = re.compile(r"(air\.[a-z]+)=(\d+)")
AIR_COVER_N = re.compile(r"^air cover (?:bomb|strike)\b.* fighters=(\d+)")


def bomber_cover_neg(s: Seat):
    """His 12-19: once we had plenty of fighters our bombers still attacked alone; the fighters are meant to guard
    the bombers on their runs. Fighters sent to guard a bomber per bomber sortie, over the game (negated); None
    when no bomber flew."""
    last = {}
    for _f, body in s.lines["elect "]:
        for k, v in ELECT_N.findall(body):
            last[k] = int(v)
    sorties = last.get("air.bomb", 0) + last.get("air.strike", 0)
    if sorties <= 0:
        return None
    cover = last.get("air.cover", 0)
    for _f, body in s.lines["air "]:
        m = AIR_COVER_N.match(body)
        if m:
            cover += int(m.group(1))
    return -cover / sorties


SIGHT_UNITS = {"armflea", "armfav", "corfav", "legscout", "armpeep", "corfink", "legfig", "armsehak", "corhunt",
               "legwhisper", "armawac", "corawac"}


def sight_units_neg(s: Seat):
    """His 12-19, in an 8v8: far too few scouts to see their armies coming. Scouts and radar planes this seat built,
    per 10 minutes played (negated, so higher is better); None under 5 minutes."""
    if not s.stats:
        return None
    mins = s.stats[-1]["frame"] / 1800.0
    if mins < 5:
        return None
    n = 0.0
    for name, metal in _built(s.stats[-1]).items():
        if name in SIGHT_UNITS:
            m = _air(name)[3]
            n += metal / m if m > 0 else 0.0
    return -n * 10.0 / mins


# (name, measure, aggregate, noise margin, his stated aim or None). A regression past the margin FAILS the batch; the
# aim is his words made a number, reported as "short of aim" and never gating (his words are intent, not thresholds).
DOME_E = re.compile(r"^placed t=\d+ (?:arm|cor|leg)f?gate\w* ")


# a reading counts once the metal the shells take would repay a dome in about five minutes
SHELL_GAIN_E = re.compile(r"(?:best0|gainL|gainS)=([0-9.]+)")
SHELL_GAIN_MIN = 10.0


def shelled_without_dome(s: Seat):
    """Their long-range guns shell the base and no shield dome is started: the dome is priced for the rest of the game
    and never built. Minutes from the first reading of their guns landing on us to our first dome placed (to the last
    reading when none was); None when we were never under them."""
    sh = sorted(f for k in ("shield-cannon t=", "shield-lrpc t=") for f, b in s.lines[k]
                if max((float(v) for v in SHELL_GAIN_E.findall(b)), default=0.0) >= SHELL_GAIN_MIN)
    if not sh:
        return None
    domes = sorted(f for f, b in s.lines["placed t="] if DOME_E.match(b))
    end = domes[0] if domes else sh[-1]
    return max(0.0, (end - sh[0]) / 1800.0)


ARMY_DEAD_E = re.compile(r"^unit-destroyed (\S+) acts=(\S*) .*? curTask=t(\d+)b\S* cost=(\d+) .*?mob=1")
NOT_ARMY_E = re.compile(r"(?:ck|cv|ca|ch|cs|com|acsub)$|rectr|necro|fark|consul|rezbot|beaver|muskrat")


def retreat_dies_standing(s: Seat):
    """A wounded unit falls back to a post short of home, stops there and is killed where it stands. Share of the
    army metal lost that died on a retreat order with its last orders all moves; None when no army was lost."""
    lost = still = 0.0
    for _f, b in s.lines["unit-destroyed "]:
        m = ARMY_DEAD_E.search(b)
        if not m or NOT_ARMY_E.search(m.group(1)):
            continue
        cost = float(m.group(4))
        lost += cost
        tags = [re.sub(r"^\d+", "", a) for a in m.group(2).split(">") if a]
        if m.group(3) == "4" and len(tags) >= 2 and tags[-1] == "mov" and tags[-2] == "mov":
            still += cost
    return (still / lost) if lost > 0 else None


RECL_EXEC = re.compile(r"^exec t=\d+ \w+ #(\d+) reclaim:(\w+) pick=\d+ at=(-?\d+),(-?\d+)(.*)")


def reclaim_decisions_per_building(s: Seat):
    """A builder that takes down an old building of ours is asked what to do next after each one, though the same
    pass had already approved more of them. Reclaim decisions (repeats on one building included) per building of
    ours sent for reclaim; None with fewer than five."""
    dec, seen = 0, set()
    for _f, b in s.lines["exec t="]:
        m = RECL_EXEC.match(b)
        if not m:
            continue
        seen.add((m.group(2), m.group(3), m.group(4)))
        if "chain=1" not in m.group(5):
            dec += 1
    return dec / len(seen) if len(seen) >= 5 else None


def side_metal_spilled_whole_game(s: Seat):
    """A full bank spills to teammates before it is lost, so one seat reads nothing until every bank on the side is
    full. Share of the metal the whole side produced over the game that left a full bank unspent."""
    side = [s] + list(s.mates)
    made = sum(o.stats[-1].get("metalProduced", 0.0) for o in side if o.stats)
    lost = sum(o.stats[-1].get("metalExcess", 0.0) for o in side if o.stats)
    return lost / made if made >= 5000 else None


def no_plant_at_minute_5(s: Seat):
    """A seat with no factory has no hands and cannot spend what it earns. 1 when the seat's first stats row at or
    after minute 5 counts no factory."""
    row = next((r for r in s.stats if r["frame"] >= 5 * 1800), None)
    return None if row is None or "facCount" not in row else float(row["facCount"] == 0)


NANO_END = re.compile(r"^latency \w*nanotc (dropped|done)=\d+ workers=(\d+)")


def nano_requests_expired_unmanned(s: Seat):
    """A construction turret that was decided and never given a builder is build power priced and not bought.
    Share of the seat's ended turret requests that expired with no builder on them; None under five."""
    ends = [m for _f, b in s.lines["latency "] if (m := NANO_END.match(b))]
    if len(ends) < 5:
        return None
    return sum(1 for m in ends if m[1] == "dropped" and m[2] == "0") / len(ends)


CON_DEAD_SCR = re.compile(r"^unit-destroyed (?:arm|cor|leg)a?c(?:k|v|a|s|h|sa|sub)\w* .*? cost=(\d+) .*? scr=([\d.]+) (?:blast=\S+ )?built=1 mob=1")


def con_metal_lost_ahead_of_army(s: Seat):
    """Constructors are sent to build further toward the enemy than our own army stands, and are killed there.
    Metal of the seat's constructors that died where under a quarter of its army metal stood level with them or
    further toward the enemy; None when the log does not carry the reading."""
    rows = [m for _f, b in s.lines["unit-destroyed "] if (m := CON_DEAD_SCR.search(b))]
    if not rows and not any(" scr=" in b for _f, b in s.lines["unit-destroyed "]):
        return None
    return sum(float(m[1]) for m in rows if float(m[2]) < 0.25)


BOMB_DROP_E = re.compile(r"^bomb drop t=\d+ f=\d+ u=\d+ def=\S+ on=(-?\d+) ondef=\S+ n=(\d+)")


def bomb_second_pass(s: Seat):
    """A bomber that has dropped comes round to drop on the same target again when what lies ahead on its heading
    was worth more. Share of the seat's bomb salvos that were a second or later one by that plane on that target;
    None under ten salvos."""
    rows = [m for _f, b in s.lines["bomb drop "] if (m := BOMB_DROP_E.match(b)) and m[1] != "-1"]
    if len(rows) < 10:
        return None
    return sum(1 for m in rows if int(m[2]) > 1) / len(rows)


RUN_SENT = re.compile(r" sent=(\d+) ")


def bombers_lost_before_dropping(s: Seat):
    """Bombers are sent through anti-air that kills them before they reach the target, so a wave flies in and bombs
    nothing. Share of the bombers the seat sent on scored runs that never released a salvo on a target; None under
    twenty sent."""
    sent = sum(int(m[1]) for _f, b in s.lines["air run scored"] if (m := RUN_SENT.search(b)))
    if sent < 20:
        return None
    planes = {b.split(" u=")[1].split()[0] for _f, b in s.lines["bomb drop "] if " u=" in b and " on=-1 " not in b}
    return max(0.0, 1.0 - len(planes) / sent)


BLAST_DEAD = re.compile(r"^unit-destroyed (\S+) .*? curTask=t(\d+)b\d+f\d+ cost=(\d+) fwd=([\d.-]+) .*? blast=(\d+)x(\d+) built=1 mob=1")


def blast_lost_retreating_home(s: Seat):
    """A unit whose death explosion is large is walked home hurt and dies among our own buildings, where the
    explosion lands on us instead of on them. Metal of the seat's non-commander units with a death blast of 2,000
    damage or more that died on a retreat order on our half of the map; None when no such unit died at all."""
    rows = [m for _f, b in s.lines["unit-destroyed "] if (m := BLAST_DEAD.search(b))
            and int(m[5]) >= 2000 and "com" not in m[1][3:]]
    if not rows:
        return None
    return sum(float(m[3]) for m in rows if m[2] == "4" and float(m[4]) < 0.5)


def guns_behind_forward_extractors(s: Seat):
    """The row of guns stays at the middle of the map while our extractors stand past it. Over the building snapshots
    of minutes 12-26, the mean distance, along the line from our starts to theirs, by which the side's furthest
    extractor past the middle leads its furthest gun that hits ground (0 when a gun stands level with it or ahead);
    None when the side never holds an extractor past the middle."""
    side = [s] + list(s.mates)
    ours = [o.start for o in side if o.start is not None]
    theirs = [o.start for o in s.foes if o.start is not None]
    if not ours or not theirs or not s.bld_snaps:
        return None
    bx, bz = sum(p[0] for p in ours) / len(ours), sum(p[1] for p in ours) / len(ours)
    fx, fz = sum(p[0] for p in theirs) / len(theirs), sum(p[1] for p in theirs) / len(theirs)
    L = ((fx - bx) ** 2 + (fz - bz) ** 2) ** 0.5
    if L < 1.0:
        return None
    ax, az, mx, mz = (fx - bx) / L, (fz - bz) / L, (bx + fx) / 2, (bz + fz) / 2
    leads = []
    for f in sorted(s.bld_snaps):
        if not (12 * 1800 <= f <= 26 * 1800):
            continue
        mex = gun = None
        for o in side:
            for n, x, z in o.bld_snaps.get(f, ()):
                d = (x - mx) * ax + (z - mz) * az
                if "mex" in n or "moho" in n:
                    mex = d if mex is None or d > mex else mex
                elif _air(n)[1] > 0:
                    gun = d if gun is None or d > gun else gun
        if mex is not None and mex > 0:
            leads.append(max(0.0, mex - (gun if gun is not None else -L / 2)))
    return sum(leads) / len(leads) if leads else None


AA_ORD_E = re.compile(r" ordered=\d+/(\d+)")


def eco_seat_mobile_aa(s: Seat):
    """The economy seat spends its lab on mobile anti-air that does not stand where its base is hit, on top of the
    answer the fighting seats already divide between them. Metal of mobile anti-air it ordered; None on other seats."""
    if not eco_seat(s):
        return None
    return float(sum(int(m.group(1)) for _f, b in s.lines["aathreat-stat "] for m in [AA_ORD_E.search(b)] if m))


ECO_GUN = re.compile(r"^placed t=\d+ (?:arm|cor|leg)(?:llt|hllt|beamer|hlt|guard|pun|mg|lupara|claw|maw|dtl|vipe|pb|toast|amb|hlt) ")
ECO_FUS = re.compile(r"^placed t=\d+ (?:arm|cor|leg)(a?)fus ")


def eco_seat_guns(s: Seat):
    """The economy seat sits behind its allies and still covers its base in ground towers, metal its economy needed.
    Ground towers it finished before minute 17; None on other seats."""
    if not eco_seat(s):
        return None
    return float(sum(1 for f, b in s.lines["placed t="] if f < 17 * 1800 and ECO_GUN.match(b)))


ECO_ARMY_E = re.compile(r"armyM=\d+/(\d+)")


def eco_seat_army_ordered(s: Seat):
    """The economy seat buys army while its economy is still growing and nothing threatens it: thousands of metal of
    non-builder units it ordered while growing, over the game. None for the other seats and before minute 10."""
    if not eco_seat(s):
        return None
    got = [float(m.group(1)) for f, b in s.lines["ecoseat-stat "] if f >= 10 * 1800
           for m in [ECO_ARMY_E.search(b)] if m]
    return got[-1] / 1000.0 if got else None


PLACED_DEF = re.compile(r"^placed t=\d+ (\w+) at=(-?\d+),(-?\d+)")
LOST_OWN = re.compile(r"^unit-destroyed ((?:arm|cor|leg)\w+) acts= id=\d+ frame=\d+ at=(-?\d+),(-?\d+)")
LAB_T = re.compile(r"^(?:arm|cor|leg)(?:lab|vp|ap|hp|alab|avp|aap)$")
ADV_T = re.compile(r"^(?:arm|cor|leg)(?:alab|avp|aap)$")
ECO_T = re.compile(r"^(?:arm|cor|leg)(?:solar|win|adsol|advsol|makr|mmkr|econv|aeconv)\w*$")


def eco_seat_sold_rebought(s: Seat):
    """The economy seat takes down its own factories, generators and converters and builds the same thing again: own
    ones gone with no enemy involved and the same kind finished within four minutes after, by minute 15."""
    if not eco_seat(s):
        return None
    made = [(f, m.group(1)) for f, b in s.lines["placed t="] for m in [PLACED_DEF.match(b)] if m]
    n = 0
    for f, b in s.lines["unit-destroyed "]:
        m = LOST_OWN.match(b)
        if not m or f > 15 * 1800 or not (LAB_T.match(m.group(1)) or ECO_T.match(m.group(1))):
            continue
        hit = next((x for x in made if x[1] == m.group(1) and f < x[0] <= f + 4 * 1800), None)
        if hit:
            made.remove(hit)
            n += 1
    return float(n)


def eco_seat_t2_minute(s: Seat):
    """The economy seat has no advanced factory ten minutes in: the minute its first one stood; the game's last minute
    when none did."""
    if not eco_seat(s):
        return None
    last = max((f for f, _ in s.lines["placed t="]), default=0)
    if last < 10 * 1800:
        return None
    got = [f for f, b in s.lines["placed t="] for m in [PLACED_DEF.match(b)] if m and ADV_T.match(m.group(1))]
    return (min(got) if got else last) / 1800.0

REFUSED_E = re.compile(r"raid-refused t=\d+ (\w+) x(\d+)")
FRONT_E = re.compile(r"lead=(\w+) n=(\d+) .*?back=(-?\d+)")


def air_fleet_sent_back(s: Seat):
    """A fleet of armed aircraft is pulled back from the enemy because one of their groups is too strong, though it can
    fly round it, and the enemy gets the time to build anti-air. Times a flying squad of five or more was pulled back
    by more than 300 or its raid gave up at the target; None for a seat that never had such a fleet."""
    got = [(int(m.group(2)), int(m.group(3))) for _f, b in s.lines["atk-front "]
           for m in [FRONT_E.search(b)] if m and int(m.group(2)) >= 5 and _air(m.group(1))[0]]
    gave = [1 for _f, b in s.lines["raid-refused "] for m in [REFUSED_E.search(b)]
            if m and int(m.group(2)) >= 5 and _air(m.group(1))[0]]
    return float(sum(1 for _n, back in got if back > 300) + len(gave)) if got or gave else None


PICK_E = re.compile(r"stock-pick t=\d+ n=(\d+) .*?target=(\S+?)@.*?walks=(\d) .*?dBase=(-?\d+) baseR=(\d+)")


def small_pools_go_alone(s: Seat):
    """Small groups of army leave alone for a fight away from home and die one after the other. Share of the sampled
    target choices beyond our base's defence range, at enemy units that move, made by a pool of three or fewer."""
    got = [int(m.group(1)) for _f, b in s.lines["stock-pick "] for m in [PICK_E.search(b)]
           if m and m.group(2) != "-" and m.group(3) == "1" and int(m.group(4)) > int(m.group(5))]
    return sum(1 for n in got if n <= 3) / len(got) if len(got) >= 10 else None


def eco_seat_fusions(s: Seat):
    """The economy seat gets its fusions late: with its metal kept for economy and its labs reclaimed to pay for them,
    two fusions and an advanced one stand by minute 15. An advanced one counts as three. Negated, lower is better."""
    if not eco_seat(s) or max((f for f, _ in s.lines["placed t="]), default=0) < 15 * 1800:
        return None
    hit = [ECO_FUS.match(b) for f, b in s.lines["placed t="] if f <= 15 * 1800]
    return -float(sum(3 if m.group(1) else 1 for m in hit if m))


ADV_LAB = re.compile(r"^placed t=\d+ (?:arm|cor|leg)(?:alab|avp|aap|asy) ")


def early_advanced_lab(s: Seat):
    """Every seat of a team builds an advanced lab of its own at the same moment, on an income one lab eats whole,
    while a teammate's lab already hands it advanced constructors. 1 when a seat that hands out none finished an
    advanced lab before minute 13; None on the giving seat."""
    if s.lines["congift "] or max((f for f, _ in s.lines["placed t="]), default=0) < 13 * 1800:
        return None
    return float(any(f <= 13 * 1800 and ADV_LAB.match(b) for f, b in s.lines["placed t="]))


CON_GIFT = re.compile(r"^congift -> t=(\d+) \S+ #\d+ dist=\d+ mine=\d+ keep=(\d+)")


def eco_seat_cons_given_early(s: Seat):
    """While its own economy still grows, the economy seat makes advanced constructors by the dozen for its allies. One
    each is enough that early. Advanced constructors a giving seat gave before minute 15 past the first to each ally;
    None on a seat that gave none."""
    if not s.lines["congift "] or max((f for f, _ in s.lines["placed t="]), default=0) < 15 * 1800:
        return None
    to = [m.group(1) for f, b in s.lines["congift "] if f <= 15 * 1800 for m in [CON_GIFT.match(b)] if m]
    return float(len(to) - len(set(to)))


def eco_seat_gave_its_last_cons(s: Seat):
    """The economy seat gives an advanced constructor away and is left with fewer than two for its own extractor
    upgrades and fusions. Such gifts before minute 15; None on a seat that gave none."""
    if not s.lines["congift "]:
        return None
    return float(sum(1 for f, b in s.lines["congift "] if f <= 15 * 1800
                     for m in [CON_GIFT.match(b)] if m and int(m.group(2)) < 2))


LIGHT_GUN_E = re.compile(r"^placed t=\d+ (?:arm|cor|leg)(?:llt|hllt|beamer|hlt|guard|pun|mg|lupara|claw|maw|dtl) ")


def light_guns_late(s: Seat):
    """Late in a long game the defence is still bought as basic light towers, which crowd the base and stop little of
    what is fielded by then, while heavier guns stay few. Basic ground towers placed after minute 25; None when the
    game ended before minute 30."""
    last = max((f for f, _ in s.lines["placed t="]), default=0)
    if last < 30 * 1800:
        return None
    return float(sum(1 for f, b in s.lines["placed t="] if f > 25 * 1800 and LIGHT_GUN_E.match(b)))


def raid_seconds_in_base(s: Seat):
    """Enemy ground units stand in our base and wreck it while our army is elsewhere. Seconds of minutes 4-20 with
    five or more enemy mobile ground units within 1,100 of the seat's start; None when its start is not known."""
    if s.start is None or not s.army_snaps:
        return None
    n = collections.Counter()
    for foe in s.foes:
        for f, us in foe.army_snaps.items():
            if 4 * 1800 <= f <= 20 * 1800:
                n[f] += sum(1 for uid, x, z, _q in us
                            if (x - s.start[0]) ** 2 + (z - s.start[1]) ** 2 < 1100 ** 2
                            and "com" not in foe.army_def.get(uid, "")[3:] and not _air(foe.army_def.get(uid, "?"))[0])
    fr = sorted({f for o in [s, *s.foes] for f in o.army_snaps})
    step = min((b - a for a, b in zip(fr, fr[1:]) if b - a >= 30), default=300)
    return sum(1 for v in n.values() if v >= 5) * step / 30.0


PRODRANK_ARMY = re.compile(r"^prodrank fac=(?:arm|cor|leg)(?:lab|vp|alab|avp|gant|gantuw) .* aT=(-?\d+) aV=(-?\d+) ")


def army_target_under_held(s: Seat):
    """A finished land factory stands idle because the army target reads lower than the army the seat already has.
    Share of the seat's land factory decisions after minute 8 where it did; None under five decisions."""
    v = [int(m.group(1)) < int(m.group(2)) - 1 for f, b in s.lines["prodrank fac="]
         if f > 8 * 1800 and (m := PRODRANK_ARMY.search(b))]
    return sum(v) / len(v) if len(v) >= 5 else None


NOT_ARMY = re.compile(r"^(arm|cor|leg)(com\w*|c[kvash]|cs|csa|ac[kvasbu]\w*|necro|rectr|rezsub|mlv|mls|fast|fark|freaker|consul|decoy\w*|"
                      r"spy|eyes|vader|roach|sktl|fmkr|vrad|srad|mark|seer|jamt|eter|aser|spybot|fink|peep|fav)$")


def army_never_leaves_home(s: Seat):
    """Half the army stands in the base and never goes to the front, which their army holds instead. Share of the
    seat's ground combat units made at home in minutes 8-16 that never got three tenths of the way to the enemy
    starts; None under ten such units or when the starts are not known."""
    far = [f.start for f in s.foes if f.start is not None]
    if s.start is None or not far or not s.army_snaps:
        return None
    ax, az = (sum(p[i] for p in far) / len(far) - s.start[i] for i in (0, 1))
    sq = ax * ax + az * az
    if sq <= 0:
        return None
    first, best = {}, {}
    for f in sorted(s.army_snaps):
        for uid, x, z, _q in s.army_snaps[f]:
            u = ((x - s.start[0]) * ax + (z - s.start[1]) * az) / sq
            first.setdefault(uid, (f, u))
            best[uid] = max(best.get(uid, u), u)
    made = [uid for uid, (f, u) in first.items() if 8 * 1800 <= f < 16 * 1800 and u <= 0.25
            and not NOT_ARMY.match(s.army_def.get(uid, "?")) and not _air(s.army_def.get(uid, "?"))[0]]
    return sum(1 for uid in made if best[uid] < 0.3) / len(made) if len(made) >= 10 else None


FIRST_LAB = re.compile(r"^(arm|cor|leg)(lab|vp|ap|hp|sy|fhp|plat|amsub)$")


def commander_walk_before_first_lab(s: Seat):
    """The commander wanders to other jobs before the first factory is begun, when an ordinary start needs almost no
    walking. Distance he must cover between the sites begun before it and to it, less his build reach at each stop."""
    raw = _raw(s)
    if raw is None or s.start is None:
        return None
    (x0, z0), walk = s.start, 0.0
    for _f, u, x, z in sorted((f, u, x, z) for t, f, u, x, z in raw[0] if t == s.team):
        d = math.hypot(x - x0, z - z0)
        go = max(0.0, d - 145.0)
        walk += go
        if d > 0:
            x0, z0 = x0 + (x - x0) * go / d, z0 + (z - z0) * go / d
        if FIRST_LAB.match(u):
            return walk
    return None


ARRIVE_AT = re.compile(r"metal=\d+ .*?at=(-?\d+),(-?\d+)")


def first_t2_lab_cons(s: Seat):
    """Extractors wait to be upgraded while the seat's first advanced ground lab makes army between each constructor.
    Constructors among the first four units of the team's first advanced ground lab. Only that lab's seat counts."""
    def first(q):
        v = [(f, u) for f, u, fac in q.built if re.search(r"(alab|avp)$", fac)]
        return v[:4] if len(v) >= 4 else None
    me = first(s)
    if me is None or any((o := first(m)) and o[0][0] < me[0][0] for m in s.mates):
        return None
    return float(sum(bool(re.search(r"(ack|acv)$", u)) for _f, u in me))


LANE_LINE = re.compile(r"lane t=\d+ f=(\d+) part=(\d+) of=(\d+) pts=([-\d,;]+)")


def _lanes(s: Seat):
    return [(int(m.group(1)), int(m.group(2)), int(m.group(3)), m.group(4)) for _f, b in s.lines["lane t="] for m in [LANE_LINE.search(b)] if m]


def lane_owner_changes(s: Seat):
    """Two seats keep swapping lanes as their bases grow, and both armies walk across for it. Times this seat's part of
    the front changed while the number of parts did not."""
    v = [q for q in _lanes(s) if 1800 <= q[0] <= 20 * 1800]
    return float(sum(a[1] != b[1] and a[2] == b[2] for a, b in zip(v, v[1:]))) if v else None


def lane_front_shared(s: Seat):
    """Two seats are given the same ground at the front and neither knows which is theirs. At minute 8, the largest part
    of this seat's lane, where it meets the front, that lies in another lane. Seats told to share one lane do not count."""
    def front(q):
        v = [r for r in _lanes(q) if r[0] <= 8 * 1800]
        if not v:
            return None
        p = [tuple(map(float, c.split(","))) for c in v[-1][3].split(";") if c]
        return v[-1][1], p[len(p) // 2 - 1], p[len(p) // 2]
    me = front(s)
    if me is None:
        return None
    _part, a, b = me
    k = 0 if abs(b[0] - a[0]) > abs(b[1] - a[1]) else 1
    lo, hi = max(min(a[k], b[k]), 0.0), max(a[k], b[k])
    worst = 0.0
    for o in s.mates:
        q = front(o)
        if q and q[0] != me[0]:
            l2, h2 = sorted((q[1][k], q[2][k]))
            worst = max(worst, (min(hi, h2) - max(lo, l2)) / max(hi - lo, 1.0))
    return worst


def deep_through_one_column(s: Seat):
    """One path to our base is left open and raiders keep using it. The side's ground is cut in eight columns across the
    front; enemy ground units standing nearer our start line than a quarter of the way to theirs are counted by column,
    minutes 6 to 20. Units in the worst column per snapshot (one every ten seconds); the same number for every seat of the side."""
    ours = [q.start for q in [s, *s.mates] if q.start]
    theirs = [q.start for q in s.foes if q.start]
    if not ours or not theirs:
        return None
    mid = lambda v, k: sum(p[k] for p in v) / len(v)
    k = 0 if abs(mid(ours, 0) - mid(theirs, 0)) > abs(mid(ours, 1) - mid(theirs, 1)) else 1
    a, b = mid(ours, k), mid(theirs, k)
    snaps = {(q.team, f): v for q in s.foes for f, v in q.army_snaps.items() if 6 * 1800 <= f <= 20 * 1800}
    if not snaps or a == b:
        return None
    wide = max([p[2 - k] for v in snaps.values() for p in v] + [p[1 - k] for p in ours + theirs]) + 1.0
    hit = collections.Counter()
    for (team, _f), v in snaps.items():
        defs = next(q.army_def for q in s.foes if q.team == team)
        for uid, x, z, _q in v:
            u = defs.get(uid, "?")
            if NOT_ARMY.match(u) or _air(u)[0]:
                continue
            if ((x, z)[k] - a) / (b - a) < 0.25:
                hit[int((x, z)[1 - k] / wide * 8)] += 1
    return max(hit.values(), default=0) / len({f for _t, f in snaps})


def attacks_by_a_small_part(s: Seat):
    """Seats attack one at a time, so the enemy meets a part of our army with all of theirs. Share of this seat's attack
    arrivals from minute 6 where under a quarter of the side's ground army stood within 1500; None under five arrivals
    or when the army snapshots are missing."""
    side = [s] + s.mates
    n = small = 0
    for f, body in s.lines["atk-arrive t="]:
        m = ARRIVE_AT.search(body)
        if f < 6 * 1800 or not m:
            continue
        x, z = float(m.group(1)), float(m.group(2))
        here = team = 0.0
        for q in side:
            at = min(q.army_snaps, key=lambda g: abs(g - f), default=None)
            if at is None or abs(at - f) > 600:
                continue
            for uid, ux, uz, _q in q.army_snaps[at]:
                u = q.army_def.get(uid, "?")
                if NOT_ARMY.match(u) or _air(u)[0]:
                    continue
                c = next((r.cost[u] for r in side if u in r.cost), 0.0)
                team += c
                here += c if (ux - x) ** 2 + (uz - z) ** 2 < 1500 ** 2 else 0.0
        if team > 0:
            n += 1
            small += here < team / 4
    return small / n if n >= 5 else None


CHECKS = [
    ("constructors among the first advanced lab's first four units", first_t2_lab_cons, "mean", 3.0, None),
    ("times a seat was moved to another lane, minutes 1 to 20", lane_owner_changes, "mean", 0.5, None),
    ("share of the front lane that is also another seat's", lane_front_shared, "mean", 0.05, None),
    ("busiest column of enemy ground units deep behind us, mean at a time", deep_through_one_column, "mean", 1.0, None),
    ("attacks made by under a quarter of the side's army", attacks_by_a_small_part, "mean", 0.30, None),
    ("commander walk before the first factory", commander_walk_before_first_lab, "mean", 60.0, 150.0),
    ("land factory told enough army, target under the army held", army_target_under_held, "mean", 0.05, 0.15),
    ("army units that never leave home, made min 8-16", army_never_leaves_home, "mean", 0.10, None),
    ("raid seconds in our base, min 4-20", raid_seconds_in_base, "mean", 10.0, None),
    ("light guns after m25", light_guns_late, "mean", 1.0, 2.0),
    ("eco seat ground towers before minute 17", eco_seat_guns, "mean", 2.0, 5.0),
    ("economy seat: army ordered while growing, k metal", eco_seat_army_ordered, "mean", 2.0, 2.0),
    ("air fleets pulled back from a target", air_fleet_sent_back, "mean", 0.5, 0.0),
    ("fights away from home picked by three units or fewer", small_pools_go_alone, "mean", 0.05, None),
    ("small generators placed, min 12-22", small_generators_mid, "mean", 2.0, None),
    ("eco seat fusions by minute 15", eco_seat_fusions, "mean", -5.0, -4.0),
    ("economy seat's own buildings sold and built again, by min 15", eco_seat_sold_rebought, "mean", 1.0, None),
    ("minute the economy seat's first advanced factory stood", eco_seat_t2_minute, "mean", 1.0, None),
    ("eco seat mobile aa metal", eco_seat_mobile_aa, "mean", 500.0, 1000.0),
    ("own advanced lab before minute 13 beside a team one", early_advanced_lab, "mean", 0.25, 0.5),
    ("eco seat second advanced cons given before minute 15", eco_seat_cons_given_early, "mean", 0.0, 1.0),
    ("eco seat gifts that left it under two advanced cons", eco_seat_gave_its_last_cons, "mean", 0.0, 0.0),
    ("army lost on a retreat walk", retreat_dies_standing, "mean", 0.25, 0.40),
    ("reclaim decisions per building", reclaim_decisions_per_building, "mean", 0.7, 1.2),
    ("side metal spilled, whole game", side_metal_spilled_whole_game, "mean", 0.02, 0.04),
    ("seat with no factory at minute 5", no_plant_at_minute_5, "mean", 0.0, 0.05),
    ("turret requests expired with no builder", nano_requests_expired_unmanned, "mean", 0.05, 0.15),
    ("constructor metal lost ahead of the army", con_metal_lost_ahead_of_army, "mean", 150.0, 400.0),
    ("bomb salvos that are a second pass on the same target", bomb_second_pass, "mean", 0.10, 0.25),
    ("bombers sent that never dropped on a target", bombers_lost_before_dropping, "mean", 0.10, 0.30),
    ("big-blast unit metal lost retreating on our half", blast_lost_retreating_home, "mean", 0.0, 5000.0),
    ("furthest extractor ahead of the furthest gun", guns_behind_forward_extractors, "mean", 300.0, 500.0),
    ("shelled min w/o dome", shelled_without_dome, "mean", 1.0, 2.0),
    ("t2->1st moho (min)", t2_to_first_moho, "median", 0.5, None),
    ("t2->4th moho (min)", t2_to_four_moho, "median", 1.0, 3.0),     # "1x to 4x ... within three minutes"
    ("lab-job leaves/job", lab_job_leaves, "median", 0.10, 0.0),     # "no good reason it should walk away"
    ("-income at T2 start", tech_start_income_neg, "median", 3.0, None),
    ("adv plant frame x", adv_plant_frame_x, "median", 0.5, 1.5),    # "4.5 minute T2 lab turned into 7"
    ("near-done /10k built", near_done_stripped, "mean", 0.1, 0.0),  # "we should stop doing that"
    ("t2 cons given early", t2_cons_given_early, "mean", 0.25, 0.0), # "upgrade our metal extractors" first
    ("supers before 4 moho", supers_before_upgrades, "mean", 0.5, 0.0),  # the same, strategic builds first
    ("lone t2 con minutes", lone_t2_minutes, "mean", 1.0, 0.0),      # "only one T2 con. Just one."
    ("base lost /covered min", covered_loss_rate, "median", 500.0, 0.0),   # "our base is just dying to spam"; v0.5.16 alone 120-728 by batch
    ("oldest plant order min", oldest_order_minutes, "mean", 1.0, None),  # n/a vs a release that cannot log it
    ("no t2 by minute 20", no_t2_by_20, "mean", 0.10, None),         # the T2 checks skip such seats
    ("frozen minutes", frozen_minutes, "mean", 1.0, 0.0),            # "we don't rebuild"
    ("com minutes on their half", com_their_half_minutes, "mean", 0.5, None),  # "the com got caught out in danger"
    ("com lost on their half", com_lost_their_half, "mean", 0.05, 0.0),
    ("commander lost anywhere", com_lost_any, "mean", 0.05, 0.0),
    ("commander lost with no energy for his D-gun", com_lost_no_dgun_energy, "mean", 0.02, 0.0),
    ("commander about-turns, minutes 0-10", com_about_turns, "mean", 1.0, None),
    ("-commander forward share, min 4-10", com_forward_neg, "mean", 0.05, None),
    ("minute the commander first stood a quarter of the way out", com_first_out, "mean", 1.0, None),
    ("free extractor spots the commander walked past, minutes 1-8", com_spots_walked_past, "mean", 1.0, None),
    ("commander's sideways distance from the line toward the enemy, minutes 1-10", com_lateral_drift, "mean", 200.0, None),
    ("share of seats whose commander went a quarter of the way out by minute 6 (neg)", lambda s: (None if (v := com_out_by_6(s)) is None else -v), "mean", 0.25, None),
    ("seconds the start stood with no gun after the commander left", com_left_base_bare_s, "mean", 20.0, None),
    ("their gun-minutes on our ground by 20", foe_gun_minutes_our_ground, "mean", 10.0, None),
    ("their extractors on our ground at minute 10", foe_mex_our_ground_at_10, "mean", 1.0, 0.0),
    ("constructor trips over a minute, min 0-10", long_walks, "mean", 2.0, None),
    ("mex lost to ticks by 10 min", mex_lost_to_ticks, "mean", 0.5, 0.0),  # one turret guards up to four extractors
    ("extractors with no turret reaching them", mex_unguarded_share, "mean", 0.10, None),
    ("outlying extractors with no turret", outlying_mex_unguarded_share, "mean", 0.10, 0.0),
    ("metal spilled from a full bank", metal_spilled_share, "mean", 0.05, None),
    ("mean metal banked, minutes 2 to 15", bank_held_2_15, "mean", 50.0, None),
    ("second advanced plant framed before the first stood", adv_plants_framed_together, "mean", 0.10, 0.0),
    ("no anti-air standing when enemy air came", no_aa_when_air_came, "mean", 0.25, 0.0),
    ("ground guns at home by minute 5", home_guns_at_5, "mean", 1.0, None),
    ("metal in ground guns at home by minute 5", home_gun_metal_at_5, "mean", 60.0, None),
    ("radars and ground guns standing by minute 2", guards_before_contact, "mean", 0.5, 0.0),
    ("enemy extractors and constructors killed by minute 10 (metal, neg)", lambda s: -expansion_denied_by_10(s), "mean", 50.0, None),
    ("anti-nukes short of their volley for a minute", antis_short_of_volley, "mean", 0.25, 0.0),
    ("minutes past 30 with no anti-nuke", anti_absent_late_minutes, "mean", 1.0, 0.0),
    ("minutes 4-12 with nothing raiding", minutes_without_a_raid, "mean", 1.0, 0.0),
    ("share of metal in plants by minute 10", plant_metal_share_at_10, "mean", 0.05, None),
    ("kinds of plant built by minute 10", plant_kinds_at_10, "mean", 0.5, None),
    ("share of metal in build power by minute 20", build_power_share_at_20, "mean", 0.05, None),
    ("no anti-nuke built by minute 25", no_anti_at_25, "mean", 0.25, None),
    ("advanced solar and nano metal started by minute 5", early_advsol_nano_metal, "mean", 50.0, None),
    ("extractors short of the opponent at minute 5", mex_short_of_foe_at_5, "mean", 1.0, 0.0),
    ("extractor trips dropped by minute 5", mex_trips_dropped_by_5, "mean", 1.0, None),
    ("walkers called back before reaching their site by minute 15", walkers_called_back_by_15, "mean", 5.0, None),
    ("radar and construction turrets placed before the fourth generator", support_before_gen4, "mean", 0.5, None),
    ("minutes of same-kind generator frames open beside a first by minute 20", gen_frames_in_parallel, "mean", 1.0, None),
    ("upgraded extractors when the second advanced plant is framed (neg)", mohos_before_second_adv_plant_neg, "mean", 1.0, None),
    ("extractor upgrades and fusions done when the second advanced plant is framed (neg)", eco_before_second_adv_plant_neg, "mean", 1.0, None),
    ("extractor upgrades started beside an open upgrade by 25", upgrades_started_beside_open, "mean", 1.0, None),
    ("nano turrets started beside two open nano frames", nanos_started_beside_open, "mean", 1.0, None),
    ("minutes advanced plant frames stood unfinished by minute 25", adv_plant_frame_minutes, "mean", 1.0, None),
    ("basic plants framed by minute 6", basic_plants_by_6, "mean", 0.25, None),
    ("seats whose first plant is a hover platform", first_plant_is_hover, "mean", 0.10, None),
    ("minute the first plant stood", first_plant_standing_minute, "mean", 0.3, 1.0),
    ("front line standing in our own base", front_line_in_own_base, "mean", 0.10, 0.10),
    ("attacks arriving a few units at a time", attacks_arriving_apart, "mean", 0.10, 0.30),
    ("minutes with no radar standing (share of 3-25)", no_radar_share, "mean", 0.10, 0.0),
    ("plants of ours sent for reclaim", plant_reclaims, "mean", 0.25, None),
    ("buildings reclaimed and started again within 5 minutes", reclaimed_then_rebuilt, "mean", 1.0, None),
    ("basic ground constructors at minute 20 beside 5+ advanced air ones", basic_ground_cons_beside_adv_air_at_20, "mean", 5.0, None),
    ("basic solars started after our first fusion", basic_solars_added_beside_fusion, "mean", 3.0, None),
    ("metal overflowed by minute 20, share of metal made", nanos_short_while_metal_banked, "mean", 0.03, None),
    ("hands sent to a build that ended before they arrived, share", hands_sent_to_work_already_done, "mean", 0.10, None),
    ("first two advanced plants started within two minutes", adv_ground_and_air_lab_together, "mean", 0.25, None),
    ("constructor metal the enemy killed on their half by minute 20", con_metal_lost_their_half_by_20, "mean", 60.0, None),
    ("constructors and resurrection bots lost by minute 20, share of those made", walkers_lost_share_by_20, "mean", 0.10, None),
    ("resurrection bots lost by minute 20, share of those made", rez_bots_lost_share_by_20, "mean", 0.10, None),
    ("constructors, share of plant metal by minute 10", con_share_of_plant_metal_by_10, "mean", 0.05, None),
    ("military spending short of its target, share of all spending", military_spend_short_of_target, "mean", 0.03, None),
    ("commander idle in the first four minutes, seconds a minute", commander_idle_seconds_by_4, "mean", 1.0, None),
    ("constructors made by minute 5, short of the opponent", cons_short_of_foe_at_5, "mean", 0.5, None),
    ("metal of buildings and constructors killed by minute 8", home_killed_by_8, "mean", 200.0, None),
    ("metal of buildings the foe's bombers killed by minute 26 beyond ours", bombed_short_of_foe_by_26, "mean", 300.0, None),
    ("resurrection bots lost over the whole game, share of those made", rez_bots_lost_share, "mean", 0.25, 0.50),
    ("resurrection bots, share of plant metal by minute 20", rez_bot_share_of_plant_metal_by_20, "mean", 0.03, None),
    ("constructors owed an escort that hold one (neg)", lambda s: (None if (v := escorted_share(s)) is None else -v), "mean", 0.10, None),
    ("fusions short of the opponent at minute 20", fus_short_of_foe_at_20, "mean", 0.5, 0.0),
    ("seconds a fusion takes to build", fus_build_seconds, "mean", 30.0, None),
    ("economy metal with no gun reaching it", eco_unguarded_share, "mean", 0.10, None),
    ("gun metal guarding less than its cost", guns_over_small_stakes, "mean", 0.10, None),
    ("raider repeat kills /10min", raider_repeat_kills, "mean", 0.5, 0.0),  # "stop chasing after it" out of sight
    ("their mex killed /10min (neg)", their_mex_killed, "mean", 2.0, None),  # choke their economy, not only their base
    ("their army / ours, 8-12 min", outarmied, "mean", 0.25, None),     # react to an opponent who builds a lot of army
    ("lost per killed", trade_lost_per_killed, "median", 0.15, None),  # make them trade worse than us
    ("reclaimed / killed (neg)", reclaim_share, "median", 0.05, None),  # resbots eat the reclaim
    ("bare-hands minutes", bare_hands_minutes, "mean", 1.0, 0.0),    # "we don't really try to rebuild it"
    ("mex done by 3 min (neg)", mex_by_3_neg, "median", 0.5, None),  # "before it even has more than two mexes"
    ("AA panics on unarmed air", aa_panic_unarmed, "mean", 0.25, 0.0),  # "anti-air and radar before ... two mexes"
    ("army idle on dead enemy ground", army_on_dead_ground, "mean", 0.02, 0.0),  # stands where their base was
    ("army lost outgunned", army_lost_outgunned, "mean", 0.05, None),  # share of army metal lost in fights it was outgunned in
    ("army joins fights late", army_in_pieces, "mean", 0.05, None),  # share of a fight's army that came after it began
    ("orders into 2x their strength, metal", orders_into_double, "mean", 0.03, None),
    ("orders into 2x their strength, orders", orders_into_double_count, "mean", 0.03, None),
    ("those groups lost per killed, 120 s", double_lost_per_killed, "median", 0.25, None),
    ("front base metal lost outnumbered /10min", front_lost_outnumbered, "mean", 200.0, None),
    ("front incursion to first order, s", front_answer_s, "median", 10.0, None),
    ("defence lost, unreplaced in 3 min", defence_unreplaced, "mean", 0.10, None),
    ("defence elections dropped /10min", defence_dropped_per_10, "mean", 2.0, None),
    ("army entering fights below 1:1", army_enters_outnumbered, "mean", 0.05, None),
    ("army lost in fights entered below 1:1", army_lost_entered_outnumbered, "mean", 0.05, None),
    ("army near its largest body (neg)", army_spread_neg, "mean", 0.03, None),
    ("adv air plant wanted, unbuilt min", adv_air_plant_wanted_unbuilt, "mean", 1.0, 0.0),  # basic bombers past minute 25 with the adv plant wanted
    ("one-way aircraft share of army metal", one_way_aircraft_share, "mean", 0.02, 0.0),
    ("armed units priced with no power", armed_units_priced_powerless, "mean", 0.25, 0.0),
    ("buildings killed with the commander away", com_away_from_breach, "mean", 0.1, None),  # he hides while the base dies
    ("building metal killed beside an idle escort", escorts_watched_kills, "mean", 0.05, 0.0),
    ("generators reclaimed then bought again /10min", gens_reclaimed_then_rebought, "mean", 0.2, 0.0),
    ("converters reclaimed with no advanced one started /10min", converters_eaten_unreplaced, "mean", 0.2, 0.0),
    ("unguarded extractors with no tower started beside them in 60 s", mex_without_follow_tower, "mean", 0.10, 0.0),
    ("tower frames started and never finished", towers_left_unfinished, "mean", 0.10, 0.0),
    ("half-built frames left with nobody building", half_built_left, "mean", 0.5, 0.0),
    ("share of advanced extractors the enemy killed", upgrades_lost_share, "mean", 0.05, 0.0),
    ("minutes their nuke silo stood with no anti-nuke of ours", silo_without_anti_minutes, "mean", 1.0, 0.0),
    ("share of energy spilled after minute 10", energy_spilled_share_late, "mean", 0.05, 0.0),
    ("wind and solars standing past minute 25 beside fusion", small_gens_late, "mean", 2.0, 0.0),
    ("fusions standing at the first advanced fusion", fusions_before_afus, "mean", 1.5, None),
    ("minutes with fighters owed and no air plant", fighters_owed_no_air_plant, "mean", 1.0, 0.0),
    ("plant frames started within 90 s of another", plants_started_together, "mean", 0.5, 0.0),
    ("building metal killed by long-range guns with no shield standing", shelled_without_shield_metal, "mean", 500.0, 0.0),
    ("share of gun metal started in the middle of the map, minutes 10-20 (neg)", guns_on_the_middle_neg, "mean", 0.10, None),
    ("basic share of solar-type generator starts, minutes 8-20", basic_energy_share_late, "mean", 0.10, 0.0),
    ("minutes until a lost extractor spot is retaken", mex_spots_left_lost, "mean", 1.0, None),
    ("advanced constructor elections to repair or reclaim", adv_con_fallback_share, "mean", 0.1, None),
    ("buildings killed unanswered", breach_unanswered, "mean", 0.1, 0.0),  # they break in and our army does not come
    ("costly building metal lost with the army away", costly_buildings_lost_army_away, "mean", 0.1, 0.0),
    ("army off the line", army_off_the_line, "mean", 0.05, None),  # share of army metal-time far off the line between the bases
    ("army metal standing far from every building of our side", army_guards_nothing, "mean", 0.10, None),
    ("army metal standing in the middle of the map", army_in_the_middle, "mean", 0.05, None),
    ("minute the army first reached the enemy start nearest its own", army_reached_own_foe, "mean", 1.0, None),
    ("share of army metal lost to enemy towers by minute 20", army_lost_to_towers, "mean", 0.05, None),
    ("army idle in our base while their army is in it", army_idle_while_base_raided, "mean", 0.10, None),  # his 12-19 FMP watch
    ("planner offers of buildings we cannot build", unbuildable_offers, "mean", 1.0, 0.0),
    ("-advanced share of gun metal after T2", adv_gun_share_neg, "mean", 0.10, None),
    ("-scouts and radar planes built /10min", sight_units_neg, "mean", 1.0, None),
    ("-army share in attack groups, min 10-20", attack_share_10_20_neg, "mean", 0.05, None),
    ("-fighters guarding per bomber sortie", bomber_cover_neg, "mean", 0.2, None),
    ("minutes without a land lab", no_land_lab_minutes, "mean", 1.0, 0.0),  # "we don't really make much land Army"
    ("longest one-kind run from a T1 lab by minute 10", lab_one_kind_run, "mean", 1.0, None),
    ("mean metal per army unit from T1 labs by minute 8", early_army_metal_per_unit, "mean", 1.0, None),
    ("basic extractors standing at minute 4 (neg)", mex_at_4_neg, "mean", 0.5, None),
    ("army when the advanced lab starts (neg)", army_at_t2_start_neg, "median", 300.0, None),
    ("advanced lab start minute, non-economy seats (neg)", t2_start_minute_neg, "median", 0.75, None),
    ("own extractors reclaimed", own_extractors_reclaimed, "mean", 0.5, 0.0),
    ("frames left unfinished to decay", frames_abandoned, "mean", 1.0, 0.0),  # jobs walked off before done  # a working extractor is not a generator to retire
    ("share of started buildings dropped", frames_dropped_share, "mean", 0.03, 0.0),  # dropping a job should be rare
    ("minutes at 200+ metal income with no gantry", rich_no_gantry_minutes, "mean", 1.0, 0.0),  # a tendency, his 12-13
    ("advanced plants standing before the first gantry", adv_plants_before_gantry, "mean", 0.5, None),
    ("gantry metal in units under 30 s of income", cheap_gantry_metal_share, "mean", 0.10, None),
    ("ground army metal from advanced labs after the gantry", adv_lab_army_after_gantry_share, "mean", 0.10, None),
    ("plant copies beyond one of each kind at the end, with a gantry", plant_copies_standing_late, "mean", 0.5, None),
    ("seats with no gantry unit in a 30+ minute game", no_gantry_unit_in_long_game, "mean", 0.10, 0.0),
    ("gantry metal short of the opponent's (share)", gantry_metal_short_of_foe, "mean", 0.10, None),
    ("basic generators and converters standing 10+ min after the first fusion", old_generators_standing_late, "mean", 5.0, None),
    ("enemy metal killed by missile silos (share)", kills_by_silo_share, "mean", 0.10, None),
    ("opposing gantry metal per heavy gun standing at the end", foe_gantry_metal_per_heavy_gun, "mean", 2000.0, None),
    ("defence under half its target while buildings die", defence_short_minutes, "mean", 0.10, 0.0),
    ("minutes 2-10 without a constructor", no_constructor_minutes, "mean", 0.5, 0.0),  # builders that can make units make none
    ("old generators beside a fusion", old_generators_standing, "mean", 3.0, 0.0),
    ("nano turrets idle, minute 15 on", turrets_idle_late, "mean", 0.05, 0.0),
    ("silos standing apart", silos_apart, "mean", 0.10, 0.0),
    ("energy bank full, metal short", energy_full_metal_short, "mean", 0.05, 0.0),
    ("minutes without a converter",no_converter_minutes, "mean", 1.0, 0.0),  # "no energy converters ... massive energy"
    ("wiped bomber runs", wing_wiped_runs, "mean", 0.15, 0.0),       # share; the release alone spans 0.40-0.57 on the same seeds
    ("runs turned back", runs_turned_back, "mean", 0.25, 0.0),       # "we turn around and we just run"
    ("bombers parked", bombers_parked, "mean", 0.50, 0.0),
    ("scouts all lost", scouts_all_lost, "mean", 0.75, 0.0),
    ("gunships sent to lose", gunships_sent_to_lose, "mean", 0.10, 0.0),  # "just sitting around doing nothing"
    ("stacked radar/jammers", stacked_senses, "mean", 0.5, 0.0),     # "completely adjacent ... pretty much pointless"
    ("army stuck /10min/1k army", army_stuck_per_10, "median", 1.0, 0.0),  # "continuously retries to move to a place it can't go"
    ("waves collapsed on arrival", waves_collapse, "mean", 0.10, 0.0),
    ("armed unit-s idle over 10 s", armed_idle_share, "mean", 0.05, 0.0),
    ("army metal-s idle, no enemy in reach", armed_idle_safe_share, "mean", 0.05, 0.0),
    ("idle groups sent alone, metal lost in 120 s", idle_sent_alone_lost, "mean", 0.10, 0.0),
    ("enemy extractors+builders killed by min 8 (neg)", early_kills_8_neg, "mean", 0.5, None),
    ("enemy extractors+builders killed by min 12 (neg)", early_kills_12_neg, "mean", 1.0, None),
    ("unit-min in enemy-held zones by min 10 (neg)", enemy_zone_min_10_neg, "mean", 2.0, None),
    ("own extractors lost uncovered by min 12", own_mex_lost_bare_12, "mean", 0.5, 0.0),
    ("gun battery minutes on a target losing nothing", lrpc_futile_min, "mean", 3.0, 0.0),
    ("aircraft handed to a ground attack", air_to_ground, "mean", 0.0, 0.0),
    ("commander withdraws from 4,000+ away", com_flees_far, "mean", 0.0, 0.0),
    ("nuke volleys that killed nothing", nuke_kills_nothing, "mean", 0.25, None),
    ("nuke missiles fired past a volley's plan", nuke_fired_past_plan, "mean", 0.0, 0.0),
    ("heavy bombers zeroed before a run", heavy_bomber_zeroed, "mean", 0.0, 0.0),
    ("bomber strikes at a mobile unit they cannot kill in a pass", bomb_mobile_no_kill, "mean", 0.0, 0.0),
    ("air metal lost, share of air trade", air_trade_share, "mean", 0.05, None),
    ("air kills worth less than the plane", air_kills_cheap, "mean", 0.05, None),
    ("strike wing size at first contact (neg)", air_wing_at_contact_neg, "median", 1.0, None),
    ("aircraft metal lost to fighters, none of ours near", air_lost_to_fighters_alone, "mean", 0.05, 0.0),
    ("strike metal lost in known anti-air, wing outweighed", air_into_known_aa, "mean", 0.05, 0.0),
    ("ground given up share", ground_given_up, "mean", 0.05, 0.0),   # "falling back ... tight into your base ... slow death"
    ("anomalous seats", anomalous_seat, "mean", 0.10, 0.0),          # "acts dramatically different"
    ("constructors standing, minute 20 on", constructors_standing_late, "mean", 5.0, 10.0),
    ("log peak cons per income", cons_peak, "mean", 0.10, None),
    ("advanced lab copies before the gantry", adv_copies_before_gantry, "mean", 0.25, 0.0),  # central build brain
    ("first gantry order minute", gantry_order_minute, "median", 1.0, None),
    ("ground cleared then not built on", ground_cleared_abandoned, "mean", 0.25, 0.0),
    ("T1 lab army share from minute 10 (neg)", t1_lab_army_share_neg, "mean", 0.05, None),   # mean: a median falls between map clusters
    ("army share (neg)", army_share, "median", 0.03, None),
    ("share of the game stalled on energy", energy_stalled_share, "mean", 0.05, None),
    ("share of the first 4 minutes stalled on energy", opening_energy_stalled_share, "mean", 0.05, None),
    ("share of the game stalled on metal", metal_stalled_share, "mean", 0.05, None),
    ("-log income at 20", income_at_20, "median", 0.15, None),  # his eco target, minute 20
    ("water-only weapons share against a fleet (neg)", no_water_weapons_vs_ships, "mean", 0.03, None),
    ("aircraft stop late", air_stops_late, "mean", 0.15, 0.0),
    ("air idle late, longest min", air_idle_late_minutes, "mean", 2.0, None),
    ("heaviest units standing idle, longest min", heavy_army_idle_minutes, "mean", 2.0, 0.0),
    ("armed aircraft held at home, longest min", armed_air_home_minutes, "mean", 2.0, 0.0),
    ("own advanced lab before min 8, team game", own_adv_lab_early, "mean", 0.15, None),
    ("air plant before min 8, no enemy air seen", air_plant_early, "mean", 0.15, 0.0),
    ("factories ordered with no metal for them, per seat", plant_while_broke, "mean", 0.25, 0.0),
    ("long-range cannons after the first (neg)", long_guns_after_first_neg, "mean", 0.5, None),
    ("large sites open, seconds of income", large_sites_open_s, "mean", 10.0, None),
    ("same costly building started again unpaid /10min", unpaid_duplicate_sites, "mean", 0.25, 0.0),
    ("extractor share, team game, min 8-20 (neg)", extractor_share_neg, "mean", 0.03, None),
    ("extractor share of the board, min 4-12 (neg)", early_board_share_neg, "mean", 0.03, None),
    ("enemy buildings on our half, min 5-20", foe_buildings_our_half, "mean", 1.0, 0.0),
    ("their basic towers killed /10min (neg)", basic_towers_killed_neg, "mean", 0.5, None),
    ("largest unit type, share of army metal", one_type_army_share, "mean", 0.05, None),
    ("standout share of army (neg)", standout_share_neg, "mean", 0.10, None),
    ("metal lost to shorter-ranged killers /10min", lost_to_outranged, "median", 250.0, 0.0),
    ("ground guns placed before the first plant", guns_before_first_plant, "mean", 0.25, 0.0),
    ("gun metal lost to longer-ranged killers /10min", guns_lost_outranged, "mean", 100.0, None),
    ("gun metal with no construction turret in reach, min 10-20", guns_unrepaired_share, "mean", 0.10, None),
]


AI_ROOTS = ("ai/Unstable/", "cpp/", "game-patches/")
MIN_GAMES = 12   # the release-gate batch size (memory: release gate, both factions, rich + normal maps)
REPO = Path(__file__).resolve().parent.parent
RECORDS = REPO / "runtime" / "contract"


def ai_code_key(head: str, patch_text: str) -> str:
    """The AI code a game ran: HEAD plus only the AI roots of the working-tree diff (a tools edit is not new AI)."""
    import hashlib
    keep = [s for s in re.split(r"(?m)^(?=diff --git )", patch_text or "")
            if any(s.startswith("diff --git a/" + r) for r in AI_ROOTS)]
    sha = hashlib.sha256("".join(keep).encode("utf-8", "replace")).hexdigest()[:12] if keep else "clean"
    return "%s-%s" % (head[:10], sha)


def games_code_key(dirs, us: str):
    keys = set()
    for d in dirs:
        prov = (json.loads((Path(d) / "result.json").read_text()).get("provenance") or {})
        for spec, p in prov.items():
            if us in spec and p.get("head"):
                text = (REPO / p["patch"]).read_text(encoding="utf-8", errors="replace") if p.get("patch") else ""
                keys.add(ai_code_key(p["head"], text))
    return keys


def games_tree(dirs, us: str):
    """The script trees our seats played, from the provenance a deploy writes (deploy_ai.py: tree)."""
    out = set()
    for d in dirs:
        prov = (json.loads((Path(d) / "result.json").read_text()).get("provenance") or {})
        for spec, p in prov.items():
            if us in spec:
                out.add(p.get("tree"))
    return out


def current_code_key() -> str:
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    import provenance
    p = provenance.capture()
    text = (REPO / p["patch"]).read_text(encoding="utf-8", errors="replace") if p.get("patch") else ""
    return ai_code_key(p["head"], text)


def passed(key: str) -> dict | None:
    f = RECORDS / ("%s.json" % key)
    return json.loads(f.read_text()) if f.exists() else None


SKIP_FILES = {"AIInfo.lua", "nnweights.as", "policydata.as"}   # what a release rewrites for itself


def tree_hash(variant_dir: Path) -> str:
    """The AI's own script and config, as a release copy holds it: every file under game-side, by path and content."""
    import hashlib
    h = hashlib.sha256()
    root = variant_dir / "game-side"
    for f in sorted(p for p in root.rglob("*") if p.is_file() and p.name not in SKIP_FILES):
        h.update(f.relative_to(root).as_posix().encode())
        h.update(f.read_bytes().replace(b"\r\n", b"\n"))
    return h.hexdigest()[:16]


def release_cleared(variant: str) -> dict | None:
    """A PASS record whose scripts are exactly this release's (deploy_ai.py refuses a release without one)."""
    want = tree_hash(REPO / "ai" / variant)
    for f in sorted(RECORDS.glob("*.json")):
        rec = json.loads(f.read_text())
        if rec.get("tree") == want:
            return rec
    return None


def agg(vals, how):
    vals = [v for v in vals if v is not None]
    if not vals:
        return None
    return statistics.median(vals) if how == "median" else sum(vals) / len(vals)


# A check fails only when it is worse than the release past its margin in this share of resampled batches (games
# drawn with replacement). Measured 11-17: on identical play (v0.5.15 vs v0.5.14, rv2-rv6) the point estimate failed
# ~2 of ~25 checks in every 20-40 game batch, a different two each time.
SURE = 0.9
RESAMPLES = 400


def worse_share(by_match, how, margin, rng):
    """by_match: [(our values, their values)] per game. Share of resamples where ours > theirs + margin."""
    n = len(by_match)
    hit = tot = 0
    for _ in range(RESAMPLES):
        pick = [by_match[rng.randrange(n)] for _ in range(n)]
        o = agg([v for ov, _t in pick for v in ov], how)
        t = agg([v for _o, tv in pick for v in tv], how)
        if o is None or t is None:
            continue
        tot += 1
        hit += o > t + margin
    return hit / tot if tot else 0.0


def main(argv):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("matches", nargs="+")
    ap.add_argument("--us", default="lane-", help="substring of our AI's version name (default: any lane)")
    ap.add_argument("--them", default=None, help="substring of the bar's version (default: every seat that is not us)")
    ap.add_argument("--md", action="store_true", help="print a markdown table (for results pages)")
    ap.add_argument("--record", action="store_true",
                    help="on PASS with >= %d games of one AI code, record it; a release deploy requires that record" % MIN_GAMES)
    ap.add_argument("--tree", default=None,
                    help="with --record: the games played ai/<tree> (a lane deployed with --from <tree>); every game's "
                         "provenance must carry that tree's hash, and the record is stored under it")
    a = ap.parse_args(argv)
    paths = []
    for p in a.matches:
        paths += [Path(x) for x in glob.glob(p)] or [Path(p)]
    seats = []
    for p in sorted(set(paths)):
        if (p / "result.json").exists() and (p / "infolog.txt").exists():
            seats += load(p)
    ours = [s for s in seats if a.us in s.ai]
    theirs = [s for s in seats if a.us not in s.ai and (a.them is None or a.them in s.ai)]
    if not ours or not theirs:
        print("contract: need seats of both (ours %d, theirs %d)" % (len(ours), len(theirs)))
        return 2
    fails = short = 0
    rows = []
    rng = random.Random(1)
    matches = sorted({s.match for s in seats})
    for name, fn, how, margin, aim in CHECKS:
        ov = {id(s): fn(s) for s in ours}
        tv = {id(s): fn(s) for s in theirs}
        o = agg(list(ov.values()), how)
        t = agg(list(tv.values()), how)
        if o is None or t is None:
            rows.append((name, o, t, aim, "n/a"))
            continue
        worse = o > t + margin
        sure = 0.0
        if worse:
            by_match = [([ov[id(s)] for s in ours if s.match == m], [tv[id(s)] for s in theirs if s.match == m])
                        for m in matches]
            sure = worse_share(by_match, how, margin, rng)
        bad = worse and sure >= SURE
        fails += bad
        miss = (aim is not None) and (o > aim + 1e-9)
        short += miss
        v = ("FAIL (worse than release, %.0f%% of resamples)" % (100 * sure) if bad
             else "worse, within noise (%.0f%% of resamples)" % (100 * sure) if worse
             else ("ok, short of aim" if miss else "ok"))
        rows.append((name, o, t, aim, v))
    games = len({s.match for s in seats})
    # HEAD TO HEAD (memory: release-gate-head-to-head -- no release without beating the previous one): a game is ours
    # when our side won, or at the time cap built more metal than theirs. Under half fails.
    ahead = 0
    for m in sorted({s.match for s in seats}):
        res = json.loads((Path(_MATCH_DIRS[m]) / "result.json").read_text())
        rb = res.get("result") if isinstance(res.get("result"), dict) else {}
        win = [w for w in (rb.get("winner_specs") or res.get("winner_specs") or []) if w]
        mine = sum(s.stats[-1].get("mBuiltReal", 0) for s in ours if s.match == m and s.stats)
        theirs_b = sum(s.stats[-1].get("mBuiltReal", 0) for s in theirs if s.match == m and s.stats)
        ahead += any(a.us in str(w) for w in win) if win else (mine > theirs_b)
    # A point test, not resampled like the checks above: the burden of proof is on the new code.
    h2h = ahead / max(1, games)
    h2h_bad = h2h < 0.5
    fails += h2h_bad
    rows.append(("games won or ahead", -h2h, -0.5, None, "FAIL (does not beat the release)" if h2h_bad else "ok"))
    fmt = lambda x, name: "-" if x is None else "%.2f" % (abs(x) if ("share" in name or "ahead" in name) else x)
    if a.md:
        print("| check | ours | release | his aim | verdict |\n|---|---|---|---|---|")
        for name, o, t, aim, v in rows:
            print("| %s | %s | %s | %s | %s |" % (name, fmt(o, name), fmt(t, name), fmt(aim, name), v))
        print("\nContract: **%s** over %d games (%d of our seats, %d release seats); %d check(s) short of his aim."
              % ("FAIL (%d)" % fails if fails else "PASS", games, len(ours), len(theirs), short))
    else:
        print("contract over %d games, %d of our seats vs %d release seats" % (games, len(ours), len(theirs)))
        for name, o, t, aim, v in rows:
            print("  %-22s ours %8s  release %8s  aim %5s  %s" % (name, fmt(o, name), fmt(t, name), fmt(aim, name), v))
        print("contract: %s; %d short of his aim" % ("FAIL (%d)" % fails if fails else "PASS", short))
    if a.record:
        dirs = sorted({str(p) for p in paths if (p / "result.json").exists()})
        want = None
        if a.tree:
            # a release's gate batch: the lane was materialised from ai/<tree>, and the record is that tree's
            want = tree_hash(REPO / "ai" / a.tree)
            played = games_tree(dirs, a.us)
            keys = {"%s-tree-%s" % (a.tree, want)} if played == {want} else {"%s (games: %s)" % (
                a.tree, sorted(str(x) for x in played))}
        else:
            keys = games_code_key(dirs, a.us)
        import anomaly
        bar = anomaly.latest_release()
        them = sorted({s.ai for s in theirs})
        if fails:
            print("contract: not recorded -- FAIL")
        elif not bar or any(bar not in t for t in them):
            print("contract: not recorded -- the bar must be the newest committed release %s, these games played %s"
                  % (bar, them))
        elif games < MIN_GAMES:
            print("contract: not recorded -- %d games, a release needs %d" % (games, MIN_GAMES))
        elif want is not None and keys != {"%s-tree-%s" % (a.tree, want)}:
            print("contract: not recorded -- the games' provenance does not carry ai/%s's tree %s: %s"
                  % (a.tree, want, sorted(keys)))
        elif len(keys) != 1:
            print("contract: not recorded -- the games ran %d different AI codes %s" % (len(keys), sorted(keys)))
        elif want is None and current_code_key() not in keys:
            print("contract: not recorded -- the AI code changed since these games (%s now, games ran %s)"
                  % (current_code_key(), sorted(keys)))
        else:
            key = keys.pop()
            RECORDS.mkdir(parents=True, exist_ok=True)
            (RECORDS / ("%s.json" % key)).write_text(json.dumps({
                "key": key, "tree": want or tree_hash(REPO / "ai" / "Unstable"), "games": games, "us": a.us,
                "them": them,
                "matches": sorted({s.match for s in seats}),
                "rows": [[n, o, t, aim, v] for n, o, t, aim, v in rows]}, indent=1))
            print("contract: recorded PASS for AI code %s" % key)
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
