"""Light (speed 70 and up) and slow army units near a visible enemy: in range of it, on the move, or standing out of range; and in range of what cannot shoot back. Ours against players. python tools/light_units.py (globs inside)"""
import sys,glob,time; sys.path.insert(0,__file__.replace("\\","/").rsplit("/",1)[0]); from collections import Counter; import numpy as np, examples as ex; from approach import barb
c=ex.STAT_NAMES.index
def side(g,t,H):
    R=g.raw; arm=(R[:,c("speed")]>0)&(R[:,c("fly")]<=0)&(R[:,c("ground_dps")]>0)&(R[:,c("buildpower")]<=0)&(R[:,c("range")]>0); al=g.ally_of(t); e,ef=g.eview[al],g.eframes[al]; end=min(int(g.ufr.max()),g.gave_up.get(t,1<<30)); cost=R[:,c("metal")] if "metal" in ex.STAT_NAMES else R[:,c("cost")]
    for f in range(5400,end,300):
        i,j=np.searchsorted(ef,[f-60,f],side="right")
        s=g.snapshot(f); m=s[(s[:,3]==t)&arm[s[:,2].astype(int)]&(s[:,9]>=1)]; H["army"]+=cost[m[:,2].astype(int)].sum(); H["looks"]+=1
        if j<=i or not len(m): continue
        q=ex.last_per_uid(e[i:j]); q=q[R[q[:,2].astype(int),c("fly")]<=0]
        if not len(q): continue
        d=np.hypot(m[:,None,4]-q[None,:,4],m[:,None,5]-q[None,:,5]); r=R[m[:,2].astype(int),c("range")]; near=d.min(1); v=R[m[:,2].astype(int),c("speed")]; soft=R[q[:,2].astype(int),c("ground_dps")]<=0; ds=np.where(soft[None],d,1e9).min(1)
        for n,k in (("light",v>=70),("slow",v<70)):
            z=k&(near<800); H[n,"near"]+=z.sum(); H[n,"in range"]+=(z&(near<r*1.02)).sum(); H[n,"closing"]+=(z&(near>=r*1.02)&(np.hypot(m[:,6],m[:,7])>.3)).sum(); H[n,"soft near"]+=(k&(ds<800)).sum(); H[n,"on soft"]+=(k&(ds<r*1.02)).sum()
        z=near<800
        if z.any():
            cen=m[z][:,4:6].mean(0); H["share of army at it"]+=cost[m[z][:,2].astype(int)].sum()/max(cost[m[:,2].astype(int)].sum(),1); H["meets"]+=1
def show(n,k,H):
    print(n,k,"sides; army standing (metal) %.0f; share of the army near a visible enemy when any is %.0f%%"%(H["army"]/max(H["looks"],1),100*H["share of army at it"]/max(H["meets"],1)))
    for x in("light","slow"): N=max(H[x,"near"],1); print("  %s units within 800 of a visible enemy %d: in range %.0f%%, on the move %.0f%%, standing out of range %.0f%%; near a building or builder that cannot shoot: in range of it %.0f%%"%(x,H[x,"near"],100*H[x,"in range"]/N,100*H[x,"closing"]/N,100*(1-(H[x,"in range"]+H[x,"closing"])/N),100*H[x,"on soft"]/max(H[x,"soft near"],1)))
for n,G in (("this game",glob.glob("G:/bar-ai-archive/watch-reads/20261225-224729/view-full/*.npz")),("ours 12-25",glob.glob("G:/bar-ai-archive/native-smoke/20261225-*/view-full/*.npz"))):
    H,k=Counter(),0
    for p in G:
        g=ex.Game(p)
        for t in g.players():
            if t not in barb(p): side(g,t,H); k+=1
    show(n,k,H)
H,k,t0=Counter(),0,time.time(); L=sorted({x.strip() for x in open("G:/bar-ai-archive/tools-scratch/next-games.txt",encoding="utf-8") if "Isidis" in x or "Comet" in x})
for x in np.random.default_rng(6).permutation(L):
    if time.time()-t0>35: break
    g=ex.Game(ex.VIEWS/x); T=[t for t in g.players() if not g.teams[t].get("ai")]
    if len(T)==2:
        for t in T: side(g,t,H); k+=1
show("players",k,H)
