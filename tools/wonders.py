"""The landmarks of the islands, struck from stone with carve.py. Every builder stands at x,d (d away from the reader), ground y, size s.
isles.py hangs its own lists on the hooks: flame(x,y,z,size,tone) in the space of the builder."""
from math import sin,cos,pi,tau
import numpy as np
import atlas_world as W
from atlas_world import *
from carve import *
flame=lambda x,y,z,s=.3,tone=0.:None
def leafy(o,q,c,k=30,seed=0,size=.30,core=True,wind=12,flat=.74):
    """A head of foliage: a dark heart and a coat of pointed sprigs, each with a fold and its own tint. Lighter towards the sky."""
    g=np.random.default_rng(seed);o=np.asarray(o,float);r=np.array([q,q*flat,q])
    if core:
        m=len(geo.colors);lump(o,tuple(r*.84),rgb(c[1])*.86,16)
        for j in range(m,len(geo.colors)):geo.colors[j]=geo.colors[j][:3]+bytes([wind])
    for i in range(k):
        h=1-1.75*(i+.5)/k;a=i*2.39996+g.uniform(-.35,.35);w=np.sqrt(max(0,1-h*h));n=v(w*cos(a),h,w*sin(a));out=v(cos(a),0,sin(a));t=v(-sin(a),0,cos(a));z=q*size*g.uniform(2.1,2.9);p=o+n*r*.70
        # Each sprig leans down the crown, like tiles on a roof.
        dr=unit(out*(.45+.55*h)+Y*(.28-.75*w)+t*g.uniform(-.35,.35));m=p+dr*z*.48+n*z*.20;e=p+dr*z;col=rgb(c[min(len(c)-1,max(0,int((h+1)*.5*len(c)+g.uniform(-.9,.9))))])*g.uniform(.95,1.06);wn=wind+int(10*w)
        face(col*1.04,p,m+t*z*.34,e,m,wind=wn);face(col*.90,p,m,e,m-t*z*.34,wind=wn)
PINK=('c95a84','e0749b','ec8aab','f4a0b9','f8b6c8')
def cherry(x,d,y,s=1.,kind=None,c=PINK,bark='8a6a72'):
    """A tree in flower. Three growths: round, layered like a cloud pine, and weeping."""
    sd=int(abs(x*31+d*17+y*7)*10)%997;g=np.random.default_rng(sd);kind=sd%3 if kind is None else kind;l=sin(x*3);
    with at(x,d,y,g.uniform(0,6),s):
        b=v(.20*l,1.05,0);rod((0,-.08,0),v(.13*l,.5,.05),.15,bark,6,.11,caps=False);rod(v(.13*l,.5,.05),b,.11,bark,6,.085,caps=False)
        for a in(0.6,2.7,4.8):rod((.10*cos(a),.06,.10*sin(a)),(.30*cos(a),-.06,.30*sin(a)),.07,bark,4,.02,caps=False)
        if kind==0:
            for i,(h,o,q) in enumerate(((.72,0,.52),(.42,.50,.42),(.34,.52,.44),(.40,.46,.38))):a=i*2.1;e=b+v(o*cos(a),h,o*sin(a));rod(b,e,.06,bark,4,.03,caps=False);leafy(e,q,c,26 if i else 34,sd+i,.30)
        elif kind==1:
            for i,(h,o,q) in enumerate(((-.05,.62,.46),(.26,-.50,.42),(.62,.18,.50))):e=b+v(o,h,.22*(-1)**i);rod(b-Y*.12+Y*h*.5,e-Y*.08,.065,bark,4,.035,caps=False);leafy(e,q,c,26,sd+i,.30,flat=.42)
        else:
            e=b+v(0,.42,0);rod(b,e,.08,bark,5,.05,caps=False);leafy(e,.56,c,32,sd,.30,flat=.60)
            for i in range(9):
                a=i*tau/9;p=e+v(.50*cos(a),.02,.50*sin(a));n=3
                for k in range(n):t=p+v(.10*cos(a),-.27,.10*sin(a))*(1 if k else .8);w=v(-sin(a),0,cos(a))*(.11-.02*k);col=rgb(c[(i+k)%4]);face(col,p-w,p+w,t+w*.8,t-w*.8,wind=14+12*k);p=t
def turtle(y=.0):
    """A sea turtle that slept until palms grew on it. Its head is a piece of its own: isle_life.gd lifts it now and then."""
    A=np.array([(-1.62,0),(-.82,0),(.02,0),(.86,0),(1.62,0)]+[(a,q*b) for q in(-1,1) for a,b in((-1.28,.92),(-.42,1.16),(.46,1.16),(1.28,.90))],float)
    R=V(2.22,1.52,1.98)
    def cells(P):
        q=np.stack([P[:,0],P[:,2]*1.0],1);D=np.sqrt(((q[:,None]-A[None])**2).sum(-1));o=np.sort(D,1);return D.argmin(1),o[:,0],o[:,1]-o[:,0]
    rho=lambda P:np.hypot(P[:,0]/2.22,P[:,2]/1.98)
    def f(P):
        k,a,b=cells(P);r=rho(P);big=r<.86;t=np.arctan2(P[:,2],P[:,0]);seg=np.abs(((t/tau*24)%1)-.5)*2
        lift=np.where(big,.13*np.clip(b/.14,0,1)+.06*np.clip(1-a/.62,0,1),.10*np.clip((1-seg)*4,0,1)+.02);lift=np.where(np.abs(r-.86)<.018,0,lift)
        shell=ball(P,(0,.16,0),R)-lift;q=np.hypot(r-1.02,(P[:,1]-.30)/2.1)*2.1-.15-.09*np.clip((1-seg)*3,0,1);return join(np.maximum(shell,-P[:,1]-.1),q,.05)+.012*rough(P,.35,4)
    def hue(m,n):
        k,a,b=cells(m);r=rho(m);c=np.array([rgb(q) for q in('9a6c34','7f6a30','b07f3e','6d7336','8d5f2e')])[(k*7+3)%5]
        c=c*(1+.18*np.clip(1-a/.5,0,1))[:,None]
        c=np.where((b<.10)[:,None]&(r<.86)[:,None],rgb('4c3a22'),c);edge=r>.875;c=np.where(edge[:,None],rgb('c79a55')*(1+.10*np.sin(np.arctan2(m[:,2],m[:,0])*12))[:,None],c)
        g=rough(m,.55,9)+1.25-np.hypot(m[:,0]+.1,m[:,2]-.05)*1.05;k_=np.clip((g-.05)/.45,0,1)*np.clip((n[:,1]-.35)/.3,0,1);return mix(c,'000000',k_)*1.+np.where((rough(m,.3,2)>0)[:,None],rgb('77b23f'),rgb('5b9638'))*k_[:,None]
    lay(carve(f,(-2.7,-.2,-2.5),(2.7,2.2,2.5),.062,1900),hue,rng=W.rng)
    for x,z,a,q in((1.45,1.75,-.75,1.),(-1.45,1.62,-2.45,.8),(1.45,-1.75,.75,1.),(-1.45,-1.62,2.45,.8)):
        with geo.at((x,.10,z),a,q):
            T=carve(lambda P:np.maximum(ball(P-np.stack([0*P[:,0],.10*np.sin(P[:,0]*2.2),.22*P[:,0]**2],1),(.35,0,0),(1.05,.16,.40)),-9)+.03*rough(P,.24,3),(-.9,-.5,-.7),(1.6,.5,1.2),.045,220);lay(T,lambda m,n:np.where((rough(m,.24,3)>0)[:,None],rgb('a98d4e'),rgb('8b7440'))*(1+.0*m[:,:1]),rng=W.rng)
def turtlehead():
    """Neck at the origin, looking along x. Written as a mesh of its own."""
    def f(P):
        k=join(ball(P,(1.02,.50,0),(.56,.40,.43)),ball(P,(1.40,.40,0),(.34,.27,.28)),.12);k=join(k,limb(P,(-.1,-.15,0),(.85,.36,0),.44,.30),.14)
        for q in(-1,1):k=cut(k,ball(P,(1.33,.60,q*.36),(.17,.14,.12)),.03);k=join(k,limb(P,(1.10,.74,q*.25),(1.48,.66,q*.24),.07),.05)
        k=cut(k,block(P,(1.55,.285,0),(.62,.035,.9)));return k+.022*rough(P,.26,6)
    def hue(m,n):
        t=rough(m,.26,6);c=np.where((t>.05)[:,None],rgb('b9a05a'),rgb('97814a'));c=np.where((m[:,1]<.22)[:,None],rgb('d9c691'),c);c=np.where(((m[:,0]>1.5)&(m[:,1]>.27))[:,None],rgb('7d6636'),c);return np.where((np.abs(m[:,1]-.285)<.03)[:,None]&(m[:,0]>1.22)[:,None],rgb('3a2c1c'),c)
    lay(carve(f,(-.7,-.7,-.7),(1.9,1.1,.7),.040,620),hue,rng=W.rng)
    for q in(-1,1):lump(v(1.28,.70,q*.33),(.15,.15,.11),'f0c94a',11);lump(v(1.31,.755,q*.375),(.085,.09,.07),'17120f',9);lump(v(1.35,.82,q*.38),(.03,.03,.02),'fffdf0',6);lump(v(1.17,.80,q*.32),(.20,.06,.13),'6f5a2c',9);lump(v(1.70,.50,q*.10),(.03,.03,.03),'2a2016',6)
def skull(x,d,y,s=1.,c='b4bba6',tone=.5):
    """A cave that looks back. Cranium, brow, cheekbones, broken teeth; two fires burn in the sockets."""
    a=.40;up=lambda p:np.stack([p[...,0],p[...,1]*cos(a)+p[...,2]*sin(a)-.18,p[...,2]*cos(a)-p[...,1]*sin(a)+.95],-1)
    sock=lambda P:np.minimum(ball(P,(-.74,2.20,1.42),(.50,.44,.72)),ball(P,(.74,2.20,1.42),(.50,.44,.72)))
    mouth=lambda P:block(P,(0,.70,1.25),(1.50,.66,2.3),.18)
    def nose(P):return np.minimum(limb(P,(-.05,1.72,1.75),(-.19,1.34,1.85),.09,.15),limb(P,(.05,1.72,1.75),(.19,1.34,1.85),.09,.15))
    def f(P):
        k=ball(P,(0,2.75,-.45),(1.98,1.72,2.05))
        for q in(-1,1):
            k=join(k,limb(P,(q*1.35,2.78,.98),(q*.20,2.48,1.66),.30,.26),.22);k=join(k,limb(P,(q*1.62,1.95,.35),(q*.78,1.42,1.42),.30,.24),.18);k=cut(k,ball(P,(q*2.12,2.25,.55),(.46,.62,.80)),.22)
            k=join(k,limb(P,(q*1.42,1.55,-.15),(q*1.16,.10,.55),.34,.34),.16)
        k=join(k,block(P,(0,1.38,.86),(1.62,.86,1.36),.24),.22);k=join(k,limb(P,(-1.05,.02,.72),(1.05,.02,.72),.34),.14);k=join(k,limb(P,(-.55,.02,1.22),(.55,.02,1.22),.30),.18)
        k=cut(k,mouth(P),.06);k=cut(k,sock(P),.07);k=cut(k,nose(P),.03)
        z=[(.35,4.6,-.4),(.72,4.1,.55),(.44,3.72,1.0),(.86,3.22,1.28),(.66,2.90,1.45)]
        for p,q in zip(z,z[1:]):k=cut(k,limb(P,p,q,.075,.06))
        k=cut(k,hewn(P,(-1.25,3.95,.15),.50,12,5));return k+.05*rough(P,.72,8)
    def hue(m,n):
        b=rgb(c);t=rough(m,.72,8);o=b*(1+.10*t[:,None]);k=np.clip((rough(m,.9,3)+.55*n[:,1]-.25*(m[:,1]-2.2)-.30)/.6,0,.9);o=o*(1-k)[:,None]+rgb('6f8c5c')*k[:,None];o=np.where((m[:,1]<.5)[:,None],b*.74,o)
        dark=np.clip(-np.minimum(np.minimum(sock(m)-.06,mouth(m)-.05),np.minimum(nose(m)-.05,hewn(m,(-1.25,3.95,.15),.50,12,5)-.05))/.14,0,1);return o*(1-dark[:,None])+rgb('141c1b')*dark[:,None]
    T=carve(f,(-2.5,-.5,-2.7),(2.5,4.8,2.4),.082,2400);R_=lambda p:up(np.asarray(p,float))
    with at(x,d,y,0,s):
        lay(up(T),lambda m,n:hue(T.mean(1),normals(T)),rng=W.rng)
        rim=[(-.66,.27,.30),(-.40,.34,.42),(-.14,.30,.36),(.13,.33,.44),(.40,.28,.20),(.66,.31,.34)]
        for i,(u,w,h) in enumerate(rim):
            z=1.50-.42*u*u;p=v(u,1.10,z);rod(R_(p),R_(p-Y*h*.6),w*.50,shade('ece4c8',.04),6,w*.46,caps=False);rod(R_(p-Y*h*.6),R_(p-Y*h+v(.03*(-1)**i,0,0)),w*.46,shade('dfd4b0',.05),6,w*(.18 if i==4 else .34))
        for i,(u,w,h) in enumerate(((-.56,.26,.20),(-.28,.28,.30),(.30,.28,.16),(.58,.25,.27))):p=v(u,.24,1.46-.30*u*u);rod(R_(p),R_(p+Y*h),w*.48,shade('ddd2ae',.05),6,w*.34)
        for q in(-1,1):e=R_(v(q*.74,2.10,1.22));flame(e[0],e[1]-.10,e[2],.40,tone);rod(e-Y*.14,e-Y*.02,.16,'86ffae',7,.10,wind=GLOW)
    shore(x,d,[(2.1*s*cos(t),1.7*s*sin(t)) for t in np.arange(16)*tau/16])
def masonry(P,c,s,h=.42,w=.62,deep=.035):
    """Joints of cut stone on the sides of a block that stands at c."""
    q=P-V(*c);y=q[:,1]/h;row=np.floor(y);a=np.abs(y-np.round(y))*h;u=np.where(np.abs(q[:,0])/s[0]>np.abs(q[:,2])/s[2],q[:,2],q[:,0])/w+.5*(row%2);b=np.abs(u-np.round(u))*w;return deep*np.clip(1-np.minimum(a,b)/.045,0,1)
def curtain(x0,x1,z,y0,y1,rows=5,bow=.10):
    """Water that hangs from a beam."""
    n=5;pr=None
    for t in np.linspace(0,1,rows):
        b=max(0,(t-.74)/.26);row=[(v(x0+(x1-x0)*j/n,y0+(y1-y0)*t,z+bow*t*t+.05*(1-(2*j/n-1)**2)),(j/n*255,(y0-y1)*t*25.5,b*235)) for j in range(n+1)]
        if pr:
            for j in range(n):vface([pr[j][0],pr[j+1][0],row[j+1][0],row[j][0]],[pr[j][1],pr[j+1][1],row[j+1][1],row[j][1]],FALL)
        pr=row
def vine(p,ln,seed=0,c=('3f9a6a','5cb87c','2f7f5a')):
    g=np.random.default_rng(seed);p=np.asarray(p,float);n=max(2,int(ln/.16))
    for i in range(n):
        q=p-Y*ln*i/n+v(.03*sin(i*2+seed),0,.02);w=.10*(1-.5*i/n);col=rgb(c[i%3])*g.uniform(.9,1.1)
        for z in(-1,1):face(col*(1. if z>0 else .86),q,q+v(z*w,-.05,.04),q+v(z*w*.55,-.19,.03),wind=10+int(26*i/n))
def gate(x,d,y,s=1.,stone='cfc2a6'):
    """A gate for giants. The sea runs down inside it; no one has found the spring."""
    G1=[((q*1.20,1.58,0),(.74,3.1,.80)) for q in(-1,1)]
    def f(P):
        k=np.full(len(P),9.)
        for c,z in G1:
            t=np.clip(P[:,1]/3.1,0,1);Q=P.copy();Q[:,0]=c[0]+(P[:,0]-c[0])*(1+.16*t);Q[:,2]=P[:,2]*(1+.16*t);k=np.minimum(k,block(Q,c,z,.03)+masonry(P,(c[0],0,0),z));k=np.minimum(k,block(P,(c[0],.20,0),(1.02,.46,1.08),.05))
            k=np.minimum(k,block(P,(c[0],3.02,0),(.90,.16,.96),.03))
        k=np.minimum(k,block(P,(0,3.38,0),(3.75,.50,1.02),.04)+.03*np.clip(1-np.abs(np.abs(P[:,0])-.66)/.035,0,1)+.03*np.clip(1-np.abs(np.abs(P[:,0])-1.45)/.035,0,1))
        k=np.minimum(k,block(P,(0,3.73,0),(4.10,.20,1.30),.03));k=np.minimum(k,block(P,(-.10,3.95,0),(2.9,.24,.92),.03)+.03*np.clip(1-np.abs(((P[:,0]+10)%.72)-.36)/.03,0,1));k=np.minimum(k,block(P,(-.15,4.14,0),(1.7,.16,.62),.03))
        k=cut(k,hewn(P,(2.05,3.95,.45),(.62,.5,.55),12,3));k=cut(k,hewn(P,(1.45,4.25,-.2),(.42,.34,.55),12,8));k=cut(k,hewn(P,(-2.1,3.6,-.5),.34,11,4));k=cut(k,hewn(P,(-1.62,.9,.45),.24,11,5));k=cut(k,hewn(P,(.86,2.3,.45),.20,11,6))
        return k+.018*rough(P,.33,2)
    def hue(m,n):
        b=rgb(stone);r=rough(m,.33,2);o=b*(1+.06*r[:,None]);base=m[:,1]<.45;o=np.where(base[:,None],rgb('b0a184'),o);o=np.where(((m[:,1]>3.62)&(m[:,1]<3.84)&(np.abs(n[:,1])<.5))[:,None],rgb('dcae52'),o);o=np.where(((m[:,1]>2.93)&(m[:,1]<3.11)&(np.abs(n[:,1])<.5))[:,None],rgb('dcae52'),o)
        k=np.clip((rough(m,.8,11)*.9+.60*n[:,1]-.14*np.abs(m[:,0]+1.1)-.30)/.7,0,.85);wet=(m[:,1]<1.1)&(np.abs(m[:,0])<.95);o=np.where(wet[:,None],o*.72,o);return o*(1-k)[:,None]+rgb('5ba378')*k[:,None]
    T=carve(f,(-2.4,-.3,-1.0),(2.4,4.5,1.0),.055,2300)
    with at(x,d,y,0,s):
        lay(T,hue,rng=W.rng);curtain(-.84,.84,.06,3.14,.10)
        # The mark of the sea on the beam: a sun between two rows of waves.
        for i in range(12):a,b=i*tau/12,(i+1)*tau/12;q=lambda t,r_,z:v(r_*cos(t),3.38+r_*sin(t),z);face('e9b949',q(a,.19,.545),q(b,.19,.545),v(0,3.38,.60));face('fff0b8' if i%2 else 'f3cd6a',q(a,.20,.53),q((a+b)/2,.29 if i%2==0 else .25,.53),q(b,.20,.53))
        for z in(-1,1):
            for i in range(3):o=v(z*(.84+.30*i) if i<2 else z*1.62,3.33,.535);w=.13;face('3f97ad',o+v(-w,-.10,0),o+v(w,-.10,0),o+v(w*z*.7,.06,.02),o+v(z*w*.1,.15,.02));face('7fd0d8',o+v(z*w*.1,.15,.02),o+v(z*w*.7,.06,.02),o+v(z*w*.95,.13,.02))
        for px,pz,l,k in((-1.78,.66,1.15,1),(-1.60,.66,.8,2),(-1.95,.66,.6,3),(1.66,.66,.95,4),(1.50,.66,.55,5),(-.62,.54,.42,6),(.70,.54,.36,7),(-.30,.66,.3,8)):vine((px,3.62,pz),l,k)
        for q,z in((-1,.62),(1,.62)):rod((q*1.20,.43,z),(q*1.20,.56,z),.14,'8a6a3a',8,.24);flame(q*1.20,.60,z,.30,0.)
def ringbeam(x,d,y,s=1.,gap=(13,17),n=20):
    """The carved ring over the columns of a round hall: cut blocks with a gold line let into the top, broken where the roof came down."""
    g=np.random.default_rng(5);q=lambda t,r_,h:v(r_*cos(t),h,-r_*sin(t))
    def ring(a,b,r0,r1,h0,h1,c,ends=True):
        for (p,hp),(u,hu),k in(((r1,h0),(r1,h1),.96),((r1,h1),(r0,h1),1.),((r0,h1),(r0,h0),.88)):face(rgb(c)*k,q(a,p,hp),q(b,p,hp),q(b,u,hu),q(a,u,hu))
        if ends:[face(rgb(c)*.82,q(t,r0,h0),q(t,r1,h0),q(t,r1,h1),q(t,r0,h1)) for t in(a,b)]
    with at(x,d,y,0,s):
        for i in range(n):
            if gap[0]<=i<=gap[1]:continue
            a,b=.31+i*tau/n,.31+(i+1)*tau/n;e=.012;edge=i in(gap[0]-1,gap[1]+1);c=rgb(('c6b898','bbac8b','cfc1a2')[int(g.integers(3))])*g.uniform(.96,1.03);dy=g.uniform(-.012,.012)
            if edge:
                # The last stone on each side hangs on by half.
                w=(b-a)*.55;a,b=(a,a+w) if i<gap[0] else (b-w,b);dy-=.03
            m=(a+b)/2;ring(a+e,b-e,1.49,1.85,dy,.22+dy,c);ring(a+e*.4,b-e*.4,1.43,1.93,.22+dy,.31+dy,c*1.05)
            for u,w_ in((a+e,m),(m,b-e)):face('c8912f',q(u,1.72,.318+dy),q(w_,1.72,.318+dy),q(w_,1.64,.318+dy),q(u,1.64,.318+dy));ring(u+.035,w_-.035,1.84,1.875,.06+dy,.15+dy,'b9893a',False)
            if i%3==1 and not edge:
                for k in range(4):lump(q(a+(b-a)*g.uniform(.1,.9),g.uniform(1.50,1.9),.33),(.10,.05,.10),('6fb98c','4f9a70')[k%2],8)
                vine(q(m,1.94,.24),g.uniform(.3,.6),i)
def fallen(x,d,y,s=1.,seed=3,c='c2b493'):
    """A block that came down and split."""
    with at(x,d,y,seed,s):
        for i,(a,b) in enumerate(((0,.34),(.52,.22),(-.30,.18))):T=carve(lambda P:np.maximum(block(P,(0,0,0),(b*1.7,b*1.1,b*1.2),.02),hewn(P,(0,0,0),b*1.05,10,seed+i)),(-.6,)*3,(.6,)*3,.04,70);lay(T+V(a,b*.35,.2*i*(-1)**i),c,rng=W.rng)
def maw(x,d,y,s=1.,stone='4a3a86',lit='ff7ad8'):
    """A way down: a crater with a stair round its wall, and something growing at the bottom."""
    def f(P):
        r=np.hypot(P[:,0],P[:,2]);t=np.arctan2(P[:,2],P[:,0]);lip=.62+.10*np.sin(3*t+1)+.07*np.sin(7*t);out=(r-1.78-.10*np.sin(5*t))*.80+P[:,1]*.55;k=np.maximum(out,P[:,1]-lip+.25*np.maximum(r-1.45,0))
        st=((t+2.2)/tau)%1.;h=.50-.95*st;stair=np.maximum(np.abs(r-1.05)-.17,P[:,1]-np.floor(h*9)/9.);k=np.maximum(k,1.24-.16*np.clip(.7-P[:,1],0,1.4)-r);k=np.minimum(k,np.maximum(stair,P[:,1]-.5));return k+.045*rough(P,.45,12)
    def hue(m,n):
        r=np.hypot(m[:,0],m[:,2]);o=rgb(stone)*(1+.14*rough(m,.45,12)[:,None]);low=np.clip((.62-m[:,1])/.75,0,1)*(r<1.30);o=o*(1-.62*low[:,None])+rgb(lit)*(.34*np.clip((.05-m[:,1])/.5,0,1)*(r<1.3))[:,None];return np.where(((r>1.18)&(r<1.48)&(n[:,1]>.6)&(m[:,1]>.45))[:,None],rgb('6a55b4'),o)
    with at(x,d,y,0,s):
        lay(carve(f,(-2.3,-.62,-2.3),(2.3,1.0,2.3),.06,1700),hue,rng=W.rng);n=18
        for i in range(n):
            a,b=i*tau/n,(i+1)*tau/n
            for r0,r1,c in((0,.30,'ffe0ff'),(.30,.62,'d86ae8'),(.62,1.12,'6a2fb0')):q=lambda t,r_:v(r_*cos(t+r_*1.6),-.33,r_*sin(t+r_*1.6));face(rgb(c)*(1. if i%3 else .72),q(a,r0),q(b,r0),q(b,r1),q(a,r1),wind=GLOW)
        for a,r_,h,c in((.6,.34,.95,lit),(2.4,.42,.66,'8fe6ff'),(4.3,.36,.80,lit),(5.4,.62,.44,'b45cff')):
            p=v(r_*cos(a),-.36,r_*sin(a));u=p+v(.16*cos(a),h,.16*sin(a));k=len(geo.colors);rod(p,p+(u-p)*.7,.13,rgb(c)*.72,5,.15,caps=False);rod(p+(u-p)*.7,u,.15,rgb(c)*1.1,5,.01,caps=False)
            for m in range(k,len(geo.colors)):geo.colors[m]=geo.colors[m][:3]+bytes([GLOW])
