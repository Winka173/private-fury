"""Twenty-five ships, five hulls each. Every ship owns one hull shape, one sail shape and one
colour block, present from tier 1. Detail comes second. fleet_view.py measures the result."""
import sys
from math import sin,cos,pi,tau,sqrt
import numpy as np
import tier_hulls as T
import fitout as F
import geometry as geo
from tier_hulls import v,box,rod,post,face,cable,banner,curve,save,rgb,X,Y,Z,jit,IRON,ROPE,INK,mast,shroud,cask,crate,coil,grate,lantern,dinghy,wheel,steps,gaff,tri,square,raised
GOLD='e0a540'
_rod=rod
def rod(a,b,*k,**w):
    if np.linalg.norm(np.asarray(a,float)-np.asarray(b,float))>1e-4:_rod(a,b,*k,**w)
#        name      plank    dark     deck     accent   band     canvas   trim      beam aft fore tr  bow  sheer
SHIPS=[('wood',  '9c6233','5d3519','c08a52','2f7f86','d9c79a','f7e3b2','c99746', 1.00,1.0,1.0,.52,.38,.22),
 ('eagle',       '2f78b4','1b4570','d8b27c','ffffff','ffffff','fff3d2','f2b632',  .80,1.25,1.4,.42,.24,.42),
 ('rhino',       '6b4a3a','3b2822','a57a50','8f8a86','b9b2a8','a8542c','c9b08a', 1.18,.75,.7,.86,.80,.05),
 ('hive',        '5a3716','2a1a0c','e8b44a','ffcf3a','ffcf3a','ffc928','ffcf3a', 1.22,.85,.75,.80,.72,.20),
 ('twins',       'f2cf94','0c4650','d8b47c','f4fffb','dffff8','fff0c8','ffe2a0', 1.30,1.1,1.15,.30,.12,.25),
 ('fort',        '5f3d26','33211a','a97a4c','23426f','f0e2ba','3a6cb4','d6a24a', 1.12,1.0,1.0,.66,.44,.24),
 ('fish',        '35b6d6','14637f','e2c48c','ff8f5a','eafcff','29c7ea','ff8f5a',  .72,.9,1.35,.25,.16,.35),
 ('iron',        '66717e','2c3139','8b949d','8d2f24','9aa3ad','e6dcc4','c98a3e', 1.10,1.0,.9,.80,.62,.02),
 ('corsair',     '7a1f1c','2c0f10','8a5a38','151318','c23a2a','1b191f','c23a2a', 1.00,1.05,1.05,.60,.34,.36),
 ('thunder',     '2f33a8','1c1d55','b99a78','ffd94a','ffd94a','6d5cf0','ffd94a',  .86,.95,1.1,.45,.28,.40),
 ('fire',        'a8321a','4d120b','b9743f','ffb02e','ffb02e','ff6a1c','ffb02e',  .96,1.15,1.0,.55,.40,.45),
 ('ghost',       '3b4f4c','1b2827','62726a','7dffc4','7dffc4','a9f5d2','7dffc4',  .94,1.1,.95,.50,.34,.50),
 ('demon',       '3a1a4e','1c0a2a','7d5470','ff4fae','ff4fae','c04be8','ffd0f0',  .92,.8,.9,.62,.60,.25),
 ('tide',        '2c5fb8','183468','d9c08c','ffffff','ffffff','5aa0ff','ffe08a', 1.04,1.15,1.1,.50,.36,.30),
 ('turtle',      '8a6a3a','4a3519','b79a62','c8d86a','c8d86a','ecdfae','d9a83e', 1.32,.7,.65,.66,.56,.16),
 ('admiral',     '1d3f7a','12264a','c69a62','ffffff','ffffff','fff6df','f0bd4a', 1.06,1.35,1.2,.74,.36,.34),
 ('emperor',     'b3231b','5c0f0c','c98a4a','ffcf4a','ffcf4a','d9281e','ffcf4a', 1.10,1.15,.95,.78,.52,.55),
 ('saw',         '2f8fa8','144a5c','d9bd8c','f0553c','ffffff','fff0cf','bfe3ea',  .58,1.2,1.5,.30,.12,.16),
 ('decoy',       'd0a04e','7a5222','dcb674','a3402c','e8c878','e2b04a','f0d27c', 1.20,.7,.55,.60,.30,.42),
 ('storm',       '39424f','1c222b','a9a39a','4fe3f2','35c8e6','f2fbff','4fe3f2',  .98,.9,.95,.40,.40,.55),
 # The three below are sold for diamonds only. See fury/loadout.gd, PREMIUM.
 ('tiger',       'f3f0e8','1b1a20','cfc6b4','3b3944','ffffff','fbf8ef','2a2830', 1.06,1.0,.95,.62,.62,.28),
 ('qilin',       '17a673','0b4f3c','e3bf74','ffcf4a','ffe08a','fff4dc','f6be3c', 1.04,1.05,1.0,.54,.40,.52),
 ('phoenix',     'f0b030','7d1018','d9a466','d31a24','ffe08a','d81c28','c4141f',  .90,1.1,1.2,.34,.22,.50),
 # The two below are bought with gold. Their shapes are in ships25.py.
 ('clock',       'c47a3e','3a2420','6f4a34','2f8f80','f2c25a','fff1cf','f2c25a', 1.08,.95,.95,.70,.44,.30),
 ('market',      '8f5c36','43291a','d9b27c','18a39b','ffd166','fff1cf','ffd166', 1.24,.95,.85,.66,.48,.46)]
def outline(s,t):
    """Hull plan with per-ship ends. Mid stations are fixed for the gun deck."""
    b,la,lf,tr,bw,sh=s[8:]
    grow=[.55,.7,.85,.95,1.][t-1];rise=sh*(.45+.55*grow)
    A=[(-3.02,tr),(-2.75,tr+(1-tr)*.45),(-2.4,tr+(1-tr)*.78),(-2.08,.985)]
    F=[(2.05,.62+.36*bw),(2.46,.36+.60*bw),(2.8,.17+.72*bw),(3.05,.05+.70*bw),(3.2,.02+.50*bw)]
    ends=1.
    pts=[(-1.77+(x+1.77)*la*ends,z*.99*b,.82+rise*.75*((-x-1.77)/1.25)**1.5) for x,z in A]
    pts+=[(x,z*b,.81) for x,z,_ in T.MID]
    pts+=[(1.54+(x-1.54)*lf*ends,z*b,.81+rise*((x-1.54)/1.66)**1.6) for x,z in F]
    return pts
def plates(s,t,pts):pass
def hull(s,t,pts):
    P=s[1:8];old=T.plan;T.plan=lambda *_:pts
    try:T.hull(t,s[0],P)
    finally:T.plan=old
    e=pts[-1]
    if e[1]>.12: # blunt bow
        low=(.87,.50) if s[0] in('tiger','qilin','phoenix','clock','market') else (1.,.75)
        q=[v(e[0]*low[0],-.05,-e[1]*low[1]),v(e[0]*low[0],-.05,e[1]*low[1]),v(e[0]+.02,e[2],e[1]),v(e[0]+.02,e[2],-e[1])];face(P[0],*q);face(P[0],*q[::-1])
def cloth(f,col,nu=10,nv=8,edge=None):
    g=[[f(i/nu,j/nv) for i in range(nu+1)] for j in range(nv+1)]
    for j in range(nv):
        for i in range(nu):
            c=col(i/nu,j/nv) if callable(col) else col
            if c is None:continue
            face(rgb(c)*(1-.05*(i%2)),g[j][i],g[j+1][i],g[j+1][i+1],g[j][i+1],wind=19)
    if edge:
        for q in(g[0],g[-1],[r[0] for r in g],[r[-1] for r in g]):curve(q,.026,edge,4)
    return g
def lateen(x,h,L,P,sw=.5):
    a,b,c=v(x+L*.62,1.45,-.10),v(x-L*.52,h+.75,.42*L*sw),v(x-L*.72,1.42,L*.75*sw)
    rod(a,b,.05,P[1],7,.03)
    cloth(lambda u,w:(a*(1-u)+b*u)*(1-w)+(a*(1-u)+c*u)*w+v(0,0,.34)*sin(pi*u)*sin(pi*w*.9),lambda u,w:GOLD if w>.86 else (P[0] if .42<w<.72 else P[5]),9,7)
    tip=a*.25+b*.75
def fan(x,h,w,P,n=7,lo=1.35,a0=-.15,alt=None):
    """Scallop shell across the beam, ribs radiating from the foot."""
    R=h-lo
    def f(u,q):
        a=pi*(a0+(1-2*a0)*u);r=R*(.12+.88*q)*(1-.07*abs(sin(n*pi*u))*q);z=-r*cos(a)*w/R;return v(x+.2+.45*sin(pi*q*.8)*sin(pi*u)+.42*z,lo+r*sin(a)+.12,z)
    cloth(f,lambda u,q:(P[4] if int(u*n*2)%2 else P[5]) if q<.88 else GOLD,n*2,6)
def crescent(x,h,w,P):
    """A horned moon, braced round so that it shows from the beam as well."""
    def f(u,q):
        a=pi*(1.06+.88*u);r=1-(.56*q)*sin(pi*u)**.8;z=w*cos(a)*(1-.10*q);return v(x+.16+.34*sin(pi*u)*(1-.3*q)+.55*z,h-.05+w*1.12*sin(a)*r,z)
    cloth(f,lambda u,q:P[3] if q<.16 else ('7a2fb8' if q>.84 else P[5]),14,6,P[3])
def bolt(x,h,w,P,n):
    H=(h-1.35)/n
    for k in range(n):
        y=h-H*k;o=.38*(1 if k%2 else -1);W=w*(.62+.2*k)
        def f(u,q):return v(x+.12+.32*sin(pi*q),y-H*q*.96+(u*2-1)*.34*(1 if k%2 else -1),(u*2-1)*W+o*(1-2*q))
        cloth(f,lambda u,q:P[4] if .40<u+.22*(q-.5)*(1 if k%2 else -1)<.62 else P[5],10,5);rod(f(0,0),f(1,0),.045,P[4],6)
def finsail(x,h,L,P,n=4,sw=.35):
    """Bat-wing sail: battens fan out from the mast foot, leech cut between them."""
    lo=v(x,1.35,0)
    def f(u,q):
        a=pi*(.50+.40*u);r=(h-1.2)*(1-.24*u)*(1-.20*abs(sin(n*pi*u)));r*=q*L/2.2 if u>.02 else q
        return lo+v(cos(a)*r,sin(a)*r,sin(-(cos(a)))*r*sw+.18*sin(pi*q))
    cloth(f,lambda u,q:P[3] if q>.82 else P[5],n*3,6)
    for k in range(n+1):curve([f(k/n,q) for q in(0.05,.35,.7,1.)],.035,P[1],5)
def junk(x,h,w,P,n=5):
    def f(u,q):
        s=u*2-1;W=w*(.80+.25*sin(pi*min(1,q*1.05)));return v(x+.1+.55*s*W*.7+.10*sin(n*pi*q),h-(h-1.35)*q+.42*s*(1-q)+.06*abs(s),s*W)
    cloth(f,lambda u,q:P[4] if q>.93 or q<.05 else P[5],8,n*2)
    for k in range(n+1):curve([f(u,k/n) for u in np.linspace(-.03,1.03,6)],.035,P[1],5)
def spiral(x,h,w,P,turns):
    """A waterspout of canvas: one band wound up the mast, wider with every turn."""
    N=int(12*turns);lo=1.45;pitch=(h-lo)/(turns+.72);T=lambda k:(k/N)**.85
    def p(k,q):a=tau*k/12;r=w*(.26+.74*T(k))*(.70+.30*q**.7);return v(x+cos(a)*r,lo+pitch*(k/12+.74*q),sin(a)*r)
    for k in range(N):
        for j,c in enumerate(['2390b0',P[5],P[3],P[5]]):face(rgb(c)*(1-.05*(k%2)),p(k,j/4),p(k+1,j/4),p(k+1,(j+1)/4),p(k,(j+1)/4),wind=19)
    for k in range(0,N+1,4):e=p(k,.94);rod((x,e[1]-.10,0),e,.035,P[1],5,.022)
    curve([p(k,1.) for k in range(N+1)],.03,P[4],4)
def wingsail(x,h,w,P,teeth=4):
    """Two spread wings on one mast, trailing edge cut like lightning."""
    lo=1.5
    for s in(-1,1):
        top=lambda u:v(x+.30-.45*w*u**1.3,h-.35+.60*sin(pi*.5*u),s*w*u)
        def f(u,q):
            k=min(u*teeth,teeth-1e-6);b=top(u)*1.;b[1]=lo+.35+(h-.5-lo)*u**1.4*.72+.34*(k-int(k));b[0]-=1.0+.25*u-.30*(k-int(k))
            return top(u)*(1-q)+b*q+X*.30*sin(pi*q)*(1-u*.6)+Y*.0
        zig=lambda u:.30+.40*((u*2)%1)
        cloth(f,lambda u,q:P[4] if q<.13 or abs(q-zig(u))<.09 else (P[0] if q>.80 else P[5]),teeth*3,8)
        curve([top(u) for u in np.linspace(0,1,7)],.055,P[1]);rod(top(1.),top(1.)+v(-.28,.20,s*.20),.05,P[4],5,.01)
def kite(x,h,w,P):
    def f(u,q):
        s=u*2-1;W=w*(1-abs(q-.40)/.62 if q>.40 else q/.40*.98+.02);return v(x+.15+.55*sin(pi*q)*(1-.5*s*s)+.5*s*W,h-(h-1.2)*q,s*W)
    cloth(f,lambda u,q:P[3] if abs(u-.5)<.12 or q>.88 else P[5],10,9);curve([f(0,q) for q in np.linspace(0,1,10)],.03,P[4]);curve([f(1,q) for q in np.linspace(0,1,10)],.03,P[4])
def claw(x,h,L,P,z=0):
    a=v(x+.95,1.25,z)
    up=lambda u:a+v(-L*.55*u,(h-1.1)*u**.8,.05);dn=lambda u:a+v(-L*1.35*u,(h-1.2)*.55*u**1.7,L*.32*u)
    def f(u,q):
        e=.80+.20*(2*q-1)**2;return up(u*e)*(1-q)+dn(u*e)*q+v(0,0,.25)*sin(pi*q)*u
    cloth(f,lambda u,q:'b93a22' if u>.84 else ('ee6a3a' if int(u*6)%2 else P[5]),12,6);curve([up(u) for u in np.linspace(0,1,7)],.055,P[1]);curve([dn(u) for u in np.linspace(0,1,7)],.055,P[1])
def blade(x,h,L,P):
    a,b,c=v(x+.55,1.2,0),v(x-.35,h+.9,.1),v(x-L,1.5,L*.35)
    cloth(lambda u,q:(b*(1-q)+a*q)*(1-u)+(b*(1-q)+c*q)*u*(1)+X*(.20*L*q*(1-q)*((q*6)%1) if u>.99 else 0)+v(-.32,0,.2)*sin(pi*u)*sin(pi*q),lambda u,q:P[3] if u>.82 or .32<u<.5 else P[5],6,12);rod(a,b,.055,P[1],7,.02)
def barrelsail(x,h,w,P,n=5):
    H=h-1.35
    def f(u,q):
        s=u*2-1;W=w*(.55+.45*sin(pi*q));return v(x+.1+.62*sin(pi*q)*(1-.6*s*s)+.3*s*W,h-H*q,s*W)
    cloth(f,lambda u,q:'2a1c12' if int(q*n*2)%2 else P[5],8,n*2)
def rag(x,h,w,P,seed):
    g=np.random.default_rng(seed);cut=g.uniform(.45,1.,12)
    def f(u,q):
        s=u*2-1;return v(x+.1+.4*sin(pi*q)+.42*s*w,h-(h-1.25)*q*cut[int(u*10.99)]+.18*s,s*w*(1-.1*q))
    cloth(f,lambda u,q:None if (int(u*10)*7+int(q*7)*5+seed)%11==0 and q>.2 else P[5],10,7)
def skullsail(x,h,lo,w,P,mark):
    def f(u,j):z=(u*2-1)*w*(.88+.12*j);return v(x+.10+.42*sin(pi*(.12+j*.8))*(1-.4*(u*2-1)**2)+.25*z,h-(h-lo)*j+(.16*abs(sin(5*pi*u)) if j>.95 else 0),z)
    cloth(f,P[5],10,8);rod(f(-.05,0),f(1.05,0),.045,P[4],7)
    if mark:
        for d in(-1,1):
            q=lambda u,j:f(u,j)+X*.05*d
            for a in range(10):
                b,c=tau*a/10,tau*(a+1)/10;face('f4ead2',q(.5,.40),q(.5+.17*cos(b),.40+.22*sin(b)),q(.5+.17*cos(c),.40+.22*sin(c)));face('f4ead2',q(.5+.17*cos(c),.40+.22*sin(c)),q(.5+.17*cos(b),.40+.22*sin(b)),q(.5,.40))
            for k in(-1,1):
                rod(q(.5-.30*k,.62),q(.5+.30*k,.88),.05,'f4ead2');rod(q(.5+.07*k,.40),q(.5+.07*k,.40)+X*.03*d,.075,'151318',7)
            rod(q(.44,.62),q(.56,.62),.09,'f4ead2')
def talons(x,h,w,P,n,lo=1.45):
    """A paw of canvas: claws side by side across the beam, each hooked forward to a point."""
    for j in range(n):
        s=(j-(n-1)/2)/max(1,(n-1)/2);W=w/n*1.02;top=h-.34*abs(s)*w*.62
        def f(u,q):
            a=q*1.0;wide=W*(1.-.96*q**2.6)*(.80+.35*sin(pi*min(1,q*1.2)));z=s*w*(1-1/n)*(1+.14*sin(pi*q))+(u*2-1)*wide
            fx=x+.10+1.25*sin(pi*q*.62)*(.55+.45*q)-.18*(u*2-1)**2-.25*abs(s);return v(fx+.34*z,top-(top-lo)*q**1.05-.30*(1-q)*abs(u*2-1)+.30*(1-q)-.22*q*sin(pi*q)*(1-abs(u*2-1)),z)
        def c(u,q):
            if q>.80:return 'e2a33a' if q<.87 else '1b1a20'
            r=int(q*15+.5);return '1b1a20' if (r%3==1 and abs(u-.42)>.20) or (r%6==4 and abs(u-.42)<.20) else P[5]
        cloth(f,c,6,15);curve([f(0,q) for q in np.linspace(0,1,8)],.03,'1b1a20',4);curve([f(1,q) for q in np.linspace(0,1,8)],.03,'1b1a20',4)
    rod(v(x+.10-.34*w*1.02-.2,h-.20*w,-w*1.02),v(x+.1,h+.10,0),.055,P[6],6);rod(v(x+.10+.34*w*1.02-.2,h-.20*w,w*1.02),v(x+.1,h+.10,0),.055,P[6],6)
def cloud(c,W,H,ink,P,lobes=5):
    """A lucky cloud: scalloped crown, flat foot, bound in gold, two curls embroidered on it."""
    def at(a,k):
        r=.80+.22*abs(sin(lobes*a/2)) if sin(a)>-.15 else .98;x=W*cos(a)*r*k;y=max(H*sin(a)*r,-.38*H)*k;return v(c[0]+.36*x+.38*W*(1-k*k)-.10*y,c[1]+y,c[2]+x)
    N=lobes*6
    cloth(lambda u,q:at(tau*u,q),lambda u,q:GOLD if q>.84 else (ink if q>.66 else P[5]),N,6);curve([at(tau*i/N,1.) for i in range(N+1)],.04,GOLD,4)
    for d in(-1,1):   # raised thread, seen from both faces
        for face_x in(-.03,.05):curve([v(0,0,0)+at(0,0)*0+v(c[0]+face_x+.36*z+.38*W*(1-min(1,(z/W)**2+(y/H)**2)),c[1]+y,c[2]+z) for z,y in [(d*W*(.36+.25*(1-a/8)*cos(a)),H*(.10+.34*(1-a/8)*sin(a))) for a in np.linspace(0,6.6,13)]],.028,ink,4)
def clouds(x,h,w,P,rows):
    """Clouds stacked on a mast, widest at the foot."""
    inks=['12906a','f08a5e','12906a'];lo=1.50;H=(h-lo)/rows
    for k in range(rows):cloud(v(x+.12,h-H*(k+.62),0),w*(.62+.38*(k+1)/rows),H*.66,inks[k%3],P,5 if k<2 else 7)
def plume(a,b,c,w,cols,n=7,lift=None):
    """A flame-shaped feather along a curve, its edge notched like fire."""
    a,b,c=[np.array(q,float) for q in(a,b,c)];path=lambda u:a*(1-u)**2+b*2*u*(1-u)+c*u*u
    side=np.cross(c-a,lift if lift is not None else Y);side=side/np.linalg.norm(side);prev=None
    for i in range(n+1):
        u=i/n;p=path(u);k=w*(.35+.65*sin(pi*min(1,u*1.05+.12)))*(1-u**5);cut=.78 if i%2 and i<n else 1.
        row=(p-side*k*cut,p+Y*.03,p+side*k*cut,u)
        if prev:
            e=(u+prev[3])/2;ci=cols[min(len(cols)-1,int(e*len(cols)))]
            face(ci,prev[0],prev[1],row[1],row[0],wind=19);face(rgb(ci)*1.06,prev[1],prev[2],row[2],row[1],wind=19)
        prev=row
def dragon(p,s,c,h,up=1.):
    """Neck, head and horns. Big enough to read at forty pixels."""
    p=np.array(p,float);neck=[p+s*v(*q) for q in((-.5,-.35,0),(-.1,.05,0),(.05,.55*up,0),(.05,1.0*up,0),(.35,1.3*up,0))]
    for i,(a,b) in enumerate(zip(neck,neck[1:])):rod(a,b,.30*s*(1-.1*i),c,7,.27*s*(1-.1*i));rod((a+b)/2-X*.2*s,(a+b)/2-v(.45,-.14,0)*s,.10*s,h,5,.01)
    a=neck[-1];rod(a-X*.15*s,a+v(.75,-.08,0)*s,.27*s,c,7,.13*s);rod(a+v(.1,-.2,0)*s,a+v(.62,-.36,0)*s,.13*s,h,6,.07*s)
    for k in(-1,1):rod(a+v(-.05,.15,.14*k)*s,a+v(-.75,.62,.34*k)*s,.09*s,h,5,.012);rod(a+v(.18,.13,.17*k)*s,a+v(.24,.17,.25*k)*s,.075*s,'fff3a0',6)
def blob(p,size,c,low=None,n=8,m=5,tilt=0.):
    """A rounded lump lying along the keel: heads, brows, bellies."""
    p=np.array(p,float);co,si=cos(tilt),sin(tilt)
    def q(i,j):
        a,b=pi*i/m,tau*j/n;x,y,z=size[0]*cos(a),size[1]*sin(a)*cos(b),size[2]*sin(a)*sin(b);return p+v(x*co-y*si,x*si+y*co,z)
    for i in range(m):
        for j in range(n):
            k=[q(i,j),q(i+1,j),q(i+1,j+1),q(i,j+1)];y=sum(w[1] for w in k)/4-p[1]
            face(rgb(low if low and y<-.22*size[1] else c)*(1+.05*(y/size[1])),*k)
def eyes(p,z,r,white='fff6d8',out=.03):
    for q in(-1,1):
        a=np.array(p,float)+Z*q*z;rod(a-Z*q*.05,a+Z*q*out,r,white,8);rod(a+Z*q*out+X*r*.15,a+Z*q*(out+.02)+X*r*.15,r*.55,'151318',7)
def feather(a,b,w,c,tip,lean=Y):
    """One flat plume from root to tip, its last third in the second colour."""
    a,b=np.array(a,float),np.array(b,float);d=b-a;e=np.cross(d,lean);e=e/np.linalg.norm(e)*w*.5;m=a+d*.66
    face(c,a-e*.7,m-e*1.15,m+e*1.15,a+e*.7);face(tip,m-e*1.15,b-e*.25,b+e*.25,m+e*1.15)
def raptor(p,s,c,beak,crest=None):
    """Hooked beak and a stern brow: eagle and thunderbird."""
    p=np.array(p,float);h=p+v(.16,.52,0)*s;rod(p-X*.35*s-Y*.25*s,h-X*.02*s,.30*s,c,8,.25*s);blob(h+X*.08*s,(.36*s,.27*s,.27*s),c)
    rod(h+v(.30,.02,0)*s,h+v(.62,-.05,0)*s,.17*s,beak,7,.10*s);rod(h+v(.60,-.04,0)*s,h+v(.72,-.30,0)*s,.105*s,beak,6,.012)
    eyes(h+v(.20,.08,0)*s,.235*s,.065*s,'ffe14a')
    for q in(-1,1):rod(h+v(.34,.15,.16*q)*s,h+v(-.05,.25,.27*q)*s,.05*s,beak,5,.02)
    for k in range(-1,2):feather(h+v(-.08,.16,.07*k)*s,h+v(-.72,.46-.10*abs(k),.26*k)*s,.17*s,crest or c,beak,Z if k==0 else Y)
def figure(p,c):rod(p,np.array(p)+v(.5,.35,0),.11,c,7,.05)
def ship(i,t):
    s=SHIPS[i];n=s[0];P=s[1:8];b=s[8];g=[.80,.86,.92,.97,1.][t-1]
    F.begin(n,t);geo.R.seed(3+i);T.rng=np.random.default_rng(i*10+3);pts=outline(s,t);nose=pts[-1][0];ny=pts[-1][2];tail=pts[0][0];ty=pts[0][2]
    k=T.half
    if n=='twins':
        old=len(geo.points);thin=[(x,z*.30/1.3,y) for x,z,y in pts]
        for side in(-1,1):
            m=len(geo.points);hull(s,min(t,2),thin)
            for j in range(m,len(geo.points)):geo.points[j]=geo.points[j]+Z*side*.98
        for j in range(15):box((-1.75+j*.25,.86,0),(.235,.06,2.0),jit(P[2],.08))
        for x in(-1.6,0,1.6):box((x,.76,0),(.16,.14,2.3),P[1])
    else:hull(s,t,pts)
    if n not in('wood','fort'):F.goods(n,t,pts,P)
    y1=ty+.02;deckh=[0,.16,.36,.44,.50][t-1]
    if n in('eagle','fish','saw','twins','turtle','decoy','iron'):deckh*=.5 if n!='iron' else .3
    if deckh>.1 and n not in('twins','turtle','decoy'):
        y1=raised(pts,pts[0][0]+.02,-2.0,deckh,P,t,win=t>=3 and deckh>.2);steps(-2.0,.82,y1,.4*b,P)
    if t>=3 and n not in('turtle',):wheel(-2.25 if n!='twins' else -1.5,(y1 if n not in('twins','decoy') else .86)+.42,P)
    else:rod((tail+.8,y1+.3,0),(tail+.05,y1+.12,0),.035,P[1])
    if n not in('twins',):F.rudder(tail,ty,P)
    if t>=4 and n not in('fish','saw','turtle','twins','eagle','rhino'):
        for q in(-1,1):lantern((tail+.02,y1+.2,q*pts[0][1]*.8),P)
    cask(-1.55,.5*b);
    if t<3:coil(1.65,.3*b)
    fl=lambda x,h,z=0:banner(v(x,h,z),.4+.16*t,.12+.04*t,P[3],P[4])
    def sprit(L=1.,up=.4):
        tip=v(nose+.95*L,ny+up,0);rod((nose-.7,.92,0),tip,.07,P[1],7,.03);cable((nose-.05,.3,0),tip,0,.013,INK,2);return tip
    if n in('wood','fort'):
        geo.points.clear();geo.colors.clear();T.PAL[n]=P;keep=T.save;T.save=lambda *_:None;T.STRIPE='f0d28a' if n=='fort' else None;T.build(n,t);T.save=keep;T.STRIPE=None
        if n=='fort':
            for q in range(len(geo.points)):
                p=geo.points[q]
                if p[1]<1.05:geo.points[q]=p*v(1,1,1.10)
    elif n=='eagle':
        tip=sprit(1.2,.12);hs=[[3.9],[4.4],[3.6,4.9],[4.0,5.3],[4.3,5.7]][t-1];xs=[.2] if len(hs)<2 else [-1.45,.75]
        for x,h in zip(xs,hs):mast(x,h,P,.08);lateen(x,h,2.5*g+.6 if len(hs)>1 else 3.0*g+.8,P);fl(x,h+.1)
        raptor((nose-.15,ny+.02,0),.62+.07*t,'ffffff',GOLD)
        for q in(-1,1):  # wings spread from the quarters, long plumes outside, gold coverts at the root
            n2=5+t//2;R=lambda u:v(-.80-1.05*u,1.0+.10*t*.5,q*(k(pts,-.8-1.05*u)*.97))
            for j in range(n2):
                u=j/(n2-1);a=.30+1.0*u;L=(.85+1.2*g*g)*(1-.30*u);feather(R(u),R(u)+v(-sin(a)*L,.26*(1-.6*u)*g,q*cos(a)*L),.34,['ffffff','e3edf5'][j%2],P[0])
            for j in range(n2-1):
                u=(j+.5)/(n2-1);a=.30+1.0*u;L=.85*g;feather(R(u)+Y*.05,R(u)+Y*.05+v(-sin(a)*L,.22*(1-.6*u)*g,q*cos(a)*L),.30,GOLD,'ffe08a')
            rod(R(0)+X*.06,R(0)+v(-.24,.26*g,q*(.80+1.1*g*g)),.05,P[1],6,.02)
        for j in(-1,0,1):feather((tail+.15,ty,.22*j),(tail-.70*g,ty+.28,.55*j*g),.34,'ffffff',GOLD)
    elif n=='rhino':
        L=[.9,1.15,1.4,1.65,1.9][t-1];c0='8f8a86';H=v(nose-.42,ny+.10,0)
        blob(H,(.66,.40,.56),c0,'6f6a66',9,6,.10);e=H+v(.52,.16,0);f=[e,e+v(L*.34,.14,0),e+v(L*.66,.20+.26*L,0),e+v(L*.86,.30+.62*L,0)]
        for j,(a,c) in enumerate(zip(f,f[1:])):rod(a,c,(.25-.075*j)*(.6+.4*g),['d8ceb9','ebe2cf','fff8e6'][j],8,(.175-.075*j if j<2 else .01)*(.6+.4*g))
        rod(e-X*.05,e+v(.10,.02,0),.29*(.6+.4*g),IRON if t<4 else GOLD,9)
        rod(H+v(.18,.33,0),H+v(.42,.40+.42*g,0),.13,'ebe2cf',7,.01);eyes(H+v(.16,.14,0),.47,.075)
        for q in(-1,1):rod(H+v(-.30,.28,.33*q),H+v(-.42,.62,.46*q),.12,c0,6,.03);rod(H+v(.40,-.10,.24*q),H+v(.48,-.10,.27*q),.05,'3b2822',6)
        for x in([.0] if t<3 else [-.95,.75]):h=3.0*g+.5;mast(x,h+.2,P,.12);square(x,h,1.55,1.45*g+.25,P);fl(x,h+.2)
        for q in(-1,1):
            for j in range(2+t):x=-1.6+.58*j;box((x,.52,q*(k(pts,x)+.05)),(.46,.44,.09),'77726e');rod((x,.45,q*(k(pts,x)+.09)),(x,.45,q*(k(pts,x)+.17)),.09,'c9c2b6',6,.02)
    elif n=='hive':
        rr=[.62,.74,.72,.60,.42,.20];kk=.74+.07*t;dy=.165+.012*t
        for j in range(6):y=y1+.02+dy*j;post(tail+.62,0,y,y+dy*1.02,rr[j]*kk,P[4] if j%2==0 else P[1],10,(rr[j+1] if j<5 else .06)*kk*.5+rr[j]*kk*.5)
        rod((tail+.62-.73*kk,y1+.30,0),(tail+.62-.60*kk,y1+.30,0),.16,'2a1c12',8)
        if t>=4:
            y=y1+.02+dy*6
            for j in range(6):a=tau*j/6;rod((tail+.62+.14*cos(a),y-.06,.14*sin(a)),(tail+.62+.22*cos(a),y+.20,.22*sin(a)),.05,GOLD,5,.01)
        for q in(-1,1):  # the queen's wings, folded back over the quarters
            for a,L in((.55,1.25*g),(1.05,1.0*g)):
                r=v(tail+1.45,y1+.30,q*.55*b);e=r+v(-sin(a)*L,.55*g,q*cos(a)*L);n2=np.cross(e-r,Y);n2=n2/np.linalg.norm(n2)*.24*g
                face('fff7dc',r,r*.55+e*.45+n2,r*.15+e*.85+n2*.9,e,r*.15+e*.85-n2*.9,r*.55+e*.45-n2);rod(r,e,.025,'c98f1e',4,.01)
        for x,h in([(.4,3.5)],[(.4,3.9)],[(-.55,3.7),(1.15,3.9)],[(-.55,4.3),(1.2,4.2)],[(-.55,4.8),(1.25,4.6)])[t-1]:mast(x,h+.25,P,.1);barrelsail(x,h,1.45*g,P,3+t//3);fl(x,h+.25)
        for q in(-1,1):
            if t>=2:
                p=v(-1.0,.55,q*(k(pts,-1)+.22));rod(p-X*.34,p+X*.34,.17,P[4],7,.05);rod(p-X*.1,p+X*.02,.18,'2a1c12',7)
        blob((nose-.25,ny+.05,0),(.42,.32,.40),'2a1c12',None,8,5);eyes((nose-.08,ny+.16,0),.33,.10,'ffcf3a')
        for q in(-1,1):curve([v(nose-.10,ny+.25,.16*q),v(nose+.15,ny+.62,.30*q),v(nose+.55,ny+.72,.46*q)],.035,'2a1c12',5);rod((nose+.5,ny+.70,.45*q),(nose+.64,ny+.74,.50*q),.09,P[4],6)
    elif n=='twins':
        h=[3.4,4.0,4.4,4.8,5.3][t-1]
        for x in([.2] if t<3 else [-.9,1.0]):mast(x,h-(.5 if x>0 and t>2 else 0),P,.09);claw(x,h-(.5 if x>0 and t>2 else 0),2.2*g+.2,P)
        for q in(-1,1):  # one whale to each hull: brow, white throat, flukes held clear of the water
            z=.98*q;s2=.86+.05*t;c=['1b7f86','2f5f8c'][q>0]
            blob((nose-.50,ny-.02,z),(.72*s2,.44*s2,.38*s2),c,'f4fffb',9,6,.08);eyes((nose-.35,ny+.02,z),.33*s2,.085)
            rod((nose-.72,ny+.36*s2,z),(nose-.72,ny+.46*s2,z),.09,'0c4650',7)
            a,m,e=v(tail+.25,ty-.02,z),v(tail-.18,ty+.18,z),v(tail-.42,ty+.52*g,z);rod(a,m,.20,c,7,.14);rod(m,e,.14,c,7,.09)
            for d in(-1,1):
                w=[e+v(.12,-.05,0),e+v(-.10,.16,d*.42*g+d*.06),e+v(-.42,.26,d*.60*g),e+v(-.34,.14,d*.24),e+v(-.20,.08,0)];face(['37b3b3','5d93cc'][q>0],*w);face('f4fffb',w[1],w[2],w[3])
        if t>=3:box((-1.5,1.06,0),(.7,.40,.9),'1b7f86');rod((-1.92,1.18,0),(-1.08,1.18,0),.44,'2aa3a6',8);box((-1.5,.95,0),(.86,.30,1.04),P[1])
    elif n=='fish':
        h=[3.6,4.1,4.5,4.9,5.3][t-1];mast(.1,h+.1,P,.07);kite(.1,h,1.75*g+.2,P);fl(.1,h+.1)
        for q in(-1,1):  # fins of a flying fish: rays from one root, the web scalloped between them
            n2=5+t//2;a=v(.95,.90,q*b*.92);L=.95+.95*g;R=[]
            for j in range(n2):u=j/(n2-1);d=.12+1.18*u;R.append(a+v(-sin(d)*L*(1-.28*u)-.10*u,.50*(1-.75*u)*g,q*cos(d)*L*(1-.28*u)))
            for j,(c,e) in enumerate(zip(R,R[1:])):
                m=(c+e)/2;m=m+(a-m)*.16;mid=lambda p,w:a+(p-a)*w
                face('eafcff' if j%2 else 'bff1f7',a,mid(c,.66),mid(m,.66),mid(e,.66));face(P[3],mid(c,.66),c,m,mid(m,.66));face(P[3],mid(m,.66),m,e,mid(e,.66))
            for c in R:rod(a,c,.032,'ffb07f',4,.012)
            w=[v(tail+.40,ty,0),v(tail-.80*g,ty+.95*g,q*.72*g),v(tail-.28,ty+.42,q*.10),v(tail-.05,ty+.15,0)];face(P[3],*w);face('ffd0a8',w[1],w[2],(w[1]+w[2]+w[3])/3)
        blob((nose-.42,ny-.02,0),(.62,.32,.26),P[0],'eafcff',8,6,.16);eyes((nose-.38,ny+.10,0),.22,.10);rod((nose+.02,ny+.10,0),(nose+.50,ny+.24,0),.08,P[3],6,.01)
    elif n=='iron':
        r=[.66,.74,.80,.86,.92][t-1];pr=P[3];pale='e6dcc4'
        for q in(-1,1):  # paddle boxes: the wheel turns under a round iron hood
            c=v(-1.75,.70,q*(k(pts,-1.75)+.06));w=.36;arc=[v(cos(a),sin(a),0) for a in np.linspace(-.08,pi+.08,11)]
            for j,(d,e) in enumerate(zip(arc,arc[1:])):
                o=Z*q*w;face(['78848f','8a96a2'][j%2],c+d*r,c+e*r,c+e*r+o,c+d*r+o);face([pr,pale][j%2],c+o+d*r*.34,c+o+d*r*.92,c+o+e*r*.92,c+o+e*r*.34);face('5b6570',c+d*r,c+e*r,c)
            curve([c+Z*q*w+d*r*.96 for d in arc],.055,P[6],5);rod(c+Z*q*w*.9,c+Z*q*(w+.07),r*.34,P[6],9,r*.20)
            for j in range(6):
                a=pi+pi*(j+.5)/6;d=v(cos(a),sin(a),0)*r*.94;rod(c+Z*q*w*.5,c+Z*q*w*.5+d,.035,'b87a3a',4);box(c+d*.9+Z*q*w*.5,(.13,.20,w*.9),pr)
            for d in(-1,1):box(c+v(d*(r+.16),.06,q*w*.45),(.34,.09,w*.9),'7d868f')
        hs=[2.2,2.45,2.5,2.7,2.95][t-1];fx=-.95;rad=.21+.012*t
        for z in([0] if t<3 else [-.42,.42]):  # raked funnels, abreast once there are two
            a=v(fx,.85,z);e=v(fx-.30,hs,z);mm=lambda u:a*(1-u)+e*u
            rod(a,mm(.16),rad*1.25,'59626e',9,rad*1.1);rod(a,e,rad,'2c3139',9,rad*.92);rod(mm(.66),mm(.82),rad*1.04,pr,9);rod(mm(.95),e+(e-a)*.05,rad*1.02,P[6],9,rad*1.35);rod(e+(e-a)*.052,e+(e-a)*.06,rad*1.05,'0d0f12',9)
        # Armoured wheelhouse, no higher than a man's chest.
        box((.42,.98,0),(.74,.28,.86),'6d7884');box((.42,1.14,0),(.84,.06,.96),'8a96a2')
        for z in(-.26,0,.26):box((.80,1.02,z),(.03,.07,.15),'ffcf73')
        if t>=4:post(.42,0,1.16,1.40,.27,'6d7884',9);post(.42,0,1.40,1.46,.32,P[6],9)
        if t>=2:mast(1.45,2.5+.28*t,P,.09);square(1.45,2.4+.28*t,1.45,.85*g+.25,P,stripe=(1,2,5,6));fl(1.45,2.5+.28*t)
        for q in(-1,1):
            for x in np.linspace(-.55,1.9,4+t):box((x,.56,q*(k(pts,x)+.03)),(.40,.46,.05),'77838f');rod((x-.14,.70,q*(k(pts,x)+.05)),(x-.14,.70,q*(k(pts,x)+.08)),.03,'dfe6ec',5)
        w=[v(nose-.45,-.05,-.74),v(nose+.55,.22,0),v(nose-.45,-.05,.74)];tp=v(nose-.10,ny+.10,0)
        for q in(0,2):u=w[q]*1.+Y*(ny+.05);face(P[6],w[q],w[1],tp,u);face('e0a95a',w[q]*.6+w[1]*.4+Y*.28,w[1]+Y*.02,tp,u*.6+tp*.4)
    elif n=='corsair':
        tip=sprit(1.,.5);sets=[[(.3,3.8)],[(.3,4.5)],[(-.95,4.0),(1.05,4.6)],[(-1.0,4.7),(1.1,5.1)],[(-1.55,4.4),(.05,5.6),(1.6,4.6)]][t-1];top=max(q[1] for q in sets)
        for x,h in sets:
            mast(x,h+.3,P,.09,h==top);shroud(x,h*.7,pts);m=1.5*g*(1 if h==top else .8)+.15
            if t<3:skullsail(x,h,1.4,m,P,True)
            else:skullsail(x,h,h-1.15,m*.75,P,False);skullsail(x,h-1.25,1.5,m,P,h==top)
            fl(x,h+.3)
        tri((sets[-1][0]+.1,3.4*g+.8,0),tip,(nose-.6,1.4,.3),P[:5]+('c23a2a',)+P[6:])
        for q in(-1,1):
            for j in range(3):rod((nose-.45-.28*j,ny-.2,q*k(pts,nose-.45-.28*j)),(nose+.05-.2*j,ny+.12,q*(k(pts,nose-.45-.28*j)+.35)),.06,'e8dcc2',5,.01)
    elif n=='thunder':
        h=[3.9,4.4,4.9,5.3,5.8][t-1];tip=sprit(.9,.25);mast(.25,h+.2,P,.10);wingsail(.25,h,1.45*g+.25,P,[3,3,4,4,5][t-1])
        rod((.25,h+.2,0),(.25,h+.75,0),.03,GOLD,6);curve([v(.25+.17*cos(a),h+.85+.17*sin(a),0) for a in np.linspace(0,tau,9)],.05,GOLD);rod((.25,h+.70,0),(.25,h+1.0,0),.13,P[4],7,.02)
        if t>=3:mast(-1.75,h*.66,P,.08);bolt(-1.75,h*.64,.95*g,P,2)
        raptor((nose-.15,ny+.02,0),.62+.07*t,'4a3fd0',P[4],'6d5cf0')
        for q in(-1,0,1):
            a=v(tail+.1,ty+.02,.2*q);m=a+v(-.38*g,.30,.18*q);n2=m+v(.06,.06,.06*q);e=n2+v(-.55*g,.34,.20*q)
            for c,d in((a,m),(n2,e)):o=Z*.10;face(P[4],c-o,c+o,d+o*.5,d-o*.5)
    elif n=='fire':
        dragon((nose+.0,ny+.05,0),.62+.12*t,'d8451c',P[4]);sets=[[(.1,3.9)],[(.1,4.4)],[(-1.0,4.2),(.9,4.4)],[(-1.0,4.9),(.95,4.7)],[(-1.45,5.0),(.05,5.0),(1.45,4.4)]][t-1]
        for x,h in sets:mast(x,h*.94,P,.09);finsail(x,h,2.4*g+.5,P,3 if t<3 else 4)
        curve([v(tail+.2,ty,0),v(tail-.35,ty+.25,0),v(tail-.65,ty+.75*g,0),v(tail-.35,ty+1.25*g,0)],.13,'d8451c',7);rod((tail-.4,ty+1.15*g,0),(tail+.05,ty+1.55*g,0),.16,P[4],5,.01)
    elif n=='ghost':
        tip=sprit(.9,.7);sets=[[(.3,3.9)],[(.3,4.5)],[(-1.0,4.1),(.95,4.7)],[(-1.0,4.7),(1.0,5.1)],[(-1.6,4.4),(-.1,5.6),(1.5,4.4)]][t-1]
        for j,(x,h) in enumerate(sets):
            mast(x,h+.25,P,.08);rag(x,h,1.35*g+.15,P,j*3+t);rod((x+.1,h,-1.4*g),(x+.1,h+.5,1.4*g),.04,P[1])
        rod((-.4,3.0*g,0),(-1.7,1.1,.9),.07,P[1],6)
        for q in(-1,1):
            for j in range(3+t):x=-1.9+.5*j;rod((x,.1,q*k(pts,x)*.95),(x-.1,1.25+.12*sin(j*2),q*(k(pts,x)+.12)),.05,'9fb5a6',5,.015)
            p=v(tail+.05,y1+.1,q*.5);post(p[0],p[2],p[1],p[1]+.34,.13*g+.03,P[4],7,.05)
    elif n=='demon':
        H=v(nose-.28,ny+.16,0);s2=.80+.06*t;blob(H,(.48*s2,.46*s2,.54*s2),'6a2d92','4a1b69',9,6)  # the oni mask
        for q in(-1,1):
            h=[H+v(-.05,.28,q*.34)*s2,H+v(.10,.55,q*.85)*s2,H+v(.40,1.00,q*1.08)*s2,H+v(.95,1.35,q*.80)*s2]
            for j,(a,c) in enumerate(zip(h,h[1:])):rod(a,c,(.19-.05*j)*s2,[P[3],'f0dcc8','fff3e2'][j],7,(.14-.05*j if j<2 else .01)*s2)
            a=H+v(.38,.10,.20*q)*s2;face('ffe14a',a+v(.05,-.05,-.13*q),a+v(.0,.02,.16*q),a+v(-.04,.17,.19*q),a+v(.04,.05,-.10*q));rod(a+v(.07,.01,.0),a+v(.10,.01,0),.045,'c2182a',6)
            rod(H+v(.30,.24,.02*q)*s2,H+v(.26,.38,.38*q)*s2,.07*s2,P[3],5,.03)
            for z,L in((.10,.20),(.27,.30)):rod(H+v(.42-.25*z,-.16,z*q)*s2,H+v(.52-.25*z,-.16+(L if z>.2 else -L),z*q*1.08)*s2,.055*s2,'fff3e2',5,.008)
        box(H+v(.40,-.16,0)*s2,(.10,.12*s2,.52*s2),'1c0a2a')
        for x,h in([(.1,3.5)],[(.1,4.1)],[(-.95,3.7),(.95,4.2)],[(-1.0,4.1),(1.0,4.7)],[(-1.55,3.9),(.0,5.0),(1.5,4.0)])[t-1]:w=min((h-1.35)/1.12,1.75*g+.25);mast(x,h+.1,P,.09);crescent(x,h,w,P);rod((x,h+.05,0),(x,h+.45,0),.10,P[3],5,.01)
        curve([v(tail+.15,ty,0),v(tail-.5,ty+.1,0),v(tail-.7,ty+.7*g,0)],.09,'6a2d92',6);a=v(tail-.72,ty+.65*g,0)
        for q in(-1,1):face(P[3],a-X*.0,a+v(.02,.02,.30*q),a+v(-.18,.60*g,0))
    elif n=='tide':
        h=[3.5,4.0,4.5,5.0,5.5][t-1];mast(-.15,h*.95,P,.10);fan(-.15,h,1.62*g+.25,P,[5,5,7,7,9][t-1],1.62,.03)
        a=v(nose-.4,ny+.05,0);e=a+v(1.0+.5*g,.55,0);rod(a,e,.07,GOLD,7)
        for q in(-1,0,1):c=e-X*.35+Z*.26*q;rod(e-X*.35,c,.05,GOLD,5);rod(c,c+v(.62 if q==0 else .45,.22,0)*(.7+.4*g),.075,GOLD,5,.01)
        if t>=3:fan(-2.05,y1+1.55*g,.85,P,5,y1+.25,.04)
        for q in(-1,1):curve([v(-1.6+.4*j,.50+.10*(j%2),q*(k(pts,-1.6+.4*j)+.05)) for j in range(9)],.07,'ffffff',5)
    elif n=='turtle':
        R=[.92,.98,1.04,1.10,1.16][t-1];A,B,H=1.86,1.08,1.02*R;cx=-.05;base=.90
        def S(u,w,o=0.):  # square to disc, then a low dome
            x,z=u*sqrt(1-w*w/2),w*sqrt(1-u*u/2);r2=min(1.,x*x+z*z);return v(cx+A*x*(1+o*.10),base+H*(1-r2)**.62+o*.10,B*z*(1+o*.12))
        greens=['4f9a3c','6fb548','3d7f35']
        def scute(u0,u1,w0,w1,col,lift=1.):
            ring=[(u0,w0),((u0+u1)/2,w0),(u1,w0),(u1,(w0+w1)/2),(u1,w1),((u0+u1)/2,w1),(u0,w1),(u0,(w0+w1)/2)];um,wm=(u0+u1)/2,(w0+w1)/2
            out=[S(*q) for q in ring];inn=[S(um+(q[0]-um)*.62,wm+(q[1]-wm)*.62,lift) for q in ring];mid=S(um,wm,lift*1.35)
            for j in range(8):c=(j+1)%8;face(rgb(col)*.72,out[j],out[c],inn[c],inn[j]);face(rgb(col)*(1.06 if j%2 else 1.),inn[j],inn[c],mid)
            return mid
        E=np.linspace(-.90,.90,6);M=np.linspace(-.90,.90,5);top=[]
        for j in range(5):top.append(scute(E[j],E[j+1],-.30,.30,greens[j%2]))
        for q in(-1,1):
            for j in range(4):top.append(scute(M[j],M[j+1],q*.30,q*.90,greens[2-(j%2)*2]))
        for q in(-1,1):  # pale rim plates
            W=np.linspace(-1,1,10)
            for j in range(9):face(['56752f','486427'][j%2],S(W[j],q*.90),S(W[j+1],q*.90),S(W[j+1],q)*v(1,1,1.05)-Y*.10,S(W[j],q)*v(1,1,1.05)-Y*.10)
            for j in range(5):w0,w1=-.90+.36*j,-.90+.36*(j+1);face(['56752f','486427'][j%2],S(q*.90,w0),S(q*.90,w1),S(q,w1)-Y*.08,S(q,w0)-Y*.08)
        if t>=3:
            for j,p in enumerate(top[:5] if t<4 else top):rod(p-Y*.05,p+Y*(.34 if j<5 else .24)+Z*np.sign(p[2])*(.14 if j>=5 else 0),.11,P[6],6,.01)
        sk='8fb84e';s2=.84+.06*t;N=v(nose-.35,.86,0);e=v(nose+.18,1.22,0);rod(N,e,.34*s2,'6f973c',8,.25*s2);h=e+v(.26,.12,0)*s2
        blob(h,(.48*s2,.31*s2,.35*s2),sk,'dfe3a0',9,6,.06);rod(h+v(.36,-.02,0)*s2,h+v(.58,-.12,0)*s2,.17*s2,'d9c27a',7,.05);eyes(h+v(.14,.12,0)*s2,.29*s2,.10*s2)
        if t>=4:
            for q in(-1,1):rod(h+v(-.10,.24,.14*q)*s2,h+v(-.46,.60,.26*q)*s2,.08*s2,P[6],6,.01)
        for q in(-1,1):  # flippers laid flat on the water
            for x,dx,L in((1.15,.50,.86*g),(-1.55,-.50,.58*g)):
                r=v(x,.47,q*k(pts,x)*.96);p=[r+v(.26,0,0),r+v(.30+dx*.5,.02,q*L*.55),r+v(dx*.55,-.10,q*L),r+v(dx*.10-.10,-.04,q*L*.62),r+v(-.30,0,0)];c=r+v(dx*.25,.13,q*L*.45)
                for j in range(5):face(['7fa845','93bd55'][j%2],p[j],p[(j+1)%5],c)
        rod((tail+.1,.8,0),(tail-.50,1.0,0),.15,'7fa845',6,.01)
        if t>=2:mast(tail+.35,2.0+.32*t,P,.08);junk(tail+.35,2.0+.32*t,.62*g+.05,P,3);fl(tail+.35,2.0+.32*t)
    elif n=='admiral':
        tip=sprit(1.3,.55);sets=[[(.3,4.5)],[(-.9,4.4),(1.1,4.9)],[(-1.5,4.3),(.1,5.6),(1.6,4.9)],[(-1.9,4.5),(-.4,5.9),(1.3,5.3)],[(-2.35,4.3),(-1.05,5.7),(.45,6.3),(1.95,5.4)]][t-1]
        for x,h in sets:
            mast(x,h+.25,P,.09,t>2);lo=1.55 if x>-1.7 else 2.0;N=2 if t<4 else 3;H=(h-lo)/N;shroud(x,h*.68,pts)
            for j in range(N):square(x,h-H*j,h-H*(j+1)+.12,(.78+.26*j)*(.80+.22*g),P,stripe=(0,7) if j==N-1 else None,brace=.3)
            fl(x,h+.25)
        tri((sets[-1][0]+.1,sets[-1][1]-.8,0),tip,(nose-.3,1.5,.3),P)
        if t>=4:raised(pts,tail+.03,tail+.75,.42,P,t,base=y1,inset=.05,win=True)
        for q in(-1,1):curve([v(x,.52,q*(k(pts,x)+.03)) for x in np.linspace(tail+.1,nose-.3,12)],.05,'ffffff' if t<4 else GOLD,5)
        figure((nose-.1,ny+.0,0),GOLD)
        post(nose-.02,0,ny+.25,ny+.32,.10,GOLD,7)
    elif n=='emperor':
        dragon((nose-.05,ny+.0,0),.62+.12*t,GOLD,'d9281e',.85);sets=[[(.2,3.8)],[(-.8,3.3),(.9,4.1)],[(-.9,4.0),(.95,4.8)],[(-1.5,3.9),(.1,5.3),(1.55,4.1)],[(-1.55,4.6),(.1,6.0),(1.65,4.7)]][t-1]
        for x,h in sets:mast(x,h+.35,P,.10);junk(x,h,1.20*g*(1.12 if h>5 else .95)+.2,P,4 if t<4 else 6);fl(x,h+.35)
        for q in(-1,1):curve([v(tail+.7,y1,q*.7*b),v(tail-.1,y1+.25,q*.75*b),v(tail-.45,y1+.85*g,q*.7*b)],.11,GOLD,6)
        if t>=3:  # an open pavilion, hipped roof with lifted corners
            cx2=tail+.66;Lx,Lz=.58,.66*b
            for q in(-1,1):
                for d in(-.38,.38):post(cx2+d,q*.50*b,y1,y1+.46,.045,GOLD,6)
            for lo2,hi2,k2 in([(.44,.74,1.)] if t<5 else [(.44,.66,1.),(.74,1.02,.66)]):
                C=[v(cx2+a*Lx*k2,y1+lo2+.12,c*Lz*k2) for a,c in((-1,-1),(1,-1),(1,1),(-1,1))];R2=[v(cx2-.26*k2,y1+hi2,0),v(cx2+.26*k2,y1+hi2,0)]
                for j,(r0,r1) in enumerate(((0,1),(1,1),(1,0),(0,0))):
                    A0,B0=C[j],C[(j+1)%4];m2=(A0+B0)/2-Y*.10
                    for a0,a1,x0,x1 in((0,.5,A0,m2),(.5,1,m2,B0)):
                        p0=R2[r0]*(1-a0)+R2[r1]*a0;p1=R2[r0]*(1-a1)+R2[r1]*a1;face(['d9902a','eaa93a'][int(a0*2)],x0,x1,p1,p0)
                    curve([A0,m2,B0],.04,P[0],4);rod(R2[r0],A0,.035,GOLD,5,.045)
                curve(R2,.06,P[0],6)
    elif n=='saw':
        L=[1.0,1.4,1.8,2.2,2.6][t-1];a=v(nose-.55,.66,0);e=a+v(L+.55,.16,0);W=lambda u:.19-.08*u;st='dff3f7'
        for d in(-1,1):  # a broad flat snout with real teeth
            face(st,a+Y*.07,e+Y*.05,e+Z*d*W(1),a+Z*d*W(0));face('9fc4cf',a-Y*.05,e-Y*.03,e+Z*d*W(1),a+Z*d*W(0))
            n2=4+t
            for j in range(n2):
                u=(j+1.1)/(n2+.35);c=a+(e-a)*u+Z*d*W(u);w=[c-X*.11,c+X*.11,c+v(.13,.0,d*(.40-.10*u))];face('ffffff',*w);face('bcd9e0',w[0]-Y*.05,w[1]-Y*.05,w[2])
        face(st,e+Z*W(1),e-Z*W(1),e+X*.18)
        blob((nose-.62,ny-.10,0),(.66,.28,.22),P[0],'f2fbfd',8,6,.04);eyes((nose-.42,ny+.02,0),.19,.085)
        for q in(-1,1):  # blades bolted along the rail, swept back, between the guns
            for j in range(2+t):
                x=F.free(-1.75+3.3*j/(1+t),.36);z=q*k(pts,x);r=v(x,.86,z);p=[r+X*.17,r-X*.17,r+v(-.34,.03,q*(.34+.03*t))];face(st,*p);face('f0553c',r+v(.17,.012,0),r+v(-.17,.012,0),r+v(-.20,.02,q*.10),r+v(.07,.02,q*.10))
        h=[3.8,4.3,4.7,5.1,5.5][t-1];mast(.0,h*.9,P,.07);blade(.0,h,2.0*g+.6,P)
        if t>=4:mast(-1.75,h*.6,P,.06);blade(-1.75,h*.58,1.1,P)
        for q in(0,1):w=[v(tail+.6,ty+.05,0),v(tail-.45,ty+1.05*g,0),v(tail-.20,ty+.45*g,0),v(tail+.02,ty+.05,0)];face(P[0],*w)
        face('ffffff',v(tail-.45,ty+1.05*g,.01),v(tail-.20,ty+.45*g,.01),v(tail-.02,ty+.70*g,.01))
    elif n=='decoy':
        straw=['f0d27c','dcb255','c79a3f'];mx=.45
        def sheaf(p,q,r,c=None):p=np.array(p,float);q=np.array(q,float);rod(p,q,r,c or straw[0],6,r*.75)
        def arrow(p,d):p=np.array(p,float);d=np.array(d,float);e=p+d;rod(p,e,.016,'7a5222',3);face('d8452e',e,e-d*.28+Y*.07,e-d*.05+Y*.07);face('fff3d8',e,e-d*.28-Y*.07,e-d*.05-Y*.07)
        def dummy(x,z,s,s2=1.):  # a straw soldier tied at the waist
            p=v(x,.84,z);rod(p,p+Y*.34*s2,.15*s2,straw[1],7,.085*s2);rod(p+Y*.32*s2,p+Y*.38*s2,.10*s2,'a3402c',7);rod(p+Y*.38*s2,p+Y*.64*s2,.09*s2,straw[0],7,.14*s2)
            rod(p+v(-.0,.56*s2,-.24*s2),p+v(0,.56*s2,.24*s2),.05*s2,straw[1],5);rod(p+Y*.62*s2,p+Y*.82*s2,.10*s2,'f3deA0',7);rod(p+Y*.80*s2,p+Y*.98*s2,.24*s2,straw[2],8,.015)
            arrow(p+v(.0,.50*s2,s*.10),v(.10,.16,s*.34));arrow(p+v(.05,.22*s2,s*.10),v(-.08,.20,s*.30))
        spots=[]
        for x in np.linspace(-1.75,1.75,15):
            if all(abs(x-q)>=.47 for q in F.NOW) and all(abs(x-q)>=.42 for q in spots):spots.append(x)
        for x in sorted(spots,key=lambda q:abs(q-.9))[:1+t]:
            for q in(-1,1):dummy(x,q*(k(pts,x)-.16),q)
        # Stem and stern are bound reeds, turned up like a marsh boat's.
        for x0,y0,d,u in((nose-.55,ny-.10,1,.62),(tail+.45,ty-.10,-1,.44)):
            c=[v(x0,y0-.10,0),v(x0+d*.42,y0+.10,0),v(x0+d*.72,y0+.42*u+.12,0),v(x0+d*.80,y0+u+.30,0)]
            for j,(a,e) in enumerate(zip(c,c[1:])):rod(a,e,.25-.05*j,straw[j%2],8,.20-.05*j);rod(e-(e-a)*.12,e,.235-.05*j,'a3402c',8)
            for a in np.linspace(0,tau,6)[:-1]:rod(c[3],c[3]+v(.10*cos(a)+d*.06,.20,.10*sin(a)),.03,straw[2],4,.01)
        if t>=2:  # low reed awning
            x0,x1=-1.98,-1.05;n2=8
            for j in range(3):
                X0=x0+(x1-x0)*j/3;X1=x0+(x1-x0)*(j+1)/3+.06;r0,r1=.70+.05*t*.5,.66+.05*t*.5
                for i2 in range(n2):
                    a,c=pi*i2/n2,pi*(i2+1)/n2;P0=lambda x,a,r:v(x,.90+.72*r*sin(a),r*cos(a));face(straw[(i2+j)%3],P0(X0,a,r1),P0(X0,c,r1),P0(X1,c,r0),P0(X1,a,r0))
            for x in(x0,x1+.06):curve([v(x,.90+.72*r0*sin(a),r0*cos(a)) for a in np.linspace(0,pi,9)],.045,'8f6a2c',5)
        # The mast is the scarecrow: hat, burlap head, arms for a yard and a patched coat for a sail.
        H=[2.9,3.3,3.7,4.1,4.5][t-1];w=1.25*g+.25;mast(mx,H+.1,P,.10);sh=H-.62;br=.38
        arm=lambda q:v(mx+.05+br*w*q,sh+.05,w*q);rod(arm(-1.05),arm(1.05),.075,P[1],7)
        def f(u,q):z=(u*2-1)*w*(.80+.24*q);return v(mx+.14+.38*sin(pi*q)*(1-.4*(u*2-1)**2)+br*z,sh-(sh-1.42)*q+(.10 if int(u*8+.5)%2 and q>.95 else 0),z)
        cs=['e2b04a','b5432e','5f8a5a','efe0b8','4f7f96'];cloth(f,lambda u,q:'7a5222' if .62<q<.72 else cs[(int(u*4)*3+int(q*3)*2)%5],8,8)
        for q in(-1,1):
            for j in range(5):a=tau*j/5;rod(arm(q),arm(q)+v(br*.30*q+.11*cos(a),.11*sin(a)-.05,.34*q),.045,straw[j%3],4,.015)
        c=v(mx+.03,H-.04,0);blob(c,(.35,.38,.35),'ecd79a',None,8,5)
        for q in(-1,1):rod(c+v(.29,.04,.12*q),c+v(.36,.04,.14*q),.055,'2a1c12',6)
        curve([c+v(.32,-.12-.05*sin(pi*u),.15*(u*2-1)) for u in np.linspace(0,1,5)],.022,'2a1c12',4)
        rod(c+Y*.20,c+Y*.26,.52+.03*t,straw[2],12,.50+.03*t);rod(c+Y*.25,c+Y*.66,.48+.03*t,straw[1],12,.03);rod(c+Y*.30,c+Y*.38,.42+.03*t,'a3402c',12,.33+.03*t);rod(mx and c-Y*.36,c-Y*.24,.20,'b5432e',8)
        arrow(c+v(-.20,.38,.25),v(-.20,.28,.30));arrow(f(.25,.35),v(.42,.16,-.10));arrow(f(.75,.6),v(.45,.14,.08))
        if t>=4:arrow(f(.6,.3),v(.45,.18,.0));arrow(c+v(.10,.42,-.20),v(.10,.35,-.25));fl(mx,H+.60)
    elif n=='storm':
        h=[3.6,4.1,4.7,5.2,5.8][t-1]
        mast(.1,h+.1,P,.09);spiral(.1,h,1.30*g+.2,P,[1.6,1.9,2.2,2.5,2.8][t-1])
        if t>=4:
            for x in(-1.80,1.85):mast(x,h*.52,P,.07);spiral(x,h*.52,.62,P,1.5)
        for q in(-1,1):curve([v(nose-.4+.30*u*cos(2.6*u)*1.6,ny+.15+.5*u,q*(.16+.42*sin(2.6*u)*.8)) for u in np.linspace(0,1.3,9)],.06,P[4],5)
    elif n=='tiger':
        ink='1b1a20';s2=.92+.09*t;H=v(nose-.30,ny+.26*s2,0);N=v(nose-.95,ny-.05,0)
        rod(N,H-X*.1,.42*s2,P[0],9,.44*s2)
        blob(H,(.56*s2,.50*s2,.58*s2),P[0],'fffdf6',10,8);blob(H+v(.42,-.13,0)*s2,(.34*s2,.25*s2,.33*s2),'fffdf6',None,9,6)
        rod(H+v(.66,.00,0)*s2,H+v(.77,-.05,0)*s2,.115*s2,'ef7f86',6,.06*s2)          # nose, open jaw, four fangs
        blob(H+v(.44,-.33,0)*s2,(.27*s2,.15*s2,.25*s2),'b3222c',None,8,5);blob(H+v(.38,-.45,0)*s2,(.31*s2,.11*s2,.27*s2),'fffdf6',None,8,5)
        for q in(-1,1):
            rod(H+v(.66,-.24,.17*q)*s2,H+v(.68,-.50,.16*q)*s2,.055*s2,'fff2c8',5,.008);rod(H+v(.60,-.44,.10*q)*s2,H+v(.60,-.28,.10*q)*s2,.04*s2,'fff2c8',5,.008)
            a=H+v(-.10,.36,.38*q)*s2;blob(a,(.10*s2,.20*s2,.19*s2),ink,None,8,5);blob(a+X*.05*s2,(.09*s2,.13*s2,.12*s2),'f0b9a8',None,7,4)
            e=H+v(.40,.16,.27*q)*s2;rod(e-v(.06,0,.02*q),e+v(.06,.03,.06*q)*s2,.115*s2,ink,8);rod(e+v(.05,.03,.05*q)*s2,e+v(.11,.05,.09*q)*s2,.085*s2,'5fd6ff',8);rod(e+v(.10,.05,.08*q)*s2,e+v(.135,.06,.11*q)*s2,.035*s2,ink,6)
            for kk,(y,x,L) in enumerate(((.30,.12,.34),(.10,-.02,.40),(-.10,.02,.34))):   # cheek stripes
                curve([H+v(x-.10*j,y+.015*j,q*(.50+.04*j)*(1. if y<.2 else .86))*s2 for j in range(4)],.055*s2,ink,5)
            for kk in range(3):curve([H+v(.60-.06*kk,-.12-.05*kk,.26*q)*s2,H+v(.50-.10*kk,-.14-.07*kk,.62*q)*s2],.014,ink,3)
        for kk,w in enumerate((.20,.30,.22)):curve([H+v(.34-.15*kk,.40+.07*kk-.05*abs(u),w*u)*s2 for u in(-1,0,1)],.055*s2,ink,5)   # the brow mark
        if t>=3:post(H[0]-.50*s2,0,H[1]-.30*s2,H[1]-.20*s2,.50*s2,P[6],10)
        for q in(-1,1):                                                                # forepaws on the rail
            x=nose-.55;z=q*(k(pts,x)+.08);blob((x+.20,ny-.16,z),(.34*s2,.18*s2,.20*s2),P[0],None,8,5)
            for j in(-1,0,1):rod((x+.48*s2,ny-.16,z+.10*j*s2),(x+.68*s2,ny-.28,z+.11*j*s2),.05*s2,ink,5,.008)
        for x in np.arange(-1.85,2.0,.42):                                            # the coat goes on over the deck
            for q in(-1,1):w=k(pts,x)-.06;face(ink,v(x-.07,.853,q*w),v(x+.09,.853,q*w),v(x+.07,.853,q*w*.62),v(x+.02,.853,q*w*.34),v(x-.04,.853,q*w*.62))
        sets=[[(.1,3.7)],[(.1,4.2)],[(-1.0,3.8),(.85,4.3)],[(-1.05,4.5),(.85,4.8)],[(-1.45,4.3),(.15,5.4),(1.45,4.2)]][t-1]
        for x,h in sets:mast(x,h+.25,P,.10);talons(x,h,(1.50*g+.25)*(1. if h==max(q[1] for q in sets) else .84),P,3 if t<3 or len(sets)==3 else 4);banner(v(x,h+.25,0),.4+.16*t,.12+.04*t,'e0392b','ffffff')
        c=[v(tail+.25,ty+.05,0),v(tail-.30,ty+.16,.05),v(tail-.72,ty+.55*g,.10),v(tail-.80,ty+1.15*g,.05),v(tail-.50,ty+1.60*g,0),v(tail-.12,ty+1.72*g,0)];m=5
        path=[c[i]*(1-j/m)+c[i+1]*(j/m) for i in range(5) for j in range(m)]+[c[5]]      # ringed tail, curled over the stern
        for j,(a,e) in enumerate(zip(path,path[1:])):rod(a,e,.155*(.8+.2*g),ink if j%4==0 or j>21 else P[0],8,.155*(.8+.2*g))
    elif n=='qilin':
        s2=.80+.09*t;J='1fb37c';p=v(nose-.25,ny-.05,0);neck=[p+s2*v(*q) for q in((-.45,-.30,0),(-.05,.05,0),(.02,.50,0),(.18,.88,0))]
        for i2,(a,e) in enumerate(zip(neck,neck[1:])):
            rod(a,e,(.36-.05*i2)*s2,J,8,(.32-.05*i2)*s2)
            for q in(-1,0,1):m=(a+e)/2;plume(m+v(-.12,.05,.10*q)*s2,m+v(-.48,.24,.22*q)*s2,m+v(-.72,.66,.26*q)*s2,.13*s2,[GOLD,'ffcf4a','fff0b0'],5,Z if q==0 else Y)   # mane of gold fire
            curve([a*(1-u)+e*u+v(.30-.02*i2,0,0)*s2 for u in(0,.5,1)],.07*s2,'ffe08a',5)
        H=neck[-1];blob(H+v(.12,.06,0)*s2,(.40*s2,.28*s2,.28*s2),J,'ffe08a',9,6);rod(H+v(.30,.00,0)*s2,H+v(.78,-.10,0)*s2,.20*s2,J,8,.13*s2);rod(H+v(.26,-.16,0)*s2,H+v(.66,-.27,0)*s2,.10*s2,'ffe08a',6,.07*s2)
        blob(H+v(.76,-.06,0)*s2,(.11*s2,.10*s2,.15*s2),'ffcf4a',None,7,5);eyes(H+v(.28,.12,0)*s2,.215*s2,.075*s2,'fff3a0')
        for q in(-1,1):
            A=[H+v(.02,.22,.12*q)*s2,H+v(-.16,.66,.34*q)*s2,H+v(-.10,1.12,.62*q)*s2,H+v(.18,1.52,.70*q)*s2]           # antlers
            for j,(a,e) in enumerate(zip(A,A[1:])):rod(a,e,(.105-.022*j)*s2,GOLD,7,(.085-.022*j if j<2 else .012)*s2)
            rod(A[1],A[1]+v(.36,.36,.02*q)*s2,.065*s2,'ffcf4a',6,.01);rod(A[2],A[2]+v(-.34,.34,.16*q)*s2,.06*s2,'ffcf4a',6,.01)
            if t>=3:rod(A[2],A[2]+v(.34,.10,.30*q)*s2,.05*s2,'ffcf4a',6,.01)
            plume(H+v(-.02,.12,.24*q)*s2,H+v(-.20,.20,.46*q)*s2,H+v(-.44,.16,.56*q)*s2,.09*s2,[J,'ffe08a'],4);curve([H+v(.74,-.06,.10*q)*s2,H+v(.94,-.16,.34*q)*s2,H+v(.72,-.42,.52*q)*s2],.026*s2,'fff0b0',4)
        sets=[[(.05,3.7)],[(.05,4.3)],[(-1.0,3.7),(.90,4.3)],[(-1.05,4.4),(.90,4.9)],[(-1.50,4.2),(.05,5.6),(1.50,4.2)]][t-1];top=max(q[1] for q in sets)
        for x,h in sets:
            mast(x,h+.1,P,.09);clouds(x,h,(1.55*g+.2)*(1. if h==top else .80),P,3 if h==top and t>1 else 2)
            rod((x,h+.05,0),(x,h+.34,0),.11,GOLD,6,.01);fl(x,h+.1)
        for j,(z,hh) in enumerate(((0,1.5),(-.34,1.1),(.34,1.1))):plume((tail+.15,ty+.05,z*.4),(tail-.75,ty+.25,z),(tail-.55,ty+hh*g+.1,z*1.5),.25*g,[J,GOLD,'ffe08a'],7,Z)
        for q in(-1,1):   # cloud scrolls carved along the quarter
            for j in range(3):c=v(-2.0+.34*j,ty-.06-.07*j,q*(k(pts,-2.0+.34*j)+.05));curve([c+v(.15*cos(a)*(1-a/9),.15*sin(a)*(1-a/9),0) for a in np.linspace(0,6.6,10)],.03,GOLD,4)
    elif n=='phoenix':
        R2,O2,Y2,W2='a80d22','f2402a','ffcb3c','fff6cf';s2=.78+.09*t;p=v(nose-.30,ny-.02,0)
        neck=[p+s2*v(*q) for q in((-.40,-.20,0),(.12,.10,0),(.30,.48,0),(.14,.86,0),(.26,1.18,0))]
        for i2,(a,e) in enumerate(zip(neck,neck[1:])):rod(a,e,(.31-.045*i2)*s2,['b81224','cf1426','dc2028','e62a2a'][i2],8,(.27-.045*i2)*s2)
        for j in range(5):a=neck[1]*(1-j/4)+neck[2]*(j/4);rod(a+v(.16,-.06,-.14)*s2,a+v(.16,-.06,.14)*s2,.05*s2,Y2,5)
        H=neck[-1]+v(.08,.05,0)*s2;blob(H,(.27*s2,.22*s2,.21*s2),'e62a2a',None,9,6);rod(H+v(.20,.0,0)*s2,H+v(.52,-.05,0)*s2,.125*s2,Y2,7,.07*s2);rod(H+v(.50,-.04,0)*s2,H+v(.60,-.22,0)*s2,.075*s2,Y2,6,.008)
        eyes(H+v(.12,.07,0)*s2,.17*s2,.065*s2,'fffbe0')
        for q,L in((0,1.),(-1,.8),(1,.8)):   # three-drop crest
            a=H+v(-.04,.16,.05*q)*s2;e=a+v(-.52*L,.62*L,.26*q)*s2;curve([a,a+v(-.12,.34*L,.10*q)*s2,e],.032*s2,Y2,5);blob(e,(.10*s2,.15*s2,.10*s2),O2,W2,7,5)
        m=6+t//2
        for q in(-1,1):   # the wings are the sails: three banks of flame feathers, held high
            root=lambda u:v(.95-1.75*u,1.72+.10*t+.10*u,q*(.16+.05*u));span=1.75*g+.55
            for bank,(f0,wd,cols) in enumerate(((1.,.27,[R2,R2,'cf1426','e62a2a',Y2,W2]),(.68,.26,[R2,'cf1426','e62a2a',W2]),(.38,.24,['e62a2a',Y2,W2]))):
                mm=m-bank
                for j in range(mm):
                    u=j/(mm-1);L=f0*(1.-.42*u**1.5);th=.98-.62*u;a=root(u)+v(0,.04*bank,.07*bank*q*-1)
                    out=span*1.16*L*cos(.75*u);up=span*(.86-.42*u)*L;tip=a+v((.50-1.75*u)*span*.66*L-.12,up*.86,q*out);mid=a+v((.50-1.75*u)*span*.22*L,up*1.12,q*out*.36)
                    plume(a,mid,tip,wd*(.80+.28*g),cols,8,v(0,q*out,-up*.86*1.))
            spar=[root(0)*(1-u)**2+(root(0)+v(.11*span+.06,.96*span,q*.42*span))*2*u*(1-u)+(root(0)+v(.33*span-.02,.76*span,q*1.12*span))*u*u for u in np.linspace(0,1,7)];curve(spar,.075,P[6],6)
            rod(root(0)-Y*.9,root(0)+Y*.05,.09,P[1],7);rod(root(1)-Y*.9,root(1)+Y*.02,.08,P[1],7)
        def flame(x,h,w):   # a sail cut like one tongue of fire
            def f(u,q):
                e=u*2-1;W=w*(sin(pi*min(1,.10+.90*q)**.62)**.9*.96+.02);return v(x+.12+.42*sin(pi*q)*(1-.5*e*e)+.34*e*W,h-(h-1.5)*q+.16*sin(3*pi*q)*(1-q)*e,e*W+.24*sin(2*pi*q)*(1-q))
            cloth(f,lambda u,q:W2 if abs(u-.5)<.14 and q>.45 else (Y2 if abs(u-.5)<.27 and q>.25 else (O2 if .12<u<.88 and q>.10 else R2)),9,11)
        hm=3.3+.44*t;mast(-.35,hm-.25,P,.08);flame(-.35,hm,.62*g+.22)
        if t>=4:mast(-1.85,hm*.66,P,.07);flame(-1.85,hm*.68,.50)
        for j in(-2,-1,0,1,2)[(0 if t>=3 else 1):(5 if t>=3 else 4)]:   # long tail with eyes of gold
            a=v(tail+.25,ty+.02,.10*j);e=v(tail-(1.55+.55*g-.20*abs(j)),ty+.66*g-.10*abs(j),.56*j*g);mid=v(tail-.55,ty+.95*g,.22*j);plume(a,mid,e,.22,[R2,'cf1426','e62a2a',Y2],8)
            blob(e+v(-.05,.05,0),(.33*g,.07,.25*g),Y2,None,8,5);blob(e+v(-.05,.10,0),(.20*g,.07,.15*g),'12b5b0',None,7,4)
        fl(-.35,hm-.25)
    elif n in('clock','market'):
        import ships25;ships25.dress(n,t,g,pts,P,b,nose,ny,tail,ty,y1,fl)
    if n=='iron':F.MASTS.append(-.95)
    if n not in('wood','fort'):F.stow(n,t,P)
    assert np.isfinite(geo.points).all(),n
    save('tier_%s_%d'%(n,t));return nose-tail,(.86 if n in('twins','turtle') or t==1 else T.sheer(pts,tail+.42)+.04 if n=='decoy' else y1+.02),max(-2.72,tail+.42)
if __name__=='__main__':
    for q in sys.argv[1:]: # a quick look at chosen ships, the tables stay as they are
        for t in range(1,6):ship([r[0] for r in SHIPS].index(q),t)
    if sys.argv[1:]:sys.exit()
    L=[];H=[];X2=[]
    for i in range(len(SHIPS)):
        a=[ship(i,t) for t in range(1,6)];L.append(round(float(a[4][0]),4));H.append([round(float(q[1]),3) for q in a]);X2.append(round(float(a[4][2]),3))
    print('DECK',L)
    names=[q[0] for q in SHIPS]
    open('../game/fury/fleet_data.gd','w').write('extends RefCounted\n# Written by tools/fleet20.py. Do not edit by hand.\nconst NAME='+str(names).replace("'",'"')+'\nconst BEAM='+str([q[8]*(1.10 if False else 1) for q in SHIPS])+'\n# Gun stations by number of pairs, in slot order.\nconst PORTS='+str([[F.table(q)[k] for k in(1,2,3)] for q in names])+'\nconst HELM='+str(H)+'\nconst HELM_X='+str(X2)+'\n')
