"""assets/source -> assets/runtime. Slices sheets, trims cut-outs, records foot anchors.
Run: .venv/bin/python tools/build_art.py     (needs pillow, numpy)"""
import json, hashlib, re
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from PIL import Image, ImageFilter
R=Path(__file__).resolve().parents[1]; G=R/'assets/source/gen'; K=R/'assets/source/kit/art'; O=R/'assets/runtime'
def save(im,p,q=92):
    p.parent.mkdir(parents=True,exist_ok=True); im.save(p,'WEBP',quality=q,method=4,exact=False)
def clean(im,key=False):
    im=im.convert('RGBA'); a=np.asarray(im).astype(np.float32)
    if key or a[...,3].min()>250:   # flat magenta background
        d=np.minimum(a[...,0],a[...,2])-a[...,1]; al=np.clip(1-(d-60)/110,0,1)
        a[...,3]=al*255; spill=np.clip(d,0,255)*(al<1); a[...,0]-=spill*.8; a[...,2]-=spill*.8
    al=np.clip((a[...,3]-24)*255/(255-34),0,255)
    # bleed edge colour into the transparent border so scaling never shows a halo
    rgb=a[...,:3].copy(); solid=(al>200)[...,None].astype(np.float32)
    acc=rgb*solid; w=solid.copy()
    for r in (2,5):
        f=lambda c: np.asarray(Image.fromarray(np.clip(c,0,255).astype(np.uint8)).filter(ImageFilter.BoxBlur(r))).astype(np.float32)
        b=np.stack([f(acc[...,i]) for i in range(3)],-1); bw=f(w[...,0]*255)[...,None]/255
        fill=(w<.5)&(bw>.02); acc=np.where(fill,b/np.maximum(bw,.02),acc); w=np.where(fill,1,w)
    edge=(al<200)[...,None]&(w>.5); rgb=np.where(edge,acc,rgb)
    return Image.fromarray(np.dstack([np.clip(rgb,0,255),al]).astype(np.uint8),'RGBA')
# paper white left standing between a figure's arms and clothes: (x,y) inside each hole, as fractions of the finished picture
HOLES=dict(maren_idle=[(231/768,328/751),(452/768,367/751)])
def unhole(im,spots):
    if not spots: return im
    from scipy import ndimage as nd
    a=np.asarray(im).copy(); al=a[...,3]>40; ys=np.where(al.any(1))[0]; xs=np.where(al.any(0))[0]; c=a[...,:3].astype(int)
    lab,_=nd.label((c.min(2)>205)&(c.max(2)-c.min(2)<26)&al)
    for fx,fy in spots:
        x=int(xs[0]+fx*(xs[-1]-xs[0])); y=int(ys[0]+fy*(ys[-1]-ys[0])); near=lab[y-6:y+7,x-6:x+7]; k=np.bincount(near[near>0]).argmax()
        m=nd.gaussian_filter(nd.binary_dilation(lab==k,iterations=3).astype(np.float32),1.2); a[...,3]=(a[...,3]*(1-m)).astype(np.uint8)
    return Image.fromarray(a,'RGBA')
def foot(im):
    a=np.asarray(im)[...,3]>128; ys=np.where(a.any(1))[0]; y1=ys[-1]; band=a[max(0,int(y1-im.height*.10)):y1+1]
    xs=np.where(band.any(0))[0]; return float((xs[0]+xs[-1])/2)
def actor(job):
    src,name,H=job; im=clean(Image.open(src)); im=unhole(im,HOLES.get(name,[])); W0,H0=im.size; bb=Image.fromarray(((np.asarray(im)[...,3]>40)*255).astype(np.uint8)).getbbox(); im=im.crop(bb)
    k=H/H0; im=im.resize((max(1,round(im.width*k)),max(1,round(im.height*k))),Image.LANCZOS); q=Image.new('RGBA',(im.width+12,im.height+12)); q.paste(im,(6,6)); im=q   # clear border stops edge smears
    save(im,O/'actors'/f'{name}.webp',90)
    return name,dict(w=im.width,h=im.height,foot=round(foot(im)/im.width,4),base=round((H0-bb[3])*k,1),area=round(float((np.asarray(im)[...,3]>128).sum())**.5,1))
def scene(job):
    src,name=job; im=Image.open(src).convert('RGB'); 
    if im.width!=1920: im=im.resize((1920,1080),Image.LANCZOS)
    if name=='hub_ruin':     # nobody is home: only the sun may leave warm light on the water
        a=np.asarray(im).astype(np.float32); y,x=np.mgrid[0:1080,0:1920]; warm=np.clip((a[...,0]-a[...,2]-8)/50,0,1); below=np.clip((y-644)/14,0,1); sun=np.exp(-((x-1178)/52.)**2)
        k=(warm*below*(1-sun))[...,None]; g=(a@[.3,.59,.11])[...,None]; cold=np.concatenate([g*.30,g*.62,g*.64],2)*.62+np.array([2,14,16]); im=Image.fromarray(np.clip(a*(1-k)+cold*k,0,255).astype(np.uint8))
    save(im,O/'scenes'/f'{name}.webp',90)
    if name.startswith('stage_'):      # find the floor: strongest horizontal edge between 60% and 74%
        g=np.asarray(im.convert('L')).astype(np.float32); d=np.abs(np.diff(g,axis=0)).mean(1); lo,hi=int(1080*.60),int(1080*.72)
        return name,round((lo+int(d[lo:hi].argmax()))/1080,4)
def cells(job):
    src,cols,rows,out,size,alpha=job; im=Image.open(src); im=clean(im) if alpha else im.convert('RGB'); w,h=im.width/cols,im.height/rows; n=0; r=[]
    for y in range(rows):
        for x in range(cols):
            if n>=len(out): break
            name=out[n]; n+=1
            if not name: continue
            ins=0 if alpha else .012; c=im.crop((round((x+ins)*w),round((y+ins)*h),round((x+1-ins)*w),round((y+1-ins)*h)))
            if alpha:
                a=np.asarray(c)[...,3]>60
                # keep the largest blob group: drop slivers of neighbours that touch the cell edge
                bb=Image.fromarray((a*255).astype(np.uint8)).getbbox() or (0,0,c.width,c.height); c=c.crop(bb); s=max(c.size); q=Image.new('RGBA',(s,s)); q.paste(c,((s-c.width)//2,(s-c.height)//2)); c=q
            save(c.resize(size,Image.LANCZOS),O/name,90); r.append(name)
    return r
CACHE=R/'.tools/art_cache.json'
def main():
    """Only rebuilds what changed since the last run. Delete .tools/art_cache.json to force everything."""
    old=json.loads(CACHE.read_text()) if CACHE.exists() else {}; new={}
    me=hashlib.md5(Path(__file__).read_bytes()+(R/'game/content/relics.json').read_bytes()+(R/'game/content/events.json').read_bytes()+(R/'game/content/cards.json').read_bytes()).hexdigest()
    def memo(ex,fn,jobs):
        out=[]; todo=[]
        for j in jobs:
            st=j[0].stat(); k=fn.__name__+str(j[1:])+str(j[0]); sig=f'{st.st_mtime_ns}/{st.st_size}/{me}'
            if k in old and old[k][0]==sig: out.append(old[k][1]); new[k]=old[k]
            else: todo.append((k,sig,j))
        for (k,sig,j),r in zip(todo,ex.map(fn,[t[2] for t in todo])): new[k]=[sig,r]; out.append(r)
        print(fn.__name__,'rebuilt',len(todo),'of',len(jobs)); return out
    meta=dict(actors={},floor={}); jobs=[]
    E=json.loads((R/'game/content/enemies.json').read_text()); missing=[]
    for e in E:
        b=e['id'][4:] if (G/'enemies'/f"{e['id'][4:]}.png").exists() and e['id'].startswith('the_') else e['id']
        for suf in ('','_strike','_phase2','_hurt','_windup','_guard'):
            f=G/'enemies'/f'{b}{suf}.png'
            if not f.exists(): f=G/'enemies'/f"{e['id']}{suf}.png"
            if f.with_name(f.stem+'_r1c1.png').exists(): f=f.with_name(f.stem+'_r1c1.png')  # reviewed replacement
            if f.exists(): jobs.append((f,e['id']+suf,760 if e['kind']!='normal' else 640))
            elif suf in('','_strike'): missing.append(e['id']+suf)
    for f in sorted((G/'friends').glob('*.png')) if (G/'friends').exists() else []: jobs.append((f,f.stem.replace('_act','_strike'),420))
    kit={'orrin':'04-breakwater','sela':'08-mirror','yew':'09-gardener','vesper':'10-astronomer'}
    for h in ('orrin','sela','yew','vesper','maren'):
        for p in ('idle','strike','block','feed','hurt','fallen','win','cast','windup','recover','step')+(('throw',) if h=='orrin' else ()):
            f=G/'poses'/f'{h}_{p}.png'
            if not f.exists() and p=='idle' and h in kit: f=K/f'{kit[h]}.png'
            if f.exists(): jobs.append((f,f'{h}_{p}',760))
            elif p!='step': missing.append(f'{h}_{p}')
    # hub_b is hub with Maren's surgery added; it takes the place of the first painting.
    better=(G/'scenes/hub_b.png').exists()
    sc=[(f,'hub' if f.stem=='hub_b' else f.stem) for f in (G/'scenes').glob('*.png') if not (better and f.stem=='hub') and not f.stem.endswith('_alt') and not f.stem.startswith('key_')]+[(K/'03-salt-stage.png','stage_salt_1'),(K/'11-orchard-stage.png','stage_orchard_1'),(K/'12-noon-stage.png','stage_noon_1'),(K/'01-cover.png','cover'),(K/'02-pilgrims.png','pilgrims')]
    C=json.loads((R/'game/content/cards.json').read_text()); sheets={}
    for c in C:
        if c.get('token') or c['art'][0]==99: continue   # 99: a painting of its own
        sh,i=c['art']; sheets.setdefault(sh,{})[i]=c['id']
    cj=[]
    for sh,m in sheets.items():
        f=K/'06-card-art.png' if sh==0 else G/'cards'/f'sheet_{sh:02d}.png'
        if f.exists(): cj.append((f,3,3,[f"cards/{m[i]}.webp" if i in m else None for i in range(9)],(400,400),False))
        else: missing.append(f.name)
    RL=json.loads((R/'game/content/relics.json').read_text()); ids=[r['id'] for r in RL]
    cj.append((K/'13-treasures.png',4,4,[f'relics/{i}.webp' for i in ids[:16]],(192,192),True))
    rest=[r['id'] for r in RL[16:] if r['tier']!='friend']  # the sheet's last eight cells, suit and resource icons, are drawn by glyph.gd instead
    for s in range(4):
        f=G/'relics'/f'relics_{s+1}.png'
        if f.exists(): cj.append((f,4,4,([f'relics/{i}.webp' for i in rest[s*16:s*16+16]]+[None]*16)[:16],(192,192),True))
        else: missing.append(f.name)
    EV=json.loads((R/'game/content/events.json').read_text())
    for s in range(11):
        f=G/'events'/f'events_{s+1:02d}.png'
        if f.exists(): cj.append((f,2,2,[f"events/{e['id']}.webp" for e in EV[s*4:s*4+4]],(900,600),False))
        else: missing.append(f.name)
    ui=[]; pr=[(f,f.stem) for f in sorted((G/'props').glob('*.png'))] if (G/'props').exists() else []
    size={'logo':1100,'card_':560,'sun_':900,'tooth':300,'node_':220,'cost':160,'suit_':200,'plate_':1000,'button':700,'banner':1200,'intent':320,'rope':1200,'cursor':64}
    for f in (G/'ui').glob('*.png') if (G/'ui').exists() else []:
        ui.append((f,next((v for k,v in size.items() if f.stem.startswith(k)),512)))
    # single-image replacements for sheet cells: token cards, relics by id, or <sheet>_r<row>c<col>.png (1-based)
    one=[(G/'cards'/f"token_{c['id']}.png",f"cards/{c['id']}.webp",(400,400),False) for c in C if c.get('token')]+[(G/'cards'/f"{c['id']}.png",f"cards/{c['id']}.webp",(400,400),False) for c in C]+[(G/'relics'/f'{i}.png',f'relics/{i}.webp',(192,192),True) for i in ids]+[(G/'friends'/f'{i}.png',f'relics/{i}.webp',(192,192),True) for i in ids]+[(G/'events'/f"{e['id']}.png",f"events/{e['id']}.webp",(900,600),False) for e in EV]
    marks=re.findall(r'"(\w+)": \["',(R/'game/app/meta.gd').read_text().split('const ACH')[1].split('\n}')[0])
    for s in range(2):
        f=G/'ui_marks'/f'marks_{s+1}.png'
        if f.exists(): cj.append((f,4,4,[f'marks/{i}.webp' for i in marks[s*16:s*16+16]],(192,192),True))
        else: missing.append(f.name)
    for (f,cols,rows,names,size,cut) in list(cj):
        for r in range(rows):
            for q in range(cols):
                p=f.with_name(f'{f.stem}_r{r+1}c{q+1}.png')
                if p.exists() and r*cols+q<len(names) and names[r*cols+q]: one.append((p,names[r*cols+q],size,cut))
    over={n for p,n,_,_ in one if p.exists()}
    cj=[(f,a,b,[None if n in over else n for n in names],s,t) for f,a,b,names,s,t in cj]+[(p,1,1,[n],s,t) for p,n,s,t in one if p.exists()]
    with ProcessPoolExecutor(8) as ex:
        A=memo(ex,actor,jobs); S=memo(ex,scene,sc); L=memo(ex,cells,cj); U=memo(ex,uione,ui); memo(ex,prop,pr)
        meta['actors']=dict(A); meta['floor']={k:v for k,v in filter(None,S)}; n=sum(len(x) for x in L); meta['ui']=dict(U)
    (R/'game/content/art.json').write_text(json.dumps(meta,indent=0,sort_keys=True))
    CACHE.write_text(json.dumps(new))
    print(len(jobs),'actors',len(sc),'scenes',n,'cells',len(ui),'ui; missing',len(missing),missing[:60])
def prop(job):
    f,name=job; im=clean(Image.open(f)); im=im.crop(Image.fromarray(((np.asarray(im)[...,3]>30)*255).astype(np.uint8)).getbbox()); k=min(1,(dict(lighthouse_beam=900,jaw_upper=1536,jaw_lower=1536,wave_crest=1000,floor_crack=1000,thorn_cane=760,moon_whole=640,moon_half_left=640,moon_half_right=640,mark_hit=640,mark_slash=720,mark_claws=720,mark_crush=720,mark_pierce=760,mark_lash=820,mark_sparks=640,ring_torn=640,star_glint=420,leaf_scrap=220).get(name,560))/max(im.size))
    im=im.resize((max(1,round(im.width*k)),max(1,round(im.height*k))),Image.LANCZOS); q=Image.new('RGBA',(im.width+8,im.height+8)); q.paste(im,(4,4)); save(q,O/'props'/f'{name}.webp',90); return name
def uione(job):
    f,m=job; im=Image.open(f); card=f.stem in('card_fang','card_shell','card_star','card_junk')
    if card:
        im=im.convert('RGBA'); a=np.asarray(im).astype(np.int32); key=(np.minimum(a[...,0],a[...,2])-a[...,1]>90)&(a[...,3]>100); ys,xs=np.where(key)
        h,w=key.shape; rowf=key.sum(1)>w*.4; colf=key.sum(0)>h*.25; y=np.where(rowf)[0]; x=np.where(colf)[0]; win=[x[0]/w,y[0]/h,(x[-1]+1)/w,(y[-1]+1)/h] if len(x) and len(y) else [0.06,0.11,0.94,0.59]
        im=clean(im,key=True)
        # clean() keys only magenta; restore the sheet's own transparency
        b=np.asarray(im).copy(); b[...,3]=np.minimum(b[...,3],np.clip(a[...,3],0,255)); im=Image.fromarray(b.astype(np.uint8),'RGBA')
    else: im=clean(im); win=None
    bb=Image.fromarray(((np.asarray(im)[...,3]>20)*255).astype(np.uint8)).getbbox(); w0,h0=im.size
    if not f.stem.startswith('sun_'): im=im.crop(bb)
    if win: win=[(win[0]*w0-bb[0])/im.width,(win[1]*h0-bb[1])/im.height,(win[2]*w0-bb[0])/im.width,(win[3]*h0-bb[1])/im.height]
    k=m/max(im.size); im=im.resize((round(im.width*k),round(im.height*k)),Image.LANCZOS)
    p=O/'ui'/f'{f.stem}.png'; p.parent.mkdir(parents=True,exist_ok=True); im.save(p); return f.stem,dict(w=im.width,h=im.height,win=win)
if __name__=='__main__': main()
