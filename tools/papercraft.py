"""What a mapmaker puts on his sheet, standing up. Used by the islands (isles.py) and by the chart (atlas_world.py) of the Living Chart.
Every builder: (x, d, y, s, ...) like those of atlas_world: d is away from the reader, y the ground, s the size."""
from math import sin,cos,pi,tau
import numpy as np
import geometry as geo
from geometry import v,rod,face,lump,X,Y,Z
from trinkets import at,two,slab,turned,GLOW
rng=np.random.default_rng(12)
def tint(c,a=.04):return geo.rgb(c)*rng.uniform(1-a,1+a)
PAPER,CREAM,SHADE,INK,BLUE,RED='fbeecb','efd9a8','cfae72','2b3a72','4a66ad','d8452f'
GREENS=('bfe295','a8d084','d2eaaa')
def stroke(a,b,w=.05,c=INK,up=Y):
    """A pen stroke that lies on a face: a thin flat bar."""
    a,b=np.asarray(a,float),np.asarray(b,float);d=(b-a)/max(1e-6,np.linalg.norm(b-a));s=np.cross(d,up);s=s/max(1e-6,np.linalg.norm(s))*w*.5;two(c,a-s,a+s,b+s*.3,b-s*.3)
def peak(x,d,y,s=1.,h=2.4,lean=.12,c=('f6e6bf','dcc08a','c7a468'),snow=True,n=7):
    """The sign for a mountain: lit on one side, hatched on the other."""
    with at(x,d,y,rng.uniform(-.3,.3),s):
        t=v(lean,h,-.05);R=lambda q,hh,k:v(q*cos(tau*k/n+.3)*(1+.10*(k%2)),hh,q*.8*sin(tau*k/n+.3)*(1+.10*(k%2)))
        for k in range(n):
            a,b=R(1.12,-.15,k),R(1.12,-.15,k+1);m,o=R(.62,h*.48,k)+t*v(.45,0,.45),R(.62,h*.48,k+1)+t*v(.45,0,.45);p,q=m*.45+t*.55,o*.45+t*.55;dark=cos(tau*(k+.5)/n+.3)>.15;col=c[2] if dark else c[k%2]
            face(tint(col),b,a,m,o);face(tint(col),o,m,p,q);face(tint(PAPER if snow else col),q,p,t)
            if dark:
                # Hatching on the far side from the sun
                for f in(.2,.5,.8):
                    u,w=a+(b-a)*f,m+(o-m)*f;e=(u+w)*.5;e=e/np.linalg.norm(e*v(1,0,1)+1e-6)*.02*v(1,0,1);stroke(u*.25+w*.75+e,u*.85+w*.15+e,.055,INK,np.cross(b-a,m-a))
def treelet(x,d,y,s=1.,c=GREENS):
    """A tree as two cards slotted into each other."""
    with at(x,d,y,rng.uniform(0,1.5),s):
        rod((0,-.1,0),(0,.62,0),.07,tint('a87c4a'),5,.055);o=v(0,1.12,0);n=9;k=c[int(rng.integers(len(c)))]
        for w in range(2):
            e=(X,Z)[w];r=lambda q,j,f=1.:o+(e*cos(tau*j/n)*.58+Y*sin(tau*j/n)*.72)*q
            pts=[r(1.,j) for j in range(n)];two(tint(INK),*[r(1.10,j) for j in range(n)]);off=np.cross(e,Y)*.02;two(tint(k)*(1.-.10*w),*[p+off for p in pts]);two(tint(k)*(1.-.10*w),*[p-off for p in pts])
            for q in(-.30,.05):stroke(o+e*q+Y*(-.15)+off*1.6,o+e*(q+.22)+Y*.12+off*1.6,.045,INK,np.cross(e,Y));stroke(o+e*q+Y*(-.15)-off*1.6,o+e*(q+.22)+Y*.12-off*1.6,.045,INK,np.cross(e,Y))
def card(x,d,y,w,h,s=1.,yaw=0.,wall=PAPER,roof=RED,kind='house',deep=.7):
    """A house out of a pop-up book: a folded front, a folded roof, windows cut out and lit."""
    with at(x,d,y,yaw,s):
        W,Q=w/2,deep/2
        for a,b,k in((v(-W,-.1,Q),v(W,-.1,Q),1.),(v(W,-.1,Q),v(W,-.1,-Q),.86),(v(-W,-.1,-Q),v(-W,-.1,Q),.93),(v(W,-.1,-Q),v(-W,-.1,-Q),.8)):face(tint(wall,.02)*k,a,b,b+Y*(h+.1),a+Y*(h+.1))
        for a in(-W,W):stroke(v(a*.985,0,Q+.012),v(a*.985,h,Q+.012),.05,INK,Z)
        if kind=='tower':
            n=4 if w<1.1 else 5
            for i in range(n):q=-W+w*(i+.5)/n;slab(q,h+.13,0,w/n*.58,.26,deep*1.04,tint(wall))
            slab(0,h*.62,0,w*1.05,.07,deep*1.06,INK)
        else:
            t=h+w*.55;r=lambda a,b,c,e,k:two(tint(roof,.03)*k,a,b,c,e);z=Q+.14
            r(v(-W-.14,h-.10,z),v(0,t,z),v(0,t,-z),v(-W-.14,h-.10,-z),1.05);r(v(0,t,z),v(W+.14,h-.10,z),v(W+.14,h-.10,-z),v(0,t,-z),.86);face(tint(wall,.02),v(-W,h,Q),v(W,h,Q),v(0,t-.05,Q));face(tint(wall)*.8,v(W,h,-Q),v(-W,h,-Q),v(0,t-.05,-Q))
            for i in range(1,4):u=i/4;stroke(v(-(W+.14)*u,t-(t-h+.10)*u+.015,z),v(-(W+.14)*u,t-(t-h+.10)*u+.015,-z),.04,INK,Y)
        m=max(1,int(w/.55));o=Q+.014
        for i in range(m):
            q=-W+w*(i+.5)/m
            if i==m//2:slab(q,.24,Q,.27,.52,.05,'6b4226');continue
            for lv in range(1 if h<1.15 else 2):b=.42+.62*lv;face('ffcf70',v(q-.10,b,o),v(q+.10,b,o),v(q+.10,b+.26,o),v(q-.10,b+.26,o),wind=GLOW);stroke(v(q-.14,b-.03,o+.005),v(q+.14,b-.03,o+.005),.045,INK,Z)
def spirelet(x,d,y,s=1.,roof=BLUE,h=2.1):
    """A round tower of rolled paper with a cone for a roof."""
    with at(x,d,y,0,s):
        turned([(-.1,.50),(h*.55,.46),(h,.44)],(PAPER,CREAM),10,False);turned([(h-.05,.66),(h+.95,.02)],(roof,),10,False);turned([(h*.62,.49),(h*.62+.07,.49)],(INK,),10,False)
        for a in(.9,2.2):face('ffcf70',*[v(.475*cos(a+q),b,.475*sin(a+q)) for q,b in((.22,h*.34),(-.22,h*.34),(-.22,h*.52),(.22,h*.52))],wind=GLOW)
        rod((0,h+.9,0),(0,h+1.35,0),.025,INK,4);two(RED,v(0,h+1.34,0),v(.5,h+1.22,.04),v(0,h+1.10,0))
def scroll(x,d,y,s=1.,yaw=0.,c=RED,long=2.2):
    """A chart still rolled up, with a ribbon."""
    with at(x,d,y,yaw,s):
        r=.30;a,b=v(-long/2,r,0),v(long/2,r,0);rod(a,b,r,tint(PAPER),10);rod((-.13,r,0),(.13,r,0),r*1.07,tint(c),10)
        for q,k in((a,-1),(b,1)):rod(q,q+X*k*.02,r*.62,tint(SHADE),8);rod(q,q+X*k*.05,r*.26,tint('7d5a34'),7)
        two(tint(CREAM),v(-long/2,.03,.1),v(long/2,.03,.1),v(long/2,.02,.72),v(-long/2,.02,.72))
def rose(x,d,y,s=1.,yaw=0.,plate=None):
    """A compass rose laid in the ground: sixteen points, each half light and half dark."""
    with at(x,d,y,yaw,s):
        if plate:turned([(-.12,1.28),(.02,1.28),(.05,1.20)],(SHADE,CREAM),20);turned([(.05,1.16),(.055,1.10)],(INK,),20,False)
        h=.07 if plate else .03
        for k in range(16):
            l=(1.06,.52,.74,.52)[k%4];a=tau*k/16;w=.19 if k%4==0 else .13;c=cos(a);e=sin(a);t=v(l*c,h,l*e);u=(INK,BLUE,RED,BLUE)[k%4]
            for z,q in((1,PAPER),(-1,u)):p=v(w*cos(a+z*tau/14),h+.05,w*sin(a+z*tau/14));face(tint(q,.02),*((v(0,h+.07,0),p,t) if z<0 else (v(0,h+.07,0),t,p)))
def inkpot(x,d,y,s=1.,c=('3a5cb0','2b4488','6f94dc'),quill=True,lit=True):
    """A cut glass inkwell, brass rim, the quill left in it."""
    with at(x,d,y,.3,s):
        turned([(-.1,1.0),(.10,1.18),(.95,1.14),(1.22,.72)],(c[1],c[0],c[2]),8,False);turned([(1.20,.66),(1.24,.80),(1.42,.80),(1.44,.60)],('b9822e','f2c054','d9a23e'),8,False);face(tint('1a2450'),*[v(.6*cos(-tau*i/8),1.40,.6*sin(-tau*i/8)) for i in range(8)])
        for k in(1,2):a=tau*(k+.5)/8;face('bcd4ff',*[v(1.19*cos(a+q),b,1.19*sin(a+q)) for q,b in((.14,.25),(.02,.25),(.05,.80),(.17,.80))])
        if quill:feather((.15,1.0,0),(-.75,4.6,-.35),1.)
def feather(a,b,w=1.,c=('ffffff','eef1f6','dfe5f0')):
    """A quill from a (nib) to b (tip)."""
    a,b=np.asarray(a,float),np.asarray(b,float);d=b-a;L=np.linalg.norm(d);d=d/L;e=np.cross(d,Z);e/=np.linalg.norm(e);e=e*.35+Z*.9;rod(a,a+d*L*.16,.055*w,tint('e8b84a'),5,.085*w);rod(a+d*L*.16,b-d*L*.05,.07*w,tint('f3e6c6'),5,.03*w);n=8
    for s in(-1,1):
        for k in range(n):
            u,t=.30+.66*k/n,.30+.66*(k+1)/n;q=L*.15*w*sin(pi*min(1,(k+1.4)/(n*1.02)))**.6;p0,p1=a+d*L*u,a+d*L*t;two(tint(c[(k+(s>0))%3],.02),p0,p1,p1+e*s*q*.9+d*L*.055,p0+e*s*q*.8+d*L*.04)
def needle(x,d,y,s=1.,yaw=.5):
    """A compass needle on its pin, tall as a mast."""
    with at(x,d,y,yaw,s):
        turned([(-.1,.52),(.12,.48),(.22,.16),(1.15,.05)],('b9822e','f2c054','d9a23e'),9)
        for z,c,k in((1,RED,'a82c1f'),(-1,INK,'1b2450')):o=v(0,1.24,0);face(tint(c),o+Y*.06,v(.0,1.20,.20),v(z*1.75,1.24,0)) if z>0 else face(tint(c),o+Y*.06,v(z*1.75,1.24,0),v(.0,1.20,.20));face(tint(k),o+Y*.06,v(z*1.75,1.24,0),v(0,1.20,-.20)) if z>0 else face(tint(k),o+Y*.06,v(0,1.20,-.20),v(z*1.75,1.24,0))
        rod((0,1.15,0),(0,1.36,0),.13,tint('f2c054'),8)
def divider(x,d,y,s=1.,yaw=0.,wide=2.3,h=4.6):
    """Dividers left standing over the water: small ships sail between the legs."""
    with at(x,d,y,yaw,s):
        t=v(0,h,0)
        for z in(-1,1):
            b=v(z*wide,-.3,0);m=t+(b-t)*.58;rod(t,m,.26,tint('e0a845'),6,.20);rod(m,m+(b-t)*.07,.30,tint('f8d98a'),7);rod(m+(b-t)*.06,b,.16,tint('b9c6d8'),6,.03);stroke(t+(b-t)*.08+Z*.27,t+(b-t)*.5+Z*.24,.07,'8a5c1e',Z)
        rod((0,h,-.42),(0,h,.42),.46,tint('f2c054'),10);rod((0,h,-.5),(0,h,.5),.20,tint('9a6a24'),7);rod((0,h+.35,0),(0,h+1.0,0),.15,tint('e0a845'),6,.20);rod((0,h+1.0,0),(0,h+1.14,0),.26,tint('f8d98a'),7)
def globe(x,d,y,s=1.,yaw=0.):
    with at(x,d,y,yaw,s):
        turned([(-.1,.74),(.12,.70),(.24,.26),(.62,.14)],('7d4f22','a86f34'),9);n,m=12,8;o=v(0,1.62,0);p=lambda i,j:o+v(sin(pi*j/m)*cos(tau*i/n),cos(pi*j/m),sin(pi*j/m)*sin(tau*i/n))
        for i in range(n):
            for j in range(m):c=GREENS[(i+j)%3] if (i*5+j*3)%7<2 and 1<j<7 else (('7fa6cf','94b8da')[(i+j)%2]);face(tint(c),p(i,j),p(i+1,j),p(i+1,j+1),p(i,j+1))
        for i in range(12):a,b=pi*i/12-.25,pi*(i+1)/12-.25;q=lambda a:o+v(1.2*sin(a),1.2*cos(a),0);rod(q(a),q(b),.07,tint('e0a845'),5,caps=False)
def stamp(x,d,y,s=1.,yaw=0.):
    """A seal left standing on its wax."""
    with at(x,d,y,yaw,s):
        turned([(-.05,1.15),(.14,1.10),(.24,.90)],(RED,'b8301f'),14);turned([(.22,.72),(.42,.74),(.52,.36),(.95,.20),(1.25,.22),(1.45,.40),(1.85,.46),(2.2,.30),(2.3,.05)],('b9822e','f2c054','b9822e','d9a23e','8a5a2c','a86f34','8a5a2c','6b4226'),10)
