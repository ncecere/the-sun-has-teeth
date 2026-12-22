#!/usr/bin/env python3
"""Build every release from a clean import.   python3 tools/export.py [windows linux macos] [--demo-only|--full-only]
Writes export_presets.cfg (generated, do not edit by hand), builds/<name>/ and builds/MANIFEST.json.
Needs Godot 4.8 in .tools/Godot.app (or $GODOT) and release templates in .tools/templates.  See docs/BUILDING.md."""
import json, os, sys, subprocess, hashlib, shutil, time
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); os.chdir(R)
G=os.environ.get("GODOT",".tools/Godot.app/Contents/MacOS/Godot")
VER=[l.split('"')[1] for l in open("project.godot") if l.startswith("config/version")][0]
DEV="assets/source/*,game/dev/*,tests/*,tools/*,docs/*,builds/*,store/*,.venv/*,.tools/*,*.md,*.py,*.sh"
# The demo leaves out later places and people, so it is smaller and spoils nothing.
E=json.load(open("game/content/enemies.json")); E=E if isinstance(E,list) else list(E.values())
early=[e["id"] for e in E if e["region"] in("salt","market")]
def spoilers():
    out=[]
    for f in sorted(os.listdir("assets/runtime/actors")):
        if f.endswith(".import"): continue
        n=f.rsplit(".",1)[0]
        late=[e["id"] for e in E if e["id"] not in early]
        if any(n==i or n.startswith(i+"_") for i in late) and not any(n==i or n.startswith(i+"_") for i in early): out.append("assets/runtime/actors/"+f)
    for root,_,fs in os.walk("assets/runtime"):
        for f in sorted(fs):
            if f.endswith(".import"): continue
            if any(f.startswith(p) for p in("stage_orchard","stage_marsh","stage_noon","stage_under","stage_sun","map_orchard","map_marsh","map_noon","map_under","orchard_","marsh_","noon_","under_","sun_boss","chart_orchard","chart_marsh","chart_noon","chart_under")): out.append(os.path.join(root,f))
    return out
P={"windows":("Windows Desktop","TheSunHasTeeth.exe","windows_release_x86_64.exe","x86_64"),"linux":("Linux","TheSunHasTeeth.x86_64","linux_release.x86_64","x86_64"),"macos":("macOS","TheSunHasTeeth.zip","macos.zip","universal")}
want=[a for a in sys.argv[1:] if a in P] or list(P)
kinds=["full","demo"]
if "--demo-only" in sys.argv: kinds=["demo"]
if "--full-only" in sys.argv: kinds=["full"]
cfg=[]; jobs=[]; n=0; drop=",".join(spoilers())
for kind in("full","demo"):
    for k,(plat,exe,tpl,arch) in P.items():
        name=f"{k}-{kind}"
        if kind=="demo": exe=exe.replace("TheSunHasTeeth","TheSunHasTeethDemo")
        out=f"builds/{name}/{exe}"
        cfg+= [f"[preset.{n}]","",f'name="{name}"',f'platform="{plat}"','runnable=false','dedicated_server=false',f'custom_features="{"demo" if kind=="demo" else ""}"','export_filter="all_resources"','include_filter="game/content/*.json,game/fonts/*.txt,assets/runtime/*.json"',f'exclude_filter="{DEV}{","+drop if kind=="demo" else ""}"',f'export_path="{out}"','encrypt_pck=false','encrypt_directory=false','script_export_mode=2',"",f"[preset.{n}.options]","",f'custom_template/release=".tools/templates/{tpl}"',f'binary_format/architecture="{arch}"']
        if k=="macos":
            cfg+=['application/bundle_identifier="game.thesunhasteeth.'+kind+'"',f'application/short_version="{VER}"',f'application/version="{VER}"','application/min_macos_version_x86_64="10.13"','application/min_macos_version_arm64="11.00"','application/app_category="Card-games"','codesign/codesign=1','notarization/notarization=0','texture_format/s3tc_bptc=true','texture_format/etc2_astc=true']
        else:
            cfg+=['binary_format/embed_pck=false','texture_format/s3tc_bptc=true','texture_format/etc2_astc=false']
            if k=="windows": cfg+=['application/modify_resources=false','codesign/enable=false']
        cfg.append(""); n+=1
        if k in want and kind in kinds: jobs.append((name,out))
open("export_presets.cfg","w").write("\n".join(cfg))
t=time.time()
# Twice on a fresh checkout: the first pass registers classes, the second imports with them.
for _ in range(1 if os.path.isdir(".godot/imported") else 2):
    subprocess.run([G,"--headless","--path",".","--import"],capture_output=True)
def go(j):
    name,out=j; d=os.path.dirname(out); shutil.rmtree(d,ignore_errors=True); os.makedirs(d)
    p=subprocess.run([G,"--headless","--path",".","--export-release",name,out],capture_output=True,text=True)
    bad=[l for l in (p.stdout+p.stderr).splitlines() if "ERROR" in l]
    if not os.path.exists(out): return name,None,bad or [(p.stdout+p.stderr)[-600:]]
    shutil.copy("docs/player/README.txt",d) if os.path.exists("docs/player/README.txt") else None
    shutil.copy("docs/player/LICENSES.txt",d) if os.path.exists("docs/player/LICENSES.txt") else None
    files={f:{"bytes":os.path.getsize(f"{d}/{f}"),"sha256":hashlib.sha256(open(f"{d}/{f}","rb").read()).hexdigest()} for f in sorted(os.listdir(d))}
    return name,files,bad
# One at a time: Godot writes the packed project settings to one shared temporary file.
res=[go(j) for j in jobs]
commit=subprocess.run(["git","rev-parse","HEAD"],capture_output=True,text=True).stdout.strip()
dirty=bool(subprocess.run(["git","status","--porcelain"],capture_output=True,text=True).stdout.strip())
json.dump({"version":VER,"commit":commit,"uncommitted_changes":dirty,"seconds":round(time.time()-t),"builds":{a:b for a,b,_ in res}},open("builds/MANIFEST.json","w"),indent=1)
fail=0
for a,b,c in res:
    print(a,"FAILED" if b is None else f"{sum(x['bytes'] for x in b.values())/1e6:.0f} MB", "" if not c else c[:4]); fail|=b is None or bool(c)
sys.exit(fail)
