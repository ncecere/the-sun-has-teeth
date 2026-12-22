"""How crowded and how rough each mood of the score is, as the game mixes it. .venv/bin/python tools/audio_busy.py [music folder] [sound.gd]
starts/s: new notes and knocks a second. rough: beating between the strongest tones sounding together (Sethares), 0 is a single clean tone.
It compares two versions of the score. It cannot say whether the music is good."""
import sys, re
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
import numpy as np, soundfile as sf
R=Path(__file__).resolve().parents[1]; M=Path(sys.argv[1]) if len(sys.argv)>1 else R/'assets/runtime/audio/music'; G=Path(sys.argv[2]) if len(sys.argv)>2 else R/'game/app/sound.gd'
MIX={k:[float(q) for q in v.split(',')] for k,v in re.findall(r'"(\w+)": \[([^\]]*)\]',G.read_text())}
sys.path.insert(0,str(R/'tools')); from build_audio import SONGS,BOSSES
def rough(fr,am):
    i,j=np.triu_indices(len(fr),1); lo=np.minimum(fr[i],fr[j]); d=np.abs(fr[i]-fr[j]); s=.24/(.0207*lo+18.96); return float((am[i]*am[j]*(np.exp(-3.51*s*d)-np.exp(-5.75*s*d))).sum()/max(1e-9,(am**2).sum()))
def one(job):
    n,mood,b=job; y=0
    for stem,k in zip(['drone','pulse','melody','danger','boss','turn'],MIX[mood]):
        if k:
            x=sf.read(M/f"{n}_{b if stem=='boss' else stem}.ogg")[0].mean(1); y=x*k if isinstance(y,int) else y[:len(x)]+x[:len(y)]*k
    sr=44100; N,H=2048,512; W=np.log1p(200*np.abs(np.fft.rfft(np.lib.stride_tricks.sliding_window_view(y,N)[::H]*np.hanning(N),axis=1))/N*4)
    fl=np.maximum(0,np.diff(W,axis=0)).sum(1); loc=np.array([np.median(fl[max(0,i-40):i+41]) for i in range(len(fl))]); up=(fl[1:-1]>fl[:-2])&(fl[1:-1]>=fl[2:])&(fl[1:-1]>loc[1:-1]*1.5+1)
    N=16384; F=np.abs(np.fft.rfft(y[:len(y)//N*N].reshape(-1,N)*np.hanning(N),axis=1)); fq=np.fft.rfftfreq(N,1/sr); k=(fq>70)&(fq<2500); r=[]
    for f in F[::2]:
        g=np.where(k,f,0); pk=np.where((g[1:-1]>g[:-2])&(g[1:-1]>g[2:]))[0]+1; pk=pk[np.argsort(g[pk])[-14:]]
        if len(pk)>2: r.append(rough(fq[pk],g[pk]/g[pk].max()))
    return n,mood,b,up.sum()/(len(y)/sr),float(np.mean(r))
if __name__=='__main__':
    jobs=[(n,m,b) for n in SONGS for m,b in [('calm',''),('road',''),('fight',''),('byway','byway'),('elite','hunt')]+[(m,x) for x in BOSSES if BOSSES[x][0]==n for m in('boss','turned')]]
    with ProcessPoolExecutor(8) as ex: res=list(ex.map(one,jobs))
    for m in MIX:
        q=[r for r in res if r[1]==m]
        if q: print(f"{m:7} starts/s {np.mean([r[3] for r in q]):5.2f} (most {max(q,key=lambda r:r[3])[3]:.2f} {max(q,key=lambda r:r[3])[0]})   rough {np.mean([r[4] for r in q]):.3f} (most {max(q,key=lambda r:r[4])[4]:.3f} {max(q,key=lambda r:r[4])[0]})")
