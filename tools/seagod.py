"""Hải Thần, lord of the seventh sea: a crowned giant who stands waist deep and holds a trident.
blender -b --factory-startup --python tools/seagod.py
Flesh is one smooth distance field, meshed and thinned so the facets stay large. Metal is added on top.
He faces +x. Parts share the ship frame: god (body), god_arm (origin at the right shoulder), god_trident
(origin in the fist), god_plate (armour) and god_wave. titan4 is all of them at rest, for cards and trophies.
Alpha: 0 skin, 40 beard and hair that drift, 100 eyes, 120 gold, 160 glow, 200 water."""
import bpy,struct,openvdb
import numpy as np
from math import pi,tau,sin,cos
from pathlib import Path
out=Path(__file__).resolve().parents[1]/'game/art'
A=lambda *q:np.array(q,float)
def hexa(c):return np.array(list(bytes.fromhex(c)),float)
SKIN,DARK,HAIR,FOAM='2f9fa6','1f7486','e9fbf4','b5efe6'
GOLD,GLOW,NAVY='f2b63c','6ffcf2','1b3f63'
RNG=np.random.default_rng(4)
class Field:
    def __init__(s):s.p=[]
    def ball(s,c,r,col,tag=0,k=.16):s.p.append(('e',A(*c),A(*r),col,tag,k));return s
    def limb(s,a,b,ra,rb,col,tag=0,k=.16):s.p.append(('c',A(*a),A(*b),(ra,rb),col,tag,k));return s
    def one(s,q,P):
        if q[0]=='e':
            d=(P-q[1])/q[2];n=np.linalg.norm(d,axis=-1);return (n-1)*q[2].min()*np.where(n>1e-6,1,1)*1.0
        a,b,(ra,rb)=q[1],q[2],q[3];ab=b-a;t=np.clip(((P-a)@ab)/(ab@ab),0,1);return np.linalg.norm(P-a-t[...,None]*ab,axis=-1)-(ra+(rb-ra)*t)
    def mesh(s,tris,vox=.06,smooth=True):
        lo=np.min([np.minimum(q[1],q[2] if q[0]=='c' else q[1]-q[2])-(max(q[3]) if q[0]=='c' else 0) for q in s.p],0)-.3
        hi=np.max([np.maximum(q[1],q[2] if q[0]=='c' else q[1]+q[2])+(max(q[3]) if q[0]=='c' else 0) for q in s.p],0)+.3
        n=np.ceil((hi-lo)/vox).astype(int);P=np.stack(np.meshgrid(*[lo[i]+np.arange(n[i])*vox for i in range(3)],indexing='ij'),-1)
        D=np.full(P.shape[:3],9.)
        for q in s.p:
            d=s.one(q,P);k=q[-1];h=np.clip(k-np.abs(D-d),0,None)/k;D=np.minimum(D,d)-h*h*k*.25
        g=openvdb.FloatGrid(9.);g.copyFromArray(D.astype('f'));v,t,f=g.convertToPolygons(0.)
        v=v*vox+lo;me=bpy.data.meshes.new('f');me.from_pydata(v.tolist(),[],[tuple(x) for x in f]+[tuple(x) for x in t]);me.update()
        ob=bpy.data.objects.new('f',me);bpy.context.collection.objects.link(ob);m=ob.modifiers.new('d','DECIMATE');m.ratio=min(1,tris/(2*len(f)+len(t)))
        me=ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();me.calc_loop_triangles()
        V=np.array([w.co for w in me.vertices]);T=np.array([x.vertices for x in me.loop_triangles]);tri=V[T];c=tri.mean(1)
        near=np.argmin([s.one(q,c) for q in s.p],0);col=np.array([[*hexa(s.p[i][-3]),s.p[i][-2]] for i in near])
        n_=np.cross(tri[:,1]-tri[:,0],tri[:,2]-tri[:,0]);e=1e-3
        grad=np.stack([np.min([s.one(q,c+e*np.eye(3)[i]) for q in s.p],0)-np.min([s.one(q,c-e*np.eye(3)[i]) for q in s.p],0) for i in range(3)],-1)
        flip=(n_*grad).sum(-1)<0;tri[flip]=tri[flip][:,::-1]
        col[:,:3]*=RNG.uniform(.95,1.05,(len(col),1));bpy.data.objects.remove(ob);return tri,col
def grid(pt,n,m,col,tag=0,closed=True):
    P=np.array([[pt(i/n,j/m) for i in range(n+1)] for j in range(m+1)]);t=[];c=[]
    for j in range(m):
        for i in range(n):
            a,b,d,e=P[j,i],P[j,i+1],P[j+1,i+1],P[j+1,i];q=hexa(col((i+.5)/n,(j+.5)/m) if callable(col) else col)*RNG.uniform(.95,1.05)
            t+=[(a,b,d),(a,d,e)];c+=[(*q,tag)]*2
    return np.array(t),np.array(c)
def tube(path,rad,col,tag=0,n=8,m=8):
    def pt(u,t):
        d=path(min(1,t+.01))-path(max(0,t-.01));d/=np.linalg.norm(d);s=np.cross(d,A(0,0,1) if abs(d[2])<.9 else A(1,0,0));s/=np.linalg.norm(s);w=np.cross(d,s);return path(t)+rad(t)*(s*cos(u*tau)+w*sin(u*tau))
    return grid(pt,n,m,col,tag)
def rod(a,b,ra,rb,col,tag=0,n=8):a,b=A(*a),A(*b);return tube(lambda t:a+(b-a)*t,lambda t:ra+(rb-ra)*t,col,tag,n,1)
def blob(c,r,col,tag=0,n=10,m=7):return grid(lambda u,t:A(*c)+A(*r)*A(cos(u*tau)*sin(pi*t),-cos(pi*t),sin(u*tau)*sin(pi*t)),n,m,col,tag)
def horn(a,b,c,r,col,tag=0,n=7,m=7):a,b,c=A(*a),A(*b),A(*c);return tube(lambda t:a*(1-t)**2+2*b*t*(1-t)+c*t*t,lambda t:.012+r*(1-t)**.9,col,tag,n,m)
def join(q):return np.concatenate([x[0] for x in q]),np.concatenate([x[1] for x in q])
def shade(m,origin=(0,0,0)):
    """Soft occlusion from the figure itself, so folds and the underside read."""
    from mathutils.bvhtree import BVHTree
    from mathutils import Vector
    t,c=m;b=BVHTree.FromPolygons([tuple(p) for p in t.reshape(-1,3)],[(3*i,3*i+1,3*i+2) for i in range(len(t))]);n=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]);n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9);mid=t.mean(1);c=c.copy()
    for i in range(len(t)):
        if c[i,3] in(100,160,200):continue
        occ=w=0.
        for k in range(20):
            y=(k+.5)/20;r=(1-y*y)**.5;d=A(cos(k*2.4)*r,y,sin(k*2.4)*r);wt=max(.05,n[i]@d+.4);h=b.ray_cast(Vector(mid[i]+n[i]*.02),Vector(d));w+=wt
            if h[0] is not None:occ+=wt*np.exp(-h[3]/.9)*(.35 if c[i,3]==40 else 1)
        c[i,:3]*=1-.62*occ/w
    return t,c
LIFT={'deep47_god','deep47_god_plate','titan4'}
def save(name,m):
    t,c=m;t=t+A(0,.45*(name in LIFT),0);keep=t[:,:,1].max(1)>(-.25 if name in LIFT else -9);t,c=t[keep],c[keep];n=len(t)*3;c=np.repeat(np.clip(c,0,255).astype('u1')[:,None],3,1);(out/(name+'.geo')).write_bytes(struct.pack('<I',n)+t[:,::-1].astype('<f4').tobytes()+c.tobytes());print('GOD',name,len(t),'triangles',np.round(t.reshape(-1,3).min(0),2),np.round(t.reshape(-1,3).max(0),2))
# ------------------------------------------------------------------ body and head
f=Field()
f.limb((-.05,-1.,0),(0,1.,0),1.02,.98,SKIN,k=.3).ball((.0,1.95,0),(.92,.95,1.42),SKIN,k=.35)
for s in(-1,1):
    f.ball((.70,2.22,.56*s),(.50,.42,.56),SKIN,k=.045).limb((-.1,2.75,.35*s),(-.05,2.55,1.35*s),.42,.36,SKIN,k=.25)
    for j in range(3):f.ball((.97-.03*j,1.36-.42*j,.25*s),(.24,.19,.23),SKIN,k=.03)
    f.limb((.35,1.5,.95*s),(.45,.4,.75*s),.30,.24,SKIN,k=.15)
f.limb((0,2.7,0),(.18,3.35,0),.46,.42,SKIN,k=.2).ball((.30,3.78,0),(.60,.70,.53),SKIN,k=.12)
f.ball((.80,3.98,0),(.17,.11,.46),SKIN,k=.10).limb((.86,3.92,0),(1.03,3.62,0),.09,.14,SKIN,k=.06)
for s in(-1,1):f.ball((.70,3.60,.28*s),(.20,.15,.17),SKIN,k=.10).ball((.24,3.80,.55*s),(.13,.22,.09),DARK,k=.05)
# The left arm calls the wave: raised, fingers spread.
f.ball((0,2.55,-1.62),(.56,.55,.55),SKIN,k=.2).limb((0,2.6,-1.75),(-.10,3.25,-2.75),.40,.33,SKIN,k=.15).ball((.10,3.05,-2.25),(.32,.34,.36),SKIN,k=.15)
f.limb((-.10,3.25,-2.75),(.25,4.55,-3.05),.35,.21,SKIN,k=.14).ball((.27,4.80,-3.08),(.17,.28,.27),SKIN,k=.10)
for j,(dy,dz) in enumerate(((.62,.26),(.72,.08),(.70,-.12),(.56,-.30))):f.limb((.28,4.95,-3.08+dz*.6),(.42,4.88+dy,-3.08+dz*1.5),.085,.055,SKIN,k=.04)
f.limb((.30,4.75,-2.90),(.52,4.98,-2.62),.085,.055,SKIN,k=.04)
body=[f.mesh(5200)]
# Fins on forearm and back
for t in np.linspace(0,1,5):a=A(-.10,3.25,-2.75)*(1-t)+A(.25,4.55,-3.05)*t;body.append(horn(a+A(-.2,.0,-.1),a+A(-.45,.1,-.3),a+A(-.78+.2*t,.50,-.45),.15,'2bd0c4'))
for t in np.linspace(0,1,6):a=A(-.85,.6+2.2*t,0);body.append(horn(a,a+A(-.45,.25,0),a+A(-1.0+.35*abs(t-.4),.85,0),.26,'2bd0c4'))
for s in(-1,1):
    body.append(blob((.83,3.80,.215*s),(.07,.06,.115),GLOW,100,8,5));body.append(horn((.92,4.00,.03*s),(.95,4.08,.30*s),(.62,4.32,.62*s),.085,HAIR))
    for j in range(3):body.append(horn((.18,3.86-.1*j,.60*s),(.0,4.0-.05*j,.85*s),(-.34,4.22-.24*j,1.12*s),.10,'2bd0c4'))
# Moustache and a beard of long waves, with foam between the dark locks
for s in(-1,1):body.append(horn((.98,3.50,.08*s),(1.12,3.30,.45*s),(.86,2.80,.86*s),.14,HAIR,40,7,8))
for row,(k,ln,x0) in enumerate(((7,1.75,.70),(6,2.10,.86),(5,1.60,.98))):
    for j in range(k):
        u=(j+.5)/k*2-1;z=.50*u*(1-.12*row);l=ln*(1-.32*u*u)
        body.append(horn((x0-.30*u*u,3.42-.06*row,z),(x0+.42,3.2-l*.45,z*1.45+.10*sin(j*2.1+row)),(x0+.20+.16*sin(j*1.7+row),3.30-l,z*1.15+.22*sin(j*2.4+row)),.185-.02*row,[HAIR,FOAM,'d3f6ec'][(j+row)%3],40,5,6))
for j in range(15):
    a=pi*.36+(j+.5)/15*pi*1.28;c,s=cos(a),sin(a);l=1.25+.45*sin(j*1.9)
    body.append(horn((.22+.48*c,4.18,.50*s),(-.10+.95*c,3.6,.98*s),(-.42+.78*c,4.0-l*1.35,1.05*s+.2*sin(j*2.3)),.235,[HAIR,FOAM,'d3f6ec'][j%3],40,5,5))
body.append(blob((.22,4.12,0),(.58,.42,.56),HAIR,40,14,8))
# Crown: a gold band, tall coral points and a sea stone in each
band=lambda u,t:A(.24+(.625+.05*t)*cos(u*tau),4.22+.24*t,(.60+.05*t)*sin(u*tau))
body.append(grid(band,20,1,GOLD,120))
for j in range(9):
    a=j*tau/9;c,s=cos(a),sin(a);h=1.15 if j==0 else (.95 if j in(1,8) else .72);b=A(.24+.66*c,4.42,.63*s)
    body.append(horn(b,b+A(.10*c,h*.55,.10*s),b+A(.24*c,h,.24*s),.125,GOLD,120,6,4));body.append(blob(b+A(.06*c,.02,.06*s),(.085,.10,.085),GLOW if j%2==0 else 'ff6f61',160 if j%2==0 else 120,7,5))
torso=shade(join(body))
# ------------------------------------------------------------------ armour, a part of its own
p=[]
shell=lambda s:(lambda u,t:A(.02+.70*cos(u*tau)*sin(t*pi*.5),2.60+.62*cos(t*pi*.5)-.05,s*(1.62+.10*cos(t*pi*.5))+.70*sin(u*tau)*sin(t*pi*.5)))
for s in(-1,1):
    p.append(grid(shell(s),12,4,lambda u,t:GOLD if t>.72 or (.42<t<.52) else NAVY,120))
    for j in range(5):a=(j-2)*.55;p.append(horn((.02+.66*sin(a),2.68,s*(1.68+.62*cos(a))),(.02+.9*sin(a),2.72,s*(1.68+.95*cos(a))),(.02+.95*sin(a),3.10,s*(1.72+1.18*cos(a))),.10,GOLD,120,6,4))
p.append(tube(lambda t:A(.25+.80*cos((t-.5)*2.5),2.78-.55*cos((t-.5)*2.5),1.45*sin((t-.5)*2.5)/sin(1.25)),lambda t:.10,GOLD,120,7,14))
p.append(blob((1.13,2.08,0),(.16,.30,.27),GLOW,160,8,6));p.append(blob((1.05,2.08,0),(.15,.40,.37),GOLD,120,10,6))
p.append(grid(lambda u,t:A(1.10*cos(u*tau),.02+.34*t,1.10*sin(u*tau)),20,1,GOLD,120))
for j in range(12):
    a=(j+.5)*tau/12;c,s=cos(a),sin(a);p.append(grid(lambda u,t:A((1.12+.12*t)*c-(u-.5)*(.56-.30*t)*s,.05-1.0*t,(1.12+.12*t)*s+(u-.5)*(.56-.30*t)*c),1,2,NAVY if j%2 else '2b6c8c',120))
plate=shade(join(p))
# ------------------------------------------------------------------ right arm and trident
f=Field();f.ball((0,0,0),(.55,.55,.53),SKIN,k=.2).limb((0,0,.10),(.35,-.72,.85),.40,.33,SKIN,k=.15).ball((.32,-.28,.5),(.33,.36,.33),SKIN,k=.12)
f.limb((.35,-.72,.85),(1.35,-.10,.95),.34,.21,SKIN,k=.14).ball((1.55,.0,.95),(.27,.25,.25),SKIN,k=.10)
for j in range(4):f.limb((1.52+.02*j,.17-.115*j,1.19),(1.80,.15-.115*j,.98),.075,.07,SKIN,k=.03)
arm=[f.mesh(1500)]
for t in np.linspace(0,1,4):a=A(.35,-.72,.85)*(1-t)+A(1.35,-.10,.95)*t;arm.append(horn(a+A(-.02,-.15,.15),a+A(-.1,-.35,.35),a+A(-.35,-.30,.65-.2*t),.14,'2bd0c4'))
arm.append(tube(lambda t:A(1.02,-.30,.92)+A(.26,.16,.03)*t,lambda t:.285,GOLD,120,9,1));arm=shade(join(arm))
# Fist at the origin, points up and forward
q=[];up=A(.42,.907,0);S=lambda d,x=0.,z=0.:up*d+A(.907,-.42,0)*x+A(0,0,1)*z
q.append(rod(S(-2.35),S(2.55),.095,.095,GOLD,120,8));q.append(horn(S(-2.3),S(-2.55),S(-2.95),.15,GOLD,120));q.append(blob(S(2.45),(.24,.24,.24),GLOW,160,8,6))
for d in(-1.1,-.45,.45,1.1,1.75):q.append(rod(S(d-.07),S(d+.07),.135,.135,'c98a22',120,8))
q.append(tube(lambda t:S(2.62+.34*abs(2*t-1)**2,0,(2*t-1)*.86),lambda t:.115,GOLD,120,7,10))
for z,h in((-.86,1.25),(0,1.75),(.86,1.25)):
    b=2.62+(.34 if z else 0);q.append(rod(S(b,0,z),S(b+h*.62,0,z*1.02),.10,.075,GOLD,120,7))
    t0,t1=b+h*.55,b+h;P=[S(t1,0,z*1.02)];w=.30
    for s in(-1,1):
        a,c,d,e=S(t1,0,z*1.02),S(t0-.10,0,z*1.02+w*s),S(t0+.12,.10,z*1.02),S(t0+.12,-.10,z*1.02)
        q.append((np.array([(a,c,d),(a,e,c)]),np.array([(*hexa('ffe08a'),120),(*hexa(GOLD),120)])))
trident=shade(join(q))
# ------------------------------------------------------------------ the wave at his back
def sheet(u,t):
    a=(u-.5)*2.7;w=cos(a*.62);h=(3.9+.40*sin(u*17))*w**.8;x=-1.55-1.1*w;ang=t*3.6
    r=h*.36;y=-.7+(h+.7)*min(1,t/.62)-(0 if t<.62 else r*(1-cos((t-.62)/.38*2.6)));dx=.55*sin(t*2.2)+(0 if t<.62 else r*1.35*sin((t-.62)/.38*2.4)+.25*(t-.62))
    return A(x+dx+.10*sin(u*23+t*4),y,(2.9+.35*t)*sin(a)*1.02)
wave=grid(sheet,26,10,lambda u,t:['0e4a7c','125b90','166fa4','1b86b6','239dc4','2fb4cd','45c8d2','66dad8','b9f4ea','ffffff'][min(9,int(t*10))],200)
back=(wave[0][:,::-1].copy(),wave[1].copy());wave=(wave[0],wave[1])
spray=[]
for i in range(22):
    u=RNG.uniform(.08,.92);b=sheet(u,.80)+RNG.uniform(-.35,.35,3)+A(.2,.35,0);r=RNG.uniform(.05,.13);spray.append(blob(b,(r,r,r),'f4fffc',200,6,4))
wave=join([wave]+spray)
SH=A(.05,2.62,1.62);FIST=A(1.62,-.02,.98)
save('deep47_god',torso);save('deep47_god_plate',plate);save('deep47_god_arm',arm);save('deep47_god_trident',trident);save('deep47_god_wave',wave)
save('titan4',join([torso,plate,(arm[0]+SH,arm[1]),(trident[0]+SH+FIST,trident[1]),wave]))
