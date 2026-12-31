"""Twenty ships, five hulls each. Every ship owns one hull shape, one sail shape and one
colour block, present from tier 1. Detail comes second. fleet_view.py measures the result."""
import sys
from math import sin,cos,pi,tau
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
SHIPS=[('wood',  '9c6233','5d3519','c08a52','2f7f86','d9c79a','efe2c2','c99746', 1.00,1.0,1.0,.52,.38,.22),
 ('eagle',       '3f7fb0','1f4a73','d2ad78','f4f6f2','ffffff','f7f8f4','f2c14e',  .80,1.25,1.4,.42,.24,.42),
 ('rhino',       '6b4a3a','3b2822','a57a50','8f8a86','b9b2a8','a8542c','c9b08a', 1.18,.75,.7,.86,.80,.05),
 ('hive',        '5a3716','2a1a0c','e8b44a','ffcf3a','ffcf3a','ffc928','ffcf3a', 1.22,.85,.75,.80,.72,.20),
 ('twins',       '1f8a86','0f4d4d','d8b47c','bdfff0','dffff8','4fe0cf','ffe2a0', 1.30,1.1,1.15,.30,.12,.25),
 ('fort',        '5f3d26','33211a','a97a4c','23426f','f0e2ba','2f5590','d6a24a', 1.12,1.0,1.0,.66,.44,.24),
 ('fish',        '35b6d6','14637f','e2c48c','ff8f5a','eafcff','29c7ea','ff8f5a',  .72,.9,1.35,.25,.16,.35),
 ('iron',        '59626e','2c3139','7d868f','8d2f24','9aa3ad','4a525c','b87a3a', 1.10,1.0,.9,.80,.62,.02),
 ('corsair',     '7a1f1c','2c0f10','8a5a38','151318','c23a2a','1b191f','c23a2a', 1.00,1.05,1.05,.60,.34,.36),
 ('thunder',     '2f33a8','1c1d55','b99a78','ffd94a','ffd94a','6d5cf0','ffd94a',  .86,.95,1.1,.45,.28,.40),
 ('fire',        'a8321a','4d120b','b9743f','ffb02e','ffb02e','ff6a1c','ffb02e',  .96,1.15,1.0,.55,.40,.45),
 ('ghost',       '3b4f4c','1b2827','62726a','7dffc4','7dffc4','a9f5d2','7dffc4',  .94,1.1,.95,.50,.34,.50),
 ('demon',       '3a1a4e','1c0a2a','7d5470','ff4fae','ff4fae','c04be8','ffd0f0',  .92,.8,.9,.62,.60,.25),
 ('tide',        '2c5fb8','183468','d9c08c','ffffff','ffffff','5aa0ff','ffe08a', 1.04,1.15,1.1,.50,.36,.30),
 ('turtle',      '5c7a34','2f4419','9a8a52','c8d86a','c8d86a','dcd29a','c8a24a', 1.32,.7,.65,.86,.86,.06),
 ('admiral',     '1d3f7a','12264a','c69a62','ffffff','ffffff','ffffff','f0bd4a', 1.06,1.35,1.2,.74,.36,.34),
 ('emperor',     'b3231b','5c0f0c','c98a4a','ffcf4a','ffcf4a','d9281e','ffcf4a', 1.10,1.15,.95,.78,.52,.55),
 ('saw',         'c9d6dc','5f7a86','cdb48c','2b3f4a','ffffff','dfe9ec','8fb0bf',  .58,1.2,1.5,.30,.12,.10),
 ('decoy',       'b98a4e','6f4a22','d2a866','a3402c','e8c878','d8b06a','e8c878', 1.20,.7,.55,.96,.96,.00),
 ('storm',       '39424f','1c222b','a9a39a','4fe3f2','35c8e6','f2fbff','4fe3f2',  .98,.9,.95,.40,.40,.55)]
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
        q=[v(e[0],-.05,-e[1]*.75),v(e[0],-.05,e[1]*.75),v(e[0]+.02,e[2],e[1]),v(e[0]+.02,e[2],-e[1])];face(P[0],*q);face(P[0],*q[::-1])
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
    cloth(lambda u,w:(a*(1-u)+b*u)*(1-w)+(a*(1-u)+c*u)*w+v(0,0,.34)*sin(pi*u)*sin(pi*w*.9),lambda u,w:P[3] if u<.0 else (P[4] if w>.86 else P[5]),9,7)
    tip=a*.25+b*.75
def fan(x,h,w,P,n=7,lo=1.35,a0=-.15,alt=None):
    """Scallop shell across the beam, ribs radiating from the foot."""
    R=h-lo
    def f(u,q):
        a=pi*(a0+(1-2*a0)*u);r=R*(.12+.88*q)*(1-.07*abs(sin(n*pi*u))*q);return v(x+.25+.45*sin(pi*q*.8)*sin(pi*u),lo+r*sin(a)*1.0+.12,-r*cos(a)*w/R)
    cloth(f,lambda u,q:(P[4] if int(u*n*2)%2 else P[5]) if q<.88 else GOLD,n*2,6)
def crescent(x,h,w,P):
    def f(u,q):
        a=pi*(1.12+.76*u);r=1-(.62*q)*sin(pi*u)**.8;return v(x+.2+.3*sin(pi*u),h-.1+w*1.15*sin(a)*r+w*.1,w*cos(a)*(1-.10*q))
    cloth(f,lambda u,q:P[3] if q<.16 else P[5],14,5)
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
    """A striped rotor, round from every heading."""
    N=int(12*turns);H=h-1.2
    for k in range(N):
        for q in range(3):
            def p(i,j):a=tau*i/12;r=w*(.34+.66*(1-i/N))*(j/3);return v(x+cos(a)*r,1.25+H*i/N+.22*(1-j/3),sin(a)*r)
            c=P[4] if q==2 else P[5]
            face(c,p(k,q),p(k+1,q),p(k+1,q+1),p(k,q+1),wind=19)
def kite(x,h,w,P):
    def f(u,q):
        s=u*2-1;W=w*(1-abs(q-.40)/.62 if q>.40 else q/.40*.98+.02);return v(x+.15+.55*sin(pi*q)*(1-.5*s*s)+.5*s*W,h-(h-1.2)*q,s*W)
    cloth(f,lambda u,q:P[3] if abs(u-.5)<.12 or q>.88 else P[5],10,9);curve([f(0,q) for q in np.linspace(0,1,10)],.03,P[4]);curve([f(1,q) for q in np.linspace(0,1,10)],.03,P[4])
def claw(x,h,L,P,z=0):
    a=v(x+.95,1.25,z)
    up=lambda u:a+v(-L*.55*u,(h-1.1)*u**.8,.05);dn=lambda u:a+v(-L*1.35*u,(h-1.2)*.55*u**1.7,L*.32*u)
    def f(u,q):
        e=.80+.20*(2*q-1)**2;return up(u*e)*(1-q)+dn(u*e)*q+v(0,0,.25)*sin(pi*q)*u
    cloth(f,lambda u,q:P[4] if u>.86 else P[5],9,6);curve([up(u) for u in np.linspace(0,1,7)],.055,P[1]);curve([dn(u) for u in np.linspace(0,1,7)],.055,P[1])
def blade(x,h,L,P):
    a,b,c=v(x+.55,1.2,0),v(x-.35,h+.9,.1),v(x-L,1.5,L*.35)
    cloth(lambda u,q:(b*(1-q)+a*q)*(1-u)+(b*(1-q)+c*q)*u+v(-.32,0,.2)*sin(pi*u)*sin(pi*q),lambda u,q:P[3] if u>.80 else P[5],6,9);rod(a,b,.055,P[1],7,.02)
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
def dragon(p,s,c,h,up=1.):
    """Neck, head and horns. Big enough to read at forty pixels."""
    p=np.array(p,float);neck=[p+s*v(*q) for q in((-.5,-.35,0),(-.1,.05,0),(.05,.55*up,0),(.05,1.0*up,0),(.35,1.3*up,0))]
    for i,(a,b) in enumerate(zip(neck,neck[1:])):rod(a,b,.30*s*(1-.1*i),c,7,.27*s*(1-.1*i));rod((a+b)/2-X*.2*s,(a+b)/2-v(.45,-.14,0)*s,.10*s,h,5,.01)
    a=neck[-1];rod(a-X*.15*s,a+v(.75,-.08,0)*s,.27*s,c,7,.13*s);rod(a+v(.1,-.2,0)*s,a+v(.62,-.36,0)*s,.13*s,h,6,.07*s)
    for k in(-1,1):rod(a+v(-.05,.15,.14*k)*s,a+v(-.75,.62,.34*k)*s,.09*s,h,5,.012);rod(a+v(.18,.13,.17*k)*s,a+v(.24,.17,.25*k)*s,.075*s,'fff3a0',6)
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
        geo.points.clear();geo.colors.clear();T.PAL[n]=P;keep=T.save;T.save=lambda *_:None;T.build(n,t);T.save=keep
        if n=='fort':
            for q in range(len(geo.points)):
                p=geo.points[q]
                if p[1]<1.05:geo.points[q]=p*v(1,1,1.10)
    elif n=='eagle':
        tip=sprit(1.2,.3);hs=[[3.9],[4.4],[3.6,4.9],[4.0,5.3],[4.3,5.7]][t-1];xs=[.2] if len(hs)<2 else [-1.45,.75]
        for x,h in zip(xs,hs):mast(x,h,P,.08);lateen(x,h,2.5*g+.6 if len(hs)>1 else 3.0*g+.8,P);fl(x,h+.1)
        for q in(-1,1):  # folded wings along the quarters
            for j in range(2+t):a=v(-.9-.30*j,.72,q*b*1.0);e=a+v(-1.0-.12*j,.55+.16*j,q*(.75-.07*j)*g);face(P[4] if j%2 else GOLD,a,a-X*.34,e-X*.25,e);face(P[4] if j%2 else GOLD,e,e-X*.25,a-X*.34,a)
        rod((nose-.2,ny-.1,0),(nose+.35,ny+.02,0),.17,GOLD,6,.02)
    elif n=='rhino':
        L=[.9,1.2,1.5,1.8,2.1][t-1]
        a=v(nose-.3,.75,0);m=a+v(L*.55,.22,0);e=a+v(L,.95*L*.62,0);rod(a,m,.42*g+.06,'cfc8bb',8,.27*g);rod(m,e,.27*g,'e8e2d4',8,.015)
        for j in range(t):rod(a+(m-a)*(.15+.18*j),a+(m-a)*(.15+.18*j)+X*.09,.44*g+.05-.03*j,IRON,8)
        rod(v(nose-.35,ny+.05,0),v(nose-.05,ny+.55*g,0),.18,'e8e2d4',7,.01)
        for x in([.0] if t<3 else [-.95,.75]):h=3.0*g+.5;mast(x,h+.2,P,.12);square(x,h,1.55,1.45*g+.25,P);fl(x,h+.2)
        for q in(-1,1):
            for j in range(2+t):x=-1.6+.58*j;box((x,.52,q*(k(pts,x)+.05)),(.46,.44,.09),'77726e');rod((x,.45,q*(k(pts,x)+.09)),(x,.45,q*(k(pts,x)+.17)),.09,'c9c2b6',6,.02)
    elif n=='hive':
        for j in range(3+t):  # the skep
            r=[.62,.74,.74,.66,.52,.36,.2,.1][j]*(.80+.05*t);y=y1+.02+.20*j;post(tail+.62,0,y,y+.21,r,P[4] if j%2==0 else P[1],10,r*.96)
        rod((tail-.05,y1+.35,0),(tail+.12,y1+.35,0),.17,'2a1c12',8)
        for x,h in([(.4,3.5)],[(.4,3.9)],[(-.55,3.7),(1.15,3.9)],[(-.55,4.3),(1.2,4.2)],[(-.55,4.8),(1.25,4.6)])[t-1]:mast(x,h+.25,P,.1);barrelsail(x,h,1.45*g,P,3+t//3);fl(x,h+.25)
        for q in(-1,1):
            if t>=2:
                p=v(-1.0,.55,q*(k(pts,-1)+.22));rod(p-X*.34,p+X*.34,.17,P[4],7,.05);rod(p-X*.1,p+X*.02,.18,'2a1c12',7)
        for q in(-1,1):rod((nose-.15,ny+.05,.25*q),(nose+.55,ny+.65,.5*q),.035,'2a1c12',5);rod((nose+.5,ny+.62,.48*q),(nose+.6,ny+.7,.52*q),.08,P[4],6)
    elif n=='twins':
        h=[3.4,4.0,4.4,4.8,5.3][t-1]
        for x in([.2] if t<3 else [-.9,1.0]):mast(x,h-(.5 if x>0 and t>2 else 0),P,.09);claw(x,h-(.5 if x>0 and t>2 else 0),2.2*g+.2,P)
        for q in(-1,1):
            z=.98*q;curve([v(nose-.2,ny,z),v(nose+.3,ny+.35,z),v(nose+.35,ny+.85*g,z),v(nose+.05,ny+1.0*g,z)],.09,P[4],6);curve([v(tail+.1,ty,z),v(tail-.3,ty+.4,z),v(tail-.15,ty+.9*g,z)],.08,P[4],6)
        if t>=3:box((-1.5,1.10,0),(.7,.48,1.0),P[0]);box((-1.5,1.38,0),(.85,.07,1.15),P[4])
    elif n=='fish':
        h=[3.6,4.1,4.5,4.9,5.3][t-1];mast(.1,h+.1,P,.07);kite(.1,h,1.75*g+.2,P);fl(.1,h+.1)
        for q in(-1,1):  # flying-fish wings and a forked tail
            a=v(.95,.80,q*b*.95);e=a+v(-1.0,.42,q*(1.0+.95*g));m=a+v(-1.75,.02,0)
            for w in((a,e,m),(m,e,a)):face(P[4],*w)
            for j in range(4):c=a+(m-a)*(j/4);rod(c,e*(.95)+c*.05,.03,P[3],4,.012)
            w=[v(tail+.35,ty,0),v(tail-.75*g,ty+.95*g,q*.62*g),v(tail-.15,ty+.35,0)];face(P[3],*w);face(P[3],*w[::-1])
        rod((nose-.3,ny-.05,0),(nose+.55,ny+.12,0),.14,P[3],7,.01)
    elif n=='iron':
        r=[.62,.74,.84,.92,1.0][t-1]
        for q in(-1,1):
            c=v(-.35 if False else -1.75,.72,q*(k(pts,-1.75)+.12));w=.30
            for j in range(10):
                a=tau*j/10;d=v(cos(a),sin(a),0)*r;rod(c,c+d,.04,'b87a3a',5);box(c+d*.92+Z*q*w*.5,(.16,.16,w),'8d2f24')
            for z in(0,w):curve([c+Z*q*z+v(cos(a),sin(a),0)*r for a in np.linspace(0,tau,15)],.05,'c0843f',5)
            rod(c,c+Z*q*(w+.08),.17,'d79a50',8)
        for x,h in([(-.75,2.5)],[(-.75,2.9)],[(-.9,3.1),(-.3,3.1)],[(-.95,3.4),(-.3,3.4)],[(-1.1,3.7),(-.5,3.9),(.1,3.7)])[t-1]:
            post(x,0,.85,h,.20,'2c3139',9,.17);post(x,0,h-.35,h-.12,.215,'8d2f24',9);post(x,0,h,h+.12,.25,'b87a3a',9)
        if t>=2:mast(1.35,2.5+.25*t,P,.09);square(1.35,2.4+.25*t,1.45,.85*g+.1,P)
        for q in(-1,1):
            for x in np.linspace(-1.1,1.9,4+t):box((x,.56,q*(k(pts,x)+.03)),(.46,.46,.05),'69727d');rod((x-.17,.70,q*(k(pts,x)+.05)),(x-.17,.70,q*(k(pts,x)+.08)),.03,'c4ccd4',5)
        w=[v(nose-.3,-.05,-.7),v(nose+.55,.18,0),v(nose-.3,-.05,.7)];tp=v(nose-.1,ny,0);face('59626e',w[0],w[1],tp);face('59626e',w[1],w[2],tp)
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
        h=[4.4,5.0,5.6,6.1,6.7][t-1];tip=sprit(.9,.6);mast(.15,h+.2,P,.10);bolt(.15,h,1.30*g+.15,P,[2,2,3,3,4][t-1])
        rod((.15,h+.2,0),(.15,h+.75,0),.03,GOLD,6);curve([v(.15+.17*cos(a),h+.85+.17*sin(a),0) for a in np.linspace(0,tau,9)],.05,GOLD);rod((.15,h+.70,0),(.15,h+1.0,0),.13,P[4],7,.02)
        if t>=3:mast(-1.7,h*.62,P,.08);bolt(-1.7,h*.60,.85*g,P,2)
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
        for q in(-1,1):  # horns wider than the hull
            h=[v(nose-.45,ny+.0,q*.30),v(nose-.1,ny+.25,q*.95*g),v(nose+.45*g,ny+.75*g,q*1.25*g),v(nose+1.15*g,ny+1.0*g,q*.85*g)]
            for j,(a,c) in enumerate(zip(h,h[1:])):rod(a,c,.21-.05*j,'f0dcc8' if j else P[3],7,.15-.06*j)
        rod((nose-.25,ny+.05,0),(nose+.25,ny+.1,0),.30,P[0],8,.18)
        for q in(-1,1):rod((nose+.15,ny+.18,.13*q),(nose+.24,ny+.2,.15*q),.07,'ffe14a',6)
        for x,h in([(.1,3.5)],[(.1,4.1)],[(-.9,3.7),(.95,4.3)],[(-.95,4.2),(1.0,4.8)],[(-1.5,4.0),(.0,5.2),(1.5,4.1)])[t-1]:mast(x,h+.3,P,.09);crescent(x,h,1.55*g+.1,P)
        curve([v(tail+.15,ty,0),v(tail-.5,ty+.1,0),v(tail-.7,ty+.7*g,0)],.09,P[0],6);rod((tail-.68,ty+.65*g,0),(tail-.75,ty+1.15*g,0),.19,P[3],4,.01)
    elif n=='tide':
        h=[3.5,4.0,4.5,5.0,5.5][t-1];mast(-.15,h*.95,P,.10);fan(-.15,h,1.95*g+.25,P,[5,5,7,7,9][t-1])
        a=v(nose-.4,ny+.05,0);e=a+v(1.0+.5*g,.55,0);rod(a,e,.07,GOLD,7)
        for q in(-1,0,1):c=e-X*.35+Z*.26*q;rod(e-X*.35,c,.05,GOLD,5);rod(c,c+v(.62 if q==0 else .45,.22,0)*(.7+.4*g),.075,GOLD,5,.01)
        if t>=3:fan(-2.05,y1+1.55*g,.95,P,5,y1+.1)
        for q in(-1,1):curve([v(-1.6+.4*j,.50+.10*(j%2),q*(k(pts,-1.6+.4*j)+.05)) for j in range(9)],.07,'ffffff',5)
    elif n=='turtle':
        R=[.92,1.0,1.08,1.14,1.2][t-1];cx=-.25
        D=lambda a,q:v(cx+1.95*cos(a)*sin(q)*(.86+.05*t),.98+1.05*R*cos(q),1.02*sin(a)*sin(q))
        for i2 in range(10):
            a,c=tau*i2/10,tau*(i2+1)/10
            for j in range(3):
                q,w=pi*.5*j/3,pi*.5*(j+1)/3;mid=(D(a,q)+D(c,q)+D(c,w)+D(a,w))/4;cen=(mid-v(cx,.9,0))*1.09+v(cx,.9,0);col=['4f8a3a','6da646','3f6f33'][(i2+j)%3]
                for A,B in((D(a,q),D(a,w)),(D(a,w),D(c,w)),(D(c,w),D(c,q)),(D(c,q),D(a,q))):
                    if np.linalg.norm(A-B)>1e-3:face(col,A,B,cen)
                curve([D(a,q),D(a,w)],.04,P[3],4)
        rod((nose-.3,.9,0),(nose+.35,1.25,0),.24,'7c9a44',7,.22);rod((nose+.25,1.25,0),(nose+.85,1.30,0),.30*g+.05,'8fb050',8,.16)
        for q in(-1,1):
            rod((nose+.62,1.42,.14*q),(nose+.7,1.45,.17*q),.06,'151318',6)
            for x,d in((1.25,.55),(-1.75,-.55)):a=v(x,.45,q*b*.9);e=a+v(d,-.18,q*.95*g);w=a-X*.55;face('7c9a44',a,e,w);face('7c9a44',w,e,a)
        rod((tail+.1,.8,0),(tail-.55,.95,0),.14,'7c9a44',6,.01)
        if t>=2:mast(1.55,2.4+.3*t,P,.08);junk(1.55,2.3+.3*t,.75*g,P,3)
        if t>=4:
            for j in range(5):p=D(0,0)+X*(-1.1+.55*j);rod(D(0 if j>2 else pi,abs(j-2)*.38),D(0 if j>2 else pi,abs(j-2)*.38)+Y*.38,.12,GOLD,5,.01)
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
    elif n=='emperor':
        dragon((nose-.05,ny+.0,0),.62+.12*t,GOLD,'d9281e',.85);sets=[[(.2,3.8)],[(-.8,3.3),(.9,4.1)],[(-.9,4.0),(.95,4.8)],[(-1.5,3.9),(.1,5.3),(1.55,4.1)],[(-1.55,4.6),(.1,6.0),(1.65,4.7)]][t-1]
        for x,h in sets:mast(x,h+.35,P,.10);junk(x,h,1.20*g*(1.12 if h>5 else .95)+.2,P,4 if t<4 else 6);fl(x,h+.35)
        for q in(-1,1):curve([v(tail+.7,y1,q*.7*b),v(tail-.1,y1+.25,q*.75*b),v(tail-.45,y1+.85*g,q*.7*b)],.11,GOLD,6)
        if t>=3:
            for j in range(1+(t>4)):
                y=y1+.05+.62*j;w=.78-.16*j;box((tail+.62,y+.2,0),(.9*w+.2,.40,1.5*w),P[0]);
                for q in(-1,1):f=[v(tail+.0,y+.42,q*1.05*w),v(tail+1.25,y+.42,q*1.05*w),v(tail+1.0,y+.70,0),v(tail+.25,y+.70,0)];face(P[4],*f);face(P[4],*f[::-1])
    elif n=='saw':
        L=[1.0,1.4,1.8,2.2,2.6][t-1];a=v(nose-.35,.62,0);e=a+v(L+.35,.18,0);rod(a,e,.13,'e8f0f3',5,.03)
        for q in(-1,1):
            for j in range(3+t):c=a+(e-a)*((j+1.2)/(4.6+t));w=[c-X*.13,c+X*.13,c+v(.10,0,q*(.42-.03*j))];face('b9cbd3',*w);face('b9cbd3',*w[::-1])
        h=[3.8,4.4,4.9,5.4,5.9][t-1];mast(.0,h*.9,P,.07);blade(.0,h,1.9*g+.4,P)
        if t>=4:mast(-1.75,h*.6,P,.06);blade(-1.75,h*.58,1.1,P)
        w=[v(tail+.6,ty+.05,0),v(tail-.35,ty+.95*g,0),v(tail+.0,ty+.05,0)];face(P[3],*w);face(P[3],*w[::-1])
    elif n=='decoy':
        h=1.0+.12*t;cx=-1.55;box((cx,.86+h*.3,0),(1.25,h*.62,1.55),'9a6a34');
        for q in(-1,1):  # thatch
            for j in range(9+t):x=cx-.85+1.7*j/(8+t);rod((x,.95+h*1.15,0),(x,.80+h*.55,q*1.15),.12,['e8c878','d2a94e','c2933a'][j%3],5,.09)
        rod((cx-.9,.98+h*1.15,0),(cx+.9,.98+h*1.15,0),.10,'c2933a',6)
        H=[2.9,3.3,3.7,4.1,4.5][t-1];mast(.45,H+.1,P,.10)
        def f(u,q):return v(.55+.35*sin(pi*q),H-(H-1.35)*q,(u*2-1)*(1.35*g+.15))
        cs=['d8b06a','a3402c','8a9a5a','e8d8a8','6f8fa0'];cloth(f,lambda u,q:cs[(int(u*4)*3+int(q*3)*2)%5],8,6)
        y=.85;x=1.75 if t<3 else 1.95;rod((x,y,0),(x,y+1.5,0),.05,P[1]);rod((x,y+1.05,-.62),(x,y+1.05,.62),.10,'a3402c',6);rod((x,y+.55,0),(x,y+1.2,0),.20,'a3402c',7,.15);rod((x,y+1.2,0),(x,y+1.5,0),.17,'e8c878',7);rod((x,y+1.48,0),(x,y+1.54,0),.36,'c2933a',9);rod((x,y+1.54,0),(x,y+1.85,0),.19,'c2933a',7,.03)
        if t>=4:
            for q in(-1,1):cask(.9,.75*q*b,1.3)
    elif n=='storm':
        h=[3.6,4.1,4.7,5.2,5.8][t-1]
        mast(.1,h+.1,P,.09);spiral(.1,h,1.55*g+.2,P,[2,2.3,2.6,3,3.5][t-1])
        if t>=4:
            for x in(-1.75,1.85):mast(x,h*.52,P,.07);spiral(x,h*.5,.68,P,2)
        for q in(-1,1):curve([v(nose-.4+.30*u*cos(2.6*u)*1.6,ny+.15+.5*u,q*(.16+.42*sin(2.6*u)*.8)) for u in np.linspace(0,1.3,9)],.06,P[4],5)
    if n=='iron':F.MASTS.extend([[-.75],[-.75],[-.9,-.3],[-.95,-.3],[-1.1,-.5,.1]][t-1]+[-.0])
    if n not in('wood','fort'):F.stow(n,t,P)
    assert np.isfinite(geo.points).all(),n
    save('tier_%s_%d'%(n,t));return nose-tail,(.86 if n in('twins','turtle') or t==1 else y1+.02),max(-2.72,tail+.42)
if __name__=='__main__':
    L=[];H=[];X2=[]
    for i in range(20):
        a=[ship(i,t) for t in range(1,6)];L.append(round(float(a[4][0]),4));H.append([round(float(q[1]),3) for q in a]);X2.append(round(float(a[4][2]),3))
    print('DECK',L)
    names=[q[0] for q in SHIPS]
    open('../game/fury/fleet_data.gd','w').write('extends RefCounted\n# Written by tools/fleet20.py. Do not edit by hand.\nconst NAME='+str(names).replace("'",'"')+'\nconst BEAM='+str([q[8]*(1.10 if False else 1) for q in SHIPS])+'\n# Gun stations by number of pairs, in slot order.\nconst PORTS='+str([[F.table(q)[k] for k in(1,2,3)] for q in names])+'\nconst HELM='+str(H)+'\nconst HELM_X='+str(X2)+'\n')
