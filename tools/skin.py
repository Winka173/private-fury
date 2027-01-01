# Packs the painted pieces of the interface (tools/skin/*.png) into game/art/skin.png and writes game/fury/skin_data.gd.
# A new piece: put its cut-out in tools/skin/, add a row below, run  python tools/skin.py , then import the project once.
import os,numpy as np
from PIL import Image,ImageDraw
HERE=os.path.dirname(os.path.abspath(__file__))
def src(n):return Image.open(f"{HERE}/skin/{n}.png").convert("RGBA")
def size(im,w,h):
    # Premultiplied, so that no dark or pink rim creeps in.
    a=np.asarray(im).astype(float);a[...,:3]*=a[...,3:]/255
    ch=[Image.fromarray(a[...,i].astype("float32")).resize((w,h),Image.LANCZOS) for i in range(4)]
    o=np.dstack([np.asarray(c) for c in ch]);al=np.clip(o[...,3:],0,255)
    return Image.fromarray(np.dstack([np.clip(o[...,:3]*255/np.maximum(al,1),0,255),al]).round().astype("uint8"),"RGBA")
def long(im,h,cap,mid,end=None):
    "two ends and a shortened middle; end: how much of the cap is kept from the tip (drops the strap)"
    k=h/im.height;c=round(cap*im.height);e=c if end is None else round(end*im.height)
    L=im.crop((0,0,e,im.height));R=im.crop((im.width-e,0,im.width,im.height));M=im.crop((c,0,im.width-c,im.height))
    w=round(e*k);o=Image.new("RGBA",(w*2+mid,h))
    o.paste(size(L,w,h),(0,0));o.paste(size(M,mid,h),(w,0));o.paste(size(R,w,h),(w+mid,0))
    return o,[w,w]
def tint(im,f):
    a=np.asarray(im).astype(float);a[...,:3]=np.clip(f(a[...,:3]),0,255);return Image.fromarray(a.astype("uint8"),"RGBA")
P={}
def strapped(n):
    # The straps sit closer to the tips than they were painted.
    im=src(n);h=im.height;a,b=round(.34*h),round(.47*h);o=Image.new("RGBA",(im.width-2*(b-a),h));w=im.width
    o.paste(im.crop((0,0,a,h)),(0,0));o.paste(im.crop((b,0,w-b,h)),(a,0));o.paste(im.crop((w-a,0,w,h)),(o.width-a,0));return o
for n in ["gold","green","tar"]:
    P[n]=long(strapped(n),150,.74,110)
    P[n+"_s"]=long(src(n),150,.86,90,.36)
P["scroll"]=long(src("scroll"),150,.50,190)
P["chart"]=long(src("chart"),150,.34,170)
P["ribbon"]=long(src("ribbon"),104,.52,120)
g,c=long(src("gauge"),104,.70,90);P["gauge"]=(g,[c[0]-6,c[1]-6,19,19])
hole=src("port");px=np.asarray(hole).copy();px[105:-105,105:-105,3]=0
P["port"]=(size(Image.fromarray(px,"RGBA"),236,236),[66])
def tone(a):
    l=a.mean(-1,keepdims=True);return (a*.62+l*.38)*np.array([.98,.97,.95])
hatch=tint(size(src("hatch"),236,236),tone)
def soft(im):
    # The border of a plain hatch stays in the shade: a board, not a box.
    a=np.asarray(im).astype(float);k=np.full(a.shape[:2],.62);k[11:-11,11:-11]=1.;a[...,:3]*=k[...,None];return Image.fromarray(a.astype("uint8"),"RGBA")
P["hatch"]=(soft(hatch),[20])
def lit(a):
    l=a.mean(-1,keepdims=True)/255
    return 255*(np.array([.26,.12,.02])+np.array([1.15,.80,.36])*l)
P["hatch_lit"]=(tint(hatch,lit),[20])
P["hole"]=(size(src("hole"),190,190),[.36])
P["muzzle"]=(size(src("muzzle"),300,306),[.272])
P["seal"]=(size(tint(src("seal"),lambda a:np.clip((a-120)*1.45+66,0,255)),120,122),[])
P["wheel"]=(size(src("wheel"),170,170),[])
P["knob"]=(size(src("knob"),84,86),[])
P["ball"]=(size(src("ball"),60,61),[])
n=src("port").crop((26,26,92,92));m=Image.new("L",(264,264));ImageDraw.Draw(m).ellipse((6,6,258,258),fill=255);n.putalpha(m.resize((66,66),Image.LANCZOS))
P["nail"]=(size(n,44,44),[])
s=src("sign");o=Image.new("RGBA",(205,205));o.paste(s.crop((0,0,110,205)),(0,0));o.paste(s.crop((s.width-95,0,s.width,205)),(110,0))
P["sign"]=(size(tint(o,lambda a:a*np.array([.78,.66,.60])),180,180),[])
r=src("rope")
# One twist of the rope, found by comparing it with itself.
a=np.asarray(r.convert("RGB")).astype(float);x0=300
best=min(range(24,70),key=lambda d:np.abs(a[:,x0:x0+500]-a[:,x0+d:x0+500+d]).mean())
print("twist",best);P["rope"]=(size(r.crop((x0,0,x0+best*3,r.height)),best*3*40//r.height,40),[])
r=src("rail");P["rail"]=(size(r.crop((60,1,r.width-60,r.height-1)),620,58),[])
W=H=1024;sheet=Image.new("RGBA",(W,H));rows=[];free=[(0,0,W,H)];low=0
# Largest first, each into the free corner that lies highest.
for n,(im,cap) in sorted(P.items(),key=lambda q:-q[1][0].height*1000-q[1][0].width):
    w,h=im.width+6,im.height+6
    spots=[(f[1]+h,f[0],f) for f in free if f[2]>=w and f[3]>=h]
    assert spots,("no room for "+n,free[:5])
    _,_,f=min(spots);x,y=f[0],f[1];low=max(low,y+h)
    sheet.paste(im,(x+3,y+3));rows.append('\t"%s":[Rect2(%d,%d,%d,%d)%s],'%(n,x+3,y+3,im.width,im.height,"".join(",%s"%c for c in cap)))
    cut=[]
    for (a,b,c,d) in free:
        if x>=a+c or x+w<=a or y>=b+d or y+h<=b:cut.append((a,b,c,d));continue
        if x>a:cut.append((a,b,x-a,d))
        if x+w<a+c:cut.append((x+w,b,a+c-x-w,d))
        if y>b:cut.append((a,b,c,y-b))
        if y+h<b+d:cut.append((a,y+h,c,b+d-y-h))
    free=[q for q in set(cut) if not any(q!=o and o[0]<=q[0] and o[1]<=q[1] and o[0]+o[2]>=q[0]+q[2] and o[1]+o[3]>=q[1]+q[3] for o in cut)]
print("used",low,"of",H)
sheet.save(HERE+"/../game/art/skin.png",optimize=True)
open(HERE+"/../game/fury/skin_data.gd","w",newline="\n").write("extends RefCounted\n# Written by tools/skin.py: where a piece lies on art/skin.png, then its ends (left, right) or its corner.\nconst PART={\n"+"\n".join(sorted(rows))+"\n}\n")
