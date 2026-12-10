#!/usr/bin/env python3
"""Runs the defend measurement (s6_defend, the Fable session 11-30): every arm x seed as one scripted gym run of 48
tries, the rules army forced (no model), up to one engine per lane and never more than --max-engines headless engines
on the machine (everyone's counted). Stops its engines within 30 s of his game starting and reruns those jobs once
his bot logs have been quiet 5 minutes. A job is done when a match folder holds its 48 [BARAI_DEFEND] tries.

    python tools/armynet/defend_run.py [--arms held,sent,matched] [--seeds 1-20] [--lanes armynet,gym3,blitz2]
        [--max-engines 4] [--minutes 240] [--dry]
"""
import re
import subprocess
import sys
import time
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "tools"))
sys.path.insert(0, str(REPO / "tools" / "armynet"))
import mp_archive  # noqa: E402

SCEN = "s6_defend"   # --scenario: s6_corners (the 4-corner cut) or s6_defend
TRIES = 48           # read from the scenario file's defend.tries
# arms beyond the scripted ones (held / sent / matched): our AI's own army, and G2 served by serve_guards with G2's
# flags, without and with the defend rule (tools/armynet/defend.py)
G2 = str(REPO / "runtime" / "armynet" / "enemy1-absent" / "model-010000.pt")
G2_FLAGS = "--forces --learned --rally --arc --fbias -0.19 --cluster-fight --force-idle --absent"
ARM_ARGS = {
    "rules": ["--rules", "--label", "rules"],
    "g2": ["--serve", "serve_guards.py", "--init", G2, "--flags=" + G2_FLAGS, "--label", "g2"],
    "g2def": ["--serve", "serve_guards.py", "--init", G2, "--flags=" + G2_FLAGS + " --defend", "--label", "g2def"],
    "g2grow": ["--serve", "serve_guards.py", "--init", G2, "--flags=" + G2_FLAGS + " --defend-grow", "--label", "g2grow"],
    "g2grid": ["--serve", "serve_guards.py", "--init", G2, "--flags=" + G2_FLAGS + " --defend-grid", "--label", "g2grid"],
    "g2gridc": ["--serve", "serve_guards.py", "--init", G2, "--flags=" + G2_FLAGS + " --defend-grid-contact",
                "--label", "g2gridc"],
    "g2gridw": ["--serve", "serve_guards.py", "--init", G2, "--flags=" + G2_FLAGS + " --defend-grid-weigh",
                "--label", "g2gridw"],
}
LINE = re.compile(r"\[BARAI_DEFEND\] try=(\d+) seed=(\d+) arm=(\w+)")


def done_jobs():
    have = {}
    for inf in (REPO / "matches").glob("gym-%s-*/infolog.txt" % SCEN):
        tries = {}
        for ln in inf.read_text(encoding="utf-8", errors="replace").splitlines():
            m = LINE.search(ln)
            if m:
                tries.setdefault((int(m.group(2)), m.group(3)), set()).add(int(m.group(1)))
        for k, v in tries.items():
            have[k] = max(have.get(k, 0), len(v))
    return {k for k, n in have.items() if n >= TRIES}


def engines():
    out = subprocess.run(["powershell", "-NoProfile", "-Command",
                          "(Get-Process spring-headless -ErrorAction SilentlyContinue | Measure-Object).Count"],
                         capture_output=True, text=True).stdout.strip()
    return int(out or 0)


def kill_tree(p):
    subprocess.run(["taskkill", "/T", "/F", "/PID", str(p.pid)], capture_output=True)


def wait_quiet():
    q = 0
    while q < 10:
        q = 0 if mp_archive.his_game_running() else q + 1
        time.sleep(30)


def seeds_of(s):
    a, _, b = s.partition("-")
    return list(range(int(a), int(b or a) + 1))


def main(a):
    def opt(n, d):
        return a[a.index(n) + 1] if n in a else d
    global SCEN, TRIES
    SCEN = opt("--scenario", SCEN)
    m = re.search(r"tries\s*=\s*(\d+)", (REPO / "game-patches" / "arena_scenarios" / (SCEN + ".lua")).read_text())
    TRIES = int(m.group(1)) if m else TRIES
    arms = opt("--arms", "held,sent,matched").split(",")
    seeds = seeds_of(opt("--seeds", "1-20"))
    lanes = opt("--lanes", "armynet,gym3,blitz2").split(",")
    max_e = int(opt("--max-engines", "4"))
    minutes = opt("--minutes", "240")
    jobs = [(s, arm) for s in seeds for arm in arms]
    done = done_jobs()
    todo = [j for j in jobs if j not in done]
    print("defend: %d jobs, %d done, %d to run on %s" % (len(jobs), len(jobs) - len(todo), len(todo), lanes), flush=True)
    if "--dry" in a:
        return 0
    running = {}   # lane -> (job, Popen)
    tries_of = {}  # job -> failed runs (his game's stops not counted)
    while todo or running:
        if mp_archive.his_game_running():
            for lane, (job, p) in list(running.items()):
                kill_tree(p)
                todo.insert(0, job)
                print("%s his game: stopped seed %d %s on %s" % (time.strftime("%H:%M"), job[0], job[1], lane), flush=True)
            running = {}
            wait_quiet()
            continue
        for lane, (job, p) in list(running.items()):
            if p.poll() is not None:
                del running[lane]
                ok = job in done_jobs()
                print("%s seed %d %s on %s: %s" % (time.strftime("%H:%M"), job[0], job[1], lane,
                                                   "done" if ok else "INCOMPLETE (rc %s)" % p.returncode), flush=True)
                if not ok:
                    tries_of[job] = tries_of.get(job, 0) + 1
                    if tries_of[job] < 3:   # a run that fails three times is reported, not retried for ever
                        todo.append(job)
        free = [ln for ln in lanes if ln not in running]
        while todo and free and engines() < max_e:
            job, lane = todo.pop(0), free.pop(0)
            cmd = [sys.executable, "-u", str(REPO / "tools" / "armynet" / "gym_actor.py"), "--scenario", SCEN,
                   "--seed", str(job[0]), "--lane", lane, "--minutes", minutes] + ARM_ARGS.get(job[1], ["--control", job[1]])
            log = REPO / "runtime" / "armynet" / "defend" / ("%s-seed%02d-%s.log" % (SCEN, job[0], job[1]))
            log.parent.mkdir(parents=True, exist_ok=True)
            running[lane] = (job, subprocess.Popen(cmd, stdout=open(log, "w"), stderr=subprocess.STDOUT))
            print("%s seed %d %s on %s" % (time.strftime("%H:%M"), job[0], job[1], lane), flush=True)
            time.sleep(20)   # let the engine start before the next count
        time.sleep(10)
    print("defend: all jobs done", flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
