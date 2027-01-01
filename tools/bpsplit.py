"""What each side had bought by a minute: constructors, rez bots, nano turrets, labs, extractors, other economy, army.

    python tools/bpsplit.py <match-dir>:<ally of ours, 0 or 1> ...

Cumulative metal (and counts, #) per side per game, averaged over the games given.
"""
import re,sys,collections
P=re.compile(r'\[BARAI_(PROD|BUILD)\] team=(\d+) ally=(\d+) frame=(\d+) .*?unit=(\w+) cost=(\d+)')
W=re.compile(r'\[BARAI_WASTE\] frame=(\d+) team=(\d+) mWaste=(\d+) mMade=(\d+)')
T=[2,4,6,8,10,12,15,20]
CON=re.compile(r'^(arm|cor)(ck|cv|ca|ch|ack|acv|aca|cs|csa|fark|consul|mls|decom|fast)$')
LABS=re.compile(r'(lab|vp|ap|hp|sy|gant)$')
tot={o:collections.defaultdict(float) for o in ('us','them')}
for arg in sys.argv[1:]:
    d,mine=arg.rsplit(':',1); mine=int(mine)
    o=lambda a:'us' if a==mine else 'them'
    team={}
    for l in open(d+'/infolog.txt',encoding='utf-8',errors='replace'):
        if 'BARAI_' not in l: continue
        m=P.search(l)
        if m:
            k,t,a,f,u,c=m.groups(); team[t]=int(a); t=int(f)/1800; c=int(c)
            if t>20: continue
            g='con' if CON.match(u) else 'rez' if re.search('necro|rectr',u) else 'nano' if 'nanotc' in u else None
            if g is None and k=='PROD': g='army'
            if g is None: g='lab' if LABS.search(u) else 'mex' if re.search('mex|moho|amex|exp$',u) else 'eco' if re.search('solar|advsol|win|fus|makr|mmkr|tide|geo|estor|mstor|uwes|uwms',u) else 'def/other'
            for x in T:
                if t<=x: tot[o(int(a))][(x,g)]+=c; tot[o(int(a))][(x,g+'#')]+=1
            continue
        m=W.search(l)
        if m:
            f,t,w,mm=map(int,m.groups()); x=f/1800
            for y in T:
                if abs(x-y)<0.02:
                    q=tot[o(team.get(str(t),0))]; q[(y,'made')]+=mm; q[(y,'waste')]+=w
n=len(sys.argv)-1
G=['made','waste','con','con#','rez','nano','nano#','lab','lab#','mex','mex#','eco','army','def/other']
print('cumulative per side per game, mean of',n)
print('min side '+' '.join(f'{g:>9}' for g in G))
for x in T:
    for w in ('us','them'): print(f'{x:3} {w:4} '+' '.join(f'{tot[w][(x,g)]/n:9.0f}' for g in G))
