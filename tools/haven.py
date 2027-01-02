"""The home port, seen every day: quay, slipway, foundry, tavern, market, lighthouse, trophy square.
python tools/haven.py   then  godot --headless --path game --script res://bake.gd -- haven
haven_base is always there. haven_1..4 arrive with progress, haven_ship1/2/3 is the hull on the slip.
Coordinates are relative to home_center: x right, d = away from the reader (world z = -d).
Every later piece brings its own paving, so no shadow lies on the ground before its owner stands there."""
import sys
import atlas_world as W
from atlas_world import *
W.ROUGH=.05;W.DEPTH=.85;W.FINE=.15;W.room=lambda x,d:9.;W.sea=0
from coast import cottage,lighthouse,crate,lamp,treasure,skiff
from PIL import Image,ImageDraw
from shore import land
from carve import vface,MELT
STONE,PALE,DARKST,TIMBER,PLANK,DECK='a79a8c','d8cbb2','6f6a72','6b4226','b98149','a5713f'
G=.90
def r(a,b):return W.rng.uniform(a,b)
def part(fn,x,d,y,yaw=0,s=1.,*k,**kw):
    with at(x,d,y,yaw,s):fn(*k,**kw)
def block(p,size,c,wind=0,jit=.05):
    """A box with its own tint per face and, if asked, light of its own."""
    p=np.array(p,float);ax=np.array(size)[:,None]*np.eye(3)/2;a,b,d=ax
    for _ in range(3):
        for s in(-1,1):q=p+s*a;face(shade(c,jit) if not wind else c,q-b-d*s,q+b-d*s,q+b+d*s,q-b+d*s,wind=wind)
        a,b,d=b,d,a
def B(x,y,z,w,h,l,c,wind=0):block((x,y,z),(w,h,l),c,wind)
def paving(x0,x1,z0,z1,y,c=PALE,step=.62):
    """Flagstones with worn colours."""
    nx,nz=max(1,round((x1-x0)/step)),max(1,round((z1-z0)/step))
    for i in range(nx):
        for j in range(nz):
            a,b=x0+(x1-x0)*i/nx,x0+(x1-x0)*(i+1)/nx;e,f=z0+(z1-z0)*j/nz,z0+(z1-z0)*(j+1)/nz;g=.018;h=y+r(-.012,.012)
            face(shade(c,.09),v(a+g,h,e+g),v(b-g,h,e+g),v(b-g,h,f-g),v(a+g,h,f-g))
    B((x0+x1)/2,y-.10,(z0+z1)/2,x1-x0,.17,z1-z0,DARKST)
def gable(x,y,z,w,l,h,c,over=.16,ridge='7a3a26',ends=None):
    """Roof with rows of tiles, ridge along x."""
    for s in(-1,1):
        for k in range(4):
            t0,t1=k/4,(k+1)/4;z0,z1=s*(l/2+over)*(1-t0),s*(l/2+over)*(1-t1);y0,y1=y-over*.5+(h+over*.5)*t0,y-over*.5+(h+over*.5)*t1;n=max(3,int(w/.34))
            for i in range(n):a,b=-w/2-over+(w+2*over)*i/n,-w/2-over+(w+2*over)*(i+1)/n;q=.035;face(shade(c,.10),v(x+a,y0+q,z+z0*1.02),v(x+b,y0+q,z+z0*1.02),v(x+b,y1,z+z1),v(x+a,y1,z+z1))
    B(x,y+h+.03,z,w+2*over+.05,.09,.12,ridge)
    if ends:
        for s in(-1,1):face(ends,v(x+s*w/2,y,z-l/2),v(x+s*w/2,y,z+l/2),v(x+s*w/2,y+h,z))
def glasspane(x,y,z,w,h):
    B(x,y,z,w+.12,h+.12,.05,TIMBER);face('c98f45',v(x-w/2,y-h/2,z+.035),v(x+w/2,y-h/2,z+.035),v(x+w/2,y+h/2,z+.035),v(x-w/2,y+h/2,z+.035),wind=GLOW);B(x,y,z+.04,.035,h,.02,TIMBER);B(x,y,z+.04,w,.035,.02,TIMBER)
def barrel(x,z,y=G,s=.24,c='9a5c31'):
    for a,b,q,p in((0,.35,.80,1.),(.35,.75,1.,1.),(.75,1.1,1.,.80)):rod(v(x,y+a*2*s,z),v(x,y+b*2*s,z),s*q,shade(c),9,s*p,wind=0)
    for t in(.42,1.62):rod(v(x,y+t*s,z),v(x,y+(t+.14)*s,z),s*1.03,'4c4a52',9)
def bollard(x,z):
    H=[(-.02,.13),(.03,.13),(.06,.085),(.17,.075),(.21,.13),(.27,.125),(.31,.05)];c=('5a6078','6e7590','565c74','646b86','8d95b2','a3abc6')
    for k,((a,p),(b,q)) in enumerate(zip(H,H[1:])):rod(v(x,G+.04+a,z),v(x,G+.04+b,z),p,c[k],8,q,caps=k==5)
    for k in range(2):
        for i in range(8):a,b=i*tau/8,(i+1)*tau/8;rod(v(x+.10*cos(a),G+.12+.045*k,z+.10*sin(a)),v(x+.10*cos(b),G+.12+.045*k,z+.10*sin(b)),.026,('d9c08c','c9ad76')[k],4,caps=False)
def flagpole(x,z,y,h,c,c2=None):
    rod(v(x,y,z),v(x,y+h,z),.05,'8a5a34',6,.03);lump(v(x,y+h+.05,z),(.08,.08,.08),'f0c04e',7)
    n=10
    for i in range(n):
        a,b=i/n,(i+1)/n;f=lambda t,q:v(x+.04+t*1.05,y+h-.10-q*(.62-.12*t)-.05*sin(t*5),z+.10*sin(t*6))
        for k,(q0,q1) in enumerate(((0,.34),(.34,.67),(.67,1))):face(c2 if c2 and k==1 else c,f(a,q0),f(b,q0),f(b,q1),f(a,q1),wind=int(12+50*b))
def garland(a,b,k=9,sag=.45):
    """Paper lanterns and pennants on a line. They burn at dusk."""
    a,b=np.array(a,float),np.array(b,float);P=[a*(1-t)+b*t-Y*4*sag*t*(1-t) for t in np.linspace(0,1,k+1)]
    for i in range(k):
        rod(P[i],P[i+1],.012,'4a3a30',4,caps=False)
        if 0<i:
            c=('ff7a4a','ffd25a','ffe9b0','ff9a5a')[i%4]
            if i%2:rod(P[i]-Y*.22,P[i]-Y*.02,.085,c,7,.075,wind=GLOW)
            else:face(('e2453a','2f8fc4','f0c04e')[i%3],P[i]-X*.09,P[i]+X*.09,P[i]-Y*.24,wind=22)
# ------------------------------------------------------------------ always there
def ashlar(x0,x1,y0,y1,z,c,deep=.05,chip=True):
    """One dressed stone of a wall that looks at the reader: a bevelled face, now and then a broken corner."""
    b=.028;q=r(-.025,.025);f=[v(x0+b,y0+b,z+deep+q),v(x1-b,y0+b,z+deep+q*.4),v(x1-b,y1-b,z+deep-q*.3),v(x0+b,y1-b,z+deep+q*.6)];o=[v(x0,y0,z),v(x1,y0,z),v(x1,y1,z),v(x0,y1,z)];k=shade(c,.07)
    if chip and W.rng.random()<.22:
        j=int(W.rng.integers(4));p,n_=f[j-1],f[(j+1)%4];a,d=f[j]+(p-f[j])*r(.15,.35),f[j]+(n_-f[j])*r(.3,.5);g=[w for i,w in enumerate(f) if i!=j];g.insert(j,a);g.insert(j+1,d);face(k,*g);face(k*.70,a,d,o[j])
    else:face(k,*f)
    for i,m in enumerate((.66,.84,1.14,.90)):face(k*m,o[i],o[(i+1)%4],f[(i+1)%4],f[i])
def tuft(x,y,z,s=.12,c=('5f9a3f','7fb34a','4a7f38'),hang=False):
    """Grass in a joint, or weed that hangs from one."""
    for i in range(6):a=-1.1+.44*i+r(-.1,.1);t=v(x+s*.9*sin(a),y+(-1.5 if hang else 1)*s*r(.7,1.25)*(.6+.4*cos(a)),z+.05+.03*r(0,1));face(shade(c[i%3],.08),v(x+s*.16*(i-3),y,z),v(x+s*.16*(i-2),y,z),t,wind=8)
def coil(x,y,z,q=.17):
    for k in range(3):
        for i in range(9):a,b=i*tau/9,(i+1)*tau/9;e=q*(1-.13*k);rod(v(x+e*cos(a),y+.05*k,z+e*sin(a)),v(x+e*cos(b),y+.05*k,z+e*sin(b)),.034,('d9c08c','c9ad76')[i%2],4,caps=False)
def quaywall(x0,x1,z):
    """Old harbour wall: courses of odd stones, a worn coping, iron rings, rope fenders, a ladder, weed on the wet course."""
    B((x0+x1)/2,.30,z-.10,x1-x0,1.1,.44,'35323a');H=[(-.20,.13),(.13,.38),(.38,.60),(.60,.80)]
    for k,(a,b) in enumerate(H):
        x=x0-r(0,.15)
        while x<x1-.06:
            w=r(.34,.72);e=min(x+w,x1);e=x1 if x1-e<.18 else e;ashlar(max(x,x0)+.008,e-.008,a+.008,b-.008,z+.12+.022*(3-k),('a79a8c','8f8579','9b9388','b3a796','857d78')[int(W.rng.integers(5))] if k else ('6d7468','5f6a5c')[int(W.rng.integers(2))]);x=e
    x=x0
    while x<x1-.05:
        e=min(x+r(.50,.85),x1);e=x1 if x1-e<.3 else e;c=shade(('d8cbb2','cbbd9f','e0d4bb')[int(W.rng.integers(3))],.03);h=G+.04+r(-.01,.01);Q=lambda u,w,y:v(u,y,w);f0,f1=z+.34+r(-.015,.015),z-.40;g=.009
        face(c,Q(x+g,f1,h),Q(e-g,f1,h),Q(e-g,f0-.04,h),Q(x+g,f0-.04,h));face(c*1.06,Q(x+g,f0-.04,h),Q(e-g,f0-.04,h),Q(e-g,f0,h-.045),Q(x+g,f0,h-.045));face(c*.86,Q(x+g,f0,h-.045),Q(e-g,f0,h-.045),Q(e-g,f0,h-.15),Q(x+g,f0,h-.15));face(c*.5,Q(x+g,f0,h-.15),Q(e-g,f0,h-.15),Q(e-g,z+.12,h-.15),Q(x+g,z+.12,h-.15))
        for u in(x+g,e-g):face(c*.7,Q(u,f1,h),Q(u,f0-.04,h),Q(u,f0,h-.15),Q(u,f1,h-.15))
        x=e
    n=int((x1-x0)/.5)
    for i in range(n):
        x=x0+(i+.5)*(x1-x0)/n+r(-.1,.1);r(0,1)<.75 and tuft(x,.12,z+.24,r(.10,.16),('3f6f3a','56853f','2f5a38'),True)
        if r(0,1)<.45:tuft(x+r(-.2,.2),.60+r(-.2,0),z+.20,r(.07,.11))
        if r(0,1)<.5:[lump(v(x+r(-.2,.2),r(.0,.1),z+.25),(.035,.03,.03),'d9d2c0',6) for _ in range(3)]
    for i,x in enumerate(np.arange(x0+.55,x1-.2,1.45)):
        # A ring with a rope end, or a fender of plaited rope
        if i%2==0:
            for k in range(8):a,b=k*tau/8,(k+1)*tau/8;rod(v(x+.085*cos(a),.58+.085*sin(a),z+.24),v(x+.085*cos(b),.58+.085*sin(b),z+.24),.018,'4a4652',4,caps=False)
            rod(v(x,.665,z+.18),v(x,.665,z+.27),.03,'4a4652',5);P=[v(x,.50,z+.26),v(x+.10,.30,z+.30),v(x+.30,.24,z+.30),v(x+.46,.42,z+.29),v(x+.50,.80,z+.33)];[rod(a,b,.022,'d9c08c',4,caps=False) for a,b in zip(P,P[1:])]
        else:
            for k in range(5):rod(v(x,.62-.10*k,z+.30),v(x,.52-.10*k,z+.30),.075+.012*(1-abs(k-2)/2),('c9ad76','b3945e')[k%2],7,.075+.012*(1-abs(k-1)/2))
            rod(v(x,.62,z+.30),v(x,G+.05,z+.33),.02,'d9c08c',4)
def pier(x,z0,z1):
    n=int((z1-z0)/.30)
    for i in range(n):z=z0+(z1-z0)*(i+.5)/n;B(x+r(-.03,.03),G-.02,z,1.62+r(-.06,.06),.09,.27,(DECK,PLANK,'96643a')[i%3])
    for s in(-1,1):
        B(x+s*.70,G-.13,(z0+z1)/2,.13,.14,z1-z0,TIMBER)
        for z in np.arange(z0+.5,z1+.01,1.15):
            rod(v(x+s*.78,-.6,z),v(x+s*.78,G+.34,z),.105,TIMBER,7,.09);rod(v(x+s*.78,G+.10,z),v(x+s*.78,G+.18,z),.125,'d9c08c',7);rod(v(x+s*.78,-.05,z),v(x+s*.78,.18,z),.118,'3f6a4a',7)
        for z in np.arange(z0+.5,z1-1.,1.15):
            P=[v(x+s*.78,G+.24-.5*t*(1-t),z+1.15*t) for t in np.linspace(0,1,5)]
            for a,b in zip(P,P[1:]):rod(a,b,.025,'d9c08c',4,caps=False)
def slip():
    """Timber ramp into the water, with scaffolds and a sheer-leg crane."""
    x=.62;top=lambda z:np.interp(z,[.9,4.9],[1.28,-.20])
    for i in range(18):
        z=.95+3.95*(i+.5)/18;B(x+r(-.04,.04),top(z)-.05,z,2.05+r(-.1,.1),.10,.205,('8d5c36','7a4e2d','9b683d')[i%3])
    for s in(-1,1):
        for i in range(9):z=1.0+3.8*i/8;B(x+s*.52,top(z)+.07,z,.17,.16,.50,'5a3a24')
        for z in(1.25,2.35,3.45):
            rod(v(x+s*1.18,.2,z),v(x+s*1.18,2.55,z),.05,'b98149',6)
            for y in(1.45,2.15):B(x+s*1.10,y,z,.28,.05,.10,TIMBER)
        for y in(1.50,2.20):B(x+s*1.10,y,2.35,.30,.05,2.5,PLANK)
        for a,b in((1.25,2.35),(2.35,3.45)):rod(v(x+s*1.22,.95,a),v(x+s*1.22,2.45,b),.03,'b98149',4)
    # Ladder and crane
    for i in range(6):B(x-1.32,1.0+.22*i,3.0+.0*i,.05,.04,.34,PLANK)
    for s in(-1,1):B(x-1.32,1.55,3.0+.17*s,.05,1.35,.05,TIMBER)
    for s in(-1,1):rod(v(x+.05+s*.95,.9,.55),v(x+.05,4.05,1.25),.075,'8a5a34',6,.06)
    rod(v(x+.05,3.95,1.22),v(x+.05,3.1,2.4),.03,'d9c08c',4);rod(v(x+.05,4.0,1.2),v(x+.05,.95,-.55),.02,'d9c08c',4);rod(v(x+.05,3.1,2.4),v(x+.05,2.75,2.4),.02,'d9c08c',4)
    lump(v(x+.05,3.08,2.4),(.10,.13,.10),'55535f',8);B(x+.05,2.68,2.4,.95,.15,.17,'c08a50')
    # Timber yard
    for k in range(3):
        for i in range(4-k):rod(v(-1.05+.0*k,G+.10+.17*k,1.05+.20*i+.10*k),v(-2.35,G+.10+.17*k,1.05+.20*i+.10*k),.10,('a5713f','8d5c36','b98149')[(i+k)%3],7)
def rib(x,z,y,w,h,c,t=.085):
    P=[v(x+w*sin(a)*(1.0+.12*max(0,cos(a))),y+h*(1-cos(a))*.62,z) for a in np.linspace(-1.95,1.95,11)]
    for a,b in zip(P,P[1:]):rod(a,b,t,c,5,caps=False)
def ship(stage):
    x=.62;prof=lambda t:(.10+.74*sin(pi*min(1,max(0,(t*.92+.10)))**.85)**.7)
    base=lambda z:np.interp(z,[.9,4.9],[1.28,-.20])+.20;Z0,Z1=1.15,4.25;at_=lambda t:Z0+(Z1-Z0)*t
    rod(v(x,base(Z0),Z0-.1),v(x,base(Z1),Z1+.2),.10,'c08a50',6)
    for a,b in(((x,base(Z1),Z1+.2),(x,base(Z1)+.75,Z1+.62)),((x,base(Z1)+.75,Z1+.62),(x,base(Z1)+1.45,Z1+.75)),((x,base(Z0),Z0-.1),(x,base(Z0)+1.05,Z0-.28))):rod(v(*a),v(*b),.09,'c08a50',6)
    k=11
    for i in range(k):t=(i+.5)/k;rib(x,at_(t),base(at_(t)),prof(t),1.02+.18*(2*t-1)**2,('d8a262','c98f50')[i%2])
    if stage>1:
        rows=7 if stage==2 else 9
        for s in(-1,1):
            for j in range(rows):
                a0,a1=.25+1.66*j/9,.25+1.66*(j+1)/9
                for i in range(k):
                    t0,t1=i/k,(i+1)/k
                    def p(t,a):w=prof(t)*1.09;z=at_(t);return v(x+s*w*sin(a)*(1+.12*max(0,cos(a))),base(z)+(1.02+.18*(2*t-1)**2)*(1-cos(a))*.62,z)
                    if stage==2 and j==rows-1 and i%3==0:continue
                    face(shade('8f4f2b' if j!=5 else 'e0b45a',.10),p(t0,a0),p(t1,a0),p(t1,a1),p(t0,a1))
    if stage>2:
        for i in range(9):t=.12+.76*i/8;z=at_(t);B(x,base(z)+.98,z,prof(t)*2.1,.05,.36,PLANK)
        for t,h in((.36,2.1),(.70,1.7)):z=at_(t);rod(v(x,base(z)+.9,z),v(x,base(z)+.9+h,z),.07,'8a5a34',7,.045);B(x,base(z)+.75+h*.8,z,1.25,.07,.07,TIMBER);rod(v(x-.52,base(z)+.68+h*.8,z),v(x+.52,base(z)+.68+h*.8,z),.09,'f3e4c4',7)
def foundry():
    x,z=6.05,2.05
    with at(x,-z,0,-.10):
        paving(-1.35,1.35,-.95,1.55,G+.03,'8f8a88')
        B(0,G+.72,-.25,2.05,1.36,1.35,'9b8f86');B(0,G+.12,-.25,2.17,.26,1.47,DARKST)
        for s in(-1,1):
            for k in range(5):B(s*1.0,G+.16+.29*k,.43,.24 if k%2 else .32,.27,.14,PALE)
        gable(0,G+1.40,-.25,2.05,1.45,.72,'54607a',ridge='39415a',ends='9b8f86')
        # Furnace mouth
        B(-.30,G+.50,.45,1.02,1.0,.12,DARKST)
        for a in np.linspace(0,pi,9):B(-.30+.47*cos(a),G+.72+.36*sin(a),.53,.17,.17,.12,PALE)
        # A vault of fire: the brick glows from the bottom, coal lies heaped in the mouth. hearths.gd adds the flames.
        arch_=[(-.70,.05),(.10,.05),(.10,.72),(.02,.90),(-.13,1.02),(-.30,1.06),(-.47,1.02),(-.62,.90),(-.70,.72)];hot=lambda y:(255,118+70*max(0,1-y/.5),30+40*max(0,1-y/.5)) if y<.3 else (235-130*min(1,(y-.3)/.7),88-58*min(1,(y-.3)/.7),24)
        for i in range(1,len(arch_)-1):q=[arch_[0],arch_[i],arch_[i+1]];vface([v(a_,G+h_,.518) for a_,h_ in q],[hot(h_) for _,h_ in q],GLOW)
        for i in range(8):x_=-.66+.105*i;rod(v(x_,G+.02,.56),v(x_,G+.20,.60),.016,'2b2830',4)
        B(-.30,G+.20,.60,.86,.03,.04,'2b2830')
        for i in range(17):x_=-.62+.075*(i%9)+r(-.02,.02);y_=G+.09+.085*(i//9)+r(-.01,.02);lump(v(x_,y_,.55+.03*(i%2)),(.062,.055,.05),'3a2226' if i%3 else 'ff9a32',7)
        k_=[m for m in range(len(geo.colors)) if geo.colors[m][0]>215 and geo.colors[m][1]<175 and geo.colors[m][2]<75 and geo.colors[m][3]==0]
        for m in k_:geo.colors[m]=geo.colors[m][:3]+bytes([GLOW])
        # Melt runs down a gutter into a cannon mould
        P_=[(v(-.31,G+.10,.60),.20),(v(-.28,G+.085,.90),.19),(v(-.23,G+.07,1.24),.20)]
        for i in range(2):
            (p0,w0),(p1,w1)=P_[i],P_[i+1]
            for j in range(4):vface([p0+X*w0*(j/4-.5),p0+X*w0*((j+1)/4-.5),p1+X*w1*((j+1)/4-.5),p1+X*w1*(j/4-.5)],[(j*64,i*9,0),(j*64+63,i*9,0),(j*64+63,i*9+9,40),(j*64,i*9+9,40)],MELT)
        for s in(-1,1):B(-.27+.15*s,G+.09,.88,.05,.12,.66,DARKST)
        B(-.24,G+.08,1.32,.72,.14,.26,'5b4a42');face('ffc24a',v(-.54,G+.155,1.26),v(.06,G+.155,1.26),v(.06,G+.155,1.38),v(-.54,G+.155,1.38),wind=GLOW)
        # Chimney
        rod(v(.62,G+1.2,-.55),v(.62,G+3.05,-.55),.30,'8f5a48',8,.21)
        for y in(1.75,2.35,2.95):rod(v(.62,G+y,-.55),v(.62,G+y+.10,-.55),.29-.02*y,PALE,8)
        rod(v(.62,G+3.04,-.55),v(.62,G+3.08,-.55),.15,'ff8a3a',8,wind=GLOW)
        glasspane(.62,G+.80,.44,.36,.40)
        # Finished barrels on a trestle, shot, anvil
        for i,c in enumerate(('41404c','8a5a2a')):
            zz=.95+.34*i;rod(v(.36,G+.34,zz),v(1.22,G+.38,zz),.125,c,9,.085);rod(v(.30,G+.335,zz),v(.36,G+.34,zz),.07,c,7);rod(v(1.16,G+.375,zz),v(1.25,G+.385,zz),.115,c,9)
        for q in(.52,1.05):B(q,G+.12,1.12,.09,.24,.78,TIMBER)
        for i in range(3):
            for j in range(3-i):lump(v(-1.12+.16*j+.08*i,G+.10+.13*i,1.12),(.085,.085,.085),'35343f',9)
        B(-.98,G+.10,.72,.22,.20,.22,TIMBER);B(-.98,G+.27,.72,.36,.13,.17,'4a4c58');rod(v(-.80,G+.29,.72),v(-.62,G+.31,.72),.06,'4a4c58',6,.01)
def tavern():
    x,z=7.4,.30
    with at(x,-z,0,-.22):
        paving(-1.2,1.15,.55,1.5,G+.03)
        B(0,G+.55,0,1.75,1.10,1.25,'efdcb6');B(0,G+.10,0,1.85,.22,1.35,DARKST);B(0,G+1.42,.08,1.90,.72,1.42,'f3e4c4');B(0,G+1.07,.10,1.96,.10,1.50,TIMBER)
        for s in(-1,-.33,.33,1):B(s*.90,G+1.42,.80,.09,.72,.05,TIMBER)
        for s in(-1,1):rod(v(s*.88,G+1.10,.82),v(s*.32,G+1.72,.82),.04,TIMBER,4)
        gable(0,G+1.78,.08,1.90,1.45,.80,'c8452f',ridge='7a2a20',ends='efdcb6')
        for q in(-.58,.58):glasspane(q,G+1.42,.82,.30,.34)
        glasspane(-.55,G+.62,.64,.40,.38);B(.38,G+.42,.65,.44,.80,.06,'7a4426');lump(v(.52,G+.42,.70),(.03,.03,.03),'f0c04e',6)
        # Awning, benches, a hanging mug and warm lamps
        for i in range(6):a=-1.0+.36*i;face(('e2453a','fff3d8')[i%2],v(a,G+1.02,.66),v(a+.36,G+1.02,.66),v(a+.36,G+.80,1.22),v(a,G+.80,1.22),wind=8)
        for q in(-.96,1.12):rod(v(q,G,1.20),v(q,G+.82,1.20),.035,TIMBER,5)
        for q in(-.55,.72):B(q,G+.32,1.55,.62,.06,.36,PLANK);B(q,G+.16,1.55,.12,.30,.12,TIMBER);lump(v(q+.12,G+.42,1.52),(.05,.08,.05),'f0c04e',7);[lump(v(q+.42*s,G+.13,1.62),(.10,.14,.10),'8d5c36',8) for s in(-1,1)]
        rod(v(1.02,G+1.42,.80),v(1.02,G+1.42,1.30),.03,'41404c',5);B(1.02,G+1.16,1.20,.05,.40,.34,'8a5a34');lump(v(1.06,G+1.16,1.20),(.04,.12,.10),'f0c04e',8)
        for q in(-1.0,1.02):lump(v(q,G+.92,1.26),(.07,.09,.07),'ffc45a',7)
        rod(v(-.62,G+2.1,-.3),v(-.62,G+2.95,-.3),.16,'9b8f86',6,.14)
def nature():
    land([(-.45,.55,4.55),(1.5,.55,4.75),(3.5,.55,4.55)],.79,seed=2,wob=.10,paths=[[(-.9,-1.2),(-.9,.6),(.6,1.6),(3.2,1.9),(5.2,1.6)]])
    for k in range(26):tuft(r(-2.6,6.2),G-.06,-r(1.4,4.2),r(.12,.20),('b6e26a','9ad04e','cdf08a'))
    for x,d,s in((-2.7,1.2,1.25),(-3.3,-1.4,1.1),(6.9,2.5,1.2),(3.9,3.7,1.35),(-.9,3.9,1.3),(2.0,4.4,1.2),(5.3,4.1,1.15)):palm(x,d,G-.05,s)
    for x,d in((-1.7,-.2),(1.95,.6),(4.35,.9),(-2.4,-2.3),(6.35,1.1),(.2,1.3)):bush(x,d,G,.34)
    boulders=[(-4.3,-1.6),(-3.9,1.6),(7.4,-1.9),(7.7,.4),(7.4,2.6),(-3.2,-3.0),(6.9,-3.4)]
    for x,d in boulders:rock(x,d,.5*r(.7,1.2),'b3916f',tall=r(.8,1.3))
def base():
    nature();quaywall(1.72,6.75,4.02);quaywall(-2.35,-.48,4.02)
    paving(1.70,6.70,2.85,3.75,G+.02);paving(-2.3,-.45,2.4,3.75,G+.02)
    pier(-.42-.55,4.1,9.7);slip();foundry();tavern()
    # Trophy square: pale stone with a compass in the middle
    paving(1.55,5.0,.30,2.85,G+.05,'e6d8bd',.55);B(3.275,G+.18,.92,3.45,.30,1.16,STONE);paving(1.60,4.95,.38,1.46,G+.35,'e6d8bd',.55)
    for x in(1.55,5.0):
        for z in(.30,2.85):B(x,G+.22,z,.20,.40,.20,STONE);lump(v(x,G+.50,z),(.12,.12,.12),'f0c04e',9)
    for x in np.arange(2.1,6.7,.9):bollard(x,4.02)
    for x,z,q,s in((-1.95,3.2,.3,.62),(-1.5,3.5,.9,.5),(5.2,3.42,.2,.5),(-1.72,2.62,.1,.55)):part(crate,x,-z,G,q,s)
    for x,z in((-1.05,3.3),(7.0,3.45),(6.85,3.1),(-2.1,2.55)):barrel(x,z)
    for z in(5.3,9.2):barrel(-1.45,z,s=.20)
    # Life of a working quay: an iron ladder, coils, sacks, a hand cart, lobster pots, nets to dry
    for q in(-1,1):rod(v(3.35+.15*q,-.3,4.46),v(3.35+.15*q,G+.22,4.46),.024,'4a4652',4);rod(v(3.35+.15*q,G+.22,4.46),v(3.35+.15*q,G+.10,4.18),.024,'4a4652',4)
    for k in range(6):rod(v(3.20,.02+.17*k,4.46),v(3.50,.02+.17*k,4.46),.018,'5c5866',4)
    for x,z,q in((2.60,3.66,.17),(5.72,4.02,.14),(-1.0,3.86,.16)):coil(x,G+.09,z,q)
    for x,z,a in((4.72,3.28,0.),(4.95,3.18,.5),(4.84,3.24,1.)):y=G+.13+(.19 if a==1. else 0);lump(v(x,y,z),(.17,.12,.12),('cdb482','bfa371','d8c294')[int(a*2)],12);rod(v(x+.13,y+.05,z),v(x+.20,y+.09,z),.035,'a98a58',5,.05)
    for x,z in((-.62,3.62),(-.62,3.30)):
        for k in range(5):a=pi*k/4;[rod(v(x-.20*cos(a),G+.04+.22*sin(a),z+.12*q),v(x-.20*cos(a+pi/4),G+.04+.22*sin(a+pi/4),z+.12*q),.016,'b98149',4,caps=False) for q in(-1,0,1)] if k<4 else None
        for k in range(4):a=pi*(k+.5)/4;rod(v(x-.20*cos(a),G+.04+.22*sin(a),z-.14),v(x-.20*cos(a),G+.04+.22*sin(a),z+.14),.012,'8d7a5a',3,caps=False)
    with at(5.75,-3.30,G+.02,.35):
        B(0,.24,0,.66,.05,.38,PLANK);[B(0,.33,.18*q,.66,.12,.03,DECK) for q in(-1,1)];[rod(v(-.32,.26,.13*q),v(-.80,.30,.15*q),.022,DECK,4) for q in(-1,1)];rod(v(.18,.15,-.24),v(.18,.15,.24),.025,TIMBER,5)
        for q in(-.24,.24):[rod(v(.18+.15*cos(k*tau/9),.15+.15*sin(k*tau/9),q),v(.18+.15*cos((k+1)*tau/9),.15+.15*sin((k+1)*tau/9),q),.024,TIMBER,4,caps=False) for k in range(9)];[rod(v(.18,.15,q),v(.18+.14*cos(k*pi/3),.15+.14*sin(k*pi/3),q),.014,PLANK,3) for k in range(6)]
        for k in range(7):lump(v(-.22+.12*(k%4),.33+.08*(k//4),-.08+.13*(k%2)),(.075,.07,.075),('ff9a3a','f0b53a')[k%2],7)
    # A rowing boat pulled up by the pier, nets on a rack
    with at(-2.5,-4.95,.02,1.45,.62):skiff()
    islet()
def islet():
    land([(8.25,-4.35,1.34)],.74,True,seed=5,wob=.06,step=.42)
    for a in range(9):tuft(8.25+.85*cos(a*2.4),.74,4.35+.85*sin(a*2.4),r(.12,.18),('b6e26a','9ad04e','cdf08a'))
    bush(7.65,-3.85,.76,.22);bush(8.95,-3.95,.76,.18)
    # Footbridge from the quay
    for i in range(8):t=(i+.5)/8;B(6.55+.92*t,G-.05+.16*sin(pi*t),3.72+.28*t,.13,.07,.62,(PLANK,DECK)[i%2])
    for s in(-1,1):
        for t in(0,.5,1):q=v(6.55+.92*t,G+.10,3.72+.28*t+.32*s);rod(q-Y*.7,q+Y*.42,.04,TIMBER,5)
        rod(v(6.55,G+.48,3.72+.32*s),v(7.47,G+.48,4.0+.32*s),.022,'d9c08c',4)
    rock(9.2,-5.2,.42,'b3916f',tall=1.2);rock(7.5,-5.3,.34,'b3916f')
def beacon():
    x,z,y=8.25,4.4,.80
    for a in np.arange(4)*pi/2+.78:rod(v(x+.42*cos(a),y,z+.42*sin(a)),v(x+.16*cos(a),y+1.75,z+.16*sin(a)),.055,TIMBER,5)
    B(x,y+1.78,z,.62,.07,.62,PLANK);rod(v(x,y+1.80,z),v(x,y+2.02,z),.14,'41404c',8,.22)
    rod(v(x,y+1.98,z),v(x,y+2.05,z),.20,'ff8a2a',8,wind=GLOW);[lump(v(x+.12*cos(i*1.26),y+2.05,z+.12*sin(i*1.26)),(.06,.05,.06),'3a2a2a',7) for i in range(5)]
def tower():
    x,z,y=8.25,4.4,.80
    rod(v(x,y-.1,z),v(x,y+.32,z),.62,DARKST,12,.56);n=7
    for k in range(n):
        a,b=k/n,(k+1)/n;rod(v(x,y+.30+2.35*a,z),v(x,y+.30+2.35*b,z),.50-.17*a,('f6eee0','d8402f')[k%2],12,.50-.17*b,caps=False)
    rod(v(x,y+2.62,z),v(x,y+2.74,z),.50,'41404c',12)
    for i in range(12):a=i*tau/12;rod(v(x+.46*cos(a),y+2.74,z+.46*sin(a)),v(x+.46*cos(a),y+2.98,z+.46*sin(a)),.018,'41404c',4)
    rod(v(x,y+2.96,z),v(x,y+3.0,z),.48,'41404c',12,caps=False);rod(v(x,y+2.74,z),v(x,y+3.24,z),.24,'ffe08a',9,wind=GLOW)
    for i in range(6):a=i*tau/6;rod(v(x+.27*cos(a),y+2.74,z+.27*sin(a)),v(x+.27*cos(a),y+3.26,z+.27*sin(a)),.025,'41404c',4)
    rod(v(x,y+3.24,z),v(x,y+3.62,z),.40,'c8452f',12,.03);lump(v(x,y+3.68,z),(.07,.08,.07),'f0c04e',7)
    B(x,y+.62,z+.50,.30,.56,.10,'7a4426')
    for q in(1.35,2.05):B(x-.05,y+q,z+.40-.10*(q-1.3),.16,.24,.08,'ffd98c')
def market():
    paving(1.7,4.6,-1.15,.28,G+.03,PALE)
    for i,(x,z,c) in enumerate(((2.15,-.45,'2f8fc4'),(3.15,-.65,'e0a33c'),(4.15,-.45,'3f9a5a'))):
        for sx in(-1,1):
            for sz in(-1,1):rod(v(x+.40*sx,G,z+.34*sz),v(x+.40*sx,G+(1.02 if sz<0 else .82),z+.34*sz),.03,TIMBER,5)
        for k in range(5):a=x-.48+.192*k;face((c,'fff3d8')[k%2],v(a,G+1.08,z-.42),v(a+.192,G+1.08,z-.42),v(a+.192,G+.80,z+.48),v(a,G+.80,z+.48),wind=9);face((c,'fff3d8')[k%2],v(a,G+.80,z+.48),v(a+.192,G+.80,z+.48),v(a+.096,G+.68,z+.49),wind=18)
        B(x,G+.24,z+.10,.80,.44,.46,'9b683d');cs=(('e2453a','ff9a2e','f0c04e'),('7fb53c','c0392b','e8d25a'),('8fd0e8','c9d3da','ff9a7a'))[i]
        for j in range(12):lump(v(x-.32+.128*(j%6),G+.50+.02*(j%3),z-.02+.20*(j//6)),(.062,.055,.062),cs[j%3],7)
    garland((1.6,G+1.75,.32),(4.75,G+1.75,.32),12);[rod(v(x,G,.32),v(x,G+1.80,.32),.04,TIMBER,6) for x in(1.6,4.75)]
def home(x,z,yaw,wall,roof):
    with at(x,-z,0,yaw):
        paving(-1.,1.,.55,1.25,G+.03);B(0,G+.62,0,1.6,1.24,1.2,wall);B(0,G+.12,0,1.7,.26,1.3,DARKST)
        for s in(-1,1):B(s*.78,G+.66,.60,.08,1.12,.05,TIMBER)
        B(0,G+1.22,.60,1.64,.08,.05,TIMBER);gable(0,G+1.24,0,1.6,1.2,.78,roof,ends=wall);glasspane(-.42,G+.70,.60,.36,.38);glasspane(.0,G+1.52,.42,.0001,.0001) if 0 else None
        B(.36,G+.44,.61,.38,.78,.06,'7a4426');lump(v(.47,G+.44,.66),(.028,.028,.028),'f0c04e',6);B(-.42,G+.44,.68,.44,.10,.14,'8d5c36')
        for i in range(4):lump(v(-.57+.10*i,G+.53,.69),(.055,.055,.055),('e2453a','ffd25a')[i%2],7)
        rod(v(.45,G+1.5,-.25),v(.45,G+2.28,-.25),.13,'8f5a48',6,.12)
def houses():
    for x,d,y,s,c,k in((-1.6,.6,.2,.95,'2b8fa0',(True,)),(.1,2.0,.05,1.,'e0a33c',(False,True)),(5.0,2.6,-.2,1.,'3f8f6a',(True,)),(2.6,2.4,0,.95,'d5553a',())):
        home(x,-d,y,'f1e2c0' if k else 'e8d0ac',c)
    flagpole(-2.35,3.35,G,2.9,'e2453a','fff3d8');flagpole(6.45,3.35,G,2.7,'2f8fc4','fff3d8')
    garland((-1.75,G+1.55,4.25),(-1.75,G+1.55,9.3),13,.30);[rod(v(-1.75,.2,z),v(-1.75,G+1.60,z),.045,TIMBER,6) for z in(4.25,9.3)]
def fort():
    for x,z in((-2.0,-.2),(6.05,-1.05)):
        rod(v(x,G-.2,z),v(x,G+1.9,z),.78,STONE,10,.66);rod(v(x,G+1.9,z),v(x,G+2.05,z),.84,PALE,10)
        for i in range(8):a=i*tau/8;B(x+.70*cos(a),G+2.17,z+.70*sin(a),.24,.26,.24,STONE)
        rod(v(x,G+2.22,z+.2),v(x+.05,G+2.30,z+1.05),.13,'41404c',8,.09);flagpole(x-.3,z-.2,G+2.05,1.5,'c8452f','f0c04e')
    # Fountain and gilt chains on the square, a triumphal gate at the pier
    for s in(-1,1):B(-.97+s*.98,G+.95,4.15,.30,1.9,.34,PALE);B(-.97+s*.98,G+1.93,4.15,.40,.10,.44,'f0c04e')
    P=[(-.97+.98*cos(a),G+1.95+.62*sin(a),4.15) for a in np.linspace(0,pi,10)]
    for a,b in zip(P,P[1:]):rod(v(*a),v(*b),.13,PALE,6);rod(v(*a)+Y*.13,v(*b)+Y*.13,.045,'f0c04e',5)
    lump(v(-.97,G+2.75,4.15),(.20,.20,.12),'f0c04e',10)
    garland((1.55,G+2.1,2.85),(5.0,G+2.1,2.85),11,.35);[rod(v(x,G,2.85),v(x,G+2.05,2.85),.05,'f0c04e',6) for x in(1.55,5.0)]
PIECES={'base':base,'beacon':beacon,'tower':tower,'1':market,'2':houses,'3':fort,'ship1':lambda:ship(1),'ship2':lambda:ship(2),'ship3':lambda:ship(3)}
def grab():
    take();t=np.concatenate([c[0] for c in chunks]).astype('f');c=np.concatenate([c[1] for c in chunks]);chunks.clear();return t,c
def refine(tri,col,most=.95):
    from isles import refine as f;return f(tri,col,most)
def bake():
    got={}
    for j,(name,fn) in enumerate(PIECES.items()):
        W.rng=np.random.default_rng(900+j);geo.R.seed(950+j);chunks.clear();shores.clear() if name=='base' else None
        if name=='base':fn();sh=list(shores)
        else:fn()
        got[name]=grab()
    ground=got['base']
    for name,(tri,col) in got.items():
        if name=='base':t,c=light(*refine(tri,col),0,trim=False);keep=t[:,:,1].max(1)>-.06;write('haven_base',t[keep],c[keep]);continue
        # Lit in place: the neighbours shade it, but only its own faces are kept.
        t0,c0=refine(tri,col);t0,c0=slice_long(t0,c0);mark=c0.copy();far=np.abs(ground[0].mean(1)[:,None,[0,2]]-t0.mean(1)[None,::7,[0,2]]).max(-1).min(1)<4
        T=np.concatenate([t0,ground[0][far]]);C=np.concatenate([c0,ground[1][far]]);sc=light_keep(T,C,len(t0));write('haven_'+name,*sc)
    return sh,got
def light_keep(T,C,k):
    """The neighbours throw their shade, but only the first k faces are kept."""
    real=W.slice_long;W.slice_long=lambda t,c,most=.8:(t.astype('f'),c)
    try:return light(T.astype('f'),C,0,trim=False,own=k)
    finally:W.slice_long=real
def shelf(sh,got):
    """Shore distance and the shadow on the water round home_center, painted into shelf.png."""
    f=ART/'shelf.png';im=np.asarray(Image.open(f)).astype(float).copy();n=len(im);u=96/n;cx,cz=-15.54,2.13;R=15.
    x0,z0=int((cx-R+48)/u),int((cz-R+48)/u);m=int(2*R/u);q=4
    P=Image.new('L',(m*q,m*q));dr=ImageDraw.Draw(P);fx=lambda x:(x+cx+48)/u*q-x0*q;fz=lambda z:(z+cz+48)/u*q-z0*q
    for s in sh:dr.polygon([(fx(x),fz(-d)) for x,d in s],fill=255)
    for a,b,c,d in((-2.35,2.,6.75,4.3),(-.48,2.,1.72,4.6)):dr.rectangle([fx(a),fz(b),fx(c),fz(d)],fill=255)
    mask=np.asarray(P)>127;sd=(distance_transform_edt(~mask)-distance_transform_edt(mask))*u/q;sd=sd.reshape(m,q,m,q).mean((1,3))
    g=np.random.default_rng(3);no=lambda s:(lambda a:a/a.std())(gaussian_filter(g.normal(size=(m,m)),s));depth=sd+.03*no(1)+.09*no(4)+np.clip(sd*.175,0,1)*(.8*no(30)+.44*no(9))
    tri=np.concatenate([got[k][0] for k in('base','tower','ship1')]);sc=EmbreeScene();TriangleMesh(sc,tri.astype('f'))
    zz,xx=np.mgrid[:m,:m];pts=np.stack([(xx+.5+x0)*u-48-cx,np.zeros((m,m)),(zz+.5+z0)*u-48-cz],-1).reshape(-1,3).astype('f');hit=(sc.run(pts,np.tile(SUN.astype('f'),(len(pts),1)))>=0).reshape(m,m);sh_=gaussian_filter(hit*1.,1.2)*(sd>-.2)
    fade=np.clip((R-np.hypot((xx-m/2)*u,(zz-m/2)*u))/2.5,0,1)[...,None];new=np.stack([np.clip((depth+2)*16,0,255),sh_*255,depth*0],-1)
    far=np.array([255.,0,0]);im[:]=far;old=im[z0:z0+m,x0:x0+m].copy();im[z0:z0+m,x0:x0+m]=new*fade+old*(1-fade);Image.fromarray(im.astype('u1')).save(f);print('shelf.png shore painted')
if __name__=='__main__':shelf(*bake())
