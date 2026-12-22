"""Original score and effects, synthesized from scratch. .venv/bin/python tools/build_audio.py [music|sfx]
Instruments: frame drum, low drum, bowed bass, breath reed, muted pluck, seed rattle, viola tremolo, wordless voices, hull creak.
No pitched metal anywhere. Theme cell: a falling fourth answered by two short rising steps."""
import sys, zlib
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
import numpy as np, soundfile as sf
from scipy.signal import resample_poly, fftconvolve, butter, sosfilt, sosfiltfilt
R=Path(__file__).resolve().parents[1]; O=R/'assets/runtime/audio'; SR=44100
VAR=''      # set while a second or third take of an effect is made
def rng(*k): return np.random.default_rng(zlib.crc32((repr(k)+VAR).encode()))
def f(m): return 440*2**((m-69)/12)
def bp(x,lo,hi,o=2): return sosfilt(butter(o,[lo/(SR/2),min(.99,hi/(SR/2))],'band',output='sos'),x)
def lp(x,c,o=2): return sosfilt(butter(o,min(.99,c/(SR/2)),'low',output='sos'),x)
def hp(x,c,o=2): return sosfilt(butter(o,c/(SR/2),'high',output='sos'),x)
def T(d): return np.arange(int(d*SR))/SR
def env(n,a,r,s=1.0):
    e=np.ones(n)*s; a=min(int(a*SR),n//2); r=min(int(r*SR),n-a)
    if a: e[:a]=np.linspace(0,1,a)**1.5*s
    if r: e[-r:]*=np.linspace(1,0,r)**1.6
    return e
def drum(d=.7,f0=95,f1=52,tone=.9,skin=.35,seed=0):
    t=T(d); fr=f1+(f0-f1)*np.exp(-t*28); x=np.sin(2*np.pi*np.cumsum(fr)/SR)*np.exp(-t*6.5)*tone
    x+=.35*np.sin(2*np.pi*np.cumsum(fr*1.59)/SR)*np.exp(-t*13); n=rng('d',seed).normal(size=t.size)
    return np.tanh(1.4*(x+bp(n,180,2600)*np.exp(-t*38)*skin))
def tap(d=.18,fq=330,seed=0):
    t=T(d); n=rng('t',seed).normal(size=t.size); return bp(n,fq*.7,fq*3.2)*np.exp(-t*42)*1.6+.4*np.sin(2*np.pi*fq*t)*np.exp(-t*55)
def rattle(d=.16,seed=0,g=1):
    t=T(d); n=rng('r',seed).normal(size=t.size); return hp(n,3200)*np.exp(-t*30)*(rng('q',seed).random(t.size)>.55)*.5*g
def saw(fr,harm=14,roll=1.25):
    ph=2*np.pi*np.cumsum(fr)/SR; y=np.zeros(fr.size); top=int(min(harm,(SR/2-500)/max(fr.max(),1)))
    for k in range(1,top+1): y+=np.sin(k*ph+.3*k)/k**roll
    return y
def bow(m,d,vib=.004,bright=900,seed=0):
    t=T(d); r=rng('b',seed,m); drift=lp(r.normal(size=t.size),4)*.9; fr=f(m)*(1+vib*np.sin(2*np.pi*5.1*t+r.random()*6)*np.clip(t*2,0,1)+.0015*drift)
    x=lp(saw(fr,20,1.1),bright)+bp(r.normal(size=t.size),700,2600)*.035
    return x*env(t.size,min(.22,.03+d*.09),min(.5,d*.45))*.55     # a short note speaks at once, a long one swells
def reed(m,d,breath=.13,seed=0):
    t=T(d); r=rng('e',seed,m); fr=f(m)*(1-.005*np.exp(-t*22)+.0035*np.sin(2*np.pi*4.6*t)*np.clip((t-.25)*2,0,1)); ph=2*np.pi*np.cumsum(fr)/SR
    x=np.sin(ph)+.30*np.sin(3*ph)+.10*np.sin(5*ph)+.16*np.sin(2*ph)+.03*np.sin(7*ph); x=np.tanh(x*.9)
    x=x*(1+.05*lp(r.normal(size=t.size),12)*8)+bp(r.normal(size=t.size),f(m)*1.2,min(9000,f(m)*7))*breath*2.2
    return x*env(t.size,.07,min(.28,d*.4))*.42
def pluck(m,d=.9,mute=.5,seed=0):
    """Gut string: partials that die the faster the higher they are, so it is in tune at any pitch, and a brush of the finger."""
    t=T(d); r=rng('p',seed,m); fr=f(m); y=np.zeros(t.size)
    for k in range(1,int(min(16,3800/fr))+1): y+=np.sin(2*np.pi*fr*k*t+r.random()*.6)*np.abs(np.sin(np.pi*k*.21))/k**1.1*np.exp(-t*(1.3+3.2*mute+k*(.9+1.1*mute)))
    y+=bp(r.normal(size=t.size),fr*2,min(6000,fr*9))*np.exp(-t*70)*.12
    return y*env(t.size,.003,.08)*1.1
def voice(m,d,vowel=0,seed=0):
    t=T(d); r=rng('v',seed,m); y=np.zeros(t.size)
    for k in range(4):
        fr=f(m)*(1+(r.random()-.5)*.007+.004*np.sin(2*np.pi*(4.4+r.random())*t+r.random()*6)); y+=saw(fr,26,.95)
    fm=[(560,.9),(880,.6),(2500,.18)] if vowel==0 else [(360,.9),(640,.6),(2300,.12)]
    x=sum(g*bp(y,c*.86,c*1.16,1) for c,g in fm)+bp(r.normal(size=t.size),400,1800)*.03
    return x*env(t.size,min(.45,.05+d*.12),min(.9,d*.45))*.32
def trem(m,d,rate=9,seed=0):
    x=bow(m,d,.003,1700,seed); t=T(d)[:x.size]; return x*(.55+.45*np.abs(np.sin(np.pi*rate*t)))
def creak(d=1.6,seed=0):
    t=T(d); r=rng('c',seed); base=70+60*r.random(); gl=np.interp(t,[0,d*.4,d],[1,1.35+.3*r.random(),.9]); ph=np.cumsum(base*.35*gl)/SR
    pul=(np.diff(np.floor(ph*3),prepend=0)>0)*(.5+r.random(t.size)); x=sum(bp(pul,c*.93,c*1.07,1)*g for c,g in((base*4,5),(base*7.3,3),(base*11,2)))
    return x*env(t.size,.3,.6)*3
def room(d,dec,br,seed):
    t=T(d); r=rng('room',seed); h=np.stack([lp(r.normal(size=t.size),br) for _ in range(2)],1)*np.exp(-t*dec)[:,None]; h[:int(.011*SR)]*=.2; return h/np.sqrt((h**2).sum(0))
class Mix:
    def __init__(s,sec,loop=True): s.n=int(sec*SR); s.loop=loop; s.dry=np.zeros((s.n,2)); s.wet=np.zeros((s.n,2))
    def add(s,x,at,g=1.0,pan=0.0,send=.25):
        i=int(at*SR); l,r=np.cos((pan+1)*np.pi/4),np.sin((pan+1)*np.pi/4); st=np.stack([x*l,x*r],1)*g*1.2
        idx=np.arange(i,i+len(x)); 
        if s.loop: idx%=s.n
        else: k=idx<s.n; idx=idx[k]; st=st[k]
        np.add.at(s.dry,idx,st) if len(x)>s.n else s.dry.__setitem__(idx,s.dry[idx]+st); s.wet[idx]+=st*send
    def out(s,h,gain):
        w=np.stack([fftconvolve(s.wet[:,c],h[:,c]) for c in(0,1)],1); 
        if s.loop:
            body=w[:s.n].copy(); tail=w[s.n:]
            for a in range(0,len(tail),s.n): q=tail[a:a+s.n]; body[:len(q)]+=q
            w=body
        else: w=w[:s.n]
        x=s.dry+w; x=np.tanh(x*gain/max(1,np.abs(x).max()*.9)); return x     # a full mix is turned down, not crushed
def write(name,x,peak=.72):
    p=O/f'{name}.ogg'; p.parent.mkdir(parents=True,exist_ok=True); m=np.abs(x).max(); x=x*(peak/m) if m>peak else x
    with sf.SoundFile(p,'w',SR,x.shape[1] if x.ndim>1 else 1,format='OGG',subtype='VORBIS',compression_level=.72 if 'music' in name else .5) as h:
        for i in range(0,len(x),SR): h.write(x[i:i+SR])     # libsndfile dislikes one huge vorbis write
    if 'sfx' in name:                                       # what comes back out of vorbis can stand taller than what went in
        back=np.abs(resample_poly(sf.read(p)[0],4,1,axis=0)).max()     # between the samples too
        if back>.87: return write(name,x*(.84/back),peak)
    return name,round(20*np.log10(np.abs(x).max()+1e-9),1),round(len(x)/SR,2)
def loud(x):
    """Rough loudness in dB: the ear's low cut, then the average of the louder half."""
    m=hp(x.mean(1) if x.ndim>1 else x,150); n=int(.4*SR); k=max(1,len(m)//n); e=np.sort([np.mean(m[i*n:i*n+n]**2) for i in range(k)])[k//2:]
    return 10*np.log10(np.mean(e)+1e-12)
def level(x,db,peak=.8):
    """Bring a stem to a chosen loudness, rounding only the tallest peaks."""
    for _ in range(3): x=x*10**((db-loud(x))/20); m=np.abs(x); x=np.where(m>peak*.7,np.sign(x)*(peak*.7+peak*.3*np.tanh((m-peak*.7)/(peak*.3))),x)
    return x
# --- songs ---------------------------------------------------------------
# root = tonic midi, mode = scale steps, prog = bass degrees per bar over 16 bars
MODES=dict(phr=[0,1,3,5,7,8,10],dor=[0,2,3,5,7,9,10],aeo=[0,2,3,5,7,8,10],lyd=[0,2,4,6,7,9,11],loc=[0,1,3,5,6,8,10])
# Two bars to a chord, and every part of a region reads the same list, so nothing sounds over another part's harmony. No chord here has a cramped fifth.
SONGS=dict(
 salt=dict(bpm=76,root=50,mode='aeo',prog=[0,5,3,4,0,5,2,4],lead='reed',amb='creak',feel='sway'),
 market=dict(bpm=90,root=52,mode='dor',prog=[0,3,0,3,4,3,6,4],lead='pluck',amb='wind',feel='skip'),
 orchard=dict(bpm=88,root=48,mode='lyd',prog=[0,1,4,1,0,1,5,4],lead='pluck',amb='leaves',feel='waltzish'),
 marsh=dict(bpm=66,root=47,mode='dor',prog=[0,3,6,4,0,3,2,4],lead='viola',amb='rain',feel='slow'),
 noon=dict(bpm=104,root=45,mode='phr',prog=[0,1,0,5,0,1,3,1],lead='voice',amb='hum',feel='march'),
 under=dict(bpm=70,root=43,mode='aeo',prog=[0,5,0,3,0,5,6,4],lead='viola',amb='cave',feel='slow'),
 sun=dict(bpm=112,root=41,mode='phr',prog=[0,1,0,1,3,1,5,1],lead='voice',amb='fire',feel='march'))
# the answer: bars 17 to 32, another harmony and a second voice for the tune
SECOND=dict(salt=[3,0,5,4,3,0,6,4],market=[3,0,6,4,3,0,3,4],orchard=[5,4,2,1,5,4,1,4],marsh=[2,3,0,4,2,3,6,4],noon=[3,1,5,6,3,1,0,1],under=[5,3,0,4,5,3,6,4],sun=[5,1,3,0,5,6,3,1])
OTHER=dict(salt='viola',market='reed',orchard='voice',marsh='reed',noon='viola',under='reed',sun='viola')
CELL=[(0,7,1.5),(1.5,4,1.0),(2.5,5,.5),(3.0,6,1.0)]     # falling fourth, two climbing steps (scale degrees over the bar root)
CELL2=[(0,2,2.0),(2,4,1.0),(3.0,3,1.0)]
# the tune in phrases of four bars: say it, hold it, answer over the next chord, breathe
PHRASE=[[CELL,[(0,7,3.0)],[(0,4,1.5),(1.5,3,.5),(2,2,2.0)],[(0,0,2.5)]],
        [CELL,[(0,7,1.0),(1,8,.5),(1.5,9,2.0)],[(0,7,1.5),(1.5,5,.5),(2,4,2.0)],[]],
        [CELL2,[(0,2,3.0)],[(0,4,1.5),(1.5,5,.5),(2,4,2.0)],[(0,2,2.5)]],
        [CELL,[(0,7,2.5)],[(0,4,1.0),(1,3,.5),(1.5,2,2.5)],[]]]
ORDER=[0,1,0,3,2,3,2,1]
# every boss walks in on its own figure, call then answer, a bar each: region, colour, call and answer as (beat, step, length)
BOSSES=dict(
 the_city_that_swims=('salt','reed',[(0,0,1.5),(1.5,4,.5),(2,3,2)],[(0,1,1),(1,2,1),(2,0,2)]),
 the_dry_fleet=('salt','bow',[(0,0,.5),(.5,0,.5),(1,4,1),(2,3,.5),(2.5,3,.5),(3,1,1)],[(0,0,.5),(.5,0,.5),(1,5,1),(2,4,2)]),
 debt_collector=('market','bow',[(0,4,1),(1.5,2,1),(2.5,3,.5),(3,1,1)],[(0,4,1),(1.5,5,.5),(2,6,2)]),
 weather_seller=('market','reed',[(0,0,.5),(.5,2,.5),(1,4,.5),(1.5,6,1.5),(3,5,1)],[(0,7,1),(1,5,.5),(1.5,3,.5),(2,1,2)]),
 the_bride_of_thorns=('orchard','voice',[(0,0,.75),(.75,1,.75),(1.5,4,.75),(2.25,6,.75),(3,3,1)],[(0,6,1.5),(1.5,4,1.5),(3,1,1)]),
 the_glasshouse_wolf=('orchard','bow',[(0,0,.5),(.5,3,.5),(1,6,1),(2.5,3,.5),(3,0,1)],[(0,6,.5),(.5,7,.5),(1,3,1.5),(3,1,1)]),
 unsent_letter=('marsh','reed',[(0,4,1),(1,3,.5),(1.5,4,.5),(2,1,2)],[(0,2,1),(1,1,.5),(1.5,2,.5),(2,-1,2)]),
 ink_tide=('marsh','bow',[(0,0,2),(2,-1,1),(3,2,1)],[(0,3,2),(2,2,1),(3,0,1)]),
 the_noon_regent=('noon','reed',[(0,0,.5),(.5,0,.5),(1,1,1),(2,0,.5),(2.5,4,1.5)],[(0,5,.5),(.5,5,.5),(1,4,1),(2,1,2)]),
 the_last_shadow=('noon','voice',[(1,1,.5),(1.5,0,.5),(2,1,.5),(2.5,3,1.5)],[(1,1,.5),(1.5,0,.5),(2,-1,2)]),
 upside_down_king=('under','reed',[(0,6,.5),(.5,4,.5),(1,3,.5),(1.5,1,1.5),(3,0,1)],[(0,0,.5),(.5,1,.5),(1,3,.5),(1.5,4,1.5),(3,6,1)]),
 mother_of_tides=('under','voice',[(0,4,1.5),(1.5,3,1.5),(3,-1,1)],[(0,0,1.5),(1.5,2,1.5),(3,1,1)]),
 the_first_hunger=('sun','bow',[(0,0,.5),(.5,1,.5),(1,3,1),(2,1,.5),(2.5,5,.5),(3,4,1)],[(0,7,1),(1,5,.5),(1.5,4,.5),(2,1,1),(3,0,1)]))
# strong enemies are hunted to one tune, and every other ordinary fight walks to another: same shape as the bosses' figures
HUNT=dict(
 salt=('bow',[(0,4,.75),(.75,3,.25),(1,4,.5),(1.5,1,1),(2.5,0,.5),(3,2,1)],[(0,4,.75),(.75,5,.25),(1,6,1.5),(2.5,3,.5),(3,1,1)]),
 market=('reed',[(0,2,.5),(.5,2,.25),(.75,4,.75),(1.5,3,.5),(2,6,1),(3,4,1)],[(0,5,.5),(.5,4,.25),(.75,2,.75),(1.5,1,.5),(2,0,2)]),
 orchard=('voice',[(0,3,1),(1,4,.5),(1.5,6,1.5),(3,5,1)],[(0,3,1),(1,1,.5),(1.5,2,1.5),(3,0,1)]),
 marsh=('reed',[(0,0,1.5),(1.5,2,.5),(2,1,1),(3,4,1)],[(0,3,1.5),(1.5,2,.5),(2,-1,1),(3,0,1)]),
 noon=('bow',[(0,1,.5),(.5,0,.5),(1,4,.5),(1.5,1,.5),(2,3,1.5)],[(0,5,.5),(.5,4,.5),(1,3,.5),(1.5,1,.5),(2,0,2)]),
 under=('bow',[(0,0,.75),(.75,3,.75),(1.5,1,1.5),(3,4,1)],[(0,6,.75),(.75,4,.75),(1.5,3,1),(2.5,1,1.5)]),
 sun=('reed',[(0,0,.5),(.5,3,.5),(1,1,.5),(1.5,4,.5),(2,3,1),(3,5,1)],[(0,7,.5),(.5,5,.5),(1,4,.5),(1.5,3,.5),(2,1,2)]))
BYWAY=dict(
 salt=('pluck',[(0,0,.5),(.5,2,.5),(1,4,1),(2.5,2,.5),(3,3,1)],[(0,4,.5),(.5,3,.5),(1,1,1),(2.5,2,.5),(3,0,1)]),
 market=('viola',[(0,0,1),(1.5,3,.5),(2,4,.5),(2.5,3,.5),(3,1,1)],[(0,2,1),(1.5,4,.5),(2,6,1),(3,3,1)]),
 orchard=('reed',[(0,4,1.5),(1.5,3,.75),(2.25,1,.75),(3,2,1)],[(0,6,1.5),(1.5,4,.75),(2.25,3,.75),(3,0,1)]),
 marsh=('pluck',[(0,4,1),(1.5,3,1),(3,0,1)],[(0,2,1),(1.5,1,1),(2.5,-1,.5),(3,0,1)]),
 noon=('reed',[(0,4,.5),(.75,4,.25),(1,5,1),(2,3,.5),(2.5,1,1.5)],[(0,3,.5),(.75,3,.25),(1,4,1),(2,1,.5),(2.5,0,1.5)]),
 under=('reed',[(0,3,2),(2,1,.5),(2.5,3,1.5)],[(0,4,2),(2,3,.5),(2.5,0,1.5)]),
 sun=('viola',[(0,5,1),(1,4,.5),(1.5,3,.5),(2,4,2)],[(0,3,1),(1,1,.5),(1.5,0,.5),(2,1,2)]))
BARS=32
THIN=range(20,24)   # once a loop the floor drops away and the tune stands nearly alone
# the regions whose tune sat under its own drums, and the slow marsh whose bosses arrived quieter than its frogs
TUNE_DB=dict(market=-17.8,marsh=-19.3,orchard=-19.3,noon=-18.6,sun=-18.6)
DULL=('the_first_hunger','the_glasshouse_wolf','debt_collector','the_dry_fleet')   # low tunes that a laptop would lose: their upper voice comes forward
BOSS_DB=dict(ink_tide=-18.4,unsent_letter=-17.6)
BOSS_UP=dict(market=3.4,noon=2.4,sun=1.9,salt=1.4,under=1.6,orchard=2.0)   # a boss never arrives quieter than the road to it
ARC=(.80,1.0,.76,1.12)   # four breaths of eight bars, the same in every layer, so the whole mix swells and settles together
def arc(x):
    n=len(x); t=np.arange(n)/n*BARS; g=np.interp(t,[0,7,8.5,15,16.5,19.5,20.5,23.5,24.5,31,32],[ARC[0],ARC[0],ARC[1],ARC[1],ARC[2],ARC[2],.6,.6,ARC[3],ARC[3],ARC[0]])
    return x*(g[:,None] if x.ndim>1 else g)
def tilt(x):
    """Less weight under 150 Hz, more body from 200 to 600, so a laptop keeps the drums. Circular, so the loop stays seamless."""
    q=np.fft.rfftfreq(len(x),1/SR); g=1-.40/(1+(q/150)**4)+.28*np.exp(-(np.log2(np.maximum(q,1)/350)/.9)**2); return np.fft.irfft(np.fft.rfft(x,axis=0)*g[:,None],len(x),axis=0)
def deg(song,d,o=0):
    m=MODES[song['mode']]; return song['root']+m[d%7]+12*(d//7)+12*o
def near(d): return d if d<4 else d-7                # the tune takes the closer of two roots, so a change of chord is a step and not a leap
def up(S): return 1 if S['root']<50 else 0          # one octave for a whole part. A tune is never broken to fit
def fit(fig):
    """Notes on a strong beat, or held, belong to the chord. Passing notes stay as written."""
    out=[]
    for p,s,L in fig:
        if (p in(0,2) or L>1) and s%7 not in(0,2,4):
            c=[q for q in(s-1,s+1) if q%7 in(0,2,4)]; s=next((q for q in c if not out or q!=out[-1][1]),c[0])
        out.append((p,s,L))
    return out
def lead(kind,m,d,seed):
    return dict(reed=reed,pluck=lambda m,d,seed:pluck(m,max(.9,d+.3),.25,seed),viola=lambda m,d,seed:bow(m,d,.006,2200,seed),voice=lambda m,d,seed:voice(m,d+.15,0,seed))[kind](m,d,seed=seed)
def ambience(kind,mx,sec,seed):
    n=mx.n; r=rng('amb',kind); w=np.stack([r.normal(size=n) for _ in(0,1)],1); X=np.fft.rfft(w,axis=0); fq=np.fft.rfftfreq(n,1/SR)[:,None]
    band=dict(creak=(90,700),wind=(200,1400),leaves=(1800,7000),rain=(1500,9000),hum=(60,260),cave=(50,320),fire=(80,1200))[kind]
    X*=np.exp(-((np.log(fq+1)-np.log(np.sqrt(band[0]*band[1])))/(.5*np.log(band[1]/band[0])))**2); bed=np.fft.irfft(X,n,axis=0); bed/=np.abs(bed).max()
    t=np.arange(n)/n; sw=.55+.25*np.sin(2*np.pi*3*t)+.2*np.sin(2*np.pi*7*t+1); mx.dry+=bed*sw[:,None]*dict(leaves=.12,rain=.16).get(kind,.22)
    k=dict(creak=5,wind=2,leaves=0,rain=0,hum=0,cave=3,fire=0)[kind]
    for i in range(k): mx.add(creak(1.2+r.random()*1.4,seed*50+i),r.random()*sec,.35,r.random()*1.6-.8,.5)
    if kind in('leaves','rain','fire'):
        for i in range(40 if kind!='fire' else 24): mx.add(rattle(.05+.05*r.random(),i,.8),r.random()*sec,.12+.14*r.random(),r.random()*2-1,.35)
    if kind in('cave','marsh','rain'):
        for i in range(14):     # drips: a small wet knock, breath and no tone
            t2=T(.14); c=700+900*r.random(); mx.add(bp(rng('drip',i).normal(size=t2.size),c*.55,c*1.9,1)*np.exp(-t2*70)*1.4,r.random()*sec,.16+.1*r.random(),r.random()*2-1,.9)
    if kind=='creak':          # the sea, breathing against the hull
        for i in range(int(sec/14)): d=5+2*r.random(); mx.add(whoosh(d,260,900,i),i*14+r.random()*2,.22,r.random()*1.2-.6,.5)
    if kind=='wind':
        for i in range(int(sec/16)): mx.add(whoosh(5,300,1500,i+40),i*16+r.random()*3,.2,r.random()*1.6-.8,.5)
def song(job):
    name,stem=job; S=SONGS[name]; b=60/S['bpm']; bar=4*b; sec=BARS*bar; P=[c for c in S['prog']+SECOND[name] for _ in(0,1)]; mx=Mix(sec); sd=zlib.crc32(name.encode())%97; r=rng(name,stem); feel=S['feel']; big=name in('under','noon','sun'); h=room(2.2 if big else 1.6,3.2 if big else 4.2,3400,name)
    g=1.0
    if stem=='ambience':
        ambience(S['amb'],mx,sec,sd)
    if stem=='drone':
        for i in range(0,BARS,2): mx.add(bow(deg(S,P[i],-1),bar*2.08,.002,420,i),i*bar,.32,-.2,.35); mx.add(bow(deg(S,P[i]+4,-1),bar*2.08,.002,380,i+40),i*bar,.18,.3,.4)
    if stem=='pulse':                                 # one drum, one string, one dry seed on the off beat
        for i in range(BARS):
            at=i*bar; d=P[i]
            pat=dict(sway=[(0,1),(2.5,.5)],skip=[(0,1),(1.5,.45),(2.5,.6)],waltzish=[(0,.9),(1.5,.45),(3,.5)],slow=[(0,.9)],march=[(0,1),(2,.7),(3.5,.35)])[feel]
            if i in THIN: pat=[(0,.55)]
            elif i%8==7: pat=pat[:1]+[(3,.5),(3.5,.6)]
            for k,(p,v) in enumerate(pat): mx.add(drum(.8,100 if k%2 else 82,60 if k%2 else 48,seed=i*9+k),at+p*b+r.normal()*.002,.5*v,-.1+.2*(k%2),.14)
            for q in (1,3) if feel!='slow' else (3,):
                if i not in THIN: mx.add(rattle(.07,i*8+q) if S['lead'] in('pluck','viola') else tap(.12,420,i*8+q),at+q*b+r.normal()*.003,.13,.45,.15)
            mx.add(pluck(deg(S,d,-1),1.9*b+.3,.45,i),at,.46,0,.1)
            if feel!='slow' and i not in THIN: mx.add(pluck(deg(S,d+(4 if i%2 else 0),-1),1.4*b+.2,.5,i+50),at+2*b,.32,0,.1)
    if stem=='melody':
        for i in range(BARS):
            two=i>=16; who=OTHER[name] if two else S['lead']
            for k,(p,s,L) in enumerate(PHRASE[ORDER[i//4]][i%4]): mx.add(lead(who,deg(S,near(P[i])+s,up(S)),L*b*1.02,i*4+k),i*bar+p*b+r.normal()*.003,.36,0,.32)
    if stem=='danger':                                # the hunted fights: a shiver on the chord and one low knock
        for i in range(BARS):
            at=i*bar; d=near(P[i]); mx.add(trem(deg(S,d,up(S)),bar,8,i),at,.22,-.5,.35); mx.add(trem(deg(S,d+4,up(S)),bar,8,i+7),at,.14,.5,.35)
            if i%2==1 and i not in THIN: mx.add(drum(.6,74,44,1,.15,seed=i),at+3*b,.34,-.3,.2)
    if stem in BOSSES:
        _,who,call,answer=BOSSES[stem]
        for i in range(BARS):
            at=i*bar; d=near(P[i]); two=i>=16; thin=i in THIN
            mx.add(drum(1.0,120,46,1.2,.6,seed=i),at,.5*(.6 if thin else 1),0,.25)     # its step falls with the region's own drum
            if i%4==3: mx.add(drum(1.0,120,46,1.2,.6,seed=i+40),at+3*b,.3,0,.25)
            if i%8==7: continue                      # it stops to breathe before it comes round again
            fig=call if i%2==0 else answer
            if two: fig=answer if i%2==0 else call   # the second half answers first, in the other voice, over the other harmony
            if thin: fig=[(fig[0][0],fig[0][1],2.0),(2.0,fig[-1][1],2.0)]     # only the bones of it, held
            elif i>=24: fig=[(p,s+(2 if i%4==2 else 0),L) for p,s,L in fig]   # and climbs before it comes home
            for k,(p,s,L) in enumerate(fit(fig)):
                m=deg(S,d+s,up(S)); w1='viola' if who=='bow' else who
                if two and not thin: w1='reed' if w1!='reed' else 'viola'
                mx.add(lead(w1,m,L*b*1.05,i*5+k),at+p*b,.5,-.12,.28)
                if L>=1: mx.add(bow(m-12,L*b*1.1,.005,1500,i*5+k),at+p*b,.2,.2,.25)     # weight under the long notes only
                if stem in DULL: mx.add(lead('reed' if who!='reed' else 'viola',m+12,L*b,i*7+k),at+p*b,.3 if not thin else .12,.35,.3)
    if stem in('hunt','byway'):
        who,call,answer=(HUNT if stem=='hunt' else BYWAY)[name]
        for i in range(BARS):
            at=i*bar; d=near(P[i])
            if i%8==7 or i%4==3 and stem=='byway': continue
            o=up(S)+(1 if 8<=i<16 and stem=='byway' and who!='voice' and S['root']+12*up(S)<56 else 0)
            fig=call if (i%2==0)==(i<16) else answer
            if i in THIN: fig=[(fig[0][0],fig[0][1],2.0),(2.0,fig[-1][1],2.0)]
            elif i>=24: fig=[(p,s+(2 if i%4==1 else 0),L) for p,s,L in fig]
            for k,(p,s,L) in enumerate(fit(fig)):
                m=deg(S,d+s,o); mx.add(lead('viola' if who=='bow' else who,m,L*b*1.05,i*5+k),at+p*b+r.normal()*.003,.42,-.1,.32)
                if stem=='hunt' and L>=1: mx.add(bow(m-12,L*b,.005,1400,i*9+k),at+p*b,.18,.3,.3)
    if stem=='turn':                                  # the second form: the same music, driven
        for i in range(BARS):
            at=i*bar; d=near(P[i]); thin=i in THIN
            for q in range(1,8,2) if not thin else (): mx.add(tap(.09,400,q),at+q*b/2,.16,.4*(-1)**(q//2),.12)
            for p,v in ((0,1),(1,.5),(2,.8),(3,.5)) if not thin else ((0,.7),): mx.add(drum(.5,150,70,1.1,.4,seed=i*7+p),at+p*b,.42*v,.15,.2)
            mx.add(trem(deg(S,d,up(S)),bar,11,i),at,.26,-.4,.35); mx.add(trem(deg(S,d+4,up(S)),bar,11,i+9),at,.16,.45,.35)
            if i%8==6: mx.add(voice(deg(S,d,up(S)-1),bar*1.8,1,i),at,.3,.1,.5)
    x=mx.out(h,1.05); x=x if stem=='ambience' else tilt(x)
    if stem not in('ambience','drone','melody'): x=arc(x)
    x=level(x,TUNE_DB.get(name,-20) if stem=='melody' else BOSS_DB[stem] if stem in BOSS_DB else -20.5+BOSS_UP.get(name,0) if stem in BOSSES else dict(ambience=-25,drone=-24,pulse=-22,melody=-20,danger=-22,turn=-24 if name in('marsh','orchard') else -23).get(stem,-20.5),.5 if stem=='ambience' else .8); return write(f'music/{name}_{stem}',x,.74)
def tune(job):
    name=job; r=rng(name)
    if name=='title':
        S=dict(root=50,mode='aeo'); b=60/60; prog=[0,5,3,4,0,6,3,4,3,2,5,4,3,5,6,4]; sec=len(prog)*4*b; mx=Mix(sec); h=room(3.4,1.7,3200,name)
        for i,d in enumerate(prog):
            at=i*4*b; n=near(d); mx.add(bow(deg(S,d,-1),4.1*b,.003,520,i),at,.5,-.1,.35); mx.add(voice(deg(S,d+4,-1),4*b,1,i),at,.16,.3,.5); mx.add(drum(1.4,84,38,1.1,.2,i),at,.5,0,.4)
            if i%2==0:
                for k,(p,s,L) in enumerate(CELL): mx.add(reed(deg(S,n+s,0),L*b*1.05,.16,i*4+k),at+p*b,.34,.1,.45)
            elif i<8: mx.add(reed(deg(S,n+7,0),3*b,.16,i),at,.26,-.1,.45)
            else:
                for k,(p,s,L) in enumerate(CELL2): mx.add(bow(deg(S,n+s,0),L*b*1.05,.006,1900,i*4+k),at+p*b,.3,-.1,.45)
    else:   # island: dry, close, unaccompanied plucks and one reed
        S=dict(root=55,mode='lyd'); b=60/72; sec=32*4*b; mx=Mix(sec); h=room(.7,8,3000,name); prog=[0,4,5,4,0,1,5,4]*2+[5,5,0,0,1,1,4,4]+[0,4,5,4,0,1,4,0]
        for i,d in enumerate(prog):
            at=i*4*b
            for q,s in enumerate([0,4,7,4]): mx.add(pluck(deg(S,near(d)+s-7),1.6,.2,i*8+q),at+q*b+r.normal()*.004,.32,-.2+.08*q,.2)
            if i%4!=3:
                for k,(p,s,L) in enumerate(CELL if i%4==0 else [(0,7,3.0)] if i%4==1 else CELL2): mx.add((reed if 8<=i<16 or i>=24 else lambda m,d,br,sd:pluck(m,d+.6,.15,sd))(deg(S,near(d)+s,0),L*b,.12,i*4+k),at+p*b,.32,.2,.25)
    return write(f'music/{name}',level(mx.out(h,1.05),-19 if name=='title' else -17),.82)
# --- effects -------------------------------------------------------------
def paper(d,lo,hi,sh=18,seed=0,rough=.5):
    t=T(d); r=rng('pp',seed); n=bp(r.normal(size=t.size),lo,hi); g=lp((r.random(t.size)>.985).astype(float),160)*9; return n*(1-rough+rough*np.clip(g,0,2))*np.exp(-t*sh)
def whoosh(d,a,b,seed=0):
    t=T(d); r=rng('w',seed); n=r.normal(size=t.size); out=np.zeros(t.size); k=12
    for i in range(k):
        c=a*(b/a)**(i/(k-1)); w=np.exp(-((t/d-(i+.5)/k)/(1.0/k))**2); out+=bp(n,c*.7,c*1.4,1)*w
    return out*np.sin(np.pi*np.clip(t/d,0,1))**.7
def pad(x,n): return np.pad(x,(0,max(0,n-len(x))))[:n] if len(x)<n else x
def lay(*a):
    n=max(int(o*SR)+len(x) for x,o,g in a); y=np.zeros(n)
    for x,o,g in a: i=int(o*SR); y[i:i+len(x)]+=x*g
    return y
def knock(d,fq,seed=0,g=1.0):
    """Dry wood: the middle of the range, where small speakers live."""
    t=T(d); n=rng('k',seed).normal(size=t.size); return g*(bp(n,fq*.75,fq*1.5,1)*np.exp(-t*34)*2.0+bp(n,fq*1.9,fq*2.9,1)*np.exp(-t*60)*1.2)
def crack(d,lo=600,hi=3000,seed=0): return paper(d,lo,hi,20,seed,.97)*2.0
def glass(d,seed=0):
    """Pane breaking as grit and splinters, all noise, nothing that rings."""
    y=paper(d,2200,9000,9,seed,.98)*1.4; r=rng('gl',seed)
    for i in range(7): o=int(r.random()*d*.6*SR); q=paper(.05,2600+r.random()*2500,9500,60,seed*9+i,.6); q=q[:max(0,len(y)-o)]; y[o:o+len(q)]+=q*(.9-.1*i)
    return y
def grit(d,lo,hi,rate,seed=0,sh=16):
    """Iron or bone dragged over an edge: noise cut into uneven teeth. It scrapes and never rings."""
    t=T(d); r=rng('gr',seed); x=bp(r.normal(size=t.size),lo,hi,1); ph=np.cumsum(rate*(1+.35*lp(r.normal(size=t.size),30)*20))/SR
    return x*(.25+.75*(1-ph%1)**2)*np.exp(-t*sh)*env(t.size,.002,d*.3)*2.4
def snap(d,fq,seed=0):
    """The first few milliseconds of a hard edge: a dead click of noise."""
    t=T(d); return bp(rng('sn',seed).normal(size=t.size),fq*.6,min(16000,fq*2.2),1)*np.exp(-t*120)*3
def grunt(m,d,v=1,seed=0): return np.tanh(2.2*voice(m,d,v,seed))*env(int(d*SR),.02,d*.6)
def rope(d,seed=0): return lay((creak(d,seed),0,.8),(paper(d*.8,350,1900,9,seed+3,.85),.02,.7))
def breath(d,lo,hi,seed=0):
    """Air through teeth: no pitch to hold on to."""
    n=int(d*SR); return lay((whoosh(d,lo,hi,seed),0,1),(bp(rng('br',seed).normal(size=n),500,2100)*env(n,d*.45,d*.4),0,.25))
def SFX():
    b=lambda d,s=0: paper(d,400,5200,1,s,.9)*env(int(d*SR),.01,d*.4)
    tear=lay((b(.42,1),0,1.1),(paper(.4,1500,9000,5,2,.95),.02,1.2),(drum(.3,140,60,.5,.2),.3,.5))
    return dict(
     hover=paper(.06,900,4200,55,1)*.35, raise_=paper(.13,700,5200,18,2)*.7, back=paper(.12,500,3000,26,3)*.6, click=lay((tap(.12,260,1),0,.8),(paper(.08,900,4000,40,4),0,.4)),
     confirm=lay((tap(.16,210,2),0,1),(tap(.14,300,3),.07,.7)), error=lay((drum(.22,120,70,.7,.1)*.6,0,1),(knock(.09,420,13),0,1.3),(knock(.09,360,14),.09,1.3)), play=lay((paper(.12,600,5200,20,5),0,.8),(whoosh(.16,400,2600,1),.02,.7)),
     strike=lay((lay((whoosh(.13,500,3600,2),0,.9),(drum(.35,170,62,1,.7,3),.09,1),(paper(.12,1200,8000,28,6),.09,.7)),0,1),(crack(.12,700,2800,23),.09,.7),(snap(.05,2600,23),.088,1.0),(paper(.1,2400,9000,34,24,.6),.095,.8)), heavy=lay((lay((whoosh(.2,260,2600,3),0,1),(drum(.9,150,38,1.3,.8,4),.14,1.2),(paper(.3,700,7000,12,7,.9),.14,.9),(creak(.5,3),.2,.3)),0,1),(crack(.3,500,2400,24),.14,1.2),(knock(.2,480,25),.14,1.0)),
     guard=lay((lay((tap(.2,180,5),0,1),(paper(.22,300,2200,12,8),0,.8),(drum(.3,110,80,.5,.1),.01,.6)),0,1),(knock(.14,640,4),.004,.7),(paper(.16,1500,6000,22,40,.4),0,1.1),(rope(.18,41),.03,.5)), block=lay((lay((tap(.18,150,6),0,1.2),(tap(.16,230,7),.012,.8),(drum(.3,130,70,.7,.2),0,.6)),0,1),(knock(.16,760,1),0,1.1),(knock(.12,1250,2),.018,.6),(crack(.12,700,2600,3),.004,.5),(snap(.04,1700,42),0,1.3),(knock(.06,1900,43),.012,.9)),
     star=lay((breath(.42,500,3400,4),0,1.0),(paper(.16,1400,6500,16,5,.95),.03,.8),(paper(.22,1800,7500,13,6,.95),.13,.9),(knock(.08,900,7),.14,.5)), feed=lay((tear,0,1),(whoosh(.5,300,2600,5),.28,.9),(drum(1.0,90,34,1,.2,5),.55,.9)),
     bite=lay((lay((whoosh(.18,2400,200,6),0,.9),(drum(1.6,130,28,1.6,.9,6),.16,1.5),(tap(.25,140,8),.15,1.4),(paper(.5,300,4200,8,9,.95),.17,1.2),(voice(38,1.1,1,3),.25,.5)),0,1),(crack(.35,500,2800,20),.16,1.5),(knock(.2,620,21),.15,1.8),(knock(.18,880,22),.19,1.3),(paper(.42,800,3600,7,23,.98),.2,1.7)),
     tooth=lay((lay((tap(.2,200,9),0,1),(drum(.5,100,50,.8,.2,7),.01,.8)),0,1),(knock(.16,900,15),0,1.7),(crack(.1,1200,3400,16),.0,1.6),(knock(.07,1700,17),.05,.9)), ready=lay((paper(.35,500,4600,7,10,.9),0,.8),(breath(.5,350,1900,4),.05,.9),(tap(.16,170,5),.3,.8),(knock(.1,620,5),.3,.6)), expire=lay((bp(rng('x').normal(size=int(.6*SR)),500,1800)*env(int(.6*SR),.05,.5),0,.5),),
     draw=paper(.1,900,5600,24,11)*.6, shuffle=lay(*[(paper(.07,800,5200,34,20+i),i*.028,.7) for i in range(11)]), burn=lay((paper(.5,1200,7500,6,12,.98),0,1),(whoosh(.5,300,1500,7),0,.5)),
     gold=lay(*[(tap(.09,360+40*(i%4),30+i),i*.04+.004*(i%3),.6) for i in range(6)],(paper(.25,400,2400,12,13),0,.5)), heal=lay((bp(rng('h').normal(size=int(.7*SR)),300,1500)*env(int(.7*SR),.25,.4),0,.5),(breath(.6,300,1300,6),.08,.6)),
     briar=lay((paper(.35,900,6000,9,14,.95),0,.9),(tap(.1,520,10),.05,.6),(tap(.1,470,11),.11,.5)), orbit=lay(*[(tap(.07,340-14*i,50+i),i*.035,.6) for i in range(5)]), power=lay((voice(43,.7,1,4),0,.7),(drum(.7,80,36,1,.2,8),0,.6),(grunt(50,.5,1,9),.02,.7),(crack(.3,500,2400,9),.04,.7),(knock(.14,640,10),0,.9)),
     die=lay((lay((tear,0,.9),(drum(1.2,95,30,1.2,.5,9),.18,1.1),(paper(.8,300,3000,4,15,.9),.2,.6)),0,1),(crack(.5,450,2600,17),.12,1.1),(grunt(43,.8,1,18),.1,.8),(knock(.2,480,19),.2,.8)), hurt=lay((lay((drum(.4,180,60,1.1,.8,10),0,1.1),(paper(.2,500,3600,14,16),0,.7)),0,1),(crack(.2,500,2400,5),.01,1.0),(knock(.13,520,6),0,.8),(grunt(50,.26,0,7),.03,.9)), page=paper(.28,500,4800,9,17,.8)*.8, travel=lay((tap(.1,240,12),0,.8),(tap(.1,220,13),.22,.7),(tap(.1,250,14),.44,.8)),
     turn=lay((lay((drum(.9,86,44,1,.25,11),0,.9),(drum(.5,100,60,.6,.2,12),.18,.5)),0,1),(knock(.13,560,11),0,.8),(knock(.12,700,12),.18,.7)), enemy_turn=lay((lay((drum(1.0,70,34,1.1,.2,13),0,1),(creak(.8,6),.05,.35)),0,1),(knock(.14,520,8),.0,1.4),(knock(.12,700,9),.17,1.2),(knock(.12,560,19),.3,1.0),(crack(.3,500,2000,10),.05,.8)),
     win=lay((drum(.9,96,46,1,.4,14),0,1),(drum(.8,110,52,1,.4,15),.32,.9),*[(reed(m,.5 if i<3 else 1.4,.2,20+i),.3+[0,.36,.62,.88][i],.6) for i,m in enumerate([67,62,64,69])],(voice(50,2.0,0,8),.4,.5)),
     lose=lay((bp(rng('l').normal(size=int(1.8*SR)),200,900)*env(int(1.8*SR),.3,1.3),0,.8),(drum(1.6,70,28,1.3,.3,16),.1,1),(bow(38,2.2,.004,500,9),.2,.6)), relic=lay((tap(.2,190,15),0,.8),(rope(.4,30),.04,.7),(paper(.3,600,4200,10,31,.9),.16,.8),(knock(.12,540,32),.3,.9)), unlock=lay((drum(.8,90,44,1,.3,17),0,.9),(rope(.7,32),.1,.8),(knock(.14,430,33),.42,.9),(knock(.16,560,34),.62,1.0),(paper(.6,500,5200,6,35,.92),.6,.9),(breath(.8,300,2200,36),.6,.7)),
     stolen=lay((whoosh(.5,3000,300,41)[::-1],0,.7),(paper(.4,700,5200,7,42,.95),.05,.8),(grunt(45,.7,1,43),.22,1.0),(drum(.9,120,40,1.1,.5,44),.42,1.1),(knock(.18,700,45),.42,1.0),(paper(.35,900,5600,11,46,.95),.44,.7),(breath(.5,300,1600,47),.5,.6)),
     throw=lay((whoosh(.26,500,3400,48),0,1.0),(paper(.16,900,5200,20,49),.02,.6),(knock(.08,800,50),0,.4)),
     boss=lay((creak(1.6,51),0,.8),*[(drum(1.0,96,36,1.4,.5,52+i),t0,1.0+.12*i) for i,t0 in enumerate((.1,.62,1.02,1.28))],*[(knock(.2,430+50*i,56+i),t0,.9) for i,t0 in enumerate((.1,.62,1.02,1.28))],(grunt(38,1.9,0,60),1.28,1.3),(grunt(43,1.9,1,61),1.32,1.0),(bow(33,2.2,.004,1500,62),1.28,1.2),(crack(.6,400,2400,63),1.28,1.0)),
     hit_orrin=lay((whoosh(.14,400,3200,64),0,.8),(drum(.4,160,58,1.1,.7,65),.09,1.1),(knock(.14,560,66),.09,1.1),(paper(.35,900,6500,9,67),.12,.55),(whoosh(.4,1800,500,68),.13,.4)),
     hit_sela=lay((whoosh(.1,900,5200,69),0,.9),(glass(.34,70),.07,1.0),(knock(.09,1500,71),.07,.8),(drum(.25,190,80,.7,.3,72),.07,.6)),
     hit_yew=lay((whoosh(.12,600,3600,73),0,.6),(knock(.07,1300,74),.05,.9),(knock(.08,1000,75),.12,1.2),(crack(.26,800,4200,76),.12,1.0),(paper(.3,1500,7000,9,77),.14,.5)),
     hit_vesper=lay((whoosh(.24,700,4200,78),0,.9),(drum(.5,150,46,1.1,.6,79),.16,1.0),(crack(.3,700,3600,80),.16,.8),(paper(.2,2400,8000,18,81,.95),.05,.5),(paper(.5,1800,8000,7,82,.9),.18,.5),(snap(.05,5200,83),.155,1.0),(paper(.22,3500,11000,16,84,.7),.16,1.0)),
     hit_maren=lay((creak(.35,83),0,.5),(knock(.09,480,84),.06,1.2),(knock(.12,820,85),.13,1.5),(crack(.16,600,2600,86),.12,1.2),(drum(.3,150,64,.9,.4,87),.13,.8),(snap(.05,2100,88),.125,1.3),(grit(.34,1500,5200,46,89,9),.13,1.5)),
     fire=lay((bp(rng('fi').normal(size=int(2.2*SR)),160,1300)*env(int(2.2*SR),.25,1.4),0,.45),*[(knock(.05+.03*(i%3),700+260*(i%5),90+i),.12*i+.05*(i%4),.5+.1*(i%3)) for i in range(13)]),
     win_boss=lay(*[(drum(1.1,100,42,1.2,.5,120+i),i*.28,1.0) for i in range(4)],*[(reed(m,.42 if i<5 else 2.0,.2,125+i),.3+i*.3,.55) for i,m in enumerate([50,55,52,55,57,62])],(voice(50,2.8,0,131),.4,.7),(voice(57,2.4,0,132),1.2,.6),(voice(62,1.9,0,133),1.7,.5)),
     phase=lay((creak(1.4,9),0,.8),(voice(40,1.6,1,9),0,.8),(drum(1.4,100,30,1.4,.6,18),.5,1.2)), thunder=lay((lp(rng('th').normal(size=int(2.4*SR)),190)*np.exp(-T(2.4)*1.6),0,3.0),(drum(1.4,70,26,1,.4,19),.02,.7)))
# effects heard many times a fight get other takes: new noise, slightly other size
TAKES=dict(strike=3,block=3,guard=3,hurt=3,play=3,draw=3,hit_orrin=3,hit_sela=3,hit_yew=3,hit_vesper=3,hit_maren=3,throw=3,tooth=2,die=3,heavy=2,feed=2,stolen=2,star=2,briar=2,hover=3,raise_=2,page=2,burn=2,boss=2,enemy_turn=2)
LOUD=dict(hover=-37,raise_=-30,draw=-29,back=-30,page=-27,orbit=-27,shuffle=-26,error=-24,click=-26,expire=-28,play=-24,turn=-21,enemy_turn=-20,tooth=-20,fire=-25,confirm=-24,gold=-23,travel=-23,heal=-23,throw=-22,ready=-22,star=-21,guard=-20,block=-18,strike=-18,hurt=-17,heavy=-16,die=-17,feed=-17,stolen=-16,bite=-14,boss=-15,phase=-17,win=-17,win_boss=-16,lose=-18)
SMALL={'tooth','bite','enemy_turn','heavy','block','power'}   # must still read through a laptop or a phone
def body(y,want=.24):
    """Low drums vanish on small speakers. Lift 400 Hz to 3 kHz until it carries a quarter of the energy."""
    so=lambda c,t: sosfiltfilt(butter(2,c/(SR/2),t,output='sos'),y,axis=0)
    lo=so(320,'low'); hi=y-lo; el,eh=(lo**2).sum(),(so(400,'high')**2).sum()+1e-9
    r=np.clip(np.sqrt(want/(1-want)*el/eh),1,8); return lo/np.sqrt(r)+hi*np.sqrt(r)
def sfx(take):
    global VAR
    VAR='' if take==0 else f'take{take}'; h=room(.7,9,5000,'sfx'); out=[]
    for k,x in SFX().items():
        if take>=TAKES.get(k,1): continue
        x=np.asarray(x,float)
        if take: q=1+.07*(1 if take==1 else -1); x=np.interp(np.arange(0,len(x)-1,q),np.arange(len(x)),x)
        w=np.stack([fftconvolve(x,h[:,c]) for c in(0,1)],1)*.16; y=np.zeros_like(w); y[:len(x)]+=x[:,None]; y+=w; y=y/max(1e-6,np.abs(y).max())
        y=body(y,.4 if k in SMALL else .24); y=level(y,LOUD.get(k,-19),.86); m=np.abs(y).max(1); e=np.where(m>m.max()*.004)[0][-1]+1; y=y[:e]; y*=.8/.88 if k in('tooth','heavy','block') else .8 if k=='bite' else 1; n=min(len(y),int(.02*SR)); y[-n:]*=np.linspace(1,0,n)[:,None]
        out.append(write('sfx/'+k.strip('_')+(f'~{take+1}' if take else ''),y,.88))
    return out
def peaks(names):
    for n in names: yield round(float(20*np.log10(np.abs(sf.read(O/f'{n}.ogg')[0]).max()+1e-9)),2),n
def ringing(n):
    """The strongest single tone above 500 Hz that stays put for a third of a second. It points, it does not judge: a held reed looks the same to it."""
    x=sf.read(O/f'{n}.ogg')[0]; x=x.mean(1) if x.ndim>1 else x; N=4096; H=1024
    if len(x)<N*3: return None
    W=np.abs(np.fft.rfft(np.stack([x[i:i+N]*np.hanning(N) for i in range(0,len(x)-N,H)]),axis=1))**2; f=np.fft.rfftfreq(N,1/SR); hi=f>500; heard=W.sum(1)>W.sum(1).max()*.01
    S=W*hi; k=S.argmax(1); on=(S.max(1)>.25*W.sum(1))&heard; run=best=0; at=0
    for i in range(1,len(k)):
        run=run+1 if on[i] and abs(int(k[i])-int(k[i-1]))<=1 else 0
        if run>best: best,at=run,f[k[i]]
    return (n,f'{at:.0f} Hz',f'{best*H/SR:.2f} s') if best*H/SR>.33 else None
def mixes():
    """Every mood of every region summed as the game sums it, all sliders open, weather included: the loudest instant of each."""
    import re
    gd=(O.parents[2]/'game/app/sound.gd').read_text(); mix={k:[float(q) for q in v.split(',')] for k,v in re.findall(r'"(\w+)": \[([^\]]*)\]',gd)}; room=10**(float(re.search(r'HEADROOM := (-?[\d.]+)',gd)[1])/20); C={}
    def L(n):
        if n not in C: C[n]=sf.read(O/f'music/{n}.ogg')[0]
        return C[n]
    for n in SONGS:
        for mood,b in [('fight',''),('byway','byway'),('elite','hunt')]+[(m,x) for x in BOSSES if BOSSES[x][0]==n for m in('boss','turned')]:
            y=L(f'{n}_ambience').copy()
            for stem,k in zip(['drone','pulse','melody','danger','boss','turn'],mix[mood]):
                if k: x=L(f"{n}_{b if stem=='boss' else stem}"); m=min(len(x),len(y)); y=y[:m]+x[:m]*k
            yield round(float(20*np.log10(np.abs(y).max()*room)),2),n,mood,b,round(float(loud(y)),1)
if __name__=='__main__':
    what=sys.argv[1:] or ['music','sfx']
    with ProcessPoolExecutor(10) as ex:
        A=[ex.submit(song,(n,s)) for n in SONGS for s in['ambience','drone','pulse','melody','danger','turn','hunt','byway']+[b for b in BOSSES if BOSSES[b][0]==n]]+[ex.submit(tune,t) for t in('title','island')] if 'music' in what else []
        B=[ex.submit(sfx,i) for i in range(3)] if 'sfx' in what else []
        res=[a.result() for a in A]+[r for b in B for r in b.result()]
    back=list(peaks(r[0] for r in res)); print(len(res),'files, loudest once decoded',max(back)[0],'dBFS')
    held=[h for h in map(ringing,[r[0] for r in res if 'sfx' in r[0]]) if h]; print('high steady tones for a person to listen to:',held or 'none')
    bad=[b for b in back if b[0]>-.5]
    if 'music' in what:
        top=sorted(mixes(),reverse=True); print('fullest mixes',top[:3]); bad+=[t for t in top if t[0]>-.5]
        road={t[1]:t[4] for t in top if t[2]=='fight'}; soft=[t for t in top if t[2]=='boss' and t[4]<road[t[1]]+.5]
        if soft: sys.exit(f'a boss arrives quieter than its road: {soft}, roads {road}')
    if bad: sys.exit(f'over the limit once decoded: {bad}')
