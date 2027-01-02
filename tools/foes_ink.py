"""The Living Chart: its two enemies and the loose things on the paper. All made here.
python tools/foes_ink.py [squid kite small]   then   bake.gd -- titan_squid  (tier_kite, shade_tier_kite, wreck_tier_kite, chart_)
Axes as in tools/foes.py. The squid goes through rigged.gdshader (parts on a hinge: 1 the two long arms), the rest through paint.gdshader."""
import sys
from math import sin,cos,pi,tau
import numpy as np
import geometry as geo
from geometry import v,box,rod,face,X,Y,Z
from foes import hull,ball,cloth,jit,pieces,shadow,rng,INK,IRON,STEEL,BRASS,RED,BONE
from foes_sea import cone,tagged,loft,leaf,HIDE,FIN,HORN,EYE,GLOW,MOUTH,METAL
from foes_jar import both,unit
NAVY,DEEP,BLUE,SKY='1a2450','2a3c80','4a68b8','8fb0e6';PAPER,CREAM,SHADE='f8e9c4','ecd5a2','cba66a';GOLD,RICH='f6c24a','c98a2a'

def squid():
    """An ink squid. Its mantle ends in a nib: whoever drew it did not lift the pen in time."""
    with tagged(HIDE):
        # Mantle: leans back and up, like a hat in the wind
        n=9;C=[((.35,.55),.92),((.0,.95),1.12),((-.45,1.45),1.10),((-.95,1.95),.84),((-1.45,2.42),.50),((-1.75,2.70),.30)];d=unit(v(-1.,1.,0));u=unit(v(1.,1.,0))
        P=[[v(x,y,0)+u*r*cos(tau*(k+.5)/n)+Z*r*sin(tau*(k+.5)/n) for k in range(n)] for (x,y),r in C]
        for i in range(len(P)-1):
            for k in range(n):face(jit((DEEP,BLUE,NAVY)[(i+k)%3] if k not in(0,8) else (SKY,BLUE)[i%2],.05),P[i][k],P[i][(k+1)%n],P[i+1][(k+1)%n],P[i+1][k])
        # Head under it
        loft([(-.75,.35,.62,.45,.40),(-.2,.38,.98,.52,.46),(.45,.38,1.02,.50,.46),(.95,.34,.78,.40,.40),(1.2,.30,.40,.24,.24)],lambda i,k:BLUE if k<4 else CREAM)
    with tagged(FIN):
        # Ears of the mantle, scalloped
        for s in(-1,1):
            a,b=v(-.75,1.75,s*.80),v(-1.55,2.5,s*.35)
            for k,q in enumerate((v(-.85,2.05,s*1.75),v(-1.45,2.55,s*1.62))):leaf((SKY,BLUE)[k],a+(b-a)*.5*k,q,a+(b-a)*(.5+.5*k))
    with tagged(METAL):
        # The nib, split, gold, with a drop at the slit
        o=v(-1.72,2.67,0)
        rod(o,o+d*.26,.34,jit(RICH),8,.34)
        for s in(-1,1):both(jit(GOLD if s>0 else 'ffdf8c',.02),o+d*.24+Z*s*.33+u*.05,o+d*.62+Z*s*.27+u*.14,o+d*1.35,o+d*.3+u*.26);both(jit(RICH,.02),o+d*.24+Z*s*.33,o+d*1.35,o+d*.3-u*.2)
        rod(o+d*.5+u*.20,o+d*.62+u*.2,.07,NAVY,6)
    with tagged(EYE):
        for z in(-1,1):ball((.86,.78,z*.58),.40,'fff6dc',8,6,lambda q:NAVY if q[0]>.72 and abs(q[1]-.15)<.5 else (GOLD if q[0]>.45 else None))
    with tagged(HIDE):
        # Six short arms with curled ends, a pale underside
        for j,a in enumerate((-2.35,-1.5,-.85,.85,1.5,2.35)):
            f=v(cos(a),0,sin(a));q=[f*.75+Y*.25,f*1.45+Y*.30,f*2.05+Y*.05,f*2.45+Y*.35,f*2.30+Y*.68,f*2.05+Y*.62]
            for i,(b,c) in enumerate(zip(q,q[1:])):rod(b,c,.27-.045*i,jit((BLUE,DEEP)[(i+j)%2]),6,.225-.045*i,caps=i==4)
            for i in(1,2,3):ball(q[i]+f*.02-Y*.10+Z*.0,.10,CREAM,5,3)
    with tagged(HIDE,1):
        for s in(-1,1):
            q=[v(1.0,.25,s*.42),v(1.75,.34,s*.70),v(2.45,.20,s*.62),v(3.0,.22,s*.45)]
            for i,(b,c) in enumerate(zip(q,q[1:])):rod(b,c,.19-.03*i,jit((DEEP,BLUE)[i%2]),6,.16-.03*i)
            with geo.at(q[-1],0,1.):loft([(-.10,0,.12,.10,.10),(.25,.02,.30,.14,.12),(.62,.0,.05,.04,.04)],lambda i,k:SKY if k<4 else CREAM)

def kite():
    """A light outrigger of bamboo and rolled charts. Its kite is a part of its own (chart_kite), on a string from the reel."""
    BAM,KNOT='d9b45c','a87a30'
    P=[(-2.75,.10,.78),(-2.1,.40,.60),(-1.1,.60,.50),(.2,.64,.50),(1.3,.50,.60),(2.2,.28,.84),(2.95,.04,1.20)]
    hull(P,['5a3a22','c98a3e','e8b45a','fff0cc'],'f0d9a4','b8402e','3a2a20')
    # Charts rolled up along the gunwales, and the two floats: bigger rolls
    def roll(a,b,r,k=0):
        a,b=np.asarray(a,float),np.asarray(b,float);rod(a,b,r,jit(PAPER,.02),9);m=unit(b-a)
        for t in(.12,.86):q=a+(b-a)*t;rod(q,q+m*.12,r*1.06,jit(('c83a2c','3558a8')[k]),9,caps=False)
        for q,s in((a,-1),(b,1)):rod(q,q+m*s*.03,r*.55,SHADE,7)
    for s in(-1,1):
        roll((-1.9,.10,s*1.62),(2.0,.16,s*1.62),.27,0);cone((2.0,.16,s*1.62),(2.75,.34,s*1.62),.26,CREAM,9)
        for x in(-1.1,1.0):
            rod((x,.72,s*.25),(x,.86,s*1.0),.07,jit(BAM),5);rod((x,.86,s*1.0),(x,.28,s*1.62),.07,jit(BAM),5);ball((x,.86,s*1.0),.10,KNOT,5,4)
    roll((-1.95,.92,-.0),(-.7,.92,.0),.20,1);roll((-1.85,1.22,.06),(-.9,1.22,.02),.15,0)
    # Mast of bamboo with a big reel, a fan of paper for a sail
    rod((.25,.5,0),(.25,2.55,0),.09,jit(BAM),6,.06)
    for h in(1.0,1.6,2.2):rod((.25,h,0),(.25,h+.06,0),.12,KNOT,6)
    n=7;o=v(.10,.80,0)
    for k in range(n):
        a=lambda k:pi*(.10+.80*k/n);q=lambda k,r,b=0.:o+v(-.22-b,r*sin(a(k)),r*cos(a(k)));m=(q(k,2.05)+q(k+1,2.05))/2+v(-.16,0,0);both(jit((PAPER,'f2c9a0','e2604a')[k%3],.02),q(k,.25),q(k,2.05),m);both(jit((PAPER,'e9b98c','c94a38')[k%3],.02),q(k,.25),m,q(k+1,2.05),q(k+1,.25));rod(q(k,.2),q(k,2.15),.03,KNOT,4,caps=False)
    for z in(-.34,.34):rod((1.35,.92,z-.04),(1.35,.92,z+.04),.44,jit('b8402e'),10)
    rod((1.35,.92,-.34),(1.35,.92,.34),.26,jit('fff0cc'),9)
    for s in(-1,1):rod((1.35,.45,s*.42),(1.35,1.05,s*.42),.06,jit(BAM),5)
    rod((-2.6,.7,0),(-2.75,1.9,0),.05,KNOT,4);both(jit('3558a8'),v(-2.75,1.88,0),v(-3.5,1.72,.12),v(-2.72,1.45,0))

# ---- loose things -------------------------------------------------------------------------
def kite_sail():
    """The kite: a ray of painted paper, its bridle at the origin, nose along x."""
    N,L,R,T=v(1.5,.30,0),v(.15,.42,1.75),v(.15,.42,-1.75),v(-1.75,.05,0);M=v(.15,.72,0)
    for a,b,c in((N,L,'f8e9c4'),(R,N,'f8e9c4'),(L,T,'e2503a'),(T,R,'e2503a')):both(jit(c,.02),a,b,M)
    # One big eye on each wing, and a blue coast
    for s in(-1,1):
        o=v(.30,.62,s*.78);r=lambda q,h:[o+v(q*cos(tau*k/9),h-.18*abs(q*sin(tau*k/9)+.0)*0-.17*(s*q*sin(tau*k/9)),q*sin(tau*k/9)) for k in range(9)];both('fffdf0',*r(.36,.05));both('1a2450',*r(.18,.08))
        both('3558a8',v(1.25,.36,s*.10),v(.45,.44,s*1.25),v(.30,.47,s*1.25),v(1.0,.45,s*.10))
    rod(N,M,.04,'7a4a20',4);rod(M,T,.04,'7a4a20',4);rod(L,M,.04,'7a4a20',4);rod(R,M,.04,'7a4a20',4)
    # The tail: bows on a cord
    q=T
    for k in range(5):
        p=q+v(-.72,-.06,.26*(1 if k%2 else -1));rod(q,p,.025,'7a4a20',3,caps=False);c=('f6c24a','3558a8','e2503a')[k%3]
        for s in(-1,1):both(jit(c),p,p+v(.18,.10,.34*s),p+v(-.18,.10,.34*s))
        q=p
def string():rod((0,0,0),(1,0,0),.5,'fff4d8',4,caps=False)
def drop():
    """A blot on its way."""
    ball((0,0,0),.62,NAVY,8,6,lambda q:SKY if q[1]>.62 and q[2]<0 else (DEEP if q[1]>.1 else None));cone((-.35,.0,0),(-1.5,.1,0),.44,DEEP,7)
def cross():
    """X marks the spot: two strokes of red lacquer, a wooden board under each."""
    for a in(pi/4,-pi/4):
        with geo.at((0,0,0),a):box(v(0,-.02,0),(3.3,.16,.86),jit('7d4f22'));box(v(0,.10,0),(3.1,.14,.66),jit('d8352a'));box(v(0,.175,0),(2.8,.03,.20),jit('ff7a5e'))
def scrap():
    """A corner torn out of the chart, adrift."""
    q=[v(-1.1,0,-.8),v(.2,.05,-1.0),v(1.15,0,-.6),v(.95,.10,.3),v(1.2,0,.9),v(-.2,.06,.8),v(-1.0,0,.95),v(-.85,.08,.1)];m=v(0,.12,0)
    for i in range(8):both(jit((PAPER,CREAM)[i%2],.02),q[i],q[(i+1)%8],m)
    both('8fb58a',v(-.5,.15,-.4),v(.3,.17,-.45),v(.45,.15,.1),v(-.2,.17,.2));both('3558a8',v(-.7,.15,.35),v(.6,.15,.45),v(.6,.15,.52),v(-.7,.15,.43))
def fang():
    """A reef somebody drew a moment ago: ink stone with edges of bare paper."""
    for x,z,s,h in((0,0,1.,1.5),(-.85,.45,.62,.9),(.80,.52,.66,1.05),(.35,-.80,.58,.75),(-.60,-.62,.50,.6)):
        n=6;t=v(x+.12*s,h*1.15,z-.08*s);b=[v(x+s*.86*cos(tau*k/n+x),-.15,z+s*.80*sin(tau*k/n+x)) for k in range(n)];m=[v(x+s*.56*cos(tau*k/n+x+.3),h*.62,z+s*.52*sin(tau*k/n+x+.3)) for k in range(n)]
        for k in range(n):
            j=(k+1)%n;c=('5a6fa6','7f93c0','43568c')[k%3]
            for q in((b[k],m[k],b[j]),(b[j],m[k],m[j])):face(jit(c,.05),*q)
            face(jit(PAPER if k%2 else 'dfe2e6',.03),m[k],t,m[j])
def hump():
    """One loop of the Margin Beast, out of the water and back in. Along x, two units and a half to each side."""
    n=9;m=8;R=[]
    for i in range(n+1):
        a=pi*i/n;c=v(-1.9*cos(a),1.75*sin(a)-.25,0);o=v(-cos(a),sin(a),0);r=.62+.16*sin(a);R.append([c+o*r*cos(tau*(k+.5)/m)+Z*r*1.05*sin(tau*(k+.5)/m) for k in range(m)])
    for i in range(n):
        for k in range(m):b=min(k,m-1-k);face(jit((DEEP,'4a6cb4','7fa3d6' if i%2 else '4a6cb4',CREAM if i%2 else PAPER)[b] if i%3 else (NAVY,DEEP,DEEP,SHADE)[b],.03),R[i][k],R[i+1][k],R[i+1][(k+1)%m],R[i][(k+1)%m])
    for i in range(1,n):
        a=pi*(i+.0)/n;o=v(-cos(a),sin(a),0);t=v(-sin(a),-cos(a),0)*-1;b=v(-1.9*cos(a),1.75*sin(a)-.25,0)+o*.70;both(jit(('e2503a','b8301f')[i%2]),b-t*.28,b+o*.62-t*.12,b+t*.28)
def page():
    """Half a fold of the sheet: one unit along x, one unit out along z. Both faces carry the map."""
    n,m=12,3
    for i in range(n):
        for j in range(m):
            q=[v((i+a)/n,0,(j+b)/m) for a,b in((0,0),(1,0),(1,1),(0,1))];c=('f6e3b4','ecd29c')[(i+j)%2];face(jit(c,.02),*q);face(jit(SHADE,.03),*q[::-1])
    h=.012
    for x0,z0,x1,z1,w,c in((0,.30,1,.62,.02,'3558a8'),(0,.80,1,.42,.02,'c0392b'),(0,.06,1,.06,.02,NAVY),(0,.965,1,.965,.03,NAVY)):
        a,b=v(x0,0,z0),v(x1,0,z1)
        for y in(h,-h):q=[a+Y*y,b+Y*y,b+Y*y+Z*w*2,a+Y*y+Z*w*2];both(c,*q)
    for cx,cz in((.22,.45),(.62,.66),(.82,.25)):
        for y in(h*1.4,-h*1.4):both('8fb58a',*[v(cx+.055*cos(tau*k/6)*(1+.3*(k%2)),y,cz+.13*sin(tau*k/6)*(1+.3*(k%2))) for k in range(6)])
SMALL=dict(hump=hump,page=page,kite=kite_sail,string=string,drop=drop,cross=cross,scrap=scrap,fang=fang)
if __name__=='__main__':
    only=sys.argv[1:];want=lambda k:not only or k in only
    if want('squid'):squid();geo.save('titan_squid')
    if want('kite'):kite();geo.save('tier_kite_1');pieces('kite_1',.64);shadow('kite_1')
    if want('small'):
        for name,make in SMALL.items():make();geo.save('chart_'+name)
