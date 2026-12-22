#!/usr/bin/env python3
"""Write docs/PROVENANCE.csv: one row for every file that ships, and where it came from."""
import csv, os, re, subprocess, datetime
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
kit=set(os.path.splitext(f)[0] for _,_,fs in os.walk("assets/source/kit/art") for f in fs)
prompts={}
for root,_,fs in os.walk("assets/source/gen"):
    if "PROMPTS.md" in fs:
        for l in open(root+"/PROMPTS.md"):
            m=re.match(r"- ([\w./-]+\.png)",l)
            if m: prompts[os.path.splitext(os.path.basename(m[1]))[0]]=root+"/PROMPTS.md"
rows=[]
def add(f,kind,maker,inputs,mod,lic): rows.append([f,kind,maker,datetime.date.fromtimestamp(os.path.getmtime(f)).isoformat(),inputs,mod,lic,"viewed in game; owner's rights review open","ships"])
AI="AI-assisted image, OpenAI image model through Codex (GPT-6.3 Astra)"
for root,_,fs in os.walk("assets/runtime"):
    for f in sorted(fs):
        if f.endswith(".import"): continue
        p=f"{root}/{f}"
        if "/audio" in root: add(p,"sound","synthesised by tools/build_audio.py","none: no samples, no models","none","owner's work")
        else: add(p,"picture",AI+" or kit original, see inputs",f"prompts in assets/source/gen/{os.path.basename(root) if os.path.isdir('assets/source/gen/'+os.path.basename(root)) else 'enemies and poses'}/PROMPTS.md, or assets/source/kit/art","cut out, trimmed, scaled and packed by tools/build_art.py","generator's terms; owner to confirm")
for f in sorted(os.listdir("game/fonts")):
    if f.endswith(".ttf"): add("game/fonts/"+f,"font","Omnibus-Type (Grenze)" if "Grenze" in f else "Juan Pablo del Peral, Huerta Tipografica (Alegreya Sans)","Google Fonts","none","SIL Open Font Licence 1.1")
for d in ("game/app","game/core","game/ui","game/ui/screens","game/shaders","game/content"):
    for f in sorted(os.listdir(d)):
        if f.endswith((".gd",".json",".tscn",".gdshader")): add(f"{d}/{f}","words and rules" if "content" in d else "code","AI-assisted, Claude Opus 5.6 through Claude Code","the owner's brief","none","owner's work; owner to confirm")
csv.writer(open("docs/PROVENANCE.csv","w",newline="")).writerows([["file","kind","creator or tool","date","inputs","modifications","licence","review","distribution"]]+rows)
print(len(rows),"files")
