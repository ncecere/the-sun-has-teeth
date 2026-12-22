"""Compile tools/content/*.txt into typed JSON under game/content.

Run: python3 tools/build_content.py      (standard library only)
The text tables are a compact authoring notation. Nothing at runtime parses it, or English.
"""
import json, re, sys
from pathlib import Path
R = Path(__file__).resolve().parents[1]; T = R/'tools/content'; O = R/'game/content'
SUITS = 'FST'
OPS = {'deal','guard','draw','spark','next','surge','surgecap','facet','ivory','briar','briardouble','spend','orbit',
 'hold','enter','back','discard','burnhand','recover','make','heal','losehp','bleed','hunger','wild','recall','memup',
 'still','blunt','blunt_first','power','regen','hothouse','nodecay','bank','edge','hurt','wound','unpower','riposte'}
SRC = {'surge','facet','ivory','hunger','guard','tbriar','field','spent','landed','plays','fedcount','darks','enemies'}
CONDS = {'fed','unfed','mem_ready','mem_played','guard','tguard','tbriar','field','low','small','kill','combo','prevF','prevS','prevT',
 'play3','landed2','spent','surge2','surge3','facet3','hungry','hunger2','dawn','noon','dark'}
NEXT = {'spark','draw','guard','surge','facet','ivory','briarall','keepguard'}
TRAITS={'cling','pack','brine','spines','shellback','jealous','float','feast','manners','parting','hurry','fury',
 'turncoat','ripen','snatch','heavy','fee','wary','knot','bill','husk','stare','harmony','fare','clockwork','rope','swarm','stagger',
 'sheds','wobble','cutback','drawn','duel','copy','melts','even','waxing','egg','fuse'}
def die(m): sys.exit('CONTENT ERROR: '+m)
def slug(n): return re.sub(r'[^a-z0-9]+','_',n.lower().replace("'",'').replace('’','')).strip('_')
def num(t):
    a=t.split('/'); a=[int(x) for x in a]; return a if len(a)==2 else a*2
def eff(txt):
    txt=txt.strip(); e={}
    m=re.match(r'\?(\w+):\s*(.*)$',txt)
    if m:
        e['if']=m[1]; txt=m[2]
        if m[1] not in CONDS: die('condition '+m[1])
    w=txt.split(); e['op']=w.pop(0)
    if e['op'] not in OPS: die('op '+e['op']+' in '+txt)
    if e['op']=='still': return dict(op='still',fx=eff(' '.join(w)))   # paid at the end of a turn without a Feed
    if e['op'] in ('next','regen'):
        e['what']=w.pop(0)
        if e['what'] not in NEXT: die('next '+e['what'])
    if e['op']=='spend':
        e['what']=w.pop(0)
        if w[0]=='all': e['n']=[99,99]; e['max']=True; w.pop(0)
    if e['op']=='enter': e['phase']=['dawn','noon','dark'].index(w.pop(0))
    if e['op'] in ('make','power'): e['id']=w.pop(0)
    for t in w:
        if re.fullmatch(r'-?\d+(/-?\d+)?',t):
            if e['op']=='regen' and 'n' in e: e['turns']=num(t)
            else: e['n']=num(t)
        elif t in ('all','others','again','turns'):
            if t!='turns': e[t]=True
        elif m:=re.fullmatch(r'\+(\d+(?:/\d+)?)\*(\w+)',t):
            if m[2] not in SRC: die('source '+m[2])
            e['per']=num(m[1]); e['src']=m[2]
        elif m:=re.fullmatch(r'\+(\d+(?:/\d+)?)\?(\w+)',t):
            if m[2] not in CONDS: die('condition '+m[2])
            e['bonus']=num(m[1]); e['bif']=m[2]
        elif m:=re.fullmatch(r'cap(\d+)',t): e['cap']=int(m[1])
        elif t=='x1+spent': e['hits']=1; e['hits_src']='spent'
        elif m:=re.fullmatch(r'x(\d)\?(\w+)',t): e['hits']=int(m[1]); e['hif']=m[2]
        elif m:=re.fullmatch(r'x(\d)',t): e['hits']=int(m[1])
        else: die(f'token {t} in {txt}')
    if e['op'] in ('deal','guard','heal','briar') and 'n' not in e: die('number missing '+txt)
    return e
def effs(t): return [eff(x) for x in t.split(';') if x.strip()]
POWERS = {
 'long_way':dict(text='At the start of each turn draw {n} more.',t=[dict(on='turn',fx='draw N')]),
 'sharpen':dict(text='Your Fang Memories hit for {n} more.',stat='mem_fang'),
 'bread_salt':dict(text='When you Feed, gain {n} Guard.',t=[dict(on='feed',fx='guard N')]),
 'rope':dict(text='Gain {n} Guard for each Surge you spend.',t=[dict(on='spend_surge',fx='guard N',times=1)]),
 'stands':dict(text='Up to {n} Guard stays with you between turns.',stat='guard_keep'),
 'hall':dict(text='Mixing suits can earn {n} more Facet each turn.',stat='pair_limit'),
 'likeness':dict(text='Facets give {n} more Guard when they spend themselves.',stat='facet_guard'),
 'unsilvered':dict(text='Facets stop spending themselves. Earning one by mixing suits deals {n} to the leftmost enemy.',stat='facet_bank',t=[dict(on='pair',fx='hurt N')]),
 'perennial':dict(text='At the start of each turn apply {n} Briar to all enemies.',t=[dict(on='turn',fx='briar N all')]),
 'row':dict(text='Each time Briar hurts an enemy, gain {n} Guard.',t=[dict(on='briar',fx='guard N')]),
 'root':dict(text='When you play a Shell, apply {n} Briar to the leftmost enemy.',t=[dict(on='play',suit='S',fx='briar N left')]),
 'fixed':dict(text='Noon adds {n} more to the first hit.',stat='noon_edge'),
 'office':dict(text='Each Dark play gives {n} Guard.',t=[dict(on='play',phase=2,fx='guard N')]),
 'thirty_third':dict(text='When the sun bites, draw 2 and gain 2 Spark.',t=[dict(on='bite',fx='draw 2; spark 2')]),
 'tower':dict(text='When you gain Ivory, gain {n} Guard.',t=[dict(on='ivory',fx='guard N')]),
 'dentist':dict(text='Bites cost {n} less HP.',stat='feed_loss_minus'),
}
def trig_fx(s,left_ok=True):
    out=[]
    for part in s.split(';'):
        part=part.strip(); left=part.endswith(' left'); part=part[:-5] if left else part
        nn=' N' in part; part=part.replace(' N',' 1')
        e=eff(part)
        if nn: e['N']=True
        if left: e['left']=True
        out.append(e)
    return out
def cards():
    kit={c['name']:c for c in json.loads((R/'assets/source/kit/data/cards.json').read_text())}
    cells=json.loads((T/'card_cells.json').read_text()); out=[]; pool=''
    for l in (T/'cards.txt').read_text().splitlines():
        if l.startswith('@'): pool=l[2:].strip(); continue
        if not l.strip() or l[0]=='#': continue
        f=l.split('|')
        if len(f)!=7: die('columns '+l)
        name,suit,cost,rar,fx,flags,brief=f
        c=dict(id=slug(name),name=name,pool=pool,suit=suit,cost=num(cost),rarity=rar,fx=effs(fx),brief=brief)
        assert suit in SUITS and rar in('starter','common','uncommon','rare'),l
        for fl in flags.split(): c[fl]=True
        targeted=[e for e in c['fx'] if (e['op'] in('deal','briar','blunt') and not e.get('all') and not e.get('others')) or (e['op']=='spend' and e['what']=='briar')]
        c['target']='enemy' if targeted else 'none'
        if name in kit:
            k=kit[name]; assert k['id']==c['id'] and k['pool']==pool and k['suit'][0].replace('S',k['suit'][0])[0:1] and k['cost']==c['cost'][0] and k['rarity']==rar, name
            c['kit']=True
        if c['id'] in cells: c['art']=cells[c['id']]
        elif name in kit: c['art']=[0,kit[name]['prototype_cell']]
        else: c['art']=[99,0]   # painted on its own, assets/source/gen/cards/<id>.png
        out.append(c)
    # ten mastery sidegrades per hero, two per step, never the ones a strategy depends on
    M=json.loads((T/'mastery.json').read_text())
    ids={c['id']:c for c in out}
    for h,ls in M.items():
        assert len(ls)==10,h
        for i,x in enumerate(ls):
            assert ids[x]['pool']==h and not ids[x].get('kit') and ids[x]['rarity']!='starter',x
            ids[x]['mastery']=i//2+1
    toks=[dict(id='shard',name='Shard',pool='token',suit='F',cost=[0,0],rarity='token',fx=effs('deal 4'),burn=True,token=True,target='enemy',art=[90,1],brief='a glass splinter'),
          dict(id='molar',name='Spare Molar',pool='token',suit='F',cost=[0,0],rarity='token',fx=effs('deal 3; ivory 1'),burn=True,token=True,target='enemy',art=[90,4],brief='a loose molar'),
          dict(id='brine',name='Brine',pool='token',suit='S',cost=[1,1],rarity='token',fx=[],burn=True,token=True,junk=True,target='none',art=[90,0],brief='cold salt water')]
    toks[1]['name']='Milk Molar'
    # debts: they stay in the deck, bite from the hand, and the sun will take them
    for i,(id,name,suit,brief) in enumerate((('unpaid_bill','Unpaid Bill','F','a restaurant bill folded into teeth'),('old_grief','Old Grief','S','a small scuffed suitcase, slightly open'),('bad_star','Bad Star','T','a glaring star pinned to midnight cloth'))):
        toks.append(dict(id=id,name=name,pool='curse',suit=suit,cost=[2,2],rarity='debt',fx=[],token=True,junk=True,hold=2,target='none',art=[90,0],brief=brief))
    return out+toks
def relics():
    kit=[r['id'] for r in json.loads((R/'assets/source/kit/data/relics.json').read_text())]; out=[]
    for l in (T/'relics.txt').read_text().splitlines():
        if not l.strip() or l[0]=='#': continue
        name,tier,text,beh,vis=l.split('|'); b=json.loads(beh); r=dict(id=kit[len(out)] if len(out)<16 else slug(name),name=name,tier=tier,text=text,cell=len(out)); r.update(b)
        for t in r.get('t',[]): t['fx']=effs(t['fx'])
        out.append(r)
    return out
def enemies():
    kit={e['id']:e for e in json.loads((R/'assets/source/kit/data/enemies.json').read_text())}; out=[]
    kitname={e['name']:e for e in kit.values()}
    for l in (T/'enemies.txt').read_text().splitlines():
        if not l.strip() or l[0]=='#': continue
        id,name,reg,kind,hp,p1,p2,rule=l.split('|')
        def pat(p): return [[dict(k=t[0],n=int(t[1:].rstrip('!')),lock=t.endswith('!')) for t in row.split()] for row in p.split(' / ')]
        pats=[pat(p) for p in (p1,p2) if p]
        for p in pats:
            for row in p: assert 1<=len(row)<=2 and any(not t['lock'] for t in row) and all(t['k'] in SUITS for t in row),name
        assert len(pats)==(2 if kind in('boss','final') else 1),name
        if name in kitname:
            k=kitname[name]; assert k['hp']==int(hp) and k['kind']==kind,name
            assert k['patterns']==[[r.split() for r in p.split(' / ')] for p in (p1,p2) if p],name
        out.append(dict(id=id,name=name,region=reg,kind=kind,hp=int(hp),patterns=pats,rule=rule))
    by={e['id']:e for e in out}; seen=set()
    for l in (T/'traits.txt').read_text().splitlines():
        if not l.strip() or l[0]=='#': continue
        id,tr,text,gift=l.split('|'); e=by[id]; seen.add(id)
        if tr:
            w=tr.split(); assert w[0] in TRAITS,tr; assert not e['rule'],id
            e['trait']=dict(k=w[0],n=int(w[1]) if len(w)>1 else 0); e['rule']=text
        if gift: e['gift']=effs(gift)
    assert seen==set(by),set(by)-seen
    return out

BONDS={'front','lean','avenge','cover','rope','slight','nerve'}
def formations(E):
    by={e['id']:e for e in E}; out={}
    for l in (T/'formations.txt').read_text().splitlines():
        if not l.strip() or l[0]=='#': continue
        reg,foes,bond=[x.strip() for x in l.split('|')]; foes=foes.split()
        assert 2<=len(foes)<=3 and len(set(foes))==len(foes) and (not bond or bond in BONDS),l
        for f in foes: assert by[f]['region']==reg and by[f]['kind']=='normal',l
        assert foes not in [x['foes'] for x in out.get(reg,[])],l
        out.setdefault(reg,[]).append(dict(foes=foes,bond=bond))
    return out
REQ={'gold','hp','hunger','deck','nonstarter'}
def events():
    out=[]; cur=None
    for l in (T/'events.txt').read_text().splitlines():
        if not l.strip() or l.startswith('#'): continue
        if l.startswith('== '):
            f=[x.strip() for x in l[3:].split('|')]; cur=dict(id=f[0],name=f[1],regions=f[2].split(','),needs=f[3],brief=f[4],text='',detail='',options=[],cell=len(out)); out.append(cur)
        elif l.startswith('? '): cur['detail']=l[2:]
        elif l.startswith('* '):
            f=[x.strip() for x in l[2:].split('|')]
            if len(f)!=5: die('option '+l)
            req=[]
            for r in f[2].split():
                m=re.fullmatch(r'(\w+)(?:(>=|>|<)(\d+))?',r); assert m and m[1] in REQ,r
                req.append([m[1],m[2] or '',int(m[3] or 0)])
            fx=[]
            for x in f[3].split(';'):
                w=x.split(); assert w[0] in {'gold','heal','hurt','maxhp','hunger','cool','remove','upgrade','relic','draft','dup','fight','flag','swap','reveal','friend','curse','boss'},x
                fx.append([w[0]]+[int(a) if re.fullmatch(r'-?\d+',a) else a for a in w[1:]])
            cur['options'].append(dict(label=f[0],cost=f[1],req=req,fx=fx,result=f[4]))
        else: cur['text']=l
    for e in out:
        n=len(e['text'].split()); assert 35<=n<=90,(e['id'],n)
        assert len(e['options'])>=2 and e['detail'],e['id']
        if e['id'].startswith('hoard_'): continue
        if e['needs']: assert any(['flag',e['needs'],1] in o['fx'] for x in out for o in x['options']),e['id']
    return out
def main():
    C=cards(); E=enemies(); RL=relics(); EV=events()
    B=json.loads((T/'balance.json').read_text())
    if set(B)-{'_note','enemies'}: die('balance.json: nothing reads '+', '.join(sorted(set(B)-{'_note','enemies'})))
    if set(B['enemies'])-{e['id'] for e in E}: die('balance.json: no such enemy '+', '.join(sorted(set(B['enemies'])-{e['id'] for e in E})))
    for i,o in B['enemies'].items():
        if set(o)-{'hp','one','two','why'}: die(f'balance.json {i}: nothing reads '+', '.join(sorted(set(o)-{'hp','one','two','why'})))
    for e in E:
        o=B['enemies'].get(e['id'],{}); e['hp']=o.get('hp',e['hp'])
        for i,k in enumerate(('one','two')):
            if k in o: e['patterns'][i]=[[dict(k=t[0],n=int(t[1:].rstrip('!')),lock=t.endswith('!')) for t in row.split()] for row in o[k].split(' / ')]
        for p in e['patterns']:
            for row in p: assert 1<=len(row)<=3 and any(not t['lock'] for t in row),e['id']
    P={k:dict(id=k,text=v['text'],stat=v.get('stat',''),t=[{**{a:b for a,b in t.items() if a!='fx'},'fx':trig_fx(t['fx'])} for t in v.get('t',[])]) for k,v in POWERS.items()}
    for n,xs in (('card',C),('enemy',E),('relic',RL)):
        ids=[x['id'] for x in xs]; dup={i for i in ids if ids.count(i)>1}
        if dup: die(f'duplicate {n} {dup}')
    for c in C:
        for e in c['fx']:
            if e['op']=='power': assert e['id'] in P,c['id']
    text=json.dumps([C,E,RL,P,EV]).lower()
    for bad in ('bell','chime','gong'):
        for m in re.finditer(r'\b'+bad+r's?\b',text): die('owner rule, no bells: '+text[max(0,m.start()-30):m.end()+20])
    O.mkdir(parents=True,exist_ok=True)
    def dump(name,o): (O/name).write_text(json.dumps(o,separators=(',',':'),ensure_ascii=False).replace('},{"id"','},\n{"id"')+'\n')
    dump('cards.json',C); dump('enemies.json',E); dump('relics.json',RL); dump('powers.json',list(P.values()))
    dump('formations.json',formations(E)); dump('events.json',EV); print(len(EV),'events')
    print(len([c for c in C if not c.get('token')]),'cards',len(E),'enemies',len(RL),'relics',len(P),'powers')
main()
