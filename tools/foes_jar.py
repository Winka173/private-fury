"""The Sea in a Bottle: its two enemies, the Model Ship, and the loose things of the Collector. All made here.
python tools/foes_jar.py [paper tin model small hands]   then   bake.gd -- tier_paper  (tier_tin, tier_model, shade_tier_..., wreck_tier_..., jar_)
Axes as in tools/foes.py: x forward, y up, z to the right, water at y 0. Everything goes through paint.gdshader."""
import sys
from math import sin,cos,pi,tau
import numpy as np
import geometry as geo
from geometry import v,box,rod,face,X,Y,Z
from foes import hull,ball,cloth,jit,pieces,shadow,rng,INK,IRON,STEEL,BRASS,RED,BONE
from foes_sea import cone
unit=lambda a:np.asarray(a,float)/np.linalg.norm(a)
def both(c,*q,wind=0):face(c,*q,wind=wind);face(np.asarray(geo.rgb(c))*.90,*q[::-1],wind=wind)
def ruled(a,b,c,d,n,paper='ffffff',line='6f9fd8',margin=None,k=.10):
    """A sheet of a school book: cream with thin blue lines. a-b is the top edge, d-c the bottom edge."""
    a,b,c,d=map(np.asarray,(a,b,c,d));P=lambda u,t:(a+(b-a)*u)*(1-t)+(d+(c-d)*u)*t
    for i in range(n):
        t0,t1=i/n,(i+1)/n;m=t1-k/n
        both(jit(paper,.025),P(0,t0),P(1,t0),P(1,m),P(0,m));both(line,P(0,m),P(1,m),P(1,t1),P(0,t1))
def match(a,b,r=.11,head=.24,burnt=False):
    a,b=np.asarray(a,float),np.asarray(b,float);d=unit(b-a);rod(a,b,r,jit('e2b877'),4);rod(b-d*.55,b-d*.10,r*1.05,jit('c98f4e'),4,caps=False)
    ball(b,head,'3a2a2a' if burnt else 'e8402c',7,5,squash=1.25)

def paper():
    """A folded paper boat with a match for a mast. The match is a bad idea."""
    B,S=v(2.75,1.50,0),v(-2.75,1.50,0);kb,ks=v(1.55,-.06,0),v(-1.55,-.06,0)
    for s in(-1,1):
        m=v(0,1.02,s*1.22);w=v(0,-.06,s*.55)
        # Two sheets a side with a crease down the middle; the fold of the rim stands out a little
        for e,k in((B,kb),(S,ks)):
            q=(e,m,w,k) if (e is B)==(s>0) else (m,e,k,w);ruled(*q,5)
            o=v(0,.05,s*.07);p=(e+o*.4,m+o,m+o-Y*.24,e+o*.4-Y*.30);both(jit('fffaf0',.02),*p)
        # Inside: the lining, a shade darker
        both(jit('f3ead4'),B-Y*.06,m-Y*.05,v(0,.35,0));both(jit('e9dfc6'),S-Y*.06,m-Y*.05,v(0,.35,0))
    # The peak in the middle
    top=v(0,2.75,0)
    for s in(-1,1):
        f,a,g=v(1.45,.90,0),v(-1.45,.90,0),v(0,.62,s*.62)
        for e in(f,a):q=(top,top,g,e) if (e is f)==(s>0) else (top,top,e,g);ruled(*q,6)
    for x,y,t in((.55,.9,1.1),):both('e46a5c',v(x,1.95,.02),v(x+.06,1.95,.02),v(x+.52,.95,.05),v(x+.44,.95,.05))
    match((0,1.9,0),(.10,4.35,0),.12,.30)
    # A flag torn off the corner of a stamp
    both(jit('e2564a'),v(.04,3.75,0),v(-1.05,3.62,.12),v(-1.05,3.05,.06),v(.02,3.10,0));both('fff4dc',v(-.18,3.58,.10),v(-.88,3.50,.16),v(-.88,3.20,.12),v(-.18,3.27,.07))

def tin():
    """A pressed tin gunboat: bright paint, tabs, a gun like a salt cellar. The key is a part of its own (jar_key)."""
    P=[(-2.70,.66,.98),(-2.35,1.02,.92),(-1.4,1.24,.88),(0.,1.28,.88),(1.2,1.12,.94),(2.05,.72,1.06),(2.60,.26,1.20),(2.82,.05,1.26)]
    hull(P,['26324a','2f6fd0','ffd23f','d8392e'],'7fb7a8','f6ecd2','1d2740')
    # Rivets along the yellow band, and the seam of the two halves
    for s in(-1,1):
        for x,b in((-2.0,1.13),(-1.3,1.25),(-.6,1.29),(.1,1.28),(.8,1.19),(1.5,.98)):ball((x,.63,s*b*1.0),.075,'f8f2e0',5,3)
        for x in(-1.7,-.2,1.2):box(v(x,1.10,s*(1.18 if x<1 else 1.02)),(.26,.10,.10),STEEL)
    rod((2.55,.2,0),(2.9,1.42,0),.05,jit('f8f2e0'),4)
    # Cabin: one pressed box with printed portholes, a red roof, a striped funnel
    box(v(-.55,1.34,0),(1.5,.80,1.30),jit('f6ecd2'));box(v(-.55,1.79,0),(1.72,.12,1.5),jit('d8392e'));box(v(-.55,1.88,0),(1.2,.08,1.0),jit('f2574a'))
    for s in(-1,1):
        for x in(-.98,-.55,-.12):rod((x,1.36,s*.64),(x,1.36,s*.68),.17,'2a7fb0',8);rod((x,1.36,s*.645),(x,1.36,s*.67),.215,jit('ffd23f'),8)
    for z in(-.32,.32):rod((.19,1.40,z),(.23,1.40,z),.17,'2a7fb0',8)
    for i,(y0,y1) in enumerate(((1.9,2.25),(2.25,2.55),(2.55,2.90),(2.90,3.05))):rod((-.80,y0,0),(-.80,y1,0),.34,jit(('d8392e','f6ecd2','d8392e','26324a')[i]),9,.34 if i<3 else .40,caps=i==3)
    # The gun
    rod((1.05,.90,0),(1.05,1.22,0),.56,jit('4d6f96'),10,.52);ball((1.05,1.28,0),.50,'6f95bf',10,5,squash=.8)
    rod((1.25,1.42,0),(2.45,1.62,0),.17,jit('f0b53a'),8,.15);rod((2.35,1.60,0),(2.60,1.645,0),.24,jit('ffd23f'),8)
    # The key goes into this collar
    rod((-1.75,1.30,0),(-2.15,1.30,0),.30,jit(BRASS),9);rod((-1.30,1.28,0),(-1.75,1.30,0),.40,jit('d8392e'),9)
    rod((.45,1.85,0),(.45,3.0,0),.04,IRON,4);both(jit('ffd23f'),v(.45,2.98,0),v(-.25,2.80,.08),v(.45,2.55,0))

def key():
    """A butterfly key. Its shaft runs along x from the origin aft."""
    G=('f2b63c','ffd970','d6922a')
    rod((.15,0,0),(-1.05,0,0),.13,jit(G[0]),7);rod((-.85,0,0),(-1.10,0,0),.24,jit(G[2]),8)
    for s in(-1,1):
        o=v(-1.45,s*.78,0);n=10;R=[[o+v(cos(tau*k/n)*q*.72,sin(tau*k/n)*q,h) for k in range(n)] for q,h in((.80,-.11),(.80,.11),(.36,.11),(.36,-.11))]
        for a,b,c in((R[0],R[1],G[0]),(R[1],R[2],G[1]),(R[2],R[3],G[2]),(R[3],R[0],G[1])):
            for k in range(n):face(jit(c),a[k],a[(k+1)%n],b[(k+1)%n],b[k])
    box(v(-1.22,0,0),(.34,.50,.20),jit(G[0]))

def model():
    """The Model Ship: honey varnish, paper sails that never move, rigging of thread, brass pins for guns."""
    HON,MAH,IVO,GOL,DK='d98c3a','8e3f22','fff0d0','f2bd48','4c2013'
    P=[(-3.35,.66,1.62),(-3.05,.90,1.50),(-2.4,1.06,1.30),(-1.6,1.14,1.12),(-.5,1.17,1.04),(.6,1.15,1.05),(1.5,1.02,1.12),(2.3,.74,1.26),(2.9,.38,1.42),(3.25,.06,1.56)]
    rows=[(-.14,.60,DK),(.16,.84,MAH),(.30,.94,HON),(.44,.985,GOL),(.48,.99,IVO),(.66,1.02,GOL),(.70,1.02,MAH),(.86,1.02,HON),(1.,1.,GOL)]
    ring=lambda k,w:[v(x*(.88+.12*k),max(k*y,-.14),z*w) for x,z,y in P];R=[ring(k,w) for k,w,_ in rows]
    for i in range(len(rows)-1):
        c=rows[i+1][2]
        for s in(-1,1):
            q=v(1,1,s)
            for j in range(len(P)-1):face(jit(c,.018),R[i][j]*q,R[i][j+1]*q,R[i+1][j+1]*q,R[i+1][j]*q)
        face(jit(c,.02),R[i][0],R[i][0]*v(1,1,-1),R[i+1][0]*v(1,1,-1),R[i+1][0])
    top=R[-1]
    for a,b in zip(top,top[1:]):
        for k in range(-5,5):
            p=lambda q,u:q*v(1,1,u/5.)-Y*.14;face(jit('f0cf98' if k%2 else 'e6c084',.015),p(a,k),p(a,k+1),p(b,k+1),p(b,k))
    for s in(-1,1):
        L=[q*v(1,1,s) for q in top]
        for a,b in zip(L,L[1:]):n=v(0,0,-s*.09);face(jit(MAH,.02),a,b,b+n,a+n);face(jit(MAH,.02),a+n,b+n,b+n-Y*.16,a+n-Y*.16)
    # Guns: brass pins with round heads, in a perfect row
    for s in(-1,1):
        for x in np.arange(-2.1,2.2,.62):
            h=np.interp(x,[p[0] for p in P],[p[2] for p in P]);b=np.interp(x,[p[0] for p in P],[p[1] for p in P])
            box(v(x,h*.57,s*b*.985),(.30,.20,.10),DK);rod((x,h*.57,s*b*.9),(x,h*.57,s*(b+.34)),.055,jit(GOL),6);ball((x,h*.57,s*(b+.36)),.10,'ffd970',6,4)
    # Raised decks fore and aft with a turned rail
    def raised(x0,x1,h):
        bm=lambda x:np.interp(x,[p[0] for p in P],[p[1] for p in P])*.93;sh=lambda x:np.interp(x,[p[0] for p in P],[p[2] for p in P]);n=5;xs=np.linspace(x0,x1,n)
        for a,b in zip(xs,xs[1:]):
            for s in(-1,1):face(jit(HON,.02),v(a,sh(a)-.1,s*bm(a)),v(b,sh(b)-.1,s*bm(b)),v(b,sh(b)+h,s*bm(b)),v(a,sh(a)+h,s*bm(a))) if s>0 else face(jit(HON,.02),v(b,sh(b)-.1,-bm(b)),v(a,sh(a)-.1,-bm(a)),v(a,sh(a)+h,-bm(a)),v(b,sh(b)+h,-bm(b)))
            face(jit('f0cf98',.02),v(a,sh(a)+h,-bm(a)),v(a,sh(a)+h,bm(a)),v(b,sh(b)+h,bm(b)),v(b,sh(b)+h,-bm(b)))
            for s in(-1,1):rod((a,sh(a)+h,s*bm(a)*.96),(a,sh(a)+h+.20,s*bm(a)*.96),.03,jit(IVO),4);rod((a,sh(a)+h+.20,s*bm(a)*.96),(b,sh(b)+h+.20,s*bm(b)*.96),.035,jit(MAH),4)
        for x in(x0,x1):q=[v(x,sh(x)-.15,-bm(x)),v(x,sh(x)-.15,bm(x)),v(x,sh(x)+h,bm(x)),v(x,sh(x)+h,-bm(x))];both(jit(MAH,.03),*q)
    raised(-3.15,-1.75,.42);raised(1.95,2.85,.26)
    box(v(-3.42,1.55,0),(.10,.50,1.05),jit(HON));box(v(-3.49,1.55,0),(.05,.26,.62),jit('ffd970'))       # the empty brass plate
    for z in(-.42,.42):ball((-3.50,1.95,z),.13,'ffe6a0',6,4)
    # Two brass arms of the stand still hold the keel
    for x in(-1.25,1.25):
        b=np.interp(x,[p[0] for p in P],[p[1] for p in P])
        for s in(-1,1):
            q=[v(x,-.1,s*(b*.55)),v(x,.20,s*(b+.10)),v(x,.62,s*(b+.16)),v(x,.95,s*(b+.10)),v(x,1.02,s*(b-.05))]
            for a,c in zip(q,q[1:]):rod(a,c,.10,jit(GOL),6)
            ball(q[-1],.13,'ffe6a0',6,4)
    # Masts, yards, stiff paper sails: each is two flat halves that meet in a sharp crease
    thread=lambda a,b,c='c8342e',r=.020:rod(a,b,r,c,3,caps=False)
    T=[(1.72,5.6,[(1.95,3.05,1.30),(3.12,4.10,1.05),(4.17,4.90,.78)]),(.0,6.5,[(1.85,3.25,1.55),(3.33,4.55,1.25),(4.63,5.55,.92)]),(-1.72,5.3,[(2.15,3.15,1.18),(3.22,4.10,.94),(4.17,4.80,.70)])]
    for x,h,S in T:
        rod((x,.9,0),(x,h,0),.095,jit(HON),7,.05);ball((x,h+.05,0),.10,'ffe6a0',6,4);rod((x,h-.3,0),(x,h-.22,0),.12,jit(GOL),7)
        for lo,hi,w in S:
            fx=x+.13;rod((fx,hi,-w*1.06),(fx,hi,w*1.06),.045,jit(MAH),5)
            for s in(-1,1):
                a,b=v(fx+.02,hi-.03,s*w),v(fx+.30,hi-.03,0);c,d=v(fx+.36,lo,0),v(fx+.05,lo+.05,s*w*1.04);q=(a,b,c,d) if s>0 else (b,a,d,c);both(jit('ffffff' if s>0 else 'f6ead2',.012),*q)
                # A fold across the sheet and a pencil line
                m=lambda t,o=.012:[a+(d-a)*t+X*o,b+(c-b)*t+X*o,b+(c-b)*(t+.035)+X*o,a+(d-a)*(t+.035)+X*o];q=m(.48);both('d3bf9a',*(q if s>0 else q[::-1]))
                thread(v(fx,hi,s*w*1.04),v(x,min(h-.1,hi+.55),0),'f3e3c0',.014);thread(v(fx,lo+.05,s*w*1.02),v(fx-.02,lo-.10,s*w),'f3e3c0',.014)
        bm=np.interp(x,[p[0] for p in P],[p[1] for p in P])
        for s in(-1,1):
            for k in range(4):thread((x-.42+.22*k,1.08,s*bm*.98),(x,S[1][0]+.0,s*.05));
            for k in range(5):u=.16+.15*k;y=1.08+(S[1][0]-1.08)*u;w=bm*.98*(1-u);thread((x-.42*(1-u),y,s*w),(x+.24*(1-u),y,s*w),'e05a50',.014)
    for (x0,h0,_),(x1,h1,_) in zip(T,T[1:]):thread((x0,h0-.3,0),(x1,h1*.62,0));thread((x0,h0*.62,0),(x1,h1-.3,0))
    rod((2.75,1.45,0),(4.55,2.25,0),.09,jit(HON),6,.045);ball((4.58,2.27,0),.09,'ffe6a0',6,4)
    for (a,b,c) in((v(4.45,2.28,0),v(1.85,4.9,0),v(2.35,2.10,.05)),(v(3.75,2.02,0),v(1.85,3.75,0),v(2.25,1.85,.05))):both(jit('fff6df',.01),a,b,c);thread(a,b)
    # Little flags of cut paper, and the tag on its string
    for x,h,_ in T:both(jit('e2564a',.02),v(x,h,0),v(x-.95,h-.16,.05),v(x,h-.34,0))
    thread((-3.35,2.1,0),(-3.75,1.75,.75),'f3e3c0',.016);both(jit('fff0d0',.01),v(-3.70,1.80,.70),v(-4.35,1.50,1.15),v(-4.30,1.05,1.20),v(-3.62,1.35,.76));ball((-3.72,1.62,.77),.05,'c8342e',5,3)

# ---- loose things ------------------------------------------------------------------------
def plane():
    """A paper dart, nose along x."""
    n,t=v(1.5,0,0),-1.25
    for s in(-1,1):
        a=[n,v(t,.16,s*1.0),v(t,.10,s*.14)];both(jit('fffaf0',.02),*(a if s>0 else a[::-1]));a=[n,v(t,.10,s*.14),v(t,-.52,0)];both(jit('dfe6ee',.02),*(a if s>0 else a[::-1]))
        b=[v(.1,.085,s*.48),v(.0,.095,s*.54),v(t,.165,s*.72),v(t,.165,s*.62)];both('8fb6de',*b)
def pin(c='e8402c'):
    rod((0,0,0),(0,5.2,0),.035,jit('dfe6ee'),5,.085);ball((0,5.45,0),.42,c,9,6)
def cork():
    """The cork, seen from above: a mountain of it."""
    n=16;R=[(0,1.30),(.5,1.36),(1.5,1.44),(2.6,1.52),(2.9,1.44)]
    for (y0,r0),(y1,r1) in zip(R,R[1:]):
        for k in range(n):P_=lambda y,r,k:v(r*cos(tau*k/n),y,r*sin(tau*k/n));face(jit(('d9a866','c8935a','e0b679')[(k*7+int(y0*3))%3],.06),P_(y0,r0,k),P_(y0,r0,k+1),P_(y1,r1,k+1),P_(y1,r1,k))
    for y,r,s in((2.9,1.44,1),(0,1.30,-1)):q=[v(r*cos(tau*k/n),y,r*sin(tau*k/n)) for k in range(n)];face(jit('e6c089' if s>0 else 'b9824c'),*(q[::-1] if s>0 else q))
    for k in range(18):a=k*2.4;h=.3+2.3*((k*.618)%1);r=1.26+.07*h;o=v(r*cos(a),h,r*sin(a));box(o,(.14,.22,.14),'8f5f35')
def coin(c=('e9b43c','ffd76a','c98a24')):
    n=14;rod((0,-.12,0),(0,.12,0),1.2,jit(c[2]),n,caps=False)
    for y in(-.12,.12):
        q=lambda r,h:[v(r*cos(tau*k/n),h,r*sin(tau*k/n)) for k in range(n)];A,B,C=q(1.2,y),q(.95,y),q(.95,y*.75)
        for k in range(n):o=(A[k],A[(k+1)%n],B[(k+1)%n],B[k]);face(jit(c[1]),*(o[::-1] if y>0 else o))
        face(jit(c[0]),*(C[::-1] if y>0 else C));h=y*1.05
        for k in range(5):a=tau*k/5;p=lambda a,r:v(r*cos(a),h,r*sin(a));o=(v(0,h,0),p(a-.36,.30),p(a,.68),p(a+.36,.30));face(jit(c[1]),*(o[::-1] if y>0 else o))
def button(c='3fa7c8'):
    """A coat button with four holes, lying flat."""
    n=18;q=lambda r,h:[v(r*cos(tau*k/n),h,r*sin(tau*k/n)) for k in range(n)];R=[q(1.5,-.16),q(1.62,.05),q(1.45,.24),q(1.18,.24),q(1.06,.10)]
    for i,(A,B) in enumerate(zip(R,R[1:])):[face(jit(c,.05)*(1+.06*i),A[k],A[(k+1)%n],B[(k+1)%n],B[k]) for k in range(n)]
    face(jit(c)*.92,*R[-1][::-1]);face(jit(c)*.7,*R[0])
    for a in range(4):o=v(.42*cos(a*pi/2+.78),.115,.42*sin(a*pi/2+.78));face(INK,*[o+v(.20*cos(-tau*k/8),0,.20*sin(-tau*k/8)) for k in range(8)])
    for s in(-1,1):rod(v(-.30,.16,s*.30),v(.30,.16,s*.30),.05,'fff0d0',4)
def die():
    box(v(0,0,0),(1.7,1.7,1.7),jit('fff6e6'))
    for ax,s,P_ in((1,1,[(0,0)]),(0,1,[(-.45,-.45),(.45,.45)]),(2,1,[(-.45,-.45),(0,0),(.45,.45)]),(0,-1,[(-.45,-.45),(.45,.45),(-.45,.45),(.45,-.45)]),(2,-1,[(-.45,-.45),(.45,.45),(-.45,.45),(.45,-.45),(0,0)]),(1,-1,[(-.45,-.5),(.45,.5),(-.45,.5),(.45,-.5),(-.45,0),(.45,0)])):
        for a,b in P_:o=np.zeros(3);o[ax]=s*.86;o[(ax+1)%3]=a;o[(ax+2)%3]=b;e,f=np.eye(3)[(ax+1)%3],np.eye(3)[(ax+2)%3];both('d8392e' if ax==1 and s>0 else '2b2f45',*[o+(e*cos(tau*k/7)+f*sin(tau*k/7))*.20 for k in range(7)])
def moth():
    """A butterfly of folded paper, nose along x. The wings are two meshes worth of one: gait comes from scaling z."""
    for s in(-1,1):
        for q,c in(((v(.9,.05,s*.05),v(1.25,.45,s*1.55),v(.15,.35,s*1.75),v(-.1,.05,s*.05)),'ffc06a'),((v(.0,.05,s*.05),v(-.05,.28,s*1.45),v(-1.05,.22,s*1.15),v(-.75,.05,s*.05)),'ff8f6a')):
            both(jit(c,.02),*q);m=sum(q)/4;both(jit('fff6df',.02),*[m+(p-m)*.55+Y*.02 for p in q])
    rod((-.8,.08,0),(1.05,.10,0),.09,jit('6a4a5a'),5,.05)
    for s in(-1,1):rod((1.0,.12,0),(1.55,.35,s*.35),.025,'6a4a5a',3)
def glass():
    """A splinter of the bottle."""
    q=[v(-.9,0,-.3),v(.2,.05,-.75),v(1.1,0,.1),v(.1,-.05,.7)];both('d9fff6',*q);both('9fe6dc',q[0],q[1],v(.05,.10,0));both('f4fffc',q[1],q[2],v(.05,.10,0))
def thread_():rod((0,0,0),(1,0,0),.5,'e2382e',5,caps=False)
def toy():
    """A tiny copy of the Model Ship, for its squadron."""
    P=[(-1.5,.34,.62),(-.8,.48,.50),(.4,.48,.48),(1.1,.26,.56),(1.5,.03,.66)];hull(P,['4c2013','d98c3a','fff0d0','8e3f22'],'f0cf98','f2bd48','4c2013',.07)
    for x,h,w in((.55,2.1,.55),(-.45,2.4,.66)):
        rod((x,.4,0),(x,h,0),.045,'d98c3a',5)
        for s in(-1,1):q=(v(x+.05,h-.15,s*w),v(x+.18,h-.15,0),v(x+.24,.85,0),v(x+.06,.9,s*w*1.1));both(jit('fff6df' if s>0 else 'eadcc0',.01),*(q if s>0 else q[::-1]))
    both('e2564a',v(-.45,2.45,0),v(-.95,2.3,.03),v(-.45,2.2,0))

SMALL=dict(key=key,plane=plane,pin=pin,cork=cork,coin=coin,button=button,die=die,moth=moth,glass=glass,thread=thread_,toy=toy)
if __name__=='__main__':
    only=sys.argv[1:];want=lambda k:not only or k in only
    for name,make,beam in(('paper_1',paper,1.02),('tin_1',tin,1.26),('model_5',model,1.15)):
        if want(name[:-2]):make();geo.save('tier_'+name);pieces(name,beam);shadow(name)
    if want('small'):
        for name,make in SMALL.items():make();geo.save('jar_'+name)
