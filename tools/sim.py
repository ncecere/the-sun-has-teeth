"""Parallel balance report. python3 tools/sim.py --policy smart --n 20 [--rank 0] [--heroes a,b]
Splits seeds over worker processes and leaves two cores free."""
import argparse, json, os, subprocess, statistics as st
from collections import Counter, defaultdict
from concurrent.futures import ThreadPoolExecutor
ap=argparse.ArgumentParser(); ap.add_argument('--policy',default='smart'); ap.add_argument('--n',type=int,default=20); ap.add_argument('--rank',default='0')
ap.add_argument('--heroes',default='breakwater,mirror,gardener,astronomer,puller'); ap.add_argument('--out'); ap.add_argument('--first',type=int,default=0); a=ap.parse_args()
bad=set(a.policy.split(","))-{"random","greedy","guard","never_feed","always_feed","smart"}
if bad: raise SystemExit(f"unknown policy {sorted(bad)}; choose from random, greedy, guard, never_feed, always_feed, smart")
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); G=os.environ.get('GODOT',R+'/.tools/Godot.app/Contents/MacOS/Godot')
W=max(1,(os.cpu_count() or 4)-2); chunk=max(1,-(-a.n//max(1,W//2)))
jobs=[(p,h,s,min(chunk,a.first+a.n-s)) for p in a.policy.split(',') for h in a.heroes.split(',') for s in range(a.first,a.first+a.n,chunk)]
def go(j):
    o=subprocess.run([G,'--headless','--path',R,'-s','tools/sim.gd','--',j[0],j[1],str(j[2]),str(j[3]),a.rank],capture_output=True,text=True)
    if 'ERROR' in o.stdout+o.stderr: print((o.stdout+o.stderr)[-1500:])
    return [json.loads(l[1:]) for l in o.stdout.splitlines() if l.startswith('@')]
with ThreadPoolExecutor(W) as ex: runs=[r for x in ex.map(go,jobs) for r in x]
if a.out: open(a.out,'w').write('\n'.join(json.dumps(r) for r in runs))
print(f'{len(runs)} voyages, rank {a.rank}')
print(f"{'policy':12}{'hero':12}{'R1':>6}{'R2':>6}{'win':>6}{'secret':>8}{'deck':>6}{'bites':>6}{'wasted':>7}")
for p in a.policy.split(','):
    for h in a.heroes.split(','):
        x=[r for r in runs if r['hero']==h and r['policy']==p]; n=len(x) or 1
        pc=lambda f: f"{100*sum(map(f,x))//n}%"
        print(f"{p:12}{h:12}{pc(lambda r:r['region']>=1):>6}{pc(lambda r:r['region']>=2):>6}{pc(lambda r:r['result'] in('win','secret','secret_loss')):>6}{pc(lambda r:r['result']=='secret'):>8}{st.mean(r['deck'] for r in x):6.1f}{st.mean(r['stats']['bites'] for r in x):6.1f}{st.mean(r['stats']['wasted'] for r in x):7.1f}")
T=defaultdict(list); L=defaultdict(list); K=Counter()
for r in runs:
    for i,(k,t,l,w,f,*_) in enumerate(r['fights']):
        T[k].append(t); L['+'.join(f)].append((l,w,t)); 
        if not w: K['+'.join(f)]+=1
for k in T: print(f"{k:8} n={len(T[k]):5} turns median {st.median(T[k])}  p90 {sorted(T[k])[int(len(T[k])*.9)]}")
print('deadliest:',[(k,c,f"{100*c//len(L[k])}%") for k,c in K.most_common(14)])
seen=Counter(); took=Counter()
for r in runs:
    for d in r['drafts']:
        for c in d['from']: seen[c]+=1
        if d['k']=='take': took[d['id']]+=1
print('drafts skipped', sum(1 for r in runs for d in r['drafts'] if d['k']=='skip'),'of',sum(len(r['drafts']) for r in runs))
