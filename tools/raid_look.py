import sys,glob,json,time,numpy as np,torch; sys.path.insert(0,"C:/Users/apexe/WebstormProjects/bar-learned/tools"); import examples as ex, opening_net as on
torch.set_num_threads(6); g=ex.Game(glob.glob(sys.argv[1]+"/view-full/*.npz")[0]); c=ex.STAT_NAMES.index; R=g.raw; net=on.load_net(sys.argv[2],"cpu"); cx=g.size[0]/2; O=0; t0=time.time(); own=ex.KINDS.index("own"); T=[]
for i in range(12):
    a,b=90+i*2250,2190+i*2250; s=g.snapshot(a+70); m=s[(s[:,3]==0)&(R[s[:,2].astype(int),c("speed")]>60)&(np.abs(s[:,4]-cx)<700)&(R[s[:,2].astype(int),c("buildpower")]<=0)]; ids=set(m[:,1].astype(int))
    for f in range(a+150,b,420):
        k=int((g.orders[:,1]==0)[g.orders[:,0]<f].sum()) if 0 not in g.oreal_of else int((g.oreal_of[0]<f).sum()); e=g.example(0,f,None,k); B=on.collate([e],ctx=net.ctx)
        with torch.no_grad(): o=net(B)
        p=torch.sigmoid(o["act"].float())[0].item(); w=e[0][:,own]>0; l=o["sel"][0].float().numpy()[:len(w)]; q=np.where(w,np.exp(l-l[w].max()),0); q/=q.sum(); u=e[1]; r=np.isin(u,list(ids))&w; d=np.array([0]*len(u))
        S0=g.snapshot(f); dm={int(x[1]):int(x[2]) for x in S0}; so=np.array([g.sort_of(dm[int(x)]) if int(x) in dm else -1 for x in u]); T.append([i,p,q[r].sum(),r.sum(),w.sum(),*[q[w&(so==z)].sum() for z in range(7)]])
T=np.array(T); print("looks",len(T),"act %.2f"%T[:,1].mean(),"chance the raiders get the order %.4f"%T[:,2].mean(),"their share of units %.3f"%(T[:,3]/T[:,4]).mean()); print("chance by sort lab, extractor, energy, builder, nano, army, turret",np.round(T[:,5:].mean(0),3)); print("by raid",[round(float(T[T[:,0]==i,2].mean()),4) for i in range(12)],"%.0f s"%(time.time()-t0))
