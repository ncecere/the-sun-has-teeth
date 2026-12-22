"""Turns `var x := value` into `var x = value` at lines where the parser could not infer a type. Loops until lint is quiet."""
import subprocess,re,pathlib
R=pathlib.Path(__file__).resolve().parents[1]
for _ in range(60):
    o=subprocess.run([R/'tools/lint.sh'],capture_output=True,text=True).stdout
    hits=re.findall(r'Cannot infer the type of "(\w+)".*\n\s+at: GDScript::reload \(res://([^:]+):(\d+)\)',o)
    if not hits: break
    for name,f,l in set(hits):
        p=R/f; L=p.read_text().split('\n'); i=int(l)-1
        n=re.sub(r'(var|const) %s :='%name,r'\1 %s ='%name,L[i]); assert n!=L[i],(f,l,L[i]); L[i]=n; p.write_text('\n'.join(L))
print(o)
