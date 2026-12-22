"""Card strength table. python3 tools/cardlab.py [--n 12] [--heroes a,b]   Writes tests/out/cardlab.json"""
import argparse,json,os,subprocess
from concurrent.futures import ThreadPoolExecutor
ap=argparse.ArgumentParser(); ap.add_argument('--n',type=int,default=12); ap.add_argument('--heroes',default='breakwater,mirror,gardener,astronomer,puller'); a=ap.parse_args()
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); G=R+'/.tools/Godot.app/Contents/MacOS/Godot'
C=[c for c in json.load(open(R+'/game/content/cards.json')) if not c.get('token') and c['rarity']!='starter']; jobs=[]
for h in a.heroes.split(','):
    ids=['-']+[c['id'] for c in C if c['pool'] in (h,'shared')]
    jobs+=[(h,ids[i:i+4]) for i in range(0,len(ids),4)]
def go(j):
    o=subprocess.run([G,'--headless','--path',R,'-s','tools/cardlab.gd','--',j[0],str(a.n)]+j[1],capture_output=True,text=True)
    if 'ERROR' in o.stdout+o.stderr: print((o.stdout+o.stderr)[-800:])
    return [l[1:].split() for l in o.stdout.splitlines() if l.startswith('@')]
with ThreadPoolExecutor(max(1,(os.cpu_count() or 4)-2)) as ex: rows=[r for x in ex.map(go,jobs) for r in x]
json.dump(rows,open(R+'/tests/out/cardlab.json','w')); by={c['id']:c for c in C}
for h in a.heroes.split(','):
    x=sorted([(float(r[3]),int(r[2]),r[1]) for r in rows if r[0]==h]); base=next(v for v in x if v[2]=='-')
    f=lambda l:'  '.join(f"{i}({by[i]['rarity'][0] if i in by else '-'}) {w}/{a.n} {v:.2f}" for v,w,i in l)
    print(f"\n{h}: bare deck {base[1]}/{a.n} {base[0]:.2f}\n  weakest: {f(x[:9])}\n  strongest: {f(x[-9:][::-1])}")
