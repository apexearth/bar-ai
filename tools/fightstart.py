import re,json,collections,glob,sys,statistics as st
"""Who starts each fight, at what odds, and what each side lost: python tools/fightstart.py <batch> [<batch>...] (minutes 6-24, own AI named by US)."""
R=re.compile(r'(\w+)=(\S+)');A=re.compile(r'\[BARAI_ARMY\] frame=(\d+) team=(\d+) n=\d+ part=\S+ (.*)');U=re.compile(r'(\d+):(\w+):(-?\d+):(-?\d+)')
US=__import__('os').environ.get('US','unlock')
B=collections.defaultdict(lambda:[0,0.,0.,0]);W=collections.defaultdict(lambda:[0,0.,0.]);g=0;frac=[]
for a in sys.argv[1:]:
  for d in glob.glob(f'matches/{a}/cc4-s*'):
    try:r=json.load(open(d+'/result.json'))
    except Exception:continue
    g+=1;us={t['team'] for t in r['teams'] if US in str(t.get('version'))+str(t['spec'])}
    side={x['team']:('o' if x['ally'] in us else 't') for x in r['stats'] if 'ally' in x};P=collections.defaultdict(list);D=[];cost={};hx=collections.defaultdict(list);TW=[]
    for l in open(d+'/infolog.txt',errors='replace'):
        m=A.search(l)
        if m:
            k=int(m[1])//300;o=side.get(int(m[2]))
            for i,u,x,z in U.findall(m[3]):
                if u[3:6]!='com':P[k].append((o,u,float(x),float(z),i))
        elif 'BARAI_DEATH]' in l or 'BARAI_BUILD]' in l:
            v=dict(R.findall(l))
            if 'frame' not in v or 'unit' not in v:continue
            f=int(v['frame']);o=side.get(int(v['team']));x,z=float(v['x']),float(v['z'])
            if 'BUILD]' in l:
                if f<1800:hx[o].append((x,z))
                if v['unit'][3:] in('llt','hllt','beamer','hlt','rl','maw','claw','pun','guard','amb','pit','ferret','anni','doom','vipe','toast'):TW.append((o,f,x,z))
            else:
                cost[v['unit']]=float(v.get('cost',0))
                if v.get('mob')=='1' and v.get('atkteam','-1')!='-1' and v['unit'][3:6]!='com' and v['unit'][3:] not in('ck','cv','ack','acv','necro','rectr'):D.append((f,o,x,z,cost[v['unit']]))
    H={o:(sum(p[0] for p in hx[o])/len(hx[o]),sum(p[1] for p in hx[o])/len(hx[o])) for o in hx if hx[o]}
    if len(H)<2:continue
    C=[]
    for e in sorted(D):
        for c in C:
            if e[0]-c['l']<300 and (e[2]-c['x'])**2+(e[3]-c['z'])**2<900**2:
                c['l']=e[0];c[e[1]]+=e[4];break
        else:C.append({'s':e[0],'l':e[0],'x':e[2],'z':e[3],'o':0.,'t':0.});C[-1][e[1]]+=e[4]
    tot={'o':0,'t':0}
    for c in C:
        if c['s']<6*1800 or c['s']>24*1800 or c['o']+c['t']<400:continue
        k=max(c['s']//300-1,0);M={'o':0.,'t':0.};all_={'o':0.,'t':0.}
        for o,u,x,z,i in P.get(k,()):
            m=cost.get(u,100);all_[o]+=m
            if (x-c['x'])**2+(z-c['z'])**2<1100**2:M[o]+=m
        q=M['o']/max(M['t'],1);b='outnumbered <0.9' if q<.9 else 'even or better'
        near={'o':0.,'t':0.}
        for o,u,x,z,i in P.get(k,()):
            if (x-c['x'])**2+(z-c['z'])**2<2600**2:near[o]+=cost.get(u,100)
        def clos(o,e):
            now={i:(x,z,cost.get(u,100)) for q_,u,x,z,i in P.get(k,()) if q_==o and (x-c['x'])**2+(z-c['z'])**2<1100**2}
            old={i:(x,z) for q_,u,x,z,i in P.get(k-2,()) if q_==o};n=w=0.
            for i,(x,z,m) in now.items():
                if i in old:n+=m*(((old[i][0]-c['x'])**2+(old[i][1]-c['z'])**2)**.5-((x-c['x'])**2+(z-c['z'])**2)**.5);w+=m
            return n/w if w else 0
        a,e=clos('o','t'),clos('t','o')
        who='we walk in' if a>150 and a>1.5*e else 'they come to us' if e>150 and e>1.5*a else 'both move in' if a>150 else 'standing'
        V=W[b,who];V[0]+=1;V[1]+=c['o'];V[2]+=c['t'];B[b,who][1]+=near['o']>near['t'];B[b,who][2]+=near['o']/max(M['o'],50)
T=sum(v[1] for v in W.values())
print(' '.join(sys.argv[1:]),g,'games')
for k,v in sorted(W.items()):print(f"  {k[0]:17s} {k[1]:16s} {v[0]/g:5.1f} a game | we lost {v[1]/g:6.0f} ({100*v[1]/T:.0f}%) / they {v[2]/g:6.0f} = {v[2]/max(v[1],1):.2f} | we had more within 2600: {100*B[k][1]/v[0]:.0f}%")
