"""Ubah warna atap (merah -> biru/ungu) & perbesar Scale2x untuk bangunan akademi."""
import colorsys
import numpy as np
from PIL import Image

def scale2x(im):
    a=np.array(im); h,w,_=a.shape
    p=np.pad(a,((1,1),(1,1),(0,0)),mode='edge')
    B=p[0:h,1:w+1];D=p[1:h+1,0:w];E=a;F=p[1:h+1,2:w+2];Hh=p[2:h+2,1:w+1]
    eq=lambda x,y:np.all(x==y,axis=2)
    c=(~eq(B,Hh))&(~eq(D,F))
    o=np.zeros((h*2,w*2,4),np.uint8)
    o[0::2,0::2]=np.where((c&eq(D,B))[...,None],D,E)
    o[0::2,1::2]=np.where((c&eq(B,F))[...,None],F,E)
    o[1::2,0::2]=np.where((c&eq(D,Hh))[...,None],D,E)
    o[1::2,1::2]=np.where((c&eq(Hh,F))[...,None],F,E)
    return Image.fromarray(o)
ROOFMAP={(215,104,72):(104,134,200),(160,80,54):(70,96,166),(155,58,52):(58,80,148),(151,58,55):(58,80,148),
 (135,54,55):(48,64,124),(120,55,56):(44,56,110),(102,55,54):(38,46,92),(87,54,54):(34,40,80)}
def recolor(im):
    from scipy import ndimage
    a=np.array(im).copy(); rgb=a[...,:3].astype(int)
    keys=np.zeros(a.shape[:2],bool)
    for k in ROOFMAP: keys|=np.all(rgb==k,axis=2)
    # generic fallback for other sprites: saturated red-orange roof tones
    f=rgb.astype(float)/255; mx=f.max(2); mn=f.min(2); sat=np.where(mx>0,(mx-mn)/np.maximum(mx,1e-6),0)
    r,g,b=f[...,0],f[...,1],f[...,2]
    hue=np.degrees(np.arctan2(np.sqrt(3)*(g-b),2*r-g-b))%360
    keys|=(((hue<=14)|(hue>=335))&(sat>0.35)&(mx>0.2)&(a[...,3]>0))
    # warna yang jauh lebih sering di bagian atas (atap) daripada bawah (dinding/kayu)
    al=a[...,3]>0; rows=np.nonzero(al.any(1))[0]; t0,t1=rows.min(),rows.max(); mid=t0+int(0.45*(t1-t0))
    code=rgb[...,0]*65536+rgb[...,1]*256+rgb[...,2]
    up=np.bincount(code[t0:mid][al[t0:mid]].ravel(),minlength=1) if al[t0:mid].any() else np.zeros(1)
    dn=np.bincount(code[mid:][al[mid:]].ravel(),minlength=len(up))
    up=np.pad(up,(0,max(0,len(dn)-len(up)))); 
    warm=(mx>0.28)&(sat>0.3)&(((hue<=32)|(hue>=335)))
    ratio_ok=(up[code]>=6)&(up[code]>2.2*dn[code]+2)
    keys|=warm&ratio_ok&al
    lab,n=ndimage.label(keys,structure=np.ones((3,3)))
    sizes=ndimage.sum(keys,lab,range(1,n+1))
    cy=ndimage.center_of_mass(keys,lab,range(1,n+1))
    oy=np.nonzero(a[...,3].any(1))[0]; top,bot=oy.min(),oy.max()
    big=np.isin(lab,[i+1 for i,v in enumerate(sizes) if v>=120 and cy[i][0] < top+0.62*(bot-top)])
    for _ in range(3):
        cnt=ndimage.convolve(big.astype(int),np.ones((3,3),int),mode='constant')-big
        big=big|((cnt>=5)&(a[...,3]>0)&(mx>0.25))
    out=a.copy()
    ys,xs=np.nonzero(big)
    for y,x in zip(ys,xs):
        c=tuple(int(v) for v in rgb[y,x])
        if c in ROOFMAP: out[y,x,:3]=ROOFMAP[c]
        else:
            L=(0.3*c[0]+0.59*c[1]+0.11*c[2])/255
            out[y,x,:3]=(int(40+90*L),int(50+110*L),int(95+140*L))
    return Image.fromarray(out)
def geo_roof(im,thick,eave,apex_x=None):
    from scipy import ndimage
    a=np.array(im).copy(); al=a[...,3]>0; h,w=al.shape
    ytop=np.array([np.argmax(al[:,x]) if al[:,x].any() else h for x in range(w)])
    xs_=np.nonzero(ytop<h)[0]; apex=xs_[np.argmin(ytop[xs_])] if apex_x is None else apex_x
    ys=ytop.copy()
    for side in (xs_[xs_<=apex], xs_[xs_>=apex]):
        pts=side.copy()
        for _ in range(4):
            if len(pts)<4: break
            k,b=np.polyfit(pts,ytop[pts],1); res=ytop[pts]-(k*pts+b); pts=pts[res>-3]
        if len(pts)>=4:
            k,b=np.polyfit(pts,ytop[pts],1)
            for x in side:
                if ytop[x] < k*x+b-3: ys[x]=int(round(k*x+b))   # cerobong: pakai garis atap
    # apex sendiri pakai ytop asli (sudah)
    rgb=a[...,:3].astype(float); L=(0.3*rgb[...,0]+0.59*rgb[...,1]+0.11*rgb[...,2])/255
    f=rgb/255; mx=f.max(2); mn=f.min(2); sat=(mx-mn)/np.maximum(mx,1e-6)
    lo=np.array([30,36,74.]); hi=np.array([128,158,218.])
    for x in range(w):
        for y in range(ys[x], min(ys[x]+thick, eave)):
            if al[y,x] and sat[y,x]>0.25 and mx[y,x]>0.3:
                t=np.clip((L[y,x]-0.25)/0.6,0,1); a[y,x,:3]=lo+(hi-lo)*t
    return Image.fromarray(a)
def purpleize(im):
    a=np.array(im).astype(int); r,g,b=a[...,0],a[...,1],a[...,2]
    f=a[...,:3]/255.0; mx=f.max(2); mn=f.min(2); sat=np.where(mx>0,(mx-mn)/np.maximum(mx,1e-6),0)
    hue=np.degrees(np.arctan2(np.sqrt(3)*(f[...,1]-f[...,2]),2*f[...,0]-f[...,1]-f[...,2]))%360
    m=(hue>185)&(hue<260)&(sat>0.2)&(a[...,3]>0)
    a[...,0]=np.where(m,np.clip(b*0.85+20,0,255),r); a[...,1]=np.where(m,np.clip(g*0.62,0,255),g)
    return Image.fromarray(a.astype(np.uint8))


# ------------------------------------------------------------------ krem & emas (referensi kampus 2026-12-01)
# kayu oranye/cokelat -> emas pasir, dinding peach -> krem batu; atap biru/ungu dan kaca tidak tersentuh
_GOLD = np.array([(72, 48, 34), (136, 94, 50), (196, 152, 80), (226, 188, 110), (246, 222, 158)], float)


def creamify(im: Image.Image, min_hue: float = 22) -> Image.Image:
    a = np.array(im).copy()
    rgb = a[..., :3].astype(float) / 255
    mx, mn = rgb.max(2), rgb.min(2)
    sat = np.where(mx > 0, (mx - mn) / np.maximum(mx, 1e-6), 0)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    hue = np.degrees(np.arctan2(np.sqrt(3) * (g - b), 2 * r - g - b)) % 360
    L = 0.3 * r + 0.59 * g + 0.11 * b
    vis = a[..., 3] > 0
    warm = vis & (hue >= 8) & (hue <= 48)
    wood = warm & (hue >= min_hue) & (sat > 0.42) & (L > 0.16)   # pintu kayu merah-cokelat (hue < min_hue) tetap
    from scipy import ndimage
    spot = warm & (hue < min_hue) & (sat > 0.42)
    for _ in range(2):   # bintik kayu gelap di tengah rangka ikut jadi emas
        n = ndimage.convolve(wood.astype(int), np.ones((3, 3), int), mode="constant")
        wood = wood | (spot & (n >= 4))
    t = np.clip((L - 0.16) / 0.62, 0, 1) * (len(_GOLD) - 1)
    i0 = np.floor(t).astype(int).clip(0, len(_GOLD) - 2)
    f = (t - i0)[..., None]
    gold = _GOLD[i0] * (1 - f) + _GOLD[i0 + 1] * f
    out = a[..., :3].astype(float)
    out[wood] = gold[wood]
    wall = warm & ~wood & (L > 0.62)
    cream = np.array([238, 226, 200.]) * (0.80 + 0.22 * L[..., None])
    out[wall] = cream[wall]
    a[..., :3] = np.clip(out, 0, 255).astype(np.uint8)
    return Image.fromarray(a)


def slate_to_blue(im: Image.Image, top_frac: float = 0.62) -> Image.Image:
    """Atap batu tulis abu kebiruan (mis. noble_manor) -> biru akademi."""
    a = np.array(im).copy()
    rgb = a[..., :3].astype(float)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    al = a[..., 3] > 0
    rows = np.nonzero(al.any(1))[0]
    cut = rows.min() + int(top_frac * (rows.max() - rows.min()))
    m = al & (b > r + 6) & (b > g) & (np.arange(a.shape[0])[:, None] < cut)
    L = (0.3 * r + 0.59 * g + 0.11 * b) / 255
    lo = np.array([30, 36, 74.]); hi = np.array([128, 158, 218.])
    t = np.clip((L - 0.12) / 0.5, 0, 1)[..., None]
    a[..., :3][m] = (lo + (hi - lo) * t)[m].astype(np.uint8)
    return Image.fromarray(a)


def red_to_blue(im: Image.Image, top_frac: float = 0.6) -> Image.Image:
    """Sisa lis atap merah (yang lolos geo_roof) -> biru tua."""
    a = np.array(im).copy()
    f = a[..., :3].astype(float) / 255
    mx, mn = f.max(2), f.min(2)
    sat = np.where(mx > 0, (mx - mn) / np.maximum(mx, 1e-6), 0)
    r, g, b = f[..., 0], f[..., 1], f[..., 2]
    hue = np.degrees(np.arctan2(np.sqrt(3) * (g - b), 2 * r - g - b)) % 360
    al = a[..., 3] > 0
    rows = np.nonzero(al.any(1))[0]
    cut = rows.min() + int(top_frac * (rows.max() - rows.min()))
    m = al & ((hue <= 14) | (hue >= 340)) & (sat > 0.35) & (mx > 0.25) & (np.arange(a.shape[0])[:, None] < cut)
    L = (0.3 * r + 0.59 * g + 0.11 * b)
    lo = np.array([30, 36, 74.]); hi = np.array([128, 158, 218.])
    t = np.clip((L - 0.12) / 0.5, 0, 1)[..., None]
    a[..., :3][m] = (lo + (hi - lo) * t)[m].astype(np.uint8)
    return Image.fromarray(a)
