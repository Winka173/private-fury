"""One hull per tier. A tier 1 boat is a different, humbler boat, not a shrunken flagship.
The gun deck between x=-1.6 and 1.6 never moves, so battery.gd stays valid."""
import sys
from math import sin,cos,pi,tau
import numpy as np
import geometry as geo
from geometry import v,box,rod,post,face,cable,banner,curve,save,rgb,X,Y,Z
_curve=curve
def curve(p,*a,**k):
    p=[np.asarray(q,float) for q in p];o=[p[0]]
    for q in p[1:]:
        if np.linalg.norm(q-o[-1])>1e-4:o.append(q)
    if len(o)>1:_curve(o,*a,**k)
rng=np.random.default_rng(7)
def jit(c,a=.05):return rgb(c)*(1+rng.uniform(-a,a))
IRON,ROPE,INK='2b2f38','b08a55','1b1a20'
#            plank    dark     deck     accent   band     canvas   trim
PAL={'wood':('9c6233','5d3519','c08a52','2f7f86','d9c79a','efe2c2','c99746'),
     'fort':('6d4427','3a2417','a97a4c','23426f','e6d6ae','e9dfc8','d6a24a')}
MID=[(-1.77,1.005,.0),(-1.34,1.04,.0),(-.62,1.064,.0),(0,1.06,.0),(.87,1.02,.0),(1.54,.932,.0)]
def plan(t,kind):
    """x, half beam, sheer height. Lower tiers have a flat sheer and little freeboard."""
    f=1.10 if kind=='fort' else 1.
    lift=[.05,.12,.18,.24,.30][t-1]; bow=[.14,.20,.27,.34,.42][t-1]
    tr=[.50,.55,.62,.68,.74][t-1]*f
    pts=[(-3.02,tr,.84+lift),(-2.75,tr+.15,.84+lift*.8),(-2.4,min(1.0,tr+.29),.83+lift*.5),(-2.08,.97,.82+lift*.2)]
    pts+=[(x,b,.81) for x,b,_ in MID]
    pts+=[(2.05,.80*f**.5,.83+bow*.12),(2.46,.61*f**.5,.86+bow*.33),(2.8,.38*f**.5,.90+bow*.6),(3.05,.18,.95+bow*.85),(3.2,.02,1.0+bow)]
    return pts
def hull(t,kind,P):
    plank,dark,deck,accent,band,_,trim=P; pts=plan(t,kind)
    def ring(k,w):return [v(x*(.87+.13*k),k*y,z*w) for x,z,y in pts]
    # Broad clinker strakes: each one steps out, so the hull reads as planks from far away.
    rows=[(.10,.80,dark),(.24,.90,plank),(.38,.955,plank),(.52,.985,plank),(.66,1.0,plank),(.80,1.01,plank),(1.0,1.012,dark if t<2 else accent)]
    if kind=='fort' and t>=3:rows[4]=(.66,1.0,band)
    if kind=='fort' and t>=5:rows[2]=(.38,.955,band)
    prev=ring(-.10,.62)
    for i,(k,w,c) in enumerate(rows):
        cur=ring(k,w)
        for s in(-1,1):
            q=v(1,1,s)
            for j in range(len(cur)-1):
                a,b=prev[j]*q,prev[j+1]*q
                face(jit(c,.07 if t<3 else .035),a,b,cur[j+1]*q,cur[j]*q)
        face(jit(c),prev[0],prev[0]*v(1,1,-1),cur[0]*v(1,1,-1),cur[0])
        # lip under the next strake
        nxt=ring(k,w+.018)
        for s in(-1,1):
            q=v(1,1,s)
            for j in range(len(cur)-1):face(jit(dark),cur[j]*q,cur[j+1]*q,nxt[j+1]*q,nxt[j]*q)
        prev=nxt
    top=ring(1.,1.01)
    for a,b in zip(top,top[1:]):
        for k in range(-5,5):
            p=lambda q,u:q*v(1,1,u/5.)
            face(jit(deck,.09),p(a,k),p(a,k+.93),p(b,k+.93),p(b,k));face(dark,p(a,k+.93),p(a,k+1),p(b,k+1),p(b,k+.93))
    # Rail: one bare plank low down, a proper bulwark later on.
    h=[.09,.13,.18,.20,.22][t-1]
    for s in(-1,1):
        line=[q*v(1,1,s) for q in top]
        curve([q+Y*h for q in line],.036 if t<4 else .042,plank if t<3 else dark)
        for j in range(len(line)-1):
            for u in((0,) if t<3 else (0,.5)):
                q=line[j]*(1-u)+line[j+1]*u;rod(q,q+Y*h,.026,dark,5)
        if t>=3:
            for a,b in zip(line,line[1:]):face(jit(accent,.04),a+Y*.015,b+Y*.015,b+Y*(h*.72),a+Y*(h*.72));face(jit(plank),b+Y*.015-Z*s*.02,a+Y*.015-Z*s*.02,a+Y*(h*.72)-Z*s*.02,b+Y*(h*.72)-Z*s*.02)
        if t>=4:curve([q-Y*.05 for q in line],.022,trim)
    # stem post, keel shoe
    F.side(kind,t,pts,P)
    b=pts[-1];curve([v(2.72,-.1,0),v(3.0,.35,0),v(3.17,.8,0),v(3.24,b[2]+.16,0)],.062,dark,6)
    return pts
def half(pts,x):return np.interp(x,[p[0] for p in pts],[p[1] for p in pts])
def sheer(pts,x):return np.interp(x,[p[0] for p in pts],[p[2] for p in pts])
def ports(t,kind,pts,P):
    """Real count of openings: a boat with one gun a side shows one port."""
    n={'wood':[1,1,2,2,3],'fort':[1,2,3,4,5]}[kind][t-1]
    order=[-.372,.114,-.858,.60,-1.344][:n]
    for x in order:
        for s in(-1,1):
            z=s*(half(pts,x)+.012)
            box((x,.50,z),(.30,.24,.05),INK)
            for a,b in(((0,.135),(.36,.04)),((0,-.135),(.36,.04)),((.17,0),(.04,.3)),((-.17,0),(.04,.3))):box((x+a[0],.50+a[1],z+s*.02),(b[0],b[1],.05),P[1])
            if t>=2:
                p=v(x,.65,z+s*.03);face('a5342a',p-X*.15,p+X*.15,p+X*.15+Y*.17+Z*s*.17,p-X*.15+Y*.17+Z*s*.17);face(P[3],p+X*.15+Y*.01,p-X*.15+Y*.01,p-X*.15+Y*.18+Z*s*.17,p+X*.15+Y*.18+Z*s*.17)
def raised(pts,x0,x1,h,P,t,rail=True,inset=.0,base=None,win=False):
    """Deck step that follows the hull outline: quarterdeck, forecastle or poop."""
    plank,dark,deck,accent,band,_,trim=P
    xs=np.linspace(x0,x1,7); o=[]
    for x in xs:
        y=(sheer(pts,x) if base is None else base)
        o.append((x,half(pts,x)*(1-inset),y))
    y1=max(q[2] for q in o)+h
    for s in(-1,1):
        for (x,z,y),(X2,z2,yy) in zip(o,o[1:]):
            face(jit(accent if t>2 else plank,.05),v(x,y,z*s),v(X2,yy,z2*s),v(X2,y1,z2*s),v(x,y1,z*s));face(jit(plank),v(X2,yy,z2*s),v(x,y,z*s),v(x,y1,z*s),v(X2,y1,z2*s))
        curve([v(x,y1,z*s*1.01) for x,z,_ in o],.036,trim if t>3 else dark)
        if rail:
            curve([v(x,y1+.2,z*s*.98) for x,z,_ in o],.03,dark)
            for x,z,_ in o:rod((x,y1,z*s*.98),(x,y1+.2,z*s*.98),.022,plank,5)
    for x,z,y,fw in((o[0][0],o[0][1],o[0][2],-1),(o[-1][0],o[-1][1],o[-1][2],1)):
        q=[v(x,y,-z),v(x,y,z),v(x,y1,z),v(x,y1,-z)];face(jit(plank),*q);face(jit(plank),*q[::-1])
    for (x,z,_),(X2,z2,_) in zip(o,o[1:]):
        for k in range(-5,5):face(jit(deck,.09),v(x,y1,z*k/5),v(x,y1,z*(k+.95)/5),v(X2,y1,z2*(k+.95)/5),v(X2,y1,z2*k/5))
    if win:
        x,z,y=o[0];n=5 if t>4 else 3
        for k in range(n):
            q=(k-(n-1)/2)*z*1.55/n
            box((x-.02,y+h*.52,q),(.05,h*.66,z*1.15/n),dark);box((x-.05,y+h*.52,q),(.03,h*.5,z*.8/n),'ffcf73');box((x-.07,y+h*.52,q),(.02,h*.5,.018),dark)
        curve([v(x-.05,y1+.02,-z),v(x-.09,y1+.09,0),v(x-.05,y1+.02,z)],.04,trim if t>3 else dark)
    return y1
def steps(x,y0,y1,z,P):
    n=max(2,int((y1-y0)/.11))
    for i in range(n):box((x+.09*(n-i),y0+(y1-y0)*(i+.5)/n,z),(.10,.05,.36),P[2])
def canvas(fn,P,patch=False,nu=8,nv=8,stripe=None):
    c=P[5];g=[[fn(i/nu,j/nv) for i in range(nu+1)] for j in range(nv+1)]
    for j in range(nv):
        for i in range(nu):
            k=rgb(c)*(1.0-.10*(i%2)+.04*sin(j))
            if stripe and i in stripe:k=rgb(P[3])
            if patch and (i,j) in((2,4),(3,4),(2,5),(3,5)):k=rgb('b98b55')
            if patch and (i,j) in((5,2),):k=rgb('9d8f74')
            face(k,g[j][i],g[j+1][i],g[j+1][i+1],g[j][i+1],wind=19)
    curve(g[0],.012,ROPE,4);curve(g[-1],.014,ROPE,4);curve([r[0] for r in g],.012,ROPE,4);curve([r[-1] for r in g],.012,ROPE,4)
def mast(x,h,P,r=.08,top=False,lo=.8):
    F.MASTS.append(x)
    post(x,0,lo,h,r,P[1],8,r*.5)
    for y in np.arange(lo+.5,h-.4,.9):post(x,0,y,y+.06,r*1.12,ROPE,8)
    if top:post(x,0,h*.70,h*.70+.05,.27,P[1],9);curve([v(x+.27*cos(a),h*.70+.2,.27*sin(a)) for a in np.linspace(0,tau,10)],.018,P[0])
import fitout as F
shroud=F.shroud
def gaff(x,h,L,P,swing=.42,patch=False,stripe=None):
    dz=sin(swing);dx=cos(swing);lo=1.5
    thr,peak=v(x-.05,h-.95,0),v(x-L*.70*dx,h+.05,L*.62*dz);tack,clew=v(x-.05,lo,0),v(x-L*dx,lo+.10,L*dz)
    rod(v(x-.02,lo-.05,0),clew+(clew-tack)*.05-Y*.05,.045,P[0],7);rod(thr,peak+(peak-thr)*.07,.042,P[0],7)
    def f(u,w):
        a=thr*(1-u)+peak*u;b=tack*(1-u)+clew*u;q=a*(1-w)+b*w
        return q+v(.05,0,.30)*sin(pi*u)*sin(pi*min(1,w*.9+.08))
    canvas(f,P,patch,stripe=stripe)
    cable(v(x,h+.25,0),peak,.02,.012,INK,3);cable(clew,v(x-L*.75,.95,L*dz*.6),.05,.012,INK,3)
def tri(a,b,c,P,belly=.22):
    a,b,c=map(np.array,(a,b,c))
    def f(u,w):
        l=a*(1-w)+b*w;r=a*(1-w)+c*w;return l*(1-u)+r*u+Z*belly*sin(pi*u)*sin(pi*w*.9)
    canvas(f,P,nu=5,nv=7);cable(a,b,0,.012,INK,2)
def square(x,top,bot,w,P,stripe=None,brace=.45):
    def f(u,j):
        z=(u*2-1)*w*(.88+.12*j);return v(x+.10+.42*sin(pi*(.12+j*.8))*(1-.4*(u*2-1)**2)+brace*z*.55,top-(top-bot)*j+.10*j*(1-(u*2-1)**2),z)
    a,b=f(-.06,0),f(1.06,0);rod(a,b,.040,P[1],7);canvas(f,P,nu=8,nv=6,stripe=stripe)
    for u in(0,1):cable(f(u,1),v(x-.3,.95,(u*2-1)*.85),.03,.011,INK,3);cable(f(u,0),v(x,top+.35,0),0,.011,INK,2)
def cask(x,z,s=1.):
    y=.82
    for a,b,c in((0,.09,.105),(.09,.24,.125),(.24,.33,.105)):post(x,z,y+a*s,y+b*s,c*s,'8a5a2e',8)
    for a in(.06,.25):post(x,z,y+a*s,y+a*s+.025,.13*s,IRON,8)
def crate(x,z,s=.26,y=.82,r=0):
    box((x,y+s/2,z),(s,s,s),'b17a42')
    for d in(-1,1):box((x,y+s/2+d*s*.42,z),(s*1.06,s*.13,s*1.06),'7e4f27')
def coil(x,z,y=.84):
    for k in range(3):curve([v(x+(.15-.02*k)*cos(a),y+.035*k,z+(.15-.02*k)*sin(a)) for a in np.linspace(0,tau,11)],.022,ROPE,4)
def grate(x):
    box((x,.85,0),(.56,.07,.62),'5b361c')
    for i in range(-2,3):box((x+i*.10,.895,0),(.03,.02,.54),'c08a52');box((x,.897,i*.11),(.48,.02,.03),'c08a52')
def lantern(p,P):
    p=np.array(p);rod(p,p+Y*.08,.07,P[6],6);rod(p+Y*.08,p+Y*.26,.058,'ffd978',6);rod(p+Y*.26,p+Y*.35,.08,P[1],6,.02)
def dinghy(x,P):
    """The ship's boat, lashed down on chocks with its oars inside."""
    st=[(-.62,.17),(-.35,.235),(0,.25),(.32,.215),(.56,.12),(.70,.0)];y=.93
    for q in(-.34,.34):box((x+q,y-.04,0),(.09,.10,.44),'4a2e1b')
    for s in(-1,1):
        for (a,b),(c,d) in zip(st,st[1:]):
            for k,(y0,y1,w0,w1) in enumerate(((0,.11,.55,.85),(.11,.21,.85,1.))):
                q=[v(x+a,y+y0,s*b*w0),v(x+c,y+y0,s*d*w0),v(x+c,y+y1,s*d*w1),v(x+a,y+y1,s*b*w1)];col=['c8854a','e6dcc4'][k];face(jit(col),*q);face(jit('a86c3a'),*q[::-1])
        curve([v(x+a,y+.215,s*b) for a,b in st],.022,'6b3f20',5)
    for (a,b),(c,d) in zip(st,st[1:]):face('8a5630',v(x+a,y+.03,-b*.6),v(x+a,y+.03,b*.6),v(x+c,y+.03,d*.6),v(x+c,y+.03,-d*.6))
    q=[v(x-.62,y,-.09),v(x-.62,y,.09),v(x-.62,y+.21,.17),v(x-.62,y+.21,-.17)];face('c8854a',*q);face('a86c3a',*q[::-1])
    for q in(-.36,-.02,.28):box((x+q,y+.16,0),(.10,.025,.40),'d9ab6d')
    for s in(-1,1):rod((x-.52,y+.20,.06*s),(x+.42,y+.21,.05*s),.018,'f0d9a8',4);cable((x+.1*s,y+.23,-.26),(x+.1*s,y+.23,.26),-.03,.012,ROPE,3)
def wheel(x,y,P):
    post(x,0,y-.3,y,.05,P[1]);p=v(x-.06,y,0)
    for a in range(8):d=Y*cos(a*tau/8)+Z*sin(a*tau/8);rod(p,p+d*.27,.016,P[0],4)
    curve([p+.2*(Y*cos(a)+Z*sin(a)) for a in np.linspace(0,tau,13)],.024,P[1])
def build(kind,t):
    P=PAL[kind];fort=kind=='fort';geo.R.seed(3);F.begin(kind,t)
    pts=hull(t,kind,P);nose=pts[-1][2]
    # bowsprit, longest in proportion on small boats
    tip=v(4.25-.05*t,nose+.42+.05*t,0);rod((2.45,.92,0),tip,.07,P[1],7,.03);cable((3.18,.35,0),tip,0,.013,INK,2)
    y1=.84
    if t==1:
        # One mast, patched gaff sail, tiller, oars, cargo of a working boat.
        mast(.35,4.35,P,.085);shroud(.35,3.5,pts,2);gaff(.35,3.85,2.55 if fort else 2.4,P,patch=True);tri((.42,3.7,0),tip-v(.1,.05,0),(1.0,1.3,.32),P)
        rod((-2.2,1.12,0),(-2.98,1.0,0),.035,P[0]);F.rudder(-3.02,.86,P)
        box((-2.45,.95,0),(.18,.05,1.3),P[2]);cask(-1.6,.62);coil(1.65,.35)
        if not fort:
            for s in(-1,1):rod((-1.3,.98,s*.80),(1.35,.98,s*.80),.025,P[2]);box((1.5,.98,s*.80),(.36,.03,.13),P[2])
        else:
            pass
        banner(v(.35,4.35,0),.5,.16,P[3],P[4])
    if t>=2:y1=raised(pts,-3.0,-2.05,[0,.20,.40,.46,.50][t-1],P,t,win=t>=3)
    if t>=2:steps(-2.05,.82,y1,.45,P);F.rudder(-3.02,.86,P)
    if t==2:
        rod((-2.25,y1+.26,0),(-2.95,y1+.1,0),.035,P[0])
        mast(.35,4.95,P,.09);shroud(.35,3.7,pts,3);gaff(.35,3.75,2.65,P,stripe=(3,4));square(.42,4.72,3.92,.95,P)
        tri((.42,4.2,0),tip,(1.35,1.4,.3),P);tri((.42,3.3,0),(3.1,nose+.12,0),(1.0,1.25,.28),P,.18)
        cask(-1.55,.6);cask(-1.3,.68,.85);crate(1.55,-.4);coil(1.6,.42);lantern((-3.0,y1+.2,0),P);banner(v(.35,4.95,0),.65,.2,P[3],P[4])
    if t==3:
        # Brig: square foremast, gaff main, a real quarterdeck and cabin.
        mast(1.25,4.65,P,.09);shroud(1.25,3.6,pts);square(1.3,4.35,3.25,1.05,P);square(1.3,3.15,1.55,1.35,P,stripe=(3,4))
        mast(-.75,5.15,P,.095,True);shroud(-.75,3.8,pts);gaff(-.75,3.8,2.0,P,.36);square(-.68,4.9,4.0,.95,P)
        tri((1.35,4.1,0),tip,(1.95,1.5,.28),P);wheel(-2.35,y1+.42,P);cask(-1.6,.62);coil(1.75,.4)
        lantern((-3.02,y1+.2,0),P);banner(v(-.75,5.15,0),.8,.24,P[3],P[4])
    if t>=4:
        fc=raised(pts,2.0,2.95,[.16,.22][t-4],P,t,rail=True)
        wheel(-2.3,y1+.42,P);coil(-1.35,-.6);cask(-1.6,.62)
        curve([v(3.2,nose+.05,0),v(3.42,nose+.12,0),v(3.52,nose+.34,0),v(3.40,nose+.48,0)],.075,P[6],7)
        for s in(-1,1):lantern((-3.02,y1+.2,s*pts[0][1]*.85),P)
    if t==4:
        for x,h,w in((1.3,5.0,1.18),(-.70,5.55,1.32)):
            mast(x,h,P,.10,x<0);shroud(x,h*.74,pts);square(x+.05,h-.3,h-1.35,w*.78,P);square(x+.05,h-1.45,1.62,w*1.04,P,stripe=(3,4))
        gaff(-.72,3.3,2.0,P,.34);tri((1.4,4.4,0),tip,(2.05,1.6,.28),P);tri((1.4,3.4,0),(3.3,nose+.25,0),(2.0,1.45,.2),P,.15);banner(v(-.7,5.55,0),1.0,.28,P[3],P[4])
    if t==5:
        y2=raised(pts,-3.0,-2.55,.34,P,t,base=y1,inset=.06,win=True)
        for x,h,w in((1.55,5.0,1.1),(.05,5.95,1.36),(-1.55,4.75,.95)):
            mast(x,h,P,.10,x<1);shroud(x,h*.72,pts)
            n=3 if x==.05 else 2;lo=1.62 if x>-1 else 2.0;H=(h-.3-lo)/n
            for k in range(n):square(x+.05,h-.3-H*k,h-.3-H*(k+1)+.10,w*(.70+.17*k+(.16 if n==2 else 0)),P,stripe=(3,4) if k==n-1 else None)
        tri((1.65,4.5,0),tip,(2.25,1.75,.28),P);tri((1.65,3.5,0),(3.35,nose+.3,0),(2.2,1.6,.2),P,.15)
        for s in(-1,1):lantern((-3.02,y2+.2,s*.45),P)
        banner(v(.05,5.95,0),1.25,.32,P[3],P[4]);banner(v(-3.05,y2+1.25,0),.95,.5,P[3],P[4]);post(-3.05,0,y2,y2+1.3,.03,P[1])
    F.goods(kind,t,pts,P);F.stow(kind,t,P)
    assert np.isfinite(geo.points).all()
    save('tier_%s_%d'%(kind,t))
if __name__=='__main__':
    for kind in('wood','fort'):
        for t in range(1,6):build(kind,t)
