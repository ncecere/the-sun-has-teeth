"""Per-enemy difficulty from tools/sim.py output: python3 tools/foes.py out1.json [out2.json ...]"""
import json,sys,statistics as st
by={}
for p in sys.argv[1:]:
    for l in open(p):
        r=json.loads(l) if l.strip() else None
        if not r: continue
        for k,t,lost,win,foes,ch in r['fights']:
            if k!='normal' or len(foes)==1: by.setdefault((k,foes[0]),[]).append((t,lost,win,ch))
            else: by.setdefault((k,'%d together'%len(foes)),[]).append((t,lost,win,ch))
print(f"{'enemy':34}{'n':>4}{'turns':>7}{'HP lost':>9}{'deaths':>8}{'turns after change':>20}")
for (k,f),v in sorted(by.items(),key=lambda x:(x[0][0],-st.mean(y[1] for y in x[1]))):
    print(f"{k+' '+f:34}{len(v):4}{st.median(x[0] for x in v):7}{st.mean(x[1] for x in v):9.1f}{sum(not x[2] for x in v)/len(v):8.0%}{st.median(x[3] for x in v) if k in('boss','final') else '':>20}")
