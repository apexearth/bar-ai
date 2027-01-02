"""Extractors with and without a tower within 500, minutes 0-12, ours and theirs: how long each stood and how many an enemy
took. python tools/mexcover.py <match dir>... ; a side is ours when its AI name holds --ours (default: the lane name unlock)."""
import sys,re,json,collections
GUN=re.compile(r'^(llt|hllt|hlt|beamer|maw|claw|guard|pun)$')
T=[collections.Counter(),collections.Counter()]; N=[collections.Counter(),collections.Counter()]; delay=[[],[]]
A=sys.argv[1:]; OURS='unlock'
if '--ours' in A:
    i=A.index('--ours'); OURS=A[i+1]; del A[i:i+2]
for p in A:
    res=json.load(open(p+'/result.json')); o=0 if OURS in str(res['teams'][0]) else 1
    ally={int(q['team']):q['ally'] for q in res['stats']}
    B=[];D={}
    for l in open(p+'/infolog.txt',errors='ignore'):
        if '[BARAI_BUILD]' not in l and '[BARAI_DEATH]' not in l: continue
        d=dict(re.findall(r'(\w+)=(\S+)',l)); t=int(d['team'])
        if t not in ally: continue
        if '[BARAI_BUILD]' in l: B.append((int(d['frame']),int(ally[t]!=o),d['unit'][3:],float(d['x']),float(d['z']),d['uid']))
        else: D.setdefault(d['uid'],[]).append((int(d['frame']),ally.get(int(d['atkteam'])) not in(None,ally[t])))
    def end(r): return min([e for e in D.get(r[5],[]) if e[0]>=r[0]] or [(10**9,False)])
    for s in (0,1):
        tw=[(r,end(r)[0]) for r in B if r[1]==s and GUN.match(r[2])]
        for r in B:
            if r[1]!=s or r[2]!='mex' or r[0]>=21600: continue
            e,foe=end(r); stop=min(e,21600); N[s]['mex']+=1
            g=[(max(t[0],r[0]),te) for t,te in tw if (t[3]-r[3])**2+(t[4]-r[4])**2<500**2 and te>r[0]]
            f=min([a for a,_ in g] or [10**9])
            if f<stop: delay[s].append((f-r[0])/1800)
            else: N[s]['never']+=1
            for fr in range(r[0],stop,300): T[s]['g' if any(a<=fr<b for a,b in g) else 'u']+=1
            if foe and e<21600: T[s]['gl' if any(a<=e<=b+30 for a,b in g) else 'ul']+=1
            # does a bare one live its first five minutes
            if r[0]<21600-9000 and not any(a<r[0]+9000 for a,b in g): N[s]['bare5']+=1; N[s]['bare5lost']+=int(foe and e<r[0]+9000)
for s,n in ((0,'US  '),(1,'THEM')):
    t=T[s]; q=sorted(delay[s]) or [0]
    print(n,'guarded: %.0f min, %d lost, %.3f/min | bare: %.0f min, %d lost, %.3f/min | share of time guarded %.0f%% | extractors %d, never guarded %d | first guard after median %.1f min | bare ones lost within 5 min: %d of %d'%(t['g']/6,t['gl'],t['gl']/max(t['g']/6,1),t['u']/6,t['ul'],t['ul']/max(t['u']/6,1),100*t['g']/max(t['g']+t['u'],1),N[s]['mex'],N[s]['never'],q[len(q)//2],N[s]['bare5lost'],N[s]['bare5']))
