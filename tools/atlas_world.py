"""The living chart: twelve dioramas, each merged and lit into one mesh, plus the sea map and
the palette that every chart shader shares.  python tools/atlas_world.py [sea ...|props|maps|extend]
Alpha byte: 0 solid, 1-80 sways, 128 falling water, 160 running lava, 200 light of its own."""
import sys,pathlib
from math import sin,cos,pi,tau,hypot,atan2
import numpy as np
sys.path.insert(0,'C:/Users/Winka/Projects/ship/build/deps')
import geometry as geo
from geometry import v,rgb,face,box,rod,lump,X,Y,Z
from PIL import Image,ImageDraw
from scipy.ndimage import distance_transform_edt,gaussian_filter,zoom,map_coordinates
from scipy.spatial import cKDTree
from embreex.mesh_construction import TriangleMesh
from embreex.rtcore_scene import EmbreeScene
ART=geo.out;L=46.;HALF=24.;PX=6
SUN=np.array([-.74,1.,.34],'f');SUN/=np.linalg.norm(SUN)
rng=np.random.default_rng(5)
FLOW,LAVA,GLOW=128,160,200
# ---------------------------------------------------------------- the route
D=[3.6,7.2,11,14.7,18.3,22,25.6,29.2,32.8,37]
STOPS=[
 [(-2,D[0]),(3.6,D[1]),(6.6,D[2]),(1.4,D[3]),(-4.6,D[4]),(-6.6,D[5]),(-.8,D[6]),(5.2,D[7]),(4.6,D[8]),(-1.2,D[9])],
 [(1,D[0]),(-4.8,D[1]),(-5.4,D[2]),(1.2,D[3]),(6.4,D[4]),(4.2,D[5]),(-2.6,D[6]),(-6.6,D[7]),(-2.4,D[8]),(2.6,D[9])],
 [(-2,3.6),(3.6,6.8),(6.8,10.8),(1.8,14.6),(-4,17.6),(-7,21.8),(-7.4,26.6),(-6.2,31.4),(-2.4,35.4),(4,37.8)],
 [(-1,D[0]),(4.8,D[1]),(5.6,D[2]),(-.6,D[3]),(-6.2,D[4]),(-4.8,D[5]),(1.6,D[6]),(6.8,D[7]),(2.4,D[8]),(-2.6,D[9])],
 [(1,D[0]),(-4.6,D[1]),(-6.6,D[2]),(-2,D[3]),(4.2,D[4]),(6.6,D[5]),(3,D[6]),(-3.4,D[7]),(-6.4,D[8]),(-1.8,D[9])],
 [(-2,D[0]),(4.2,D[1]),(6.8,D[2]),(2.6,D[3]),(-3.4,D[4]),(-7,D[5]),(-3,D[6]),(3.4,D[7]),(6.4,D[8]),(.6,D[9])],
 [(1.4,D[0]),(-4.4,D[1]),(-6.6,D[2]),(-.8,D[3]),(5,D[4]),(6.4,D[5]),(.6,D[6]),(-5.4,D[7]),(-4.6,D[8]),(1.4,D[9])],
 [(-1,3.4),(4.6,6.6),(6.4,10),(.8,13),(-5.2,15.6),(-6.6,19.2),(-1,21.8),(5,24.2),(7.6,27.8),(1,28.6)],
 [(-4.8,4.6),(1.2,7.8),(6.4,11.2),(3.2,15),(-3.2,18.4),(-6.6,22.2),(-1.6,25.8),(4.8,29.2),(5.4,33),(-1.2,37)],
 [(4.2,3.4),(-1.8,7),(-6.4,10.6),(-3.4,14.4),(3.4,17.8),(6.8,21.8),(2.2,25.6),(-4.4,28.8),(-5.6,32.6),(.6,37)],
 [(-1.4,3.6),(3.6,7.2),(5.6,11),(.4,14.2),(-5.2,17.2),(-5.8,21.2),(-.4,24.2),(5.2,27.2),(5.4,31.2),(0,35.4)],
 [(2,3.8),(-3.8,7),(-6.2,10.8),(-1,14),(5.2,17),(6.4,20.8),(1,24.2),(-5,27.4),(-5.6,31.4),(.4,36)]]
# Past the Leviathan the lane swings round the hole in the sea. Distances count from the harbour.
ROUND=80;BYPASS=[(-5.4,352.2),(-10.2,356.8),(-10.9,362.4),(-7.6,367.6)]
WHIRL=(2.4,28.6,6.4);CHASM=(0.,38.6,8.6,5.4)
def chain():
    p=[(x,d+i*L) for i,s in enumerate(STOPS) for x,d in s]
    return np.array([(-3.4,-2.5)]+p+[(p[-1][0]+3,p[-1][1]-2)])
def route(n=14):
    p=chain();out=[]
    for i in range(1,len(p)-2):
        if i==ROUND:
            q=np.array([p[i-1],p[i],*BYPASS,p[i+1],p[i+2]])
            for u in np.arange(n)/n*(len(q)-3):
                j=int(u)+1;t=u%1.;a,b,c,e=q[j-1:j+3];out.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-e)*t*t+(3*b-3*c+e-a)*t**3))
            continue
        a,b,c,e=p[i-1:i+3]
        for t in np.arange(n)/n:out.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-e)*t*t+(3*b-3*c+e-a)*t**3))
    return np.array(out+[p[-2]])
ROUTE=route();LANE=cKDTree(ROUTE)
# ---------------------------------------------------------------- building kit
chunks=[];shores=[];sea=0
def room(x,d):return LANE.query((x,d+sea*L))[0]
def take():
    if geo.points:
        p=np.array(geo.points,'f').reshape(-1,3,3)
        c=np.frombuffer(b''.join(geo.colors),'u1').reshape(-1,3,4).copy()
        chunks.append((p,c));geo.points.clear();geo.colors.clear()
def at(x,d,y=0,yaw=0,s=1):return geo.at((x,y,-d),yaw,s)
def turn(p,rx,ry,rz):
    for a,(i,j) in((rx,(1,2)),(rz,(0,1)),(ry,(2,0))):
        if a:
            q=p.copy();q[...,i]=p[...,i]*cos(a)-p[...,j]*sin(a);q[...,j]=p[...,i]*sin(a)+p[...,j]*cos(a);p=q
    return p
def put(name,x,d,y=0,yaw=0,s=1.,rx=0,rz=0,tint=None,only=None):
    """Bring an existing game mesh into the diorama."""
    b=(ART/(name+'.geo')).read_bytes();n=int.from_bytes(b[:4],'little')
    p=np.frombuffer(b,'<f4',n*3,4).reshape(-1,3,3).copy();c=np.frombuffer(b,'u1',n*4,4+12*n).reshape(-1,3,4).copy()
    c[...,3]=np.where(c[...,3]>80,40,c[...,3])
    if tint is not None:
        t=rgb(tint);g=c[...,:3].mean(-1,keepdims=True)/255.;c[...,:3]=np.clip(g*t*1.25*.7+c[...,:3]*t/255.*.45,0,255)
    chunks.append((turn(p*s,rx,yaw,rz)+np.array([x,y,-d],'f'),c))
def shade(c,a=.06):return rgb(c)*rng.uniform(1-a,1+a)
ROUGH=.16
def blob(r,seed,n,rough=None):
    rough=ROUGH if rough is None else rough;a=np.arange(n)*tau/n
    return r*(1+rough*np.sin(2*a+seed)+rough*.7*np.sin(3*a+seed*2.3)+rough*.4*np.sin(7*a+seed*4.1))
def shore(x,d,ring):shores.append([(x+px,d-pz) for px,pz in ring])
SKIN={ # beach, bank, ground, ground 2, cliff
 0:('ffe6ab','f3cf86','9ccb49','7fb53c','c98f5e'),1:('ecd198','c2a566','5f9e3a','437f33','8a6246'),
 2:('6d7480','565f70','5a7463','46604f','434a60'),3:('dff4ff','c6e8fa','f7fcff','e6f3fb','83bfe0'),
 4:('4a3a3c','3a2c31','3e3136','2f262c','2b2229'),5:('8a8671','6c6d5f','66765a','55644f','4d5257'),
 6:('fff0c8','ecd9ab','74c5a0','58ad8d','d9cdb4'),7:('5a4a86','44366e','3d3068','31265a','2a1f4d'),
 8:('b9d3cf','7ea3ab','3f8f80','30766f','45607a'),9:('fff0dc','f2cdbb','c6aeea','a88fd6','d8cbbf'),
 10:('fbe9bd','f0d193','f4dba2','e6c484','d2a96a'),11:('fff3d0','e2c690','b9cb93','a3b87d','b28a54')}
def isle(x,d,r,h=.5,cliff=False,kind=None,seed=None,sx=1.,n=None):
    """Land with a soft beach, or a rock table when cliff. Returns its ground height."""
    sk=SKIN[sea if kind is None else kind];seed=rng.uniform(0,9) if seed is None else seed
    n=n or int(14+r*7);R=blob(r,seed,n);a=np.arange(n)*tau/n
    if cliff:rows=[(1.04,-.3,4),(1.0,.12,0),(.93,.16,4),(.9,h*.45,4),(.84,h*.5,4),(.82,h-.05,4),(.79,h,2),(.5,h+.05*r,3),(.2,h+.07*r,2)]
    else:rows=[(1.06,-.25,0),(1.,.05,0),(.86,.17,0),(.76,.24,1),(.72,h*.9,2),(.5,h+.03*r,3),(.24,h+.06*r,2)]
    prev=None
    for k,(w,y,c) in enumerate(rows):
        j=.05*r if cliff and 1<k<6 else .012*r
        ring=[v(x+(R[i]*w+rng.uniform(-j,j))*cos(a[i])*sx,y+(rng.uniform(-.05,.05)*h if k>3 else 0),-d+(R[i]*w+rng.uniform(-j,j))*sin(a[i])) for i in range(n)]
        if prev:
            for i in range(n):face(shade(sk[c],.05 if c!=4 else .13),prev[i-1],prev[i],ring[i],ring[i-1])
        if k==1:shore(x,d,[(q[0]-x,-(-d-q[2])*1.) for q in ring])
        prev=ring
    top=v(x,rows[-1][1]+.01*r,-d)
    for i in range(n):face(shade(sk[2]),prev[i-1],prev[i],top)
    return h
def struck(o,r,c,n=12,top=None,lean=0.,foot=True):
    """A stone broken out of a cliff: every side is one plane. Lighter to the sky, dark and wet at the foot; top: what grows or lies on it."""
    from scipy.spatial import HalfspaceIntersection,ConvexHull
    rng=np.random.default_rng(abs(int((o[0]*91.7+o[1]*33.1+o[2]*57.3)*100)));r=np.asarray(r,float)*np.ones(3);k=np.arange(n);h=1-2*(k+.5)/n;a=k*2.39996+rng.uniform(0,6.28)+rng.uniform(-.35,.35,n);w=np.sqrt(1-h*h);N=np.stack([w*np.cos(a),h,w*np.sin(a)],1)+rng.uniform(-.2,.2,(n,3));N/=np.linalg.norm(N,axis=1,keepdims=True);R=1/np.linalg.norm(N/r,axis=1)*rng.uniform(.78,1.05,n)
    P=HalfspaceIntersection(np.c_[N,-R],np.zeros(3)).intersections;P=P[np.linalg.norm(P/r,axis=1)<1.9]
    if len(P)<5:return lump(o,tuple(r),c,11)
    H=ConvexHull(P);base=rgb(c)
    for m in range(n):
        q=[i for i in H.vertices if abs(P[i]@N[m]-R[m])<1e-6*max(1,R[m])+1e-5]
        if len(q)<3:continue
        mid=P[q].mean(0);e=unit(np.cross(N[m],X if abs(N[m][0])<.9 else Y));f=np.cross(N[m],e);q=sorted(q,key=lambda i:-np.arctan2((P[i]-mid)@f,(P[i]-mid)@e));ny=N[m][1];t=base*(.80+.28*max(0,ny)+.06*N[m][0]-.10*(ny<-.1))*rng.uniform(.94,1.06)
        if top is not None and ny>.62:t=rgb(top)*rng.uniform(.95,1.04)
        elif foot and mid[1]<-.25*r[1]:t=t*.74
        face(t,*[o+P[i]*v(1,1,1)+v(lean*P[i][1],0,0) for i in q])
TOPS={0:'8fb04e',1:'6f9a3c',3:'f2f8ff',5:'5f7a4a',8:'5a9a8a',9:'ffe0e6',10:None}
def rock(x,d,s,c=None,y=0,tall=1.,wet=True):
    c=c or SKIN[sea][4];top=TOPS.get(sea) if s>.30 else None
    struck(v(x,y+.1*s*tall,-d),(s*.95,s*.85*tall,s*.82),c,13,top,(x*7.3%1)*.3-.15)
    if s>.34:a=(x*3.1+d*1.7)%6.28;struck(v(x+.85*s*cos(a),y,-d+.75*s*sin(a)),(s*.45,s*.42*tall,s*.42),c,9)
    if wet and y<.1:shore(x,d,[(s*.95*cos(a),s*.8*sin(a)) for a in np.arange(9)*tau/9])
def rocks(x,d,r,k,s=.4,c=None,tall=1.):
    for i in range(k):
        a=i*2.4+rng.uniform(0,1);q=r*rng.uniform(.75,1.15);px,pd=x+cos(a)*q,d+sin(a)*q
        if room(px,pd)>1.2:rock(px,pd,s*rng.uniform(.5,1.3),c,tall=tall*rng.uniform(.8,1.3))
def palm(x,d,y=.4,s=1.,lean=None,c=('3f9a3a','62b83f')):
    lean=rng.uniform(0,tau) if lean is None else lean;q=[]
    with at(x,d,y,0,s):
        for t in np.linspace(0,1,5):q.append(v(cos(lean)*.7*t*t,1.9*t,sin(lean)*.7*t*t))
        for i in range(4):rod(q[i],q[i+1],.095-.012*i,['9a6a3c','85572f'][i%2],5,.085-.012*i,caps=False,wind=int(6*i))
        top=q[-1]
        for j in range(8):
            a=j*tau/8+lean;f=v(cos(a),0,sin(a));e=v(-sin(a),0,cos(a));col=shade(c[j%2],.08);pr=None;ln=rng.uniform(.9,1.12)
            for t,w,dy in((0,.05,.0),(.38,.21,.20),(.75,.2,.08),(1.12,.13,-.25),(1.38,.0,-.62)):
                m=top+f*t*ln+Y*dy
                cur=(m-e*w-Y*w*.55,m,m+e*w-Y*w*.55)
                if pr:
                    wn=int(20+45*t);face(col*.88,pr[0],pr[1],cur[1],cur[0],wind=wn);face(col*1.1,pr[1],pr[2],cur[2],cur[1],wind=wn)
                pr=cur
def tree(x,d,y=.4,s=1.,c=('3f8f36','57a53b','2f7a36')):
    with at(x,d,y,rng.uniform(0,6),s):
        rod((0,0,0),(0,.8,0),.1,'6b4428',5,.07,caps=False)
        for j in range(4):
            a=j*2.1;k=len(geo.colors);lump(v(.36*cos(a)*(j>0),1.0+.28*(j==0)+.08*j,.36*sin(a)*(j>0)),(.52,.44,.52),shade(c[j%len(c)],.1),12)
            for m in range(k,len(geo.colors)):geo.colors[m]=geo.colors[m][:3]+bytes([10])
def bush(x,d,y=.4,s=.4,c=('4c9a3a','6cb23f')):
    k=len(geo.colors);lump(v(x,y+.15*s,-d),(s,s*.7,s),shade(c[int(rng.integers(len(c)))],.1),10)
    for m in range(k,len(geo.colors)):geo.colors[m]=geo.colors[m][:3]+bytes([8])
def pine(x,d,y=.4,s=1.,snow=True):
    with at(x,d,y,rng.uniform(0,6),s):
        rod((0,0,0),(0,.5,0),.1,'5b4230',5)
        for j in range(4):
            r=.72-.15*j;lo,hi=.3+.42*j,1.0+.42*j;ring=[v(r*cos(a),lo+.05*sin(3*a),r*sin(a)) for a in np.arange(8)*tau/8]
            for i in range(8):
                mid=(ring[i-1]+ring[i])*.5;t=v(0,hi,0);m1,m2=ring[i-1]*.45+t*.55,ring[i]*.45+t*.55
                face(shade('2f7f78' if snow else '2c6a3a',.08),ring[i-1],ring[i],m2,m1,wind=6);face(shade('f4fbff' if snow else '3c7d42',.03),m1,m2,t,wind=8)
def deadtree(x,d,y=.3,s=1.,c='3d3536'):
    with at(x,d,y,rng.uniform(0,6),s):
        rod((0,0,0),(.1,.9,0),.13,c,5,.09,caps=False);rod((.1,.9,0),(-.1,1.7,.1),.09,c,5,.03,caps=False)
        for a,h in((.3,.8),(2.4,1.0),(4.2,1.25),(5.4,1.45)):
            e=v(cos(a)*.6,h+.4,sin(a)*.6);rod((.03,h,0),e,.05,c,4,.03,caps=False);rod(e,e+v(cos(a+.8)*.3,.3,sin(a+.8)*.3),.03,c,3,.01,caps=False)
def crystal(x,d,y,s,c,k=4):
    for j in range(k):
        a=j*2.4+rng.uniform(0,1);t=.5*(j>0)*s;h=s*(2. if j==0 else rng.uniform(.8,1.4));r=.24*s*(1 if j==0 else .7)
        lean=v(cos(a)*.35*(j>0),1,sin(a)*.35*(j>0));p=v(x+cos(a)*t,y-.1,-d+sin(a)*t);m=p+lean*h*.72;ti=p+lean*h
        rg=[v(cos(b),0,sin(b))*r for b in np.arange(5)*tau/5]
        for i in range(5):
            col=rgb(c)*[.62,.86,1.12,.95,.74][i];face(col,p+rg[i-1],p+rg[i],m+rg[i]*1.12,m+rg[i-1]*1.12,wind=GLOW);face(col*1.25,m+rg[i-1]*1.12,m+rg[i]*1.12,ti,wind=GLOW)
def column(x,d,y,h,r=.22,c='f4ead2',gold=True,broken=False,rz=0.):
    a=v(x,y,-d);u=v(sin(rz),cos(rz),0)
    rod(a,a+u*.14,r*1.45,c,8);rod(a+u*.12,a+u*h,r,shade(c,.03),8,r*.86)
    if not broken:rod(a+u*h,a+u*(h+.16),r*1.35,'e8b84a' if gold else c,8,r*1.5)
def temple(x,d,y,s=1.,yaw=0.,c='f6edd8',roof='2f9fb0',gold='f0c04e'):
    with at(x,d,y,yaw,s):
        for j,(w,h) in enumerate(((1.75,.14),(1.55,.28),(1.38,.42))):box((0,h-.07,0),(w*2,.14,w*1.4),shade(c,.02))
        for px in(-1.05,-.35,.35,1.05):
            for pz in(-.72,.72):rod((px,.42,pz),(px,1.6,pz),.13,c,7,.11);box((px,1.64,pz),(.34,.1,.34),gold)
        for pz in(0.,):
            for px in(-1.05,1.05):rod((px,.42,pz),(px,1.6,pz),.13,c,7,.11)
        box((0,1.02,0),(1.3,1.2,.8),'c9b48c');box((0,.86,.42),(.42,.86,.06),'2b4a5a')
        box((0,1.78,0),(2.7,.2,1.9),c);box((0,1.9,0),(2.8,.06,2.0),gold)
        A,B=1.42,1.02;t=2.62
        for q in(-1,1):face(shade(roof),(-A,1.93,q*B),(A,1.93,q*B),(A*.96,t,0),(-A*.96,t,0))
        for q in(-1,1):face(c,(q*A,1.93,-B),(q*A,1.93,B),(q*A*.96,t,0))
        rod((-A,t,0),(A,t,0),.05,gold,5)
def hut(x,d,y,s=1.,yaw=0.,wall='c98d54',roof='e0b45a'):
    with at(x,d,y,yaw,s):
        box((0,.36,0),(.9,.72,.8),wall);box((0,.26,.41),(.24,.46,.04),'4a2c1c')
        for sx in(-.3,.3):box((sx,.44,.41),(.16,.16,.04),'ffd66e')
        t=[v(0,1.35,-.3),v(0,1.35,.3)];b=[v(q*.68,.62,w*.62) for q,w in((-1,-1),(-1,1),(1,1),(1,-1))]
        face(shade(roof),b[0],b[1],t[1],t[0]);face(shade(roof),b[2],b[3],t[0],t[1]);face(rgb(roof)*.8,b[1],b[2],t[1]);face(rgb(roof)*.8,b[3],b[0],t[0])
def jetty(x,d,yaw,n=6):
    with at(x,d,0,yaw):
        for i in range(n):box((0,.24,.32*i),(.8,.06,.27),shade('a9743f',.12))
        for i in(0,n//2,n-1):
            for q in(-.42,.42):rod((q,-.2,.32*i),(q,.5,.32*i),.05,'5f3d22',5)
def flag(x,d,y,h=1.6,c='e2453a',yaw=0.):
    with at(x,d,y,yaw):
        rod((0,0,0),(0,h,0),.04,'5f3d22',5)
        for i in range(4):face(shade(c,.04),(.22*i,h-.5,0),(.22*i+.22,h-.5+.02*i,0),(.22*i+.22,h-.02,0),(.22*i,h-.02,0),wind=12+16*i)
def lantern(x,d,y,h=1.3,c='8dffb0'):
    rod((x,y,-d),(x,y+h,-d),.05,'2b2a2c',5);rod((x,y+h,-d),(x+.32,y+h+.06,-d),.035,'2b2a2c',4);lump(v(x+.34,y+h-.16,-d),(.13,.17,.13),c,9)
    for m in range(len(geo.colors)-3*12,len(geo.colors)):
        if geo.colors[m][1]>200:geo.colors[m]=geo.colors[m][:3]+bytes([GLOW])
def grave(x,d,y,s=1.):
    with at(x,d,y,rng.uniform(-.4,.4),s):
        box((0,.32,0),(.44,.64,.13),shade('8b918c',.1));rod((0,.62,-.065),(0,.62,.065),.22,shade('8b918c'),8)
def ribs(x,d,y,s=1.,yaw=0.,c='f3e6c8'):
    with at(x,d,y,yaw,s):
        geo.curve([v(-1.8+.6*i,.12+.05*sin(i),0) for i in range(7)],.09,c,5)
        for i in range(6):
            t=-1.5+.55*i;h=1.25-.13*abs(i-2)
            for q in(-1,1):geo.curve([v(t,.1,0),v(t,.45*h,q*.62*h),v(t+.06,.95*h,q*.6*h),v(t+.12,1.3*h,q*.22*h)],.06,c,4)
        lump(v(2.25,.3,0),(.62,.4,.42),c,14)
        for q in(-1,1):lump(v(2.45,.45,q*.27),(.13,.12,.1),'2b2420',9)
def skullrock(x,d,s,c='b99a78',lit=None):
    """A cave shaped like a skull, facing the reader."""
    dark='1d1518';k0=len(geo.points)
    with at(x,d,0,0,s):
        lump(v(0,2.3,-.5),(2.1,1.9,1.9),c,42);lump(v(-1.35,1.1,-.2),(.8,.9,.9),c,18);lump(v(1.35,1.1,-.2),(.8,.9,.9),c,18)
        for q in(-1,1):
            lump(v(q*.78,2.25,1.12),(.56,.52,.36),dark,18)
            if lit:
                k=len(geo.colors);lump(v(q*.78,2.2,1.4),(.2,.2,.13),lit,10)
                for m in range(k,len(geo.colors)):geo.colors[m]=geo.colors[m][:3]+bytes([GLOW])
        face(dark,(-.18,1.5,1.4),(.18,1.5,1.4),(0,1.9,1.42));box((0,.55,.95),(1.7,1.1,.5),dark)
        for i in range(5):box((-.66+.33*i,1.02,1.24),(.25,.42,.16),shade('f0e2c4',.05))
    o=v(x,0,-d);q=np.array(geo.points[k0:])-o;q=turn(q,.0,0,0);t=-.52;q=np.stack([q[:,0],q[:,1]*cos(t)-q[:,2]*sin(t)-.35*s,q[:,1]*sin(t)+q[:,2]*cos(t)],1)+o;geo.points[k0:]=list(q)
    shore(x,d,[(2.1*s*cos(a),1.7*s*sin(a)) for a in np.arange(16)*tau/16])
def spire(x,d,r,h,c=None,k=5):
    c=c or SKIN[sea][4];y=0.;w=r
    # A sheaf of split columns, the tallest in the middle, rubble round the foot
    top=TOPS.get(sea);m=max(4,k)
    for i in range(m):
        a=i*2.39996+x;t=1. if i==0 else rng.uniform(.38,.82);o=0. if i==0 else r*.62;w_=r*(.60 if i==0 else rng.uniform(.34,.50));struck(v(x+o*cos(a),h*t*.44,-d+o*.85*sin(a)),(w_,h*t*.62,w_*.9),shade(c,.08),12,top,.10*cos(a)*(i>0))
    for i in range(3):a=i*2.1+d;struck(v(x+r*1.02*cos(a),.05,-d+r*.9*sin(a)),r*rng.uniform(.16,.28),c,9)
    shore(x,d,[(r*cos(a),r*.9*sin(a)) for a in np.arange(12)*tau/12])
def arch(x,d,r,h,c=None,yaw=0.):
    c=c or SKIN[sea][4]
    for i in range(11):
        a=pi*i/10;px=cos(a)*r;w=.8+.35*abs(cos(a))
        lump(v(x+px*cos(yaw),sin(a)*h,-d+px*sin(yaw)),(w,w*.9,w),shade(c,.12),13)
    for q in(-1,1):shore(x+q*r*cos(yaw),d-q*r*sin(yaw),[(1.2*cos(a),1.1*sin(a)) for a in np.arange(10)*tau/10])
def fall(x,d,y,w,yaw=0.,out=.5,n=7):
    """Water off a cliff, facing yaw."""
    with at(x,d,0,yaw):
        pr=None
        for t in np.linspace(0,1,n):
            z=out*(1-(1-t)**2);h=y*(1-t*t)+.02;cur=[v(u*w*.5*(1+.15*t),h,z+.06*sin(u*5)) for u in np.linspace(-1,1,5)]
            if pr:
                for i in range(4):face('c9f6ff',pr[i],pr[i+1],cur[i+1],cur[i],wind=FLOW)
            pr=cur
def brook(x,d,r,h,seed,a,w,run=1.1):
    """A stream that crosses the top of a rock table and drops into the sea."""
    R=float(r*(1+ROUGH*(sin(2*a+seed)+.7*sin(3*a+seed*2.3)+.4*sin(7*a+seed*4.1))));o=v(x,0,-d);u=v(cos(a),0,sin(a));e=v(-sin(a),0,cos(a));pr=None
    for k,y in((.42,h+.05*r+.05),(.6,h+.035*r+.05),(.78,h+.10),(.86,h-.02),(.95,h*.80),(1.01,h*.5),(1.05,h*.22),(1.08,.02),(1.16,.03)):
        ww=w*(.35+.65*min(1,(k-.35)*2.2))*(1.25 if k>1.1 else 1.);cur=[o+u*(R*k+.04*sin(q*7))+e*q*ww*.5+Y*y for q in np.linspace(-1,1,5)]
        if pr:
            for i in range(4):face('c9f6ff',pr[i],pr[i+1],cur[i+1],cur[i],wind=FLOW)
        pr=cur
def berg(x,d,r,h,seed=None):
    seed=rng.uniform(0,9) if seed is None else seed;n=9;R=blob(r,seed,n,.2);a=np.arange(n)*tau/n;tip=v(x+.25*r*cos(seed),h,-d+.2*r*sin(seed))
    rows=[(1.1,-.2,'7fd6ee'),(1.0,.16,'a5e6f6'),(.94,.2,'dff6ff'),(.8,h*.38,'9ad4ef'),(.62,h*.45,'f4fcff'),(.44,h*.78,'a9dcf3'),(.26,h*.84,'ffffff')];pr=None
    for k,(w,y,c) in enumerate(rows):
        ring=[v(x+R[i]*w*cos(a[i])+.25*r*cos(seed)*y/h,y+(h*.09*sin(3*i+seed+k) if k>2 else 0),-d+R[i]*w*sin(a[i])) for i in range(n)]
        if pr:
            for i in range(n):face(shade(c,.06),pr[i-1],pr[i],ring[i],ring[i-1])
        if k==1:shore(x,d,[(q[0]-x,q[2]+d) for q in ring])
        pr=ring
    for i in range(n):face(shade('ffffff',.02),pr[i-1],pr[i],tip)
def floe(x,d,r):
    n=int(rng.integers(5,8));R=blob(r,rng.uniform(0,9),n,.12);a=np.arange(n)*tau/n+rng.uniform(0,1);lo=[v(x+R[i]*cos(a[i]),-.08,-d+R[i]*sin(a[i])) for i in range(n)]
    hi=[q*v(1,0,1)+Y*.17+(v(x,0,-d)-q*v(1,0,1))*.06 for q in lo]
    for i in range(n):face(shade('8fd3ec'),lo[i-1],lo[i],hi[i],hi[i-1])
    face(shade('f2fbff',.02),*hi);shore(x,d,[(q[0]-x,q[2]+d) for q in lo])
def volcano(x,d,r,h):
    n=34;a=np.arange(n)*tau/n;pr=None;rough=[1+.07*sin(5*t)+.05*sin(11*t+1) for t in a]
    prof=[(1.03,-.3),(1,.1),(.86,h*.1),(.72,h*.24),(.58,h*.42),(.45,h*.62),(.33,h*.84),(.27,h),(.22,h*.97),(.17,h*.84),(0,h*.82)]
    streams=[.2,1.25,1.95,2.9,4.6]
    for k,(w,y) in enumerate(prof):
        ring=[v(x+r*w*rough[i]*cos(a[i]),y+(.1*rng.uniform(-1,1) if 1<k<8 else 0),-d-r*w*rough[i]*sin(a[i])) for i in range(n)]
        if pr:
            for i in range(n):
                t=a[i]-pi/n+.12*sin(k*1.7);hot=k>=8
                face(rgb('ff8a22')*rng.uniform(.9,1.1) if hot else shade(['2f2530','3b2d33','46323a'][int(rng.integers(3))],.1),pr[i-1],pr[i],ring[i],ring[i-1],wind=LAVA if hot else 0)
        if k==1:shore(x,d,[(q[0]-x,q[2]+d) for q in ring])
        pr=ring
    def slope(w):return np.interp(w,[q[0] for q in prof[7::-1]],[q[1] for q in prof[7::-1]])
    for j,(s0,end) in enumerate(((4.05,.98),(4.75,.72),(5.45,1.0),(3.3,.8),(.3,.7))):
        pr=None
        for w in np.linspace(.25,end,15):
            t=s0+.16*sin(w*9+j*2)+.07*sin(w*21+j);rr=r*w*np.interp(t%tau,a,rough,period=tau);h=slope(w)+.13
            wd=(.16+.34*w)*(1.15 if j in(0,2) else .8)*(1 if w<end*.93 else .5);c=v(x+rr*cos(t),h,-d-rr*sin(t));e=v(-sin(t),0,-cos(t))*wd
            cur=(c-e-Y*.12,c-e*.5+Y*.04,c+e*.5+Y*.04,c+e-Y*.12)
            if pr:
                for i in range(3):face('ff8a22',pr[i],pr[i+1],cur[i+1],cur[i],wind=LAVA)
            pr=cur
def crack(x,d,y,ln,yaw):
    p=[v(x+(i-3)*ln/6*cos(yaw)+rng.uniform(-.1,.1),y,-d+(i-3)*ln/6*sin(yaw)+rng.uniform(-.14,.14)) for i in range(7)]
    for i in range(6):
        w=.1*sin(pi*(i+.5)/6)+.03;q=v(-sin(yaw),0,cos(yaw))*w;face('ff7a1c',p[i]-q,p[i]+q,p[i+1]+q,p[i+1]-q,wind=LAVA)
def wreck(x,d,yaw,rz=.5,rx=.0,s=.55,y=-.3,c='6f7d72'):
    put('wood',x,d,y,yaw,s,rx,rz,c);shore(x,d,[(s*(2.2*cos(a)*cos(yaw)-.7*sin(a)*sin(yaw)),s*(2.2*cos(a)*-sin(yaw)-.7*sin(a)*cos(yaw))) for a in np.arange(12)*tau/12])
def grove(x,d,y,r,k,fn,**kw):
    for i in range(k):
        a=i*2.4+rng.uniform(0,.8);q=r*np.sqrt((i+.5)/k);fn(x+cos(a)*q,d+sin(a)*q,y,**kw)
def scatter(k,fn,lo=7.6,hi=16,gap=2.2,dmin=0,dmax=46):
    """Fill the margins, away from the route and from land already placed."""
    done=0
    for _ in range(k*12):
        x=rng.uniform(lo,hi)*rng.choice([-1,1]);d=rng.uniform(dmin,dmax)
        if room(x,d)<gap or any(min((x-px)**2+(d-pd)**2 for px,pd in s)<1.3 for s in shores):continue
        fn(x,d);done+=1
        if done==k:return
# ---------------------------------------------------------------- eight seas
def sea0():
    isle(-8.4,9.2,4.3,.6,seed=1);put('house5',-8.2,9.4,.55,.2,.92);hut(-6.6,7.6,.5,1.,.3);hut(-9.9,7.2,.5,1.,-.3,'d9a066','cf5a3c');grove(-9.2,10.8,.55,2.6,6,palm);palm(-5.6,9.4,.3,.9);jetty(-5.2,6.2,-.6,6)
    isle(1.4,20.9,2.7,.55,seed=4);put('coast34_wall',1.2,21.4,.2,0,.52);palm(3.1,20.2,.3,.95);palm(-.4,20,.3,.85);bush(2.6,22.3);bush(0,19.4,.4,.35)
    isle(10.6,17.4,3.6,.6,seed=2);grove(10.8,17.6,.6,2.3,6,palm);hut(8.8,16.2,.4,1.05,.4,'e0a868','3b9aa6');jetty(8.3,14.9,-.35,5)
    isle(-10.6,27,4.,.65,seed=6);grove(-10.4,27.6,.6,2.7,7,palm);hut(-8.3,26.2,.45,1.,.5);bush(-9,25)
    isle(-4.6,30.6,2.1,.4,seed=8);palm(-4.9,31,.4,1.05);palm(-4,30.4,.35,.85);put('cargo',-5.4,29.6,.25,.4,.5)
    isle(11.6,31.6,3.4,.6,seed=3);grove(11.6,31.8,.6,2.2,5,palm)
    skullrock(-7.4,40.2,1.25);isle(-9.6,41.2,3.6,1.3,True,seed=5);grove(-9.9,42.6,1.4,2,4,palm);flag(-7.4,40.8,5.0,1.7,'2a2230')
    isle(8.8,40.4,3.1,.6,seed=7);put('coast34_wall',8.6,40.8,.25,.2,.66);palm(6.9,39.9,.3);palm(10.8,40.4,.3)
    isle(5.6,.8,1.5,.35,seed=2);palm(5.7,.9,.3,.95)
    for x,d in((-.4,10.6),(-8.6,16.8),(3.4,25.4),(9.4,24.6),(-1.8,14.6),(9.6,5.2)):rocks(x,d,.8,4,.34,'d9a877')
    scatter(7,lambda x,d:(isle(x,d,rng.uniform(1.1,1.8),.35),palm(x,d,.3,.95)))
def sea1():
    J=('2f7a3a','468f38','256b3c')
    isle(9.6,8.2,4.6,2.5,True,seed=2);grove(9.8,8.8,2.6,3,13,tree,c=J,s=1.15);brook(9.6,8.2,4.6,2.5,2,2.35,1.2);palm(7.6,5.6,.2,.9)
    isle(-10.6,16.8,4.6,3.3,True,seed=5);grove(-10.8,17.2,3.4,3.1,12,tree,c=J,s=1.2);brook(-10.6,16.8,4.6,3.3,5,.75,1.3)
    arch(-1.6,20.4,2.4,2.5,'8a6246',.35);rocks(-1.6,20.4,3,4,.4)
    isle(-6.2,3.0,1.8,.5,seed=1);grove(-6.2,3.2,.5,1.,3,palm);
    isle(.6,9.6,2.1,.4,seed=7);ribs(.6,9.6,.42,.72,.5);palm(1.7,10.6,.35,.8)
    isle(11.4,24.6,4,1.9,True,seed=9);grove(11.6,25,2,2.7,10,tree,c=J,s=1.1);spire(8.2,27.6,.8,2.6)
    isle(2.8,28.8,2.3,.6,seed=3);grove(3,29.2,.6,1.4,5,tree,c=J);flag(1.8,28.2,.5,1.5,'d8c39a');hut(3.6,27.8,.5,.95,-.2,'8a6a45','7f9b45')
    isle(-11.6,32.6,3.6,2.7,True,seed=4);grove(-11.8,33,2.8,2.4,8,tree,c=J)
    # Shark bay: a ring of teeth.
    for i in range(9):
        a=.15+i*.36;x,d=2.6+cos(a)*6.8,40+sin(a)*4.6
        if room(x,d)>1.5:spire(x,d,.62+.3*sin(i*2.),2.2+1.3*sin(i*1.7)**2,'74584a',4)
    isle(-6.6,41.2,3,1.6,True,seed=6);grove(-7,41.6,1.6,2,6,tree,c=J);ribs(-4.4,38.6,.0,.75,-.5)
    for x,d in((6.8,13.6),(-8.6,23.6),(6,33.8),(-6.6,35.4)):rocks(x,d,1.,5,.42)
    scatter(9,lambda x,d:(isle(x,d,rng.uniform(1.2,2.),rng.uniform(.7,1.6),True),tree(x,d,.9,1.,J)))
def sea2():
    S='4c5470'
    isle(-9.4,8.2,3.9,2.2,True,seed=3);put('coast34_wall',-9.2,8.6,1.9,.2,.68);deadtree(-7.4,7.8,2.2,1.);lantern(-7,6.4,.5,1.5,'ffd27a')
    isle(-1.4,10.6,1.7,.9,True,seed=5);deadtree(-1.3,10.8,.9,1.1)
    isle(10.4,17.8,3.8,2.8,True,seed=8);spire(9.4,18,1.4,5.2,S,6);spire(11.8,19,1.1,4,S);deadtree(8,16.6,2.6)
    isle(-11.4,18.6,2.9,1.8,True,seed=1);spire(-11.6,19,1.2,4.2,S)
    wreck(7.6,5.2,.8,.45,.15,.6,-.35,'7d7f8c');wreck(-2.6,22,2.3,-.5,.1,.52,-.4,'7d7f8c')
    isle(-11.6,30.4,3.4,2.6,True,seed=4);spire(-12,31,1.3,5,S,6);deadtree(-9.8,29.4,2.6)
    isle(11.6,32.6,2.9,2,True,seed=2);spire(11.4,33,1.2,4.4,S)
    isle(-9.4,40.8,3.4,1.9,True,seed=9);put('coast34_wall',-9.4,41,1.6,.2,.6);isle(10.6,42.6,3,1.6,True,seed=7);spire(10.2,43,1.2,3.6,S)
    for x,d in((3.4,3),(-8,13.2),(9.4,13.4),(-4,29),(8.8,38),(0,41.6)):rocks(x,d,1.,5,.5,S,1.5)
    scatter(8,lambda x,d:spire(x,d,rng.uniform(.6,1.1),rng.uniform(1.8,3.6),S))
def sea3():
    isle(-9.6,9.6,4.,.9,seed=3);grove(-9.6,10,.9,2.7,9,pine,s=1.15);hut(-7.4,7.8,.7,1.1,.4,'a8653c','f4fbff');hut(-9.2,6.6,.6,1.,-.1,'b5764a','eef8ff')
    berg(1.2,10.6,1.5,2.6,2);berg(10.8,15.6,3.2,6.2,5);berg(-1.2,19.6,1.7,3.1,7);berg(8.6,20.2,1.5,2.4,1)
    isle(-11.4,25.8,3.8,2.2,True,seed=6);grove(-11.4,26.2,2.3,2.6,7,pine,s=1.1);berg(-8.6,29.2,1.6,3.4,3)
    isle(-3.2,30.2,1.9,.5,seed=1);grove(-3.2,30.6,.5,1.,3,pine);put('house4',-2.6,29.6,.35,.3,.5,tint='bfe4f7')
    berg(11.4,32.8,3.3,7,8);berg(7.6,36.6,1.6,3.2,4);berg(-10.6,37.4,2.8,5.4,2);berg(5.4,43.6,2.2,4.2,6);berg(-9.6,18.2,1.4,2.2,9)
    # Broken pack ice where the dragon came up.
    for i in range(30):
        a=i*2.4;q=2.4+.95*np.sqrt(i)*1.15;x,d=1.6+cos(a)*q*1.2,41.6+sin(a)*q*.72
        if room(x,d)>1.5:floe(x,d,rng.uniform(.45,1.05))
    for i in range(70):
        x,d=rng.uniform(-14,14),rng.uniform(0,45)
        if room(x,d)>1.35 and not any(min((x-px)**2+(d-pd)**2 for px,pd in s)<1.0 for s in shores):floe(x,d,rng.uniform(.3,.95))
    crystal(-7.8,11.6,.8,.7,'8fe9ff')
def sea4():
    volcano(8.6,38.2,6.2,6.6);isle(3.6,12.2,2.2,.8,True,seed=2);crack(3.6,12,.98,2.6,.5);spire(4.4,12.9,.7,2.4)
    isle(9.8,7.6,4,1.7,True,seed=5);put('coast34_lava',10,8.4,1.4,.4,.92);crack(8,6.4,1.84,2,.8);deadtree(7.6,8.2,1.7,1.,'241a1c')
    isle(-10.8,18.4,4.1,2.4,True,seed=3);put('coast34_lava',-11.2,19,2.1,1.4,1.05);crack(-9,17,2.56,2.6,-.5);deadtree(-8.7,19.6,2.3,1.1,'241a1c')
    for i in range(11):
        a=i*2.4;x,d=-1.6+cos(a)*.55*np.sqrt(i+1),21.8+sin(a)*.5*np.sqrt(i+1);h=1.1+1.9*abs(sin(i*1.9));rod((x,-.2,-d),(x,h,-d),.36,shade('3a2d36',.14),6);
    shore(-1.6,21.8,[(2.1*cos(a),1.8*sin(a)) for a in np.arange(14)*tau/14])
    isle(11,27.4,3.2,1.3,True,seed=7);crack(10,26.4,1.5,2.2,.3);put('house8',11.2,27.8,1.3,.3,.66,tint='6b4a44')
    isle(-11.6,29.6,3.,1.8,True,seed=8);spire(-11.6,30,1.1,4);isle(.6,33.6,1.5,.7,True,seed=1);crack(.6,33.4,.88,1.6,.9)
    isle(-9.4,39.8,3.8,2.1,True,seed=4);put('coast34_lava',-9.6,40.6,1.8,2.2,1.);spire(-7,38.4,.9,3)
    for x,d in((-1.4,7.6),(5.6,1.6),(-8.6,6.2),(8,14.6),(-5,25.4),(-9,24.8),(3,41.6)):rocks(x,d,1.,5,.5,None,1.4)
    scatter(9,lambda x,d:spire(x,d,rng.uniform(.6,1.2),rng.uniform(1.4,3.4)))
def sea5():
    isle(-9.2,8.4,3.9,.6,seed=2);[grave(-9.4+1.1*(i%4)+rng.uniform(-.2,.2),7+1.2*(i//4),.55,1.05) for i in range(10)];deadtree(-10.6,10.4,.6,1.5);deadtree(-7.2,9.8,.5,1.2);lantern(-6.6,7.,.3,1.5)
    wreck(1.2,8.,.5,.42,.1,.78);wreck(10.2,16.4,-.7,-.5,.12,.95,-.5);wreck(1.8,20.2,2.6,.6,.05,.7);wreck(-9.8,16.4,1.,.4,-.1,.8);wreck(9.6,24.6,.3,.5,.1,.75);wreck(-8.4,31.6,2.7,-.45,.1,.9);wreck(-3.4,31.2,.9,.55,0,.62)
    isle(-10.8,25.2,3.3,.7,seed=5);put('house8',-10.4,25.8,.55,.4,.85,tint='8b9a8c');deadtree(-8.6,24.6,.5,1.3);lantern(-8.1,26.2,.3)
    isle(11.4,8,2.9,1.4,True,seed=3);spire(11.6,8.4,1.1,4.2,'4b5257',6);deadtree(9.6,7.2,1.3)
    isle(1.4,26.2+.0,.9,.4,seed=7);deadtree(1.4,26.3,.35,1.1)
    isle(11.4,32,2.7,.7,seed=8);[grave(10.6+.9*(i%3),31+1.1*(i//3),.6) for i in range(6)];deadtree(12.4,33,.6,1.4);lantern(9.4,31,.4)
    skullrock(-8.4,40.8,1.2,'7a8078','86ffae');isle(-10.8,42,3,1.4,True,seed=1);arch(8.6,41,2.4,2.8,'555c60',-.3);lantern(6.1,39.8,.9)
    for x,d in((-2,11.6),(8.8,20),(-1,36),(3.6,35),(6.4,2.6),(-7,18)):rocks(x,d,.9,4,.42,'565e60',1.3)
    for i in range(16):
        x,d=rng.uniform(-9,9),rng.uniform(2,44)
        if room(x,d)>1.5:rod((x,-.3,-d),(x+rng.uniform(-.5,.5),rng.uniform(.8,1.8),-d+.1),.07,'4a4540',5,.05)
    scatter(6,lambda x,d:wreck(x,d,rng.uniform(0,6),rng.uniform(.3,.6)*rng.choice([-1,1]),0,rng.uniform(.6,.9)))
def trident(x,d,y,h,s=1.,g='f3bf45'):
    with at(x,d,y,0,s):
        rod((0,-.5,0),(0,h,0),.2,g,9);box((0,h,0),(2.6,.3,.34),g);rod((0,h-.5,0),(0,h-.1,0),.36,'35cfe0',9)
        for q in(-1.15,0,1.15):
            t=1.9 if q else 2.5;rod((q,h,0),(q,h+t*.75,0),.15,g,7,.11)
            for w in(-1,1):face(g,(q,h+t,0),(q+w*.42,h+t*.52,0),(q,h+t*.68,.14));face(rgb(g)*.8,(q,h+t,0),(q+w*.42,h+t*.52,0),(q,h+t*.68,-.14))
def sea6():
    M='f4ead2'
    isle(9.2,8.6,4.3,1.8,True,seed=2);temple(9,9.2,1.9,1.45,-.25);brook(9.2,8.6,4.3,1.8,2,2.45,1.3);column(6.6,9.4,1.8,1.7);bush(11.4,7.4,1.9,.5,('3fa88a','62c49a'))
    isle(1.2,9.2,1.7,.5,seed=6);column(.6,9.4,.4,1.9);column(1.8,9.6,.4,1.2,broken=True);column(1.2,8.5,.4,1.5)
    isle(-10.4,16.6,4.2,2.8,True,seed=4);temple(-10.4,17.2,2.95,1.35,.3,roof='d8913b');brook(-10.4,16.6,4.2,2.8,4,.55,1.4);brook(-10.4,16.6,4.2,2.8,4,1.35,1.)
    isle(-.6,20.4,2.5,.7,seed=1);trident(-.6,20.8,.6,3.9,.82)
    for a in np.arange(6)*tau/6:column(-.6+1.6*cos(a),20.7+1.3*sin(a),.55,1.,.16,broken=a>3)
    isle(12.2,23.4,3.6,2.3,True,seed=8);temple(12.2,24,2.45,1.15,-.3);brook(12.2,23.4,3.6,2.3,8,2.5,1.2)
    isle(1,31.2,1.8,.5,seed=5);column(.4,31.2,.4,1.8);column(1.6,31.6,.4,1.8);box(v(1,2.45,-31.4),(1.9,.24,.5),M)
    isle(-11.2,32.2,3.3,1.8,True,seed=3);temple(-11.2,32.8,1.95,1.1,.35)
    # The throne of the sea god.
    isle(8.8,40.6,4.4,3.2,True,seed=9);temple(8.6,41.4,3.35,1.85,-.2);brook(8.8,40.6,4.4,3.2,9,2.5,1.7);brook(8.8,40.6,4.4,3.2,9,1.55,1.3)
    isle(-7.8,41.4,3.,1.7,True,seed=7);trident(-7.6,41.8,1.7,3.6,.95);brook(-7.8,41.4,3.,1.7,7,.8,1.1)
    for x,d in((3.2,14.4),(-3.6,3.2),(-8,24.8),(4,27),(-1.2,34.6),(9.6,29.6)):
        for i in range(3):column(x+rng.uniform(-1,1),d+rng.uniform(-.7,.7),-.2,rng.uniform(.7,1.7),.2,broken=True,rz=rng.uniform(-.3,.3))
    scatter(7,lambda x,d:(isle(x,d,rng.uniform(1.1,1.9),rng.uniform(.6,1.4),True),column(x,d,.6,2.)))
def sea7():
    C=['b45cff','5de0ff','ff5fc4']
    isle(11.6,5.4,3.7,2.2,True,seed=2);crystal(11.2,6,2.2,1.5,C[0],6);crystal(9,4.4,1.,.8,C[1])
    isle(-9.8,8.8,4,2.8,True,seed=5);crystal(-9.6,9.4,2.8,1.8,C[1],6);crystal(-7.2,7.4,.7,.8,C[0]);spire(-12,10,1.3,5)
    isle(.2,8.6,1.5,.7,True,seed=1);crystal(.2,8.8,.7,.9,C[2],5)
    arch(-.6,17.6,2.,2.3,'392c66',.3);crystal(-.6,17.8,-.1,.7,C[1]);isle(10.4,17.8,3.5,2.6,True,seed=7);crystal(10.4,18.2,2.6,1.6,C[2],6);spire(12.6,19,1.2,5.4)
    isle(-11.2,22.4,3.4,2.4,True,seed=3);crystal(-11,23,2.4,1.5,C[0],6);spire(-8.6,25,.9,3.4)
    isle(12.4,29.4,2.7,2,True,seed=4);crystal(12.2,29.8,2,1.3,C[1],5)
    # The sea pours into the deep.
    cx,cd,rx,rd=CHASM;n=72;a=np.arange(n)*tau/n;K=chasm_edge(a);pr=None
    for k,(w,y) in enumerate(((1.03,.02),(1.0,-.06),(.975,-.35),(.95,-1.),(.925,-2.2),(.90,-4.),(.87,-6.5),(.83,-10.),(.78,-15.))):
        ring=[v(cx+rx*w*K[i]*cos(a[i]),y+(.05*sin(9*a[i]) if k>1 else 0),-(cd+rd*w*K[i]*sin(a[i]))) for i in range(n)]
        if pr:
            for i in range(n):face(rgb('b9a0ff')*(1. if k<8 else .05),pr[i-1],pr[i],ring[i],ring[i-1],wind=FLOW)
        pr=ring
    face('05020c',*pr)
    for i in range(7):
        t=2.9+i*.62;x,d=cx+rx*1.16*cos(t),cd+rd*1.2*sin(t)
        if room(x,d)>1.6:spire(x,d,rng.uniform(.6,1.),rng.uniform(1.8,3.4),k=4);crystal(x+.8,d+.2,0,.6,C[i%3],3)
    for i in range(5):
        t=.5+i*.55;x,d=cx+rx*1.24*cos(t),cd+rd*1.3*sin(t)
        if room(x,d)<1.7:continue
        spire(x,d,1.1,3.6+1.6*sin(i*2),k=6);crystal(x-.9,d-.4,.2,1.,C[(i+1)%3],4)
    for x,d in((-6.4,3.2),(9,11.6),(2.6,20.4),(-4.6,26)):rocks(x,d,1.,5,.45,None,1.6)
    scatter(8,lambda x,d:(spire(x,d,rng.uniform(.6,1.1),rng.uniform(1.6,3.2)),crystal(x+.7,d-.3,0,.6,C[int(rng.integers(3))],3)),dmax=30)
def own_light(k):
    for m in range(k,len(geo.colors)):geo.colors[m]=geo.colors[m][:3]+bytes([GLOW])
def star(x,d,y,s,c='ffcf5a'):
    """A fallen star: a burning heart that broke out of its crust."""
    lump(v(x,y+.10*s,-d),(s*.95,s*.62,s*.85),shade('3a4258',.08),13)
    for j in range(5):a=j*tau/5+x;lump(v(x+s*.74*cos(a),y+.20*s,-d+s*.70*sin(a)),(s*.34,s*.42,s*.34),shade('4b5570',.1),8)
    k=len(geo.colors);lump(v(x,y+.52*s,-d),(s*.60,s*.56,s*.56),c,12)
    for j in range(5):
        a=j*tau/5+x+.5;b=v(x+.34*s*cos(a),y+.62*s,-d+.34*s*sin(a));rod(b,b+v(cos(a)*.55,.62,sin(a)*.55)*s,.16*s,'ffe9a8' if j%2 else c,4,.01,caps=False)
    own_light(k)
def glowreef(x,d,y,s,c='58f2dc'):
    """Coral that stores the light of the plankton."""
    k=len(geo.colors)
    for j in range(5):
        a=j*2.4+x;t=v(x+cos(a)*.42*s,y+(1.25-.15*j)*s,-d+sin(a)*.42*s);b=v(x+cos(a)*.10*s,y-.08,-d+sin(a)*.10*s);m=(b+t)*.5
        rod(b,t,.10*s,rgb(c)*(.72 if j%2 else .95),5,.055*s,caps=False);rod(m,m+v(cos(a+1.3)*.34,.42,sin(a+1.3)*.34)*s,.06*s,rgb(c)*.9,4,.03*s,caps=False);lump(t,(.12*s,.12*s,.12*s),'d8fff4',6)
    own_light(k)
NIGHTPALM=('2f8a78','49b596')
def dome(x,d,y,s=1.):
    """The star watchers' house: a round wall, a split dome and a long glass."""
    o=v(x,y,-d)
    rod(o-Y*.1,o+Y*.95*s,.95*s,'c9d6dc',12,.90*s);rod(o+Y*.95*s,o+Y*1.07*s,1.02*s,'e2b04e',12,1.02*s)
    for k,(a,b) in enumerate(((1.,.86),(.86,.55),(.55,.0))):
        h0,h1=[(1-q*q)**.5 for q in(a,b)]
        for i in range(12):
            t,u=i*tau/12,(i+1)*tau/12;q=lambda r_,h,w:o+v(r_*.92*cos(w),1.07+h*.92,r_*.92*sin(w))*s
            face(shade('2f6d86' if i!=3 else '12202e',.05),q(a,h0,t),q(a,h0,u),q(b,h1,u),q(b,h1,t))
    rod(o+v(0,1.45,.35)*s,o+v(.10,2.35,1.55)*s,.15*s,'e2b04e',8,.20*s);rod(o+v(.10,2.35,1.55)*s,o+v(.104,2.38,1.59)*s,.17*s,'aef7ff',8,wind=GLOW)
    for q in(-.45,.45):k=len(geo.colors);box(o+v(q,.5,.90)*s,(.2*s,.3*s,.10*s),'ffd66e');own_light(k)
def sea8():
    A,T='ffcf5a','58f2dc'
    isle(9.4,5.2,3.5,1.1,True,seed=3);dome(9.3,5.4,1.1,1.25);palm(7.5,4.4,1.,.95,c=NIGHTPALM);palm(11.2,4.2,1.,1.05,c=NIGHTPALM);glowreef(7.,3.,0,.7,T)
    isle(-10.4,11.4,3.8,.7,seed=6);star(-9.8,11.6,.65,1.35,A);grove(-11,12.6,.6,2.4,5,palm,c=NIGHTPALM);glowreef(-7.4,9.6,.15,.8,T)
    isle(-1.2,12.4,1.7,.4,seed=2);star(-1.3,12.5,.38,.75,A);glowreef(0.,11.6,.2,.55,T)
    isle(11.2,18.8,3.7,2.1,True,seed=8);star(10.4,18.9,2.15,1.15,A);spire(13,20,1.1,4.2);palm(9.,17.2,1.9,1.,c=NIGHTPALM);glowreef(7.6,16.4,0,.8,T)
    arch(-11.,18.2,1.8,2.9,'3f5876',.3);glowreef(-10.8,18,0,1.,T);star(-8.8,16.2,0,.6,A)
    isle(-12.2,27.6,3.5,1.5,True,seed=5);grove(-12,28,1.6,2.2,5,palm,c=NIGHTPALM);star(-10.2,26.4,1.3,.85,A)
    isle(2.4,21.8,1.5,.35,seed=9);palm(2.2,22,.3,1.,c=NIGHTPALM);palm(3.,21.6,.3,.8,c=NIGHTPALM);glowreef(1.4,21,.2,.5,T)
    isle(11.6,30.8,3.2,.6,seed=4);hut(10.6,29.4,.5,1.05,.3,'7d98a6','e2b04e');palm(12.4,31.6,.5,1.1,c=NIGHTPALM);palm(11,32.2,.5,.95,c=NIGHTPALM);glowreef(8.9,29.2,.1,.7,T)
    isle(-9.4,39.6,3.4,1.2,True,seed=7);column(-10.2,39.,1.2,2.2,.26,'c9d6dc');column(-8.6,39.8,1.2,1.5,.26,'c9d6dc',broken=True);star(-9.3,41.4,1.3,.9,A)
    isle(9.8,40.6,3.4,.7,seed=1);star(10.2,41.,.7,1.5,A);grove(9.2,41.8,.6,2.2,4,palm,c=NIGHTPALM);glowreef(7.,39.2,.1,.8,T)
    for x,d in((-7.6,2.2),(2.,3.),(7.4,24.6),(-5.6,31.4),(1.,32.4),(-4.6,41.8)):rocks(x,d,.9,4,.4,None,1.3);glowreef(x+.4,d-.6,0,.55,T)
    scatter(9,lambda x,d:(isle(x,d,rng.uniform(1.,1.6),.4),star(x,d,.35,.6,A) if rng.uniform()<.5 else palm(x,d,.3,.95,c=NIGHTPALM),glowreef(x+.9,d-.7,0,.5,T)))
def chasm_edge(a):return 1+.07*np.sin(3*a+1)+.045*np.sin(5*a+.4)
def puff(x,d,s=1.,y=.1):
    """A bank of cloud that has settled against the shore."""
    # Round heads that grow out of one another, white to the sky, rosy where they lie on the water
    from carve import vface
    n,m=8,5;top,low=rgb('f6e6e2'),rgb('c99bb4')
    for a,b,q,h in((0,0,.62,.30),(.60,.12,.46,.20),(-.58,.05,.50,.22),(.16,-.36,.38,.14)):
        o=v(x+a*s,y+h*s*.5,-d-b*s);p=lambda i,j:o+q*s*v(sin(pi*j/m)*cos(tau*(i+.5*(j%2))/n),.74*cos(pi*j/m),.86*sin(pi*j/m)*sin(tau*(i+.5*(j%2))/n))*(1+.05*sin(i*2.3+j*1.7+x))
        c=lambda p_:low+(top-low)*np.clip((p_[1]-o[1])/(q*s)*.8+.45,0,1)
        for j in range(m-1):
            for i in range(n):
                k=j%2;A,B,C_,D_=p(i,j),p(i+1,j),p(i+(0 if k==0 else 1),j+1),p(i+(1 if k==0 else 0),j+1)
                for t in((A,B,C_),(A,C_,p(i-1+(0 if k==0 else 1),j+1))):
                    t=list(t)
                    if np.linalg.norm(np.cross(t[1]-t[0],t[2]-t[0]))<1e-7:continue
                    if np.cross(t[1]-t[0],t[2]-t[0])@(sum(t)/3-o)<0:t[1],t[2]=t[2],t[1]
                    vface(t,[c(w) for w in t])
def blossom(x,d,y,s=1.):
    """A white tree that flowers in the first light."""
    from wonders import cherry
    cherry(x,d,y,s*1.15,int(abs(x*7+d*3))%2,('c4557f','d86f94','e588a5','eda0b4','f2b2c0'),'a98a86')
ROSY=('d97a9a','e0a84a')
def sunring(x,d,y,r,n=20,gap=(4,5),c='efbd52'):
    """A golden hoop that once held a star, broken at the top."""
    o=v(x,y,-d)
    for i in range(n):
        if i in gap:continue
        a,b=tau*i/n,tau*(i+1)/n;rod(o+v(cos(a),sin(a),.18*sin(a))*r,o+v(cos(b),sin(b),.18*sin(b))*r,.11*r,shade(c,.05),7,caps=(i-1) in gap or (i+1) in gap)
    for i in range(0,n,4):a=tau*(i+.5)/n;rod(o+v(cos(a),sin(a),.18*sin(a))*r*1.06,o+v(cos(a),sin(a),.18*sin(a))*r*1.34,.06*r,'fff0c0',5,.02)
def eclipse(x,d,y,r):
    """The dark place in the sky, with its crown of light. It stands at the end of the chart."""
    o=v(x,y,-d);n=32;P=lambda a,q,z=0.:o+v(cos(a)*q,sin(a)*q*.94,.34*sin(a)*q+z)
    for i in range(n):
        a,b=tau*i/n,tau*(i+1)/n;face('0c0818' if i%2 else '150e2a',P(a,r),P(b,r),o)
        k=len(geo.colors);face('fff2c8',P(a,r*1.10,.02),P(b,r*1.10,.02),P(b,r*.98,.04),P(a,r*.98,.04));face('ffc85a' if i%2 else 'ffdc8a',P(a,r*1.10,.02),P((a+b)/2,r*(1.50 if i%4==0 else 1.24),0.),P(b,r*1.10,.02));own_light(k)
def sea9():
    A='ffd25e';H=lambda x,d,y,s,yaw,c=0:hut(x,d,y,s,yaw,'fff4e6',ROSY[c]);T=lambda *q:[blossom(*p) for p in q];C=lambda *q:[puff(*p,0.) for p in q]
    isle(-9.6,4.8,3.6,1.2,True,seed=3);H(-10.2,4.,1.2,1.1,.3);H(-8.2,5.4,1.2,.9,-.3,1);T((-11.2,5.8,1.2,1.1),(-8.8,3.4,1.1,.8));C((-6.6,3.2,1.2),(-12.2,2.6,1.3),(-7.4,6.9,1.))
    isle(10.4,8.6,3.5,.7,seed=6);T((9.4,8.,.65,1.25),(11.4,9.6,.65,1.05),(10.9,7.2,.6,.8));C((7.6,6.9,1.1),(12.,6.,1.2));sunring(3.2,11.2,1.9,1.7);C((2.1,11.,.9),(4.5,11.4,1.))
    isle(-11.4,15.2,3.4,2.1,True,seed=8);column(-12.,14.4,2.1,2.2,.28,'fff6e8');column(-10.2,15.,2.1,2.2,.28,'fff6e8');column(-11.,16.4,2.1,1.5,.28,'fff6e8',broken=True);T((-12.8,16.2,2.1,.9),);C((-8.2,13.6,1.2),(-8.8,16.8,1.))
    isle(10.8,16.8,2.6,.5,seed=5);star(10.8,16.8,.45,1.1,A);C((8.6,15.6,1.1),(12.6,18.3,1.2),(9.4,18.6,.9))
    isle(-9.9,24.4,3.2,.6,seed=2);H(-10.6,24.,.55,1.,.25,1);T((-8.6,25.2,.55,1.15),(-11.6,25.6,.55,.95));C((-7.2,23.,1.1),(-12.4,22.4,1.1))
    isle(11.6,26.8,3.5,1.6,True,seed=4);T((10.6,26.2,1.6,1.2),(12.6,27.8,1.6,1.1));sunring(11.8,28.6,3.6,1.3,c='d9a848');C((8.4,25.4,1.2),(9.,28.4,1.1),(13.2,24.2,1.))
    isle(1.6,20.9,1.4,.35,seed=9);T((1.6,21.,.3,1.),);C((.4,20.2,.8),(2.9,20.6,.7))
    # The last stretch: everything white breaks off and the dark stands over the lane.
    for x,d,h in((-11.4,33.4,3.4),(-9.4,36.6,4.6),(-11.,40.,3.4),(11.2,33.,4.2),(9.6,36.8,4.9),(11.6,40.4,3.2)):spire(x,d,1.05,h,'5a4a86',6);crystal(x+.9,d-.5,.1,1.2,'a68cf4',4);puff(x-.6,d-1.2,1.,0.)
    eclipse(.6,44.2,6.6,4.6)
    for x,d in((-3.4,3.8),(7.2,13.2),(-7.6,20.),(5.8,31.2),(-1.2,31.8),(7.,23.8),(-3.,41.4),(4.4,41.2)):puff(x,d,rng.uniform(.8,1.2),0.)
    scatter(9,lambda x,d:(isle(x,d,rng.uniform(1.,1.6),.4),T((x,d,.35,.9)),puff(x+1.,d-.8,.8,0.)) if d<31 else spire(x,d,.8,rng.uniform(1.6,3.),'5a4a86',5))
def jar(half=10.9,neck=8.2):
    """The bottle itself: its glass where it meets the water, the lights along it, and the shelf it lies on."""
    out=lambda d:neck+(half-neck)*np.clip((d-4.)/6.,0,1)**2*(3-2*np.clip((d-4.)/6.,0,1));D_=np.arange(-.6,40.6,1.0);L_=[[(s*out(d),d) for d in D_]+[(s*(half-3.2*(1-cos(a))*1.15),40.4+3.6*sin(a)) for a in np.linspace(.25,pi/2,5)] for s in(-1,1)]
    for s,P in zip((-1,1),L_):
        for i,((x0,d0),(x1,d1)) in enumerate(zip(P,P[1:])):
            a,b=v(x0,0,-d0),v(x1,0,-d1);o=v(s*.34,0,0)
            # Where the glass stands on the shelf: a dark thin foot and the light that gathers in it
            q=[a-Y*.1,b-Y*.1,b+o*.5+Y*.10,a+o*.5+Y*.10];face(shade('3f8f8a',.03),*q);face(shade('3f8f8a',.03),*q[::-1])
            # The shelf: boards on both sides, under the curve of the glass
            e=s*24.;h=-.02;w=.20
            for r0,r1,c in((0,.05,'4a2a1a'),(.05,.30,'6b3f26'),(.30,.64,'7a4a2c'),(.64,1.,'64381f')):q=[v(x0+s*w+(e-x0-s*w)*r0,h,-d0),v(x1+s*w+(e-x1-s*w)*r0,h,-d1),v(x1+s*w+(e-x1-s*w)*r1,h+.06,-d1),v(x0+s*w+(e-x0-s*w)*r1,h+.06,-d0)];face(shade(c,.07),*(q if s>0 else q[::-1]))
        shore(0,0,[(x+s*.9,d) for x,d in P]+[(s*24.,46.),(s*24.,-1.)])
def pane(half=10.9,neck=8.2,name='atlas_jar'):
    """The glass of the bottle, a mesh of its own for atlas_jar.gdshader. Red: how far up the wall, green: how far along it, blue: 0 the wall, 1 a light that runs over the top."""
    from carve import vface
    out=lambda d:neck+(half-neck)*np.clip((d-4.)/6.,0,1)**2*(3-2*np.clip((d-4.)/6.,0,1));D_=np.arange(-.6,40.7,.9);n=9
    for s in(-1,1):
        L_=[(s*out(d),d) for d in D_]+[(s*(half-3.2*(1-cos(a))*1.15),40.4+3.6*sin(a)) for a in np.linspace(.15,pi/2,8)]
        prof=[(1.15*sin(t)*1.0-.0,-.12+2.9*(1-cos(t))) for t in np.linspace(0,1.95,n+1)];l=np.r_[0,np.cumsum([np.hypot(b[0]-a[0],b[1]-a[1]) for a,b in zip(L_,L_[1:])])]
        for i in range(len(L_)-1):
            for j in range(n):
                (x0,d0),(x1,d1)=L_[i],L_[i+1];p=lambda x,d,k:v(x+s*prof[k][0],prof[k][1],-d);c=lambda i,k:(255*k/n,min(255,l[i]*5.),0);q=[p(x0,d0,j),p(x1,d1,j),p(x1,d1,j+1),p(x0,d0,j+1)];C=[c(i,j),c(i+1,j),c(i+1,j+1),c(i,j+1)];vface(q,C,255)
    for d,h,w in((11.5,10.,.55),(23.,11.5,.8),(34.5,11.5,.6)):
        m=36
        for i in range(m):
            a,b=pi*i/m,pi*(i+1)/m;p=lambda t,u:v(-10.9*cos(t),h*sin(t),-d-u*w*(.35+.65*sin(t)));q=[p(a,-1),p(b,-1),p(b,1),p(a,1)];vface(q,[(0,255*i/m,255),(0,255*(i+1)/m,255),(255,255*(i+1)/m,255),(255,255*i/m,255)],255)
    geo.save(name)
def sea10():
    import trinkets as T
    T.rng=np.random.default_rng(110);jar()
    # The cork was drawn and lies on the shelf. Behind it the candle that lights the whole sea.
    with at(-12.6,2.6,1.35,.5):
        for a,b,q,p,c in((-1.7,-.6,1.28,1.34,'c8935a'),(-.6,.6,1.34,1.40,'d9a866'),(.6,1.7,1.40,1.46,'cf9c60')):rod((a,0,0),(b,0,0),q,shade(c,.05),14,p,caps=True)
        for i in range(14):a=i*2.4;h=-1.5+3.*((i*.618)%1);lump(v(h,1.34*cos(a),1.34*sin(a)),(.16,.10,.10),'8f5f35',7)
    isle(-7.4,6.2,1.7,.45,seed=3);T.paperpalm(-7.7,6.4,.42,1.0);T.paperpalm(-6.8,5.6,.40,.75)
    isle(8.4,13.8,2.0,.42,seed=6);T.castle(8.5,13.9,.40,.72)
    isle(-8.9,13.,1.5,.4,seed=2);T.thimble(-8.9,13.1,.36,.85)
    isle(8.9,19.9,1.5,.34,seed=8);T.coins(9.0,19.9,.32,6,.85);T.coins(7.9,19.,.05,2,.6)
    T.watch(-8.1,26.8,.10,.52);shore(-8.1,26.8,[(1.9*cos(a),1.9*sin(a)) for a in np.arange(14)*tau/14])
    isle(.8,19.,1.25,.34,seed=9);T.matches(.8,19.1,.30,.85)
    isle(8.8,35.6,1.6,.4,seed=4);T.knight(8.8,35.7,.36,.82,.5)
    isle(-8.6,33.6,1.5,.34,seed=5);T.bigkey(-8.7,33.7,.30,.85,.35)
    for x,d,s,c in((5.2,2.6,.62,'e2604a'),(-3.6,10.4,.6,'f0b53a'),(1.,29.4,.66,'3fa7c8'),(-3.,38.2,.55,'8fc46a')):T.button_(x,d,.02,s,c);shore(x,d,[(s*cos(a),s*sin(a)) for a in np.arange(9)*tau/9])
    for x,d,r,c in((8.3,24.6,.55,('4fc8d8','f6f2e4','e2604a')),(-4.9,30.4,.48,('8f7ae0','f6f2e4','f0b53a'))):T.marble(x,d,-.1,r,c);shore(x,d,[(r*cos(a),r*sin(a)) for a in np.arange(9)*tau/9])
    T.die(-3.6,23.8,-.25,.62,.5);shore(-3.6,23.8,[(.5,.5),(-.5,.5),(-.5,-.5),(.5,-.5)])
    # On the shelf: books, a candle in a dish, other bottles with seas of their own
    def book(x,d,w,l,h,c,y=0.,yaw=0.):
        with at(x,d,y,yaw):geo.box(v(0,h*.5,0),(w,h,l),shade(c,.04));geo.box(v(w*.03,h*.5,.03),(w*.97,h*.72,l*1.01),'f0e2c0')
    for x,d,w,l,h,c,y,a in((14.6,5.2,3.6,5.2,.9,'a8403a',.05,.12),(14.4,5.4,3.2,4.6,.7,'2f6a86',.95,-.10),(14.4,24.,3.4,4.8,.8,'5a8a4a',.05,-.15),(-15.2,20.,3.6,5.4,1.0,'7a3f86',.05,.10),(-15.,20.4,3.0,4.4,.7,'d99a3c',1.05,-.2)):book(x,d,w,l,h,c,y,a)
    for x,d,s in((-14.,11.4,1.),(14.2,15.4,1.15),(-14.4,31.,1.1)):
        with at(x,d,.05,0,s):
            rod((0,0,0),(0,.16,0),1.25,'c98d3c',14,1.4);rod((0,.16,0),(0,2.4,0),.52,'fff2d8',9,.48);rod((0,2.4,0),(0,2.6,0),.05,'3a2a24',4);rod((0,2.5,0),(0,3.6,0),.24,'ffb23c',7,.01,wind=GLOW);rod((0,2.5,0),(0,3.2,0),.15,'fff6cc',6,.01,wind=GLOW)
            for a in(.5,2.2,4.):rod((.5*cos(a),2.3,.5*sin(a)),(.54*cos(a),1.2+.3*a,.54*sin(a)),.09,'fff2d8',5,.13)
    for x,d,c,w in((14.4,31.5,'3a78c8','8fd0ff'),(-14.4,38.5,'c84a7a','ffb0c8'),(14.6,40.,'3a9a6a','a8f0c0')):
        with at(x,d,.9,1.3):
            for a,b,q,p,k in((-1.9,1.1,.95,.95,c),(1.1,1.9,.95,.42,w),(1.9,2.7,.42,.42,w)):rod((a,0,0),(b,0,0),q,shade(k,.05),10,p)
            rod((2.7,0,0),(3.1,0,0),.34,'c8935a',8);lump(v(-.4,.75,0),(.8,.22,.45),w,10)
    # At the far end: the hands of the one who owns the shelf. atlas.gd moves them.
    for x,d in((-6.2,37.6),(6.4,38.2)):isle(x,d,1.1,.3);T.paperpalm(x,d,.28,.7)
def fold(pts,w=.5,h=.16,c=('fdf0cc','c9a768')):
    """A crease in the sheet: it stands up a little, one side in the light."""
    for (x0,d0),(x1,d1) in zip(pts,pts[1:]):a,b=v(x0,-.02,-d0),v(x1,-.02,-d1);n=np.cross(b-a,Y);n=n/np.linalg.norm(n)*w;face(shade(c[0],.03),a-n,b-n,b+Y*h,a+Y*h);face(shade(c[1],.03),a+Y*h,b+Y*h,b+n,a+n)
def char(pts,w=1.5):
    """A burnt edge, given from right to left. Beyond it there is no chart."""
    P=[np.array([x,d]) for x,d in pts];T_=[(b-a)/np.linalg.norm(b-a) for a,b in zip(P,P[1:])];m=len(T_)
    # One direction outward at every corner, so the strips of the dark close on each other.
    N_=[(lambda t:np.array([t[1],-t[0]])/np.linalg.norm(t))(T_[max(0,k-1)]+T_[min(m-1,k)]) for k in range(m+1)];O=[.25*sin(k*2.3)+.14*sin(k*5.1) for k in range(m+1)]
    q=lambda k,o,h:v(P[k][0]+N_[k][0]*(o+O[k]),h,-(P[k][1]+N_[k][1]*(o+O[k])))
    for k in range(m):
        for lo,hi,c,h0,h1 in((0,.55,'8a5a30',.02,.05),(.55,1.05,'4a2c1c',.05,.12),(1.3,40.,'1c1210',.10,1.2)):face(shade(c,.10),q(k,lo*w,h0),q(k+1,lo*w,h0),q(k+1,hi*w,h1),q(k,hi*w,h1))
        g=len(geo.colors);face('ff8a30',q(k,1.03*w,.13),q(k+1,1.03*w,.13),q(k+1,1.32*w,.15),q(k,1.32*w,.15));own_light(g)
def sea11():
    """The chart inside the chart: a sheet with everything a mapmaker likes to put on one, and a corner that met a candle."""
    import papercraft as P
    P.rng=np.random.default_rng(1110)
    # Creases: two across, one along
    fold([(-24,12.2),(-13,12.6)]);fold([(10.6,12.4),(24,12.)]);fold([(-24,25.4),(-9.4,25.6)]);fold([(11.6,25.4),(24,25.6)]);fold([(-12.4,2.),(-12.6,12.)],.4);fold([(12.8,14.),(12.6,24.)],.4)
    # Sea roses lie flat on the paper; ships sail over them
    P.rose(-.9,10.6,-.02,1.7,.2);P.rose(11.4,30.6,-.02,2.2,.1)
    isle(8.,6.,2.2,.42,seed=3);P.peak(8.6,6.7,.40,1.0,2.5);P.peak(7.3,7.0,.40,.74,2.2);P.treelet(7.1,5.2,.38,.9);P.treelet(8.3,5.,.38,.8);P.treelet(9.3,5.5,.38,.9)
    isle(-9.,5.,1.8,.4,seed=5);P.inkpot(-9.1,5.2,.36,.95)
    isle(8.6,12.6,1.9,.42,seed=8);P.card(8.3,12.9,.38,1.5,1.0,.9,.1);P.spirelet(9.5,13.2,.38,.8);P.card(9.2,11.9,.36,.9,.8,.8,-.2,P.CREAM,P.BLUE)
    isle(-9.,15.8,2.,.42,seed=2);P.globe(-9.1,16.,.38,1.15)
    isle(.4,18.6,1.5,.36,seed=7);P.treelet(.1,18.8,.32,1.);P.treelet(1.,18.4,.32,.8);P.treelet(-.5,18.2,.32,.8)
    P.divider(-9.3,22.4,-.1,.95,.25,2.1,4.6);rock(-11.2,22.9,.5);rock(-7.4,21.9,.5)
    isle(9.2,24.6,1.6,.38,seed=4);P.scroll(9.3,24.8,.34,.95,.4);P.scroll(8.7,24.2,.34,.7,-.5,P.BLUE)
    isle(.2,30.,1.7,.38,seed=6);P.peak(-.2,30.4,.34,.9,2.4);P.peak(.9,30.1,.34,.66,2.)
    isle(-10.,35.2,1.6,.38,seed=1);P.stamp(-10.,35.3,.34,1.05,.3)
    isle(8.4,36.4,1.5,.36,seed=9);P.needle(8.4,36.5,.32,1.05,.4)
    for x,d in((-5.4,2.6),(4.6,9.6),(-4.8,19.8),(4.,28.6),(4.6,33.4)):rock(x,d,.36,'7f93c0')
    # Soundings and little waves in ink, where there is room
    for i in range(46):
        x,d=rng.uniform(-13,13),rng.uniform(1.,42.)
        if room(x,d)<1.5:continue
        k=len(geo.colors);q=[v(x-.5+.25*j,.03,-d-.11*(j%2)) for j in range(5)]
        for a,b in zip(q,q[1:]):P.stroke(a,b,.07,'5a70a8',Y)
    # On the table round the sheet: a ruler, a candle end, a real coin or two
    with at(-16.4,30.,.1,1.35):geo.box(v(0,.10,0),(13.,.22,1.5),shade('d9a860',.03));[geo.box(v(-6.2+.5*i,.22,.45 if i%2 else .34),(.06,.02,.5 if i%2 else .74),'4a3218') for i in range(25)]
    with at(15.2,6.4,.05,0,1.2):
        rod((0,0,0),(0,.16,0),1.25,'c98d3c',14,1.4);rod((0,.16,0),(0,1.5,0),.62,'fff2d8',9,.54);rod((0,1.5,0),(0,1.72,0),.05,'3a2a24',4);rod((0,1.62,0),(0,2.8,0),.25,'ffb23c',7,.01,wind=GLOW);rod((0,1.62,0),(0,2.35,0),.16,'fff6cc',6,.01,wind=GLOW)
    # The burnt corner, far right, and the sheet ends behind the last stop
    char([(24,33.4),(18,35.2),(14.6,38.6),(12.4,42.2),(7.,43.9),(1.,44.6),(-6.,44.2),(-12.,44.9),(-24,44.4)])
SEAS=[sea0,sea1,sea2,sea3,sea4,sea5,sea6,sea7,sea8,sea9,sea10,sea11]
#            sun colour          sky fill            bounce from the water
LIGHT=[((1.02,.90,.66),(.50,.60,.74),(.10,.20,.20)),((.98,.90,.62),(.42,.56,.58),(.06,.18,.12)),((.46,.52,.70),(.40,.46,.66),(.05,.08,.14)),((.84,.80,.74),(.60,.72,.90),(.10,.18,.24)),
       ((.86,.50,.36),(.44,.34,.42),(.40,.12,.04)),((.50,.62,.54),(.42,.52,.50),(.06,.14,.10)),((1.04,.94,.70),(.46,.60,.78),(.06,.24,.30)),((.60,.50,.92),(.44,.38,.76),(.16,.08,.34)),((.58,.72,.86),(.36,.48,.66),(.08,.44,.42)),((1.02,.84,.72),(.56,.54,.80),(.22,.14,.26)),((1.06,.88,.62),(.46,.50,.58),(.10,.26,.24)),((.98,.84,.62),(.52,.53,.58),(.20,.16,.08))]
def unit(x):return x/np.maximum(np.linalg.norm(x,axis=-1,keepdims=True),1e-8)
def hemi(n,off=0.):
    t=(np.arange(n)+.5)/n;a=np.arange(n)*2.4+off
    return np.stack([np.cos(a)*np.sqrt(1-t*t),t,np.sin(a)*np.sqrt(1-t*t)],1).astype('f')
def slice_long(tri,col,most=.8):
    """Light is stored at corners, so long thin faces need more of them."""
    for _ in range(5):
        e=np.linalg.norm(np.roll(tri,-1,1)-tri,axis=-1);k=e.argmax(1);ln=e.max(1);ar=np.linalg.norm(np.cross(tri[:,1]-tri[:,0],tri[:,2]-tri[:,0]),axis=-1)
        cut=(ln>most)&(ar/ln<.5)&(col[:,0,3]<FLOW)
        if not cut.any():break
        t,j=tri[cut],k[cut];n=np.arange(len(t));a,b,c=t[n,j],t[n,(j+1)%3],t[n,(j+2)%3];m=(a+b)*.5
        tri=np.concatenate([tri[~cut],np.stack([a,m,c],1),np.stack([m,b,c],1)]);col=np.concatenate([col[~cut],*halves(col[cut],k[cut])])
    return tri.astype('f'),col
DEPTH=1.35   # how dark corners get
FINE=0.      # largest step of light inside one face before it is cut; 0 leaves the faces as they are
def corners(sc,tri,n,code,i):
    """Sun, sky and bounce at every corner."""
    mid=tri.mean(1,keepdims=True);p=(tri*.86+mid*.14).reshape(-1,3).astype('f');nn=np.repeat(n,3,0).astype('f');o=p+nn*.02
    occ=np.zeros(len(p));w=np.zeros(len(p))
    for dr in hemi(28):
        dist=sc.run(o,np.tile(dr,(len(p),1)),output=1)['tfar'];k=np.clip(nn@dr+.35,.04,1);occ+=np.exp(-dist/1.5)*k;w+=k
    ao=1-occ/w;sun=np.zeros(len(p))
    if FINE:ao=.22+.78*ao
    for j in range(6):
        dr=unit(SUN+.05*np.array([cos(j*2.4),0,sin(j*2.4)]));sun+=(sc.run(o,np.tile(dr.astype('f'),(len(p),1)))<0)/6.
    lam=np.clip(nn@SUN,0,1);soft=np.repeat((code>1)&(code<=80),3);lam=np.where(soft,.35+.65*lam,lam)
    a,b,c=(np.array(q) for q in LIGHT[i]);near=np.exp(-np.maximum(p[:,1],0)/.9)*(1-np.maximum(nn[:,1],0))
    return a*(lam*sun)[:,None]+b*(ao**DEPTH*(.72+.28*nn[:,1]))[:,None]+c*near[:,None]*ao[:,None]
def welded(tri,col):
    """Faces that sway share their sway at every common corner, so a leaf bends and does not come apart."""
    m=(col[:,0,3]>0)&(col[:,0,3]<=80)
    if not m.any():return col
    col=col.copy();q=np.round(tri[m].reshape(-1,3)*200).astype(int);a=col[m][...,3].reshape(-1).astype(float);_,k=np.unique(q,axis=0,return_inverse=True);k=k.ravel();mean=np.bincount(k,a)/np.bincount(k);c=col[m];c[...,3]=np.maximum(1,np.round(mean[k])).reshape(-1,3).astype('u1');col[m]=c;return col
def halves(c,j):
    """Colours of the two halves of faces cut across side j."""
    n=np.arange(len(c));a,b,d=c[n,j],c[n,(j+1)%3],c[n,(j+2)%3];m=((a.astype(int)+b)//2).astype(c.dtype);return np.stack([a,m,d],1),np.stack([m,b,d],1)
def light(tri,col,i,trim=True,own=None):
    """own: only the first faces are kept and lit, the rest throw shade on them."""
    if FINE:col=welded(tri,col)
    tri,col=slice_long(tri,col)
    sc=EmbreeScene();TriangleMesh(sc,tri.copy());mid=tri.mean(1,keepdims=True);n=unit(np.cross(tri[:,2]-tri[:,0],tri[:,1]-tri[:,0]))
    look=np.array([0,.788,.616],'f');n[(n@look)<0]*=-1
    if own:tri,col,mid,n=tri[:own],col[:own],mid[:own],n[:own]
    code=col[:,0,3]
    if trim:
        seen=(code>0)
        for pitch,yaw in((26,0),(38,.25),(38,-.25),(52,0),(52,.27),(52,-.27),(74,0)):
            p=np.radians(pitch);dr=np.array([sin(yaw)*cos(p),sin(p),cos(yaw)*cos(p)],'f')
            for t in(.12,.8)+((.45,-.12) if FINE else ()):
                for q in range(3):
                    # Fine light also asks along the edges, or a wall under deep eaves is taken for hidden.
                    o=((tri[:,q]*(1-t)+mid[:,0]*t) if t>0 else ((tri[:,q]+tri[:,(q+1)%3])*.5*.9+mid[:,0]*.1))+dr*.004;todo=~seen
                    if todo.any():
                        k=np.where(todo)[0];seen[k[sc.run(o[k].astype('f'),np.tile(dr,(len(k),1)))<0]]=True
        seen&=tri[:,:,1].max(1)>-.05 if i!=7 else True
        tri,col,mid,n,code=tri[seen],col[seen],mid[seen],n[seen],code[seen]
    lum=corners(sc,tri,n,code,i)
    if FINE:
        # A dark corner must not smear over the whole face: cut where light changes fast, and light the new corners.
        for _ in range(3):
            mid=tri.mean(1,keepdims=True);g=lum.mean(-1).reshape(-1,3);heart=corners(sc,np.repeat(mid,3,1)+(tri-mid)*.01,n,code,i).mean(-1).reshape(-1,3)[:,0];e=np.linalg.norm(np.roll(tri,-1,1)-tri,axis=-1);k=e.argmax(1);c_=((np.ptp(g,axis=1)>FINE)&(e.max(1)>.34)|(np.abs(heart-g.mean(1))>FINE*.8)&(e.max(1)>.30))&(code<FLOW)
            if not c_.any():break
            t,j=tri[c_],k[c_];q=np.arange(len(t));x,y,z=t[q,j],t[q,(j+1)%3],t[q,(j+2)%3];m=(x+y)*.5;new=np.concatenate([np.stack([x,m,z],1),np.stack([m,y,z],1)]).astype('f');cc=np.concatenate(halves(col[c_],j));nn=np.concatenate([n[c_]]*2);dd=np.concatenate([code[c_]]*2)
            lum=np.concatenate([lum.reshape(-1,3,3)[~c_].reshape(-1,3),corners(sc,new,nn,dd,i)]);tri=np.concatenate([tri[~c_],new]);col=np.concatenate([col[~c_],cc]);n=np.concatenate([n[~c_],nn]);code=np.concatenate([code[~c_],dd])
        # What is left is laid half flat, as cut stone looks.
        g=lum.reshape(-1,3,3);lum=(g*.62+g.mean(1,keepdims=True)*.38).reshape(-1,3)
    mid=tri.mean(1,keepdims=True);p=(tri*.86+mid*.14).reshape(-1,3).astype('f')
    out=col.reshape(-1,4).astype(float);raw=np.repeat(code>=FLOW,3);rgbv=out[:,:3]*np.where(raw[:,None],1.,lum)
    hot=code>=LAVA
    if hot.any():
        t=cKDTree(tri[hot].mean(1));dist=t.query(p)[0];tint=np.array([255,96,20]) if i==4 or (code==180).any() else None
        near=np.exp(-dist/.8)*(~raw)
        if tint is None:
            src=col[hot][:,0,:3].astype(float);tint=src[t.query(p)[1]]
        if FINE:
            # Melt lights the rock round it; a lit pane only its own frame.
            big=hot&(code<GLOW);near=(np.exp(-cKDTree(tri[big].mean(1)).query(p)[0]/.7) if big.any() else 0*near)*(~raw)*.8+near**3*.45
        rgbv+=near[:,None]*tint*(.55 if i in(4,7) else .3)
    out[:,:3]=np.clip(rgbv,0,255);return tri,out.astype('u1').reshape(-1,3,4)
def write(name,tri,col):
    n=len(tri)*3;(ART/(name+'.geo')).write_bytes(n.to_bytes(4,'little')+tri.astype('<f4').tobytes()+col.tobytes());print(name,len(tri),flush=True)
def build(i):
    """One sea: mesh, and its strip of the water map (shore distance, shadow, glow, bed)."""
    global sea,rng,FINE
    FINE=.9 if i==9 else 0.   # leaves need the gentler light
    sea=i;rng=np.random.default_rng(40+i);geo.R.seed(70+i);chunks.clear();shores.clear();SEAS[i]();take()
    tri=np.concatenate([c[0] for c in chunks]).astype('f');col=np.concatenate([c[1] for c in chunks])
    keep=(np.abs(tri[:,:,0]).min(1)<18);tri,col=tri[keep],col[keep];full=len(tri)
    W,H=int(2*HALF*PX),int(L*PX);pad=36;q=4
    im=Image.new('L',(W*q,(H+2*pad)*q));dr=ImageDraw.Draw(im)
    for s in shores:dr.polygon([((x+HALF)*PX*q,((d*PX)+pad)*q) for x,d in s],fill=255)
    mask=np.asarray(im)>127;sd=(distance_transform_edt(~mask)-distance_transform_edt(mask))/(PX*q)
    sd=sd.reshape(H+2*pad,q,W,q).mean((1,3))
    for j,(x,d) in enumerate(STOPS[i]):
        z=sd[int(d*PX)+pad,int((x+HALF)*PX)]
        if z<.95:print('  stop',i,j,'too close to land',round(z,2))
    s0=cKDTree(ROUTE-[0,i*L]);k=int(i*140);line=ROUTE[k:k+141]-[0,i*L];line=line[(line[:,1]>0)&(line[:,1]<L)]
    z=sd[(line[:,1]*PX).astype(int)+pad,((line[:,0]+HALF)*PX).astype(int)];bad=line[z<.35]
    if len(bad):print('  route runs aground near',np.round(bad[::6],1).tolist())
    gy,gx=np.mgrid[:H+2*pad,:W];pts=np.stack([(gx+.5)/PX-HALF,np.full(gx.shape,.03),-((gy+.5-pad)/PX)],-1).reshape(-1,3).astype('f')
    sc=EmbreeScene();TriangleMesh(sc,tri.copy());sun=np.zeros(len(pts))
    for j in range(8):
        dd=unit(SUN+.045*np.array([cos(j*2.4),0,sin(j*2.4)]));sun+=(sc.run(pts,np.tile(dd.astype('f'),(len(pts),1)))<0)/8.
    sun=gaussian_filter(sun.reshape(sd.shape),.7)
    hot=col[:,0,3]>=LAVA;glow=np.zeros(sd.shape)
    if hot.any():glow=np.exp(-cKDTree(tri[hot].mean(1)[:,[0,2]]).query(pts[:,[0,2]])[0]/1.7).reshape(sd.shape)
    tri,col=light(tri,col,i);print('  drawn',len(tri),'of',full);write('atlas_sea%d'%i,tri,col)
    np.save(ART.parents[1]/('tmp/map/strip%d.npy'%i),np.stack([sd,sun,glow]).astype('f'))
# ---------------------------------------------------------------- moving things
def solid(name,i=0,trim=False,lit=True):
    take();tri=np.concatenate([c[0] for c in chunks]).astype('f');col=np.concatenate([c[1] for c in chunks]);chunks.clear()
    if lit:
        # Occlusion only. These turn, so the chart shader adds the sun.
        sc=EmbreeScene();TriangleMesh(sc,tri.copy());mid=tri.mean(1,keepdims=True);n=unit(np.cross(tri[:,2]-tri[:,0],tri[:,1]-tri[:,0]))
        n[n[:,1]<-.05]*=-1;p=(tri*.86+mid*.14).reshape(-1,3).astype('f');nn=np.repeat(n,3,0).astype('f');occ=np.zeros(len(p));w=np.zeros(len(p))
        for dr in hemi(24):k=np.clip(nn@dr+.35,.04,1);occ+=np.exp(-sc.run(p+nn*.015,np.tile(dr,(len(p),1)),output=1)['tfar']/.8)*k;w+=k
        c=col.astype(float);c[...,:3]*=(1-.55*(occ/w)).reshape(-1,3,1);col=np.clip(c,0,255).astype('u1')
    write(name,tri,col)
def tube(pts,rad,c,n=9,belly=None,wind=None,spots=None):
    pts=[np.array(p,float) for p in pts];pr=None
    for i,p in enumerate(pts):
        t=pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)];t/=np.linalg.norm(t)
        e=np.cross(t,Z if abs(t[2])<.8 else X);e/=np.linalg.norm(e);f=np.cross(t,e)
        ring=[p+rad[i]*(cos(a)*e+sin(a)*f) for a in np.arange(n)*tau/n]
        if pr:
            for j in range(n):
                q=(j+.0)/n;cc=belly if belly and .55<q<.95 else c
                face(shade(cc,.05),pr[j-1],pr[j],ring[j],ring[j-1],wind=wind[i] if wind else 0)
        pr=ring
def props():
    global sea
    sea=0;chunks.clear();shores.clear()
    # Accent faces carry pure magenta: the chart paints them with the stage state.
    AC='ff00ff';tilt=np.array([0,.788,.616]);side=X;up2=np.cross(tilt,X)*-1
    def plaque(c,r,rim,n=26,teeth=0):
        def at2(rr,a,h):return v(*c)+(cos(a)*side+sin(a)*up2)*rr+tilt*h
        for i in range(n):
            a,b=i*tau/n,(i+1)*tau/n
            ra=rr=r*rim
            face(AC,at2(r,a,.10),at2(r,b,.10),at2(ra,b,.02),at2(ra,a,.02));face('5a3a1f',at2(ra,a,.02),at2(ra,b,.02),at2(ra*.96,b,-.16),at2(ra*.96,a,-.16))
            face('14303d',at2(r,a,.09),at2(r,b,.09),at2(0,0,.07));face('fff0c4',at2(r*.93,a,.105),at2(r*.93,b,.105),at2(r,b,.115),at2(r,a,.115))
        for i in range(teeth):
            a=pi*.5+(i-(teeth-1)/2)*.42;w=.13
            face(AC,at2(r*rim*.97,a-w,.03),at2(r*rim*.97,a+w,.03),at2(r*rim*1.42,a,.05));face('8a5a20',at2(r*rim*.97,a-w,-.1),at2(r*rim*.97,a+w,-.1),at2(r*rim*1.42,a,.04))
    def buoy(k=1.):
        for i in range(8):
            a=i*tau/8;lump(v(.62*cos(a),.05,.62*sin(a))*k,(.3*k,.2*k,.3*k),'e9dcc0' if i%2 else 'd2573d',10)
        rod((0,0,0),(0,.35,0),.55*k,'8a5a30',9,.42*k)
    buoy();rod((0,.3,-.12),(0,.95,-.12),.1,'6b4526',6);plaque((0,1.18,0),.86,1.17);solid('atlas_buoy')
    # An islet with its flag
    isle(0,0,1.5,.3,kind=0,seed=3,n=18);rock(1.05,.3,.4,'c99a6b',wet=False);rock(-1.1,-.2,.32,'c99a6b',wet=False);bush(-.8,.5,.25,.34);bush(.95,-.4,.2,.26)
    with at(-.95,.75,.2):
        rod((0,0,0),(0,2.5,0),.045,'6b4526',5)
        for i in range(5):face(AC,(.2*i,1.75+.03*i,0),(.2*i+.2,1.78+.03*i,0),(.2*i+.2,2.42-.03*i,0),(.2*i,2.45-.03*i,0),wind=10+13*i)
    rod((0,.2,-.12),(0,.95,-.12),.1,'6b4526',6);plaque((0,1.2,0),.86,1.17);shores.clear();solid('atlas_islet')
    # A sea fort
    for y,r,c in((-.2,1.25,'8d8577'),(.18,1.22,'b8ad97'),(.52,1.16,'c9bda4')):rod((0,y,0),(0,y+.36,0),r,shade(c,.03),14,r*.97)
    for i in range(14):
        a=i*tau/14;box((1.05*cos(a),1.0,1.05*sin(a)),(.26,.26,.26),shade('d8ccb2',.05))
    for q in(-1,1):
        rod((q*.9,.8,-.75),(q*.9,2.2,-.75),.04,'6b4526',5)
        for i in range(4):face(AC,(q*(.9+.17*i),1.65,-.75),(q*(1.07+.17*i),1.67,-.75),(q*(1.07+.17*i),2.12,-.75),(q*(.9+.17*i),2.14,-.75),wind=10+14*i)
    for q in(-.75,0,.75):rod((q,.45,1.0),(q*1.15,.47,1.42),.1,'2b2f38',7)
    plaque((0,1.5,.1),.9,1.17);solid('atlas_fort')
    # The lair: horns, chains and a bigger face
    for i in range(10):
        a=i*tau/10;lump(v(1.05*cos(a),.05,1.0*sin(a)),(.42,.34,.42),['4a3b3f','5b474a'][i%2],11)
    rod((0,0,0),(0,.5,0),.95,'3a2e33',10,.7)
    for q in(-1,1):
        geo.curve([v(q*.9,.5,-.3),v(q*1.55,.95,-.35),v(q*1.8,1.75,-.45),v(q*1.5,2.5,-.6)],.17,'f1e4c6',6);lump(v(q*1.05,.62,.55),(.26,.24,.24),'f1e4c6',14)
        for w in(-.09,.09):lump(v(q*1.05+w,.66,.76),(.06,.07,.05),'1b1416',7)
    plaque((0,1.65,0),1.18,1.15,30,5);solid('atlas_lair')
    # Kraken arm: rises, leans and curls. Alpha holds how far each part may sway.
    pts=[];rad=[]
    for t in np.linspace(0,1,22):
        if t<.62:u=t/.62;p=v(.5*sin(u*1.7),-1.+4.6*u,0.)
        else:
            u=(t-.62)/.38;a=-.2+u*5.0;r=.95*(1-.72*u);base=v(.5*sin(1.7)+.95,3.6,0);p=base+v(-cos(a)*r,sin(a)*r,.25*u)
        pts.append(p);rad.append(.52*(1-t)**.75+.045)
    tube(pts,rad,'7a2f86',9,'d98ac0',[int(4+76*t) for t in np.linspace(0,1,22)])
    for i in range(2,19):
        t=i/21;f=pts[i+1]-pts[i-1];f/=np.linalg.norm(f);s=np.cross(f,Z)
        for q in(-.45,.45):
            k=len(geo.colors);lump(pts[i]+s*rad[i]*.86+Z*q*rad[i],(rad[i]*.32,)*3,'ffd9b0',7)
            for m in range(k,len(geo.colors)):geo.colors[m]=geo.colors[m][:3]+bytes([int(4+76*t)])
    solid('atlas_arm')
    # Serpent back: an arch of scaled body with a crest. Tinted per sea.
    pts=[v(-2.3*cos(a),2.0*sin(a)-.5,0) for a in np.linspace(-.1,pi+.1,18)];rad=[.55+.18*sin(pi*i/17) for i in range(18)]
    tube(pts,rad,'e8f2f7',10,'ffffff')
    for i in range(1,17):
        o=unit(pts[i]-v(0,-.5,0));t=unit(pts[i+1]-pts[i-1]);h=.62+.4*sin(pi*i/17);b=pts[i]+o*rad[i]*.85
        face('ff00ff',b-t*.3,b+t*.3,b+o*h+t*.22+Z*.03);face('d800d8',b-t*.3+Z*.07,b+t*.3+Z*.07,b+o*h+t*.22)
    solid('atlas_coil')
    # Fin with a hint of back
    face('44576b',(-.55,-.05,0),(.5,-.05,0),(-.42,.85,0));face('5b7189',(-.55,-.05,.09),(.5,-.05,.02),(-.42,.85,0));face('33465a',(-.55,-.05,-.09),(.5,-.05,-.02),(-.42,.85,0));lump(v(0,-.18,0),(1.1,.24,.3),'4b6076',14);solid('atlas_fin')
    # Gull: two wing beats, alpha marks the tips
    for q in(-1,1):
        face('ffffff',(.16,0,0),(-.16,0,0),(-.12,.10,q*.5),(.12,.10,q*.5),wind=30);face('e6eef2',(.12,.10,q*.5),(-.12,.10,q*.5),(-.22,.04,q*1.05),wind=80)
    lump(v(0,0,0),(.34,.1,.1),'ffffff',10);face('f0a23c',(.32,.03,0),(.32,-.03,.03),(.5,-.01,0));solid('atlas_gull',lit=False)
    # Whale
    lump(v(0,.0,0),(1.7,.72,.8),'3f6a8c',34);lump(v(.5,-.25,0),(1.2,.5,.72),'cfe0ea',22);geo.curve([v(-1.3,.05,0),v(-2.1,.2,0),v(-2.7,.55,0)],.24,'3f6a8c',7)
    for q in(-1,1):face('355a78',(-2.6,.5,0),(-3.1,.72,q*.95),(-3.35,.8,q*.4),(-2.95,.62,0));face('355a78',(.5,-.1,q*.6),(.0,-.25,q*1.5),(-.4,-.2,q*.7));lump(v(1.15,.12,q*.62),(.09,.09,.06),'101820',7)
    solid('atlas_whale')
def cloud(seed,n=224):
    """One soft cumulus, marched and lit from the upper left."""
    g=np.random.default_rng(seed);x=np.linspace(-1.25,1.25,n);X3,Y3=np.meshgrid(x,-x);zs=np.linspace(1.,-1.,46);blobs=[]
    for i in range(17):
        a=i*2.4;r=np.sqrt(i/17.)*.62;blobs.append((cos(a)*r*1.15+g.normal()*.05,sin(a)*r*.72-.08,g.uniform(-.3,.3),g.uniform(.26,.44)*(1.12-r*.55)))
    noise=sum(zoom(g.normal(size=(int(5*2**o)+1,)*2+(6,)),(n/(int(5*2**o)+1),n/(int(5*2**o)+1),46/6),order=1)[:n,:n,:46]*.5**o for o in range(4))
    dens=np.zeros((n,n,46),'f')
    for k,z in enumerate(zs):
        f=np.zeros((n,n))
        for bx,by,bz,r in blobs:f=np.maximum(f,1-np.sqrt((X3-bx)**2+(Y3-by)**2+(z-bz)**2)/r)
        dens[:,:,k]=np.clip((f+noise[:,:,k]*.085-.02)*5.,0,1)
    shadow=np.zeros_like(dens);acc=dens.copy()
    for s in range(1,15):shadow+=np.roll(acc,(s*4,s*2,-s//2),(0,1,2))*.5   # light from up and left
    T=np.ones((n,n));C=np.zeros((n,n));A=.0
    for k in range(46):
        a=1-np.exp(-dens[:,:,k]*.55);li=np.exp(-shadow[:,:,k]*.36);C+=T*a*li;T*=1-a
    al=1-T;L2=C/np.maximum(al,.02);edge=np.clip(1.2-np.sqrt((X3/1.12)**2+(Y3/1.05)**2),0,.2)/.2
    return gaussian_filter(np.clip(L2,0,1),.8),gaussian_filter(np.clip(al*edge,0,1),.8)
def noise_tile(n=512):
    g=np.random.default_rng(3);yy,xx=np.mgrid[:n,:n]/n
    def cells(k,seed):
        q=np.random.default_rng(seed);p=(np.stack(np.meshgrid(np.arange(k),np.arange(k)),-1)+q.uniform(.1,.9,(k,k,2))).reshape(-1,2)/k
        p=np.concatenate([p+[a,b] for a in(-1,0,1) for b in(-1,0,1)]);d,_=cKDTree(p).query(np.stack([xx,yy],-1).reshape(-1,2),2);return (d*k).reshape(n,n,2)
    def fbm(b,seed,o=4):
        q=np.random.default_rng(seed);s=np.zeros((n,n))
        for i in range(o):
            m=b*2**i;t=q.uniform(-1,1,(m,m));u=np.arange(n)*m/n;s+=map_coordinates(t,np.meshgrid(u,u,indexing='ij'),order=3,mode='grid-wrap')*.55**i
        return (s-s.min())/np.ptp(s)
    a=cells(7,1);ca=np.clip(1-(a[...,1]-a[...,0])*2.6,0,1)**2
    b=cells(15,2);fo=np.clip(1-b[...,0]*1.25,0,1)
    f1,f2=fbm(3,4),fbm(7,5,5)
    Image.fromarray((np.stack([ca,f1,fo,f2],-1)*255).clip(1,255).astype('u1')).save(ART/'atlas_noise.png')
#        deep      shallow   foam      haze      sun       shade     glow
TONE=[('0f86c4','4fe6d2','ffffff','c8f0f6','fff0c8','7f9cc0','ffe9a0'),('0c7484','58d4a4','f4fff0','b4dfc4','fff2c0','6f9a98','ffe9a0'),
      ('1a2c55','3c7ea6','cfe4ff','46527e','8fa0cc','4d5a8c','9fd0ff'),('2a86bd','9ff0f8','ffffff','e4f6fc','fff6e6','93b8e0','a8f4ff'),
      ('35141f','8f2f22','ffab66','8a3a28','ffb27c','744a58','ff6a1c'),('1b3b3f','4d8a74','cfeedd','7f9d90','b9d8bc','5d7a78','7dffb0'),
      ('0a56a6','2fdcea','f2ffff','ffe6b0','fff0c4','6f98cc','6ff4ff'),('170b3a','6233b4','d9b8ff','3a1c68','b9a2f4','5b46a2','c070ff'),('06182e','16b8b4','b8fff0','12304e','8fc4d8','3c5a86','237f78'),('173a8e','c9a6dc','fff4ea','c79ac0','ffe0c0','7f86d0','ffcf8a'),('0e6f7c','58d8c0','f4fff6','6a4a34','ffe6b0','7a6a58','ffc46a'),('cfae74','f2e0b2','4a5f9c','ecd6a4','fff0c8','9c8258','ffb060')]
def tones():
    n=len(TONE);W=512;u=(np.arange(W)+.5)/W*n-.5
    base=np.floor(u);t=u-base;t=np.clip((t-.30)/.40,0,1);t=t*t*(3-2*t);lo=np.clip(base,0,n-1).astype(int);hi=np.clip(base+1,0,n-1).astype(int)
    rows=[]
    for k in range(7):
        c=np.array([rgb(s[k]) for s in TONE]);rows+=[c[lo]*(1-t[:,None])+c[hi]*t[:,None]]*4
    rows+=[rows[-1]]*4;Image.fromarray(np.array(rows).round().astype('u1')).save(ART/'atlas_tone.png')
def maps(keep=0):
    tones()
    if not keep:clouds()
    weld(keep)
def clouds():
    noise_tile();sheet=np.zeros((448,448,4),'u1')
    for k in range(4):
        l,a=cloud(11+k);y,x=k//2*224,k%2*224;sheet[y:y+224,x:x+224]=(np.stack([l,l,l,a],-1)*255).astype('u1')
    sheet[...,3]=np.maximum(sheet[...,3],1);Image.fromarray(sheet).save(ART/'atlas_puff.png')
def weld(keep=0):
    """Weld the strips of the water map, letting shores reach across the borders."""
    W,H=int(2*HALF*PX),int(L*PX);pad=36;tot=H*len(STOPS)+2*pad;sd=np.full((tot,W),9.);sun=np.ones((tot,W));glow=np.zeros((tot,W))
    for i in range(len(STOPS)):
        if i<keep and not (ART.parents[1]/('tmp/map/strip%d.npy'%i)).exists():continue
        s=np.load(ART.parents[1]/('tmp/map/strip%d.npy'%i));q=slice(i*H,i*H+H+2*pad);sd[q]=np.minimum(sd[q],s[0]);sun[q]*=s[1];glow[q]=np.maximum(glow[q],s[2])
    yy,xx=np.mgrid[:tot,:W];wx=(xx+.5)/PX-HALF;wd=(yy+.5-pad)/PX
    for i in range(len(STOPS)):
        for j,(x,d) in enumerate(STOPS[i]):
            r=1.15 if j==9 or i*10+j in(84,94,104,114) else .72;sd=np.minimum(sd,np.hypot(wx-x,wd-d-i*L)-r)
            sun=sun*(1-.8*np.clip(1.5-np.hypot((wx-x-.75)/(r*1.25),(wd-d-i*L-.35)/(r*.8)),0,1))
    g=np.random.default_rng(9);bed=sum(zoom(g.normal(size=(int(tot/s)+2,int(W/s)+2)),s,order=3)[:tot,:W]*w for s,w in((26,1.),(11,.7),(5,.4)));bed=np.clip(.5+bed*.28,0,1)
    out=np.stack([np.clip((sd+1.5)/9.5,0,1),sun,glow,np.maximum(bed,.02)],-1)[pad:-pad]
    # Past the last border the chart repeats its last row, so that row is open water.
    end=np.clip((np.arange(len(out))-len(out)+30)/24.,0,1)[:,None,None];out=out*(1-end)+np.array([1.,1.,0.,.3])*end;out=(out*255).round().astype('u1')
    if keep:
        # The first seas keep their water to the pixel. The join fades over four units.
        old=np.asarray(Image.open(ART/'atlas_map.png').convert('RGBA')).astype(float);n=keep*H;f=np.clip((np.arange(len(out))-n+24)/24.,0,1)[:,None,None];big=out.astype(float);big[:n]=old[:n]*(1-f[:n])+big[:n]*f[:n];out=big.round().astype('u1')
    Image.fromarray(out).save(ART/'atlas_map.png');data()
def data():
    t=['extends RefCounted','# Written by tools/atlas_world.py','const L=46.','const HALF=24.','const WHIRL=Vector3(%s,%s,%s)'%WHIRL,'const CHASM=Vector4(%s,%s,%s,%s)'%CHASM,'# The lane after this many stops swings round the hole in the sea.','const ROUND=%d'%ROUND,'const BYPASS=[%s]'%','.join('Vector2(%.2f,%.2f)'%q for q in BYPASS),'const STOPS=[']
    t+=['    ['+','.join('Vector2(%.2f,%.2f)'%(x,d+i*L) for x,d in s)+'],' for i,s in enumerate(STOPS)]+[']','']
    (ART.parent/'fury/atlas_data.gd').write_text('\n'.join(t))
if __name__=='__main__':
    todo=sys.argv[1:] or [str(i) for i in range(len(STOPS))]+['props','maps']
    for k in todo:props() if k=='props' else maps() if k=='maps' else maps(len(STOPS)-1) if k=='extend' else pane() if k=='pane' else build(int(k))
