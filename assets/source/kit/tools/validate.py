"""Validate the seed library and packaged art with standard Python 3."""
from pathlib import Path
from collections import Counter
import hashlib, json, re, struct
root = Path(__file__).resolve().parents[1]
def read(name):
    return json.loads((root/'data'/f'{name}.json').read_text(encoding='utf8'))
cards, heroes, enemies, relics, art = map(read, ('cards','heroes','enemies','relics','art'))
prompt=(root/'The-Sun-Has-Teeth.md').read_text(encoding='utf8')
for items, n in [(cards,60),(heroes,4),(enemies,31),(relics,16)]:
    assert len(items)==len({i['id'] for i in items})==n
    assert all(i['name'] in prompt for i in items)
assert Counter(c['pool'] for c in cards)=={k:12 for k in ['shared']+[h['id'] for h in heroes]}
for c in cards:
    assert 0<=c['cost']<=3 and c['suit'] in ('Fang','Shell','Star')
    assert c['base']!=c['upgrade'] and 0<=c['prototype_cell']<9
    assert c['base'] in prompt and c['upgrade'] in prompt
for h in heroes:
    assert len(h['deck'])==10
    assert set(h['deck'])=={c['id'] for c in cards if c['pool'] in (h['id'],'shared') and c['rarity']=='starter'}
assert Counter(e['kind'] for e in enemies)==dict(normal=18,elite=6,boss=6,final=1)
for e in enemies:
    assert len(e['patterns'])==(2 if e['kind'] in ('boss','final') else 1)
    for phase in e['patterns']:
        for turn in phase:
            assert 1<=len(turn)<=2 and any('!' not in tile for tile in turn)
            assert all(re.fullmatch('[FST][1-9][0-9]*!?',tile) for tile in turn)
assert sorted(r['prototype_cell'] for r in relics)==list(range(16))
assert len(art)==13
for i in art:
    b=(root/i['path']).read_bytes()
    assert hashlib.sha256(b).hexdigest()==i['sha256']
    assert tuple(i['size'])==struct.unpack('>II',b[16:24])
    assert i['alpha']==(int(Path(i['path']).name[:2]) in (4,5,7,8,9,10,13))
for f in (root/'preview').glob('*'):
    for path in re.findall(r'\.\./art/[a-z0-9-]+\.png',f.read_text(encoding='utf8')):
        assert (f.parent/path).is_file()
print('PASS • 4 decks, 60 cards and upgrades, 31 enemies, 16 relics, 13 art files and preview references')
