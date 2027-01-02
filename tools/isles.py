"""Islands met in battle, six for each of the twelve seas.  python tools/isles.py [sea ...]
Then  godot --headless --path game --script res://bake.gd -- isle
Every island is a few circles (x, d, radius; d is away from the reader). tools/shore.py turns them into land, and
game/art/shores.json hands the same circles to the fight, so hulls and surf meet the drawn shore. The first circle
sits on the origin. Port, village and lagoon keep a landing in front of it: combat.gd blocks ships there.
shores.json also carries lamps, chimneys, people and perches for game/isle_life.gd."""
import sys,json
import atlas_world as W
from atlas_world import *
import shore
from shore import land,ground as g_,LAND,rim,field
from haven import gable,B,barrel,garland,flagpole
W.ROUGH=.055;W.DEPTH=1.0
# A little more from the front than on the chart: here people look at doors and windows.
W.SUN=np.array([-.62,1.,.60],"f");W.SUN/=np.linalg.norm(W.SUN)
W.room=lambda x,d:9.
import trinkets as T
import wonders as N
from carve import run,FALL,MELT
W.FINE=.22
import papercraft as P_
from coast import lighthouse,treasure,crate,windmill,skiff
KINDS=('port','village','lagoon','arch','palma','palmb')
C=['b45cff','5de0ff','ff5fc4']
J=('2f7a3a','468f38','256b3c')
WOOD,PLANK,ROPE,DARK='6b4226','b98149','d9c08c','41404c'
D={}
def r(a,b):return W.rng.uniform(a,b)
# ------------------------------------------------------------------ land and record
def base(cs,h=.5,**k):
    """The island itself. Its circles go to the fight."""
    D['r']=cs[0][2];D['lobes']+=[list(c) for c in cs[1:]];D['shape']=cs;return land(cs,h,**k)
def also(x,d,q):D['lobes'].append([x,d,q])
def stack(x,d,q,h,c=None,k=5):
    """A rock tower that stands in the sea by itself."""
    also(x,d,q);spire(x,d,q*1.02,h,c,k);rock(x+q*.8,d-q*.5,q*.45,c)
def skerry(x,d,q,h=.35,**k):also(x,d,q);land([(x,d,q)],h,seed=x,**k)
CONES=[]
def G(x,d):
    y=g_(x,d)
    for a,b,q,h in CONES:y=max(y,float(np.interp(hypot(x-a,d-b)/q,(.0,.30,.38,.58,.8,1.),(h*.97,h*.97,h,h*.55,h*.22,0.))))
    return y
def who(role,path,work='walk',dress=0,face=None,lift=0.):
    """path[0] is the door people run to. One point: stands there and faces that way."""
    P=[]
    for a,b in zip(path,path[1:]):
        n=max(1,int(hypot(b[0]-a[0],b[1]-a[1])/.35));P+=[(a[0]+(b[0]-a[0])*i/n,a[1]+(b[1]-a[1])*i/n) for i in range(n)]
    P.append(path[-1]);D['folk'].append({'role':role,'dress':dress,'work':work,'face':-pi/2 if face is None else face,'path':[[round(x,2),round(-d,2),round(G(x,d)+lift,2)] for x,d in P]})
def smoke(x,y,z,s=1.):p=geo.base+geo.rot@np.array([x,y,z]);D['smoke'].append([round(float(q),2) for q in p]+[s])
def glowing(x,d,h,reach=1.4):D['lamps'].append([round(x,2),round(-d,2),round(h,2),reach])
def ridge_(x,y,z):p=geo.base+geo.rot@np.array([x,y,z]);D['perch'].append([round(float(q),2) for q in p])
def perch(*q):D['perch']+=[[round(x,2),round(h,2),round(-d,2)] for x,d,h in q]
def flame(x,y,z,s=.3,tone=None):
    """An open fire. game/fury/hearths.gd draws it. Coal below it is the builder's affair."""
    p=geo.base+geo.rot@np.array([x,y,z]);k=np.linalg.norm(geo.rot[:,1]);D['fires'].append([round(float(q),2) for q in p]+[round(float(s*k),3),(.5 if W.sea==5 else 0.) if tone is None else tone])
N.flame=flame;T.flame=lambda x,y,z,s:flame(x,y,z,s,0.)
# ------------------------------------------------------------------ small things
def part(fn,x,d,yaw=0,s=1.,*k,y=None,**kw):
    with at(x,d,G(x,d) if y is None else y,yaw,s):fn(*k,**kw)
def pane(x,y,z,w,h):
    B(x,y,z,w+.10,h+.10,.05,WOOD);face('c98f45',v(x-w/2,y-h/2,z+.03),v(x+w/2,y-h/2,z+.03),v(x+w/2,y+h/2,z+.03),v(x-w/2,y+h/2,z+.03),wind=GLOW);B(x,y,z+.035,.03,h,.02,WOOD)
def plaster(wall='efdcb6',roof='d5553a',w=1.7,h=1.,l=1.3,foot='8f8579',beam=WOOD,smk=True,awn=None,two=False):
    """Plaster, beams, tiles, lit panes. The door looks at the reader."""
    B(0,.06,0,w+.14,.26,l+.14,foot);B(0,.12+h/2,0,w,h,l,wall)
    for s in(-1,1):B(s*w/2,.12+h/2,l/2,.09,h,.07,beam)
    B(0,.12+h,l/2,w,.09,.07,beam)
    if two:B(0,.12+h*1.42,.05,w*1.05,h*.8,l*1.06,wall);B(0,.16+h*1.02,l/2+.07,w*1.08,.08,.08,beam);[pane(q*w*.25,.12+h*1.42,l*.58+.02,.26,.30) for q in(-1,1)]
    top=.12+h*(1.8 if two else 1.);gable(0,top,.02,w,l,.78*l*.8,roof,over=.17,ridge=rgb(roof)*.62,ends=wall)
    B(-w*.22,.40,l/2+.02,.34,.66,.06,'6a3c22');B(-w*.22,.05,l/2+.18,.46,.10,.26,foot);pane(w*.22,.62,l/2+.02,.34,.32)
    [ridge_(q*w*.42,top+.80*l*.8,.02) for q in(-1,1)]
    if smk:B(w*.27,top+.62*l*.8,-l*.18,.22,.62,.22,foot);smoke(w*.27,top+.62*l*.8+.42,-l*.18,.42)
    if awn:awning(0,.12+h*.86,l/2,w*1.02,.52,awn)
def door(x,y,z,w=.34,h=.66,c='6a3c22',step=None):B(x,y+h/2,z,w,h,.06,c);B(x,y+h+.03,z+.01,w+.12,.07,.08,WOOD);step and B(x,y-.28,z+.16,w+.14,.10,.26,step)
def sheet(c,a,b,n,m,k=.10,bend=None,wind=0):
    """A roof slope of shingles: a and b are its lower and upper edges, each two corners. bend(t) lifts it."""
    a0,a1,b0,b1=(np.asarray(q,float) for q in(*a,*b));up=np.cross(a1-a0,b0-a0);up/=np.linalg.norm(up);up*=1 if up[1]>0 else -1;f=lambda u,t,z=0.:(a0+(a1-a0)*u)*(1-t)+(b0+(b1-b0)*u)*t+up*((bend(t) if bend else 0)+z)
    for j in range(m):
        for i in range(n):face(shade(c,k),f(i/n,j/m,.045),f((i+1)/n,j/m,.045),f((i+1)/n,(j+1)/m+.02),f(i/n,(j+1)/m+.02),wind=wind)
        face(rgb(c)*.55,f(0,j/m,-.02),f(1,j/m,-.02),f(1,j/m,.045),f(0,j/m,.045))
def crooked(wall,roof,w,h,l,foot,beam,smk,two):
    """Storm and mist: thin, tall, leaning into the wind under a witch's roof."""
    H_=h*(1.9 if two else 1.45);w*=.86;k=.13;B(0,.06,0,w+.2,.3,l+.2,foot)
    c=[v(sx*w/2,.12,sz*l/2) for sx,sz in((-1,1),(1,1),(1,-1),(-1,-1))];t=[q+v(k,H_,0)+v(q[0]*.16,0,q[2]*.14) for q in c]
    for i in range(4):face(shade(wall,.05),c[i],c[(i+1)%4],t[(i+1)%4],t[i])
    for i in(0,1):rod(c[i],t[i],.055,beam,4)
    rod((c[0]+t[0])/2,(c[1]+t[1])/2,.045,beam,4);rod(c[0]+Y*H_*.52,t[1]-Y*.05,.035,beam,4)
    e=[q*v(1.24,1,1.26)-Y*.06 for q in t];r0,r1=v(k-.30,.12+H_+l*.98,0),v(k*2.2+.34,.12+H_+l*1.12,0);ben=lambda q:-.16*sin(pi*q)
    sheet(roof,(e[0],e[1]),(r0,r1),5,5,.12,ben);sheet(roof,(e[2],e[3]),(r1,r0),5,5,.12,ben);face(wall,t[1],t[2],r1);face(wall,t[3],t[0],r0);rod(r0-X*.16,r1+X*.16,.055,rgb(roof)*.62,5);rod(r1+X*.14,r1+v(.34,.20,0),.05,rgb(roof)*.62,5,.01)
    door(-w*.22+.03,.12,l/2+.04,.30,.62,'4a3226',foot);pane(w*.24+.04,.62,l/2+.05,.26,.34);pane(.10,.12+H_*.80,l/2+.09,.24,.34);two and pane(-.30,.12+H_*.62,l/2+.07,.20,.28)
    # A dormer that looks out to sea
    o=(e[0]+e[1])/2*.52+(r0+r1)/2*.48+v(.30,.06,.10);B(*o,.34,.40,.34,wall);pane(o[0],o[1]+.02,o[2]+.18,.18,.22);[face(rgb(roof)*q_,o+v(z*.27,.14,.24),o+v(0,.44,.24),o+v(0,.44,-.35),o+v(z*.27,.14,-.35)) for z,q_ in((-1,1.1),(1,.86))]
    [ridge_(*(r0*(1-q)+r1*q+Y*.06)) for q in(.2,.8)]
    if smk:p=v(-w*.40,.12+H_*.7,-l*.1);rod(p,p+v(-.06,.62,0),.13,foot,5,.11);rod(p+v(-.06,.62,0),p+v(.05,1.25,0),.11,foot,5,.10);smoke(*(p+v(.05,1.4,0)),.42)
def crafted(k0):
    """Ice sea: what hands have made since face k0. Code 1 stands still, and isle.gdshader keeps its blue shade and its cracks off it."""
    if W.sea!=3:return
    for k in range(k0,len(geo.colors)):
        if geo.colors[k][3]==0:geo.colors[k]=geo.colors[k][:3]+b'\x01'
def logs(wall,roof,w,h,l,foot,smk,two,awn):
    """Ice: round logs, a porch, and a blanket of snow that hangs over the eaves."""
    B(0,.03,0,w+.34,.22,l+.34,foot);n=5 if not two else 7;hh=h*(1.35 if two else 1.)/n
    for i in range(n):
        y=.16+hh*(i+.5);c=('b5764a','9a6038')[i%2]
        for s in(-1,1):rod(v(-w/2-.12,y,s*l/2),v(w/2+.12,y,s*l/2),hh*.54,shade(c,.05),6);rod(v(s*w/2,y+hh*.3,-l/2-.12),v(s*w/2,y+hh*.3,l/2+.12),hh*.54,shade(c,.05),6)
    top=.16+hh*n;rg=top+.86*l;E_=l/2+.24
    for s in(-1,1):
        sheet('8a5a38',(v(-w/2-.22,top-.10,s*E_),v(w/2+.22,top-.10,s*E_)),(v(-w/2-.22,rg,0),v(w/2+.22,rg,0)),4,3,.06)
        # The snow: a thick slab with a soft edge, torn in one place
        P=[(0,-.02),(.10,.16),(.45,.20),(.80,.18),(1.,.10)];g=lambda u,t,z:v(u*(w/2+.27),top-.10+(rg-top+.10)*t+z,s*E_*(1-t)*1.03)
        for j,((t0,z0),(t1,z1)) in enumerate(zip(P,P[1:])):
            for i in range(5):
                u0,u1=-1+2*i/5,-1+2*(i+1)/5;q=lambda u,t,z:g(u,t+(.05*sin(u*7+s) if j==0 and t<.05 else 0),z);face(shade('dfeaf3' if j else 'a9cfe6',.025),q(u0,t0,z0),q(u1,t0,z0),q(u1,t1,z1),q(u0,t1,z1))
        for i in range(6):x=-w/2+w*i/5;ln=r(.10,.30);s>0 and rod(v(x,top-.08,s*E_*1.02),v(x,top-.08-ln,s*E_*1.02),.035,'c9efff',4,.004,caps=False)
        face('c08a58',v(s*w/2,top,-l/2),v(s*w/2,top,l/2),v(s*w/2,rg-.05,0))
    rod(v(-w/2-.26,rg+.10,0),v(w/2+.26,rg+.10,0),.10,'f7fcff',6);door(-w*.22,.14,l/2+.12,.36,.66,'7a3f22',foot);pane(w*.22,.60,l/2+.12,.38,.34);two and pane(0,top+.22,l/2-.02,.24,.24)
    [ridge_(q*w*.42,rg+.18,0) for q in(-1,1)]
    if awn:B(-w*.22,.98,l/2+.34,.7,.05,.5,rgb(awn));[rod(v(-w*.22+q*.3,.1,l/2+.54),v(-w*.22+q*.3,.96,l/2+.54),.03,WOOD,4) for q in(-1,1)]
    if smk:B(w*.30,rg-.02,-l*.12,.28,.66,.28,'8f8f98');B(w*.30,rg+.34,-l*.12,.34,.09,.34,'f7fcff');smoke(w*.30,rg+.5,-l*.12,.46)
def kiln(wall,roof,w,h,l,foot,smk,two,awn):
    """Fire: a round house of black stone that shares its warmth with the mountain."""
    q=w*.56;n=10;P=[(1.10,.0),(1.04,.34),(.98,h*.95*(1.35 if two else 1)),(1.16,h*1.0*(1.35 if two else 1)),(.80,h*1.42*(1.25 if two else 1)),(.34,h*1.80*(1.2 if two else 1)),(.26,h*2.25*(1.15 if two else 1))];C_=[foot,wall,rgb(roof)*.7,roof,rgb(roof)*.86,'57434a']
    for k,((a,y0),(b,y1)) in enumerate(zip(P,P[1:])):
        for i in range(n):t,u=(i+.5*(k%2)*0)*tau/n,(i+1)*tau/n;g=lambda t_,r_,y:v(r_*q*cos(t_),.06+y,r_*q*.94*sin(t_));face(shade(C_[k],.09),g(t,a,y0),g(u,a,y0),g(u,b,y1),g(t,b,y1))
    y=.06+P[-1][1];rod(v(0,y-.02,0),v(0,y+.06,0),q*.30,DARK,8);rod(v(0,y+.03,0),v(0,y+.075,0),q*.18,'ff8a2a',7,wind=GLOW);smoke(0,y+.15,0,.55)
    for i in range(n):t=(i+.5)*tau/n;i%2==0 and rod(v(1.02*q*cos(t),.06,1.0*q*sin(t)),v(1.0*q*cos(t),P[2][1],.94*q*sin(t)),.05,DARK,4)
    z=q*.94;B(-.30,.42,z*.86,.46,.80,.34,foot);door(-.30,.10,z*.86+.18,.30,.58,'5a2f22');pane(.36,.62,z*.90,.28,.30);two and pane(.0,P[2][1]-.28,z*1.0,.26,.26)
    if awn:awning(-.30,.92,z*.86+.16,.9,.50,awn)
    ridge_(q*.5,.06+P[4][1],q*.2);ridge_(-q*.5,.06+P[4][1],q*.2)
def whitehouse(wall,roof,w,h,l,foot,two):
    """Temple: lime-washed cubes, an outside stair, a blue dome or a roof garden."""
    B(0,.05,0,w+.16,.24,l+.16,foot);B(0,.12+h*.52,0,w,h*1.04,l,wall);B(0,.12+h*1.06,0,w+.10,.10,l+.10,'cdbd98');D_=rgb(roof)[2]>rgb(roof)[0];x=w*.20 if two else 0.;yy=.17+h*1.06
    for s in(-1,1):B(s*(w/2-.03),yy+.10,0,.08,.16,l+.06,wall)
    B(0,yy+.10,-l/2+.03,w,.16,.08,wall)
    if two or D_:
        q=min(w,l)*.36;B(x,yy+.22,-.04,q*2.1,.44,q*2.1,wall);two and pane(x,yy+.24,-.04+q*1.07,.24,.26);o=v(x,yy+.44,-.04);n=9;c=roof if D_ else '2f9fb0'
        for k,(a,b) in enumerate(((1.,.90),(.90,.62),(.62,.0))):
            for i in range(n):t,u=i*tau/n,(i+1)*tau/n;g=lambda t_,r_:o+v(r_*q*cos(t_),q*.92*(1-r_*r_)**.5,r_*q*sin(t_));face(shade(c,.05),g(t,a),g(u,a),g(u,b),g(t,b))
        rod(o+Y*q*.9,o+Y*(q*.9+.26),.03,'e0b04a',5);lump(o+Y*(q*.9+.28),(.06,.06,.06),'f0c050',7);ridge_(*(o+Y*(q*.9+.34)))
    if not D_ or two:
        # Roof garden: a pergola with vines
        px=-w*.26 if two else 0.
        for a in(-1,1):
            for b in(-1,1):rod(v(px+a*.34,yy,b*.36+.06),v(px+a*.34,yy+.56,b*.36+.06),.03,'e8dcc0',5)
        for i in range(5):B(px-.36+.18*i,yy+.58,.06,.05,.05,.95,'b98a58');N.leafy(v(px-.36+.18*i,yy+.62,.3-.12*i),.15,('4fa87c','6cc294','8fd8a8','f27a9a'),9,i,.34,core=False)
    for i in range(6):B(w/2+.16,.06+.16*i*h/1.,l/2-.10-.15*i,.30,.12+.32*i*h*.5,.16,'d8cbae')
    door(-w*.22,.12,l/2+.02,.34,.66,'2f7f9a',foot);pane(w*.22,.66,l/2+.01,.26,.34);B(w*.22,.44,l/2+.10,.38,.08,.14,'b0683f');[lump(v(w*.22-.12+.12*i,.52,l/2+.12),(.06,.06,.05),('f2648a','ffd25a','f2648a')[i],7) for i in range(3)]
    ridge_(-w*.4,yy+.24,l*.2)
def shellhouse(wall,roof,w,h,l,foot,two):
    """Abyss: somebody moved into the shells of something large. A spiral with a door."""
    k=9;n=9;s=w*.60;c=(rgb(roof),rgb(roof)*1.22,rgb(wall)*.92);pr=None;tall=1.25 if two else 1.
    for j in range(k+1):
        t=j/k;q=s*(1-t)**.80*(1.+.10*(j%2));o=v(.34*s*sin(t*5.5)*t,.06+(h*1.95*tall)*t,-.24*s*t);ring=[o+v(q*cos(a+t*2.2),.10*s*sin(a+t*2.2)*(1-t),q*.92*sin(a+t*2.2)) for a in np.arange(n)*tau/n]
        if pr:
            for i in range(n):face(shade(c[j%3],.06),pr[i-1],pr[i],ring[i],ring[i-1])
        pr=ring
    for i in range(7):a=i*tau/7+.4;rod(v(s*1.0*cos(a),.0,s*.92*sin(a)),v(s*1.28*cos(a),-.10,s*1.2*sin(a)),.11,foot,5,.04)
    z=s*.90;B(-.02,.36,z*.94,.60,.74,.26,rgb(wall)*.86);rod(v(-.02,.72,z*.82),v(-.02,.72,z*1.09),.31,rgb(wall)*.80,9);door(-.02,.04,z*1.08+.02,.32,.60,'2a1f4d');pane(.50*s,h*.72,z*.72,.20,.24);pane(-.50*s,h*.86,z*.66,.18,.22);two and pane(.16,h*1.25,z*.50,.18,.22)
    for a,hh in((.5,.5),(2.6,.35),(3.7,.6)):rod(v(s*1.12*cos(a),0,s*1.0*sin(a)),v(s*1.2*cos(a),hh,s*1.06*sin(a)),.07,'8fe6ff',5,.01,wind=GLOW)
    ridge_(.2,h*1.6*tall,0);ridge_(-.3,h*.9,.2)
def watchhouse(wall,roof,w,h,l,foot,two):
    """Starfall: round walls, a split copper dome, a glass on the sky."""
    q=w*.50;n=11;hh=h*(1.30 if two else .86);rod((0,-.08,0),(0,.16,0),q*1.14,foot,n,q*1.10);rod((0,.14,0),(0,.14+hh,0),q,wall,n,q*.94,caps=False);rod((0,.14+hh,0),(0,.24+hh,0),q*1.10,'c98f3e',n);o=v(0,.24+hh,0)
    for a,b in((1.,.88),(.88,.58),(.58,.0)):
        for i in range(n):t,u=i*tau/n,(i+1)*tau/n;g=lambda t_,r_:o+v(r_*q*cos(t_),q*.90*(1-r_*r_)**.5,r_*q*sin(t_));face('101c2c' if i==3 else shade(roof,.07),g(t,a),g(u,a),g(u,b),g(t,b))
    for t in(3*tau/n,4*tau/n):[rod(o+v(a*q*cos(t),q*.90*(1-a*a)**.5+.02,a*q*sin(t)),o+v(b*q*cos(t),q*.90*(1-b*b)**.5+.02,b*q*sin(t)),.035,'e2b04e',4) for a,b in((1.,.88),(.88,.58),(.58,.05))]
    m=3.5*tau/n;d_=v(cos(m),0,sin(m));rod(o+Y*q*.30+d_*q*.3,o+Y*q*.95+d_*q*1.02,.085,'c98f3e',7,.12);rod(o+Y*q*.95+d_*q*1.02,o+Y*q*.975+d_*q*1.05,.10,'aef7ff',7,wind=GLOW)
    z=q*.98;door(-.22,.12,z*.95,.30,.62,'6a4428',foot);pane(.30,.66,z*.93,.24,.30);two and pane(.02,hh-.05,z*.98,.24,.28)
    # A lean-to for charts and nets
    B(-q*1.16,.34,-.04,.60,.56,.72,'8f6a48');sheet('6a7f8c',(v(-q*1.16-.38,.60,.38),v(-q*1.16-.38,.60,-.46)),(v(-q*.86,.98,.38),v(-q*.86,.98,-.46)),3,3);ridge_(0,o[1]+q*.95,0)
def pagoda(wall,roof,w,h,l,foot,two):
    """Sky: two light roofs with turned-up corners, paper windows, a bell."""
    B(0,.04,0,w+.36,.18,l+.36,foot);B(0,.16,0,w+.18,.10,l+.18,'fff0de');y=.20
    for k,(s,hh) in enumerate(((1.,h*.86),(.62,h*.62),(.40,h*.46))[:3 if two else 2]):
        a,b=w*s*.5,l*s*.5;B(0,y+hh/2,0,a*1.84,hh,b*1.84,wall)
        for p in(-1,1):
            for q in(-1,1):rod(v(p*a,y,q*b),v(p*a,y+hh,q*b),.05,'a8643c',5)
        top=y+hh;e=.34*(.72+.28*s);last=k==(2 if two else 1);u,t=(a+e,b+e),((a*.10,.02) if last else (a*.66,b*.66));rise=.52*l if last else .36
        C_=lambda p,q,f:v(p*(u[0]*(1-f)+t[0]*f),top-.04+rise*f**1.45+.20*(1-f)**3*(abs(p)*abs(q)),q*(u[1]*(1-f)+t[1]*f))
        for sd in range(4):
            for i in range(4):
                i0,i1=-1+i*.5,-1+(i+1)*.5
                for f0,f1,kk in((0,.38,1.06),(.38,.72,.97),(.72,1.,.90)):
                    g=(lambda i_,f:C_(i_,1,f)) if sd==0 else (lambda i_,f:C_(1,-i_,f)) if sd==1 else (lambda i_,f:C_(-i_,-1,f)) if sd==2 else (lambda i_,f:C_(-1,i_,f));face(shade(roof,.05)*kk,g(i0,f0),g(i1,f0),g(i1,f1),g(i0,f1))
        for p in(-1,1):
            for q in(-1,1):P_=[C_(p,q,f)+Y*.02 for f in(0,.38,.72,1.)];[rod(m0,m1,.032,'f0c050',4,caps=False) for m0,m1 in zip(P_,P_[1:])];rod(P_[0],P_[0]+v(p*.10,.14,q*.10),.03,'f0c050',4,.005)
        if k==0:door(-w*.20,.20,l/2+.02,.34,.60,'a8643c');pane(w*.22,.66,l/2+.01,.36,.34)
        elif k==1:pane(0,y+hh*.5,b*.92+.01,.26,.24)
        y=top+rise*(.62 if not last else 1.)
    rod(v(0,y-.05,0),v(0,y+.30,0),.045,'f0c050',5,.01);lump(v(0,y+.08,0),(.09,.07,.09),'f0c050',7);ridge_(0,y+.32,0);ridge_(w*.5,.2+h*.95,l*.3)
def house(wall='efdcb6',roof='d5553a',w=1.7,h=1.,l=1.3,foot='8f8579',beam=WOOD,smk=True,awn=None,two=False):
    """Every sea builds in its own way; the door always looks at the reader."""
    z=W.sea
    if z in(2,5):crooked(wall,roof,w,h,l,foot,beam,smk,two)
    elif z==3:k=len(geo.colors);logs(wall,roof,w,h,l,foot,smk,two,awn);crafted(k)
    elif z==4:kiln(wall,roof,w,h,l,foot,smk,two,awn)
    elif z==6:whitehouse(wall,roof,w,h,l,foot,two)
    elif z==7:shellhouse(wall,roof,w,h,l,foot,two)
    elif z==8:watchhouse(wall,roof,w,h,l,foot,two)
    elif z==9:pagoda(wall,roof,w,h,l,foot,two)
    else:plaster(wall,roof,w,h,l,foot,beam,smk,awn,two)
def awning(x,y,z,w,o,c):
    n=6
    for i in range(n):a=x-w/2+w*i/n;face(c if i%2 else 'fff3d8',v(a,y,z),v(a+w/n,y,z),v(a+w/n,y-.22,z+o),v(a,y-.22,z+o),wind=8)
    for q in(-1,1):rod(v(x+q*w*.47,0,z+o*.96),v(x+q*w*.47,y-.2,z+o*.96),.03,WOOD,5)
def stall(c='e2453a',goods=('ff9a3a','8fbf3a','e2453a')):
    B(0,.24,.1,1.1,.40,.44,PLANK);awning(0,1.02,-.25,1.25,.72,c)
    for q in(-1,1):rod(v(q*.58,0,-.25),v(q*.58,1.02,-.25),.03,WOOD,5)
    for i in range(6):lump(v(-.42+.17*i,.48,.02+.12*(i%2)),(.08,.08,.08),goods[i%len(goods)],7)
def roundhut(wall='d9a066',roof='e0b45a',s=1.,stilts=0.):
    for i in range(10):
        a,b=i*tau/10,(i+1)*tau/10;p=lambda t,q,y:v(q*cos(t)*s,y,q*sin(t)*s)
        face(shade(wall,.06),p(a,.52,stilts),p(b,.52,stilts),p(b,.52,stilts+.62*s),p(a,.52,stilts+.62*s))
        for (q0,y0),(q1,y1),k in(((.80,.50),(.46,.92),.86),((.50,.88),(.03,1.42),1.06)):face(rgb(roof)*k*r(.92,1.08),p(a,q0,stilts+y0*s),p(b,q0,stilts+y0*s),p(b,q1,stilts+y1*s),p(a,q1,stilts+y1*s))
    B(0,stilts+.26*s,.52*s,.26*s,.50*s,.05,'3a2418');pane(.30*s,stilts+.36*s,.45*s,.14,.16)
    if stilts:
        B(0,stilts-.04,.12,1.5*s,.08,1.5*s,PLANK)
        for q in(-1,1):
            for t in(-1,1):rod(v(q*.62*s,-.5,.12+t*.62*s),v(q*.62*s,stilts,.12+t*.62*s),.06,WOOD,5)
def lampost(x,d,h=1.15,c='ffc45a',reach=1.5,y=None):
    y=G(x,d) if y is None else y;k=len(geo.colors);rod(v(x,y-.1,-d),v(x,y+h,-d),.045,DARK,5);B(x,y+h+.02,-d,.22,.05,.22,DARK);rod(v(x,y+h+.05,-d),v(x,y+h+.25,-d),.085,c,6,.10,wind=GLOW);rod(v(x,y+h+.25,-d),v(x,y+h+.38,-d),.16,DARK,6,.02);glowing(x,d,y+h,reach);crafted(k)
def torch(x,d,c='ffb04a',h=.95):
    """An iron basket on a pole."""
    y=G(x,d);rod(v(x,y-.1,-d),v(x,y+h-.06,-d),.05,WOOD,5,.06);rod(v(x,y+h-.10,-d),v(x,y+h-.04,-d),.09,DARK,7);rod(v(x,y+h-.04,-d),v(x,y+h+.09,-d),.07,'3a3034',7,.125,caps=False);rod(v(x,y+h-.02,-d),v(x,y+h+.07,-d),.10,c,7,wind=GLOW)
    for i in range(4):a=i*pi/2+.5;rod(v(x+.10*cos(a),y+h,-d+.10*sin(a)),v(x+.14*cos(a),y+h+.15,-d+.14*sin(a)),.014,DARK,3,caps=False)
    flame(x,y+h+.07,-d,.30);glowing(x,d,y+h+.1,1.5)
def fire_(x,d):
    y=G(x,d)
    for i in range(7):a=i*tau/7;lump(v(x+.24*cos(a),y+.04,-d+.24*sin(a)),(.08,.07,.08),'7a7078',7)
    for i in range(4):a=i*1.6;rod(v(x+.20*cos(a),y+.02,-d+.20*sin(a)),v(x-.06*cos(a),y+.16,-d-.06*sin(a)),.045,'4a2c1c',5)
    rod(v(x,y+.01,-d),v(x,y+.07,-d),.15,'ff8a2a',7,.10,wind=GLOW);flame(x,y+.08,-d,.34);glowing(x,d,y+.3,1.6);D['smoke'].append([x,y+.45,-d,.30])
def fence(path,c='a5713f',h=.34):
    P=shore.dense(path,.46);P=[v(x,G(x,d),-d) for x,d in P]
    for p in P:rod(p-Y*.05,p+Y*h,.035,c,4)
    for a,b in zip(P,P[1:]):
        for t in(.45,.85):rod(a+Y*h*t,b+Y*h*t,.02,c,3,caps=False)
def stairs(x,d,x2,d2,w=.62,c='d8cbb2',y=None,y2=None):
    """Steps from a low point up to a high one."""
    a=v(x,G(x,d) if y is None else y,-d);b=v(x2,G(x2,d2) if y2 is None else y2,-d2);n=max(3,int((b[1]-a[1])/.15));yaw=atan2(b[0]-a[0],-(b[2]-a[2]))
    for i in range(n):
        p=a+(b-a)*(i+.5)/n
        with geo.at((p[0],0,p[2]),yaw):B(0,p[1]*.5+.04,0,w,p[1]+.08,.34,shade(c,.07))
def bridge(x,d,x2,d2,w=.55,sag=.22,y=None,y2=None,posts=True):
    a=v(x,(G(x,d) if y is None else y)+.05,-d);b=v(x2,(G(x2,d2) if y2 is None else y2)+.05,-d2);ln=np.linalg.norm(b-a);n=int(ln/.21);yaw=atan2(b[2]-a[2],b[0]-a[0]);f=lambda t:a+(b-a)*t-Y*4*sag*t*(1-t);e=v(-sin(yaw),0,cos(yaw))
    for i in range(n):
        p=f((i+.5)/n)
        with geo.at(tuple(p),yaw):B(0,0,0,.17,.06,w,(PLANK,'96643a','a5713f')[i%3])
    for s in(-1,1):
        Q=[f(t)+e*s*w*.5+Y*.36 for t in np.linspace(0,1,7)]
        for p,q in zip(Q,Q[1:]):rod(p,q,.022,ROPE,3,caps=False)
        for t in((0,.33,.67,1) if posts else(0,1)):p=f(t)+e*s*w*.5;rod(p-Y*.15,p+Y*.42,.04,WOOD,4)
def boat(x,d,yaw=.4,s=.5,y=None):
    with at(x,d,G(x,d)+.02 if y is None else y,yaw,s):skiff()
def netrack(x,d,yaw=0):
    with at(x,d,G(x,d),yaw):
        for q in(-1,1):rod(v(q*.5,0,0),v(q*.5,.72,0),.035,WOOD,4)
        rod(v(-.55,.70,0),v(.55,.70,0),.03,WOOD,4)
        for i in range(6):rod(v(-.45+.18*i,.69,0),v(-.45+.18*i+.05,.12,.10),.013,'d8c7a0',3,caps=False,wind=10)
        for k in range(3):rod(v(-.46,.55-.17*k,.02+.03*k),v(.50,.55-.17*k,.02+.03*k),.012,'d8c7a0',3,caps=False,wind=10)
def kegs(x,d,k=3):
    for i in range(k):q=(x+.34*cos(i*2.2),d+.26*sin(i*2.2));barrel(q[0],-q[1],y=G(*q),s=r(.17,.21))
def boxes(x,d,k=2):
    for i in range(k):q=(x+.42*(i%2)-.05*i,d+.36*(i//2)+.1*(i%2));part(crate,q[0],q[1],r(-.5,.5),r(.36,.5))
def chest(x,d,s=.5,yaw=0.):part(treasure,x,d,yaw,s)
def pennant(x,d,h,c,c2=None):flagpole(x,-d,G(x,d),h,c,c2);perch((x,d,G(x,d)+h+.1))
def flowers(x,d,q,k,cs):
    for i in range(k):a=r(0,tau);t=q*np.sqrt(r(0,1));px,pd=x+cos(a)*t,d+sin(a)*t;lump(v(px,G(px,pd)+.05,-pd),(.09,.08,.09),cs[i%len(cs)],6)
def bushes(ps,c=('4c9a3a','6cb23f'),s=.4):
    for x,d in ps:bush(x,d,G(x,d)-.02,s*r(.8,1.2),c)
def trees(fn,ps,s=1.,**k):
    for x,d in ps:fn(x,d,G(x,d)-.04,s*r(.88,1.12),**k)
def foot(k,s=.36,c=None,tall=1.):
    """Stones and pools where the land meets the water. Never outside the shore by more than a hand."""
    E=np.concatenate(rim(shore.field(D['shape'],D.get('cut',()),.08,0.),D['shape'],.3));E=E[W.rng.permutation(len(E))]
    n=0
    for x,d in E:
        if n>=k:break
        if abs(x)<1.5 and d<0 and D['pier']:continue
        rock(x,d,s*r(.55,1.25),c,tall=tall*r(.8,1.25));n+=1
        if n%2:rock(x+r(-.4,.4),d+r(-.3,.3),s*r(.3,.5),c)
def pier(kind='boats',c='ffc45a'):
    """Fills the water that combat.gd keeps clear in front of the landing."""
    R=D['r'];D['pier']=1;z0,z1=R-.55,R+(2.75 if kind!='deck' else 2.2)
    if kind=='bar':D['lobes'].append([0,-(R+1.35),1.2]);land([(0,-(R-.5),1.15),(0,-(R+.5),1.1),(.05,-(R+1.35),1.15)],.13,seed=3,sand=True);boat(.1,-(R+1.2),1.3,.42);rock(-.8,-(R+1.9),.3);return
    if kind=='rocks':
        for x,d,q,h in((-.62,-(R+.95),.62,1.0),(.55,-(R+1.5),.72,1.5),(-.45,-(R+2.1),.55,.8)):also(x,d,q);spire(x,d,q,h,None,3);rock(x+q*.7,d-q*.5,q*.5)
        return
    n=int((z1-z0)/.24)
    for i in range(n):z=z0+(z1-z0)*(i+.5)/n;B(r(-.02,.02),.34,z,.92+r(-.05,.05),.08,.21,(PLANK,'96643a','a5713f')[i%3])
    for s in(-1,1):
        for z in np.linspace(z0+.4,z1-.1,4):rod(v(s*.46,-.4,z),v(s*.46,.66,z),.07,WOOD,6)
    if kind=='deck':[B(-1.25+.25*i+.125+r(-.01,.01),.34+r(-.008,.008),R+1.75,.235,.08,1.3+r(-.07,.07),('a5713f','96643a','b98149','8d5c36')[int(W.rng.integers(4))]) for i in range(10)];[B(0,.27,R+1.75+q,2.45,.08,.10,WOOD) for q in(-.45,.45)];[rod(v(s*1.18,.34,R+q),v(s*1.18,.62,R+q),.055,WOOD,5) for s in(-1,1) for q in(1.2,2.3)];[rod(v(s*1.15,-.4,R+q),v(s*1.15,.36,R+q),.07,WOOD,5) for s in(-1,1) for q in(1.2,2.3)];kegs_at=[(-.9,2.05),(.95,1.35)];[barrel(x,R+z,y=.38,s=.17) for x,z in kegs_at];lampost(1.05,-(R+2.2),.9,c,1.6,y=.36);rod(v(-.75,.38,R+1.5),v(-1.15,.95,R+2.7),.018,PLANK,4,.008);D['folk'].append({'role':'hand','dress':D['dress'][0],'work':'idle','face':pi/2,'path':[[-.72,round(R+1.6,2),.38]]})
    else:
        lampost(.40,-(z1-.12),.9,c,1.6,y=.36)
        for q,z,yaw in((-1,R+1.35,1.5),(1,R+1.75,1.66)):
            with geo.at((q*.98,.02,z),yaw,.52):skiff()
def aglow(k):
    """Glass of the older kits gets light of its own."""
    for m in range(k,len(geo.colors)):
        if geo.colors[m][:3] in(b'\xff\xe4\x89',b'\xff\xce\x64',b'\xff\xe4\x85'):geo.colors[m]=bytes(int(q*.86) for q in geo.colors[m][:3])+bytes([GLOW])
def beacon(x,d):
    """Every sea builds the light of its harbour in its own way."""
    y=G(x,d);z=W.sea;t=0.
    def burn(h,q,c,k=9):
        if z in(3,9,2):rod(v(x+t,h,-d),v(x+t,h+q*2,-d),q,c,k,q*.8,wind=GLOW)
        else:rod(v(x+t,h,-d),v(x+t,h+.10,-d),q*1.1,c,k,q*.9,wind=GLOW);flame(x+t,h+.08,-d,q*1.9)
    if z==0:k=len(geo.colors);part(lighthouse,x,d,0,.50);aglow(k);t=0.;top=y+2.9
    elif z==1: # a watchtower of trunks
        for a in np.arange(4)*pi/2+.78:rod(v(x+.62*cos(a),y-.1,-d+.62*sin(a)),v(x+.36*cos(a),y+2.4,-d+.36*sin(a)),.08,WOOD,5)
        for k in(.7,1.5):[rod(v(x+.55*cos(a),y+k,-d+.55*sin(a)),v(x+.5*cos(a+pi/2),y+k+.5,-d+.5*sin(a+pi/2)),.04,WOOD,4) for a in np.arange(4)*pi/2+.78]
        B(x,y+2.42,-d,1.15,.10,1.15,PLANK)
        for a in np.arange(4)*pi/2+.78:rod(v(x+.62*cos(a),y+2.4,-d+.62*sin(a)),v(x+.62*cos(a),y+3.2,-d+.62*sin(a)),.04,WOOD,4)
        burn(y+2.5,.17,'ff9a2e');n=4;[face(shade('a98b4a',.08),v(x+.95*cos(a),y+3.15,-d+.95*sin(a)),v(x+.95*cos(a+pi/2),y+3.15,-d+.95*sin(a+pi/2)),v(x,y+3.85,-d)) for a in np.arange(4)*pi/2+.78];top=y+2.7
    elif z in(2,5): # grey stone, whole or leaning
        t=0. if z==2 else .42
        for k in range(5):
            if z==5 and k==4:continue
            rod(v(x+t*k/5,y+.55*k-.05,-d),v(x+t*(k+1)/5,y+.55*(k+1),-d),.60-.06*k,shade(('5d6684','747e9e') [k%2] if z==2 else ('6d766f','879186')[k%2],.05),9,.56-.06*k,caps=False)
        h=y+(2.75 if z==2 else 2.2);rod(v(x+t,h,-d),v(x+t,h+.14,-d),.52,DARK,9);burn(h+.14,.22,'ffd27a' if z==2 else '8dffb0')
        if z==2:rod(v(x,h+.6,-d),v(x,h+1.,-d),.46,'39435f',9,.03)
        else:[B(x+t+.42*cos(a),h+.24,-d+.42*sin(a),.18,r(.2,.45),.18,'6d766f') for a in(.4,2.6,4.)]
        pane(x+t*.4,y+1.15,-d+.50,.18,.30);top=h+.4
    elif z==3: # ice blocks with a blue band
        for k in range(5):rod(v(x,y+.52*k-.05,-d),v(x,y+.52*(k+1),-d),.60-.05*k,('eef9ff','6fc3ea')[k%2],8,.58-.05*k,caps=False)
        rod(v(x,y+2.6,-d),v(x,y+2.72,-d),.52,'4a6478',8);burn(y+2.72,.24,'ffe08a');rod(v(x,y+3.2,-d),v(x,y+3.6,-d),.46,'f7fcff',8,.03);top=y+2.95
    elif z==4: # an iron basket of coals on basalt
        for i,(a,q) in enumerate(((0.,0.),(.6,.34),(1.9,.34),(3.1,.34),(4.3,.34),(5.4,.34))):rod(v(x+q*cos(a),y-.1,-d+q*sin(a)),v(x+q*cos(a),y+(2.2 if i==0 else r(1.2,2.0)),-d+q*sin(a)),.24,shade('4a3a44',.1),6)
        rod(v(x,y+2.2,-d),v(x,y+2.5,-d),.22,DARK,7,.46);burn(y+2.42,.30,'ff8a2a',7);top=y+2.8
    elif z==9: # a slim white column that carries a small sun in a ring
        rod(v(x,y-.1,-d),v(x,y+.3,-d),.62,'e9dccb',10,.56);rod(v(x,y+.3,-d),v(x,y+2.2,-d),.26,'fff6e8',8,.20)
        for h in(.34,2.2):rod(v(x,y+h,-d),v(x,y+h+.12,-d),.40,'e2b04e',10)
        for i in range(14):a,b=i*tau/14,(i+1)*tau/14;rod(v(x+.66*cos(a),y+3.0+.66*sin(a),-d),v(x+.66*cos(b),y+3.0+.66*sin(b),-d),.07,'f0c050',5,caps=False)
        burn(y+2.72,.28,'ffe7a0');top=y+3.0
    elif z==10: # a match, burning from top to bottom for as long as anyone remembers
        T.match((x,y-.2,-d),(x+.14,y+3.1,-d),.15,True);[T.match((x+q,y-.2,-d+.25*abs(q)),(x+.08+q*.3,y+1.3,-d),.07) for q in(-.7,.6)];top=y+3.4;t=.14
    elif z==11: # a quill left in its inkwell; the drop at the nib still shines
        P_.inkpot(x,d,y-.1,.62);top=y+2.7;t=.0;lump(v(x+.1,y+.95,-d+.5),(.13,.17,.13),'9fd0ff',8)
        for m in range(len(geo.colors)-1,-1,-1):
            if tuple(geo.colors[m][:3])!=(0x9f,0xd0,0xff) and abs(int(geo.colors[m][2])-0xff)>24:break
            geo.colors[m]=b'\x9f\xd0\xff'+bytes([GLOW])
        glowing(x,d-.4,y+1.,1.6)
    elif z==8:part(lambda:dome(0,0,0,.92),x,d);top=y+2.2;glowing(x+.1,d-1.3,y+2.1,1.8)
    else: # abyss: a floating shard held by a ring of claws
        for a in np.arange(3)*tau/3+.5:rod(v(x+.55*cos(a),y-.1,-d+.55*sin(a)),v(x+.62*cos(a),y+1.3,-d+.62*sin(a)),.19,'4a3a86',5,.14,caps=False);rod(v(x+.62*cos(a),y+1.3,-d+.62*sin(a)),v(x+.18*cos(a),y+2.2,-d+.18*sin(a)),.14,'5a48a0',5,.02,caps=False)
        for q in(-1,1):rod(v(x,y+2.5,-d),v(x,y+2.5+q*.62,-d),.34,'8fe6ff',6,.01,wind=GLOW)
        top=y+2.5
    D['light']=[round(x+t,2),round(-d,2),round(top,2)];perch((x+t,d,top+.7))
def cone(x,d,r0,h):
    """A small cone with a burning mouth."""
    CONES.append((x,d,r0,h));n=16;a=np.arange(n)*tau/n;pr=None
    for k,(w,y) in enumerate(((1.,.0),(.8,h*.22),(.58,h*.55),(.38,h),(.29,h*.95),(0,h*.9))):
        q=[v(x+r0*w*(1+.08*sin(5*t))*cos(t),y+(r(-.06,.06) if 0<k<4 else 0),-d-r0*w*(1+.08*sin(5*t))*sin(t)) for t in a]
        if pr:
            for i in range(n):hot=False;face('ff8a22' if hot else shade(('3b2d33','4a353c','2f2530')[i%3],.1),pr[i-1],pr[i],q[i],q[i-1],wind=LAVA if hot else 0)
        pr=q
    meltpool(x,d,r0*.30,h*.97);D['smoke'].append([x,h*.95,-d,.85]);glowing(x,d,h*.9,1.6)
STILL=140
def meltpool(x,d,q,y):
    """A lake of fire: bright in the middle, skinned over at the shore. Red carries the heat."""
    n=24;a=np.arange(n)*tau/n;f=lambda w,i:v(x+q*w*(1+.07*sin(3*a[i])+.05*sin(5*a[i]+1))*cos(a[i]),y+.05*(w>.97),-d-q*w*(1+.07*sin(3*a[i])+.05*sin(5*a[i]+1))*sin(a[i]));P=((1.,5),(.84,60),(.55,125),(.0,175))
    for (w,h),(u,k) in zip(P,P[1:]):
        for i in range(n):N.vface([f(w,i-1),f(w,i),f(u,i),f(u,i-1)],[(h,0,0),(h,0,0),(k,0,0),(k,0,0)],LAVA)
    for i in range(11):t=i*2.4;e=q*(.96 if i%3 else .52)*r(.9,1.06);rock(x+e*cos(t),d+e*sin(t),r(.13,.26),'2c1e22',y=y-.10,wet=False)
def pool(x,d,q,y,c='39c9c4',edge='c9f6ee',code=STILL,wob=.06):
    n=22;a=np.arange(n)*tau/n;f=lambda w,i:v(x+q*w*(1+wob*sin(3*a[i])+wob*.5*sin(5*a[i]+1))*cos(a[i]),y,-d-q*w*(1+wob*sin(3*a[i])+wob*.5*sin(5*a[i]+1))*sin(a[i]))
    for i in range(n):face(edge,f(1,i-1),f(1,i),f(.84,i),f(.84,i-1),wind=code);face(c,f(.84,i-1),f(.84,i),v(x,y,-d),wind=code)
def fall(path,wide,code=FALL,splash=True,**k):
    """Water, or melt, from a spring over every edge down to the end of the path. Mist and a ring of foam where it lands."""
    L=run(path,wide,G,code,**k)
    for p in L:
        q=float(np.max(wide))
        if code==FALL:
            if splash:
                for a in(-1,1):rock(p[0]+a*q*.72,-p[2]-.10,q*.26,y=p[1]-.08,wet=False)
            D['smoke'].append([round(float(p[0]),2),round(float(p[1])+.10,2),round(float(p[2])+.08,2),round(q*.85,2),1])
        else:glowing(p[0],-p[2],p[1]+.3,1.5)
    return L
def cliff(cs,h,y=0.,**k):return land(cs,h,True,y,**k)
# ------------------------------------------------------------------ landmarks, one for each sea
def turtle():
    """Coral: a sea turtle that slept so long that palms grew on it. Its head is a mesh of its own, and it still breathes."""
    base([(0,0,2.5),(2.95,-.75,.85)],.16,seed=2,wob=.03);N.turtle();D['turtle']=[1.95,.34,.50,-.24]
    for x,d,s in((-.3,.35,1.0),(.45,.05,.8),(-.75,-.15,.65)):palm(x,d,1.58,s)
    bushes_=[(-.1,-.35,.20),(.85,.35,.17),(-1.,.45,.2)];[bush(x,d,1.52,q) for x,d,q in bushes_];part(treasure,.20,-.60,.3,.30,y=1.50)
    D['perch']=[[-.9,1.45,.9],[1.2,1.3,.6],[0,1.5,.9]]
def ziggurat(x,d,y,s=1.):
    """Jungle: a stepped pyramid with a burning altar."""
    with at(x,d,y,0,s):
        for i in range(5):
            w=3.5-.62*i;B(0,.24+.48*i,0,w,.48,w*.86,('a59a78','988c6a')[i%2]);B(0,.47+.48*i,0,w+.08,.07,w*.86+.08,'7f9b45')
        for i in range(12):B(0,.10+.20*i,1.72-.125*i,.78,.22,.20,'d6caa0')
        for q in(-1,1):B(q*.50,1.22,1.05,.16,2.5,.20,'8c8060');lump(v(q*.50,.35,1.85),(.22,.30,.22),'b8ac84',10)
        for q in(-1,1):
            for t in(-1,1):B(q*.40,2.72,t*.28,.13,.64,.13,'a59a78')
        [B(q*.40,3.02,0,.26,.13,.86,'8c8060') for q in(-1,1)];B(0,3.03,-.34,.6,.13,.2,'8c8060');rod((0,2.38,0),(0,2.56,0),.18,DARK,8,.26);rod((0,2.52,0),(0,2.60,0),.22,'ff9a2e',8,wind=GLOW);flame(0,2.58,0,.46)
    glowing(x,d,y+2.6*s,2.6);perch((x-.4,d,y+3.15*s),(x+.4,d,y+3.15*s))
def stormspire(x,d,y,s=1.):
    """Storm: a cracked tower that drinks lightning."""
    with at(x,d,y,0,s):
        for k in range(6):
            a,b=k/6,(k+1)/6;rod(v(.10*sin(k),4.2*a,0),v(.10*sin(k+1),4.2*b,0),1.02-.42*a,shade(('5d6684','6b7494')[k%2],.05),9,1.02-.42*b,caps=False)
        for k in(1,3,5):rod(v(.10*sin(k),.7*k,0),v(.10*sin(k),.7*k+.14,0),1.10-.07*k,'8b93ae',9,1.10-.07*k)
        rod(v(0,4.18,0),v(0,4.42,0),.86,'8b93ae',9,.92)
        for i in range(7):
            if i not in(1,2):a=i*tau/7;B(.78*cos(a),4.58,.78*sin(a),.26,.34,.26,'6b7494')
        rod(v(0,4.4,0),v(0,6.0,0),.07,'c99a4a',6,.03);lump(v(0,5.05,0),(.42,.42,.42),'9fe0ff',14)
        for m in range(len(geo.colors)-3*26,len(geo.colors)):
            if tuple(geo.colors[m][:3])==(159,224,255):geo.colors[m]=geo.colors[m][:3]+bytes([GLOW])
        for q in range(3):a=q*tau/3+.4;rod(v(.62*cos(a),4.4,.62*sin(a)),v(.34*cos(a),5.5,.34*sin(a)),.05,'c99a4a',5,.03)
        for t,h in((.4,1.6),(-.5,2.9)):pane(t*.6,h,.78-.08*h*.5,.20,.34)
        B(0,.5,.98,.46,.9,.12,'2c3040')
    glowing(x,d,y+5.*s,3.);perch((x+.8,d,y+4.8*s))
def icebound(x,d,y,s=1.):
    """Ice: a galleon the frost has kept."""
    put('ship1',x,d,y+.35,-.5,.62*s,.10,.16,tint='bfe4f7')
    for a,b,h,q in((-1.5,.5,2.2,.8),(1.6,-.2,1.7,.75),(.5,1.1,2.8,.9),(-.4,-1.0,.9,.7),(-2.2,-.5,1.1,.6)):berg(x+a*s,d+b*s,q*s,y+h*s,a)
    glowing(x+.4,d-.7,y+1.,1.6)
def caldera():pass
def rotunda(x,d,y,s=1.,ruin=True):
    """Temple: a round hall open to the sky, water in the middle."""
    n=10
    with at(x,d,y,0,s):
        for q,h,c in((2.35,.14,'ece2c6'),(2.12,.28,'f6edd8'),(1.90,.40,'fff6e2')):rod(v(0,-.2,0),v(0,h,0),q,c,20,q)
        for i in range(n):
            a=i*tau/n+.31;br=ruin and i in(7,8);column(1.68*cos(a),1.68*sin(a),.38,1.0 if br else 1.75,.15,broken=br)
    N.ringbeam(x,d,y+2.28*s,s,(13,17))
    N.fallen(x+.35*s,d-1.9*s,y+.40*s,.9*s,3);N.fallen(x-1.05*s,d-1.75*s,y+.30*s,.6*s,9)
    pool(x,d,1.18*s,y+.44*s,'35c6e0','e8fbff');crystal(x,d,y+.42*s,.42*s,'8ff4ff',4);glowing(x,d,y+1.1*s,2.4);perch((x-1.6*s,d,y+2.7*s),(x+1.6*s,d,y+2.7*s))
def eye(x,d,y,s=1.):
    """Abyss: shards that lean over a hole with no floor. One hangs in the air."""
    N.maw(x,d,y,s)
    for i in range(9):
        a=i*tau/9+.2;h=1.3+1.7*(.5+.5*sin(a+.6));h*=.62 if sin(a)<-.1 else 1.;p=v(x+1.80*s*cos(a),y-.1,-d-1.80*s*sin(a));t=v(x+1.20*s*cos(a),y+h*s,-d-1.20*s*sin(a));m=(p+t)*.5+v(cos(a),0,-sin(a))*.28*s
        rod(p,m,.34*s,shade('4a3a86',.10),5,.26*s,caps=False);rod(m,t,.26*s,shade('5a48a0',.10),5,.02,caps=False)
    c=v(x,y+1.9*s,-d)
    for q,h in((-1,.55),(1,.95)):
        for i in range(6):a,b=i*tau/6,(i+1)*tau/6;face(rgb('ff7ad8')*[.7,.9,1.1,1.,.85,.75][i],c+v(.36*cos(a),0,.36*sin(a))*s,c+v(.36*cos(b),0,.36*sin(b))*s,c+Y*q*h*s,wind=GLOW)
    glowing(x,d,y+1.8*s,3.)
# ------------------------------------------------------------------ one set per sea
def coral(k):
    S='d9a877';FL=('ff7fa8','ffd84a','fff6e8');P=lambda ps,s=1.1:trees(palm,ps,s)
    if k=='port': # a horseshoe harbour
        base([(0,0,3.7),(-3.5,-1.3,2.1),(-5.4,-2.6,1.35),(3.6,-.9,2.1),(5.1,-2.7,1.3)],.55,seed=2,paths=[[(0,-3.4),(0,-.4),(-1.6,.6)],[(0,-.4),(2.2,.2),(3.8,-1.)],[(-1.,-.6),(-3.4,-1.),(-5.,-2.2)]])
        cliff([(-.6,2.,1.7),(1.1,2.2,1.2)],1.5);beacon(-5.5,-2.5)
        part(house,-1.7,.5,.2,1.05,roof='d5553a',awn='e2453a');part(house,2.3,.5,-.25,1.,roof='2b8fa0',two=True,smk=False);part(house,4.,-.7,-.4,.8,roof='e0a33c');part(stall,-.9,-1.9,.2,.9)
        P([(-.8,2.3),(.7,2.6),(1.5,1.9),(-3.9,-.2),(-2.6,1.5),(5.4,-2.4),(4.6,-3.1)]);pier('boats');boat(-3.5,-2.6,2.4);netrack(3.7,-2.3,-.3);kegs(1.1,-2.5);boxes(-1.6,-2.6,3);lampost(-.8,-2.9);lampost(3.2,-1.6);pennant(.2,1.6,1.6,'e2453a','fff3d8')
        who('woman',[(-1.9,-.4),(-.6,-1.2),(0,-3.)],dress=3);who('porter',[(2.,-.5),(0,-.6),(0,-3.1)],dress=0);who('hand',[(-2.8,-1.8)],'hammer',2,face=-1.2);who('lookout',[(5.,-2.9)],'spy',5,face=.6);bushes([(-4.1,-1.7),(1.,1.),(3.3,.7)]);flowers(-.2,.4,1.2,8,FL);foot(8,.4,S)
    elif k=='village': # a mill hill with a long sandy tail
        base([(0,0,3.6),(3.7,1.,1.7),(5.7,1.7,1.15),(7.3,1.8,.8)],.5,seed=5,paths=[[(0,-3.2),(0,-1.),(-1.5,.4)],[(0,-1.),(2.,.2),(5.6,1.6)]])
        cliff([(-1.5,1.5,1.7)],1.1,seed=1);k_=len(geo.colors);part(windmill,-1.6,1.6,.35,.72);aglow(k_);y=G(-1.6,1.6)
        put('rotor',-1.6-1.36*.72*sin(.35),1.6-1.36*.72*cos(.35),y+2.77*.72,-.35,.72)
        perch((-1.6,1.6,y+3.1));part(house,1.2,1.,-.2,1.,roof='2b8fa0',awn='2f8fc4');part(house,-2.2,-1.1,.4,.85,roof='d5553a');P([(3.3,1.5),(4.4,.9),(5.9,2.),(7.2,1.9),(.2,2.9),(2.5,-1.4)])
        pier('deck');boat(5.,.6,.5);boat(6.6,1.2,-.3,.42);netrack(3.6,-.2,.2);stairs(-.6,-.1,-1.,.6);fence([(.1,-1.8),(1.6,-1.6),(2.4,-.6)]);boxes(.9,-2.4);lampost(-.7,-2.5);lampost(4.3,1.5);fire_(6.,1.4)
        who('woman',[(1.,.1),(0,-1.),(0,-3.)],dress=3);who('hand',[(-2.,-1.9),(0,-1.2),(2.4,.3),(5.5,1.4)],dress=4);flowers(1.8,-.4,1.1,8,FL);foot(7,.36,S)
    elif k=='lagoon': # an atoll
        cs=[(0,0,4.4)];D['cut']=[(0,.35,2.75)];base(cs,.42,seed=3,cut=D['cut'],wob=.12);pool(0,.35,3.0,.055,'2fc4c0','a8f0e0');skerry(-5.6,1.4,.75);skerry(4.9,2.9,.65)
        land([(.4,.7,.75)],.35,seed=2,y=0);palm(.5,.8,.34,1.);chest(.2,.35,.36,.3);P([(-3.4,1.5),(-2.6,2.7),(-1.1,3.6),(1.,3.7),(3.3,1.8),(3.6,.2),(-3.7,-.3),(-5.6,1.5),(4.9,3.)])
        with at(-2.0,-.4,.0,.35):roundhut(stilts=.5,s=1.0)
        with at(1.9,-.7,.0,-.3):roundhut('cf9a5a','cf5a3c',.9,.45)
        bridge(-1.6,-1.15,-.9,-2.9,y=.45);bridge(1.7,-1.4,1.0,-3.0,y=.4);pier('boats');boat(2.6,-2.6,.7,.45);torch(-1.7,-3.2);torch(1.8,-3.1);boat(1.1,1.9,.3,.42,.07)
        who('woman',[(-1.2,-3.3),(0,-3.6),(1.4,-3.3)],dress=3);who('gunner',[(2.9,-1.9)],'idle',2,face=2.2);flowers(-2.8,-2.,.6,5,FL);foot(9,.36,S);perch((-2.,-.4,2.),(1.9,-.7,1.75))
    elif k=='arch':turtle();foot(4,.26,S)
    elif k=='palma': # a sandbar like a new moon
        base([(0,0,1.55),(1.6,-.75,1.),(2.6,-1.75,.62),(-1.5,-.8,.85)],.32,seed=1);P([(-.4,.4),(.4,.6),(0,-.2),(1.5,-.5),(-1.6,-.7)],1.15);chest(.9,-.7,.34,-.3);fire_(-.7,-.8);boat(1.9,-1.5,2.2,.42);foot(4,.28,S);flowers(0,.2,.8,5,FL)
    else: # the fisherman and his jetty
        base([(0,0,1.9),(-1.8,.9,.95)],.42,seed=4,paths=[[(.1,-1.5),(.1,-.4)]]);part(house,.1,.35,.1,.8,roof='2b8fa0',awn='2f8fc4');P([(-1.5,1.),(1.2,.8),(-2.1,.8)],1.05);W.jetty(.1,-1.6,0,3);netrack(1.2,-.6,-.3);kegs(-.9,-.6,2);boat(-1.2,-.4,1.2,.4);glowing(.4,-.6,.9,1.2)
        who('hand',[(.1,-.5),(.1,-1.5)],dress=4);foot(4,.3,S)
def jungle(k):
    T=lambda ps,s=1.1:trees(tree,ps,s,c=J);b=J
    if k=='port': # a hill of terraces
        base([(0,0,4.3),(3.6,1.7,2.3)],.5,seed=1,paths=[[(0,-3.9),(0,-1.6)],[(-2.8,-1.6),(2.6,-1.3)]]);cliff([(-.3,1.3,2.9),(2.9,1.7,1.7)],1.4,seed=2,paths=[[(-2.4,1.),(2.6,.9)]]);cliff([(-.6,2.3,1.75)],1.2,1.4,seed=4)
        beacon(-.7,2.5);stairs(0,-1.7,0,-.7);stairs(.8,.1,.6,.9);fall([(3.1,1.9),(3.5,1.1),(3.9,.5),(4.6,-.75)],(.34,.50,.62))
        part(house,-2.2,-1.4,.3,.95,'b98149','7f9b45',beam='4a2c1c');part(house,1.9,-1.4,-.2,.9,'a5713f','a98b4a',beam='4a2c1c',smk=False);part(roundhut,-1.9,.5,.2,.9,'8a6a45','7f9b45');part(roundhut,2.1,1.2,-.2,.95,'8a6a45','a98b4a')
        T([(-2.6,1.9),(-1.6,3.3),(.4,3.4),(1.6,2.7),(3.6,2.6),(4.9,1.6),(-3.6,-.4),(3.5,-1.2)]);pier('deck','ffb04a');torch(-.8,-3.);torch(.8,-3.);boxes(-1.5,-2.9,3);kegs(1.8,-2.8);boat(-3.,-2.6,.9)
        who('porter',[(-1.9,-2.2),(0,-2.4),(0,-3.8)],dress=18);who('woman',[(-1.6,-.3),(1.8,.4)],dress=14);who('archer',[(.3,1.7)],'idle',18,face=1.);bushes([(-1.,-1.9),(4.4,.9),(-3.9,.5),(1.1,-2.)],b);foot(9,.4)
    elif k=='village': # three knolls, one people
        base([(0,0,3.),(-3.3,1.7,2.),(3.3,1.9,2.),(0,3.8,1.7)],.45,seed=3,paths=[[(0,-2.7),(0,.3),(-3.,1.6)],[(0,.3),(3.,1.7)],[(0,.3),(0,3.6)]]);cliff([(-3.4,1.9,1.35)],1.2,seed=2);cliff([(3.4,2.1,1.35)],1.5,seed=5)
        part(roundhut,-3.4,1.9,.2,1.05,'8a6a45','7f9b45');part(roundhut,3.4,2.1,-.2,1.05,'8a6a45','a98b4a');part(roundhut,0,3.6,0,1.3,'9a7648','7f9b45');part(roundhut,-1.6,-.6,.3,.85,'8a6a45','a98b4a')
        bridge(-2.5,2.1,-.5,2.9,sag=.25,y=1.2,y2=1.0);bridge(2.5,2.3,.5,2.9,sag=.25,y=1.5,y2=1.0);rod(v(-.5,.4,-2.9),v(-.5,1.1,-2.9),.09,WOOD,5);rod(v(.5,.4,-2.9),v(.5,1.1,-2.9),.09,WOOD,5);fire_(0,.6);torch(-.7,-2.1);torch(.7,-2.1)
        for x,d in((1.5,-.2),):
            y=G(x,d);[lump(v(x,y+.35+.52*i,-d),(.30,.30,.28),('b5503a','d8a24a','4f8a5a')[i],10) for i in range(3)];[lump(v(x+.12*s,y+.92,-d+.26),(.06,.08,.04),'fff3d8',6) for s in(-1,1)]
        T([(-4.6,1.4),(-4.,3.1),(-1.3,4.5),(1.4,4.6),(4.6,1.5),(4.2,3.2),(-1.9,.9),(2.,.8)]);pier('boats','ffb04a');boat(2.1,-1.6,.4,.45)
        who('hand',[(-1.3,-1.2),(0,.0),(2.4,1.2)],dress=14);who('woman',[(0,2.9),(0,1.3)],dress=18);who('gunner',[(.7,.4)],'cheer',18,face=2.8);foot(9,.4)
    elif k=='lagoon': # the pyramid
        base([(0,0,4.),(-3.4,2.3,1.5),(3.9,-.6,1.3)],.5,seed=4,paths=[[(0,-3.7),(0,-1.2)]]);ziggurat(0,1.2,.5,1.05);T([(-3.3,.9),(-3.8,2.6),(-2.6,3.1),(2.8,2.3),(3.6,-.2),(-2.9,-1.4),(2.6,3.),(4.2,-1.)],1.15);pier('rocks')
        torch(-.9,-1.6);torch(.9,-1.6);[lump(v(q*1.6,G(q*1.6,-2.3)+.35,2.3),(.36,.48,.36),'a59a78',12) for q in(-1,1)];bushes([(-1.7,-1.2),(2.1,-1.5),(-2.4,-.3)],b);boat(-1.9,-2.9,.5,.45);who('archer',[(-.6,-2.2)],'idle',18,face=-1.4);who('archer',[(.7,-2.2)],'idle',14,face=-1.8);foot(9,.4)
    elif k=='arch': # two stacks and a rope bridge
        base([(0,0,1.75),(3.7,.9,1.35),(2.,.45,.75)],.25,seed=5);cliff([(-.1,.1,1.5)],2.3,seed=1);cliff([(3.8,1.,1.1)],1.9,seed=2);bridge(1.05,.25,3.0,.75,.5,.35);part(roundhut,-.3,.2,.2,.85,'8a6a45','7f9b45');T([(-1.,.9),(3.9,1.4),(4.3,.7)],.95);fall([(-.35,-.1),(-.6,-.9),(-.95,-2.05)],(.30,.44,.55));torch(3.5,.6);who('hand',[(.5,-.2),(1.1,.25)],dress=14);foot(6,.38);glowing(0,-.5,2.6,1.2)
    elif k=='palma': # a sugarloaf
        base([(0,0,2.),(1.8,-1.1,.8)],.3,seed=2);cliff([(-.2,.3,1.45)],1.7,seed=3);cliff([(-.35,.5,.95)],1.5,1.7,seed=6);T([(-.3,.6),(-.9,.3),(.5,.1),(.9,.8)],.95);fall([(-.20,.35),(-.14,-.2),(.02,-.9),(.14,-1.35),(.36,-2.3)],(.24,.34,.46,.54,.66));palm(1.7,-1.,.3,.9);foot(5,.34)
    else: # bones of something that came ashore
        base([(0,0,1.7),(1.9,.35,1.15),(-1.5,-.7,.7)],.35,seed=7);ribs(.7,.15,.32,.78,.18);palm(-.9,.9,.3,1.15);T([(-1.4,-.6)],.8);bushes([(1.9,1.),(-.4,-1.)],b,.34);foot(5,.32)
def storm(k):
    S='58617f';dead=lambda ps,s=1.1:trees(deadtree,ps,s);L='ffd27a';WL,RF='8e96ae','46527e'
    H=lambda x,d,q,s=.95,rf=RF,**kw:part(house,x,d,q,s,WL,rf,foot=S,beam='3a3f58',**kw)
    if k=='port': # a breakwater with a light at the end
        base([(0,0,3.5),(3.7,-.3,1.5),(5.5,-1.2,1.05),(6.9,-2.5,.95),(-1.5,1.7,2.1)],.5,seed=3,paths=[[(0,-3.2),(0,-.8),(-1.6,-.2)],[(0,-.8),(3.6,-.4),(5.4,-1.2),(6.7,-2.4)]]);cliff([(-1.6,1.7,2.1),(.6,2.2,1.4)],1.9,seed=2)
        beacon(6.9,-2.5);H(-1.6,-.5,.3);H(1.7,.2,-.2,.9,'5a6a94',two=True,smk=False);H(-1.5,1.5,.2,.9);stack(-4.4,.8,.7,2.6,S);dead([(-2.8,1.9),(.7,2.5),(2.9,.5)]);pier('boats',L);lampost(-.8,-2.7,c=L);lampost(3.5,-.9,c=L);lampost(5.3,-1.6,c=L)
        for x,d in((4.6,-1.3),(5.9,-2.3),(6.1,-.9),(4.3,.6)):rock(x,d,.42,S,tall=1.3)
        kegs(1.5,-2.2);boxes(-1.7,-2.1,2);boat(2.4,-1.8,.5,.45);who('hand',[(-1.4,-1.2),(0,-1.),(3.6,-.5),(5.4,-1.3)],dress=9);who('porter',[(1.4,-.6),(0,-.9),(0,-3.)],dress=7);foot(9,.46,S,1.4)
    elif k=='village': # a fort on a table of rock
        base([(0,0,3.8),(-4.9,-.9,1.2)],.4,seed=5);cliff([(0,.6,3.),(1.4,-.2,2.)],1.7,seed=3,paths=[[(.2,-1.6),(.2,1.)]]);cliff([(-4.9,-.9,.85)],1.5,seed=7);bridge(-4.2,-.7,-2.5,.0,.5,.2);put('coast34_wall',-1.5,2.,1.65,.2,.62);put('coast34_wall',1.9,2.1,1.65,-.2,.55)
        H(-1.4,-.3,.25,.85);H(1.6,.3,-.2,.9,'5a6a94');stairs(.4,-3.2,.3,-1.7,.75,'8b93ae');lampost(-4.9,-.9,1.,L);lampost(1.2,-1.6,1.,L);lampost(-1.,-1.7,1.,L);pier('deck',L);dead([(3.,-.1),(-2.4,1.6)]);who('gunner',[(.2,1.),(.2,-1.4)],dress=9);who('lookout',[(-4.6,-1.1)],'spy',9,face=-2.6);boxes(2.2,-1.1,2);foot(10,.5,S,1.5)
    elif k=='lagoon': # the tower that drinks lightning
        base([(0,0,3.3),(-3.3,1.5,1.3),(-5.1,.8,.8),(3.,1.7,1.2)],.4,seed=2);cliff([(.1,.8,2.35)],1.6,seed=1);cliff([(-3.3,1.6,.95)],2.2,seed=4);cliff([(.1,1.2,1.5)],.7,1.6,seed=8);stormspire(.1,1.3,2.25,.80);stairs(.1,-2.3,.1,-1.,.7,'8b93ae');stack(-5.1,.8,.6,2.6,S);stack(4.6,.2,.6,2.,S);dead([(-3.3,1.7),(3.,1.9),(-1.6,.2)]);pier('rocks');lampost(-1.,-2.3,1.,L);H(1.5,-1.4,-.3,.75);who('lookout',[(-.7,-.6)],'spy',7,face=-2.);foot(10,.5,S,1.5)
    elif k=='arch': # a natural arch with a lamp
        base([(0,0,1.7),(3.3,.5,1.3),(1.7,.3,.7)],.3,seed=8);cliff([(-.1,.1,1.4)],1.1,seed=2);cliff([(3.4,.6,1.)],1.,seed=3);arch(1.65,.4,1.75,3.,S,-.2);dead([(-1.,-.4)],.9);lampost(3.6,.1,1.,L);rod(v(1.65,3.2,-.2),v(1.65,2.3,-.2),.03,DARK,4);lump(v(1.65,2.15,-.2),(.17,.22,.17),L,8);glowing(1.65,.3,2.1,2.);foot(6,.42,S,1.5);perch((1.6,.4,3.7))
    elif k=='palma': # needles
        base([(0,0,1.35),(1.6,.8,.95),(-1.5,-.6,.75)],.35,seed=3);spire(-.1,.2,.95,5.,S,7);spire(1.6,.9,.72,3.4,S);spire(-1.5,-.5,.5,2.1,S,4);dead([(.7,-.6)],.8);foot(6,.4,S,1.5);perch((-.1,.2,4.4),(1.6,.9,3.))
    else: # a ship the storm threw up
        base([(0,0,1.6),(-1.9,-.3,1.)],.35,seed=5);wreck(-.5,.1,.35,.42,.15,.74,.25,'7d7f8c');spire(1.3,.6,.55,2.2,S,4);lampost(-1.9,-.8,.95,L);boxes(.6,-1.,2);foot(6,.38,S,1.4)
def ice(k):
    W1,W2,W3='eaf6ff','dcefff','a9d6ec';N=lambda ps,s=1.1:trees(pine,ps,s);H=lambda x,d,q,s=.95,**kw:part(house,x,d,q,s,'b5764a','eaf6ff',foot='9fb6c6',**kw)
    if k=='port': # two shores and a bridge
        base([(0,0,3.7),(5.5,1.3,1.9),(3.75,.75,.65)],.5,seed=4,paths=[[(0,-3.4),(0,-.6),(3.2,.6)],[(0,-.6),(-2.,.2)]]);cliff([(-1.3,2.,1.8)],1.3,seed=2);cliff([(5.7,1.7,1.35)],1.6,seed=6);bridge(3.,.55,4.4,1.,.7,-.12,y=.55,y2=.55);beacon(5.7,1.8);H(-2.,.0,.2,1.05,awn='4aa6d8');H(1.6,.9,-.2,.95,two=True);H(1.9,-1.5,-.3,.8)
        N([(-1.6,2.5),(-.5,2.7),(-2.3,1.7),(.6,2.8),(5.,.2),(6.8,1.2),(-3.1,-.9)]);pier('boats');lampost(-.8,-2.7);lampost(2.9,.0);kegs(-1.5,-2.2);boxes(.9,-2.6,2);boat(-2.7,-2.1,.6,.45);who('porter',[(1.7,.0),(0,-.8),(0,-3.1)],dress=6);who('woman',[(-1.8,-.9),(-.4,-.9),(1.2,-.4)],dress=13);foot(5,.4,W3)
    elif k=='village': # a bay with a frozen floor
        base([(0,0,3.5),(-3.3,-1.4,1.8),(3.,2.2,1.9),(4.8,3.4,1.1)],.5,seed=1,paths=[[(0,-3.1),(0,-.7),(2.8,2.)],[(0,-.7),(-3.1,-1.3)]]);cliff([(3.1,2.5,1.4),(4.7,3.4,.8)],1.2,seed=3);berg(-1.5,2.,1.2,3.4,4);berg(-.2,2.5,.9,2.2,7);H(-1.6,.6,.25,1.05,awn='e2453a');H(1.4,.4,-.2,.95);H(-3.2,-1.,.4,.8)
        for x,d in((1.5,-1.6),):
            y=G(x,d);k0=len(geo.colors);[lump(v(x,y+h,-d),(q,q,q),'f7fcff',14) for q,h in((.36,.25),(.26,.70),(.18,1.04))];rod(v(x+.14,y+1.04,-d+.1),v(x+.2,y+1.02,-d+.42),.05,'ff8a3a',5,.01);rod(v(x,y+1.18,-d),v(x,y+1.38,-d),.13,DARK,7);rod(v(x,y+1.17,-d),v(x,y+1.2,-d),.22,DARK,8);crafted(k0)
        N([(2.6,2.6),(3.5,3.1),(4.7,3.5),(-4.2,-1.3),(-3.8,-2.4),(2.7,-.6)]);pier('deck');lampost(-.8,-2.4);lampost(2.1,1.);who('hand',[(-1.3,-.2),(0,-.9),(2.4,1.6)],dress=13);who('woman',[(1.2,-.3),(.9,-1.5)],dress=6);foot(5,.4,W3);fence([(-2.6,-2.4),(-1.4,-2.2),(-.9,-1.5)],'8a5a34')
    elif k=='lagoon': # the frozen galleon
        base([(0,0,3.6),(3.5,.9,1.4),(-3.3,1.2,1.2)],.45,seed=2);icebound(0,1.,.35,1.15);N([(3.3,1.4),(3.9,.6),(-3.4,1.5),(-2.4,-1.3)]);part(roundhut,1.9,-1.8,-.2,.9,'dcefff','f7fcff');lampost(1.,-2.4);fire_(.2,-2.2);pier('rocks');crystal(-1.4,-1.9,.45,.5,'8fe9ff',4);who('gunner',[(1.5,-2.4),(.6,-2.3)],dress=6);foot(6,.42,W3);perch((0,1.,2.4))
    elif k=='arch': # three bergs of one family
        base([(0,0,1.8),(-2.5,-.7,1.1),(2.2,-1.1,.9)],.3,seed=6,wob=.04);berg(.1,.3,1.55,4.9,2);berg(-2.5,-.6,.95,2.6,7);berg(2.2,-1.,.75,1.7,3);crystal(-.9,-1.2,.3,.45,'8fe9ff',4);perch((.4,.4,4.6))
    elif k=='palma': # a hunter's camp
        base([(0,0,2.),(1.9,-.7,.95)],.42,seed=3);N([(-.9,.9),(.2,1.3),(1.,.9),(-1.4,.1)],1.1);n=9
        for i in range(3):
            for j in range(n):
                a,b=pi*j/n*2,pi*(j+1)/n*2;q0,q1=[(.72,.62),(.62,.38),(.38,.0)][i];y0,y1=[(0,.34),(.34,.62),(.62,.74)][i];o=G(.1,-.4);face(shade('e6f4fc',.05),v(.1+q0*cos(a),o+y0,.4+q0*sin(a)),v(.1+q0*cos(b),o+y0,.4+q0*sin(b)),v(.1+q1*cos(b),o+y1,.4+q1*sin(b)),v(.1+q1*cos(a),o+y1,.4+q1*sin(a)))
        B(.1,G(.1,-.4)+.18,1.12,.36,.36,.16,'2a4660');fire_(1.4,-.7);boat(2.,-.9,1.1,.4);who('hand',[(.9,-.9)],'idle',6,face=.4);foot(3,.34,W3)
    else: # one tall berg, half worn through
        base([(0,0,1.7),(-2.,.5,.85)],.2,seed=5,wob=.04);berg(.2,.2,1.5,5.4,5);berg(-1.9,.5,.8,1.9,1);perch((.6,.2,5.))
def fire(k):
    Q='4a3238';dead=lambda ps,s=1.1:trees(deadtree,ps,s,c='2c2024');L='ff8a2a';H=lambda x,d,q,s=.95,rf='7d3a2c',**kw:part(house,x,d,q,s,'8f6a5a',rf,foot=Q,beam='2a1c1e',**kw)
    if k=='port': # wharf under a ridge that glows
        base([(0,0,3.7),(-3.4,1.6,1.9),(3.2,2.1,1.9),(-5.,.1,1.05)],.5,seed=2,paths=[[(0,-3.4),(0,-.8),(-1.8,-.4)],[(0,-.8),(2.,-.4)]],track='5a4644');cliff([(-3.2,1.9,1.5),(-.6,2.6,1.4),(1.4,2.7,1.2),(3.2,2.3,1.4)],1.9,seed=3);cone(.2,2.6,1.35,3.4);fall([(.16,2.35),(.10,1.9),(.14,1.2),(.3,.5),(1.,-.25),(2.3,-.75),(3.5,-1.7)],(.34,.42,.48,.54,.54,.5,.42),MELT,lift=.09)
        beacon(-5.,.1);H(-1.9,-.3,.25,1.,awn='ff8a2a');H(2.6,.2,-.3,.85,'6b2d28');dead([(-3.4,2.),(3.3,2.6),(-3.2,-1.3)]);pier('deck',L);torch(-.8,-2.9,L);torch(.8,-2.9,L);kegs(-1.8,-2.2,4);boxes(1.7,-2.4,2);who('smith',[(-1.7,-1.2)],'hammer',10,face=.3);who('porter',[(2.2,-.7),(0,-1.1),(0,-3.1)],dress=10);B(-1.45,G(-1.4,-1.2)+.12,1.2,.34,.24,.22,DARK);foot(10,.46,Q,1.4)
    elif k=='village': # split by a river of fire
        base([(0,0,3.3),(3.9,1.2,2.1),(-3.,2.1,1.4),(2.7,2.5,1.4)],.6,seed=6,track='5a4644',paths=[[(-.3,-3.),(-.3,-.6),(-1.6,.4)]]);cliff([(2.7,2.6,1.3),(4.3,1.8,1.2)],1.7,seed=1);fall([(2.7,2.3),(2.55,1.5),(2.2,.7),(1.9,0.),(2.1,-1.),(2.4,-2.5)],(.40,.55,.66,.66,.60,.5),MELT);bridge(1.35,-.9,2.75,-.6,.55,-.15);H(-1.6,.5,.25,1.);H(-.2,1.9,0,.9,'6b2d28',two=True);H(4.,-.1,-.3,.8,'6b2d28');glowing(2.1,-.6,.8,2.4)
        dead([(-3.4,2.2),(3.,3.1),(4.9,1.4)]);pier('boats',L);torch(-1.,-2.4,L);torch(1.2,-1.6,L);kegs(-2.2,-1.2);who('hand',[(-1.3,-.3),(.3,-.9),(1.3,-.9)],dress=10);who('woman',[(-.3,-.7),(-.3,-2.8)],dress=16);foot(9,.46,Q,1.5)
    elif k=='lagoon': # a broken crater with a lake of fire
        base([(0,0,3.9),(-3.7,1.6,1.4),(3.6,1.9,1.4)],.5,seed=7);cs=[(-2.4,.2,1.25),(-1.9,1.9,1.4),(0,2.8,1.5),(1.9,2.,1.4),(2.5,.3,1.2)];cliff(cs,2.2,seed=2,wob=.16);cliff([(-1.8,2.2,.9),(-.2,3.,1.05),(1.6,2.4,.8)],1.1,2.2,seed=5);meltpool(0,.35,1.85,.70);fall([(0,-.9),(.22,-2.),(1.,-3.9)],(.95,.80,.72,.5),MELT);glowing(0,.3,1.3,3.2);D['smoke']+=[[0,1.,-.8,.75]];fall([(-.35,2.9),(-.3,1.9),(-.2,1.1)],(.42,.6,.7),MELT)
        dead([(-3.6,1.7),(3.7,1.9),(-1.9,-2.4)]);pier('rocks');stack(5.2,-.3,.55,1.8,Q);torch(-1.6,-2.6,L);who('hand',[(-1.9,-1.9)],'idle',10,face=.8);foot(9,.48,Q,1.5);perch((-.2,3.,3.4))
    elif k=='arch': # steps of basalt that walk into the sea
        base([(0,0,1.8),(2.2,-.8,1.15),(3.8,-1.6,.8),(-1.8,.9,1.)],.3,seed=3)
        W.rng=np.random.default_rng(77)
        for i in range(-6,13):
            for j in range(-5,5):
                x,d=i*.42+(j%2)*.21,j*.37;f=max(1.75-hypot(x,d),1.1-hypot(x-2.2,d+.8),.75-hypot(x-3.8,d+1.6),.9-hypot(x+1.8,d-.9))
                if f<.05:continue
                h=max(.25,2.5-.62*(x+1.4)-.25*abs(d-.3)+r(-.28,.28));rod(v(x,-.1,-d),v(x,h,-d),.235,shade(('4a3a44','5a4650','3d3039')[(i+j)%3],.08),6)
        crack(.3,-1.5,.32,1.4,.3);torch(3.8,-1.6,L);foot(5,.36,Q,1.4);perch((-1.6,.6,2.8),(-.6,.2,2.5))
    elif k=='palma': # a young volcano
        base([(0,0,2.),(1.6,-1.2,.8)],.4,seed=2);cone(-.1,.3,1.6,2.9);fall([(-.08,-.08),(-.02,-.5),(.18,-1.1),(.6,-1.6),(1.7,-2.1)],(.30,.34,.42,.46,.40),MELT,lift=.09);fall([(-.45,.45),(-.9,.40),(-1.4,.1),(-1.75,-.3)],(.24,.26,.30,.16),MELT,lift=.09);dead([(-1.4,-.6)],.8);foot(6,.36,Q,1.4)
    else: # black fangs
        base([(0,0,1.4),(1.8,.55,1.),(-1.7,-.5,.95)],.45,seed=5)
        for x,d,h,q in((0,.2,3.,.55),(1.7,.7,2.2,.45),(-1.6,-.4,1.9,.42),(.8,-.3,1.4,.32),(-.8,.5,1.7,.36),(2.4,.3,1.1,.28)):
            y=G(x,d)-.2;rod(v(x,y,-d),v(x+.25*h*.3,y+h*.6,-d),q,shade('4a3840',.1),5,q*.6,caps=False);rod(v(x+.25*h*.3,y+h*.6,-d),v(x+.4*h*.4,y+h,-d),q*.6,shade('63484c',.1),5,.02,caps=False)
        crack(0,-.7,.52,2.2,.15);crack(1.2,.1,.52,1.3,.7);glowing(0,-.7,.6,1.6);foot(6,.36,Q,1.5)
def ghost(k):
    Q='6d766f';L='8dffb0';dead=lambda ps,s=1.2:trees(deadtree,ps,s)
    H=lambda x,d,q,s=.95,rf='4d6660',**kw:part(house,x,d,q,s,'8b9a8c',rf,foot=Q,beam='3a4440',**kw)
    def graves(ps):
        for x,d in ps:grave(x,d,G(x,d)-.05,.95)
    if k=='port': # a hook that closes round the harbour
        base([(0,0,3.4),(-3.5,1.5,1.8),(-5.5,.9,1.35),(-7.1,-.2,1.05)],.45,seed=1,paths=[[(0,-3.1),(0,-.5),(-3.2,1.4),(-5.4,.9),(-6.5,.2)]]);beacon(-7.1,-.2);H(1.5,.7,-.25,1.);H(-1.5,1.,.2,.9,'5d7a6d',two=True,smk=False);H(-5.3,1.2,.3,.7);wreck(3.4,-1.9,.6,.45,.1,.55,-.1);also(3.3,-1.8,.8)
        dead([(.2,2.6),(-3.6,2.2),(2.7,-.6),(-6.5,.5)]);pier('boats',L);lampost(-.8,-2.4,1.1,L);lampost(-4.4,.7,1.1,L);graves([(-2.9,.5),(-2.2,.1),(-3.,-.2)]);kegs(1.4,-1.8);who('woman',[(-1.3,.2),(0,-.7),(0,-2.8)],dress=11);who('hand',[(1.3,-.1),(0,-.5),(-3.,1.2),(-5.3,.3)],dress=11);foot(9,.42,Q)
    elif k=='village': # a chapel, and a causeway to its dead
        base([(0,0,3.4),(-5.4,.8,1.9),(-3.6,.5,.7)],.5,seed=3,paths=[[(0,-3.1),(0,-.6),(-3.4,.5),(-5.3,.8)]],dome=.3)
        with at(.9,1.3,G(.9,1.3),-.1):
            plaster('a3aea2','4d6660',1.5,1.25,1.9,Q,'3a4440',False);B(-.95,1.25,.4,.72,2.5,.72,'98a398');rod(v(-.95,2.5,.4),v(-.82,4.0,.35),.56,'4d6660',4,.03);pane(-.95,1.9,.77,.2,.34);B(-.81,4.15,.35,.05,.34,.05,'c9d6c4');B(-.81,4.2,.35,.22,.05,.05,'c9d6c4')
        perch((0,1.6,4.));graves([(-6.3+.72*(i%4)+r(-.08,.08),.1+.75*(i//4)) for i in range(11)]);fence([(-6.5,-.5),(-5.3,-.9),(-4.2,-.2)],'3a4440');dead([(-6.4,1.9),(-4.5,2.2),(2.7,.2)]);H(2.2,-1.1,-.3,.8,'5d7a6d');pier('rocks');lampost(-.8,-2.2,1.2,L);lampost(-3.6,.1,1.1,L);lampost(-5.5,-.3,1.1,L)
        who('captain',[(.2,.0),(-3.4,.5),(-5.2,.7)],dress=11);who('woman',[(0,-1.),(0,-2.8)],dress=11);foot(9,.42,Q)
    elif k=='lagoon': # the skull
        base([(0,0,3.8),(-3.6,-1.3,1.4),(3.4,1.6,1.6)],.4,seed=5,paths=[[(0,-3.4),(0,-1.)]]);N.skull(-.2,.9,G(-.2,-.4)-.12,.98);glowing(-.2,-.6,2.4,2.6);graves([(-3.9,-1.),(-3.2,-.9),(-3.5,-1.8),(3.,1.3),(3.8,1.4)]);dead([(3.4,2.1),(-2.9,.9)]);torch(-1.2,-2.,L);torch(1.2,-2.,L);pier('bar');stack(5.3,.4,.5,1.5,Q);ribs(1.9,-1.9,.35,.45,.3);who('gunner',[(.6,-1.6)],'idle',11);foot(9,.42,Q);perch((-.2,.9,4.))
    elif k=='arch': # a ship broken across two rocks
        base([(0,0,1.7),(2.7,.4,1.15),(-2.1,-.7,.9)],.3,seed=3);wreck(1.4,.3,.25,.25,.1,1.,.42);spire(-.6,.7,.8,2.9,Q,5);spire(3.,.8,.55,1.9,Q,4);rod(v(.6,.8,-.2),v(.1,3.4,-.5),.08,'4a4540',5,.05);[face('8fa398',v(.15+.02*i,3.2-.35*i,-.45),v(1.1+.1*i,3.-.4*i,-.3),v(1.,2.5-.4*i,-.3),v(.2,2.8-.35*i,-.42),wind=30) for i in range(2)];lampost(-2.,-.7,1.,L);foot(6,.4,Q,1.2);perch((-.6,.7,2.7))
    elif k=='palma': # a small graveyard round one tree
        base([(0,0,1.9),(-1.7,-.8,.8)],.4,seed=2,dome=.35);deadtree(.1,.4,G(.1,.4)-.05,1.9);graves([(-1.1,-.4),(-.4,-.9),(.4,-.95),(1.1,-.4),(-1.9,-.8)]);lampost(1.2,.5,1.1,L);rod(v(-.6,G(0,.3)+1.75,-.3),v(-.6,G(0,.3)+1.2,-.3),.012,ROPE,3);foot(5,.34,Q)
    else: # a bell on a rock
        base([(0,0,1.35),(1.8,.5,.95)],.3,seed=4);cliff([(0,.1,1.)],.9,seed=1);y=G(0,.1)
        for q in(-1,1):rod(v(q*.55,y,-.1),v(q*.30,y+1.7,-.1),.07,'4a4540',5)
        B(0,y+1.72,-.1,1.0,.12,.16,'4a4540');rod(v(0,y+.85,-.1),v(0,y+1.45,-.1),.36,'c9a24a',9,.16);rod(v(0,y+1.45,-.1),v(0,y+1.66,-.1),.05,DARK,5);lump(v(0,y+.80,-.1),(.10,.10,.10),L,7);glowing(0,.1,y+.8,1.8);dead([(1.9,.6)],1.1);foot(6,.36,Q,1.2);perch((0,.1,y+1.85))
def temple_sea(k):
    M='d9cdb4';b=('3fa88a','62c49a');TP=lambda ps,s=1.1:trees(palm,ps,s,c=('2f9f86','55c49a'));L='ffe08a';H=lambda x,d,q,s=.95,rf='2f9fb0',**kw:part(house,x,d,q,s,'f6edd8',rf,foot=M,beam='d9b45a',**kw)
    if k=='port': # broad steps and two guardians in the sea
        base([(0,0,4.4),(-5.9,-1.4,.95),(5.9,-1.4,.95)],.4,seed=2,wob=.05,paths=[[(0,-4.),(0,-1.8)]]);cliff([(0,.6,3.2)],.8,seed=2,wob=.04,paths=[[(0,-2.),(0,.2)],[(-2.2,.2),(2.2,.2)]]);cliff([(0,1.4,1.9)],.8,.8,seed=3,wob=.03);temple(0,1.6,1.62,.95,0.);stairs(0,-3.3,0,-2.3,1.1,'f4ead2');stairs(0,-.9,0,-.2,1.,'f4ead2')
        for q in(-1,1):
            x=q*5.9;B(x,.55,1.4,1.0,.7,.8,M);lump(v(x,1.35,1.4),(.34,.55,.30),'f4ead2',14);lump(v(x,2.05,1.4),(.24,.27,.24),'f4ead2',12);rod(v(x+q*.42,.9,1.5),v(x+q*.42,3.1,1.5),.05,'f0c04e',6);lump(v(x+q*.42,3.2,1.5),(.13,.16,.13),'8ff4ff',8,);glowing(x,-1.4,2.8,1.8);perch((x,-1.4,2.3))
        D['light']=[0,-1.6,4.4];H(-2.3,.4,.25,.85,awn='2f9fb0');H(2.3,.4,-.25,.85,'f0c04e');TP([(-2.9,1.6),(2.9,1.7),(-3.5,-1.4),(3.5,-1.4)]);pier('boats',L);lampost(-.9,-3.3,1.1,L);lampost(.9,-3.3,1.1,L);boxes(-2.1,-2.7,2);kegs(2.2,-2.6,2);who('woman',[(-2.1,-.4),(0,.1),(2.1,-.4)],dress=17);who('porter',[(0,-1.7),(0,-3.8)],dress=15);bushes([(-1.6,-1.9),(1.7,-1.9)],b);foot(8,.4,M)
    elif k=='village': # an avenue of columns to an altar on the far islet
        base([(0,0,3.3),(0,3.7,1.9),(-2.9,-.9,1.2)],.45,seed=4,wob=.07,paths=[[(0,-3.),(0,3.5)]],width=.6)
        for i in range(6):[column(q*.85,-1.7+1.0*i,G(q*.85,-1.7+1.*i)-.05,1.6 if (i*3+q)%5 else .8,.15,broken=(i*3+q)%5==0) for q in(-1,1)]
        cliff([(0,4.,1.3)],.9,seed=1);trident(0,4.2,1.3,2.3,.62);glowing(0,4.,2.6,1.8);H(-2.,.6,.3,.95);H(2.1,.8,-.3,.95,'f0c04e',two=True);TP([(-2.9,-.8),(2.7,-.8),(1.5,4.4),(-1.5,4.2),(-1.9,2.1)]);bushes([(1.9,-1.4),(-1.7,-1.6),(1.6,2.3)],b);pier('deck',L);lampost(-1.5,-2.2,1.1,L);part(stall,2.,-1.7,-.2,.8,'2f9fb0',('8ff4ff','f0c04e'));who('woman',[(-1.8,-.3),(0,-.2),(0,2.8)],dress=15);who('hand',[(1.9,-.2),(0,-.6),(0,-2.8)],dress=17);foot(8,.38,M)
    elif k=='lagoon': # the round hall
        base([(0,0,3.6),(3.6,1.4,1.5),(4.9,2.9,.9)],.4,seed=3,wob=.06,paths=[[(0,-3.3),(0,-1.4)],[(1.8,.6),(3.6,1.4)]]);cliff([(0,.6,2.7)],.7,seed=4,wob=.05);rotunda(0,.7,.72,1.);stairs(0,-2.5,0,-1.6,1.1,'f4ead2');TP([(3.7,1.9),(3.2,.6),(4.9,3.),(-2.9,-1.2)]);[column(q*2.6,-1.6,G(q*2.6,-1.6)-.05,1.3 if q>0 else .6,.16,broken=q<0) for q in(-1,1)];pier('bar');fall([(-1.55,-.6),(-1.95,-1.1),(-2.35,-1.8),(-2.9,-2.9)],(.30,.44,.50,.55),splash=False);bushes([(-1.5,-2.3),(1.7,-2.2)],b);who('captain',[(.5,-2.2)],'idle',15);who('woman',[(1.4,-1.8),(3.,.6)],dress=17);foot(8,.38,M)
    elif k=='arch': # a gate for giants
        base([(0,0,2.4),(-2.8,-1.,.75),(2.8,-1.,.75)],.4,seed=5,wob=.05,paths=[[(0,-2.),(0,1.2)]],width=.7);cliff([(0,.6,1.55)],.35,seed=1,wob=.03)
        N.gate(0,.62,.62,.94);pool(0,-.30,.86,.60,'4fc4d8','eafcff');D['smoke'].append([0,.78,.02,.62,1]);D['smoke'].append([.5,.74,.06,.45,1])
        for q in(-1,1):column(q*2.8,-1.,.25,1.5 if q<0 else .7,.2,c='d2c5a8',broken=q>0)
        rod(v(-2.8,1.86,1.),v(-2.8,1.98,1.),.16,'8a6a3a',8,.27);rod(v(-2.8,1.94,1.),v(-2.8,2.0,1.),.22,'ffb04a',8,wind=GLOW);flame(-2.8,1.98,1.,.36,0.);glowing(-2.8,-1.,2.1,1.8);N.fallen(2.5,-.55,.42,.8,5);N.fallen(1.5,-1.75,.42,.6,11)
        for i in range(5):part(lambda:B(0,.03,0,.95-.03*i,.08,.27,('c8bb9c','bcae8e')[i%2]),0,-1.12-.30*i,r(-.05,.05),1.)
        glowing(0,.3,1.8,2.2);bushes([(-1.8,.35),(1.9,.4),(-1.5,-1.3)],b);foot(5,.34,M);perch((-1.,.6,4.25),(.4,.6,4.3),(-.3,.6,4.3))
    elif k=='palma': # a pool in a broken ring
        base([(0,0,2.1),(1.9,1.,.8)],.45,seed=6,wob=.06);pool(0,.1,1.0,.56,'35c6e0','e8fbff');[column(1.45*cos(a),.1+1.3*sin(a),.42,(1.7,.7,1.7,1.2,.5,1.7,1.7)[i],.16,broken=i in(1,3,4)) for i,a in enumerate(np.arange(7)*tau/7+.4)];crystal(0,.1,.55,.42,'6ff4ff',4);glowing(0,.1,1.1,1.8);TP([(1.9,1.1)],.95);foot(5,.32,M)
    else: # the sea god's fork, driven into a rock
        base([(0,0,1.6),(1.7,-.9,.7)],.25,seed=2);cliff([(-.1,.1,1.25)],1.5,seed=2);trident(-.1,.2,1.5,2.7,.66);fall([(.25,-.2),(.5,-.75),(.95,-1.8)],(.26,.38,.5));bushes([(-.9,-.3),(.6,.7)],b,.34);glowing(0,0,2.6,1.6);foot(5,.32,M);perch((-.1,.2,4.6))
def abyss(k):
    S='4a3a86';A,P_,K=C[0],C[1],C[2];L='8fe6ff';H=lambda x,d,q,s=.95,rf='6a4ac0',**kw:part(house,x,d,q,s,'8d7fd0',rf,foot=S,beam='2a1f4d',smk=False,**kw)
    X=lambda x,d,s,c,n=4:crystal(x,d,G(x,d),s,c,n)
    if k=='port': # shards of one broken island
        base([(0,0,3.4),(4.1,1.7,1.6),(-4.,1.,1.7)],.5,seed=5,paths=[[(0,-3.1),(0,-.4),(-1.6,.4)]],track='6a5aa8');cliff([(4.2,1.8,1.25)],1.7,seed=1);cliff([(-4.1,1.2,1.3)],1.2,seed=3);cliff([(0,2.1,1.3)],1.5,seed=4);bridge(-2.6,.8,-3.2,1.1,.5,.1);bridge(2.4,.9,3.4,1.5,.5,.2);beacon(4.2,1.9)
        H(-1.7,.2,.2);H(1.6,.4,-.2,.9,two=True);H(-4.,1.,.3,.7);X(0,2.2,1.,A,6);X(-2.6,-1.5,.6,P_);X(2.6,-1.2,.6,K);stack(-5.6,-1.4,.6,2.2,S);X(-4.8,2.,.6,K);pier('boats',L);lampost(-.8,-2.5,1.1,L);lampost(1.,-2.5,1.1,L);boxes(-1.7,-1.6,2);who('captain',[(-1.4,-.5),(0,-.8),(0,-2.9)],dress=12);who('woman',[(1.4,-.3),(.2,-.9)],dress=19);foot(8,.44,S,1.5)
    elif k=='village': # a crescent of horns
        base([(0,0,3.2),(-3.1,-1.1,1.7),(-4.8,-2.8,1.),(3.1,-1.1,1.7),(4.8,-2.8,1.)],.45,seed=1,paths=[[(0,-2.9),(0,-.2)],[(-3.,-1.),(3.,-1.)]],track='6a5aa8')
        for x,d,h,l in((-4.8,-2.8,2.4,.5),(-3.6,-.8,3.2,.45),(-1.9,1.6,4.2,.3),(1.9,1.6,4.2,-.3),(3.6,-.8,3.2,-.45),(4.8,-2.8,2.4,-.5)):
            y=G(x,d)-.2;a=v(x,y,-d);m=a+v(-l*.5,h*.55,0);t=a+v(l*1.6,h,0);rod(a,m,.52,shade(S,.1),6,.36,caps=False);rod(m,t,.36,shade('5a48a0',.1),6,.02,caps=False)
        H(-1.3,-.3,.2,.85);H(1.4,-.2,-.2,.85);X(0,1.6,1.2,K,7);glowing(0,1.6,1.8,2.6);X(-3.1,-1.9,.5,P_);X(3.2,-1.9,.5,A);pier('rocks');lampost(-.8,-2.2,1.1,L);lampost(.8,-2.2,1.1,L);who('captain',[(-1.1,-1.),(1.2,-.9)],dress=12);who('hand',[(1.,-1.),(0,-1.3),(0,-2.7)],dress=19);foot(8,.44,S,1.5)
    elif k=='lagoon': # the eye
        D['cut']=[(0,.5,1.25)];base([(0,0,3.5),(-3.4,2.,1.1),(3.7,-.4,1.)],.5,seed=3,wob=.08,cut=D['cut']);eye(0,.5,.5,1.25);spire(-3.4,2.1,.8,3.8,S,6);X(3.7,-.4,.9,P_,5);X(-2.6,-1.7,.5,K);X(2.2,-2.,.5,A);pier('bar');stack(4.7,2.2,.5,2.4,S);who('captain',[(-.8,-2.4)],'cheer',12,face=1.3);who('captain',[(.7,-2.4)],'cheer',19,face=1.8);foot(8,.44,S,1.5);perch((-3.4,2.1,3.6))
    elif k=='arch': # an arch that split, and what grew in the gap
        base([(0,0,1.9),(2.8,.8,1.3)],.4,seed=4)
        for q,o in((1,0),(-1,2.9)):
            for i in range(6):a=pi*.5*i/6;x=o+q*(-1.1+1.45*(1-cos(a)));y=2.9*sin(a);lump(v(x,y+.2,-.4-.08*o),(.62-.05*i,.60-.04*i,.6-.05*i),shade(S,.12),12)
        X(1.35,.1,.95,K,6);X(-1.,-1.,.45,P_);X(3.3,.1,.45,A);glowing(1.35,.1,1.4,2.2);foot(6,.4,S,1.5);perch((.2,.4,3.3))
    elif k=='palma': # one great crystal
        base([(0,0,1.75),(-1.7,.8,.8)],.35,seed=1);cliff([(0,.1,1.2)],.6,seed=2);X(0,.2,1.7,A,7);X(-1.7,.8,.5,P_,3);X(1.1,-.8,.4,K,3);glowing(0,.2,2.,2.4);foot(5,.36,S,1.4)
    else: # a claw
        base([(0,0,1.5),(2.,.3,.95)],.4,seed=6)
        for i in range(5):a=i*tau/5+.5;p=v(1.15*cos(a),.2,-1.15*sin(a));m=p*1.15+Y*1.5;t=p*.25+Y*(2.5+.3*sin(i*2));rod(p,m,.30,shade(S,.1),5,.24,caps=False);rod(m,t,.24,shade('5a48a0',.1),5,.02,caps=False)
        X(0,0,.75,P_,5);X(2.1,.3,.5,K);glowing(0,0,1.2,2.);foot(5,.36,S,1.5)
def starfall(k):
    S='45607a';A,T='ffcf5a','58f2dc';L='ffd98a';H=lambda x,d,q,s=.95,rf='2f6d86',**kw:part(house,x,d,q,s,'c9d6dc',rf,foot=S,beam='33485e',smk=False,**kw)
    R=lambda x,d,s=.6:glowreef(x,d,G(x,d)-.05,s,T);P=lambda ps,s=1.05:trees(lambda x,d,y,s:palm(x,d,y,s,c=NIGHTPALM),ps,s)
    def fallen(x,d,s,y=None):y=G(x,d) if y is None else y;star(x,d,y-.05,s,A);glowing(x,d,y+.6*s,1.5+.8*s)
    def crater(x,d,q,y,s):
        # The rim it threw up, a pool of plankton, and the star in the middle.
        pool(x,d,q*.92,y+.05,'2fd8c8','c8fff4',GLOW,.04)
        for i in range(13):a=i*tau/13;rod(v(x+q*1.16*cos(a),y-.15,-d-q*1.16*sin(a)),v(x+q*.96*cos(a),y+.34+.22*sin(i*2.4),-d-q*.96*sin(a)),.30*q/1.6,shade(S,.12),5,.13*q/1.6)
        fallen(x,d,s,y+.05)
    if k=='port': # the star watchers' harbour
        base([(0,0,3.5),(4.,1.3,1.7),(-4.,.9,1.8)],.5,seed=4,paths=[[(0,-3.2),(0,-.4),(-1.6,.5)],[(0,-.4),(3.6,1.)]],track='86a6a8');cliff([(4.1,1.5,1.25)],1.4,seed=2);cliff([(-.3,2.1,1.5)],1.3,seed=5)
        beacon(4.1,1.6);H(-1.7,.1,.2);H(1.5,.3,-.2,.9,two=True);H(-4.1,.9,.3,.75,'d8a24a');fallen(-.3,2.2,.8);P([(-2.9,1.7),(-5.,1.2),(2.5,1.8),(-3.2,-.6)]);R(-2.5,-1.7,.6);R(2.7,-1.4,.6);R(-5.2,-.2,.5)
        pier('boats',L);lampost(-.8,-2.5,1.1,L);lampost(1.,-2.5,1.1,L);boxes(-1.7,-1.6,2);stairs(2.7,.5,3.3,.9);who('captain',[(-1.4,-.5),(0,-.8),(0,-2.9)],dress=9);who('woman',[(1.4,-.4),(.2,-.9)],dress=3);who('lookout',[(3.4,.9)],'spy',6,face=.6);foot(8,.42,S,1.3)
    elif k=='village': # a village round its own crater
        base([(0,0,3.5),(3.3,-1.,1.5),(-3.3,-.8,1.6)],.48,seed=2,paths=[[(0,-3.2),(0,-1.4)],[(-3.,-.8),(3.,-.9)]],track='86a6a8');crater(0,1.1,1.45,.55,.95)
        H(-2.3,-.1,.35,.85);H(2.3,-.2,-.35,.85,'d8a24a');H(-3.7,-1.1,.5,.7,'d8a24a');P([(-2.2,2.),(2.4,1.8),(3.9,-.8),(-1.,3.),(1.1,3.)]);R(-1.3,-2.5,.55);R(3.1,-2.,.55);pier('deck',L);lampost(-.8,-2.3,1.1,L);lampost(.9,-2.3,1.1,L);fire_(1.5,-1.9)
        who('woman',[(-1.9,-1.),(0,-1.5),(0,-2.8)],dress=3);who('hand',[(1.9,-1.1),(0,-1.5)],dress=9);who('captain',[(-.4,-1.)],'cheer',9,face=1.5);foot(8,.40,S,1.3)
    elif k=='lagoon': # plankton shut in by a ring of sand
        D['cut']=[(0,.35,2.45)];base([(0,0,4.)],.42,seed=5,cut=D['cut'],wob=.10);pool(0,.35,2.7,.055,'1fc8bc','c8fff4',GLOW);skerry(-5.1,1.2,.7);skerry(4.6,2.5,.65);fallen(.3,.7,.9,.02)
        P([(-3.1,1.4),(-2.3,2.5),(-.8,3.3),(1.3,3.2),(3.2,1.3),(3.2,-.6),(-3.3,-.5)]);R(-5.1,1.2,.6);R(4.6,2.5,.6);R(-1.6,-2.9,.5);R(2.1,-2.5,.5);boat(-1.1,-.4,.5,.42,.07);pier('bar');torch(-1.2,-3.1);torch(1.3,-3.)
        who('woman',[(-1.2,-2.9),(0,-3.2),(1.2,-2.9)],dress=3);who('hand',[(2.6,-1.9)],'idle',9,face=2.2);foot(8,.36,S,1.2)
    elif k=='arch': # an arch with a star caught in it
        base([(0,0,1.9),(2.7,.6,1.2)],.4,seed=3)
        for i in range(12):a=pi*i/11;w=.62+.20*abs(cos(a));lump(v(1.25-1.75*cos(a),.25+2.9*sin(a),-.5),(w,w*.9,w),shade(S,.12),12)
        fallen(1.25,.4,.72,.30);R(-.9,-1.,.55);R(3.3,-.1,.5);foot(6,.38,S,1.3);perch((1.25,.5,3.7))
    elif k=='palma': # one great star in a bed of reef
        base([(0,0,1.75),(-1.7,.7,.85)],.35,seed=1);fallen(.1,.2,1.15);P([(-1.7,.8),(-1.1,1.1),(1.1,.9)]);R(1.,-.8,.5);R(-.9,-.9,.5);foot(5,.32,S,1.2)
    else: # palms over a reef that glows
        base([(0,0,1.65),(1.8,.4,.9)],.38,seed=6);P([(-.5,.5),(.3,.8),(.1,-.1),(1.8,.5)],1.15);R(-.9,-.8,.7);R(1.,-.7,.55);R(2.3,-.1,.45);fallen(-.9,.2,.42);glowing(-.9,-.8,.5,1.2);foot(5,.32,S,1.2)
def sky(k):
    S='d8cbbf';L='ffe1a0';A='ffd25e';H=lambda x,d,q,s=.95,rf='d97a9a',**kw:part(house,x,d,q,s,'fff4e6',rf,foot='d8c6b8',beam='c79a5a',smk=False,**kw)
    T=lambda ps,s=1.1:trees(N.cherry,ps,s);C_=lambda ps:[puff(x,d,s) for x,d,s in ps];F=lambda x,d,q,n:flowers(x,d,q,n,('ffe08a','ffffff','ff9fbe'))
    def lit(x,d,s):k=len(geo.colors);y=G(x,d);crystal(x,d,y,s,A,5) if False else None;rod(v(x,y-.1,-d),v(x,y+1.5*s,-d),.34*s,A,6,.02,wind=GLOW);rod(v(x+.3*s,y-.1,-d+.1),v(x+.55*s,y+.8*s,-d+.1),.2*s,'fff0b8',5,.02,wind=GLOW);glowing(x,d,y+.8*s,1.5)
    if k=='port': # the last harbour, on top of the sky
        base([(0,0,3.5),(4.,1.3,1.7),(-4.,.9,1.8)],.5,seed=4,paths=[[(0,-3.2),(0,-.4),(-1.6,.5)],[(0,-.4),(3.6,1.)]],track='e6cdb6');cliff([(4.1,1.5,1.25)],1.4,seed=2);cliff([(-.3,2.1,1.5)],1.2,seed=5)
        beacon(4.1,1.6);H(-1.7,.1,.2);H(1.5,.3,-.2,.9,two=True);H(-4.1,.9,.3,.75,'e0a84a');T([(-.5,2.3),(-3.,1.7),(2.5,1.8),(-3.2,-.6)]);C_([(-2.9,-2.3,1.),(3.1,-1.5,1.1),(-5.7,0.,1.),(5.5,.4,.9)]);F(.2,1.,1.3,9)
        pier('boats',L);lampost(-.8,-2.5,1.1,L);lampost(1.,-2.5,1.1,L);boxes(-1.7,-1.6,2);stairs(2.7,.5,3.3,.9);who('captain',[(-1.4,-.5),(0,-.8),(0,-2.9)],dress=17);who('woman',[(1.4,-.4),(.2,-.9)],dress=3);who('lookout',[(3.4,.9)],'spy',6,face=.6);foot(6,.38,S,1.2)
    elif k=='village': # a cloister round a white tree
        base([(0,0,3.5),(3.3,-1.,1.5),(-3.3,-.8,1.6)],.48,seed=2,paths=[[(0,-3.2),(0,-1.4)],[(-3.,-.8),(3.,-.9)]],track='e6cdb6');part(N.cherry,0,1.1,0,1.,0,0,-.05,2.0,0);H(-2.3,-.1,.35,.85);H(2.3,-.2,-.35,.85,'e0a84a');H(-3.7,-1.1,.5,.7,'8f7ac8')
        for i in range(7):a=pi*(.05+.9*i/6);X_,D_=2.1*cos(a),1.3+1.5*sin(a);rod(v(X_,G(X_,D_)-.1,-D_),v(X_,G(X_,D_)+1.5,-D_),.13,'fff6e8',7,.11);B(X_,G(X_,D_)+1.55,-D_,.38,.12,.38,'e2b04e')
        C_([(-1.9,-2.9,.9),(3.9,-2.1,1.),(-4.9,-.6,.9),(1.9,3.2,1.1)]);pier('deck',L);lampost(-.8,-2.3,1.1,L);lampost(.9,-2.3,1.1,L);F(0,.6,1.6,10)
        who('woman',[(-1.9,-1.),(0,-1.5),(0,-2.8)],dress=3);who('hand',[(1.9,-1.1),(0,-1.5)],dress=17);who('captain',[(-.4,-1.)],'cheer',17,face=1.5);foot(6,.36,S,1.2)
    elif k=='lagoon': # a still mirror with a ring of cloud
        D['cut']=[(0,.35,2.45)];base([(0,0,4.)],.42,seed=5,cut=D['cut'],wob=.10);pool(0,.35,2.7,.055,'6f9cf0','fff0dc',GLOW);skerry(-5.1,1.2,.7);skerry(4.6,2.5,.65)
        T([(-3.1,1.4),(-2.3,2.5),(-.6,3.3),(1.5,3.1),(3.2,1.3),(3.2,-.6),(-3.3,-.5)],.95);C_([(-3.,-2.5,.9),(3.,-2.4,1.),(-4.4,2.3,1.),(3.3,3.1,1.),(-5.3,.6,.7)]);boat(-1.1,-.4,.5,.42,.07);pier('bar');lampost(-1.2,-3.1,1.,L);lampost(1.3,-3.,1.,L);lit(4.6,2.5,.6)
        who('woman',[(-1.2,-2.9),(0,-3.2),(1.2,-2.9)],dress=3);who('hand',[(2.6,-1.9)],'idle',17,face=2.2);foot(6,.34,S,1.1)
    elif k=='arch': # a golden ring that once held a star
        base([(0,0,1.9),(2.7,.6,1.2)],.4,seed=3);n=18;o=v(1.25,2.25,-.45)
        for i in range(n):
            a,b=tau*i/n,tau*(i+1)/n
            if i in(3,4):continue
            rod(o+v(cos(a),sin(a),0)*1.95,o+v(cos(b),sin(b),0)*1.95,.22,shade('efbd52',.05),7,caps=i in(2,5))
        for i in range(0,n,3):a=tau*(i+.5)/n;rod(o+v(cos(a),sin(a),0)*2.05,o+v(cos(a),sin(a),0)*2.5,.11,'fff0c0',5,.02)
        C_([(-.9,-1.1,.9),(3.4,-.4,.8)]);T([(-.6,.5)],.8);lit(2.9,.7,.5);foot(5,.34,S,1.2);perch((1.25,.5,4.4))
    elif k=='palma': # one great tree in flower
        base([(0,0,1.75),(-1.7,.7,.85)],.35,seed=1);part(N.cherry,.1,.2,0,1.,0,0,-.05,1.75,1);T([(-1.7,.8)],.8);C_([(1.1,-1.,.8),(-1.,-1.1,.9)]);F(0,0,1.3,8);foot(4,.30,S,1.1)
    else: # two trees and a piece of fallen light
        base([(0,0,1.65),(1.8,.4,.9)],.38,seed=6);T([(-.5,.6),(1.8,.5)],1.05);lit(.5,.0,.75);C_([(-1.,-.9,.9),(1.9,-.7,.8)]);F(.3,.2,1.2,7);foot(4,.30,S,1.1)
def bottle(k):
    """Things dropped into the bottle, and the small people who live on them."""
    T.rng=np.random.default_rng(1100+KINDS.index(k));S='d2a96a';L='ffc46a';N=('5fc46a','3fa355');P=lambda ps,s=1.:[T.paperpalm(x,d,G(x,d)-.04,s*r(.85,1.15)) for x,d in ps]
    def bits(ps):[lump(v(x,.04,-d),(q,q*.7,q),shade(c,.08),9) for x,d,q,c in ps]
    if k=='port': # a heap of sand with somebody's castle, and a street of match boxes
        base([(0,0,3.5),(4.1,1.2,1.7),(-4.1,.9,1.8)],.5,seed=4,paths=[[(0,-3.2),(0,-.6),(-1.9,-.2)],[(0,-.6),(3.6,.7)]],track='dcbc84')
        T.castle(0,1.75,G(0,1.75)-.04,1.06);beacon(4.3,1.5)
        T.matchbox(-2.2,-.2,G(-2.2,-.2)-.03,.84,.25);T.matchbox(2.1,-.5,G(2.1,-.5)-.03,.78,-.2,('d8573f','ffe6b0'));T.spool(-4.3,.9,G(-4.3,.9)-.03,.80,'4f9fd8',.35);T.matchbox(3.5,.2,G(3.5,.2)-.03,.62,-.35,('5aa35c','ffe6b0'))
        P([(-3.1,1.9),(2.9,2.1),(-5.2,1.5)]);T.button_(-1.2,-1.7,G(-1.2,-1.7)-.05,.46,'e2604a');T.coins(1.5,-2.0,G(1.5,-2.)-.05,3,.34)
        pier('boats',L);lampost(-.8,-2.5,1.1,L);lampost(1.,-2.7,1.1,L);who('captain',[(-2.,-.9),(0,-1.),(0,-2.9)],dress=7);who('woman',[(1.9,-1.2),(.2,-1.1)],dress=3);who('lookout',[(3.5,1.1)],'spy',6,face=.6);foot(6,.34,S,1.)
    elif k=='village': # a thimble for a church, reels of thread round the green
        base([(0,0,3.5),(3.4,-.9,1.5),(-3.4,-.8,1.6)],.48,seed=2,paths=[[(0,-3.2),(0,-1.2)],[(-3.,-.9),(3.,-1.)]],track='dcbc84')
        T.thimble(0,1.3,G(0,1.3)-.05,1.05);B(0,G(0,.2)+.42,-.05-.0,.62,.84,.16,'6a4028');face('ffcf70',*[v(.15*cos(-tau*j/9),G(0,.2)+1.75+.15*sin(tau*j/9)*-1,-.33) for j in range(9)][::-1],wind=GLOW)
        T.spool(-2.3,-.1,G(-2.3,-.1)-.03,.88,'e0524a',.3);T.spool(2.35,-.15,G(2.35,-.15)-.03,.88,'5aa35c',-.3);T.spool(-3.9,-1.2,G(-3.9,-1.2)-.03,.66,'f0b53a',.5);T.matchbox(3.8,-1.1,G(3.8,-1.1)-.03,.62,-.4,('8f5ab0','ffe6b0'));T.button_(0,-.75,G(0,-.75)-.02,.72,'3fa7c8')
        garland((-2.3,G(-2.3,-.1)+1.5,.1),(2.35,G(2.35,-.15)+1.5,.15),10,.16);P([(-1.9,2.4),(2.2,2.2),(-4.8,-.3)]);pier('deck',L);lampost(-.8,-2.4,1.1,L);lampost(.9,-2.4,1.1,L)
        who('woman',[(-1.9,-1.2),(0,-1.7),(0,-2.8)],dress=3);who('hand',[(1.9,-1.2),(0,-1.7)],dress=7);who('captain',[(-.9,-1.4)],'cheer',16,face=1.3);foot(5,.34,S,1.)
    elif k=='lagoon': # a pocket watch on its back. People have moved in between the hours
        base([(0,0,3.35)],.30,seed=5,wob=.03);T.watch(0,.15,.16,1.0);skerry(-.2,5.3,.9,.2)
        T.links(1.2,5.0,[(0,0),(.55,.1),(1.05,-.15),(1.6,-.3),(2.15,-.2),(2.7,-.45),(3.2,-.8)]);also(3.2,4.7,.7);P([(-2.4,-2.1),(-2.9,1.1)],.62)
        T.matchbox(1.55,1.35,.62,.50,-.3,('d8573f','ffe6b0'));T.spool(-1.5,1.5,.62,.52,'f0b53a',.3)
        pier('bar');who('woman',[(-.9,-1.4),(.9,-1.3)],dress=3,lift=.32);who('hand',[(1.6,.5)],'idle',7,face=2.2,lift=.32);foot(5,.28,S,.9);perch((0,-4.6,.9))
    elif k=='arch': # a key that opens nothing here
        base([(0,0,1.9),(2.7,.6,1.2)],.4,seed=3);T.bigkey(.35,.15,G(.35,.15)-.15,1.12,.18);T.coins(2.9,.6,G(2.9,.6)-.05,4,.62);T.nib(-1.15,.75,G(-1.15,.75)-.1,.62,.6);P([(-1.,-.7)],.72)
        bits([(3.9,-.3,.16,'f0b53a'),(-1.9,-1.3,.14,'e2604a')]);foot(5,.30,S,1.);perch((1.9,.15,4.9))
    elif k=='palma': # a chess knight on watch
        base([(0,0,1.75),(-1.7,.7,.85)],.35,seed=1);T.knight(.15,.25,G(.15,.25)-.06,1.12,.45);T.rook(-1.75,.75,G(-1.75,.75)-.05,.78);T.button_(1.25,-.95,G(1.25,-.95)-.03,.36,'8fc46a');foot(4,.28,S,1.);perch((.15,.25,4.1))
    else: # coins and matches under a paper palm
        base([(0,0,1.65),(1.8,.4,.9)],.38,seed=6);T.coins(-.45,.35,G(-.45,.35)-.05,7,.74);T.matches(1.85,.45,G(1.85,.45),.72);P([(.75,.75)],.95);T.die(.45,-.85,G(.45,-.85)-.06,.42,.5);glowing(1.85,.45,2.2,1.8);foot(4,.28,S,1.)
def chart(k):
    """Signs of a map that stood up: mountains with hatching, trees of two cards, a town out of a pop-up book."""
    P_.rng=np.random.default_rng(1200+KINDS.index(k));T.rng=np.random.default_rng(1250+KINDS.index(k));S='7f93c0';L='ffd27a';Q=P_
    pk=lambda ps:[Q.peak(x,d,G(x,d)-.08,s,h) for x,d,s,h in ps];tr=lambda ps,s=1.:[Q.treelet(x,d,G(x,d)-.02,s*r(.85,1.12)) for x,d in ps];cd=lambda x,d,w,h,s=1.,yaw=0.,*a,**kw:Q.card(x,d,G(x,d)-.02,w,h,s,yaw,*a,**kw)
    if k=='port': # the town that was on the cover of the atlas
        base([(0,0,3.5),(4.1,1.2,1.7),(-4.1,.9,1.8)],.5,seed=4,paths=[[(0,-3.2),(0,-.6),(-1.9,-.2)],[(0,-.6),(3.6,.7)]],track='ecd9ac')
        cd(0,1.5,2.3,1.5,1.,0.,Q.PAPER,Q.RED,deep=1.1);cd(-1.25,1.6,.9,2.1,1.,.1,Q.CREAM,Q.BLUE,'tower',.9);cd(1.3,1.65,.9,1.8,1.,-.1,Q.CREAM,Q.BLUE,'tower',.9);beacon(4.3,1.5)
        cd(-2.3,-.1,1.25,.95,1.,.25,Q.PAPER,Q.BLUE);cd(2.1,-.4,1.2,.9,1.,-.2,Q.PAPER,'d99a3c');cd(-4.3,.8,1.15,.9,1.,.35,Q.CREAM,Q.RED);cd(3.4,.2,.9,.8,.9,-.35,Q.PAPER,'7ba06a')
        tr([(-3.2,1.9),(2.7,2.1),(-5.1,1.4),(-3.3,-1.3),(4.9,.6)]);Q.scroll(1.5,-1.9,G(1.5,-1.9)-.02,.42,.3);Q.rose(-.9,-1.6,G(-.9,-1.6)+.0,.62)
        pier('boats',L);lampost(-.8,-2.5,1.1,L);lampost(1.,-2.7,1.1,L);who('captain',[(-2.,-.9),(0,-1.),(0,-2.9)],dress=4);who('woman',[(1.9,-1.2),(.2,-1.1)],dress=3);who('lookout',[(3.5,1.1)],'spy',6,face=.6);foot(6,.30,S,1.)
    elif k=='village': # a church with two steeples and the mapmaker's hills behind it
        base([(0,0,3.5),(3.4,-.9,1.5),(-3.4,-.8,1.6)],.48,seed=2,paths=[[(0,-3.2),(0,-1.2)],[(-3.,-.9),(3.,-1.)]],track='ecd9ac')
        pk([(-1.3,2.2,.92,2.5),(.5,2.5,1.05,2.9),(2.,2.0,.78,2.2)]);cd(0,.35,1.5,1.15,1.,0.,Q.PAPER,Q.RED,deep=1.3);Q.spirelet(-.95,.45,G(-.95,.45)-.05,.78);Q.spirelet(.95,.45,G(.95,.45)-.05,.78)
        cd(-2.5,-.2,1.1,.85,1.,.3,Q.CREAM,'d99a3c');cd(2.45,-.2,1.1,.85,1.,-.3,Q.CREAM,Q.BLUE);cd(-3.9,-1.1,.95,.8,.9,.45,Q.PAPER,Q.RED);cd(3.8,-1.1,.95,.8,.9,-.45,Q.PAPER,'7ba06a')
        garland((-2.5,G(-2.5,-.2)+1.35,.25),(2.45,G(2.45,-.2)+1.35,.25),10,.16);tr([(-3.1,1.1),(3.2,.9),(-4.7,-.4),(4.5,-.6),(-1.4,-1.8)]);pier('deck',L);lampost(-.8,-2.4,1.1,L);lampost(.9,-2.4,1.1,L)
        who('woman',[(-1.9,-1.2),(0,-1.7),(0,-2.8)],dress=3);who('hand',[(1.9,-1.2),(0,-1.7)],dress=4);who('captain',[(-.9,-1.4)],'cheer',16,face=1.3);foot(5,.30,S,1.)
    elif k=='lagoon': # somebody knocked an inkwell over, and the lake is still wet
        base([(0,0,3.35)],.34,seed=5,wob=.10);skerry(-.2,5.3,.9,.2);y=G(0,0)
        with at(-1.55,1.35,y+.95,.55):
            with geo.at((0,0,0),0,1.):
                for a,b,q,p,c in((-1.05,-.1,1.02,1.02,'2b4488'),(-.1,.55,1.02,.64,'3a5cb0'),(.55,.72,.74,.74,'f2c054'),(.72,.90,.74,.66,'b9822e')):rod((a,-.05,0),(b,-.05,0),q,shade(c,.04),8,p)
                rod((.88,-.05,0),(.92,-.05,0),.52,'141b3c',8)
        pool(.55,-.15,1.75,y+.05,'2f4a9a','9fb6e8');also(0,0,3.2)
        tr([(-2.5,-1.1),(2.5,.9),(2.1,1.8),(-.1,2.5)]);cd(2.35,-1.1,1.0,.8,.92,-.5,Q.PAPER,Q.RED);Q.scroll(-1.,-2.1,G(-1.,-2.1)-.02,.5,-.3);Q.feather((1.2,y+.10,-1.9),(2.6,y+1.9,-3.1),.8)
        pier('bar');who('woman',[(-1.9,-1.4),(-.9,-2.3)],dress=3);who('hand',[(2.3,-.2)],'idle',7,face=2.2);foot(5,.28,S,.9);perch((0,-4.6,.9))
    elif k=='arch': # dividers that were never picked up again
        base([(0,0,1.9),(2.7,.6,1.2)],.4,seed=3);Q.divider(.9,.3,G(.3,.3)-.25,1.,.16,1.75,4.4);pk([(-.55,.75,.55,1.9)]);tr([(2.9,.9),(2.6,-.2),(-.9,-.6)],.9);Q.scroll(.7,-1.,G(.7,-1.)-.02,.5,.25,Q.BLUE);foot(5,.30,S,1.);perch((.9,.3,5.2))
    elif k=='palma': # the sign for mountains
        base([(0,0,1.75),(-1.7,.7,.85)],.35,seed=1);pk([(.15,.35,1.0,3.1),(-.85,.55,.66,2.2),(1.0,.5,.56,1.9),(-1.9,.8,.5,1.7)]);tr([(-.6,-.9),(.7,-.9),(1.2,-.4)],.85);foot(4,.28,S,1.);perch((.15,.35,3.2))
    else: # the sign for woods, and where the treasure is
        base([(0,0,1.65),(1.8,.4,.9)],.38,seed=6);tr([(-.9,.5),(-.25,.9),(.5,.75),(-.95,-.3),(1.9,.7)],1.1);Q.needle(1.75,.1,G(1.75,.1)-.02,.66,.5);y=G(.2,-.65)+.03
        for s in(-1,1):Q.stroke(v(.2-.42,y,.65-.42*s),v(.2+.42,y,.65+.42*s),.20,Q.RED,Y)
        glowing(1.75,.1,1.4,1.2);foot(4,.28,S,1.)
SETS=[coral,jungle,storm,ice,fire,ghost,temple_sea,abyss,starfall,sky,bottle,chart]
DRESS=[4,18,9,6,10,11,17,19,9,17,7,4]
# Dim seas are lifted: in battle an island must still read against dark water.
LIFT=[1.,1.06,1.22,1.,1.45,1.3,1.,1.2,1.15,1.,1.16,1.06]
def refine(tri,col,most=1.15):
    """Corner light needs corners: cut every long edge of the ground."""
    for _ in range(6):
        e=np.linalg.norm(np.roll(tri,-1,1)-tri,axis=-1);k=e.argmax(1);cut=(e.max(1)>most)&(col[:,0,3]<FLOW)&(np.abs(np.cross(tri[:,1]-tri[:,0],tri[:,2]-tri[:,0])[:,1])>.12)
        if not cut.any():break
        t,j=tri[cut],k[cut];n=np.arange(len(t));a,b,c=t[n,j],t[n,(j+1)%3],t[n,(j+2)%3];m=(a+b)*.5
        tri=np.concatenate([tri[~cut],np.stack([a,m,c],1),np.stack([m,b,c],1)]);col=np.concatenate([col[~cut],*W.halves(col[cut],k[cut])])
    return tri.astype('f'),col
def draw(z,j):
    kind=KINDS[j];W.sea=z;W.rng=np.random.default_rng(400+z*10+j);geo.R.seed(700+z*10+j);chunks.clear();shores.clear();LAND.clear();CONES.clear();D.clear()
    D.update(lobes=[],lamps=[],smoke=[],fires=[],folk=[],perch=[],pier=0,dress=[DRESS[z]]);SETS[z](kind);take()
    return np.concatenate([c[0] for c in chunks]).astype('f'),np.concatenate([c[1] for c in chunks])
def make(z):
    book={}
    for j,kind in enumerate(KINDS):
        tri,col=draw(z,j)
        # Only the fixed battle pitch and the low victory shot look at these.
        tri,col=light(*refine(tri,col),z);c=col.astype(float);k=(c[:,0,3]<FLOW);c[k,:,:3]*=LIFT[z];write('isle%d_%s'%(z,kind),tri,np.clip(c,0,255).astype('u1'))
        if not D['perch']:D['perch']=[[round(x,2),.3,round(-d,2)] for x,d,q in D['shape'][:2]]
        book['%d_%s'%(z,kind)]={'r':D['r'],'lobes':[[round(a,2),round(-b,2),q] for a,b,q in D['lobes']],**{q:D[q] for q in('lamps','smoke','fires','folk','perch')},**({'turtle':D['turtle']} if 'turtle' in D else {}),**({'light':D['light']} if 'light' in D else {})}
    return book
def afloat():
    """A buoy with a lamp, and what a wreck leaves behind. isle_life.gd scatters them."""
    def out(name):take();tri=np.concatenate([c[0] for c in chunks]).astype('f');col=np.concatenate([c[1] for c in chunks]);chunks.clear();write(name,*light(tri,col,0))
    W.sea=0;W.rng=np.random.default_rng(9);chunks.clear()
    rod(v(0,-.12,0),v(0,.16,0),.34,'d8402f',9,.32);rod(v(0,.16,0),v(0,.24,0),.32,'fff3d8',9,.24)
    for q in range(3):a=q*tau/3;rod(v(.22*cos(a),.2,.22*sin(a)),v(.07*cos(a),.92,.07*sin(a)),.03,'d8402f',4)
    rod(v(0,.55,0),v(0,.60,0),.17,'fff3d8',8);rod(v(0,.90,0),v(0,1.10,0),.09,'ffc45a',6,wind=GLOW);rod(v(0,1.10,0),v(0,1.22,0),.13,DARK,6,.02);out('isle_buoy')
    rod(v(-.62,.02,.10),v(.58,.06,-.12),.10,'8d6a48',6,.07);rod(v(.10,.06,-.05),v(.34,.22,.22),.035,'8d6a48',4,.02);B(.05,.04,.36,.86,.05,.16,'a5713f')
    rod(v(-.38,-.05,-.34),v(.02,-.02,-.46),.16,'9a5c31',9);rod(v(-.31,-.045,-.36),v(-.25,-.04,-.38),.17,DARK,9);out('isle_flotsam')
    W.sea=0;N.turtlehead();take();tri=np.concatenate([c[0] for c in chunks]).astype('f');col=np.concatenate([c[1] for c in chunks]);chunks.clear();write('isle0_turtle',*light(tri,col,0,trim=False))
    W.sea=3;floe(0,0,.62);floe(.85,.35,.26);out('isle_floe')
    reef()
def reef():
    """The stones that stand off the islands of the Starfall Sea. The older seas have theirs from atelier46.py."""
    W.sea=8;W.rng=np.random.default_rng(19);chunks.clear();rock(-.25,.1,.46);rock(.42,-.15,.34,tall=1.5);rock(.1,.5,.28);take()
    k=len(geo.colors);glowreef(.05,-.35,0,.42,'58f2dc');geo.colors[k:]=[q[:3]+b'\x00' for q in geo.colors[k:]];take()
    tri=np.concatenate([c[0] for c in chunks]).astype('f');col=np.concatenate([c[1] for c in chunks]);chunks.clear();col=col.copy();col[...,3]=0;write('craft_reef8',tri,col)
def reef9():
    """Off the islands of the Sky Sea lie small banks of cloud round a white stone."""
    W.sea=9;W.rng=np.random.default_rng(23);chunks.clear();rock(-.2,.1,.44,'e6dccb',tall=1.3);puff(.25,-.15,.62);puff(-.35,-.25,.45);take()
    tri=np.concatenate([c[0] for c in chunks]).astype('f');col=np.concatenate([c[1] for c in chunks]);chunks.clear();col=col.copy();col[...,3]=0;write('craft_reef9',tri,col)
def reef10():
    """What lies in the shallows of the bottle: a bead, a button and a lump of sand."""
    W.sea=10;W.rng=np.random.default_rng(29);T.rng=np.random.default_rng(31);chunks.clear();rock(-.1,.2,.40,'d2a96a');T.button_(.42,-.18,.06,.34,'e2604a');T.marble(-.42,-.25,-.02,.26);take()
    tri=np.concatenate([c[0] for c in chunks]).astype('f');col=np.concatenate([c[1] for c in chunks]);chunks.clear();col=col.copy();col[...,3]=0;write('craft_reef10',tri,col)
def reef11():
    """Small rocks a mapmaker dots along a coast: ink stone, bare paper on the tips."""
    W.sea=11;W.rng=np.random.default_rng(37);chunks.clear()
    for x,d,s,h in((-.22,.1,.42,.62),(.40,-.16,.30,.46),(.05,-.42,.24,.36)):P_.peak(x,d,-.06,s,h/s,.05,('93a5cc','7f93c0','5a6fa6'),True,5)
    take();tri=np.concatenate([c[0] for c in chunks]).astype('f');col=np.concatenate([c[1] for c in chunks]);chunks.clear();col=col.copy();col[...,3]=0;write('craft_reef11',tri,col)
if __name__=='__main__':
    if not sys.argv[1:]:afloat()
    if sys.argv[1:]==['afloat']:afloat();sys.exit()
    if sys.argv[1:]==['reef']:reef();reef9();reef10();reef11();sys.exit()
    path=ART/'shores.json';book=json.loads(path.read_text()) if path.exists() else {}
    for q in sys.argv[1:] or range(len(SETS)):book.update(make(int(q)))
    path.write_text(json.dumps(dict(sorted(book.items())),separators=(',',':')))
