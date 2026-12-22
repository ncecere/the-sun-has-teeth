"""Contact sheet: contact.py out.png cols cell files..."""
import sys
from PIL import Image
out,cols,cell,*fs=sys.argv[1:]; cols=int(cols);cell=int(cell)
rows=-(-len(fs)//cols); S=Image.new('RGB',(cols*cell,rows*cell),(60,70,80))
for i,f in enumerate(fs):
    im=Image.open(f).convert('RGBA'); im.thumbnail((cell-6,cell-6))
    S.paste(im,((i%cols)*cell+3,(i//cols)*cell+3),im)
S.save(out)
