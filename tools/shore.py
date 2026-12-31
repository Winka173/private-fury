"""Land of any outline. A few circles make the shape, and the same circles are the shore for the fight and the surf,
so what the eye sees, what stops a ship and where the foam breaks are one thing. Used by tools/isles.py."""
import numpy as np
from math import tau,hypot
from scipy.spatial import Delaunay
from contourpy import contour_generator
import atlas_world as W
from atlas_world import SKIN,shade,v,geo
LAND=[]          # surfaces already built on this island, for ground()
def field(C,cut=(),wob=.10,seed=0.):
    C=np.array(C,float);k=.30
    def f(P):
        P=np.atleast_2d(P);x,d=P[:,0],P[:,1]
        q=np.hypot(x[:,None]-C[:,0],d[:,None]-C[:,1])-C[:,2];m=q.min(1);u=m-k*np.log(np.exp(-(q-m[:,None])/k).sum(1))
        for a,b,r in cut:u=np.maximum(u,r-np.hypot(x-a,d-b))
        return u+wob*(np.sin(1.9*x+1.1*d+seed)+np.sin(2.3*d-1.3*x+2*seed)+.6*np.sin(4.1*x-2.7*d+seed*3))/2.2
    return f
def grad(f,P,e=.01):
    X,Y=np.array([[e,0]]),np.array([[0,e]]);g=np.stack([f(P+X)-f(P-X),f(P+Y)-f(P-Y)],1);return g/np.maximum(np.linalg.norm(g,axis=1,keepdims=True),1e-6)
def rim(f,C,step,level=0.):
    C=np.array(C,float);m=.8;x=np.arange(C[:,0].min()-C[:,2].max()-m,C[:,0].max()+C[:,2].max()+m,.08);d=np.arange(C[:,1].min()-C[:,2].max()-m,C[:,1].max()+C[:,2].max()+m,.08)
    X,D=np.meshgrid(x,d);Z=f(np.stack([X.ravel(),D.ravel()],1)).reshape(X.shape);out=[]
    for l in contour_generator(X,D,Z).lines(level):
        s=np.r_[0,np.cumsum(np.hypot(*np.diff(l,axis=0).T))]
        if s[-1]<1.:continue
        n=max(6,round(s[-1]/step));t=np.arange(n)*s[-1]/n;out.append(np.stack([np.interp(t,s,l[:,0]),np.interp(t,s,l[:,1])],1))
    return out
def near(P,Q):return np.sqrt(((P[:,None]-Q[None])**2).sum(-1)).min(1) if len(Q) and len(P) else np.full(len(P),9.)
def dense(path,step):
    path=np.array(path,float);s=np.r_[0,np.cumsum(np.hypot(*np.diff(path,axis=0).T))];t=np.linspace(0,s[-1],max(2,int(s[-1]/step)+1));return np.stack([np.interp(t,s,path[:,0]),np.interp(t,s,path[:,1])],1)
BEACH=lambda h:[(-.28,-.28,0),(0,.05,0),(.48,.17,0),(.82,.27,1),(1.02,h*.94,2),(1.75,h+.05,3)]
CLIFF=lambda h:[(-.10,-.30,4),(0,.08,4),(.12,h*.40,4),(.30,h*.46,4),(.40,h-.06,4),(.56,h,2),(1.25,h+.06,3)]
def land(C,h=.5,cliff=False,y=0.,cut=(),paths=(),seed=0.,wob=None,step=None,kind=None,width=.40,track=None,dome=0.,sand=False):
    """C: circles (x,d,r). y: what it stands on. paths: trodden ways across the top."""
    R=max(c[2] for c in C);q=min(1.,R/2.5);wob=(.10 if R>3 else .07) if wob is None else wob;f=field(C,cut,wob,seed);step=step or (.62 if R>3 else .46)
    sk=SKIN[W.sea if kind is None else kind];sk=(sk[0],)*4+(sk[4],) if sand else sk;rows=[(a*q,b,c) for a,b,c in (CLIFF if cliff else BEACH)(h)]
    B=np.concatenate(rim(f,C,step));P,H,K=[],[],[]
    for i,(o,yy,c) in enumerate(rows):
        T=B+(W.rng.uniform(-.05,.05,B.shape) if cliff and 1<i<5 else 0.);
        for _ in range(4):T=T-grad(f,T)*(f(T)+o)[:,None]
        ok=np.abs(f(T)+o)<.03;T=T[ok];keep=[]
        for a in T:
            if all((a[0]-b[0])**2+(a[1]-b[1])**2>(step*.5)**2 for b in keep):keep.append(a)
        P+=keep;H+=[yy+(W.rng.uniform(-.09,.09)*h*.6 if cliff and 1<i<4 else W.rng.uniform(-.015,.015) if i>2 else 0.) for _ in keep];K+=[i]*len(keep)
    top=rows[-1][0];paths=[dense(p,.42) for p in paths];S=[]
    for p in paths:
        t=np.gradient(p,axis=0);t/=np.maximum(np.linalg.norm(t,axis=1,keepdims=True),1e-6);n=np.stack([-t[:,1],t[:,0]],1)
        for s in(-1,1):S+=list(p+n*s*width/2)
    if S:S=np.array(S);S=S[f(S)<-rows[3 if not cliff else 5][0]-.05]
    c=np.array(C,float);gx,gd=np.meshgrid(np.arange(c[:,0].min()-R,c[:,0].max()+R,.95),np.arange(c[:,1].min()-R,c[:,1].max()+R,.82));gx=gx+(np.arange(gx.shape[0])%2)[:,None]*.47
    I=np.stack([gx.ravel(),gd.ravel()],1)+W.rng.uniform(-.2,.2,(gx.size,2));I=I[f(I)<-top-.32]
    if len(S) and len(I):I=I[near(I,S)>.34]
    old=np.array(P);
    if len(S):S=S[near(S,old)>.10]
    bump=lambda Q:h+.05+dome*np.clip(-f(Q)-top,0,2.5)/2.5+.05*np.sin(Q[:,0]*1.3+seed)*np.sin(Q[:,1]*1.1)
    for Q,k in((I,len(rows)),(S,len(rows)+1)):
        if len(Q):P+=list(Q);H+=list(bump(Q)-(.02 if k>len(rows) else 0));K+=[k]*len(Q)
    P,H,K=np.array(P),np.array(H)+y*1.,np.array(K);D=Delaunay(P);mid=P[D.simplices].mean(1);fm=f(mid);ok=fm<-rows[0][0]+.03;road=np.concatenate(paths) if paths else np.zeros((0,2))
    away=near(mid,road)
    for t,o,m,w,z in zip(D.simplices,ok,mid,fm,away):
        if not o:continue
        k=K[t].max();col=sk[2] if W.rng.random()<.45 else sk[3]
        if k<len(rows):col=sk[rows[k][2]]
        if k>=len(rows)-1 and z<width*.62 or (not cliff and k==len(rows)-2 and z<width*.45):col=track or sk[1]
        elif cliff and k==3:col=np.array(geo.rgb(sk[4]))*1.16
        geo.face(shade(col,.12 if cliff and k<5 else .045),*[v(P[j,0],H[j],-P[j,1]) for j in t])
    LAND.append((D,H,ok));edge=rim(f,C,.7)
    for l in edge:W.shores.append([tuple(p) for p in l])
    return f
def ground(x,d,lo=.0):
    """Height of the land under a point."""
    best=lo
    for D,H,ok in LAND:
        s=int(D.find_simplex([[x,d]])[0])
        if s<0 or not ok[s]:continue
        T=D.transform[s];b=T[:2]@(np.array([x,d])-T[2]);w=np.r_[b,1-b.sum()];best=max(best,float(w@H[D.simplices[s]]))
    return best
