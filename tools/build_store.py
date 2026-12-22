#!/usr/bin/env python3
"""Compose the storefront images from layers.  .venv/bin/python tools/build_store.py
Layers: title painting, cut-paper logo. Every size is recomposed, never stretched. Title and art only: no taglines, ratings or badges."""
from PIL import Image, ImageDraw, ImageFilter
import os
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
src=Image.open("assets/source/gen/scenes/title.png").convert("RGB"); W,H=src.size
logo=Image.open("assets/source/gen/ui/logo.png").convert("RGBA"); logo=logo.crop(logo.getbbox())
INK=(6,20,23)
def crop(cx,cy,w,ratio):
    "Crop by centre and width, all as fractions of the painting."
    pw=W*w; ph=pw/ratio; x=min(max(0,W*cx-pw/2),W-pw); y=min(max(0,H*cy-ph/2),H-ph); return src.crop((int(x),int(y),int(x+pw),int(y+ph)))
def put(im,w,x,y,edge=0.012):
    "Logo at width w (fraction) with a dark cut-paper edge, centred on x,y."
    lw=int(im.width*w); l=logo.resize((lw,int(lw*logo.height/logo.width)),Image.LANCZOS); e=max(2,int(im.width*edge)); pad=e*3
    a=Image.new("L",(l.width+pad*2,l.height+pad*2)); a.paste(l.getchannel("A"),(pad,pad)); fat=a.filter(ImageFilter.GaussianBlur(e*0.7)).point(lambda v:min(255,v*7))
    px,py=int(im.width*x-a.width/2),int(im.height*y-a.height/2); im.paste(INK,(px,py),fat); im.paste(l,(px+pad,py+pad),l)
def shade(im,top,bottom,power=1.0):
    g=Image.new("L",(1,im.height)); 
    for y in range(im.height):
        t=(y/im.height-top)/(bottom-top); g.putpixel((0,y),int(255*max(0,min(1,t))**power))
    im.paste(INK,(0,0),g.resize(im.size))
def save(im,n): im.save(f"store/art/{n}.png"); print(n,im.size)
def flat(name,size,c,l): 
    im=crop(*c,size[0]/size[1]).resize(size,Image.LANCZOS); put(im,*l); save(im,name); return im
flat("header_920x430",(920,430),(0.5,0.42,0.98),(0.40,0.235,0.42))
sm=flat("small_462x174",(462,174),(0.55,0.33,0.86),(0.45,0.262,0.50,0.014))
flat("main_1232x706",(1232,706),(0.5,0.5,0.99),(0.43,0.245,0.36))
key=Image.open("assets/source/gen/scenes/key_vertical.png").convert("RGB")
def tall(name,size,lw,ly):
    "The upright painting keeps its lower third dark for the title."
    r=size[0]/size[1]; w=min(key.width,key.height*r); h=w/r; x=(key.width-w)/2; y=(key.height-h)*0.35
    im=key.crop((int(x),int(y),int(x+w),int(y+h))).resize(size,Image.LANCZOS); shade(im,0.62,0.95,0.9); put(im,lw,0.5,ly); save(im,name)
tall("vertical_748x896",(748,896),0.60,0.845)
tall("library_capsule_600x900",(600,900),0.84,0.80)
flat("library_header_920x430",(920,430),(0.5,0.42,0.98),(0.40,0.235,0.42))
save(crop(0.55,0.42,1.0,3840/1240).resize((3840,1240),Image.LANCZOS),"library_hero_3840x1240")
l=Image.new("RGBA",(1280,720)); q=logo.copy(); q.thumbnail((1200,680),Image.LANCZOS); l.paste(q,((1280-q.width)//2,(720-q.height)//2)); save(l,"library_logo_1280x720")
save(sm.resize((120,45),Image.LANCZOS),"check_120x45")
