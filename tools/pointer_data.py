#!/usr/bin/env python3
"""Lessons for the pointer network (12-26): a coarse map of what one player knew, and what his side did in the next minute.

    python tools/pointer_data.py build [--workers 6] [--every 30] [--limit 0]     views-full -> G:/bar-ai-archive/pointer/<x|y|s|meta>
    python tools/pointer_data.py look <n>                                          one lesson, printed as maps

A map is N x N cells of CELL elmos (bigger maps: bigger cells, told as a number). In (CH, all by what the player saw or remembered; enemy units known only
as a dot count as 100 metal): see CHANNELS. Metal is log2(1 + m) / 12 in a byte. Numbers (SCALARS) go beside it.
Out (T), each metal by cell in the next 60 s (go: at 45 s): go: where his moving army stands; attack: enemies he kills; trouble: what he loses to enemies;
foe: where the enemy's moving army really is now, seen or not (a lesson in guessing, never an input). Forward: the share of his army nearer the enemy's start
than his own at 45 s. Trade: metal killed / (killed + lost) in the 60 s."""
import json, os, sys, time, warnings   # noqa: E401
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
warnings.filterwarnings("ignore", message=".*NumPy version.*")
import examples      # noqa: E402
V, OUT = Path("G:/bar-ai-archive/views-full"), Path("G:/bar-ai-archive/pointer")
N, CELL, FPS, STEP = 32, 512, 30, 5       # STEP: seconds between looks at the recording (buildings are written every 10)
CHANNELS = ["map", "height", "steep", "spots", "army", "guns", "eco", "builders", "com", "a_army", "a_guns", "a_eco", "e_army", "e_guns", "e_eco",
            "e_army_mem", "e_army_age", "seen_age", "army_15", "e_army_15", "lost_60", "kill_60", "start", "e_start"]
SCALARS = ["minute", "cell", "metal_in", "metal_have", "energy_in", "army", "a_army", "e_army", "guns", "e_guns", "eco", "e_eco", "players", "lost_60", "kill_60"]
OUTS = ["go", "attack", "trouble", "foe"]
lg = lambda m: np.clip(np.log2(1 + m) / 12 * 255, 0, 255).astype(np.uint8)      # noqa: E731


def game(a):
    path, every, seed = a
    try:
        return path.name, lessons(path, every, np.random.default_rng(seed))
    except Exception as e:      # one bad recording is not the end of the set
        return path.name, "%s: %s" % (type(e).__name__, e)


def lessons(path, every, rng):
    z = np.load(path, allow_pickle=True)
    m = json.loads(str(z["meta"]))
    u, dead, econ = z["units"], z["dead"], z["econ"]
    st = examples.full_stats(z["stats"], m["stat_names"], m)[0]       # as the game's own reader has them
    box = examples.boxes_of(path, m["size"])
    ix = {k: i for i, k in enumerate(m["stat_names"])}
    W, H = m["size"]
    cell = max(CELL, int(np.ceil(max(W, H) / N / 64)) * 64)
    teams = {int(t): v for t, v in m["teams"].items() if not v.get("ai") and "skill" in v and "won" in v}
    if len(teams) < 2 or not any(v["won"] for v in teams.values()): return None
    allies = m["allies"]
    s = lambda k: st[:, ix[k]]      # noqa: E731
    mob, armed, bld = s("speed") > 0, (s("ground_dps") > 0) | (s("aa_dps") > 0), s("buildpower") > 0
    metal = np.minimum(s("metal"), 1e5)
    army_d, guns_d, eco_d, con_d = mob & armed & ~bld, ~mob & armed, ~mob & ~armed, mob & bld & (s("factory") == 0)
    com_d = con_d & armed & (s("metal_make") > 0)
    con_d = con_d & ~com_d
    worth = metal.copy()
    ally_of = np.full(256, -1, int)
    for t, v in m["teams"].items(): ally_of[int(t)] = v["ally"]
    bit = {al: i for i, al in enumerate(allies)}
    cx, cz = lambda x: np.clip((x / cell).astype(int), 0, N - 1), lambda q: np.clip((q / cell).astype(int), 0, N - 1)

    def grid(x, zz, w):
        return np.bincount(cz(zz) * N + cx(x), weights=w, minlength=N * N).reshape(N, N)
    # what never changes
    hs, he = int(z["hstep"]), z["heights"].astype(np.float32)
    gz, gx = np.indices(he.shape)
    k = (np.minimum((gz * hs + hs / 2) // cell, N - 1) * N + np.minimum((gx * hs + hs / 2) // cell, N - 1)).astype(int).ravel()
    n = np.maximum(np.bincount(k, minlength=N * N), 1)
    mean = np.bincount(k, weights=he.ravel(), minlength=N * N) / n
    sl = np.hypot(*np.gradient(he, hs)).ravel()
    on = (np.bincount(k, minlength=N * N) > 0).reshape(N, N)
    flat = np.stack([on * 255, np.clip((mean - np.median(he)) / 400 * 64 + 128, 0, 255).reshape(N, N) * on,
                     np.clip(np.bincount(k, weights=sl, minlength=N * N) / n * 200, 0, 255).reshape(N, N)]).astype(np.uint8)
    spots = np.clip(grid(z["spots"][:, 0], z["spots"][:, 1], np.ones(len(z["spots"]))) * 60, 0, 255).astype(np.uint8)
    # rows by second; buildings come every 10 s: each unit's newest row is carried
    f = u[:, 0].astype(int)
    order = np.argsort(f, kind="stable"); u, f = u[order], f[order]
    secs = np.unique(f); at = {q: (np.searchsorted(f, q), np.searchsorted(f, q, "right")) for q in secs}
    end = secs[-1]
    ids, code = np.unique(u[:, 1].astype(int), return_inverse=True)
    d_of = np.zeros(len(ids), int); d_of[code] = u[:, 2].astype(int)
    gone = np.full(len(ids), 1 << 40); j = np.searchsorted(ids, dead[:, 1].astype(int)); ok = (j < len(ids)); ok[ok] = ids[j[ok]] == dead[ok, 1].astype(int)
    gone[j[ok]] = dead[ok, 0].astype(int)
    now = np.full((len(ids), 5), -1.0)      # frame, team, x, z, built
    KN = len(allies)
    seen = np.full((KN, len(ids), 3), -1.0)     # frame, x, z an enemy was last seen or on radar, by each side
    knows = np.zeros((KN, len(ids)), bool)      # what it is
    last_look = np.full((KN, N, N), -1e9)
    d_team, d_x, d_z, d_f, d_by = dead[:, 3].astype(int), dead[:, 4], dead[:, 5], dead[:, 0], dead[:, 6].astype(int)
    d_m = metal[dead[:, 2].astype(int)]
    by_foe = (d_by >= 0) & (ally_of[np.clip(d_by, 0, 255)] >= 0) & (ally_of[np.clip(d_by, 0, 255)] != ally_of[d_team])
    start = {}
    for t in teams:
        r = u[(u[:, 3] == t)][:1]
        if len(r): start[t] = (float(r[0, 4]), float(r[0, 5]))
    want = {t: 90 * FPS + int(rng.integers(0, every)) * FPS for t in start}
    back = {}       # army maps 15 s ago
    X, Y, S, M = [], [], [], []
    radius = np.maximum(s("sight"), 0)
    # the future: positions of moving armies at a second
    def army_at(q, t):
        q = secs[min(np.searchsorted(secs, q), len(secs) - 1)]
        a0, b0 = at[q]; r = u[a0:b0]; dd = r[:, 2].astype(int)
        r = r[(r[:, 3] == t) & army_d[dd] & (r[:, 9] >= 1)]
        return r[:, 4], r[:, 5], metal[r[:, 2].astype(int)]
    every = int(every * max(1, len(start) / 4))
    for q in secs[secs % (STEP * FPS) == 0]:
        a0, b0 = at[q]; r, c = u[a0:b0], code[a0:b0]
        now[c] = np.stack([r[:, 0], r[:, 3], r[:, 4], r[:, 5], r[:, 9]], 1)
        sight = r[:, 10].astype(int); al = ally_of[r[:, 3].astype(int)]
        for i in range(KN):
            b = (sight >> (2 * i)) & 3
            v = (al != allies[i]) & (b > 0)
            seen[i, c[v]] = np.stack([r[v, 0], r[v, 4], r[v, 5]], 1)
            knows[i, c[v & ((b & 1) > 0)]] = True
            mine = al == allies[i]
            R = radius[d_of[c[mine]]]
            if mine.any():       # which cells its own units look at: the cells within half their sight
                xx, zz = r[mine, 4], r[mine, 5]
                for ox, oz in ((0, 0), (.6, 0), (-.6, 0), (0, .6), (0, -.6)):
                    last_look[i, cz(zz + oz * R), cx(xx + ox * R)] = q
        if q > end - 60 * FPS: break
        due = [t for t in start if q >= want[t]]
        alive = (now[:, 0] >= 0) & (gone > q) & ((now[:, 0] >= q - 2) | (~mob[d_of] & (now[:, 0] >= q - 25 * FPS)))
        done = now[:, 4] >= 1
        own_ally = np.where(now[:, 1] >= 0, ally_of[np.clip(now[:, 1].astype(int), 0, 255)], -1)
        for t in start:
            i = bit[teams[t]["ally"]]
            mine = alive & (now[:, 1] == t); mates = alive & (own_ally == teams[t]["ally"]) & ~mine
            foe = (own_ally >= 0) & (own_ally != teams[t]["ally"]) & (seen[i, :, 0] >= 0)
            # a building is remembered until its place is looked at and it is gone; a moving unit until 120 s have gone by or it was seen to die
            sx, sz, sf = seen[i, :, 1], seen[i, :, 2], seen[i, :, 0]
            looked = last_look[i, cz(np.maximum(sz, 0)), cx(np.maximum(sx, 0))]
            building = knows[i] & ~mob[d_of]
            foe &= ~(building & (gone <= q) & (looked > gone)) & (building | (q - sf < 120 * FPS)) & ~((gone <= q) & (sf >= gone - np.where(mob[d_of], 5, 11) * FPS))      # its last look (5 s, buildings 10) before it fell: seen to die
            w = np.where(knows[i], worth[d_of], 100.0)
            foe_army = foe & (~knows[i] | army_d[d_of]); fresh = q - sf <= 2
            g_army = grid(now[mine & army_d[d_of] & done, 2], now[mine & army_d[d_of] & done, 3], worth[d_of[mine & army_d[d_of] & done]])
            v = foe_army & fresh; e_now = grid(sx[v], sz[v], w[v])
            h = back.setdefault(t, []); h.append((q, g_army, e_now)); back[t] = h = [x for x in h if q - x[0] <= 20 * FPS]
            if t not in due: continue
            want[t] = q + int((every + rng.integers(-5, 6)) * FPS)
            G = lambda who, kind, need=True: grid(now[k2 := (who & kind[d_of] & (done | (not need))), 2], now[k2, 3], worth[d_of[k2]])     # noqa: E731
            v2 = foe_army & ~fresh; mem = grid(sx[v2], sz[v2], w[v2])
            age = np.zeros(N * N); np.maximum.at(age, cz(sz[v2]) * N + cx(sx[v2]), 1 - (q - sf[v2]) / (120 * FPS)); age = age.reshape(N, N)
            kf = lambda kind: grid(sx[k3 := (foe & knows[i] & kind[d_of])], sz[k3], worth[d_of[k3]])     # noqa: E731
            old = min(h, key=lambda x: abs(q - 15 * FPS - x[0]))
            past, fut = (d_f > q - 60 * FPS) & (d_f <= q) & by_foe, (d_f > q) & (d_f <= q + 60 * FPS) & by_foe
            lost, kill = past & (d_team == t), past & (d_by == t)
            pt = np.zeros((2, N, N), np.uint8); sxz = start[t]; pt[0, int(cz(np.array(sxz[1]))), int(cx(np.array(sxz[0])))] = 255
            foes = [start[o] for o in start if teams[o]["ally"] != teams[t]["ally"]]
            eb = box[box[:, 0] != teams[t]["ally"]]
            if len(eb):        # every player sees the start boxes, not the spots: the sixteenth of the map the middle of the enemy's boxes lies in
                c4x, c4z = int((eb[:, 1] + eb[:, 3]).mean() / 2 / W * 3.999), int((eb[:, 2] + eb[:, 4]).mean() / 2 / H * 3.999)
                gx4, gz4 = (np.arange(N) + .5) * cell / W * 4, (np.arange(N) + .5) * cell / H * 4
                pt[1] = 255 * ((gz4.astype(int) == c4z)[:, None] & (gx4.astype(int) == c4x)[None])
            maps = [G(mine, guns_d), G(mine, eco_d), G(mine, con_d), G(mine, com_d), G(mates, army_d), G(mates, guns_d), G(mates, eco_d), e_now, kf(guns_d), kf(eco_d), mem]
            LO, KI = grid(d_x[lost], d_z[lost], d_m[lost]), grid(d_x[kill], d_z[kill], d_m[kill])
            x = np.concatenate([flat, spots[None], np.stack([lg(g_army)] + [lg(p) for p in maps]), (age * 255).astype(np.uint8)[None],
                                np.clip(255 * np.exp(-(q - last_look[i]) / (60 * FPS)), 0, 255).astype(np.uint8)[None],
                                lg(old[1])[None], lg(old[2])[None], lg(LO)[None], lg(KI)[None], pt])
            assert len(x) == len(CHANNELS)
            ax, az, am = army_at(q + 45 * FPS, t)
            lost, kill = fut & (d_team == t), fut & (d_by == t)
            tf = alive & (own_ally >= 0) & (own_ally != teams[t]["ally"]) & army_d[d_of] & done
            y = np.stack([grid(ax, az, am), grid(d_x[kill], d_z[kill], d_m[kill]), grid(d_x[lost], d_z[lost], d_m[lost]), grid(now[tf, 2], now[tf, 3], worth[d_of[tf]])])
            fo = np.mean(foes, 0) if foes else np.array(sxz)
            forward = float((am * (np.hypot(ax - fo[0], az - fo[1]) < np.hypot(ax - sxz[0], az - sxz[1]))).sum() / max(am.sum(), 1)) if am.sum() > 0 else -1
            kl, ls = d_m[kill].sum(), d_m[lost].sum()
            e = econ[(econ[:, 1] == t) & (econ[:, 0] <= q)]; e = e[-1] if len(e) else np.zeros(12)
            L2 = lambda v: np.log2(1 + max(float(v), 0)) / 12       # noqa: E731
            S.append([q / FPS / 60 / 30, cell / 1024, L2(e[5]), L2(e[2]), L2(e[10]), L2(g_army.sum()), L2(maps[4].sum()), L2(e_now.sum() + mem.sum()), L2(maps[0].sum()),
                      L2(maps[8].sum()), L2(maps[1].sum()), L2(maps[9].sum()), len(start) / 16, L2(LO.sum()), L2(KI.sum())])
            X.append(x); Y.append(np.stack([lg(p) for p in y])); M.append([q, t, teams[t]["won"], forward, kl / (kl + ls) if kl + ls > 0 else -1, kl + ls, teams[t]["skill"]])
    if not X: return None
    return np.stack(X), np.stack(Y), np.array(S, np.float32), np.array(M, np.float32)


def build(workers, every, limit):
    OUT.mkdir(parents=True, exist_ok=True)
    L = sorted(V.glob("*.npz"))
    np.random.default_rng(1).shuffle(L)
    if limit: L = L[:limit]
    L.sort(key=lambda p: -p.stat().st_size)         # the long ones first
    fx, fy = open(OUT / "x.u8", "wb"), open(OUT / "y.u8", "wb")
    S, M, names, bad, t0 = [], [], [], [], time.time()
    with ProcessPoolExecutor(workers) as ex:
        for k, (name, r) in enumerate(ex.map(game, [(p, every, i) for i, p in enumerate(L)])):
            if r is None or isinstance(r, str): bad.append((name, r)); continue
            x, y, s2, m2 = r
            fx.write(x.tobytes()); fy.write(y.tobytes()); S.append(s2); M.append(np.concatenate([m2, np.full((len(m2), 1), len(names))], 1)); names.append(name)
            if k % 100 == 0: print("%d of %d games, %d lessons, %.0f s" % (k, len(L), sum(map(len, S)), time.time() - t0), flush=True)
    fx.close(); fy.close()
    np.savez(OUT / "side.npz", s=np.concatenate(S), m=np.concatenate(M), names=np.array(names), channels=CHANNELS, scalars=SCALARS, outs=OUTS)
    print("done: %d games, %d lessons, %.0f s; left out %d: %s" % (len(names), sum(map(len, S)), time.time() - t0, len(bad), [b for b in bad if b[1]][:4]))


def look(n):
    z = np.load(OUT / "side.npz"); c = len(CHANNELS)
    x = np.memmap(OUT / "x.u8", np.uint8, "r").reshape(-1, c, N, N)[n]; y = np.memmap(OUT / "y.u8", np.uint8, "r").reshape(-1, len(OUTS), N, N)[n]
    print(z["names"][int(z["m"][n, 7])], dict(zip(["frame", "team", "won", "forward", "trade", "fought", "skill"], z["m"][n].round(2).tolist()))); print(dict(zip(SCALARS, z["s"][n].round(2).tolist())))
    on = x[0] > 0; rows, cols = np.flatnonzero(on.any(1)), np.flatnonzero(on.any(0))
    for names, A in ((CHANNELS, x), (OUTS, y)):
        for i in range(0, len(names), 6):
            print("  ".join(q.ljust(len(cols)) for q in names[i:i + 6]))
            for r in rows: print("  ".join("".join(" .:-=+*#%@"[int(v) * 9 // 255] if v else "'" for v in A[j, r, cols]) for j in range(i, min(i + 6, len(names)))))


if __name__ == "__main__":
    a = sys.argv[1:]
    o = lambda n, d: int(a[a.index(n) + 1]) if n in a else d      # noqa: E731
    if a[:1] == ["build"]: build(o("--workers", 6), o("--every", 30), o("--limit", 0))
    elif a[:1] == ["look"]: look(int(a[1]))
    else: print(__doc__)
