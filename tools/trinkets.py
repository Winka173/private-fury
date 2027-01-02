"""Things somebody dropped into the bottle. Used by the islands (isles.py) and by the chart (atlas_world.py) of the Sea in a Bottle.
Every builder: (x, d, y, s, ...) like those of atlas_world: d is away from the reader, y the ground, s the size."""
from math import sin,cos,pi,tau
import numpy as np
import geometry as geo
from geometry import v,rod,face,lump,X,Y,Z
GLOW=200
flame=None      # isles.py sets it: there the flame is drawn by the game, on the chart it stays a cone
rng=np.random.default_rng(10)
def tint(c,a=.05):return geo.rgb(c)*rng.uniform(1-a,1+a)
def at(x,d,y=0,yaw=0,s=1):return geo.at((x,y,-d),yaw,s)
def two(c,*q,wind=0):face(c,*q,wind=wind);face(geo.rgb(c)*.9,*q[::-1],wind=wind)
def slab(x,y,z,w,h,l,c):geo.box(v(x,y,z),(w,h,l),c)
def turned(H,c,n=12,caps=True,w=0):
    """A lathe: [(height, radius)], colour by row or one colour."""
    for i,((y0,r0),(y1,r1)) in enumerate(zip(H,H[1:])):rod((0,y0,0),(0,y1,0),max(r0,.001),tint(c[i%len(c)] if isinstance(c,(tuple,list)) else c,.03),n,max(r1,.001),caps=False,wind=w)
    if caps and H[-1][1]>.02:k=c[-1] if isinstance(c,(tuple,list)) else c;y,r=H[-1];face(tint(k),*[v(r*cos(-tau*i/n),y,r*sin(-tau*i/n)) for i in range(n)])
def paperpalm(x,d,y,s=1.,yaw=None,c=('5fc46a','3fa355','8fdc84')):
    """A palm a child cut out of green paper: a rolled trunk, leaves with a sharp fold, never quite the same green."""
    yaw=rng.uniform(0,tau) if yaw is None else yaw
    with at(x,d,y,yaw,s):
        q=[v(.55*t*t,2.3*t,0) for t in np.linspace(0,1,5)]
        for i,(a,b) in enumerate(zip(q,q[1:])):rod(a,b,.15-.015*i,tint(('e9c79a','d9b07e')[i%2]),6,.135-.015*i,caps=False,wind=5*i)
        top=q[-1]
        for j in range(7):
            a=j*tau/7+.2;f=v(cos(a),0,sin(a));e=v(-sin(a),0,cos(a));k=c[j%3];m=top+f*.78+Y*.34;t=top+f*1.55-Y*.34
            for z,g in((1,1.),(-1,.84)):
                w=e*z*.34-Y*.16
                two(tint(k,.03)*g,top,m,m+w,top+f*.14+w*.2,wind=24);two(tint(k,.03)*g*.95,m,t,m+f*.34+w*.85-Y*.10,m+w,wind=40)
        for a in(.5,2.6):lump(top+v(.16*cos(a),-.16,.16*sin(a)),(.15,.15,.15),tint('e8863a'),8)
def thimble(x,d,y,s=1.,tip=0.,band='e0a840'):
    """Silver, open side down, pricked all over."""
    with at(x,d,y,rng.uniform(0,6),s):
        H=[(0,1.12),(.14,1.16),(.30,1.08),(.44,1.06),(1.5,.94),(2.3,.78),(2.62,.58),(2.74,.25)];turned(H,('b9c6d4','eef4fa',band,'cfdae6','dbe5ef','c3d0de','eef4fa'),16)
        for i,(h,n) in enumerate(((.66,16),(.94,16),(1.22,16),(1.50,15),(1.78,14),(2.06,12),(2.32,10))):
            r=np.interp(h,[p[0] for p in H],[p[1] for p in H])
            for k in range(n):a=tau*(k+.5*(i%2))/n;o=v(r*cos(a),h,r*sin(a))*1.005;e=v(-sin(a),0,cos(a))*.065;u=v(0,.085,0);face('7f8ea2',o-e-u,o-e+u,o+e+u,o+e-u)
def coins(x,d,y,n=5,s=1.,c=('f0bb45','ffdb78','cf8f2a'),lean=.10):
    """A pile of coins, none quite over the one below."""
    with at(x,d,y,0,s):
        h=0.;ox=oz=0.
        for i in range(n):
            k=c if i%3!=2 else ('c9d4e2','eef4fa','93a2b8');ox+=rng.uniform(-lean,lean);oz+=rng.uniform(-lean,lean);rod((ox,h,oz),(ox,h+.26,oz),1.05,tint(k[2]),14,caps=False);rod((ox,h+.06,oz),(ox,h+.20,oz),1.09,tint(k[0]),14,caps=False);face(tint(k[1]),*[v(ox+1.05*cos(-tau*j/14),h+.26,oz+1.05*sin(-tau*j/14)) for j in range(14)]);h+=.27
        face(tint(k[0]),*[v(ox+.78*cos(-tau*j/14),h+.005,oz+.78*sin(-tau*j/14)) for j in range(14)]);P=lambda a,r:v(ox+r*cos(a),h+.02,oz+r*sin(a))
        for j in range(5):a=tau*j/5;face(tint(k[1]),v(ox,h+.02,oz),P(a+.38,.26),P(a,.62),P(a-.38,.26))
    return h*s+y
def bigkey(x,d,y,s=1.,yaw=0.,c=('c98d3c','efc064','8a5a22')):
    """An old key stuck bit first in the sand. Small ships sail past the ring of its bow."""
    with at(x,d,y,yaw,s):
        a,b=v(-1.1,-.3,0),v(1.3,2.7,0);u=(b-a)/np.linalg.norm(b-a);n=v(-u[1],u[0],0);rod(a,b,.20,tint(c[0]),8,.18);rod(b-u*.5,b-u*.28,.30,tint(c[1]),8);rod(b-u*.15,b+u*.05,.34,tint(c[2]),8,.26)
        o=b+u*1.15;k=18;rod(a+u*.55,a+u*.56+n*.9,.15,tint(c[0]),4);rod(a+u*.95,a+u*.96+n*.7,.13,tint(c[1]),4);rod(a+u*.55+n*.9,a+u*.85+n*.85,.13,tint(c[0]),4)
        for i in range(k):p=lambda t:o+(u*cos(t)+n*sin(t)*.92)*1.0;rod(p(tau*i/k),p(tau*(i+1)/k),.20,tint(c[i%2]),7,caps=False)
        for t in(pi/2,-pi/2,0):q=o+(u*cos(t)+n*sin(t)*.92)*.72;lump(q,(.24,.24,.18),tint(c[1]),9)
def match(a,b,r=.10,lit=False,burnt=False):
    """A matchstick from a to b, head at b."""
    a,b=np.asarray(a,float),np.asarray(b,float);d=(b-a)/np.linalg.norm(b-a);k=d*(np.linalg.norm(b-a)*.28);rod(a,b-(k if burnt else 0),r,tint('ecc88c'),4)
    if burnt:rod(b-k,b,r*.95,'4a3a38',4,r*.6);lump(b,(r*1.7,)*3,'2e2628',9);return
    lump(b,(r*2.0,r*2.5,r*2.0),tint('e0402e'),10)
    if lit and flame:flame(*(b+Y*r*1.2),r*3.2)
    elif lit:rod(b+Y*r*.8,b+Y*r*5.6,r*1.9,'ffb23c',7,.01,wind=GLOW);rod(b+Y*r*.8,b+Y*r*3.9,r*1.25,'fff2b8',6,.01,wind=GLOW)
def matches(x,d,y,s=1.,n=3,lit=True):
    with at(x,d,y,0,s):
        for i in range(n):a=tau*i/n+.5;match((.62*cos(a),-.15,.62*sin(a)),(-.10*cos(a),2.3+.22*i,-.10*sin(a)),.105,lit and i==n-1,i==0 and n>2)
def knight(x,d,y,s=1.,yaw=0.,c=('f6e6c4','e3cb9b','bb9a68')):
    """A chess knight of turned boxwood that has looked out to sea for years."""
    with at(x,d,y,yaw,s):
        turned([(0,1.08),(.18,1.12),(.30,.96),(.42,1.0),(.56,.78),(.78,.62),(.92,.66),(1.0,.58)],c,14)
        # Neck and head: one outline, thick in the middle
        L=[(-.50,.95),(-.68,1.6),(-.58,2.35),(-.28,2.95),(.02,3.22),(.10,3.0),(.44,2.82),(.98,2.30),(1.06,2.02),(.84,1.86),(.42,2.06),(.20,1.92),(.40,1.45),(.52,.95)]
        m=v(0,2.1,0)
        for z in(-1,1):
            I=[v(px*.93,py*.985+.03,z*.36) for px,py in L];O=[v(px,py,0) for px,py in L];mid=v(-.05,1.95,z*.46)
            for i in range(len(L)):
                j=(i+1)%len(L);q=(I[i],I[j],mid);face(tint(c[i%2],.04),*(q if z>0 else q[::-1]));q=(O[i],O[j],I[j],I[i]);face(tint(c[1 if i%2 else 2],.04),*(q if z>0 else q[::-1]))
            o=v(.34,2.52,z*.42);face('2c2430',*[o+v(.085*cos(z*tau*k/7),.085*sin(z*tau*k/7),0) for k in range(7)])
            a,b,t=v(-.12,2.9,z*.14),v(.12,2.95,z*.12),v(-.08,3.42,z*.22);two(tint(c[0]),a,b,t);two(tint(c[2]),a,t,v(-.05,2.95,z*.30))
        for k in range(6):h=1.35+.30*k;px=np.interp(h,[1.6,2.35,2.95],[-.68,-.58,-.28]);face(tint(c[2]),v(px-.20,h+.08,0),v(px+.10,h+.26,.13),v(px+.10,h-.02,.13));face(tint(c[2]),v(px-.20,h+.08,0),v(px+.10,h-.02,-.13),v(px+.10,h+.26,-.13))
def rook(x,d,y,s=1.,c=('6a3f38','8a5548','4a2a28')):
    with at(x,d,y,0,s):
        turned([(0,.98),(.18,1.0),(.32,.84),(.5,.64),(1.5,.54),(1.66,.74),(1.80,.78),(2.05,.78)],c,12)
        for k in range(6):a=tau*k/6;slab(.62*cos(a),2.17,.62*sin(a),.30,.28,.30,tint(c[1]))
def spool(x,d,y,s=1.,c='e0524a',yaw=0.):
    """A reel of thread. Somebody has cut a door in it."""
    with at(x,d,y,yaw,s):
        w='e3bd84';turned([(0,1.0),(.20,1.0)],w,14);n=7
        for k in range(n):h=.22+1.3*k/n;rod((0,h,0),(0,h+.65/n,0),.66+.05*sin(pi*k/n),tint(c,.06),14,.74+.05*sin(pi*k/n),caps=False);rod((0,h+.65/n,0),(0,h+1.3/n,0),.74+.05*sin(pi*k/n),tint(c,.06),14,.66,caps=False)
        turned([(1.52,1.0),(1.72,1.0)],w,14);face('5a3a24',*[v(.22*cos(-tau*j/8),1.725,.22*sin(-tau*j/8)) for j in range(8)])
        slab(0,.44,.76,.42,.62,.10,'6a4028');slab(0,.80,.78,.56,.10,.14,w)
        for q in(-.46,.46):slab(q,.98,.62,.26,.26,.16,'4a3020');z=.71;face('ffcf70',v(q-.09,.89,z),v(q+.09,.89,z),v(q+.09,1.07,z),v(q-.09,1.07,z),wind=GLOW)
def matchbox(x,d,y,s=1.,yaw=0.,c=('3f8fb8','f6e2b4'),open_=.35):
    """A match box for a house: the tray pulled out a little makes the porch."""
    with at(x,d,y,yaw,s):
        slab(0,.55,0,1.9,1.10,1.25,tint('f4e6c8'));slab(0,.55,-.02,1.96,1.14,1.05,tint(c[0]));slab(0,1.125,-.02,1.5,.02,.78,tint(c[1]));slab(0,1.14,-.02,.86,.02,.44,tint('e2503e'))
        slab(0,.28,.60+open_*.5,1.72,.46,open_+.2,tint('e9d4a6'));slab(0,.53,.60+open_*.5,1.5,.03,open_,'8a6a48')
        for z in(-1,1):slab(z*.985,.55,-.02,.02,.80,.86,'7a4a34')
        slab(-.38,.74,.63,.36,.56,.05,'6a3c22');face('ffcf70',v(.20,.62,.64),v(.58,.62,.64),v(.58,.94,.64),v(.20,.94,.64),wind=GLOW);slab(.39,.78,.645,.04,.34,.02,'7a4a34')
def castle(x,d,y,s=1.,c=('f2d493','e6c27c','d3a960')):
    """A sand castle out of one bucket. The flags are cocktail sticks."""
    with at(x,d,y,0,s):
        def tower(px,pz,r,h,flag=None):
            with geo.at((px,0,pz)):
                turned([(0,r*1.12),(h*.5,r*1.02),(h,r*.92),(h+.02,r*1.06),(h+.20,r*1.02)],c,10)
                for k in range(5):a=tau*k/5+.3;slab(r*.84*cos(a),h+.30,r*.84*sin(a),r*.42,.22,r*.42,tint(c[0]))
                slab(0,h*.52,r*.98,r*.34,h*.20,.06,'8f6a3c')
                if flag:rod((0,h,0),(0,h+1.15,0),.035,'f4e6c8',4);two(flag,v(.02,h+1.12,0),v(.72,h+.92,.05),v(.02,h+.68,0),wind=40)
        for px,pz,r,h,f in((-1.35,.75,.46,1.05,None),(1.35,.75,.46,1.05,None),(-1.15,-.85,.50,1.45,'3f8fd0'),(1.15,-.85,.50,1.35,'f0b23c'),(0,-.25,.68,2.05,'e2503e')):tower(px,pz,r,h,f)
        for a,b in(((-1.35,.75),(1.35,.75)),((-1.35,.75),(-1.15,-.85)),((1.35,.75),(1.15,-.85)),((-1.15,-.85),(1.15,-.85))):
            a,b=np.array(a),np.array(b);n=6
            for i in range(n):p=a+(b-a)*(i+.5)/n;l=np.abs(b-a)/n;slab(p[0],.34+(.06 if i%2 else 0),p[1],max(.26,l[0]),.68+(.12 if i%2 else 0),max(.26,l[1]),tint(c[i%2]))
        slab(0,.28,.80,.5,.56,.36,'8f6a3c')
def watch(x,d,y,s=1.,hour=(10,9)):
    """A pocket watch on its back. It stopped a long time ago, at nine minutes past ten."""
    with at(x,d,y,0,s):
        turned([(-.35,3.0),(.0,3.45),(.30,3.52),(.50,3.36),(.62,3.16)],('a8742a','e0a83e','f6cc6a','ffe59a'),28,False);n=28
        Q=lambda r,h:[v(r*cos(-tau*k/n),h,r*sin(-tau*k/n)) for k in range(n)];A,B=Q(3.16,.62),Q(2.92,.44)
        for k in range(n):face(tint('d99a34'),A[k],A[(k+1)%n],B[(k+1)%n],B[k])
        face('fff6e0',*B);P=lambda a,r,h=.46:v(r*sin(a),h,-r*cos(a))
        for k in range(12):
            a=tau*k/12;w=.11 if k%3==0 else .06;t=.34 if k%3==0 else .20;e=v(cos(a),0,sin(a))*w;face('2c3558',P(a,2.70)-e,P(a,2.70-t)-e,P(a,2.70-t)+e,P(a,2.70)+e)
        for a,l,w in((tau*(hour[0]+hour[1]/60)/12,1.55,.16),(tau*hour[1]/60,2.25,.11)):e=v(cos(a),0,sin(a))*w;slab_=[P(a,-.35,.52)-e*.6,P(a,-.35,.52)+e*.6,P(a,l*.72,.52)+e*1.5,P(a,l,.52),P(a,l*.72,.52)-e*1.5];face('1e3f8a',*slab_[::-1]);face('1e3f8a',*slab_)
        turned([(.44,.24),(.62,.20)],'f0bb45',10)
        # Small second dial, crown and the ring for the chain
        o=v(0,.47,1.35);face('e9dcc0',*[o+v(.62*cos(-tau*k/14),0,.62*sin(-tau*k/14)) for k in range(14)]);slab(.14,.50,1.20,.05,.03,.52,'c8342e')
        rod((0,.12,-3.45),(0,.12,-4.15),.34,tint('e0a83e'),10);rod((0,.12,-4.1),(0,.12,-4.5),.46,tint('f6cc6a'),12)
        for i in range(12):a,b=pi*1.25*i/12-.4,pi*1.25*(i+1)/12-.4;p=lambda t:v(.95*cos(t),.12,-4.95-.72*sin(t));rod(p(a),p(b),.12,tint('e0a83e'),6,caps=False)
def links(x,d,path,s=1.,c=('f6cc6a','d99a34')):
    """A chain that trails away through the water."""
    for i,(a,b) in enumerate(zip(path,path[1:])):
        for k in range(6):
            p=lambda t:v(x+a[0]+(b[0]-a[0])*.5+cos(t)*.30*s,.06+(.10*sin(t) if i%2 else 0),-(d+a[1]+(b[1]-a[1])*.5)+sin(t)*(.18 if i%2==0 else .10)*s);rod(p(tau*k/6),p(tau*(k+1)/6),.07*s,tint(c[i%2]),5,caps=False)
def button_(x,d,y,s=1.,c='3fa7c8'):
    with at(x,d,y,rng.uniform(0,6),s):
        turned([(0,1.0),(.10,1.06),(.24,.96)],c,16,False);n=16;Q=lambda r,h:[v(r*cos(-tau*k/n),h,r*sin(-tau*k/n)) for k in range(n)];A,B=Q(.96,.24),Q(.74,.15)
        for k in range(n):face(tint(c)*1.08,A[k],A[(k+1)%n],B[(k+1)%n],B[k])
        face(tint(c)*.95,*B)
        for a in range(4):o=v(.28*cos(a*pi/2+.78),.16,.28*sin(a*pi/2+.78));face('1e2434',*[o+v(.12*cos(-tau*k/7),0,.12*sin(-tau*k/7)) for k in range(7)])
def marble(x,d,y,r=.8,c=('4fc8d8','f6f2e4','e2604a')):
    """Glass with a twist of colour inside."""
    with at(x,d,y+r*.8,1.,1.):
        m,n=7,12;P=lambda i,j:r*v(sin(pi*j/m)*cos(tau*i/n),cos(pi*j/m),sin(pi*j/m)*sin(tau*i/n))
        for j in range(m):
            for i in range(n):q=[P(i,j),P(i+1,j),P(i+1,j+1),P(i,j+1)];k=c[((i+j)//2)%3];q=[a for a,b in zip(q,q[1:]+q[:1]) if np.linalg.norm(a-b)>1e-6];face(tint(k,.04),*q)
def pencil(a,b,r=.22,c='f0b53a'):
    a,b=np.asarray(a,float),np.asarray(b,float);d=b-a;rod(a,a+d*.08,r,tint('f08a8a'),6);rod(a+d*.08,a+d*.14,r*1.05,tint('c3ccd8'),6);rod(a+d*.14,a+d*.82,r,tint(c),6);rod(a+d*.82,a+d*.96,r,tint('ecc88c'),6,r*.28);rod(a+d*.96,b,r*.28,'2b2f45',6,.01)
def die(x,d,y,s=1.,yaw=.4):
    with at(x,d,y,yaw,s):
        slab(0,.6,0,1.2,1.2,1.2,tint('fff6e6',.02));dot=lambda o,e,f,c='2b2f45':face(c,*[o+(e*cos(tau*k/7)+f*sin(tau*k/7))*.12 for k in range(7)])
        for a,b in((-.3,-.3),(.3,.3),(-.3,.3),(.3,-.3),(0,0)):dot(v(a,1.205,b),X,-Z)
        for a,b in((-.28,.28),(.28,-.28)):dot(v(a,.6+b,.605),X,Y)
        for a in(-.3,0,.3):dot(v(.605,.6+a,-a),-Z,Y)
def peg(x,d,y,s=1.,yaw=0.,c='e9c48a'):
    """A clothes peg that learned to be a bridge."""
    with at(x,d,y,yaw,s):
        for z in(-1,1):
            for a,b in(((-1.5,.30,z*.10),(0,.42,z*.26)),((0,.42,z*.26),(1.5,.34,z*.34))):rod(a,b,.16,tint(c),4)
        rod((0,.42,-.42),(0,.42,.42),.13,tint('9fb0c4'),7)
def nib(x,d,y,s=1.,yaw=0.):
    """A steel pen nib, point up: a good spire."""
    with at(x,d,y,yaw,s):
        for z in(-1,1):q=[v(-.02,3.1,0),v(0,.0,z*.34),v(-.22,.0,z*.52),v(-.26,1.7,z*.50)];two(tint('d9a441' if z>0 else 'f6d27e'),*q)
        rod((0,1.15,-.01),(.05,1.15,.0),.14,'3a2a1a',8)
