"""Sculpting kit for the big creatures. Import inside Blender 4.5 (-b --factory-startup --python).
Field: a smooth union of balls and limbs, meshed and thinned so the facets stay large.
sweep/leaf/horn/blob add crisp parts. A mesh is (triangles[n,3,3], colour+tag[n,4]).
Tag = (stuff*4+part)*6, read back in titan.gdshader. Stuff: 0 hide, 1 fin, 2 horn, 3 eye, 4 glow,
5 mouth, 6 fire feather, 7 ice, 8 metal and timber. Part 1..3 = the breakable stations, 0 = none."""
import bpy,struct
import numpy as np
from math import pi,tau,sin,cos
from pathlib import Path
out=Path(__file__).resolve().parents[1]/'game/art'
A=lambda *q:np.array(q,float)
HIDE,FIN,HORN,EYE,GLOW,MOUTH,FIRE,ICE,METAL=range(9)
def tag(stuff,part=0):return (stuff*4+part)*6
def hexa(c):return np.array(list(bytes.fromhex(c)),float) if isinstance(c,str) else np.array(c,float)
def mix(a,b,t):return hexa(a)*(1-t)+hexa(b)*t
RNG=np.random.default_rng(11)
def unit(v):return v/max(1e-9,np.linalg.norm(v))
class Field:
    def __init__(s):s.p=[]
    def ball(s,c,r,col,t=0,k=.16):s.p.append(('e',A(*c),A(*r),col,t,k));return s
    def limb(s,a,b,ra,rb,col,t=0,k=.16):s.p.append(('c',A(*a),A(*b),(ra,rb),col,t,k));return s
    def one(s,q,P):
        if q[0]=='e':return (np.linalg.norm((P-q[1])/q[2],axis=-1)-1)*q[2].min()
        a,b,(ra,rb)=q[1],q[2],q[3];ab=b-a;t=np.clip(((P-a)@ab)/(ab@ab),0,1);return np.linalg.norm(P-a-t[...,None]*ab,axis=-1)-(ra+(rb-ra)*t)
    def mesh(s,tris,vox=.05,carve=()):
        """carve: balls (centre, radii) cut out of the finished body, e.g. a mouth or an eye socket."""
        import openvdb
        ext=lambda q:max(q[3]) if q[0]=='c' else 0
        lo=np.min([np.minimum(q[1],q[2] if q[0]=='c' else q[1]-q[2])-ext(q) for q in s.p],0)-.3
        hi=np.max([np.maximum(q[1],q[2] if q[0]=='c' else q[1]+q[2])+ext(q) for q in s.p],0)+.3
        n=np.ceil((hi-lo)/vox).astype(int);P=np.stack(np.meshgrid(*[lo[i]+np.arange(n[i])*vox for i in range(3)],indexing='ij'),-1)
        D=np.full(P.shape[:3],9.)
        for q in s.p:
            d=s.one(q,P);k=q[-1];h=np.clip(k-np.abs(D-d),0,None)/k;D=np.minimum(D,d)-h*h*k*.25
        for c,r in carve:D=np.maximum(D,-(np.linalg.norm((P-A(*c))/A(*r),axis=-1)-1)*min(r))
        g=openvdb.FloatGrid(9.);g.copyFromArray(D.astype('f'));v,t,f=g.convertToPolygons(0.);v=v*vox+lo
        me=bpy.data.meshes.new('f');me.from_pydata(v.tolist(),[],[tuple(x) for x in f]+[tuple(x) for x in t]);me.update()
        tri=thin(me,tris/(2*len(f)+len(t)));c=tri.mean(1);near=np.argmin([s.one(q,c) for q in s.p],0)
        col=np.array([[*hexa(s.p[i][-3]),s.p[i][-2]] for i in near])
        n_=np.cross(tri[:,1]-tri[:,0],tri[:,2]-tri[:,0]);e=1e-3
        grad=np.stack([np.min([s.one(q,c+e*np.eye(3)[i]) for q in s.p],0)-np.min([s.one(q,c-e*np.eye(3)[i]) for q in s.p],0) for i in range(3)],-1)
        flip=(n_*grad).sum(-1)<0;tri[flip]=tri[flip][:,::-1];col[:,:3]*=RNG.uniform(.95,1.05,(len(col),1));return tri,col
def thin(me,ratio):
    ob=bpy.data.objects.new('f',me);bpy.context.collection.objects.link(ob);m=ob.modifiers.new('d','DECIMATE');m.ratio=min(1,ratio)
    me=ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();me.calc_loop_triangles()
    V=np.array([w.co for w in me.vertices]);T=np.array([x.vertices for x in me.loop_triangles]);bpy.data.objects.remove(ob);return V[T]
def grid(pt,n,m,col,t=0):
    P=np.array([[pt(i/n,j/m) for i in range(n+1)] for j in range(m+1)]);q=[];c=[]
    for j in range(m):
        for i in range(n):
            a,b,d,e=P[j,i],P[j,i+1],P[j+1,i+1],P[j+1,i];k=hexa(col((i+.5)/n,(j+.5)/m) if callable(col) else col)*RNG.uniform(.95,1.05);w=t((i+.5)/n,(j+.5)/m) if callable(t) else t
            q+=[(a,b,d),(a,d,e)] if (i+j)%2 else [(a,b,e),(b,d,e)];c+=[(*k,w)]*2
    q=np.array(q);c=np.array(c);ok=np.linalg.norm(np.cross(q[:,1]-q[:,0],q[:,2]-q[:,0]),axis=1)>1e-7;return q[ok],c[ok]
def tube(path,rad,col,t=0,n=8,m=8):
    def pt(u,s):
        d=unit(path(min(1,s+.01))-path(max(0,s-.01)));e=unit(np.cross(d,A(0,0,1) if abs(d[2])<.9 else A(1,0,0)));w=np.cross(d,e);return path(s)+rad(s)*(e*cos(u*tau)+w*sin(u*tau))
    return grid(pt,n,m,col,t)
def arc(a,b,c):a,b,c=A(*a),A(*b),A(*c);return lambda t:a*(1-t)**2+2*b*t*(1-t)+c*t*t
def rod(a,b,ra,rb,col,t=0,n=7):a,b=A(*a),A(*b);return tube(lambda s:a+(b-a)*s,lambda s:ra+(rb-ra)*s,col,t,n,1)
def blob(c,r,col,t=0,n=10,m=7):return grid(lambda u,s:A(*c)+A(*r)*A(cos(u*tau)*sin(pi*s),-cos(pi*s),sin(u*tau)*sin(pi*s)),n,m,col,t)
def horn(a,b,c,r,col,t=0,n=7,m=6):return tube(arc(a,b,c),lambda s:.012+r*(1-s)**.9,col,t,n,m)
def leaf(a,b,c,w,up,col,t=0,m=4,thick=.22,blunt=.55,full=.12):
    """A curved blade with a ridge: feather, crystal, plate, tooth. w = half width, up = its face normal."""
    p=arc(a,b,c);up=A(*up)
    def pt(u,s):
        d=unit(p(min(1,s+.01))-p(max(0,s-.01)));side=unit(np.cross(d,up));n=np.cross(side,d);k=w*(full+(1-full)*sin(pi*min(1,s/blunt)*.5) if s<blunt else max(0.,1-((s-blunt)/(1-blunt))**1.7))
        return p(s)+[side*k,n*k*thick,-side*k,-n*k*thick][int(round(u*4))%4]
    return grid(pt,4,m,col,t)
def sheet(edge0,edge1,n,m,col,t=0,rib=0.):
    """A fin: skin stretched between a root curve and a free edge, both functions of 0..1."""
    return grid(lambda u,s:edge0(u)*(1-s)+edge1(u)*s,n,m,col,t)
def join(q):return np.concatenate([x[0] for x in q]),np.concatenate([x[1] for x in q])
def move(m,p=(0,0,0),s=1.,yaw=0.,pitch=0.,roll=0.):
    cy,sy,cp,sp,cr,sr=cos(yaw),sin(yaw),cos(pitch),sin(pitch),cos(roll),sin(roll)
    R=A([cy,0,sy],[0,1,0],[-sy,0,cy]).reshape(3,3)@A([cp,-sp,0],[sp,cp,0],[0,0,1]).reshape(3,3)@A([1,0,0],[0,cr,-sr],[0,sr,cr]).reshape(3,3)
    return (m[0]*s)@R.T+A(*p),m[1].copy()
def mirror(m):return (m[0]*A(1,1,-1))[:,::-1],m[1].copy()
def both(m):return join([m,mirror(m)])
def dye(m,fn):
    """fn(centre, normal, colour) -> colour, to paint bellies, stripes and tips after meshing."""
    t,c=m;n=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]);n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9);c=c.copy()
    for i,p in enumerate(t.mean(1)):
        r=fn(p,n[i],c[i,:3])
        if r is not None:c[i,:3]=hexa(r)
    return t,c
def shade(m,reach=.9,power=.62):
    """Soft occlusion from the figure itself, so folds and the underside read."""
    from mathutils.bvhtree import BVHTree
    from mathutils import Vector
    t,c=m;b=BVHTree.FromPolygons([tuple(p) for p in t.reshape(-1,3)],[(3*i,3*i+1,3*i+2) for i in range(len(t))]);n=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]);n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9);mid=t.mean(1);c=c.copy()
    for i in range(len(t)):
        if int(c[i,3])//24 in(EYE,GLOW):continue
        occ=w=0.
        for k in range(20):
            y=(k+.5)/20;r=(1-y*y)**.5;d=A(cos(k*2.4)*r,y,sin(k*2.4)*r);wt=max(.05,n[i]@d+.4);h=b.ray_cast(Vector(mid[i]+n[i]*.02),Vector(d));w+=wt
            if h[0] is not None:occ+=wt*np.exp(-h[3]/reach)*(.35 if int(c[i,3])//24 in(FIN,FIRE,ICE,HORN) else 1)
        c[i,:3]*=1-power*occ/w
    return t,c
def save(name,m,floor=None,plain=False,tris=0):
    t,c=m
    if tris and tris<len(t):
        # A distant copy: weld, thin, take each colour from the nearest old face.
        from mathutils.kdtree import KDTree
        V,I=np.unique(np.round(t.reshape(-1,3),4),axis=0,return_inverse=True);me=bpy.data.meshes.new('s');me.from_pydata(V.tolist(),[],[tuple(int(i) for i in f) for f in I.reshape(-1,3) if len(set(f.tolist()))==3]);me.update()
        kd=KDTree(len(t));[kd.insert(p,i) for i,p in enumerate(t.mean(1))];kd.balance();t2=thin(me,tris/len(t));c=c[[kd.find(p)[1] for p in t2.mean(1)]];t=t2
    if floor is not None:keep=t[:,:,1].max(1)>floor;t,c=t[keep],c[keep]
    c=c.copy();c[:,3]*=not plain
    n=len(t)*3;q=np.repeat(np.clip(np.round(c),0,255).astype('u1')[:,None],3,1);(out/(name+'.geo')).write_bytes(struct.pack('<I',n)+t[:,::-1].astype('<f4').tobytes()+q.tobytes());print('SCULPT',name,len(t),'triangles',np.round(t.reshape(-1,3).min(0),2),np.round(t.reshape(-1,3).max(0),2))
# --- creatures on a spine --------------------------------------------------
def poses():
    """Control points live in titan.gd, so the chart, the statue and the battle share one posture."""
    import re,json
    return json.loads(re.search(r'const POSES=(\{.*?\n\})',(out.parent/'titan.gd').read_text(),re.S)[1])
def spline(P,n=97):
    P=np.array(P,float);P=np.concatenate([[2*P[0]-P[1]],P,[2*P[-1]-P[-2]]]);q=[]
    for u in np.linspace(0,len(P)-3-1e-6,n):
        i=int(u);t=u-i;a,b,c,d=P[i:i+4];q.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    q=np.array(q);s=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(q,axis=0),axis=1))]);return np.stack([np.interp(np.linspace(0,s[-1],25),s,q[:,k]) for k in range(3)],1)
def frames(S):
    side=[]
    for i in range(25):
        # Level where the body lies flat, carried over where the neck stands up.
        f=unit(S[min(24,i+1)]-S[max(0,i-1)]);h=(f[0]**2+f[2]**2)**.5;b=A(-f[2],0,f[0])*h+(side[-1]*.45 if side else 0.);side.append(unit(b-f*(b@f)))
    return np.array(side)
def bend(m,S,L):
    B=frames(S);t=m[0].reshape(-1,3);s=np.clip(t[:,0]/L*24,0,23.999);i=s.astype(int);u=(s-i)[:,None];p=S[i]*(1-u)+S[i+1]*u
    f=(S[i+1]-S[np.maximum(0,i-1)])*(1-u)+(S[np.minimum(24,i+2)]-S[i])*u;f/=np.linalg.norm(f,axis=1,keepdims=True);b=B[i]*(1-u)+B[i+1]*u;b-=f*(b*f).sum(1,keepdims=True);b/=np.linalg.norm(b,axis=1,keepdims=True);up=np.cross(b,f)
    return (p+up*t[:,1:2]+b*t[:,2:3]).reshape(-1,3,3),m[1].copy()
def seat(m,S,scale=1.):
    """Put a head on the end of the spine."""
    f=unit(S[24]-S[22]);b=frames(S)[24];b=unit(b-f*(b@f));up=np.cross(b,f);return (m[0]*scale)@np.stack([f,up,b])+S[24],m[1].copy()
