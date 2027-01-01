"""The wall of water of Hai Than (kings.gd draws it for the tide). He himself is tools/beast_seagod.py.
blender -b --factory-startup --python tools/seagod.py
Alpha: 200 water."""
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
LIFT=set()
def save(name,m):
    t,c=m;t=t+A(0,.45*(name in LIFT),0);keep=t[:,:,1].max(1)>(-.25 if name in LIFT else -9);t,c=t[keep],c[keep];n=len(t)*3;c=np.repeat(np.clip(c,0,255).astype('u1')[:,None],3,1);(out/(name+'.geo')).write_bytes(struct.pack('<I',n)+t[:,::-1].astype('<f4').tobytes()+c.tobytes());print('GOD',name,len(t),'triangles',np.round(t.reshape(-1,3).min(0),2),np.round(t.reshape(-1,3).max(0),2))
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
save('deep47_god_wave',wave)
