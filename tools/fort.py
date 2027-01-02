"""The great sea fortress of the siege (game/fury/siege.gd).  python tools/fort.py [fort ...]
Then  godot --headless --path game --script res://bake.gd -- fort
One plan, three forts: the stone, the roofs, the dress of the land and the tops of the towers change.
Everything that falls is a mesh of its own with a pivot, so the fight can throw it down piece by piece; what stays is land,
town and the stumps. Pieces are lit together with the whole fort and then kept apart. fort.json holds pivots, guns, fires and guards.
x to the right, y up, z towards the reader. The shore in front of the gate is z 0."""
import sys,json
import atlas_world as W
from atlas_world import *
import isles as I
import shore
from haven import gable,B,barrel,flagpole
import haven
from coast import crate
from carve import carve,lay,block,hewn,rough,ball,cut,join,normals,plane,V
W.FINE=.50
THEME=[
 dict(sea=1,stone='dcc092',dark='ab8a5e',trim='f3e5c2',roof='c9472f',cloth='d8322e',gold='ffc24a',leaf=0,form=0),
 dict(sea=3,stone='a3b6ca',dark='6d839c',trim='f2f8fc',roof='2d62a4',cloth='2f9fd0',gold='ffe08a',leaf=1,form=1),
 dict(sea=4,stone='6a5c68',dark='433845',trim='94808c',roof='a02a30',cloth='f08a2a',gold='ffb040',leaf=2,form=2)]
T=THEME[0];META={}
WOOD,IRON='6b4226','3a3944'
def r(a,b):return W.rng.uniform(a,b)
def stone(k=.07):
    q=W.rng.random();return shade(T['dark'] if q<.07 else (T['trim'] if q>.95 else T['stone']),k)
# ---------------------------------------------------------------- masonry
def drum(x,z,y0,y1,r0,r1,n=12,row=.74,cap=True,jag=0.):
    """A round wall laid in courses. jag breaks its rim."""
    m=max(1,round((y1-y0)/row));A=np.arange(n)*tau/n
    top=[y1-jag*W.rng.random() for _ in range(n)]
    for k in range(m):
        t0,t1=k/m,(k+1)/m;q0,q1=r0+(r1-r0)*t0,r0+(r1-r0)*t1;off=(k%2)*.5*tau/n
        for i in range(n):
            a,b=A[i]+off,A[i]+tau/n+off;h0,h1=y0+(y1-y0)*t0,y0+(y1-y0)*t1
            ha=min(h1,top[i]);hb=min(h1,top[(i+1)%n])
            if max(ha,hb)<=h0:continue
            o=r(-.035,.045);f=lambda a,q,h:v(x+(q+o)*cos(a),h,z+(q+o)*sin(a));face(stone(),f(a,q0,h0),f(b,q0,h0),f(b,q1,max(h0,hb)),f(a,q1,max(h0,ha)))
    if cap:face(shade(T['trim'],.03)*.86,*[v(x+r1*cos(a),y1-jag*.6,z+r1*sin(a)) for a in A][::-1])
def teeth(x,z,y,q,n=8,w=.52,h=.62,t=.34,c=None):
    if T['form']==1:
        # Ice has grown where the merlons were.
        for i in range(n*2):
            a=(i+.5)*tau/n/2;H_=h*(1.9 if i%2 else 1.15)*r(.85,1.2);o=v(x+q*cos(a),y,z+q*sin(a));e=v(.22*cos(a),H_,.22*sin(a));[rod(o-Y*.1,o+e*.55,w*.42,shade(('bfe3f6','e9f8ff')[i%2],.05),5,w*.34,caps=False),rod(o+e*.55,o+e,w*.34,shade('f7fdff',.03),5,.01,caps=False)]
        return
    if T['form']==2:
        # Iron tusks that bend inwards.
        for i in range(n):
            a=(i+.5)*tau/n;o=v(x+q*cos(a),y,z+q*sin(a));u=v(cos(a),0,sin(a));p1,p2=o+u*.22+Y*h*.8,o-u*.10+Y*h*1.9
            with geo.at(tuple(o),a+pi/2):B(0,h*.22,0,w*1.1,h*.46,t*1.1,T['stone'])
            rod(o,p1,w*.30,shade('4a3d48',.08),5,w*.24,caps=False);rod(p1,p2,w*.24,shade('5d4b56',.08),5,.02,caps=False)
        return
    for i in range(n):
        a=(i+.5)*tau/n
        with geo.at((x+q*cos(a),y,z+q*sin(a)),a+pi/2):B(0,h/2,0,w,h,t,c or T['stone']);B(0,h+.04,0,w+.10,.10,t+.10,T['trim'])
def courses(P,x,z,h=.62,w=.95,deep=.05,r_=None):
    """Joints of a round or straight wall."""
    y=P[:,1]/h;row=np.floor(y);a=np.abs(y-np.round(y))*h;u=(np.arctan2(P[:,2]-z,P[:,0]-x)*r_ if r_ else P[:,0])/w+.5*(row%2);b=np.abs(u-np.round(u))*w;return deep*np.clip(1-np.minimum(a,b)/.07,0,1)
def sooted(m,n,seed=0,low=0.):
    c=rgb(T['stone'])*np.ones((len(m),1));k=rough(m,.62,seed+3);c=c*(1+.13*k[:,None]);d=np.clip(.55*rough(m,1.5,seed+5)+.62-.16*(m[:,1]-low),0,1)*(.35+.65*(rough(m,.9,seed)>-.2));c=c*(1-.58*d)[:,None]+rgb('2a2226')*(.46*d)[:,None];fresh=(n[:,1]>.55)&(k>.25);return np.where(fresh[:,None],rgb(T['trim'])*.86,c)
def laid(mask,at_,soot=1.,around=False):
    """Masonry as loose blocks: mask[i,k] says which stand (i along, k up). at_(u,h,w): a place in the wall, w 0 outside, 1 inside.
    Every open side of a stone is drawn, so a breach shows how thick the wall was."""
    n,m=mask.shape;g=W.rng;has=lambda i,k:(0<=k<m) and ((mask[i%n,k]) if around else (0<=i<n and mask[i,k]))
    for k in range(m):
        o=.5*(k%2)
        for i in range(n):
            if not mask[i,k]:continue
            lone=not has(i,k+1);e=g.uniform(-.05,.05);tip=g.uniform(-.10,.12) if lone else 0.;q=.03;c=stone(.10)*(1-.30*soot*g.random());P_=lambda u,h,w:at_(i+o+u,k+h+(tip*(u-.5) if h>.5 else 0),w+(e if w<.5 else -e*.5))
            A,B_,C,D_=[P_(q,q*.5,0),P_(1-q,q*.5,0),P_(1-q,1-q*.5,0),P_(q,1-q*.5,0)],[P_(q,q*.5,1),P_(1-q,q*.5,1),P_(1-q,1-q*.5,1),P_(q,1-q*.5,1)],None,None
            face(c,*A);face(c*.72,*B_[::-1])
            if lone:face(c*1.16,A[3],A[2],B_[2],B_[3])
            if not has(i-1,k):face(c*.84,A[0],A[3],B_[3],B_[0])
            if not has(i+1,k):face(c*.84,A[1],B_[1],B_[2],A[2])
def torn(n,m,least,seed,around=False):
    """Which stones stand after the guns: steps, a gap or two, a tooth that held."""
    g=np.random.default_rng(seed);t=np.arange(n)/n*tau;p=g.uniform(0,tau,3);h=least+(1-least)*(.5+.34*np.sin(t+p[0])+.20*np.sin(3*t+p[1])+.14*np.sin(5*t+p[2]));H_=np.clip(np.round(h*m+g.uniform(-.6,.6,n)),max(1,round(least*m*.6)),m).astype(int);return np.arange(m)[None]<H_[:,None]
def heap(x,z,w,d,y,h,k,s=.45,seed=1):
    """Its own stones, where they came to rest."""
    g=np.random.default_rng(seed);n=11;pr=None
    for q,t in((1.,0.),(.62,.62),(0.,1.)):
        ring=[v(x+w*q*cos(a)*g.uniform(.88,1.1),y+h*t*g.uniform(.85,1.1),z+d*q*sin(a)*g.uniform(.88,1.1)) for a in np.arange(n)*tau/n]
        if pr:
            for i in range(n):face(shade(T['dark'],.14)*.82,pr[i-1],pr[i],ring[i],ring[i-1])
        pr=ring
    for i in range(k):
        a=i*2.4;t=np.sqrt((i+.5)/k);px,pz=x+w*t*cos(a),z+d*t*sin(a);q=s*g.uniform(.6,1.3)
        with geo.at((px,y+h*(1-t)+q*.12,pz),g.uniform(0,3)):block_(q*1.35,q*.72,q,stone(.14)*g.uniform(.75,1.05))
def broken_drum(x,z,y0,y1,q,t=.55,seed=1,faces=0,fill=.5):
    n=max(11,round(tau*q/.98));m=max(3,round((y1-y0)/.52));M=torn(n,m,.30,seed,True);hh=(y1-y0)/m
    laid(M,lambda u,h,w:v(x+(q-t*w)*cos(u*tau/n),y0+h*hh,z+(q-t*w)*sin(u*tau/n)),around=True);heap(x,z,q-t*.8,q-t*.8,y0,(y1-y0)*fill,int(9+q*4),.34+.05*q,seed)
def broken_wall(x0,x1,y0,tops,z,t=1.5,seed=1,faces=0):
    hh=.50;n=max(4,round((x1-x0)/.92));m=int(np.ceil((max(tops)-y0)/hh));H_=np.interp((np.arange(n)+.5)/n,np.linspace(0,1,len(tops)),tops);M=np.arange(m)[None]<np.maximum(1,np.round((H_-y0)/hh))[:,None]
    # Two skins of stone with their joints apart, the back one broken lower here and higher there
    M2=np.arange(m)[None]<np.maximum(1,np.round((np.roll(H_,1)*.86+.14*H_.mean()-y0)/hh))[:,None]
    laid(M,lambda u,h,w:v(min(x1,x0+u*(x1-x0)/n),y0+h*hh,z+t/2+.10*(1-h/m)-t*.46*w));laid(M2,lambda u,h,w:v(min(x1,x0+(u+.4)*(x1-x0)/n),y0+h*hh+.06,z-t*.04-t*.46*w));g=np.random.default_rng(seed)
    for i in range(max(2,round((x1-x0)/2.2))):heap(x0+(i+.5)*2.2+g.uniform(-.4,.4),z+t/2+.55,1.2,.62,y0,g.uniform(.45,.9),9,.42,seed+i)
def mountain(x,d,q,h,kind=None,n=15):
    """Cliffs behind the bay: a table, a blade or a horn. Upright layers of rock with ledges between, paler the further off."""
    sd=int(abs(x*13+d*7))%97;kind=sd%3 if kind is None else kind;g=np.random.default_rng(sd);sk=SKIN[W.sea];F_=T['form'];far=float(np.clip((d-10.)/16.,0,1))*.50;air=rgb(('a4bfc6','c9dcea','7a5258')[F_]);o=v(x,0,-d)
    m=(5,6,6)[kind];A=np.arange(n)*tau/n+g.uniform(-.10,.10,n);rib=1+.13*np.where(np.arange(n)%2,1,-1)*g.uniform(.3,1.,n)+.10*np.sin(2*A+sd);flatx=(1.05,1.25,1.)[kind];flatz=(.95,.62,.95)[kind];lean=g.uniform(-.25,.25)*q+(0,0,.5*q)[kind]*g.choice([-1,1])
    prof=(lambda t:1-.30*t,lambda t:1-.66*t**1.2,lambda t:1-.84*t**.95)[kind];Yk=np.cumsum(np.r_[0,g.uniform(.7,1.4,m)]);Yk=Yk/Yk[-1]*h
    def ring(t,y,k,w=1.,rough_=.05):r_=q*prof(t)*w*rib*(1+g.uniform(-rough_,rough_,n));up=.10*h/m*np.sin(3*A+k*1.7);return [o+v(r_[i]*cos(A[i])*flatx+lean*max(0,y/h)**1.6,y+(up[i] if 0<y<h else (.5*up[i] if y else 0)),r_[i]*sin(A[i])*flatz) for i in range(n)]
    paint=lambda c,j=.06:(rgb(c)*(1-far)+air*far)*g.uniform(1-j,1+j);base_=rgb(sk[4]);pr=ring(0,-.3,0,1.05)
    for k in range(m):
        t0,t1=k/m,(k+1)/m;c=base_*(1.,1.17,.84,1.06,.92,1.14)[(k+sd)%6];foot_=ring(t0+.02,Yk[k]+(.02 if k else -.2),k,1.,.03);lip=ring(t0+.35/m,Yk[k+1],k+1,.985,.03);last=k==m-1
        for i in range(n):
            if k:face(paint(sk[2] if F_==0 and k<m-1 and (i+k)%3 else ('f4fbff' if F_==1 else c*1.16),.05),pr[i-1],pr[i],foot_[i],foot_[i-1])
            j=i-1;mid0,mid1=(foot_[j]*.45+lip[j]*.55),(foot_[i]*.45+lip[i]*.55);out=unit(np.array([cos(A[i]),0,sin(A[i])]))*q*.05*(1 if i%2 else -.6);mid1=mid1+out*0
            face(paint(c*.94),foot_[j],foot_[i],mid1,mid0);face(paint(c*1.05),mid0,mid1,lip[i],lip[j])
        pr=lip
    top=sum(pr)/n+Y*(.06*h/m+(.05*h if kind==2 else 0))+v(g.uniform(-.2,.2)*q,0,0);tone_=((sk[2],sk[3]),('f9fdff','e3f1fa'),(base_*.9,base_*1.05))[F_];inner=[(a_*.5+top*.5)+v(g.uniform(-.08,.08)*q,g.uniform(-.02,.05)*h/m,g.uniform(-.08,.08)*q) for a_ in pr[::2]];k_=len(inner)
    for i in range(n):c=inner[((i-1)//2)%k_];e=inner[(i//2)%k_];face(paint(rgb(tone_[int(g.integers(2))])*.9,.07),pr[i-1],pr[i],e);(c is not e) and face(paint(rgb(tone_[int(g.integers(2))])*.92,.07),pr[i-1],e,c)
    for i in range(k_):face(paint(rgb(tone_[int(g.integers(2))])*.96,.07),inner[i-1],inner[i],top)
    if F_==0 and kind!=2:
        for i in range(5):a=i*2.4+sd;p_=top*(1-.55)+pr[int(a*3)%n]*.55;bush(p_[0],-p_[2],p_[1]-.1,q*.17,('4c9a3a','6cb23f','3f8434'))
def collar(x,z,y,q,h=.34,n=12):rod(v(x,y,z),v(x,y+h,z),q*.90,T['dark'],n,q*1.04,caps=False);rod(v(x,y+h,z),v(x,y+h+.16,z),q*1.06,T['trim'],n)
def slit(x,y,z,yaw=0,w=.20,h=.62,lit=False):
    with geo.at((x,y,z),yaw):B(0,0,0,w+.16,h+.16,.10,T['trim']);face('ffb648' if lit else '2a2026',v(-w/2,-h/2,.07),v(w/2,-h/2,.07),v(w/2,h/2,.07),v(-w/2,h/2,.07),wind=GLOW if lit else 0)
def cone(x,z,y,q,h,n=10,c=None,knob=True):
    c=c or T['roof']
    if T['form']==1:
        # A needle of blue ice in a collar of snow.
        k=7;h*=1.38;L=[(1.02,-.02,'f4fbff'),(.80,.10,'f4fbff'),(.62,.16,'7fc2ea'),(.46,.48,'a9dcf6'),(.20,.80,'d8f2ff'),(.0,1.,'ffffff')]
        for (a0,h0,c0),(a1,h1,c1) in zip(L,L[1:]):
            for i in range(k):a,b=i*tau/k,(i+1)*tau/k;f=lambda a,t,u:v(x+q*t*cos(a+u*.6),y+h*u,z+q*t*sin(a+u*.6));face(rgb(c1)*(1.,.82,.93)[i%3]*r(.96,1.03),f(a,a0,h0),f(b,a0,h0),f(b,a1,h1),f(a,a1,h1))
        for i in range(5):a=i*tau/5+.4;o=v(x+q*.62*cos(a),y+h*.08,z+q*.62*sin(a));rod(o,o+v(.25*cos(a),h*r(.28,.44),.25*sin(a)),q*.20,shade('bfe6fa',.06),5,.01,caps=False)
        return
    if T['form']==2:
        # An iron cap with ribs over a fire that never went out.
        L=[(1.04,0),(.94,.20),(.62,.44),(.34,.52),(.30,.86),(.40,.94)]
        for j,((a0,h0),(a1,h1)) in enumerate(zip(L,L[1:])):
            for i in range(n):a,b=i*tau/n,(i+1)*tau/n;f=lambda a,t,u:v(x+q*t*cos(a),y+h*u,z+q*t*sin(a));face(shade(('5a3a40','7a2f30','8e3a32','453842','5a4a54')[j],.07),f(a,a0,h0),f(b,a0,h0),f(b,a1,h1),f(a,a1,h1))
        for i in range(n):
            if i%2:continue
            a=i*tau/n;P_=[v(x+q*t*1.03*cos(a),y+h*u+.02,z+q*t*1.03*sin(a)) for t,u in L[:4]];[rod(m0,m1,.06*max(1,q*.6),'2f2831',4,caps=False) for m0,m1 in zip(P_,P_[1:])];rod(P_[0],P_[0]+v(.35*q*cos(a),.42*q,.35*q*sin(a)),.09*q,'4a3d48',5,.01,caps=False)
        rod(v(x,y+h*.90,z),v(x,y+h*.95,z),q*.34,'ff8a2a',8,wind=GLOW);return
    L=[(1.,0),(.66,.30),(.34,.62),(.02,1.)]
    for (a0,h0),(a1,h1),k in zip(L,L[1:],(.84,1.,1.12)):
        for i in range(n):
            a,b=i*tau/n,(i+1)*tau/n;f=lambda a,t,u:v(x+q*t*cos(a),y+h*u,z+q*t*sin(a));face(rgb(c)*k*r(.92,1.06),f(a,a0,h0),f(b,a0,h0),f(b,a1,h1),f(a,a1,h1))
    face(rgb(c)*.5,*[v(x+q*cos(a),y,z+q*sin(a)) for a in np.arange(n)*tau/n])
    if knob:lump(v(x,y+h+.05,z),(.16,.22,.16),T['gold'],8)
def drape(x,y,z,w,h,c=None,yaw=0.,mark=True):
    """A long banner hung on a wall. It stirs towards its foot."""
    c=c or T['cloth'];n=5
    with geo.at((x,y,z),yaw):
        rod(v(-w*.62,.05,.06),v(w*.62,.05,.06),.05,T['gold'],5)
        for i in range(n):
            a,b=i/n,(i+1)/n;wa,wb=int(1+26*a*a),int(1+26*b*b)
            for s0,s1,k in((-.5,-.36,0),(-.36,.36,1),(.36,.5,0)):face(rgb(c)*(1. if i%2 else .93) if k else rgb(T['gold']),v(s0*w,-h*a,.10),v(s1*w,-h*a,.10),v(s1*w,-h*b,.10),v(s0*w,-h*b,.10),wind=(wa+wb)//2)
        face(rgb(c)*.9,v(-w*.5,-h,.10),v(w*.5,-h,.10),v(0,-h-w*.42,.12),wind=28)
        if mark:
            # A skull for the phone: one pale disc, two dark eyes, crossed bones.
            y0=-h*.40;q=w*.25;P=[v(q*cos(a),y0+q*sin(a),.15) for a in np.arange(8)*tau/8];face('fff3d8',*P,wind=5)
            B(0,y0-q*.95,.14,q*.95,q*.5,.03,'fff3d8')
            for s in(-1,1):B(s*q*.40,y0+.02,.17,q*.42,q*.46,.02,'2a1a1c');rod(v(-s*q*1.5,y0-q*1.5,.13),v(s*q*1.5,y0-q*2.3,.13),q*.16,'fff3d8',4)
def rampart(x0,x1,y0,y1,z,t=1.5,jag=0.,merlon=True,back=True):
    """Straight wall, its face to the reader, laid in blocks."""
    n=max(1,round((x1-x0)/1.05));m=max(1,round((y1-y0)/.72));lean=.22
    top=[y1-(jag*W.rng.random() if jag else 0) for _ in range(n+1)]
    for k in range(m):
        for i in range(-1,n):
            a=x0+(x1-x0)*(i+.5*(k%2))/n;b=a+(x1-x0)/n;a,b=max(a,x0),min(b,x1)
            if b-a<.05:continue
            h0,h1=y0+(y1-y0)*k/m,y0+(y1-y0)*(k+1)/m;u=lambda q:np.interp(q,np.linspace(x0,x1,n+1),top);ha,hb=min(h1,u(a)),min(h1,u(b))
            if max(ha,hb)<=h0:continue
            f=lambda q,h:v(q,h,z+t/2+lean*(1-(h-y0)/(y1-y0))+o);o=r(-.03,.05);face(stone(),f(a,h0),f(b,h0),f(b,max(h0,hb)),f(a,max(h0,ha)))
    for s,x in((-1,x0),(1,x1)):face(shade(T['dark']),v(x,y0,z-t/2),v(x,y0,z+t/2+lean),v(x,top[0 if s<0 else -1],z+t/2),v(x,top[0 if s<0 else -1],z-t/2))
    for i in range(n):
        a,b=x0+(x1-x0)*i/n,x0+(x1-x0)*(i+1)/n;face(shade(T['trim'],.05)*.9,v(a,top[i],z+t/2),v(b,top[i+1],z+t/2),v(b,top[i+1],z-t/2),v(a,top[i],z-t/2))
    if back:face(T['dark'],v(x0,y0,z-t/2),v(x1,y0,z-t/2),v(x1,y1-jag,z-t/2),v(x0,y1-jag,z-t/2))
    if merlon:
        B((x0+x1)/2,y1-.10,z+t/2+.08,x1-x0,.20,.22,T['trim']);k=max(1,round((x1-x0)/1.0))
        for i in range(k):q=x0+(x1-x0)*(i+.5)/k;B(q,y1+.30,z+t/2-.10,.56,.60,.36,T['stone']);B(q,y1+.63,z+t/2-.10,.66,.10,.46,T['trim'])
def rubble(x,z,w,d,k,s=.5,y=0.):
    for i in range(k):
        a,b=r(-1,1),r(-1,1);q=s*r(.5,1.35)
        with geo.at((x+a*w,y+q*.2,z+b*d),r(0,3)):block_(q*r(.8,1.5),q*r(.5,.9),q,stone(.12)) if i%3 else lump(v(0,0,0),(q*.7,q*.5,q*.6),stone(.12),9)
def block_(a,b,c,col):B(0,0,0,a,b,c,col)
def beam(x,y,z,l,yaw,tilt,c='2e2420'):
    d=v(cos(yaw)*cos(tilt),sin(tilt),sin(yaw)*cos(tilt))*l;rod(v(x,y,z)-d/2,v(x,y,z)+d/2,.11,c,5,.07)
def brazier(x,y,z,s=1.,name=''):
    rod(v(x,y,z),v(x,y+.42*s,z),.07*s,IRON,5);rod(v(x,y+.42*s,z),v(x,y+.66*s,z),.16*s,IRON,8,.30*s);lump(v(x,y+.72*s,z),(.20*s,.16*s,.20*s),'ffb04a',8);aglow(8);META['fire'].append([name,round(x,2),round(y+.72*s,2),round(z,2),round(s,2)])
def aglow(k):
    for m in range(len(geo.colors)-1,-1,-1):
        if geo.colors[m][0]<200:break
        geo.colors[m]=geo.colors[m][:3]+bytes([GLOW])
def guard(name,x,y,z):META['guards'].append([name,round(x,2),round(y,2),round(z,2)])
def gun(name,x,y,z,yaw=0.,s=1.):META['guns'].append([name,round(x,2),round(y,2),round(z,2),round(yaw,2),s])
# ---------------------------------------------------------------- the land
R0=5.;FRONT=[(x,5.,R0) for x in(-14,-10,-6,-2,2,6,10,14)]
MOLE=[(s*11.6,-2.9,2.75) for s in(-1,1)]+[(s*12.2,.6,2.5) for s in(-1,1)]
WEST=[(-20,4,5.6),(-26.5,1.,6.2),(-32,-5.5,6.2),(-34.5,-13.5,6.),(-35,-21.5,5.6)]
EAST=[(20,4.4,5.8),(27,1.4,6.4),(32.5,-5,6.),(34.5,-12.5,6.2),(35.,-20.5,5.4)]
BACK=[(-9,13,7.5),(0,14,8.),(9,13,7.5)]
def land_c():
    shore.land(FRONT+MOLE+BACK,.75,cliff=True,seed=2.,step=.95,wob=.10)
    shore.land([(-10,9.5,4.6),(-5,9.6,4.9),(0,9.7,5.),(5,9.6,4.9),(10,9.5,4.6),(0,14,6)],1.9,cliff=True,y=.7,seed=5.,step=.9)
    shore.land([(-3.6,12.2,4.0),(3.6,12.2,4.0),(0,11.6,4.2)],1.5,cliff=True,y=2.5,seed=1.,step=.85)
    for x,d,q,h in((-12.5,15.5,3.,7.),(-8.4,18.6,3.6,10.5),(-3.,20.5,3.6,13.),(3.4,20.2,3.8,12.2),(8.6,18.2,3.4,9.6),(13.,15.2,3.,7.6)):mountain(x,d,q*1.12,h)
    for x,d in((-15.8,2.2),(16.,2.),(-8.,.1),(8.1,.2),(-4.4,-.1),(4.6,-.1),(-14.6,-2.4),(14.7,-2.5)):rock(x,d,r(.5,.9),tall=r(.8,1.3))
    # The stair from the gate to the upper court.
    for i in range(8):B(0,2.5+.22*i,-5.0-.36*i,2.9-.06*i,.44,.44,shade(T['trim'],.05))
    for s in(-1,1):
        for i in range(4):rod(v(s*1.62,2.5+.4*i,-4.9-.74*i),v(s*1.62,3.5+.4*i,-4.9-.74*i),.17,T['trim'],6,.13);lump(v(s*1.62,3.62+.4*i,-4.9-.74*i),(.18,.18,.18),T['gold'],7)
    for x,d,q,h in((-17.5,13.,3.2,8.),(-21.,17.,3.6,10.),(17.8,12.6,3.2,8.4),(21.5,16.6,3.6,9.6),(-15.,20.,4.,12.5),(15.4,20.,4.,12.)):mountain(x,d,q*1.12,h)
    # Green among the stone, stakes and stores along the quay.
    for k,(x,d) in enumerate(((-12.9,7.6),(-13.4,10.),(-8.2,11.4),(-6.6,11.9),(6.6,11.8),(8.3,11.3),(13.,7.7),(13.5,10.2),(-14.2,4.2),(-15.9,5.6),(14.2,4.3),(16.,5.4),(-5.,14.6),(5.2,14.7),(-10.4,12.6),(10.6,12.5))):
        y=I.G(x,d)
        [lambda:(palm if k%3 else tree)(x,d,y-.05,r(.95,1.3)),lambda:pine(x,d,y-.05,r(1.,1.5)),lambda:deadtree(x,d,y-.05,r(.9,1.3)) if k%2 else crystal(x,d,y,.55,'ff7a2a',3)][T['leaf']]()
    for s in(-1,1):
        for i in range(7):
            x=s*(4.6+.92*i);a=v(x,.55,-.30);rod(a,a+v(r(-.1,.1),.75,.62),.10,shade(WOOD,.15),5,.01)
        for x in(4.9,8.8):
            for i in range(3):barrel(s*(x+.45*(i%2)),-.72-.1*(i//2),y=.78+.48*(i//2),s=.23)
            with at(s*(x+1.1),.66,.78,.3,.55):crate()
def arm(C,side):
    shore.land(C[:3],.6,seed=3.+side,step=1.05,wob=.16);shore.land(C[2:],.55,seed=6.+side,step=1.05,wob=.16)
    for x,d,q in C[:4]:shore.land([(x+side*.9,d+.9,q*.58)],1.7+.3*(abs(x)>26),cliff=True,y=.5,seed=x,step=.9)
    for k,(x,d,q) in enumerate(C):
        X0=x+side*2.6
        if k<4:mountain(X0+side*.6,d+3.0,2.3-.15*k,5.6-.8*k,None,11)
        for j in range(5):
            a=j*1.35+k;px,pd=x-side*q*.30+cos(a)*q*.52,d-q*.30+sin(a)*q*.42;y=I.G(px,pd)
            if y<.3:continue
            [lambda:(palm if j%2 else tree)(px,pd,y-.05,r(.95,1.35)),lambda:pine(px,pd,y-.05,r(1.1,1.6)),lambda:deadtree(px,pd,y-.05,r(1.,1.4)) if j%2 else crystal(px,pd,y,.5,'ff7a2a',3)][T['leaf']]()
        for j in range(4):a=-1.9+.55*j;rock(x+cos(a)*q*.98-side*.2,d-abs(sin(a))*q*.94,r(.4,.8),tall=r(.8,1.5))
    # A watch post with a fire on each arm.
    x,d,q=C[1];y=I.G(x-side*1.,d-2.2)
    with at(x-side*1.,d-2.2,y):
        for a in(-.7,.7):
            for b in(-.7,.7):rod(v(a*1.1,-.2,b*1.1),v(a*.8,2.1,b*.8),.09,WOOD,5)
        B(0,2.1,0,2.0,.16,2.0,'a5713f')
        for a in(-.9,.9):rod(v(a,2.1,.9),v(a,3.2,.9),.06,WOOD,4);rod(v(a,2.1,-.9),v(a,3.2,-.9),.06,WOOD,4)
        gable(0,3.2,0,1.9,1.9,.9,T['roof'],over=.25,ridge=WOOD,ends='a5713f')
    brazier(x+side*1.2,I.G(x+side*1.2,d-3.)-.05,-(d-3.),1.5,'land')
def town():
    """Roofs between the two walls: barracks, a chapel, stores. They burn, they do not fight."""
    G=2.55
    for x,z,w,l,h,c in((-9.4,-7.6,2.6,1.8,1.2,T['roof']),(-6.3,-8.3,2.,1.7,1.5,'8a6a4a'),(9.3,-7.6,2.7,1.8,1.2,T['roof']),(6.2,-8.2,2.,1.7,1.6,'8a6a4a'),(-11.6,-9.6,1.8,1.6,1.7,T['roof']),(11.7,-9.6,1.8,1.6,1.7,T['roof'])):
        B(x,G+h/2,z,w,h,l,shade(T['trim'],.04));gable(x,G+h,z,w,l,.95,c,over=.2,ridge=WOOD,ends=T['trim'])
        for q in(-.28,.28):slit(x+q*w,G+h*.55,z+l/2+.02,0,.26,.40,True)
        B(x,G+.40,z+l/2+.03,.42,.80,.06,WOOD)
    for x,z in((-3.9,-6.2),(4.1,-6.1),(7.7,-5.6),(-7.8,-5.7)):
        for i in range(3):barrel(x+.42*(i%2),z-.34*(i//2),y=G,s=.24)
# ---------------------------------------------------------------- what falls
P=[]      # name, pivot, builder
def piece(name,p):
    def add(fn):P.append((name,p,fn));return fn
    return add
TX,TZ=11.6,2.9
def towers():
    for s,n in((-1,'tw'),(1,'te')):
        x,z=s*TX,TZ;first=s<0
        def a(x=x,z=z,n=n,s=s):
            drum(x,z,-.2,1.1,2.35,2.15);drum(x,z,1.1,3.2,2.02,1.90);collar(x,z,1.0,2.06,.06)
            for q in(-.55,0,.55):slit(x+1.98*sin(q),2.3,z+1.98*cos(q),-q)
            drape(x-s*.0,3.0,z+1.92,1.1,1.5)
        def b(x=x,z=z,n=n,s=s):
            drum(x,z,3.2,5.7,1.90,1.78);collar(x,z,3.12,1.96,.05)
            for q in(-.7,.0,.7):slit(x+1.84*sin(q),4.6,z+1.84*cos(q),-q,lit=True)
            collar(x,z,5.35,2.06,.40)
        piece(n+'_a',(x,1.,z))(a);piece(n+'_b',(x,4.4,z))(b)
        def stump(x=x,z=z):
            broken_drum(x,z,.35,3.5,2.28,.62,int(25+x),1150)
            rubble(x,z+2.35,2.1,.7,9,.46,.25);beam(x-.5,2.0,z+.2,3.0,.6,.7);beam(x+.7,1.9,z-.2,2.6,2.2,.5);beam(x+.1,1.5,z+.9,2.2,1.4,.25);drape(x-.9,1.9,z+2.05,.8,1.0,mark=False)
        piece(n+'_r',(x,0,z))(stump)
    # West: an open top with a great mortar on it.
    x,z=-TX,TZ
    @piece('tw_c',(x,6.2,z))
    def c(x=x,z=z):
        drum(x,z,5.9,6.35,2.12,2.12,cap=True);teeth(x,z,6.35,2.0,9,.66,.62,.36)
        for a in(.5,2.64):brazier(x+1.45*cos(a),6.35,z+1.45*sin(a),.9,'tw')
        for a in(.05,1.1,2.1,3.1):guard('tw',x+1.35*cos(a),6.37,z+1.35*sin(a))
        flagpole(x+1.0,z-1.3,6.35,2.6,T['cloth'],T['gold'])
    gun('tw',x,6.45,z,0.,1.)
    # East: a roofed gun tower with one long culverin.
    x=TX
    @piece('te_c',(x,6.6,z))
    def d(x=x,z=z):
        drum(x,z,5.9,6.2,2.08,2.08)
        for i in range(8):a=(i+.5)*tau/8;rod(v(x+1.8*cos(a),6.2,z+1.8*sin(a)),v(x+1.8*cos(a),7.7,z+1.8*sin(a)),.16,T['trim'],6)
        teeth(x,z,6.2,1.95,8,.5,.45,.30);collar(x,z,7.55,2.0,.14)
        for a in(.6,2.5):guard('te',x+1.2*cos(a),6.22,z+1.2*sin(a))
    gun('te',x,6.3,z,0.,1.)
    @piece('te_d',(x,8.2,z))
    def e(x=x,z=z):cone(x,z,7.85,2.45,2.9,11);flagpole(x,z,10.6,1.8,T['cloth'],T['gold'])
def walls():
    for s,n in((-1,'lw'),(1,'rw')):
        for k in range(4):
            x0=s*(3.3+1.95*k);x1=s*(3.3+1.95*(k+1));a,b=min(x0,x1),max(x0,x1);m=(a+b)/2
            def w(a=a,b=b,m=m,k=k,n=n):
                rampart(a,b,.1,3.5,-1.9,1.7)
                B(m,1.95,-.90,.98,.86,.10,T['trim']);B(m,1.95,-.86,.72,.62,.10,'241b20')
                if k in(0,2):drape(a if n=='lw' else b,3.1,-.95,.72,1.5)
                if k%2:brazier(m,3.5,-1.75,.9,n)
            piece('%s_%d'%(n,k),(m,1.2,-1.9))(w);gun(n,m,1.95,-.95,0.,1.);guard(n,m+.5,3.52,-1.75);guard(n,m-.45,3.52,-2.15)
        c=s*7.2
        def ruin(c=c,s=s):
            broken_wall(c-3.92,c+3.92,.1,[2.5,1.9,1.1,1.5,2.4,1.7,.9,1.3,2.2] if s>0 else [1.6,2.5,2.1,1.,.8,1.7,2.6,1.5,2.],-2.0,1.5,int(20+s),1500)
            rubble(c,-.1,3.9,.6,16,.42,.55);rubble(c,-2.9,3.6,.6,12,.5,.6)
            for k in range(4):beam(c+r(-3.5,3.5),1.5,r(-2,0),r(1.6,2.8),r(0,3),r(.2,.8))
        piece(n+'_r',(c,0,-1.9))(ruin)
def gate():
    for s,n in((-1,'gt_a'),(1,'gt_b')):
        x=s*2.35;z=-1.1
        def d(x=x,z=z,s=s):
            drum(x,z,-.1,1.2,1.45,1.32,11);drum(x,z,1.2,5.2,1.28,1.18,11);collar(x,z,4.95,1.34,.34,11);teeth(x,z,5.45,1.24,7,.46,.5,.3)
            slit(x,2.2,z+1.28);slit(x,3.7,z+1.24,lit=True);cone(x,z,5.7,1.02,1.7,9);brazier(x-s*.1,1.2,z+1.55,1.1,'gt')
            guard('gt',x+.55,5.47,z+.55)
        piece(n,(x,2.4,z))(d)
    @piece('gt_c',(0,4.3,-1.3))
    def arch_():
        rampart(-1.3,1.3,3.1,5.0,-1.5,1.6)
        for i in range(9):
            a=pi*i/8;q=1.28;B(q*cos(a),2.35+.86*sin(a),-.62,.36,.36,.36,T['trim'])
        drape(0,4.75,-.62,1.5,1.35);guard('gt',0,5.02,-1.5)
        for i in range(5):rod(v(-.9+.45*i,3.2,-.75),v(-.9+.45*i,2.7,-.75),.05,IRON,4,.02)
    for s in(-1,1):
        @piece('gt_d' if s<0 else 'gt_e',(s*.6,1.4,-.9))
        def leaf_(s=s):
            for i in range(3):B(s*(.22+.40*i),1.45+.10*(i<2),-.95,.38,2.75-.32*i,.20,shade('8a5326',.10))
            for y in(.7,1.6,2.4):B(s*.60,y,-.82,1.16,.16,.08,IRON);[lump(v(s*(.22+.4*i),y,-.76),(.06,.06,.05),T['gold'],7) for i in range(3)]
    @piece('gt_r',(0,0,-1.))
    def ruin():
        for s in(-1,1):broken_drum(s*2.35,-1.1,-.05,3.7,1.46,.5,int(31+s),800,.5)
        for i in range(7):a=pi*i/6;lump(v(1.25*cos(a),1.7+1.0*sin(a)*r(.7,1.1),-1.9),(.42,.36,.36),stone(.12),9)
        rubble(0,.1,2.4,.8,22,.5,.5);rubble(0,-1.6,1.,.8,8,.45,.7)
        beam(-.5,1.2,.1,2.6,.3,.5,'4a2c1c');beam(.7,1.1,-.2,2.3,2.4,.4,'4a2c1c');beam(0,1.5,-.8,2.6,1.2,.9)
def inner():
    for s,n in((-1,'in_a'),(1,'in_b')):
        def w(s=s):
            for k in range(3):a=s*(1.7+2.5*k);b=s*(1.7+2.5*(k+1));rampart(min(a,b),max(a,b),2.3,4.9,-5.0,1.1,back=False)
            x=s*9.7;drum(x,-5.1,1.,6.2,1.15,1.0,10);collar(x,-5.1,5.9,1.14,.3,10);teeth(x,-5.1,6.35,1.05,7,.42,.45,.28);flagpole(x,-5.1,6.3,2.,T['cloth'],T['gold']);slit(x,4.7,-3.98,lit=True)
            drape(s*4.4,4.5,-4.38,1.,1.5);drape(s*7.2,4.5,-4.38,1.,1.5);brazier(s*2.,4.9,-5.,1.,'in')
            for q in(3.1,5.7,8.2):guard('in',s*q,4.92,-4.95)
        piece(n,(s*5.5,3.,-5.))(w)
    @piece('in_r',(0,0,-5.))
    def ruin():
        for s in(-1,1):
            broken_wall(min(s*1.7,s*9.2),max(s*1.7,s*9.2),2.2,[3.5,2.9,3.2,4.1,3.0,2.8,3.9,3.3],-5.,1.1,int(40+s),1100)
            drum(s*9.7,-5.1,1.,4.4,1.15,1.05,10,jag=1.4)
        rubble(0,-4.,8.6,.6,30,.5,2.5)
def dress_keep(z,G,F):
    """Ice: the keep is swallowed by a glacier and crowned with shards. Fire: it is a furnace, with flues, a grate and horns."""
    def more(name,fn):
        i=[q[0] for q in P].index(name);n,p,old=P[i];P[i]=(n,p,lambda:(old(),fn()))
    if T['form']==1:
        def shard(a,q,y,h,w,out=.25,c=('9fd4f2','c9ecfb','eaf9ff')):
            o=v(q*cos(a),y,z+q*sin(a));e=o+v(out*cos(a),h,out*sin(a));m=o+(e-o)*.62;rod(o-Y*.3,m,w,shade(c[0],.06),6,w*.86,caps=False);rod(m,e,w*.86,shade(c[2],.04),6,.01,caps=False)
        def a0():
            for i in range(13):a=.15+i*(pi-.3)/12;abs(a-pi/2)>.42 and shard(a,4.1,G-.2,r(1.8,3.6)*(1.15 if i%2 else .8),r(.42,.62),.1)
        def b0():
            for i in range(9):a=.1+i*(pi-.2)/8;abs(a-pi/2)>.5 and shard(a,3.4,G+2.5,r(1.6,2.8),r(.32,.5),.18)
            for i in range(14):a=i*pi/13;o=v(3.38*cos(a),G+4.95,z+3.38*sin(a));rod(o,o-Y*r(.3,.9),.11,'d9f3ff',4,.005,caps=False)
        def c0():
            for i in range(16):a=i*tau/16;shard(a,2.95,G+7.0,(2.9 if i%2 else 1.7)*r(.9,1.12),.36 if i%2 else .28,.95)
        def d0():
            for i in range(7):a=i*tau/7+.2;shard(a,.95,G+9.2,r(2.2,3.6),.42,.75)
            o=v(0,G+13.2,z);[rod(o+Y*.0,o+Y*q_*.9,.42,'aef0ff',6,.01,wind=GLOW) for q_ in(-1,1)]
        for n_,f_ in(('kp_a',a0),('kp_b',b0),('kp_c',c0),('kp_d',d0)):more(n_,f_)
    else:
        def grate(y,w,h,zz):
            k=len(geo.colors);face('ff7a22',v(-w,y,zz),v(w,y,zz),v(w,y+h,zz),v(-w,y+h,zz),wind=LAVA)
            for i in range(7):q=-w+2*w*i/6;rod(v(q,y-.05,zz+.10),v(q,y+h+.05,zz+.10),.07,'2b242c',4)
            B(0,y+h+.12,zz+.06,2*w+.5,.28,.34,T['trim']);B(0,y-.10,zz+.06,2*w+.5,.22,.34,T['trim'])
        def flue(a,q,y0,y1,w=.42):
            o=lambda y,e=0.:v((q+e)*cos(a),y,z+(q+e)*sin(a));rod(o(y0,.1),o(y1),w*1.15,shade('4a3d48',.06),8,w*.84);[rod(o(y),o(y+.16),w*1.18,'2f2831',8) for y in np.linspace(y0+.5,y1-.5,4)];rod(o(y1-.05),o(y1+.18),w*1.15,'2f2831',8,w*1.3);rod(o(y1+.16),o(y1+.20),w*.95,'ff8a2a',8,wind=GLOW)
        def fin(a,q,y0,y1,w):
            e,t=v(cos(a),0,sin(a)),v(-sin(a),0,cos(a))*w;o=v(0,0,z);p=[o+e*(q+1.5)+Y*y0,o+e*(q+.9)+Y*(y0+(y1-y0)*.45),o+e*q*.92+Y*y1,o+e*q*.85+Y*y0]
            for s_ in(-1,1):face(shade(T['stone'],.06),*[u+t*s_ for u in p])
            for u,w_ in zip(p,p[1:3]):face(shade(T['trim'],.05)*.8,u-t,u+t,w_+t,w_-t)
        def a0():
            for a in(.28,.95,pi-.95,pi-.28):fin(a,3.55,G-.3,G+3.9,.24)
        def b0():grate(G+2.75,1.55,.72,F(3.34));[flue(a,3.25,G+2.4,G+8.4) for a in(.12,pi-.12)]
        def c0():
            for i in range(9):a=.0+i*pi/8;o=v(2.95*cos(a),G+7.2,z+2.95*sin(a));u=v(cos(a),0,sin(a));rod(o,o+u*.9+Y*.9,.30,'4a3d48',6,.24,caps=False);rod(o+u*.9+Y*.9,o+u*.7+Y*2.6,.24,'6a5560',6,.02,caps=False)
        def d0():
            grate(G+7.75,.8,.8,z+1.52);rod(v(0,G+12.0,z),v(0,G+12.9,z),.62,'3a3038',8,1.25,caps=False);rod(v(0,G+12.7,z),v(0,G+12.75,z),1.15,'ff8a2a',10,wind=GLOW)
            for i in range(6):a=i*tau/6;o=v(1.2*cos(a),G+12.8,z+1.2*sin(a));rod(o,o+v(.35*cos(a),.9,.35*sin(a)),.14,'4a3d48',5,.01,caps=False)
            META['fire'].append(['kp',0.,round(G+12.8,2),round(z,2),3.])
        for n_,f_ in(('kp_a',a0),('kp_b',b0),('kp_c',c0),('kp_d',d0)):more(n_,f_)
def keep():
    z=-11.2;G=4.1;q=3.0
    sides=(8,8,8)[T['form']]
    def storey(y0,y1,a,b,lit,jag=0.):
        # Flat side to the reader: eight sides in the sun, six in the ice, a square furnace in the fire.
        n=sides;m=max(1,round((y1-y0)/.72));A=np.arange(n)*tau/n+tau/n/2
        for k in range(m):
            t0,t1=k/m,(k+1)/m;r0,r1=a+(b-a)*t0,a+(b-a)*t1
            for i in range(n):
                p0,p1=[v(cos(u),0,sin(u)) for u in(A[i],A[i]+tau/n)];c=3
                for j in range(c):
                    u0,u1=(j/c,(j+1)/c);e0,e1=p0*(1-u0)+p1*u0,p0*(1-u1)+p1*u1;o=1+r(-.008,.012);f=lambda e,R,h:v(0,h,z)+e*R*o
                    face(stone(),f(e0,r0,y0+(y1-y0)*t0),f(e1,r0,y0+(y1-y0)*t0),f(e1,r1,y0+(y1-y0)*t1),f(e0,r1,y0+(y1-y0)*t1))
        face(shade(T['trim'])*.85,*[v(b*cos(u),y1,z+b*sin(u)) for u in A][::-1])
    def belt(y,a):
        A=np.arange(8)*tau/8+tau/16;f=lambda u,R,h:v(R*cos(u),h,z+R*sin(u))
        for i in range(8):
            u,w=A[i],A[i]+tau/8;face(T['trim'],f(u,a*1.05,y),f(w,a*1.05,y),f(w,a*1.05,y+.2),f(u,a*1.05,y+.2));face(T['trim'],f(u,a*1.05,y+.2),f(w,a*1.05,y+.2),f(w,a*.9,y+.2),f(u,a*.9,y+.2))
    F=lambda a:z+a*cos(tau/16)
    @piece('kp_a',(0,5.2,z))
    def k0():
        storey(G-.4,G+2.5,3.9,3.6,0);belt(G+2.4,3.62);B(0,G+.75,F(3.85)+.03,1.5,1.9,.16,T['trim']);B(0,G+.65,F(3.85)+.10,1.1,1.6,.12,WOOD)
        for s in(-1,1):slit(s*2.45,G+1.3,z+3.05,-s*.785,.24,.8,True);brazier(s*1.25,G-.05,F(3.85)+.5,1.2,'kp');guard('kp',s*.9,G,F(3.85)+.6)
    @piece('kp_b',(0,7.6,z))
    def k1():
        storey(G+2.5,G+5.1,3.35,3.15,1);belt(G+5.0,3.2)
        for x in(-.75,.75):slit(x,G+3.9,F(3.25)+.03,0,.30,.95,True)
        for s in(-1,1):slit(s*2.2,G+3.9,z+2.25,-s*.785,.26,.9,True)
        drape(-1.5,G+4.9,F(3.2)+.03,.8,2.);drape(1.5,G+4.9,F(3.2)+.03,.8,2.)
    @piece('kp_c',(0,10.2,z))
    def k2():
        storey(G+5.1,G+7.3,2.85,2.75,1);belt(G+7.1,3.05)
        drape(0,G+7.1,F(2.85)+.02,1.7,2.5)
        for s in(-1,1):slit(s*1.95,G+6.2,z+1.95,-s*.785,.26,.8,True)
        for i in range(12):
            a=(i+.5)*tau/12
            with geo.at((2.85*cos(a),G+7.3,z+2.85*sin(a)),a+pi/2):B(0,.3,0,.66,.62,.34,T['stone']);B(0,.65,0,.76,.1,.44,T['trim'])
        for a in(.9,1.57,2.3):guard('kp',2.35*cos(a),G+7.3,z+2.35*sin(a))
        for a in(.45,2.7):brazier(2.4*cos(a),G+7.3,z+2.4*sin(a),1.1,'kp')
    @piece('kp_d',(0,13.,z))
    def k3():
        drum(0,z,G+7.3,G+9.2,1.55,1.45,10);collar(0,z,G+9.,1.6,.25,10);cone(0,z,G+9.35,1.95,3.1,10);flagpole(0,z,G+12.4,2.4,T['cloth'],T['gold'])
        for q_ in(-.6,.6):slit(1.5*sin(q_),G+8.3,z+1.5*cos(q_),-q_,.26,.7,True)
    for s,n in((-1,'kt_a'),(1,'kt_b')):
        @piece(n,(s*3.7,7.4,z+1.3))
        def turret(s=s):
            x,zz=s*3.75,z+1.3;drum(x,zz,G-.6,G+5.2,1.15,1.02,10);collar(x,zz,G+4.9,1.2,.3,10);cone(x,zz,G+5.35,1.45,2.3,9);flagpole(x,zz,G+7.6,1.4,T['cloth'],T['gold'])
            slit(x+s*.0,G+3.,zz+1.08,lit=True);slit(x,G+1.2,zz+1.12)
    if T['form']:dress_keep(z,G,F)
    @piece('kp_h',(0,5.,F(3.9)))
    def hole():
        # Blown open: the magazine shows, stacked kegs in their own red light.
        A=[v(1.75*cos(a)*r(.85,1.12),G+1.05+1.45*sin(a)*r(.85,1.1),F(3.86)+.22) for a in np.arange(13)*tau/13];face('ff5a1e',*A,wind=LAVA)
        for a in range(13):q_=A[a];lump(q_+v(0,0,.05),(.34,.30,.26),stone(.12),9)
        for i,(x,y) in enumerate(((-.9,0),(-.3,0),(.3,0),(.9,0),(-.6,.5),(0,.5),(.6,.5),(-.3,1.),(.3,1.))):barrel(x,F(3.86)+.55,y=G+y*1.02-.1,s=.27,c='c0392b')
        rubble(0,F(3.9)+1.5,2.4,.6,14,.45,G-.3)
    @piece('kp_r',(0,0,z))
    def ruin():
        storey(G-.4,G+.5,3.95,3.85,0);broken_drum(0,z,G+.3,G+3.5,3.75,.8,51,1900,.55)
        drum(-2.6,z+1.2,G,G+3.6,1.1,1.,9,jag=1.6,cap=False);rubble(0,z+1.5,3.2,2.2,34,.75,G+.8);rubble(0,z+4.6,4.4,1.,22,.6,G-.2)
        for k in range(7):beam(r(-3,3),G+1.8,z+r(-1,3),r(2.2,3.6),r(0,3),r(.3,1.1))
# ---------------------------------------------------------------- small meshes, shared
def small():
    W.FINE=0.
    def out(name):
        take();tri=np.concatenate([c[0] for c in chunks]).astype('f');col=np.concatenate([c[1] for c in chunks]);chunks.clear();real=W.slice_long;W.slice_long=lambda t,c,most=.8:(t.astype('f'),c);flat=col.copy();tri,col=light(tri,col,0,trim=False);W.slice_long=real
        # These tumble and turn: no side of them may be black.
        if name not in('fort_guard','fort_gun','fort_long','fort_mortar'):g=col.astype(float);m=g[:,0,3]<FLOW;g[m,:,:3]=np.maximum(g[m,:,:3]*.6+flat[m,:,:3]*.42,0);col=np.clip(g,0,255).astype('u1')
        write(name,tri,col)
    W.sea=0;W.rng=np.random.default_rng(3);geo.R.seed(3);chunks.clear();G='7c8496'
    # A guard, facing the reader.
    for s in(-1,1):B(s*.085,.15,0,.12,.30,.14,'3a3038')
    B(0,.46,0,.34,.36,.22,'c8452f');B(0,.50,.115,.10,.30,.02,'ffd98a');lump(v(0,.76,0),(.135,.14,.135),'e8b088',9);rod(v(0,.80,0),v(0,.90,0),.21,'5a6478',8,.10);rod(v(0,.90,0),v(0,.97,0),.10,'5a6478',6,.02)
    for s in(-1,1):rod(v(s*.20,.60,0),v(s*.24,.38,.10),.055,'c8452f',5)
    rod(v(.25,.05,.10),v(.25,1.15,.10),.025,WOOD,4);rod(v(.25,1.15,.10),v(.25,1.34,.10),.05,'dfe6ee',4,.0);out('fort_guard')
    # Gun in an embrasure, muzzle along z.
    rod(v(0,0,-.5),v(0,.02,.62),.21,G,9,.15);rod(v(0,.02,.56),v(0,.02,.72),.20,'565d70',9,.20);rod(v(0,.02,.722),v(0,.02,.73),.11,'15100f',8);rod(v(0,0,-.2),v(0,0,-.08),.24,'565d70',9);out('fort_gun')
    # Long culverin on a carriage.
    B(0,.22,-.2,.72,.26,1.5,WOOD)
    for s in(-1,1):
        for z in(-.7,.35):rod(v(s*.38,.18,z),v(s*.50,.18,z),.24,'4a2f1c',8)
    rod(v(0,.55,-1.),v(0,.72,1.9),.30,G,10,.19);rod(v(0,.715,1.8),v(0,.73,2.06),.27,'565d70',10);rod(v(0,.73,2.062),v(0,.73,2.07),.15,'15100f',8);rod(v(0,.57,-.5),v(0,.58,-.34),.35,'ffbd4f',10);rod(v(0,.64,.5),v(0,.65,.64),.30,'ffbd4f',10);lump(v(0,.55,-1.1),(.16,.16,.16),G,8);out('fort_long')
    # Mortar: a fat bell tilted at the sky.
    rod(v(0,0,0),v(0,.22,0),1.15,'5a4030',12)
    for s in(-1,1):B(s*.62,.55,0,.22,.9,1.2,WOOD);rod(v(s*.52,.85,0),v(s*.80,.85,0),.20,'ffbd4f',8)
    rod(v(0,.55,-.55),v(0,1.75,.62),.52,G,12,.62);rod(v(0,1.62,.50),v(0,1.90,.77),.72,'565d70',12,.72);rod(v(0,1.902,.772),v(0,1.91,.78),.48,'15100f',12);rod(v(0,.95,-.16),v(0,1.08,-.03),.64,'ffbd4f',12);out('fort_mortar')
    # Burning barrel, rolls about x.
    for a,b,q,p in((-.55,-.2,.34,.44),(-.2,.2,.44,.44),(.2,.55,.44,.34)):rod(v(a,0,0),v(b,0,0),q,shade('b0562a'),9,p)
    for a in(-.34,.26):rod(v(a,0,0),v(a+.1,0,0),.455,IRON,9)
    for s in(-1,1):lump(v(s*.58,0,0),(.10,.20,.20),'ffb04a',8);aglow(8)
    out('fort_keg')
    # One length of the harbour boom: a log, its irons, two links.
    rod(v(-.95,0,0),v(.95,0,0),.30,'8a5a34',8)
    for a in(-.6,.5):rod(v(a,0,0),v(a+.12,0,0),.325,IRON,8)
    for a in range(5):t=a*tau/5;rod(v(.0,0,0),v(.0,.62*cos(t),.62*sin(t)),.07,'9aa2b4',4,.0)
    for s in(-1,1):rod(v(s*.92,0,0),v(s*1.25,0,0),.10,'565d70',6)
    out('fort_boom')
    # Loose blocks for the falls.
    SH=[lambda P:np.minimum(block(P,(-.16,0,0),(.62,.40,.44),.02),block(P,(.30,.10,.12),(.34,.36,.40),.02)+.04*rough(P,.2,1)),lambda P:np.maximum(block(P,(0,0,0),(.95,.30,.62),.02),hewn(P,(.1,0,0),(.62,.5,.5),9,4)),lambda P:hewn(P,(0,0,0),(.46,.36,.40),12,7),
        lambda P:cut(np.minimum(block(P,(0,-.12,0),(.74,.40,.48),.02),block(P,(0,.16,0),(.86,.14,.58),.02)),hewn(P,(.42,.22,.2),.34,9,2)),lambda P:np.minimum(hewn(P,(-.22,-.05,.05),(.30,.24,.26),10,3),hewn(P,(.26,.08,-.10),(.24,.20,.22),9,9))]
    for i,f in enumerate(SH):lay(carve(f,(-.8,-.6,-.7),(.8,.6,.7),.045,(64,52,40,76,56)[i]),'cdb48a',jit=.10,rng=W.rng);out('fort_stone%d'%i)
# ---------------------------------------------------------------- baking
def grab():take();t=np.concatenate([c[0] for c in chunks]).astype('f');c=np.concatenate([c[1] for c in chunks]);chunks.clear();return t,c
def make(n):
    global T
    W.FINE=.50
    T=THEME[n];W.sea=T['sea'];P.clear();META.clear();META.update(fire=[],guards=[],guns=[],parts={})
    towers();walls();gate();inner();keep();shore.LAND.clear();shores.clear();chunks.clear();got={};pivot={}
    def one(name,fn,k,p=(0,0,0)):W.rng=np.random.default_rng(100+k);geo.R.seed(100+k);fn();got[name]=grab();pivot[name]=p
    one('land',land_c,0);one('west',lambda:arm(WEST,-1),1);one('east',lambda:arm(EAST,1),2);one('town',town,3)
    mark=dict((k,len(META[k])) for k in('fire','guards'))
    for k,(name,p,fn) in enumerate(P):one(name,fn,10+k,p)
    W.slice_long=lambda t,c,most=.8:(t.astype('f'),c);LIFT=I.LIFT[W.sea];stood=[q for q in got if not q.endswith('_r') and q!='kp_h']
    total=0
    for name,(t,c) in got.items():
        most=2.3 if name in('land','west','east') else 2.6
        t,c=I.refine(t,c,most);ruin=name not in stood
        if name in('west','east'):rest=[got['land']]
        elif name=='land':rest=[got[q] for q in stood if q not in('west','east','land')]
        else:
            fam=name[:2];rest=[got[q] for q in stood if q!=name and q not in('west','east') and not(ruin and q[:2] in(fam,{'kp':'kt'}.get(fam,fam)))]
            # Only the land near by, or every piece would weigh the whole coast.
        a=np.concatenate([t]+[q[0] for q in rest]);b=np.concatenate([c]+[q[1] for q in rest])
        code=np.arange(len(a));o,l=light(a.astype('f'),b,W.sea,trim=False,own=len(t))
        if name in('land','west','east','town'):
            nn=np.cross(o[:,2]-o[:,0],o[:,1]-o[:,0]);nn/=np.maximum(np.linalg.norm(nn,axis=1,keepdims=True),1e-9)
            # Nobody ever stands behind the fort.
            see=sight(o,a.astype('f'));o,l=o[see],l[see]
        l=l.astype(float);k=l[:,0,3]<FLOW;l[k,:,:3]*=LIFT*1.04
        if name.endswith('_r'):
            # Soot: every fallen wall has been through the fire, in patches, worst near the ground.
            q=o[:,:,0]*1.1+o[:,:,2]*.9;f=np.clip(.52+.26*np.sin(q*1.7+1.)*np.sin(o[:,:,1]*2.1+o[:,:,0]*.8)+.09*o[:,:,1],.26,.86);g=l[:,:,:3].mean(-1,keepdims=True);m=(l[:,:,3:]<FLOW)
            l[:,:,:3]=np.where(m,(l[:,:,:3]*.72+g*.28*np.array([1.02,.97,.95]))*f[:,:,None],l[:,:,:3])
        o=o-np.array(pivot[name],'f');write('fort%d_%s'%(n,name),o,np.clip(l,0,255).astype('u1'));total+=len(o)
        META['parts'][name]=[round(float(q),2) for q in pivot[name]]
    print('FORT',n,total,'standing',sum(len(got[q][0]) for q in stood))
    C=[(0,0,.4)]+FRONT+MOLE+WEST+EAST
    lamps=[[x,z,round(y,2),2.4] for _,x,y,z,s in META['fire'] if _=='land']
    path=ART/'shores.json';book=json.loads(path.read_text());book['%d_fort'%W.sea]={'r':.4,'lobes':[[a,-b,q] for a,b,q in C[1:]],'lamps':lamps,'smoke':[],'folk':[],'perch':[[0,16.5,-11.2],[11.6,10.9,2.9]]};path.write_text(json.dumps(dict(sorted(book.items())),separators=(',',':')))
    return dict(META)
def sight(tri,every):
    """Faces any battle camera can meet, whatever has fallen in front of them: only their own mesh hides them."""
    sc=EmbreeScene();TriangleMesh(sc,tri.copy());mid=tri.mean(1,keepdims=True);seen=np.zeros(len(tri),bool)
    for pitch,yaw in((24,0),(48,0),(48,.35),(48,-.35),(70,0)):
        p=np.radians(pitch);dr=np.array([sin(yaw)*cos(p),sin(p),cos(yaw)*cos(p)],'f');n=np.cross(tri[:,2]-tri[:,0],tri[:,1]-tri[:,0]);n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9)
        for q in range(3):
            o=tri[:,q]*.85+mid[:,0]*.15+dr*.01;seen|=sc.run(o.astype('f'),np.tile(dr,(len(o),1)))<0
    return seen&(tri[:,:,1].max(1)>-.05)
if __name__=='__main__':
    real=W.slice_long;path=ART/'fort.json';book=json.loads(path.read_text()) if path.exists() else {}
    if not sys.argv[1:] or 'small' in sys.argv:small()
    for q in [int(q) for q in sys.argv[1:] if q.isdigit()] or ([] if sys.argv[1:] else range(3)):book[str(q)]=make(q)
    path.write_text(json.dumps(book,separators=(',',':')))
