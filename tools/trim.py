"""Flags, prow ornaments and where they sit on every ship. All of it is drawn here, by code.
python tools/trim.py (models: leave the places alone), then bake.gd -- prow_  and  -- flagstaff.  Writes game/art/flags.png, game/art/prow_1..6, game/fury/trim_data.gd
Ornaments grow from (0,0,0) toward +x. Alpha names the stuff for bronze.gdshader, as in guns.py."""
import sys,struct,pathlib,numpy as np
from math import sin,cos,pi,tau
from PIL import Image,ImageDraw
import geometry as geo
from geometry import *
ROOT=pathlib.Path(__file__).resolve().parents[1];ART=ROOT/'game/art'
STUFF=[0];real=geo.face
def tagged(c,*verts,wind=0):
    for i in range(2,len(verts)):
        t=[np.array(q,float) for q in(verts[0],verts[i-1],verts[i])]
        if np.linalg.norm(np.cross(t[1]-t[0],t[2]-t[0]))>2e-5:real(c,*t,wind=STUFF[0]*32)
geo.face=tagged
WOOD,IRON,BRASS,ENAMEL,GLOW,BONE,ICE,SOFT=range(8)
def stuff(k):STUFF[0]=k
R.seed(4)
ONE=int(sys.argv[2]) if sys.argv[1:2]==['place'] else -1     # a helper process that measures a single ship
if ONE>=0:
    geo.save=save=lambda *_:(geo.points.clear(),geo.colors.clear())

# ---- flags: eight pictures of 256x160 on one small sheet, four a row. The hoist is on the left.
W,H,K=256,160,4
sheet=Image.new('RGBA',(W*4,H*2),(0,0,0,0))
def star(x,y,r,n=5,inner=.40,turn=-pi/2):return [(x+(r if j%2==0 else r*inner)*cos(turn+j*pi/n),y+(r if j%2==0 else r*inner)*sin(turn+j*pi/n)) for j in range(2*n)]
class Cloth:
    def __init__(s,i,ground,cut='square'):
        s.i=i;s.im=Image.new('RGBA',(W*K,H*K),(0,0,0,0));s.d=ImageDraw.Draw(s.im);s.cut=cut;s.poly([(0,0),(W,0),(W,H),(0,H)],ground)
    def poly(s,p,c):s.d.polygon([(x*K,y*K) for x,y in p],fill='#'+c)
    def dot(s,x,y,r,c,ry=None):ry=ry or r;s.d.ellipse([(x-r)*K,(y-ry)*K,(x+r)*K,(y+ry)*K],fill='#'+c)
    def line(s,p,w,c):
        s.d.line([(x*K,y*K) for x,y in p],fill='#'+c,width=int(w*K),joint='curve')
        for x,y in(p[0],p[-1]):s.dot(x,y,w/2,c)
    def done(s):
        m=Image.new('L',s.im.size,0);d=ImageDraw.Draw(m)
        shape={'square':[(0,0),(W,0),(W,H),(0,H)],'tails':[(0,0),(W,6),(W-62,H/2),(W,H-6),(0,H)],'point':[(0,0),(W-44,14),(W,H/2),(W-44,H-14),(0,H)]}[s.cut]
        d.polygon([(x*K,y*K) for x,y in shape],fill=255);s.im.putalpha(m)
        k=s.i-1;sheet.paste(s.im.resize((W,H),Image.LANCZOS),((k%4)*W,(k//4)*H))
f=Cloth(1,'d8342c','tails');f.poly([(0,0),(26,0),(26,H),(0,H)],'8f1a1c');f.poly([(26,0),(36,0),(36,H),(26,H)],'ffd05a');f.done()
f=Cloth(2,'fff3dc')
for j in range(3):f.poly([(0,32+j*64-32),(W,32+j*64-32),(W,32+j*64),(0,32+j*64)],'2c62b8')
f.poly([(0,0),(84,H/2),(0,H)],'e2452f');f.done()
f=Cloth(3,'1f8f88')
f.poly([(0,0),(W,0),(W,14),(0,14)],'fff0cc');f.poly([(0,H-14),(W,H-14),(W,H),(0,H)],'fff0cc')
f.line([(128,44),(128,124)],13,'fff0cc');f.line([(102,62),(154,62)],11,'fff0cc');f.dot(128,37,13,'fff0cc');f.dot(128,37,6,'1f8f88')
f.line([(128+46*cos(a),84+42*sin(a)) for a in np.linspace(.12,pi-.12,15)],13,'fff0cc')
for q in(-1,1):f.poly([(128+q*62,92),(128+q*32,84),(128+q*50,66)],'fff0cc')
f.done()
f=Cloth(4,'2b2f78','point')
f.poly(star(112,82,60),'ffc83a');f.poly(star(112,82,34),'fff0a8')
for x,y,q in((34,34,13),(34,126,13),(198,80,15)):f.poly(star(x,y,q),'ffe7a0')
f.done()
f=Cloth(5,'17161c','tails')
for q in(-1,1):
    a,b=(112-62,80+q*50),(112+62,80-q*50);f.line([a,b],12,'e9dfc8')
    for p in(a,b):
        for o in(-7,7):f.dot(p[0]+o*.6,p[1]+o*(-q if p is a else -q)*-.9,8.5,'e9dfc8')
f.dot(112,68,40,'17161c');f.dot(112,66,36,'fff6e2');f.poly([(90,86),(134,86),(130,116),(94,116)],'fff6e2')
for q in(-1,1):f.dot(112+q*14.5,70,10.5,'17161c',11.5)
f.poly([(112,80),(105,93),(119,93)],'17161c')
for x in(103,112,121):f.poly([(x-1.6,101),(x+1.6,101),(x+1.6,117),(x-1.6,117)],'17161c')
f.poly([(74,54),(150,54),(146,36),(112,28),(78,36)],'c32a28');f.line([(148,50),(166,44)],7,'c32a28');f.line([(148,52),(162,62)],7,'c32a28');f.done()
f=Cloth(6,'f08a24')
for j in range(12):
    a=j*tau/12;b=a+tau/24;g=a+tau/12*.5;L=260;f.poly([(112,80),(112+L*cos(a),80+L*sin(a)),(112+L*cos(b),80+L*sin(b))],'ffc648')
f.dot(112,80,45,'c94a1a');f.dot(112,80,39,'fff0a0')
for q in(-1,1):f.dot(112+q*14,74,4.6,'c94a1a')
f.line([(112+17*cos(a),80+15*sin(a)) for a in np.linspace(.35,pi-.35,9)],4.5,'c94a1a');f.done()
f=Cloth(7,'b51f1f')                                            # the dragon: one long ribbon, head to the fly
for y in(0,H-11):f.poly([(0,y),(W,y),(W,y+11),(0,y+11)],'ffc63c')
spine=[(20+168*t,84+30*sin(t*8.3+2.5)*(1-.25*t)) for t in np.linspace(0,1,40)]
for j in range(3,38,3):
    (x,y),(x2,y2)=spine[j],spine[j+1];n=np.array([y2-y,-(x2-x)]);n=n/np.linalg.norm(n);w=5+9*sin(pi*min(1,j/34));f.poly([(x-5,y),(x2+6,y2),(x+n[0]*(w+12)-5,y+n[1]*(w+12))],'ff8a2a')
for j,(x,y) in enumerate(spine):f.dot(x,y,3+10.5*sin(pi*min(.62,j/40+.05)),'ffd24a')
for j in range(6,38,2):
    x,y=spine[j];(x2,y2)=spine[j+1];n=np.array([y2-y,-(x2-x)]);n=n/np.linalg.norm(n);f.dot(x-n[0]*5,y-n[1]*5,3.6,'fff0b4')
f.poly([(6,spine[0][1]-20),(26,spine[0][1]-4),(26,spine[0][1]+5),(2,spine[0][1]+12),(14,spine[0][1])],'ff8a2a')
for x,y in((64,116),(140,118)):f.line([(x,y-22),(x+7,y-6),(x-2,y+8)],7,'ffd24a');[f.line([(x-2,y+8),(x-2+o,y+17)],4,'fff0b4') for o in(-9,0,9)]
hx,hy=194,spine[-1][1]-8
f.poly([(hx-22,hy+18),(hx-16,hy-16),(hx+6,hy-21),(hx+44,hy-8),(hx+48,hy+4),(hx+18,hy+6),(hx+42,hy+14),(hx+34,hy+22),(hx+4,hy+22)],'ffd24a')
f.poly([(hx-10,hy-15),(hx-34,hy-40),(hx+4,hy-20)],'fff0b4');f.poly([(hx-16,hy-4),(hx-46,hy-16),(hx-18,hy+8)],'ff8a2a');f.poly([(hx-16,hy+6),(hx-42,hy+10),(hx-14,hy+18)],'ff8a2a')
f.dot(hx+8,hy-8,5.5,'17161c');f.line([(hx+44,hy-4),(hx+54,hy-18),(hx+50,hy-32)],3.4,'fff0b4');f.done()
f=Cloth(8,'5a2a8c')
f.poly([(0,0),(W,0),(W,10),(0,10)],'ffcf4a');f.poly([(0,H-10),(W,H-10),(W,H),(0,H)],'ffcf4a')
f.poly([(66,112),(58,48),(92,76),(116,34),(140,76),(174,48),(166,112)],'ffc83a');f.poly([(66,112),(166,112),(164,128),(68,128)],'ff9a2a')
for x,y in((58,44),(116,30),(174,44)):f.dot(x,y,9,'fff0a8')
for x,c in((88,'e8413a'),(116,'4ad0e8'),(144,'e8413a')):f.dot(x,98,7,c)
f.done()
if ONE<0:sheet.quantize(160,method=Image.Quantize.FASTOCTREE).save(ART/'flags.png',optimize=True)

# ---- seven prow ornaments, each no more than about 150 triangles
def lathe(rows,c,n,o,axis=X):
    """Rings along an axis: (distance, radius)."""
    a=np.array(axis,float);a=a/np.linalg.norm(a);e=np.cross(a,Z if abs(a[2])<.9 else Y);e=e/np.linalg.norm(e);g=np.cross(a,e);P=[[np.array(o)+a*x+r*(cos(i*tau/n)*e+sin(i*tau/n)*g) for i in range(n)] for x,r in rows]
    for p,q in zip(P,P[1:]):
        for i in range(n):tagged(rgb(c)*(1.06 if i%2 else .94),p[i-1],q[i-1],q[i],p[i])
def tube(a,b,r,q,c,n,cap):
    # A rod without its hidden root cap.
    rod(a,b,r,c,n,q,caps=False)
    if cap and q>.02:lathe([(0,q),(q*.35,0)],c,n,b,np.array(b)-np.array(a))
def curl(pts,rs,c,n=4):
    for j in range(len(pts)-1):tube(pts[j],pts[j+1],rs[j],rs[j+1],c,n,j==len(pts)-2)
def solid_star(o,r,depth,c,c2,nrm,n=5,inner=.42):
    nrm=np.array(nrm,float);nrm=nrm/np.linalg.norm(nrm);e=Z;g=np.cross(nrm,e);P=[np.array(o)+(r if j%2==0 else r*inner)*(cos(j*pi/n)*g+sin(j*pi/n)*e)*(1 if j%2 else 1) for j in range(2*n)]
    for s in(1,-1):
        top=np.array(o)+nrm*depth*s
        for j in range(2*n):a,b=P[j],P[(j+1)%(2*n)];tagged(c if j%2 else c2,top,*((b,a) if s>0 else (a,b)))
def p1():   # ship's lantern on an iron arm
    stuff(IRON);curl([v(-.16,-.10,0),v(.18,.22,0),v(.50,.26,0)],[.055,.045,.035],'2a2f3a');rod((.50,.26,0),(.50,.14,0),.024,'2a2f3a',4,caps=False)
    stuff(ENAMEL);lathe([(0,.0),(.05,.10),(.15,.235),(.18,.20)],'a8301f',6,(.50,.19,0),-Y)
    stuff(GLOW);lathe([(0,.14),(.14,.17),(.30,.13)],'ffb52e',6,(.50,.03,0),-Y)
    stuff(BRASS);lathe([(0,.18),(.04,.20),(.08,.12),(.15,.0)],'b9781f',6,(.50,-.26,0),-Y)
    stuff(IRON)
    for i in range(3):a=i*tau/3+.5;rod((.50+.19*cos(a),.03,.19*sin(a)),(.50+.17*cos(a),-.28,.17*sin(a)),.026,'2a2f3a',3,caps=False)
def p2():   # gilded ram: a long face between two great ringed horns
    stuff(BRASS);curl([v(-.18,-.14,0),v(.12,.10,0)],[.14,.17],'8f5a16',5);lathe([(-.14,.08),(-.02,.19),(.16,.165),(.44,.095),(.50,.02)],'d8982a',6,(.20,.26,0),v(1,-.72,0))
    for s in(-1,1):
        n=7;P=[v(.10+(.27-.022*k)*cos(a),.24+(.27-.022*k)*sin(a),s*(.15+.030*k)) for k,a in enumerate(np.linspace(1.35,1.35+5.3,n+1))];rr=[.085,.105,.10,.088,.074,.058,.042,.012]
        for k in range(n):rod(P[k],P[k+1],rr[k],('f6ead0','b98a4a')[k%2],4 if k<5 else 3,rr[k+1],caps=False)
        stuff(ENAMEL);lump(v(.37,.24,s*.125),(.06,.06,.045),'8e1410',4);stuff(BRASS)
def p3():   # mermaid: the tail follows the stem, a pearl held forward
    stuff(ENAMEL);curl([v(-.10,-.42,0),v(.02,-.26,0),v(.16,-.10,0),v(.28,.08,0)],[.05,.10,.15,.13],'2fae94',5)
    for s in(-1,1):tagged('7fe0c4',v(-.08,-.40,0),v(-.10,-.60,s*.24),v(.04,-.48,s*.05));tagged('7fe0c4',v(-.08,-.40,0),v(.04,-.48,s*.05),v(-.10,-.60,s*.24))
    stuff(BRASS);rod((.26,.05,0),(.30,.10,0),.145,'f0b43c',5,caps=False)
    stuff(BONE);curl([v(.28,.08,0),v(.40,.30,0),v(.44,.40,0)],[.11,.13,.05],'f0b98c',5);lump(v(.47,.49,0),(.105,.12,.10),'f6c49a',7)
    for s in(-1,1):curl([v(.40,.33,s*.12),v(.56,.22,s*.17),v(.70,.27,s*.05)],[.045,.038,.03],'f0b98c',3);stuff(ENAMEL);lump(v(.48,.25,s*.065),(.06,.06,.055),'ffb43c',4);stuff(BONE)
    stuff(ENAMEL);curl([v(.48,.60,0),v(.36,.56,0),v(.25,.38,0),v(.12,.24,0)],[.085,.145,.13,.02],'d8432a',5)
    stuff(GLOW);lump(v(.75,.30,0),(.085,.085,.085),'c8f6ff',6)
def p4():   # shark jaw: a gaping mouth of bone pinched at the corners, red gums, long teeth above and below
    stuff(WOOD);rod((-.16,-.10,0),(.22,.06,0),.085,'6b3d20',5,caps=False);o=v(.36,.16,0);f=v(.80,.60,0);f=f/np.linalg.norm(f);g=np.cross(Z,f);n=12
    ring=lambda a,b,out:[o+f*(out-.16*abs(cos(q))**2)+a*cos(q)*Z+b*np.sign(sin(q))*abs(sin(q))**1.25*g for q in(k*tau/n for k in range(n))]
    A,B,G,back=ring(.50,.40,0),ring(.41,.30,.08),ring(.37,.25,.03),ring(.44,.34,-.10)
    for k in range(n):
        l=(k+1)%n;stuff(BONE);tagged(('d9bf86','c8aa6e')[k%2],A[k],A[l],B[l],B[k]);tagged('9c8250',back[k],back[l],A[l],A[k]);stuff(ENAMEL);tagged('b3201f',B[k],B[l],G[l],G[k])
        if k in(0,5,6,11):continue
        stuff(BONE);d=-g*(1 if k<6 else -1);a,b=G[k]+f*.05,G[l]+f*.05;m=(a+b)/2;w=(b-a)*.06;t=m+d*(.20 if k in(2,3,8,9) else .16)+f*.06;c=m+f*.10
        tagged('ffffff',a+w,c,t);tagged('dfe7ec',c,b-w,t)
def p5():   # anchor carried like a figurehead: crown and flukes lead
    stuff(IRON);c='b9c8d4';a=v(-.16,-.12,0);e=v(.62,.26,0);d=(e-a)/np.linalg.norm(e-a);rod(a,e,.07,c,5)
    stuff(WOOD);m=a+d*.28;rod(m-Z*.30,m+Z*.30,.065,'a3552a',4);stuff(BRASS);[rod(m+Z*s*.20,m+Z*s*.26,.085,'d99a2c',4) for s in(-1,1)]
    stuff(IRON)
    for s in(-1,1):
        P=[e-d*.02,e-d*.07+Z*s*.19,e-d*.22+Z*s*.34,e-d*.36+Z*s*.40];curl(P,[.078,.070,.058,.045],c,4);u=v(-d[1],d[0],0);t=e-d*.56+Z*s*.45;b=e-d*.22
        w=(b+Z*s*.18+u*.03,b+Z*s*.52+u*.03,t+u*.03);stuff(BRASS);tagged('e0a540',*w);tagged('b9781f',*[q-u*.06 for q in w]);stuff(IRON)
    stuff(BRASS);lump(e+d*.03,(.095,.095,.095),'d99a2c',7)
    stuff(SOFT);curl([m+v(.02,.085,.08),m+d*.12+v(0,-.09,-.07),m+d*.24+v(0,.09,.07),m+d*.34+v(0,-.07,-.08)],[.034]*4,'f2dfb0',3)
def p6():   # guiding star
    stuff(BRASS);curl([v(-.16,-.10,0),v(.22,.10,0)],[.06,.05],'b9781f',5);solid_star((.42,.20,0),.40,.10,'f2b52e','c9801c',(.55,.84,0));stuff(GLOW);solid_star((.42+.55*.05,.20+.84*.05,0),.19,.085,'fff4b8','ffe27a',(.55,.84,0))
def p7():   # a cork on its stem, wired down with gold, a glass bead where the eye would be
    stuff(WOOD);curl([v(-.16,-.10,0),v(.12,.05,0)],[.07,.10],'6b3d20',5);d=v(.90,.44,0);d=d/np.linalg.norm(d);o=v(.10,.05,0);lathe([(0,.0),(.0,.215),(.12,.225),(.14,.20),(.40,.235),(.58,.30),(.66,.285),(.66,.0)],'d9a866',9,o,d)
    e=np.cross(d,Z);stuff(SOFT)
    for k in range(4):a=k*2.4;r=.235;q=o+d*(.18+.06*k%.36)+(e*cos(a)+Z*sin(a))*r;lump(q,(.035,.035,.035),'8f5f35',4)
    stuff(BRASS);n=6
    for h,r in((.16,.235),(.63,.300)):
        R_=[o+d*h+(e*cos(k*tau/n)+Z*sin(k*tau/n))*r for k in range(n)]
        for k in range(n):rod(R_[k-1],R_[k],.022,'f0b43c',3,caps=False)
    for k in range(4):a=k*tau/4+.4;u=e*cos(a)+Z*sin(a);rod(o+d*.16+u*.24,o+d*.66+u*.295,.02,'f0b43c',3,caps=False);rod(o+d*.66+u*.295,o+d*.70,.02,'f0b43c',3,caps=False)
    stuff(GLOW);lump(o+d*.75,(.085,.085,.085),'9ff0e0',7)
for i in range(1,8):globals()['p%d'%i]();geo.points[:]=[p*1.2 for p in geo.points];save('prow_%d'%i)
stuff(WOOD);rod((0,0,0),(0,2,0),.036,'6b4426',5,.026,caps=False);stuff(BRASS);lathe([(0,.0),(.045,.062),(.10,.0)],'f0b43c',5,(0,1.99,0),Y);save('flagstaff')
# ---- shelf pictures drawn flat: the seven wakes, and the two plain ones. The rest are photographed by trim_shots.gd, ICONS=1.
def wash(i,low,top):
    Q=768;im=Image.new('RGBA',(Q,Q),(0,0,0,0));d=ImageDraw.Draw(im);h=lambda c:tuple(int(c[k:k+2],16) for k in(0,2,4));dice=np.random.default_rng(3)
    path=[(230+340*t+40*sin(t*3.1),640-540*t) for t in np.linspace(0,1,34)]
    for shade,grow in((low,1.),(top,.56)):
        for s in(-1,1):
            for j,(x,y) in enumerate(path):
                t=j/33;w=(54*(1-t)+13)*grow*(.85+.3*dice.random());o=s*(128*(1-t)**.8+11);d.ellipse([x+o*.84-w,y+o*.5-w*.8,x+o*.84+w,y+o*.5+w*.8],fill=h(shade)+(255,))
    for j,(x,y) in enumerate(path[4:28:3]):w=15+9*dice.random();d.ellipse([x-w,y-w,x+w,y+w],fill=h(top)+(255,))
    if i in(3,4):
        for x,y,r in((150,300,74),(585,520,86),(330,120,56),(420,420,50)):d.polygon([(x+(r if k%2==0 else r*.24)*cos(k*pi/4),y+(r if k%2==0 else r*.24)*sin(k*pi/4)) for k in range(8)],fill=h('fffbe0')+(255,))
    if i==6:   # a pen line down the middle, small drawn waves beside it
        d.line(path,fill=h('f4e6c0')+(255,),width=20)
        for x,y in((470,470),(610,330),(250,330),(380,170)):d.line([(x+q,y+20*cos(q/16)) for q in range(-56,57,8)],fill=h(low)+(255,),width=17)
    if i==5:
        from PIL import ImageFilter
        im=im.filter(ImageFilter.GaussianBlur(20))
    im.resize((160,160),Image.LANCZOS).save(ART/('paint/wake_%d.png'%i),optimize=True)
if ONE<0:
    for i,(l,t) in enumerate((('7cc4d6','f2ffff'),('a81420','ff8d78'),('128a5c','a9ffd0'),('d07c10','ffe27a'),('5330c4','d3b6ff'),('9fc4c6','f4fffb'),('16204e','5f7ede'))):wash(i,l,t)
    Q=640;im=Image.new('RGBA',(Q,Q),(0,0,0,0));d=ImageDraw.Draw(im);d.line([(120,600),(120,60)],fill='#6b4426',width=34);d.ellipse([88,22,152,86],fill='#e0a540')
    up=[(130+430*t,130+34*sin(t*6)) for t in np.linspace(0,1,20)];dn=[(x,y+120-40*(x-130)/430) for x,y in up];d.polygon(up+[(500,up[-1][1]+44)]+dn[::-1],fill='#e9dcc0');d.line(up,fill='#2f7f86',width=16);d.line(dn,fill='#2f7f86',width=16)
    im.resize((160,160),Image.LANCZOS).save(ART/'paint/flag_0.png',optimize=True)
    im=Image.new('RGBA',(Q,Q),(0,0,0,0));d=ImageDraw.Draw(im);d.polygon([(20,250),(330,210),(440,300),(330,560),(20,600)],fill='#7c4a26');d.polygon([(20,250),(330,210),(440,300),(20,330)],fill='#a5672f');d.line([(20,345),(428,318)],fill='#d9c79a',width=18)
    d.line([(210,270),(600,90)],fill='#4a2c18',width=44);d.line([(210,262),(600,82)],fill='#7c4a26',width=18);d.line([(590,92),(402,410)],fill='#2b2330',width=8);im.resize((160,160),Image.LANCZOS).save(ART/'paint/prow_0.png',optimize=True)
if 'squeeze' in sys.argv:   # after trim_shots.gd: the photographs need no more than a palette
    for q in sorted(ART.glob('paint/flag_*.png'))+sorted(ART.glob('paint/prow_*.png'))+sorted(ART.glob('paint/wake_*.png')):Image.open(q).convert('RGBA').quantize(128,method=Image.Quantize.FASTOCTREE).save(q,optimize=True)
if 'models' in sys.argv or 'squeeze' in sys.argv:sys.exit()

# ---- where they sit: measured on the finished meshes, every ship and tier
import fleet20 as fl,json,subprocess
from concurrent.futures import ThreadPoolExecutor
from scipy.spatial import cKDTree
sys.path.insert(0,'C:/Users/Winka/Projects/ship/build/deps')
from embreex.mesh_construction import TriangleMesh
from embreex.rtcore_scene import EmbreeScene
geo.face=real
def tris(n):d=(ART/(n+'.geo')).read_bytes();k=struct.unpack('<I',d[:4])[0];return np.frombuffer(d,'<f4',k*3,4).reshape(-1,3,3).astype(float)
def cloud(t,step=.07):
    out=[]
    for a,b,c in t:
        n=max(1,int(max(np.linalg.norm(b-a),np.linalg.norm(c-a),np.linalg.norm(c-b))/step));u,w=np.meshgrid(np.arange(n+1)/n,np.arange(n+1)/n);k=u+w<=1.001;u,w=u[k][:,None],w[k][:,None];out.append(a+(b-a)*u+(c-a)*w)
    return np.concatenate(out)
DIRS=[np.array([.67*cos(a),.743,.67*sin(a)],'f') for a in np.arange(12)*pi/6]
def seen(sc,P):
    P=np.asarray(P,'f');return np.mean([np.mean(sc.run(P,np.tile(d,(len(P),1)),)<0) for d in DIRS])
FW,FH=1.95,1.22     # cloth, in ship units
orn=np.concatenate([tris('prow_%d'%i).reshape(-1,3) for i in range(1,7)]);orn=orn[orn[:,0]>.12]
body=np.array([v(x,y,z) for x in(.25,.45,.65) for y in(-.25,.05,.35) for z in(-.2,0,.2)])
def turn(P,yaw,s):c,d=cos(yaw),sin(yaw);return np.stack([P[:,0]*c-P[:,2]*d,P[:,1],P[:,0]*d+P[:,2]*c],1)*s
def place(s):
    fr,pr,low,both=[],[],[],[]
    for t in range(1,6):
        T=tris('tier_%s_%d'%(s[0],t));C=cloud(T);tree=cKDTree(C);sc=EmbreeScene();TriangleMesh(sc,T.astype('f'));pts=fl.outline(s,t);nose,_,ny=pts[-1];tail,tw,ty=pts[0]
        def drop(x,z,top=9.):
            h=sc.run(np.array([[x,top,z]],'f'),np.array([[0,-1,0]],'f'),output=1)['tfar'][0];return top-h if h<20 else None
        # The flagstaff: at the taffrail, as near the middle as the tail and the sails allow, and no taller than it must be.
        best=None
        for x in(tail+.10,tail+.25,tail+.45,tail+.70):
            for z in(0,.3,-.3,.5,-.5,.7,-.7,.95,-.95):
                if abs(z)>tw+.02 and s[0]!='twins':continue
                # Feet on the deck or on what stands there, never on a sail or a feather.
                y=drop(x,z,ty+1.6)
                if y is None or y<ty-.15 or y>ty+1.3:continue
                for top in np.arange(1.6,3.1,.15):
                    hi=y+top;q=[]
                    for a in np.linspace(-.85,.85,7):
                        for u in np.linspace(.15,1,5):
                            for w in(0,.5,1):q.append((x-u*FW*cos(a),hi-.06-w*FH,z+u*FW*sin(a)))
                    q=np.array(q);bad=np.mean(tree.query(q)[0]<.06);pole=tree.query(np.array([(x,y+.25+k*(hi-y-.25)/6,z) for k in range(7)]))[0].min()
                    if bad>.12 or pole<.045:continue
                    sight=seen(sc,q[::3]);score=sight-2.5*bad-.16*(hi-ty-1.6)-.22*abs(z)-.25*(x-tail)
                    if best is None or score>best[0]:best=(score,x,y-.05,z,hi,sight,bad)
        if best is None:raise SystemExit('no flag place %s%d tail %.2f ty %.2f tw %.2f drops %s'%(s[0],t,tail,ty,tw,[(round(x,2),z,drop(x,z,ty+1.0)) for x in(tail+.1,tail+.45) for z in(0,.3,.5)]))
        fr.append(best[1:5]);f_see=best[5];f_bad=best[6]
        # The ornament: alone under the bowsprit where the stem is bare, else a pair on the bow cheeks clear of the figurehead.
        one=None
        for y in np.arange(ny-.05,ny-.78,-.06):
            for S in(1.,.9):
                P=orn*S+v(nose,y,0);near=tree.query(P)[0];hit=np.mean(near<.045);sight=seen(sc,body*S+v(nose,y,0))
                if hit<.03 and sight>.56:
                    sc1=sight-(ny-y)*.3+S*.4
                    if one is None or sc1>one[0]:one=(sc1,nose-.02,y,0.,0.,S,sight)
        two=None
        if True:
            for x in np.arange(nose-.35,1.25,-.1):
                half=np.interp(x,[p[0] for p in pts],[p[1] for p in pts])*(.30/1.3 if s[0]=='twins' else 1)+(.98 if s[0]=='twins' else 0);rail=np.interp(x,[p[0] for p in pts],[p[2] for p in pts])
                for yaw in(.6,.85,1.1):
                    for dy in(.06,-.08,-.22):
                        S=.84;L=body*S;worst=1;sight=0
                        for q in(-1,1):P=turn(orn,q*yaw,S)+v(x,rail+dy,q*half);worst=min(worst,1-np.mean(tree.query(P)[0]<.045));sight+=.5*seen(sc,turn(body,q*yaw,S)+v(x,rail+dy,q*half))
                        score=sight+1.6*worst+.22*(x-2)-.12*yaw-.3*abs(dy-.06)
                        if two is None or score>two[0]:two=(score,x,rail+dy,half,yaw,S,worst,sight)
        both.append((one,two));low.append((s[0],t,'flag z%.2f h%.2f see %.2f hit %.2f'%(best[3],best[4]-best[2],f_see,f_bad)))
    # One rule for a ship at all its tiers. The catamaran has no stem to carry anything.
    alone=s[0]!='twins' and all(q[0] for q in both)
    for k,(one,two) in enumerate(both):
        pr.append((one if alone else two)[1:6]);low[k]+=('one y%.2f see %.2f'%(one[2],one[6]) if alone else 'pair x%.2f clear %.2f see %.2f'%(two[1],two[6],two[7]),)
    return [[float(k) for k in q] for q in fr],[[float(k) for k in q] for q in pr],low
if ONE>=0:
    print('@'+json.dumps(place(fl.SHIPS[ONE])));sys.exit()
def ask(i):
    q=subprocess.run([sys.executable,__file__,'place',str(i)],capture_output=True,text=True)
    if q.returncode:raise SystemExit(q.stderr[-400:])
    return json.loads(q.stdout.split('@')[-1])
with ThreadPoolExecutor(8) as pool:got=list(pool.map(ask,range(len(fl.SHIPS))))
flags=[q[0] for q in got];prows=[q[1] for q in got];low=sum((q[2] for q in got),[])
n2=lambda q:'['+','.join('%g'%round(float(k),3) for k in q)+']'
(ROOT/'game/fury/trim_data.gd').write_text('extends RefCounted\n# Written by tools/trim.py. Do not edit by hand. Hull, then tier 1..5.\n# Flagstaff: x, foot, z, head.\nconst STAFF=[\n'+',\n'.join('\t['+','.join(map(n2,b))+']' for b in flags)+']\n# Prow ornament: x, y, half width (0: one on the stem, else a pair), yaw outward, scale.\nconst PROW=[\n'+',\n'.join('\t['+','.join(map(n2,b))+']' for b in prows)+']\n',newline='\n')
for q in low:
    if q[1] in(1,3,5):print(*q)
