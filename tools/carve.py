"""Sculpted stone: a solid described by distances, meshed, then thinned by Blender until only the planes are left.
Used by isles.py, haven.py, fort.py and foes_places.py for what boxes and lumps cannot say: a skull, a shell, a cliff, a broken wall.
  tris=carve(f,lo,hi,step,faces)   f: points (n,3) -> distance, negative inside. Model axes: x right, y up, z to the reader
  lay(tris,colour)                 hands the faces to geometry.py at the present place; colour(mid,normal) -> rgb for each face
Results are kept in tmp/carve under a key of the shape, so a rebuild costs nothing."""
import numpy as np,hashlib,pathlib,subprocess,sys,os
import geometry as geo
ROOT=pathlib.Path(__file__).resolve().parents[1];KEEP=ROOT/'tmp/carve';BLENDER=os.environ.get('BLENDER','F:/ship-work/blender-4.5.9-windows-x64/blender.exe')
# ---------------------------------------------------------------- distances
def V(*q):return np.array(q,float)
def ball(P,c,r):
    """Sphere, or an egg when r has three radii."""
    r=np.asarray(r,float)*np.ones(3);q=(P-V(*c))/r;k=np.linalg.norm(q,axis=1);return (k-1)*r.min() if np.ptp(r)<1e-6 else k*(k-1)/np.maximum(np.linalg.norm(q/r,axis=1),1e-6)
def turned(P,c=(0,0,0),rx=0,ry=0,rz=0):
    """Points seen from a frame that stands at c and is turned."""
    q=P-V(*c)
    for a,i,j in((-ry,2,0),(-rx,1,2),(-rz,0,1)):
        if a:k=q.copy();k[:,i]=q[:,i]*np.cos(a)-q[:,j]*np.sin(a);k[:,j]=q[:,i]*np.sin(a)+q[:,j]*np.cos(a);q=k
    return q
def block(P,c,s,r=.0,**t):
    q=np.abs(turned(P,c,**t))-V(*s)/2+r;return np.linalg.norm(np.maximum(q,0),axis=1)+np.minimum(q.max(1),0)-r
def limb(P,a,b,r0,r1=None):
    a,b=V(*a),V(*b);u=b-a;t=np.clip(((P-a)@u)/(u@u),0,1);return np.linalg.norm(P-a-t[:,None]*u,axis=1)-(r0+((r0 if r1 is None else r1)-r0)*t)
def plane(P,c,n):n=V(*n);return (P-V(*c))@(n/np.linalg.norm(n))
def join(a,b,k=0.):
    if not k:return np.minimum(a,b)
    h=np.clip(.5+.5*(b-a)/k,0,1);return b+(a-b)*h-k*h*(1-h)
def cut(a,b,k=0.):return -join(-a,b,k)
def rough(P,s,seed=0):
    """Broken stone: planes tilted at random, one for each cell. In -1..1, flat inside a cell."""
    g=np.random.default_rng(seed);o=P/s;C=np.floor(o).astype(int);best=np.full(len(P),9.);two=best.copy();val=np.zeros(len(P));salt=seed*7919
    def h(a,b,c,k):return ((np.sin(a*127.1+b*311.7+c*74.7+k*53.3+salt)*43758.5453)%1.)
    for i in(-1,0,1):
        for j in(-1,0,1):
            for l in(-1,0,1):
                a,b,c=C[:,0]+i,C[:,1]+j,C[:,2]+l;q=o-np.stack([a+h(a,b,c,1),b+h(a,b,c,2),c+h(a,b,c,3)],1);d=(q*q).sum(1);m=d<best
                t=np.stack([h(a,b,c,4),h(a,b,c,5),h(a,b,c,6)],1)-.5;w=(h(a,b,c,7)-.5)+(q*t).sum(1)*1.6;val=np.where(m,w,val);two=np.where(m,best,np.minimum(two,d));best=np.where(m,d,best)
    return val*1.4*np.clip((np.sqrt(two)-np.sqrt(best))*3.2,0,1)
def plates(P,s,seed=0):
    """0 in the grooves between cells, 1 on the plates."""
    r=rough(P,s,seed);return np.clip(np.abs(r)*3,0,1)
def hewn(P,c,r,n=14,seed=0,flat=1.):
    """A boulder struck from a block: every side is one plane. r: one radius or three."""
    g=np.random.default_rng(seed);k=np.arange(n);h=1-2*(k+.5)/n;a=k*2.39996+g.uniform(-.35,.35,n);w=np.sqrt(1-h*h);N=np.stack([w*np.cos(a),h,w*np.sin(a)],1)+g.uniform(-.18,.18,(n,3));N/=np.linalg.norm(N,axis=1,keepdims=True);r=np.asarray(r,float)*np.ones(3);R=1/np.linalg.norm(N/r,axis=1)*g.uniform(.80,1.06,n)*flat;return ((P-V(*c))@N.T-R).max(1)
def ledges(y,h,sharp=.35,wob=0.):
    """Strata: 0..1 inside every layer, for cliffs that step back."""
    t=((y+wob)/h)%1.;return np.clip(t/sharp,0,1)*np.clip((1-t)/.12,0,1)
# ---------------------------------------------------------------- mesh
def nets(f,lo,hi,step):
    """Surface nets on a regular grid."""
    lo,hi=V(*lo),V(*hi);n=np.ceil((hi-lo)/step).astype(int)+1;ax=[lo[i]+step*np.arange(n[i]) for i in range(3)];G=np.stack(np.meshgrid(*ax,indexing='ij'),-1).reshape(-1,3)
    D=np.concatenate([f(q) for q in np.array_split(G,max(1,len(G)//200000))]).reshape(n);D[0],D[-1]=1.,1.;D[:,-1]=1.;D[:,:,0]=1.;D[:,:,-1]=1.;D[:,0]=1.
    c=np.array([[i,j,k] for i in(0,1) for j in(0,1) for k in(0,1)]);Q=np.stack([D[i:n[0]-1+i,j:n[1]-1+j,k:n[2]-1+k] for i,j,k in c],-1);s=Q<0;on=s.any(-1)&~s.all(-1);idx=np.full(on.shape,-1);idx[on]=np.arange(on.sum());q=Q[on]
    P=np.zeros((len(q),3));w=np.zeros(len(q))
    for a in range(8):
        for b in range(a+1,8):
            if np.abs(c[a]-c[b]).sum()!=1:continue
            x=(q[:,a]<0)!=(q[:,b]<0);t=q[:,a]/np.where(x,q[:,a]-q[:,b],1);P+=np.where(x[:,None],c[a]+t[:,None]*(c[b]-c[a]),0);w+=x
    P=lo+(np.argwhere(on)+P/w[:,None])*step;F=[];S=D<0
    for a in range(3):
        b,e=(a+1)%3,(a+2)%3;u=np.eye(3,dtype=int)[a];x=np.argwhere(np.take(S,range(n[a]-1),a)!=np.take(S,range(1,n[a]),a));x=x[(x[:,b]>0)&(x[:,e]>0)&(x[:,b]<n[b]-1)&(x[:,e]<n[e]-1)]
        B,E=np.eye(3,dtype=int)[b],np.eye(3,dtype=int)[e];g=lambda o:idx[tuple((x-o).T)];k=np.stack([g(0*B),g(B),g(B+E),g(E)],1);ins=S[tuple(x.T)];k=np.where(ins[:,None],k,k[:,::-1]);F+=[k[:,[0,1,2]],k[:,[0,2,3]]]
    return P,np.concatenate(F)
def obj(path,P,F):
    with open(path,'w') as o:
        o.write(''.join('v %.5f %.5f %.5f\n'%tuple(p) for p in P));o.write(''.join('f %d %d %d\n'%tuple(t+1) for t in F))
THIN='''
import bpy,sys,numpy as np
a,b,n=sys.argv[sys.argv.index('--')+1:];n=int(n)
V=[];F=[]
for l in open(a):
    w=l.split()
    (V if w[0]=='v' else F).append([float(q) for q in w[1:]] if w[0]=='v' else [int(q)-1 for q in w[1:]])
m=bpy.data.meshes.new('m');m.from_pydata(V,[],F);o=bpy.data.objects.new('m',m);bpy.context.collection.objects.link(o);bpy.context.view_layer.objects.active=o
if len(F)>n:
    d=o.modifiers.new('d','DECIMATE');d.ratio=n/len(F);bpy.ops.object.modifier_apply(modifier='d')
m=o.data;m.calc_loop_triangles();P=np.array([v.co[:] for v in m.vertices]);T=np.array([t.vertices[:] for t in m.loop_triangles]);np.save(b,P[T].astype('f'))
'''
def carve(f,lo,hi,step=.08,faces=600,key=''):
    P,F=nets(f,lo,hi,step);KEEP.mkdir(parents=True,exist_ok=True);name=hashlib.md5(P.astype('f4').tobytes()+F.tobytes()+str(faces).encode()).hexdigest()[:16];out=KEEP/(name+'.npy')
    if not out.exists():
        obj(KEEP/(name+'.obj'),P,F);(KEEP/'thin.py').write_text(THIN);r=subprocess.run([BLENDER,'-b','--factory-startup','-P',str(KEEP/'thin.py'),'--',str(KEEP/(name+'.obj')),str(out),str(faces)],capture_output=True,text=True,creationflags=0x08000000 if os.name=='nt' else 0);(KEEP/(name+'.obj')).unlink()
        if not out.exists():sys.exit(r.stdout[-1500:]+r.stderr[-1500:])
    return np.load(out).astype(float)
def normals(T):n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]);return n/np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9)
def lay(T,colour,wind=0,jit=.05,rng=None):
    """Faces at the present place of geometry.py. Winding as face() leaves it."""
    rng=rng or np.random.default_rng(len(T));n=normals(T);m=T.mean(1);C=colour(m,n) if callable(colour) else np.tile(geo.rgb(colour),(len(T),1)).astype(float)
    C=np.clip(C*rng.uniform(1-jit,1+jit,(len(T),1)),0,255).astype('u1')
    for t,c in zip(T@geo.rot.T+geo.base,C):geo.points.extend([t[0],t[2],t[1]]);geo.colors.extend([bytes(c)+bytes([wind])]*3)
def mix(a,b,t):t=np.clip(t,0,1)[:,None];return geo.rgb(a)*(1-t)+geo.rgb(b)*t if isinstance(a,str) else a*(1-t)+geo.rgb(b)*t
def vface(P,C,wind=0):
    """One face with a colour for every corner. C: rows of three, 0..255."""
    Q=[geo.base+geo.rot@np.asarray(p,float) for p in P];C=[bytes(np.clip(c,0,255).astype('u1'))+bytes([wind]) for c in np.asarray(C,float)]
    for i in range(2,len(Q)):
        geo.points.extend([Q[0],Q[i],Q[i-1]]);geo.colors.extend([C[0],C[i],C[i-1]])
# ---------------------------------------------------------------- what runs: water and melt
FALL,MELT=132,180          # codes of places.gdshaderinc: r across, g along (ten steps of the world), b foam or cooling
def run(path,wide,ground,code=FALL,lift=.05,g=9.,v0=1.1,n=4,bulge=.06,foot=None,top=.0):
    """A stream that follows the ground and leaves it where the ground falls away. path: (x,d). Returns where it lands.
    The speed is kept while it is in the air, so it goes over an edge in an arc and not round the corner."""
    P=np.array(path,float);s=np.r_[0,np.cumsum(np.hypot(*np.diff(P,axis=0).T))];st=.05;t=np.arange(0,s[-1]+1e-6,st);x,d=np.interp(t,s,P[:,0]),np.interp(t,s,P[:,1])
    h=np.array([max(ground(a,b),0.) for a,b in zip(x,d)])+lift;y=h.copy();fall=0.;air=np.zeros(len(t),bool);land=[]
    for i in range(1,len(t)):
        fall+=g*st/v0;free=y[i-1]-fall*st/v0
        if free>h[i]+.01:y[i]=free;air[i]=True
        else:
            if air[i-1] and y[i-1]-h[i]>-.3 and fall>1.6:land.append(i)
            y[i]=h[i];fall=0.
    W=np.interp(t/s[-1],np.linspace(0,1,len(np.atleast_1d(wide))),np.atleast_1d(wide)) if np.ndim(wide) else np.full(len(t),wide)
    Q=np.stack([x,y,-d],1);L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(Q,axis=0),axis=1))]
    # Corners only where it bends.
    keep=[0];
    for i in range(1,len(t)-1):
        a,b=Q[i]-Q[keep[-1]],Q[min(i+2,len(t)-1)]-Q[i];c=(a@b)/max(np.linalg.norm(a)*np.linalg.norm(b),1e-6)
        if c<.985 or L[i]-L[keep[-1]]>.55 or i in land:keep.append(i)
    keep.append(len(t)-1);prev=None
    for i in keep:
        u=Q[min(i+2,len(t)-1)]-Q[max(i-2,0)];e=np.array([-u[2],0,u[0]]);e/=max(np.linalg.norm(e),1e-6);up=np.cross(e,u);up/=max(np.linalg.norm(up),1e-6);up*=np.sign(up[1]) or 1.
        b=max([np.exp(-abs(L[i]-L[k])/.28) for k in land]+[0.]);w=W[i]*(1+.35*b);row=[]
        for j in range(n+1):q=j/n;row.append((Q[i]+e*w*(q-.5)+up*(bulge*(1-(2*q-1)**2)-.03),(q*255,L[i]*25.5,max(b,top if i==0 else 0)*255)))
        if prev:
            for j in range(n):vface([prev[j][0],prev[j+1][0],row[j+1][0],row[j][0]],[prev[j][1],prev[j+1][1],row[j+1][1],row[j][1]],code)
        prev=row
    return [Q[k] for k in land]+([Q[-1]] if air[-1] or foot else [])
