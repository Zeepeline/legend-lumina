"""Gambar piksel untuk Distrik Akademi (dibuat prosedural, bergaris tepi gelap seperti aset game).

Dipakai oleh tools/academy/build_academy_assets.py. Semua fungsi mengembalikan PIL.Image RGBA.
"""

import numpy as np, math
from PIL import Image, ImageDraw
OUT=(40,30,36)
CR=[(244,232,204),(226,208,172),(192,170,134),(150,128,98)]
BL=[(120,150,214),(84,110,180),(58,76,146),(36,44,96)]
GD=[(252,222,110),(222,176,70),(166,120,42)]
WD=[(190,126,70),(150,94,52),(108,66,38)]
WT=[(150,214,240),(96,170,224),(52,116,184),(240,250,255)]
RK=[(168,164,156),(134,130,124),(100,96,94),(74,70,72)]
LF=[(104,168,72),(70,130,52),(46,96,44)]
PK=[(250,196,216),(236,120,170),(196,78,130)]
def canvas(w,h): return Image.new('RGBA',(w,h),(0,0,0,0))
def outline(im):
    a=np.array(im); al=a[...,3]>0
    p=np.pad(al,1); nb=p[:-2,1:-1]|p[2:,1:-1]|p[1:-1,:-2]|p[1:-1,2:]
    edge=nb&~al
    a[edge,:3]=OUT; a[edge,3]=255
    return Image.fromarray(a)
def inner_outline(im,mask_fn=None):
    a=np.array(im); al=a[...,3]>0
    p=np.pad(al,1); inner=al&~(p[:-2,1:-1]&p[2:,1:-1]&p[1:-1,:-2]&p[1:-1,2:])
    a[inner,:3]=OUT; return Image.fromarray(a)
def dots(d,box,cols,n,rng,size=1):
    x0,y0,x1,y1=box
    for _ in range(n):
        x=int(rng.uniform(x0,x1)); y=int(rng.uniform(y0,y1)); c=cols[int(rng.integers(0,len(cols)))]
        d.rectangle([x,y,x+size-1,y+size-1],fill=c)
def leaf_blob(d,cx,cy,rx,ry,rng,n=7):
    for _ in range(n):
        ox=cx+rng.normal(0,rx*0.4); oy=cy+rng.normal(0,ry*0.4); r=rng.uniform(0.45,0.75)
        d.ellipse([ox-rx*r,oy-ry*r,ox+rx*r,oy+ry*r],fill=LF[1])
    for _ in range(n):
        ox=cx+rng.normal(-rx*0.2,rx*0.3); oy=cy+rng.normal(-ry*0.25,ry*0.25); r=rng.uniform(0.25,0.45)
        d.ellipse([ox-rx*r,oy-ry*r,ox+rx*r,oy+ry*r],fill=LF[0])

def observatory():
    W,H=104,118; im=canvas(W,H); d=ImageDraw.Draw(im); rng=np.random.default_rng(1)
    # stairs
    for i in range(5):
        y=100+i*3; d.rectangle([36-i*2,y,68+i*2,y+2],fill=CR[1] if i%2 else CR[2]); d.line([36-i*2,y,68+i*2,y],fill=CR[0])
    # cylinder base
    d.rectangle([20,58,84,100],fill=CR[1]); d.rectangle([20,58,30,100],fill=CR[0]); d.rectangle([72,58,84,100],fill=CR[2])
    d.rectangle([20,92,84,100],fill=CR[3]); 
    for x in range(22,84,8): d.line([x,93,x,100],fill=CR[2])
    d.rectangle([20,56,84,59],fill=GD[1]); d.line([20,56,84,56],fill=GD[0])
    # door & windows
    d.rectangle([44,74,60,99],fill=WD[1]); d.ellipse([44,68,60,82],fill=WD[1]); d.line([52,70,52,99],fill=WD[2])
    d.rectangle([42,72,43,99],fill=CR[3]); d.rectangle([61,72,62,99],fill=CR[3])
    for wx in (26,72):
        d.rectangle([wx,68,wx+6,80],fill=BL[3]); d.ellipse([wx,65,wx+6,71],fill=BL[3]); d.line([wx+3,68,wx+3,80],fill=GD[1])
    # banner on base
    d.rectangle([33,64,39,78],fill=BL[1]); d.polygon([(33,78),(36,82),(39,78)],fill=BL[1]); d.rectangle([35,69,37,71],fill=GD[0])
    # dome
    d.chord([14,12,90,100],180,360,fill=BL[1])
    d.chord([14,12,90,100],200,268,fill=BL[0])
    d.chord([14,12,90,100],300,360,fill=BL[2])
    for ang in (205,230,255,285,310,335):
        r=math.radians(ang); d.line([52,56,52+38*math.cos(r),56+44*math.sin(r)],fill=BL[2])
    d.arc([14,12,90,100],180,360,fill=GD[1])
    # slit
    d.polygon([(47,14),(57,14),(57,56),(47,56)],fill=BL[3])
    for y in range(18,56,6): d.line([47,y,57,y],fill=(60,70,120))
    # telescope
    for t in range(0,44):
        x=54+t; y=40-int(t*0.62)
        d.line([x,y-3,x,y+3],fill=GD[1] if t%10 else GD[2]); d.point((x,y-3),fill=GD[0]); d.point((x,y+3),fill=GD[2])
    d.rectangle([96,8,101,18],fill=GD[0]); d.rectangle([99,8,101,18],fill=GD[1])
    d.rectangle([48,6,56,12],fill=GD[1]); d.point((52,4),fill=GD[0]); d.line([52,2,52,6],fill=GD[1])
    return outline(im)
def gazebo():
    W,H=90,92; im=canvas(W,H); d=ImageDraw.Draw(im)
    d.ellipse([4,74,86,90],fill=RK[1]); d.ellipse([4,72,86,86],fill=RK[0]); d.ellipse([12,74,78,84],fill=CR[1])
    for x in (12,28,44,60,76):
        d.rectangle([x,38,x+3,80],fill=CR[0]); d.line([x+3,38,x+3,80],fill=CR[2])
    d.rectangle([12,62,79,64],fill=CR[0]); d.line([12,65,79,65],fill=CR[2])
    for x in range(14,78,4): d.line([x,65,x,74],fill=CR[1])
    d.polygon([(45,4),(88,34),(84,42),(6,42),(2,34)],fill=BL[1])
    d.polygon([(45,4),(2,34),(6,42),(30,42)],fill=BL[0])
    d.polygon([(45,4),(88,34),(84,42),(62,42)],fill=BL[2])
    for x in (6,30,62,84): d.line([45,4,x,42],fill=BL[3])
    d.rectangle([4,40,86,44],fill=BL[3]); d.line([4,40,86,40],fill=GD[1])
    d.rectangle([43,0,47,5],fill=GD[0]); d.point((45,0),fill=GD[0])
    return outline(im)
def waterfall():
    W,H=128,104; im=canvas(W,H); d=ImageDraw.Draw(im); rng=np.random.default_rng(4)
    for cx,cy,rx,ry in [(20,70,22,24),(40,40,24,30),(64,30,26,28),(90,38,26,30),(108,68,20,26),(30,86,22,14),(98,88,24,14),(64,60,30,30)]:
        d.ellipse([cx-rx,cy-ry,cx+rx,cy+ry],fill=RK[1])
        d.ellipse([cx-rx+3,cy-ry+2,cx+rx-8,cy+ry-10],fill=RK[0])
        d.arc([cx-rx,cy-ry,cx+rx,cy+ry],20,160,fill=RK[2])
    for _ in range(10):
        x,y=int(rng.uniform(10,118)),int(rng.uniform(10,80)); d.ellipse([x,y,x+int(rng.uniform(4,10)),y+3],fill=LF[1])
    # water fall
    d.rectangle([54,16,74,96],fill=WT[1]); d.rectangle([54,16,58,96],fill=WT[0])
    for x in range(56,74,3):
        for y in range(18,92,int(rng.integers(5,9))): d.line([x,y,x,y+3],fill=WT[3])
    d.line([74,16,74,96],fill=WT[2])
    d.ellipse([46,88,82,100],fill=WT[3]); d.ellipse([50,90,78,98],fill=WT[0])
    # plants on top
    leaf_blob(d,30,14,18,10,rng); leaf_blob(d,100,16,18,10,rng)
    dots(d,(18,6,44,20),[PK[1],PK[0]],6,rng,2); dots(d,(88,8,114,22),[PK[1],(250,214,92)],6,rng,2)
    return outline(im)
def bridge():
    W,H=72,40; im=canvas(W,H); d=ImageDraw.Draw(im)
    def arc(x): return int(18-10*math.sin(math.pi*x/(W-1)))
    for x in range(W):
        y=arc(x)
        d.line([x,y,x,y+11],fill=WD[1] if (x//5)%2 else WD[0]); d.point((x,y+11),fill=WD[2]); d.point((x,y+12),fill=WD[2])
    for x in range(W):
        y=arc(x)-8; d.point((x,y),fill=WD[0]); d.point((x,y+1),fill=WD[1])
    for x in (2,18,35,52,68):
        y=arc(x); d.line([x,y-9,x,y+2],fill=WD[2]); d.line([x+1,y-9,x+1,y+2],fill=WD[1])
    return outline(im)
def pergola():
    W,H=124,92; im=canvas(W,H); d=ImageDraw.Draw(im); rng=np.random.default_rng(5)
    # table & benches under it
    d.rectangle([34,62,90,70],fill=WD[0]); d.rectangle([34,70,90,72],fill=WD[2]); d.rectangle([38,72,40,82],fill=WD[2]); d.rectangle([84,72,86,82],fill=WD[2])
    d.rectangle([30,80,94,84],fill=WD[1])
    for x in (8,40,82,112):
        d.rectangle([x,26,x+4,88],fill=WD[1]); d.line([x,26,x,88],fill=WD[0])
    d.rectangle([2,20,122,26],fill=WD[0]); d.line([2,26,122,26],fill=WD[2])
    for x in range(6,122,10): d.rectangle([x,14,x+3,30],fill=WD[1])
    for cx in range(14,122,20): leaf_blob(d,cx,16,14,9,rng,5)
    for x in (10,114): 
        for y in range(28,70,6): d.ellipse([x-3,y,x+4,y+6],fill=LF[1])
    dots(d,(4,6,120,26),[PK[1],PK[0],(250,214,92),(236,96,88)],40,rng,2)
    return outline(im)
def umbrella():
    W,H=48,52; im=canvas(W,H); d=ImageDraw.Draw(im)
    d.rectangle([4,38,10,44],fill=WD[1]); d.rectangle([38,38,44,44],fill=WD[1])
    d.ellipse([12,34,36,42],fill=WD[0]); d.ellipse([12,38,36,44],fill=WD[2]); d.ellipse([12,34,36,41],fill=WD[0]); d.rectangle([22,42,25,50],fill=WD[2])
    d.rectangle([23,10,24,38],fill=(90,90,100))
    for i in range(8):
        a0=180+i*22.5; col=BL[1] if i%2==0 else (244,240,232)
        d.pieslice([2,2,46,34],a0,a0+22.5,fill=col)
    for i in range(8):
        x=2+i*5.5; d.ellipse([x,15,x+6,21],fill=BL[1] if i%2==0 else (244,240,232))
    d.rectangle([2,0,46,17],fill=(0,0,0,0)) if False else None
    d.point((24,1),fill=GD[0])
    im2=canvas(W,H); im2.alpha_composite(im); 
    return outline(im2)
def book_statue():
    W,H=46,50; im=canvas(W,H); d=ImageDraw.Draw(im)
    d.rectangle([12,26,34,48],fill=CR[1]); d.rectangle([12,26,16,48],fill=CR[0]); d.rectangle([30,26,34,48],fill=CR[2]); d.rectangle([10,44,36,48],fill=CR[2])
    d.rectangle([9,22,37,26],fill=CR[0]); d.line([9,26,37,26],fill=CR[3])
    d.polygon([(4,18),(22,10),(23,22),(6,24)],fill=(240,232,214)); d.polygon([(42,18),(24,10),(23,22),(40,24)],fill=(222,212,190))
    for k in range(3): d.line([8,17+k*2,20,13+k*2],fill=CR[2]); d.line([38,17+k*2,26,13+k*2],fill=CR[3])
    d.polygon([(4,18),(6,24),(23,24),(40,24),(42,18),(42,21),(23,26),(4,21)],fill=WD[1])
    return outline(im)
def planter(seed=0):
    W,H=40,22; im=canvas(W,H); d=ImageDraw.Draw(im); rng=np.random.default_rng(seed)
    d.rectangle([1,10,38,21],fill=WD[1]); d.line([1,10,38,10],fill=WD[0]); d.line([1,15,38,15],fill=WD[2])
    for x in (1,38): d.line([x,10,x,21],fill=WD[2])
    leaf_blob(d,20,8,18,6,rng,6)
    dots(d,(4,2,36,10),[[PK[1],(250,214,92),(236,96,88),(176,128,214)][seed%4],PK[0]],16,rng,2)
    return outline(im)
def rose_arch():
    W,H=52,62; im=canvas(W,H); d=ImageDraw.Draw(im); rng=np.random.default_rng(7)
    for x in (4,44): d.rectangle([x,20,x+4,61],fill=WD[1])
    d.arc([4,4,48,40],180,360,fill=WD[1],width=4)
    for ang in range(180,361,12):
        r=math.radians(ang); x=26+22*math.cos(r); y=22+18*math.sin(r); d.ellipse([x-6,y-5,x+6,y+5],fill=LF[1])
    for y in range(22,58,6):
        for x in (6,46): d.ellipse([x-5,y-3,x+5,y+4],fill=LF[1] if y%12 else LF[0])
    dots(d,(0,0,52,58),[PK[1],PK[0],(236,96,88)],40,rng,2)
    a=np.array(im); 
    return outline(im)
def pole_banner(h=66,w=16,big=False):
    W,H=(w,h); im=canvas(W,H); d=ImageDraw.Draw(im); c=W//2
    d.rectangle([c-1,2,c,H-4],fill=(70,70,84)); d.rectangle([c-3,H-5,c+2,H-1],fill=RK[1])
    d.rectangle([c-1,0,c,2],fill=GD[0]); d.line([1,5,W-2,5],fill=(70,70,84))
    bw0,bw1=1,W-2; bh=int(H*0.55)
    d.rectangle([bw0,6,bw1,6+bh],fill=BL[1]); d.polygon([(bw0,6+bh),(c,6+bh+5),(bw1,6+bh)],fill=BL[1])
    d.line([bw0,6,bw0,6+bh],fill=GD[1]); d.line([bw1,6,bw1,6+bh],fill=GD[1]); d.line([bw0,6,bw1,6],fill=GD[1])
    d.rectangle([bw0+1,6,bw0+2,6+bh],fill=BL[0])
    by=6+bh//2-2; bwid=max(3,W//3)
    d.rectangle([c-bwid,by,c+bwid,by+4],fill=(244,236,214)); d.line([c,by,c,by+4],fill=GD[2]); d.line([c-bwid,by+4,c+bwid,by+4],fill=GD[1])
    return outline(im)
def crystal():
    W,H=18,28; im=canvas(W,H); d=ImageDraw.Draw(im)
    d.polygon([(9,0),(17,10),(9,27),(1,10)],fill=(176,120,232)); d.polygon([(9,0),(1,10),(9,27)],fill=(214,170,250)); d.line([9,0,9,27],fill=(130,80,190))
    d.point((6,6),fill=(255,255,255)); d.point((5,8),fill=(255,255,255))
    return outline(im)
def red_cross():
    im=canvas(16,16); d=ImageDraw.Draw(im); d.rectangle([1,1,14,14],fill=(244,240,232)); d.rectangle([6,3,9,12],fill=(214,52,52)); d.rectangle([3,6,12,9],fill=(214,52,52))
    return outline(im)
def wood_fence(w=60):
    im=canvas(w,22); d=ImageDraw.Draw(im)
    for x in range(1,w-2,10): d.rectangle([x,2,x+3,21],fill=WD[1]); d.line([x,2,x,21],fill=WD[0])
    d.rectangle([0,7,w-1,9],fill=WD[0]); d.rectangle([0,14,w-1,16],fill=WD[0]); d.line([0,10,w-1,10],fill=WD[2]); d.line([0,17,w-1,17],fill=WD[2])
    return outline(im)

def stairs(w=112, h=114):
    """straight cream-stone stairs, balustraded cheek walls, square posts top & bottom"""
    im=canvas(w,h); d=ImageDraw.Draw(im); cw=13; DK=(122,100,76); P=2
    for y in range(4,h-3):
        k=(y-4)%7
        c=[CR[0],CR[1],CR[1],CR[1],CR[1],CR[2],DK][k]
        d.line([cw,y,w-cw-1,y],fill=c)
    d.rectangle([cw,4,cw+2,h-4],fill=CR[2]); d.rectangle([w-cw-4,4,w-cw-1,h-4],fill=CR[3])   # bayangan di tepi
    for x0 in (0,w-cw):
        d.rectangle([x0,6,x0+cw-1,h-4],fill=CR[1]); d.line([x0+1,6,x0+1,h-4],fill=CR[0]); d.rectangle([x0+cw-3,6,x0+cw-1,h-4],fill=CR[2])
        d.rectangle([x0+2,6,x0+cw-3,8],fill=CR[0])
        for y in range(16,h-16,5): d.line([x0+3,y,x0+cw-4,y],fill=CR[2])
        for py in (0,h-22):
            d.rectangle([x0-1,py,x0+cw,py+21],fill=CR[1]); d.rectangle([x0-1,py,x0+cw,py+5],fill=CR[0]); d.line([x0-1,py+6,x0+cw,py+6],fill=OUT)
            d.rectangle([x0+cw-3,py+7,x0+cw,py+21],fill=CR[2]); d.line([x0-1,py+21,x0+cw,py+21],fill=DK)
    a=np.array(im)
    for x in (cw, w-cw-1):    # garis gelap antara dinding samping & anak tangga
        a[4:h-3,x,:3]=OUT
    big=canvas(w+4,h+2); big.alpha_composite(Image.fromarray(a),(2,1))
    return outline(big)
def lamp_banner(h=70,w=18):
    im=canvas(w,h+12); d=ImageDraw.Draw(im); c=w//2
    base=pole_banner(h,w); im.alpha_composite(base,(0,12))
    d=ImageDraw.Draw(im)
    d.rectangle([c-4,3,c+3,11],fill=(250,214,92)); d.rectangle([c-3,4,c+2,10],fill=(255,240,170)); d.rectangle([c-5,1,c+4,3],fill=(60,60,72)); d.rectangle([c-4,11,c+3,12],fill=(60,60,72))
    d.point((c,0),fill=(60,60,72))
    return outline(im)


# ---- tangga berpagar langkan (pilihan A pemilik, 2026-12-01) ----
DK=(122,100,76)
def steps(d,x0,x1,y0,y1):
    for y in range(y0,y1):
        k=(y-y0)%7; d.line([x0,y,x1,y],fill=[CR[0],CR[1],CR[1],CR[1],CR[1],CR[2],DK][k])
    d.rectangle([x0,y0,x0+2,y1],fill=CR[2]); d.rectangle([x1-3,y0,x1,y1],fill=CR[3])
def pillar(d,x,y,w=16,h=24,cap='pyr'):
    d.rectangle([x,y+6,x+w-1,y+h-1],fill=CR[1]); d.rectangle([x,y+6,x+2,y+h-1],fill=CR[0]); d.rectangle([x+w-4,y+6,x+w-1,y+h-1],fill=CR[2])
    d.line([x,y+h-4,x+w-1,y+h-4],fill=CR[2])
    if cap=='pyr':
        d.rectangle([x-1,y+3,x+w,y+6],fill=CR[0]); d.line([x-1,y+6,x+w,y+6],fill=OUT)
        d.polygon([(x+1,y+3),(x+w//2,y-3),(x+w-2,y+3)],fill=CR[1]); d.polygon([(x+1,y+3),(x+w//2,y-3),(x+w//2,y+3)],fill=CR[0])
    else:
        d.rectangle([x-1,y,x+w,y+6],fill=CR[0]); d.line([x-1,y+6,x+w,y+6],fill=OUT)
        d.ellipse([x+w//2-4,y-7,x+w//2+3,y],fill=CR[0]); d.point((x+w//2-2,y-5),fill=(255,250,236))
def finish(im,pad=True):
    big=canvas(im.width+4,im.height+8); big.alpha_composite(im,(2,6)); return outline(big)
W,Hh=112,114
def stairs_rail():   # pagar langkan: tiang kecil berjajar + pegangan atas (sama dengan langkan teras)
    im=canvas(W,Hh); d=ImageDraw.Draw(im); cw=11
    steps(d,cw+1,W-cw-2,4,Hh-4)
    for x0 in (0,W-cw):
        d.rectangle([x0,4,x0+cw-1,Hh-4],fill=(0,0,0,0))
        d.rectangle([x0+2,6,x0+cw-3,Hh-6],fill=CR[2])            # bayangan dalam
        for y in range(10,Hh-10,5):
            d.rectangle([x0+3,y,x0+cw-4,y+3],fill=CR[0]); d.line([x0+3,y+3,x0+cw-4,y+3],fill=CR[3])
        d.rectangle([x0,4,x0+2,Hh-4],fill=CR[0]); d.rectangle([x0+cw-3,4,x0+cw-1,Hh-4],fill=CR[1])  # pegangan atas (dua rel)
        d.line([x0+3,4,x0+3,Hh-4],fill=OUT); d.line([x0+cw-4,4,x0+cw-4,Hh-4],fill=OUT)
    for x0 in (-2,W-cw-3):
        pillar(d,x0+0,0,cw+4,22,'pyr'); pillar(d,x0,Hh-24,cw+4,24,'pyr')
    return finish(im)

# ---- teras: dinding depan, langkan, bunga di tanah ----
OUT_T=(52,42,40)
"""Procedural pixel art: retaining wall (terrace face), side edge, organic flower beds painted on ground."""
CAP_L=(248,238,212); CAP=(228,212,178); CAP_D=(190,170,134)
BR=[(226,208,172),(214,196,160),(204,186,150),(220,202,166)]; MORTAR=(168,148,116); MOSS=[(92,122,58),(70,100,48),(112,140,66)]
def wall_face(w, h=30, seed=1, gaps=()):
    rng=np.random.default_rng(seed); a=np.zeros((h,w,4),np.uint8)
    a[...,:3]=MORTAR; a[...,3]=255
    # bricks rows of 7px (6 brick + 1 mortar) below a 5px capstone
    cap=5
    y=cap; row=0
    while y<h-2:
        x=-(row%2)*8
        while x<w:
            bw=int(rng.integers(12,19)); c=BR[int(rng.integers(0,4))]
            x0,x1=max(0,x),min(w,x+bw-1); y1=min(h-2,y+6)
            a[y:y1,x0:x1,:3]=c
            if x1>x0: a[y,x0:x1,:3]=np.minimum(255,np.array(c)+14)  # brick highlight top
            if x1>x0 and y1-1>y: a[y1-1,x0:x1,:3]=np.array(c)-18
            x+=bw
        y+=7; row+=1
    a[0,:,:3]=OUT_T; a[1,:,:3]=CAP_L; a[2:4,:,:3]=CAP; a[4,:,:3]=CAP_D
    a[h-2:,:,:3]=(70,60,54)
    # moss & ivy drips (natural)
    for _ in range(w//60):
        mx=int(rng.integers(0,w)); ln=int(rng.integers(3,12))
        for k in range(ln):
            xx=min(w-1,max(0,mx+int(rng.integers(-1,2)))); yy=5+k
            if yy<h-2: a[yy,xx,:3]=MOSS[int(rng.integers(0,3))]
        for k in range(int(rng.integers(2,6))):
            xx=min(w-1,max(0,mx+int(rng.integers(-3,4)))); a[min(h-3,int(rng.integers(h-9,h-2))),xx,:3]=MOSS[int(rng.integers(0,3))]
    for g0,g1 in gaps: a[:,g0:g1,3]=0
    a[:,0,:3]=OUT_T; a[:,-1,:3]=OUT_T
    return Image.fromarray(a)
def side_cap(h, w=7):
    a=np.zeros((h,w,4),np.uint8); a[...,3]=255
    a[...,:3]=CAP; a[:,0,:3]=OUT_T; a[:,-1,:3]=OUT_T; a[:,1,:3]=CAP_L; a[:,-2,:3]=CAP_D
    for y in range(0,h,9): a[y,1:-1,:3]=CAP_D
    return Image.fromarray(a)
def shade_band(arr, x0,x1,y0,y1, k=0.72):
    arr[y0:y1,x0:x1]=(arr[y0:y1,x0:x1].astype(float)*k).astype(np.uint8)
FLOW=[[(236,120,170),(186,72,124)],[(244,236,214),(190,180,160)],[(250,214,92),(206,160,52)],[(176,128,214),(126,86,168)],[(236,96,88),(178,62,60)]]
def blob_mask(w,h,cx,cy,rx,ry,rng,n=9):
    yy,xx=np.mgrid[0:h,0:w]; m=np.zeros((h,w),bool)
    for _ in range(n):
        ox=cx+rng.normal(0,rx*0.45); oy=cy+rng.normal(0,ry*0.45); r=rng.uniform(0.35,0.7)
        m|=((xx-ox)/(rx*r))**2+((yy-oy)/(ry*r))**2<1
    return m
def flower_bed(arr, cx,cy,rx,ry, palette_idx, seed, density=0.09, forbid=None):
    rng=np.random.default_rng(seed); h,w,_=arr.shape
    m=blob_mask(w,h,cx,cy,rx,ry,rng)
    if forbid is not None: m&=~forbid
    # leafy darker bed
    arr[m]=(arr[m].astype(float)*np.array([0.66,0.80,0.58])).astype(np.uint8)
    ys,xs=np.nonzero(m)
    if len(ys)==0: return m
    n=int(len(ys)*density/1.4)
    for i in rng.choice(len(ys),size=min(len(ys),max(1,n)),replace=False):
        y,x=ys[i],xs[i]
        if y<2 or y>=h-2 or x<1 or x>=w-1: continue
        pi=palette_idx[int(rng.integers(0,len(palette_idx)))]
        if pi==1 and rng.random()<0.6: pi=0 if 0 in palette_idx else palette_idx[0]
        hi,lo=FLOW[pi]
        arr[y,x]=hi; arr[y-1,x]=hi; arr[y,x-1]=hi; arr[y,x+1]=hi; arr[y+1,x]=lo
        if rng.random()<0.5: arr[y+2,x]=(58,104,46)
    return m
def grass_variation(arr, seed, forbid):
    """soft darker / lighter grass patches so the lawn is not a flat repeat"""
    rng=np.random.default_rng(seed); h,w,_=arr.shape
    for _ in range(22):
        m=blob_mask(w,h,rng.uniform(0,w),rng.uniform(0,h),rng.uniform(30,90),rng.uniform(20,60),rng,6)&~forbid
        k=rng.choice([0.95,0.97,1.04])
        arr[m]=np.clip(arr[m].astype(float)*np.array([k,k*1.0,k*0.97]),0,255).astype(np.uint8)

def balustrade_strip(w, h=12, seed=0):
    """stone railing seen from the front: top rail + balusters, opaque only where stone"""
    a=np.zeros((h,w,4),np.uint8)
    def px(y,x,c): a[y,x,:3]=c; a[y,x,3]=255
    for x in range(w):
        px(0,x,OUT_T); px(1,x,CAP_L); px(2,x,CAP); px(3,x,CAP_D); px(4,x,OUT_T)
        px(h-1,x,OUT_T); px(h-2,x,CAP_D)
    for x0 in range(2,w-3,6):
        for y in range(5,h-2):
            px(y,x0,OUT_T); px(y,x0+1,CAP_L); px(y,x0+2,CAP); px(y,x0+3,OUT_T)
    for x0 in list(range(0,w-6,48))+[w-7]:
        for y in range(0,h):
            for dx in range(7): px(y,x0+dx,OUT_T if dx in (0,6) or y==0 else (CAP_L if dx<3 else CAP))
    return a
def terrace_front(w, face=40, rail=12, seed=3, gaps=()):
    f=np.array(wall_face(w,face,seed)); b=balustrade_strip(w,rail)
    out=np.concatenate([b,f],0)
    # vertical shading on face: darker toward bottom (height cue)
    for y in range(rail+5,rail+face):
        k=1.0-0.18*(y-rail-5)/(face-5); out[y,:,:3]=(out[y,:,:3].astype(float)*k).astype(np.uint8)
    for g0,g1 in gaps: out[:,g0:g1,3]=0
    for g0,g1 in gaps:  # pillar caps flanking stair gap
        for xx in (g0-7,g1):
            out[:rail+face,xx:xx+7,:3]=CAP; out[:rail+face,xx:xx+7,3]=255; out[:,xx,:3]=OUT_T; out[:,xx+6,:3]=OUT_T; out[0,xx:xx+7,:3]=OUT_T; out[1,xx+1:xx+6,:3]=CAP_L
    return Image.fromarray(out)
def side_rail(h, w=9):
    a=np.zeros((h,w,4),np.uint8); a[...,3]=255; a[...,:3]=CAP
    a[:,0,:3]=OUT_T; a[:,-1,:3]=OUT_T; a[:,1,:3]=CAP_L; a[:,-2,:3]=CAP_D
    for y in range(0,h,6): a[y,1:-1,:3]=CAP_D
    for y in range(0,h,48): a[y:y+7,:,:3]=CAP_L; a[y,:,:3]=OUT_T; a[min(h-1,y+6),:,:3]=OUT_T
    return Image.fromarray(a)


# ------------------------------------------------------------------ referensi kampus 3 (2026-12-01)
def emblem(kind, r=12):
    """Lencana bulat kayu berbingkai emas di dinding gedung: book/flask/swords/food/cross."""
    S = 2 * r + 2
    im = canvas(S, S); d = ImageDraw.Draw(im); c = r
    d.ellipse([1, 1, S - 2, S - 2], fill=GD[2]); d.ellipse([2, 2, S - 3, S - 3], fill=GD[1])
    d.arc([2, 2, S - 3, S - 3], 200, 340, fill=GD[0])
    inner = (244, 236, 216) if kind == "cross" else WD[2]
    d.ellipse([4, 4, S - 5, S - 5], fill=inner)
    if kind != "cross":
        d.arc([4, 4, S - 5, S - 5], 200, 330, fill=WD[1])
    if kind == "book":
        d.polygon([(c - 8, c - 4), (c, c - 2), (c, c + 6), (c - 8, c + 4)], fill=(246, 240, 224))
        d.polygon([(c + 8, c - 4), (c, c - 2), (c, c + 6), (c + 8, c + 4)], fill=(232, 222, 198))
        for k in (0, 2, 4):
            d.line([c - 6, c - 2 + k, c - 2, c - 1 + k], fill=(150, 128, 98)); d.line([c + 2, c - 1 + k, c + 6, c - 2 + k], fill=(150, 128, 98))
        d.line([c, c - 2, c, c + 6], fill=(120, 96, 70)); d.line([c - 8, c + 5, c + 8, c + 5], fill=(166, 120, 42))
    elif kind == "flask":
        d.rectangle([c - 2, c - 8, c + 2, c - 3], fill=(220, 236, 244)); d.rectangle([c - 3, c - 9, c + 3, c - 8], fill=(196, 160, 98))
        d.ellipse([c - 7, c - 4, c + 7, c + 8], fill=(220, 236, 244))
        d.chord([c - 6, c - 3, c + 6, c + 7], 0, 180, fill=(84, 196, 220)); d.line([c - 6, c + 2, c + 6, c + 2], fill=(150, 226, 240))
        d.point((c - 3, c - 1), fill=(255, 255, 255))
    elif kind == "swords":
        for s in (1, -1):
            d.line([c - 7 * s, c - 7, c + 5 * s, c + 5], fill=(226, 230, 236), width=3)
            d.line([c - 7 * s, c - 7, c + 4 * s, c + 4], fill=(150, 156, 168))
            d.line([c + 3 * s - 3, c + 6, c + 3 * s + 3, c + 2], fill=GD[0], width=2)
            d.rectangle([c + 6 * s - 1, c + 6, c + 6 * s + 1, c + 8], fill=(108, 66, 38))
    elif kind == "food":
        x = c - 4
        d.rectangle([x, c - 1, x + 1, c + 8], fill=(240, 236, 228))
        for k in (-2, 0, 2):
            d.line([x + k // 2 + (1 if k > 0 else 0), c - 8, x + k // 2 + (1 if k > 0 else 0), c - 3], fill=(240, 236, 228))
        d.rectangle([x - 2, c - 3, x + 3, c - 1], fill=(240, 236, 228))
        x = c + 4
        d.ellipse([x - 2, c - 8, x + 2, c + 1], fill=(240, 236, 228)); d.rectangle([x - 1, c, x, c + 8], fill=(240, 236, 228))
    elif kind == "cross":
        d.rectangle([c - 2, c - 7, c + 2, c + 7], fill=(214, 40, 44)); d.rectangle([c - 7, c - 2, c + 7, c + 2], fill=(214, 40, 44))
        d.line([c - 1, c - 6, c - 1, c + 6], fill=(240, 90, 90))
    return outline(im)


STONE = [(232, 224, 206), (204, 194, 176), (166, 156, 140), (120, 112, 104)]


def dragon_statue():
    """Patung naga batu bersayap di atas alas berplakat emas."""
    W, H = 92, 120
    im = canvas(W, H); d = ImageDraw.Draw(im)
    # alas bertingkat
    d.rectangle([18, 84, 74, 116], fill=STONE[1]); d.rectangle([18, 84, 74, 87], fill=STONE[0])
    d.rectangle([14, 112, 78, 119], fill=STONE[2]); d.rectangle([14, 112, 78, 113], fill=STONE[1])
    d.rectangle([22, 78, 70, 85], fill=STONE[0]); d.line([22, 85, 70, 85], fill=STONE[2])
    d.rectangle([70, 88, 74, 112], fill=STONE[2])
    d.rectangle([32, 94, 60, 104], fill=GD[2]); d.rectangle([33, 95, 59, 103], fill=GD[1]); d.line([36, 99, 56, 99], fill=GD[0])
    # sayap (belakang)
    for s in (1, -1):
        bx = 46 + 6 * s
        tip = (46 + 44 * s, 6)
        d.polygon([(bx, 52), (46 + 22 * s, 14), tip, (46 + 40 * s, 30), (46 + 34 * s, 40), (46 + 26 * s, 50), (bx, 62)], fill=STONE[1])
        for k, (fx, fy) in enumerate([(40, 30), (34, 40), (26, 50)]):
            d.line([bx, 54, 46 + fx * s, fy], fill=STONE[2])
        d.line([bx, 52, 46 + 22 * s, 14], fill=STONE[0], width=2); d.line([46 + 22 * s, 14, tip[0], tip[1]], fill=STONE[0], width=2)
    # ekor melingkar di alas
    d.arc([18, 62, 54, 84], 90, 250, fill=STONE[2], width=4)
    # badan duduk
    d.ellipse([32, 48, 62, 80], fill=STONE[1]); d.ellipse([34, 50, 56, 74], fill=STONE[0])
    d.polygon([(40, 52), (52, 52), (50, 30), (44, 28)], fill=STONE[1])          # leher
    d.line([46, 30, 46, 52], fill=STONE[0], width=2)
    d.ellipse([36, 18, 56, 34], fill=STONE[1]); d.polygon([(54, 26), (66, 30), (64, 34), (54, 32)], fill=STONE[1])  # kepala + moncong
    d.line([42, 20, 36, 10], fill=STONE[2], width=2); d.line([50, 19, 52, 9], fill=STONE[2], width=2)               # tanduk
    d.point((52, 24), fill=(40, 30, 36)); d.line([40, 24, 48, 22], fill=STONE[0])
    # kaki depan
    for x in (38, 52):
        d.rectangle([x, 68, x + 6, 80], fill=STONE[1]); d.line([x, 80, x + 6, 80], fill=STONE[2])
    for y in range(56, 78, 5):
        d.line([36, y, 58, y], fill=STONE[1])
    return outline(im)


def pavilion(w=60, h=74):
    """Paviliun kayu segi empat beratap biru dengan ujung emas."""
    im = canvas(w, h); d = ImageDraw.Draw(im)
    top = 30
    d.rectangle([2, h - 8, w - 3, h - 1], fill=RK[1]); d.rectangle([2, h - 8, w - 3, h - 6], fill=RK[0])
    for x in (5, w // 2 - 2, w - 10):
        d.rectangle([x, top, x + 4, h - 8], fill=WD[0]); d.line([x + 4, top, x + 4, h - 8], fill=WD[2])
    d.rectangle([5, h - 24, w - 6, h - 22], fill=WD[1])
    for x in range(8, w - 6, 4):
        d.line([x, h - 22, x, h - 9], fill=WD[1])
    d.rectangle([8, top + 4, w - 9, h - 26], fill=(70, 48, 40))          # bayangan dalam
    d.rectangle([12, h - 30, w - 13, h - 25], fill=WD[2]); d.rectangle([14, h - 33, 22, h - 30], fill=(214, 200, 170))
    d.polygon([(w // 2, 2), (w - 1, top), (0, top)], fill=BL[1])
    d.polygon([(w // 2, 2), (0, top), (w // 2 - 6, top)], fill=BL[0])
    d.polygon([(w // 2, 2), (w - 1, top), (w // 2 + 8, top)], fill=BL[2])
    for x in (8, 20, w - 21, w - 9):
        d.line([w // 2, 4, x, top], fill=GD[1])
    d.rectangle([0, top, w - 1, top + 4], fill=BL[3]); d.line([0, top, w - 1, top], fill=GD[1])
    d.rectangle([w // 2 - 2, 0, w // 2 + 1, 4], fill=GD[0])
    return outline(im)


def veg_garden(w=88, h=100, seed=4):
    """Kebun sayur: pagar putih, dua bedeng tanah berisi sayur, tepi bunga."""
    rng = np.random.default_rng(seed)
    im = canvas(w, h); d = ImageDraw.Draw(im)
    d.rectangle([0, 6, w - 1, h - 1], fill=LF[0])
    for (y0, y1) in [(16, 50), (58, 92)]:
        d.rectangle([8, y0, w - 9, y1], fill=(130, 86, 52)); d.rectangle([8, y0, w - 9, y0 + 1], fill=(160, 110, 66))
        d.rectangle([7, y0 - 1, w - 8, y1 + 1], outline=(96, 62, 40))
        for yy in range(y0 + 6, y1 - 2, 10):
            for xx in range(14, w - 12, 9):
                col = [(96, 170, 70), (124, 190, 80), (230, 140, 50)][int(rng.integers(0, 3))]
                d.ellipse([xx - 3, yy - 3, xx + 3, yy + 2], fill=LF[1]); d.ellipse([xx - 2, yy - 3, xx + 2, yy + 1], fill=col)
    for x in range(1, w - 1, 6):
        d.rectangle([x, 0, x + 2, 8], fill=(244, 240, 230)); d.point((x + 1, 0), fill=(200, 196, 186))
    d.rectangle([0, 3, w - 1, 4], fill=(230, 226, 214))
    for k in range(18):
        x = int(rng.integers(1, w - 2)); y = int(rng.choice([int(rng.integers(10, 15)), int(rng.integers(52, 57)), int(rng.integers(94, 99))]))
        d.point((x, y), fill=[PK[1], (250, 214, 92), (244, 236, 214)][k % 3])
    return outline(im)


def cafe_set():
    """Meja bundar + 4 kursi + payung krem (kantin luar)."""
    W, H = 52, 58
    im = canvas(W, H); d = ImageDraw.Draw(im)
    for x, y in [(6, 44), (40, 44), (14, 50), (32, 50)]:
        d.rectangle([x, y - 8, x + 6, y], fill=WD[1]); d.rectangle([x, y - 8, x + 6, y - 6], fill=WD[0])
    d.ellipse([10, 36, 42, 48], fill=WD[0]); d.ellipse([10, 38, 42, 48], fill=WD[1]); d.ellipse([12, 36, 40, 45], fill=WD[0])
    d.rectangle([25, 14, 27, 40], fill=(120, 110, 100))
    d.pieslice([2, 2, 50, 30], 180, 360, fill=(240, 234, 222)); d.rectangle([2, 15, 50, 18], fill=(226, 216, 200))
    for x in (8, 18, 34, 44):
        d.line([26, 3, x, 17], fill=(206, 196, 180))
    return outline(im)
