"""The two enemies of the Sky Sea and the loose things of its rulers. All made here.
python tools/foes_sky.py   then   bake.gd -- titan_owl  (tier_chime, shade_tier_chime, wreck_tier_chime, sky_)
Axes and materials as in tools/foes_sea.py. The lids of the owl are part 1: rigged.gdshader lifts them off the eyes."""
import sys
from math import sin,cos,pi,tau
import numpy as np
import geometry as geo
from geometry import v,box,rod,face,X,Y,Z
from foes import hull,ball,cloth,jit,pieces,shadow,rng,INK,IRON,STEEL,BRASS,RED,BONE
from foes_sea import tagged,loft,leaf,cone,HIDE,FIN,HORN,EYE,GLOW

def owl():
    """A great owl of the upper air, wings spread low over the clouds. Most of it is eyes."""
    P,L,C,K,G='5b4a9e','8a78d6','fff0d8','332a66','ffcf5a'
    with tagged(HIDE):
        loft([(-1.55,.50,.14,.16,.12),(-1.05,.62,.50,.44,.34),(-.35,.72,.74,.62,.46),(.35,.80,.70,.60,.44),(.80,.86,.52,.46,.36)],lambda i,k:(P if (i+k)%2 else K) if k<4 else C,10)
        # Head: wide and round, a cream heart for a face
        H=[(.25,1.28,.62,.50,.42),(.60,1.36,1.02,.74,.62),(1.05,1.34,1.14,.80,.70),(1.45,1.26,1.00,.66,.62),(1.72,1.16,.66,.40,.46)]
        loft(H,lambda i,k:P if i<2 else (L if k in(1,2,3) and i==2 else C),10)
    with tagged(HIDE):
        for z in(-1,1):
            # Tufts over the ears, like drawn-up brows
            for q0,q1,w,c in((v(1.35,2.02,z*.34),v(.45,2.72,z*1.28),.20,K),(v(1.20,1.98,z*.50),v(.20,2.34,z*1.52),.17,L)):
                d=(q1-q0)/np.linalg.norm(q1-q0);n=np.cross(d,Y);n/=np.linalg.norm(n);m=q0+(q1-q0)*.35
                for a,b in((m+n*w,m+Y*w*.9),(m+Y*w*.9,m-n*w),(m-n*w,m-Y*w*.5),(m-Y*w*.5,m+n*w)):face(jit(c),q0,a,b);face(jit(c),a,q1,b)
    with tagged(HORN):
        for a,b in(((1.80,1.34,0),(2.16,.86,0)),):
            for z in(-1,1):face(jit(G),v(*a)+Z*z*.02,v(1.74,1.00,z*.20),v(*b));face(jit('c98a2a'),v(*a)+Z*z*.02,v(*b),v(1.74,1.00,z*.20))
    # Eyes: two discs turned up to the sky, gold round black, and a lid on each
    for z in(-1,1):
        o=v(1.50,1.72,z*.50);n=v(.66,.72,z*.16);n/=np.linalg.norm(n);e=np.cross(n,Z);e/=np.linalg.norm(e);f=np.cross(e,n);ring=lambda r,h,m=10:[o+n*h+(e*cos(tau*k/m)+f*sin(tau*k/m))*r for k in range(m)]
        with tagged(HIDE):A,B=ring(.56,-.10),ring(.50,.10);[face(jit(K),A[k],A[(k+1)%10],B[(k+1)%10],B[k]) for k in range(10)]
        with tagged(EYE):
            A,B,D=ring(.50,.10),ring(.27,.19),ring(.27,.20)
            for k in range(10):face(jit('ffd84a' if k%2 else 'ffc02e',.02),A[k],A[(k+1)%10],B[(k+1)%10],B[k])
            face(INK,*D);g_=[q*.30+(o+n*.24+e*.10+f*.08)*.70 for q in D];face('ffffff',*g_)
        with tagged(HIDE,1):
            A,B=ring(.55,.16),ring(.30,.30);top=o+n*.33
            for k in range(10):face(jit(L if k%2 else P),A[k],A[(k+1)%10],B[(k+1)%10],B[k]);face(jit(L),B[k],B[(k+1)%10],top)
    # Wings: one broad sheet in three bands, coverts, secondaries and long flight feathers, each feather with its own point
    for s in(-1,1):
        n=7;Zs=[.50+2.85*(k/n)**.92 for k in range(n+1)];lead=lambda z:.95+.42*sin(pi*min(1,z/2.5))-.50*max(0,z-1.9)**1.6;high=lambda z:.92+.10*sin(pi*z/3.3)
        b1=lambda z:lead(z)-.52+.05*z;b2=lambda z:lead(z)-1.18+.10*z;end=lambda z:lead(z)-2.15+.30*abs(z-2.2)**1.2
        Q=lambda x,z,d=0.:v(x,high(z)-d,s*z)
        def flat(c,*q):face(jit(c),*(q if s>0 else q[::-1]))
        with tagged(FIN):
            for k in range(n):
                z0,z1=Zs[k],Zs[k+1];m=(z0+z1)/2
                flat(K if k%2 else P,Q(lead(z0),z0),Q(lead(z1),z1),Q(b1(z1),z1,-.05),Q(b1(z0),z0,-.05))
                flat(P if k%2 else L,Q(b1(z0),z0,-.03),Q(b1(z1),z1,-.03),Q(b2(z1)-.02,z1,.03),Q(b2(m)-.22,m,.03),Q(b2(z0)-.02,z0,.03))
                flat('c4b6ff' if k%2 else 'a594ee',Q(b2(z0)+.06,z0,.06),Q(b2(z1)+.06,z1,.06),Q(end(z1)+.34,z1-.03,.12),Q(end(m)-.10,m+.06,.14),Q(end(z0)+.34,z0+.03,.12))
            # The long finger feathers at the tip
            for k in range(3):z=Zs[-1]-.10*k;a=Q(lead(z)-.10-.34*k,z-.05);t=Q(lead(z)-.55-.62*k,z+.72-.16*k,.10);flat('c4b6ff' if k%2==0 else L,a,t,Q(lead(z)-.46-.36*k,z-.08,.02))
        with tagged(FIN):
            for k in range(5):
                a=(k-2)*.26;leaf(L if k%2 else K,v(-1.30,.56,a*.6),v(-2.35-.25*(2-abs(k-2)),.42,a*1.6+.12),v(-2.35-.25*(2-abs(k-2)),.42,a*1.6-.12))
        with tagged(GLOW):
            for x,z,r in((.85,1.05,.13),(.80,1.95,.12),(.35,2.70,.13)):
                o=v(x,1.10,s*z)
                for k in range(8):
                    q=lambda m:o+v(cos(tau*m/8),0,sin(tau*m/8))*r*(1.5 if m%2==0 else .5);face(jit('ffe9a8',.02),q(k),o+Y*.05,q(k+1))

def chime():
    """A bell founder's barge: a bell far too great for it hangs in a gilded arch amidships."""
    P=[(-2.85,.70,1.16),(-2.3,1.00,1.00),(-1.3,1.20,.86),(0.,1.24,.82),(1.2,1.06,.90),(2.1,.70,1.08),(2.75,.30,1.32),(2.98,.10,1.46)]
    hull(P,[INK,'7a3f78','96528e','f6dca0'],'c69a78','5c2c5c')
    GOLD_,LIT='dfa03c','ffd470'
    # The arch: two curved posts a side that meet over the bell
    for x in(-.95,.95):
        q=[v(x,.78,-1.05),v(x*1.05,1.9,-1.30),v(x*.80,3.05,-1.05),v(x*.35,3.75,-.45),v(0,3.95,0)]
        for s in(-1,1):
            r=[p*v(1,1,-s) for p in q]
            for (a,b),w in zip(zip(r,r[1:]),(.15,.14,.13,.12)):rod(a,b,w,jit('f4ead0'),6,w*.94)
    rod((-.30,3.95,0),(.30,3.95,0),.20,jit(GOLD_),8);cone(v(0,3.95,0),v(0,4.75,0),.22,LIT,5)
    # The bell, mouth down, with a pale band and the clapper under it
    H=[(3.70,.20),(3.55,.44),(3.15,.58),(2.55,.68),(2.05,.84),(1.72,1.10),(1.60,1.10)]
    for i,((y0,r0),(y1,r1)) in enumerate(zip(H,H[1:])):rod((0,y1,0),(0,y0,0),r1,jit((LIT,GOLD_,LIT,'fff0c0',GOLD_,'b87a28')[i],.04),12,r0,caps=False)
    face('5a3416',*[v(1.0*cos(tau*k/12),1.63,1.0*sin(tau*k/12)) for k in range(12)]);ball((0,1.50,0),.26,'5a4650',7,5)
    for k in range(5):
        a=tau*k/5+.3;o=v(.69*cos(a),2.45,.69*sin(a));n=v(cos(a),0,sin(a));t=v(-sin(a),0,cos(a))
        for m in range(5):q=lambda j:o+(t*sin(tau*j/5)+Y*cos(tau*j/5))*.24;p=lambda j:o+(t*sin(tau*(j+.5)/5)+Y*cos(tau*(j+.5)/5))*.10;face(jit('c8578f'),o+n*.06,q(m),p(m));face(jit('c8578f'),o+n*.06,p(m),q(m+1))
    # Ropes to the deck, two small bells on the bow, a rose awning aft
    for s in(-1,1):rod((.10,1.72,s*.70),(1.75,1.05,s*.42),.03,'6a4a3a',4);rod((-.10,1.72,s*.70),(-1.55,1.0,s*.62),.03,'6a4a3a',4)
    rod((2.15,1.0,0),(2.35,2.25,0),.07,'f4ead0',5,.05);rod((2.30,2.12,-.50),(2.30,2.12,.50),.05,jit(GOLD_),5)
    for s in(-1,1):rod((2.30,1.72,s*.42),(2.30,2.08,s*.42),.19,jit(LIT),7,.07,caps=False)
    def awn(u,q):w=u*2-1;return v(-2.75+1.35*q,2.05-.30*w*w+.10*q,w*.92)
    cloth(awn,lambda u,q:'f07aa4' if int(u*6)%2 else 'fff0e0',6,3)
    for z in(-.80,.80):
        for x in(-2.65,-1.5):rod((x,.9,z),(x,1.80,z),.05,'f4ead0',4)

def crystal(a,b,w,cols,k=6,belly=.42):
    a,b=v(*a),v(*b);d=(b-a)/np.linalg.norm(b-a);e=np.cross(d,Z if abs(d[2])<.8 else X);e/=np.linalg.norm(e);f=np.cross(d,e);m=a+(b-a)*belly;R=[m+(e*cos(tau*i/k)+f*sin(tau*i/k))*w for i in range(k)]
    for i in range(k):face(jit(cols[i%len(cols)],.03),a,R[(i+1)%k],R[i]);face(jit(cols[(i+1)%len(cols)],.03),b,R[i],R[(i+1)%k])
def shard_():crystal((0,-.62,0),(0,.92,0),.34,('ffffff','c8c8c8','e6e6e6'))
def dart():crystal((-1.5,0,0),(.75,0,0),.26,('ffffff','dcdcdc'),5,.72);[crystal((.30,0,0),(.30+.1*cos(tau*k/5),.62*cos(tau*k/5),.62*sin(tau*k/5)),.14,('ffffff','d0d0d0'),4,.3) for k in range(5)]
def beam():
    """One metre of light along x, to be stretched."""
    for r,c in((.5,'8a8a8a'),(.22,'ffffff')):
        n=6;A,B=[[v(x,r*cos(tau*k/n),r*sin(tau*k/n)) for k in range(n)] for x in(0,1)]
        for k in range(n):face(c,A[k],B[k],B[(k+1)%n],A[(k+1)%n])
def mother():
    """The Mother Star: eight long rays and eight short round a burning heart."""
    ball((0,0,0),.62,'ffffff',10,7)
    for k in range(8):a=tau*k/8;l=(2.6,1.35)[k%2];crystal((0,0,0),(0,l*cos(a),l*sin(a)),.30 if k%2==0 else .24,('ffffff','e2e2e2'),4,.22)
    for s in(-1,1):crystal((0,0,0),(s*1.5,0,0),.30,('ffffff','e2e2e2'),4,.22)

if __name__=='__main__':
    only=sys.argv[1:]
    if not only or 'owl' in only:owl();geo.save('titan_owl')
    if not only or 'chime' in only:chime();geo.save('tier_chime_1');pieces('chime_1',1.20);shadow('chime_1')
    if not only or 'small' in only:
        for name,make in(('shard',shard_),('dart',dart),('beam',beam),('mother',mother)):make();geo.save('sky_'+name)
