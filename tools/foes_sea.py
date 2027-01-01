"""The second batch of enemies: seven things of the sea and three ships, one or two for every sea. All made here.
python tools/foes_sea.py   then   bake.gd -- titan_flyer  (titan_croc ..., tier_volt ..., foe_, shade_tier_..., wreck_tier_...)
Axes as in tools/foes.py. Creatures go through rigged.gdshader: alpha = (stuff*4+part)*6. Parts move about a hinge, see
"limb" there: 1 swings up (upper jaw, claws), 2 swings down (lower jaw), 3 bobs (a lure)."""
import sys
from math import sin,cos,pi,tau
import numpy as np
import geometry as geo
from geometry import v,box,rod,face,X,Y,Z
from foes import hull,ball,cloth,jit,pieces,shadow,rng,INK,IRON,STEEL,BRASS,RED,BONE
HIDE,FIN,HORN,EYE,GLOW,MOUTH,METAL=range(7)
T=lambda stuff,part=0:(stuff*4+part)*6

class tagged:
    """Everything built inside gets this material and part."""
    def __init__(s,stuff,part=0):s.t=T(stuff,part)
    def __enter__(s):s.n=len(geo.colors)
    def __exit__(s,*_):
        for k in range(s.n,len(geo.colors)):geo.colors[k]=geo.colors[k][:3]+bytes([s.t])

def loft(rings,col,n=8,ends=True):
    """rings: (x, y, half width, height above y, depth below y). col(ring index, angle index) or one colour."""
    P=[[v(x,y+(u if sin(a)>0 else d)*sin(a),w*cos(a)) for a in (tau*(k+.5)/n for k in range(n))] for x,y,w,u,d in rings]
    for i in range(len(P)-1):
        for k in range(n):
            c=col(i,k) if callable(col) else col
            face(jit(c),P[i][k],P[i+1][k],P[i+1][(k+1)%n],P[i][(k+1)%n])
    if ends:
        face(jit(col(0,0) if callable(col) else col),*P[0]);face(jit(col(len(P)-2,0) if callable(col) else col),*P[-1][::-1])

def leaf(c,*q):face(jit(c),*q);face(jit(c,.02),*q[::-1])
def cone(a,b,r,c,n=6):rod(a,b,r,jit(c),n,r*.08,caps=False)

# --- first sea: a shoal of flying fish -----------------------------------------
CELL=1.5
def flyer():
    for i,(a,b) in enumerate([(2,0),(1,-1),(1,1),(0,0),(-1,-1),(-1,1),(-2,0)]):
        o=v(a*CELL,.30,b*CELL);s=.88
        wing,tip=('ff8a2a','ffd53a')
        with tagged(HIDE):
            with geo.at(o,0,s):
                loft([(-.62,.02,.05,.07,.07),(-.30,.0,.13,.15,.13),(.15,.0,.20,.20,.18),(.48,.0,.15,.14,.13),(.70,.0,.04,.05,.05)],lambda i,k:'2f6fd0' if k<4 else 'f2f8ff',8,False)
        with tagged(FIN):
            with geo.at(o,0,s):
                for z in(-1,1):
                    leaf(wing,v(.34,.10,z*.14),v(.16,.20,z*.80),v(-.10,.12,z*.16));leaf(tip,v(.16,.20,z*.80),v(-.34,.24,z*.66),v(-.10,.12,z*.16))
                    leaf(wing,v(-.18,.05,z*.10),v(-.34,.10,z*.40),v(-.40,.05,z*.08))
                leaf(tip,v(-.56,.02,0),v(-.84,.34,0),v(-.70,.02,0));leaf(wing,v(-.56,.02,0),v(-.82,-.20,0),v(-.70,.02,0))
        with tagged(EYE):
            with geo.at(o,0,s):
                for z in(-1,1):box(v(.48,.07,z*.15),(.13,.13,.06),INK)

# --- second sea: a crocodile -----------------------------------------------------
def croc():
    G,D,L='4f9a3a','33702f','e9d98a'
    top=lambda i,k:(G if k in(1,2) else D) if k<4 else L
    with tagged(HIDE):
        loft([(-4.3,.18,.05,.06,.05),(-3.4,.20,.18,.20,.14),(-2.4,.24,.34,.34,.24),(-1.5,.28,.66,.50,.36),(-.5,.30,.90,.60,.42),(.4,.30,.84,.56,.42),(1.05,.34,.62,.50,.36),(1.45,.36,.60,.40,.30)],top)
        for x in(-1.25,.45):
            for z in(-1,1):rod((x,.30,z*.7),(x+.34,.16,z*1.36),.20,jit(D),5,.15);rod((x+.34,.16,z*1.36),(x+.74,.02,z*1.50),.16,jit(G),5,.20)
    with tagged(FIN):
        # Two rows of plates that meet in one on the tail
        for i,x in enumerate(np.arange(-3.9,.95,.42)):
            h=.20+.16*sin(pi*(i+1)/13);y=np.interp(x,[-4.3,-3.4,-2.4,-1.5,-.5,.4,1.05],[.24,.40,.58,.78,.90,.86,.84])-.05
            for z in((-.26,.26) if x>-2. else (0,)):
                p=[v(x-.20,y,z-.10),v(x+.20,y,z-.10),v(x+.20,y,z+.10),v(x-.20,y,z+.10)];a=v(x-.10,y+h,z)
                for m in range(4):face(jit('a8d04a' if i%2 else '7fb83e'),p[m],a,p[(m+1)%4])
    # Jaws: the upper one swings up about (1.2,.5), the lower one down
    with tagged(HIDE,1):
        loft([(1.15,.52,.60,.34,.08),(1.75,.54,.50,.28,.06),(2.5,.50,.38,.18,.06),(3.3,.50,.36,.20,.06),(3.62,.50,.20,.12,.05)],lambda i,k:(G if k in(1,2) else D) if k<4 else 'c8485a')
        for z in(-1,1):ball((3.35,.68,z*.14),.10,D,5,4)
    with tagged(EYE,1):
        for z in(-1,1):ball((1.45,.90,z*.36),.24,'ffd53a',8,5,lambda d:INK if abs(d[2]*z-.45)<.30 and d[1]<.75 and d[0]>-.2 else None)
    with tagged(HIDE,2):loft([(1.15,.28,.58,.06,.22),(1.9,.26,.46,.06,.20),(2.8,.28,.34,.06,.16),(3.48,.30,.22,.05,.12)],lambda i,k:'c8485a' if k<4 else L)
    for part,y,d in((1,.50,-1),(2,.32,1)):
        with tagged(HORN,part):
            for i in range(6):
                x=1.55+i*.36;w=np.interp(x,[1.15,2.5,3.6],[.54,.34,.22])
                for z in(-1,1):cone(v(x,y,z*w),v(x+.03,y+d*(.26 if i%2 else .19),z*(w+.03)),.085,'fffdf0',4)

# --- fifth sea: a hermit crab that lives in a small volcano -----------------------
def spitter():
    R,Rl,C,H,F='e2552f','ff8a5a','3b2f3a','57434c','ffab2e'
    n=9;prof=[(.25,1.75),(.95,1.48),(1.65,1.06),(2.25,.66)]
    P=[[v(-.55+(r+(.10 if (k+i)%2 else -.06))*cos(tau*k/n),y+(.14 if i==3 and k%2 else 0),(r+(.10 if (k+i)%2 else -.06))*sin(tau*k/n)) for k in range(n)] for i,(y,r) in enumerate(prof)]
    for i in range(3):
        for k in range(n):
            hot=(k in(0,4,7) and i<3) or (k in (2,) and i>1)
            with tagged(GLOW if hot else HIDE):
                a,b,c,d=P[i][k],P[i+1][k],P[i+1][(k+1)%n],P[i][(k+1)%n]
                if hot:face(jit('ff6a1f' if i<1 else F,.04),a,b,c,d)
                else:face(jit(C if (i+k)%2 else H,.09),a,b,c,d)
    with tagged(GLOW):
        rim=P[3];mid=v(-.55,1.95,0);inner=[mid+(q-mid)*v(.62,0,.62)-Y*.02 for q in rim]
        for k in range(n):face(jit('ff7a1f'),rim[k],inner[k],inner[(k+1)%n],rim[(k+1)%n])
        face(jit('ffe27a',.02),*inner[::-1])
    with tagged(HIDE):
        loft([(.35,.45,1.05,.45,.40),(.95,.48,.98,.46,.38),(1.45,.46,.70,.36,.30),(1.70,.44,.42,.22,.18)],lambda i,k:(R if k in(1,2) else 'b93a22') if k<4 else 'ffd9a8')
        for z in(-1,1):
            for i,x in enumerate((.55,-.15,-.85)):
                a,b,c=v(x,.45,z*1.0),v(x+(.35-.35*i),.95,z*(1.95-.05*i)),v(x+(.55-.60*i),-.05,z*(2.55-.10*i));rod(a,b,.17,jit(R),5,.14);rod(b,c,.14,jit(Rl),5,.04)
            rod((1.35,.70,z*.26),(1.55,1.18,z*.34),.07,jit(R),5)
    with tagged(EYE):
        for z in(-1,1):ball((1.58,1.28,z*.36),.20,'fffdf0',7,5,lambda d:INK if d[0]>.45 else None)
    # Claws: both swing up about (1.1,.5)
    for z in(-1,1):
        with tagged(HIDE,1):
            rod((1.1,.52,z*.95),(1.85,.55,z*1.55),.20,jit(R),6,.22)
            loft_at=v(2.45,.58,z*1.42);big=1.18 if z>0 else .95
            with geo.at(loft_at,-z*.25,big):
                loft([(-.62,0,.22,.20,.20),(-.15,.02,.44,.34,.30),(.30,.02,.40,.30,.26)],lambda i,k:R if k<4 else Rl)
        with tagged(HORN,1):
            with geo.at(loft_at,-z*.25,big):
                for s,l in((-1,.95),(1,1.15)):
                    q=[v(.20,.02,s*.34),v(.62,.04,s*.40),v(l,.02,s*.10)]
                    for (a,b),r0,r1 in zip(zip(q,q[1:]),(.24,.19),(.19,.03)):rod(a,b,r0,jit('ffe9c8'),6,r1)

# --- seventh sea: a siren on her rock ----------------------------------------------
def siren():
    with tagged(HIDE):
        # A low island of slabs, darker at the water
        for i,(x,z,r,h,a) in enumerate([(0,0,1.25,1.15,.2),(-1.15,.55,.85,1.75,.9),(-1.0,-.80,.80,1.25,.1),(1.05,.75,.75,.70,1.4),(1.15,-.65,.80,.60,.5),(-.1,1.35,.65,.55,2.),(.1,-1.45,.62,.60,2.6),(-1.95,-.1,.62,.9,.3)]):
            n=6;lo=[v(x+1.22*r*cos(a+tau*k/n),-.12,z+1.22*r*sin(a+tau*k/n)) for k in range(n)];mi=[v(x+r*1.02*cos(a+tau*k/n),h*.62+.10*(k%2),z+r*1.02*sin(a+tau*k/n)) for k in range(n)];hi=[v(x+r*.62*cos(a+tau*k/n),h,z+r*.62*sin(a+tau*k/n)) for k in range(n)]
            for k in range(n):m=(k+1)%n;face(jit('4a5a78',.10),lo[k],mi[k],mi[m],lo[m]);face(jit('7487a8',.08),mi[k],hi[k],hi[m],mi[m])
            face(jit('aebfd6' if i else 'c8d6e6'),*hi[::-1])
    with tagged(FIN):
        for x,z,h,c in((1.35,1.25,.95,'ff5f8f'),(-1.55,1.35,1.1,'ff8a4a'),(1.6,-1.15,.9,'ff8a4a'),(-.9,-1.75,.95,'ff5f8f')):
            for dx,dz in((-.28,.1),(0,-.1),(.28,.16)):rod((x,.1,z),(x+dx,h*(1-.3*abs(dx)),z+dz),.10,jit(c),5,.07)
    SKIN,HAIR,TAIL,GOLD='ffd0a8','ff4f86','22c7b4','ffd53a'
    with tagged(HIDE):
        # Tail: from the lap over the edge of the rock and up again
        L=[v(-.10,1.35,0),v(.50,1.45,.06),v(1.05,1.15,.10),v(1.50,.72,.10),v(1.95,.62,.05)];W=[.36,.33,.26,.18,.10]
        for i in range(4):rod(L[i],L[i+1],W[i],jit(TAIL if i%2 else '18a596'),7,W[i+1])
        rod((-.10,1.30,0),(-.18,1.98,0),.27,jit(SKIN),7,.23);rod((-.16,1.72,0),(-.20,2.02,0),.28,jit(GOLD),7,.25)
        rod((-.19,2.02,0),(-.19,2.30,0),.20,jit(SKIN),7,.10);ball((-.15,2.58,0),.33,SKIN,8,6)
        for z in(-1,1):rod((-.14,2.02,z*.24),(.28,1.84,z*.44),.085,jit(SKIN),5,.075);rod((.28,1.84,z*.44),(.55,2.02,z*.16),.075,jit(SKIN),5,.06)
    with tagged(FIN):
        for z in(-1,1):leaf('7ff0d8',v(1.90,.62,.05),v(2.35,1.05,.05+z*.62),v(2.72,.98,.05+z*.30),v(2.25,.72,.05))
        # Hair: a cap and a long fall down her back
        ball((-.24,2.66,0),.38,HAIR,8,6);H=[v(-.42,2.72,0),v(-.66,2.25,0),v(-.74,1.70,0),v(-.95,1.25,.05)]
        for i,w in enumerate((.36,.36,.26)):rod(H[i],H[i+1],w,jit(HAIR if i%2 else 'e83a74'),7,(.36,.26,.05)[i])
        for z in(-1,1):rod((-.22,2.62,z*.30),(-.28,1.92,z*.42),.13,jit(HAIR),5,.04)
    with tagged(EYE):
        for z in(-1,1):box(v(.15,2.58,z*.14),(.05,.12,.09),INK)
    with tagged(METAL):
        # Harp, large enough to be read from the mast
        q=[v(.45,1.50,0),v(.62,2.20,0),v(.72,2.95,0),v(1.00,3.12,0),v(1.28,2.86,0),v(1.20,2.30,0)];
        for a,b in zip(q,q[1:]):rod(a,b,.085,jit(GOLD),5,.085)
        rod(q[0],q[-1],.11,jit(GOLD),5,.09)
        for i in range(4):a=q[1]*(1-i/3)+q[2]*i/3+X*.02;b=q[0]*(.72-.22*i)+q[-1]*(.28+.22*i);rod(a,b,.02,'fffdf0',3)

# --- eighth sea: an eel, and an angler with a crate for bait --------------------------
def eel():
    xs=np.linspace(-5.4,3.3,26);rings=[]
    for i,x in enumerate(xs):
        u=i/25;w=.10+.46*min(1,u*2.6)**.8*(1-.18*max(0,u-.8)*5);rings.append((x,.30,w,w*.95,w*.85))
    def col(i,k):
        band=i%4==2
        if band:return 'f4f25a'
        return ('15304f' if k in(1,2) else '1f4a70') if k<4 else '8fd8d0'
    for i in range(25):
        with tagged(GLOW if i%4==2 else HIDE):loft(rings[i:i+2],lambda _,k:col(i,k),8,False)
    with tagged(FIN):
        for i in range(3,24):
            a,b=rings[i],rings[i+1];h=.34+.22*sin(pi*i/24);leaf('ff5fa8' if i%2 else 'd63a8a',v(a[0],.3+a[3]*.9,0),v(a[0]-.10,.3+a[3]+h,0),v(b[0]-.10,.3+b[3]+h*.7,0),v(b[0],.3+b[3]*.9,0))
        leaf('ff5fa8',v(-5.3,.3,0),v(-6.1,.95,0),v(-5.8,.3,0),v(-6.1,-.1,0))
    with tagged(HIDE):loft([(3.2,.34,.50,.50,.16),(3.8,.38,.58,.52,.12),(4.5,.36,.42,.34,.10),(5.1,.32,.20,.16,.08)],lambda i,k:('1f4a70' if k in(1,2) else '15304f') if k<4 else 'c8485a')
    with tagged(HIDE,2):loft([(3.2,.10,.46,.05,.30),(4.0,.08,.42,.05,.26),(4.9,.10,.22,.05,.16)],lambda i,k:'c8485a' if k<4 else '8fd8d0')
    with tagged(HORN):
        for i in range(5):
            for z in(-1,1):x=3.9+i*.27;w=np.interp(x,[3.8,4.5,5.1],[.50,.38,.18]);cone(v(x,.32,z*w),v(x+.05,.32-(.36 if i%2 else .25),z*w),.075,'fffdf0',4)
    with tagged(EYE):
        for z in(-1,1):ball((4.0,.74,z*.40),.22,'f4f25a',8,5,lambda d:INK if d[0]>.3 and abs(d[1])<.6 else None)

def angler():
    B,D,L='a8324a','6e2040','f0b89a'
    with tagged(HIDE):loft([(-2.5,.70,.10,.30,.25),(-1.9,.66,.42,.55,.45),(-1.0,.60,1.05,1.05,.80),(0.,.58,1.38,1.30,.95),(.75,.62,1.30,1.20,.72),(1.25,.74,1.08,.92,.30)],lambda i,k:(B if k in(1,2) else D) if k<4 else L)
    with tagged(MOUTH):loft([(1.20,.55,1.0,.55,.45),(1.24,.55,.7,.4,.3)],lambda i,k:'3a0f22',8)
    with tagged(FIN):
        for z in(-1,1):leaf('ff8f5a',v(-.2,.62,z*1.30),v(-.55,.95,z*2.25),v(-1.15,.72,z*2.05),v(-.85,.55,z*1.10))
        leaf('ff8f5a',v(-2.4,.95,0),v(-3.45,1.75,0),v(-3.10,.72,0),v(-3.45,-.05,0),v(-2.4,.50,0))
        for i in range(5):x=-1.5+.45*i;y=1.35+.45*sin(pi*(i+1)/6);leaf('ff8f5a' if i%2 else 'e0603f',v(x,y-.25,0),v(x-.25,y+.50,0),v(x+.42,y-.15,0))
    # Jaws like a trap. The upper swings up about (.9,.75), the lower down
    with tagged(HIDE,1):loft([(1.1,.95,1.10,.72,.12),(1.7,.98,1.02,.52,.10),(2.15,.96,.72,.26,.08)],lambda i,k:(B if k in(1,2) else D) if k<4 else 'c8485a')
    with tagged(EYE,1):
        for z in(-1,1):ball((1.45,1.62,z*.66),.33,'f2ffe0',8,6,lambda d:INK if d[0]>.25 and abs(d[1]-.15)<.55 and abs(d[2])<.6 else None)
    with tagged(HIDE,2):loft([(.9,.30,1.18,.08,.62),(1.7,.32,1.20,.08,.56),(2.45,.42,.80,.08,.36)],lambda i,k:'c8485a' if k<4 else L)
    for part,y,d,s in((1,.92,-1,.9),(2,.38,1,1.)):
        with tagged(HORN,part):
            for i in range(9):
                a=(i-4)/4*1.45;cone(v(1.15+1.05*s*cos(a),y,1.08*s*sin(a)),v(1.20+1.02*s*cos(a),y+d*(.62 if i%2 else .42),1.05*s*sin(a)),.12,'fffdf0',5)
    # The rod, and a crate that is no crate
    with tagged(HIDE,3):
        q=[v(.55,1.75,0),v(.95,2.75,0),v(1.9,3.20,0),v(2.9,2.95,0),v(3.35,2.30,0)]
        for i in range(4):rod(q[i],q[i+1],.10-.015*i,jit(D),5,.085-.015*i)
    with tagged(GLOW,3):
        o=v(3.35,1.95,0);box(o,(.92,.70,.80),'2fe0c0')
        for y in(-.24,.24):box(o+Y*y,(1.0,.13,.88),'f4fff0')
        box(o,(.20,.76,.90),'f4fff0');ball(o+Y*.62,.20,'d8fff0',6,4)

# --- ninth sea: a young comet -----------------------------------------------------------
def comet():
    with tagged(GLOW):
        n=5;up=v(0,1.32,0);dn=v(0,.28,0);P=[]
        for k in range(n*2):a=tau*k/(2*n);r=1.75 if k%2==0 else .84;P.append(v(r*cos(a),.80,r*sin(a)))
        for k in range(n*2):
            a,b=P[k],P[(k+1)%(n*2)];c='ffe27a' if k%2 else 'ffc62e';face(jit(c,.03),a,up,b);face(jit('ff9a3a'),b,dn,a)
    with tagged(EYE):
        # A sleepy face on top, looking ahead
        for z in(-1,1):box(v(.58,1.18,z*.24),(.16,.12,.14),INK)
    with tagged(FIN):
        for z,c,l in((-.62,'ff6fb8',3.9),(0,'fff2c0',5.0),(.62,'6fd8ff',3.9)):
            m=6
            for i in range(m):
                a,b=i/m,(i+1)/m;w=lambda u:.36*(1-u)**.8+.02;x=lambda u:-.75-l*u;h=lambda u:.80+.10*sin(u*6)
                leaf(c,v(x(a),h(a),z*(1+.5*a)-w(a)),v(x(a),h(a),z*(1+.5*a)+w(a)),v(x(b),h(b),z*(1+.5*b)+w(b)),v(x(b),h(b),z*(1+.5*b)-w(b)))
    with tagged(GLOW):
        for x,z in((-2.4,1.1),(-3.3,-1.0),(-4.2,.35)):ball((x,.95,z),.17,'fff6c8',4,2)

# --- ships ------------------------------------------------------------------------------
def volt():
    # A copper tower with a ball of lightning on top. No big sail: the ball is what you see.
    P=[(-2.9,.62,1.02),(-2.3,.94,.92),(-1.3,1.12,.82),(0.,1.14,.80),(1.2,.98,.86),(2.2,.62,1.04),(2.85,.28,1.26),(3.1,.10,1.38)]
    hull(P,[INK,'4a2f7a','63409c','f0b04a'],'8f6f5a','3a2460')
    CU,CL='d9763a','f0b04a'
    for x,r,h in((-.1,.82,1.05),(-.1,.62,1.45)):rod((x,.72,0),(x,h,0),r,jit('4a2f7a'),8,r*.9)
    for a in range(4):
        q=tau*(a+.5)/4;rod((-.1+.62*cos(q),1.0,.62*sin(q)),(-.1+.22*cos(q),3.15,.22*sin(q)),.075,jit(CU),5,.06)
    for i in range(5):y=1.55+.36*i;r=.56-.075*i;rod((-.1,y-.07,0),(-.1,y+.07,0),r,jit(CL if i%2 else CU),9)
    ball((-.1,3.95,0),.86,'a8f0ff',10,7,lambda d:'ffffff' if d[1]>.55 else ('6fd0ff' if d[1]<-.25 else None))
    for a in range(6):q=tau*a/6;d=v(cos(q),.15,sin(q));cone(v(-.1,3.95,0)+d*.80,v(-.1,3.95,0)+d*1.22,.13,'fff6a8',4)
    # Two lesser coils, bow and stern, and a striped awning
    for x in(1.75,-1.95):
        rod((x,.8,0),(x,1.75,0),.16,jit(CU),6,.12)
        for y in(1.15,1.45):rod((x,y-.05,0),(x,y+.05,0),.30,jit(CL),8)
        ball((x,1.95,0),.27,'a8f0ff',7,5)
    def awn(u,q):s=u*2-1;return v(-2.75+1.15*q,1.72-.18*s*s,s*.80)
    cloth(awn,lambda u,q:'f0b04a' if int(u*6)%2 else 'f4ead0',6,2)
    for z in(-.72,.72):rod((-2.7,.9,z),(-2.7,1.62,z),.04,'3a2460',4)

def breaker():
    # Short and heavy, orange as the real ones are, with a steel plough for a bow.
    P=[(-2.8,1.00,1.02),(-2.2,1.22,.96),(-1.1,1.36,.92),(.1,1.38,.94),(1.2,1.24,1.04),(2.0,.92,1.20),(2.55,.52,1.38),(2.8,.28,1.46)]
    hull(P,[INK,'b8401c','e2602a','f4ead0'],'9a7350','8a2f16')
    # Plough: two steel cheeks that meet in an edge, with teeth
    for s in(-1,1):
        a,b,c,d=v(1.7,-.1,s*1.16),v(1.75,1.10,s*1.12),v(3.55,1.45,0),v(3.25,-.1,0);q=[a,b,c,d] if s<0 else [d,c,b,a];face(jit('aebccc'),*q);face(jit('8d9bb0'),*q[::-1])
        for i in range(4):
            u=i/4;p=b*(1-u)+c*u;w=b*(1-u-.22)+c*(u+.22);m=(p+w)/2+v(.16,.34,s*.14);face(jit('e6eef6'),p,m,w);face(jit('c2ceda'),w,m,p)
    rod((3.28,-.1,0),(3.58,1.50,0),.10,jit('e6eef6'),5)
    # Deckhouse, bridge and two funnels
    box((-.35,1.28,0),(1.9,.74,1.5),'f4ead0');box((-.35,1.36,0),(1.96,.22,1.3),'4a6a86');box((-.35,1.72,0),(2.1,.12,1.7),'b8401c');box((.25,2.05,0),(.75,.55,1.1),'f4ead0');box((.30,2.10,0),(.78,.22,.94),'4a6a86');box((.25,2.38,0),(.95,.12,1.3),'b8401c')
    for x in(-.55,-1.15):rod((x,1.7,0),(x-.10,2.95,0),.30,jit(INK),8,.27);rod((x-.05,2.30,0),(x-.08,2.62,0),.315,jit('e2602a'),8,.30)
    rod((1.55,1.1,0),(1.55,3.2,0),.07,'4a3019',5,.04);q=[v(1.55,3.15,0),v(1.55,2.55,0),v(.65,2.86,.10)];face(jit('5fd0ff'),*q);face(jit('5fd0ff'),*q[::-1])
    for z in(-.62,.62):box((-2.05,1.12,z),(.62,.34,.42),'cfeaf6')

def lantern():
    # A thin dark boat under a lantern far too large for it.
    P=[(-3.1,.16,1.55),(-2.5,.50,1.02),(-1.4,.78,.74),(0.,.86,.66),(1.3,.72,.72),(2.3,.42,1.02),(2.9,.16,1.55),(3.1,.07,1.95)]
    hull(P,[INK,'1f3a3a','2c5250','54807a'],'6b7a70','16292a')
    q=[v(2.95,1.7,0),v(3.05,2.9,0),v(2.55,3.9,0),v(1.65,4.25,0),v(.85,4.05,0)]
    for (a,b),r in zip(zip(q,q[1:]),(.13,.12,.10,.08)):rod(a,b,r,jit('3a2c24'),6,r*.85)
    rod((.95,4.05,0),(.95,3.75,0),.03,INK,4)
    # Paper lantern: eight ribs, a cap above and below, a tassel
    o=v(.95,2.95,0);H=[(.78,.36),(.55,.72),(.18,.92),(-.22,.92),(-.58,.70),(-.80,.36)]
    for i,((y0,r0),(y1,r1)) in enumerate(zip(H,H[1:])):rod(o+Y*y1,o+Y*y0,r1,jit(('d8ffb0','c0ff8a','f4ffd8','c0ff8a','9be86a')[i],.03),9,r0,caps=False)
    for y in(.84,-.86):rod(o+Y*(y-.07),o+Y*(y+.07),.42,jit('7a2a2a'),8)
    rod(o-Y*.9,o-Y*1.45,.07,jit('d84a3a'),5,.11)
    # Two bare posts with rags aft
    rod((-1.2,.6,0),(-1.35,3.1,0),.075,'3a2c24',5,.04)
    def rag(u,q):s=u*2-1;return v(-1.25-.22*sin(pi*q),2.95-1.55*q-.22*abs(sin(u*9))*q,s*(.85-.12*q))
    cloth(rag,lambda u,q:None if (u>.62 and .35<q<.62) or (u<.28 and q>.78) else ('8fb0a8' if int(q*5)%2 else '6a8a86'),8,5)

def floe():
    with_=[(0,0,1.,.50),(.62,.48,.55,.95),(-.55,.52,.50,.72),(-.35,-.62,.60,1.05),(.58,-.50,.45,.66)]
    for x,z,r,h in with_:
        n=6;a=rng.uniform(0,1);lo=[v(x+r*1.1*cos(a+tau*k/n),-.15,z+r*1.1*sin(a+tau*k/n)) for k in range(n)];hi=[v(x+r*.55*cos(a+tau*k/n)+.1,h*(1+.22*(k%2)),z+r*.55*sin(a+tau*k/n)) for k in range(n)]
        for k in range(n):m=(k+1)%n;face(jit('8fd0ee' if k%2 else '6fb8e6'),lo[k],hi[k],hi[m],lo[m])
        face(jit('f6fdff',.02),*hi[::-1])

def orb():
    ball((0,0,0),.62,'c8f6ff',9,7,lambda d:'ffffff' if d[1]>.35 else None)
    for i in range(10):
        y=1-2*(i+.5)/10;a=i*2.4;d=v(np.sqrt(1-y*y)*cos(a),y,np.sqrt(1-y*y)*sin(a));cone(d*.55,d*1.12,.15,'fff27a' if i%2 else '8fe0ff',4)

def spark():
    n=5;P=[v((.5 if k%2==0 else .22)*cos(tau*k/10),0,(.5 if k%2==0 else .22)*sin(tau*k/10)) for k in range(10)]
    for k in range(10):a,b=P[k],P[(k+1)%10];face(jit('fff2a0',.03),a,Y*.20,b);face(jit('ffb83a'),b,-Y*.20,a)

CREATURE=dict(flyer=flyer,croc=croc,spitter=spitter,siren=siren,eel=eel,angler=angler,comet=comet)
if __name__=='__main__':
    only=sys.argv[1:]
    for name,make in CREATURE.items():
        if only and name not in only:continue
        make();geo.save('titan_'+name)
    for name,make,beam in(('volt_1',volt,1.10),('breaker_1',breaker,1.32),('lantern_1',lantern,.84)):
        if only and name[:-2] not in only:continue
        make();geo.save('tier_'+name);pieces(name,beam);shadow(name)
    if not only or 'small' in only:
        floe();geo.save('foe_floe');orb();geo.save('foe_orb');spark();geo.save('foe_spark')
        ball((0,0,0),.5,'ff7a1f',7,5,lambda q:'ffe27a' if q[1]>.2 else ('5a3038' if q[1]<-.55 else None));geo.save('foe_lava')
