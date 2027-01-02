"""Sea creatures with a sculpted body: the siren in her scallop shell and the crocodile. Called by tools/foes_sea.py, which also keeps
the axes (x forward, y up, z to the right) and the codes of rigged.gdshader. Parts of the siren: 1 the arm that plucks,
2 all that sways from the hip (hair is FIN), 3 the fluke."""
from math import sin,cos,pi,tau
import numpy as np
import geometry as geo
from geometry import v,box,rod,face,X,Y,Z,rgb
import carve as C
from carve import limb,ball,join,cut,lay,mix,vface,turned
HIDE,FIN,HORN,EYE,GLOW,MOUTH,METAL=range(7)
rng=np.random.default_rng(71);Q=1.   # 1 whole, below 1 the plainer copy for the two lowest settings
code=lambda stuff,part=0:(stuff*4+part)*6
carve=lambda f,lo,hi,step,faces:C.carve(f,lo,hi,step,max(14,int(faces*Q)))
def put(T,hue,stuff,part=0,jit=.045):lay(T,hue,code(stuff,part),jit,np.random.default_rng(len(T)))
def quad(P,c,stuff,part=0):vface(P,[np.asarray(rgb(q),float) for q in (c if isinstance(c,(list,tuple)) else [c]*len(P))],code(stuff,part))
def both(P,c,stuff,part=0):
    quad(P,c,stuff,part);quad(P[::-1],c[::-1] if isinstance(c,(list,tuple)) else c,stuff,part)
def stick(a,b,r,c,stuff,part=0,n=6,end=None,caps=False):rod(a,b,r,rgb(c)*rng.uniform(.96,1.04),n,end,caps,code(stuff,part))
def chain(P,pts,rs,k=.05):
    d=None
    for a,b,r0,r1 in zip(pts,pts[1:],rs,rs[1:]):q=limb(P,a,b,r0,r1);d=q if d is None else join(d,q,k)
    return d
def tones(*c):return [np.asarray(rgb(q),float) for q in c]
blend=lambda a,b,t:np.asarray(a,float)*(1-t)+np.asarray(b,float)*t

# ---- the shell -------------------------------------------------------------------------------------
RIBS=17
def valve():
    """The lower half: a fluted bowl that floats, pearl inside, growth rings outside."""
    PEARL,ROSE,LILAC,CORAL,PLUM,LIP=tones('d8c0bd','d494a6','9a6cb4','d9695e','70407a','e8d6c8')
    n=RIBS*2 if Q==1 else RIBS;back=lambda a:max(0.,-cos(a))**6
    def R(a):return (2.12+.20*cos(a)-.34*back(a))
    def point(a,r,out=0.):
        rib=cos(RIBS*a);w=R(a)*(r+.030*rib*r**2);y=.34+.54*r**2.3+.065*rib*r**1.6 if not out else .88+.065*rib*r-.10-(1-r)*2.9
        y+=.20*max(0,cos(a))**3*r**4-.05;return v(w*cos(a)*(1+out*.03),y,w*sin(a)*.94*(1+out*.03))
    S=[0,.34,.62,.84,1.] if Q==1 else [0,.45,1.]
    for k in range(n):
        a,b=tau*k/n,tau*(k+1)/n;ridge=k%2
        for r0,r1 in zip(S[1:],S[2:]):
            f=lambda r,a:blend(blend(PEARL,ROSE,min(1,r*1.0)),LILAC,max(0,1-r*1.5)*.7)*(1.+.045*cos(RIBS*a))*(.74+.26*r)
            quad([point(a,r1),point(b,r1),point(b,r0),point(a,r0)],[f(r1,a),f(r1,b),f(r0,b),f(r0,a)],HIDE)
        quad([point(a,S[1]),point(b,S[1]),v(0,.30,0)],[blend(LILAC,PEARL,.3)*.78]*3,HIDE)
        for r0,r1,c in((.62,.80,PLUM),(.80,.92,CORAL),(.92,1.,blend(CORAL,PEARL,.55))):
            g=lambda a,q:c*(q+.07*cos(RIBS*a));quad([point(a,r0,1),point(b,r0,1),point(b,r1,1),point(a,r1,1)],[g(a,.70),g(b,.70),g(b,.98),g(a,.98)],HIDE)
        quad([point(a,1,1),point(b,1,1),point(b,1),point(a,1)],[LIP*.93,LIP*.93,LIP,LIP],HORN)
def fan():
    """The upper half, open behind her: ribs run up from the hinge, the edge curls."""
    PEARL,ROSE,LILAC,CORAL,PLUM,LIP=tones('dcc4be','d8909e','9562b4','d9675e','6c3a76','e8d6c8')
    n=26 if Q==1 else 14;H=v(-1.62,.62,0)
    def point(t,r,out=0.):
        a=(t-.5)*2*1.24;rib=cos(pi*t*n);L=2.50*(1-.10*abs(t-.5)**2*4)*(r+.022*rib*r*r);u=v(0,cos(a),sin(a));back=-.62*r-.10*r*(1-r)*4+.30*max(0,r-.72)**1.3*3.2+.05*rib*r
        return H+u*L*v(1,.93,1)+X*(back-out*.10)
    S=[.10,.38,.64,.84,1.] if Q==1 else [.10,.55,1.]
    for k in range(n):
        a,b=k/n,(k+1)/n
        for r0,r1 in zip(S,S[1:]):
            f=lambda r,t:blend(blend(LILAC,ROSE,min(1,r*2.1)),PEARL,max(0,r*1.5-.5))*(.82+.18*r+.05*cos(pi*t*n))
            quad([point(a,r0),point(b,r0),point(b,r1),point(a,r1)],[f(r0,a),f(r0,b),f(r1,b),f(r1,a)],HIDE)
            g=lambda r,t:(blend(PLUM,CORAL,min(1,r*1.25)) if (S.index(r0)%2) else blend(PLUM,CORAL,min(1,r*.95))*1.10)*(.86+.09*cos(pi*t*n))
            quad([point(a,r1,1),point(b,r1,1),point(b,r0,1),point(a,r0,1)],[g(r1,a),g(r1,b),g(r0,b),g(r0,a)],HIDE)
        quad([point(a,1),point(b,1),point(b,1,1),point(a,1,1)],[LIP,LIP,LIP*.9,LIP*.9],HORN)
    put(carve(lambda P:join(limb(P,(-1.60,.52,-.62),(-1.60,.52,.62),.26),ball(P,(-1.30,.42,0),(.50,.26,.80)),.12),(-2.1,0,-1.1),(-.6,1.,1.1),.08,110),lambda m,n:mix('7d4680','c98ab4',n[:,1]*.5+.4),HIDE)   # the soft hinge she sits against
    for s in(-1,1):   # the two ears at the hinge
        q=[v(-1.66,.50,s*.12),v(-1.62,.56,s*1.02),v(-1.74,.98,s*.84),v(-1.72,.80,s*.20)];both(q if s>0 else q[::-1],[CORAL*.8,CORAL,LIP,CORAL*.95] if s>0 else [CORAL*.95,LIP,CORAL,CORAL*.8],HIDE)
def reef():
    """What grew on it: weed that hangs over the lip, a branch of coral, shells, and the pearls she keeps."""
    g=np.random.default_rng(5)
    for a in(.95,2.15,2.5,3.9,4.25,5.35):
        w=1.00;o=v((2.12+.2*cos(a))*cos(a)*w,.86+.15*max(0,cos(a))**3,(2.12+.2*cos(a))*sin(a)*.94*w)
        for j in range(4):
            t=a+(j-1.5)*.085;d=v(cos(t),0,sin(t));e=v(-sin(t),0,cos(t))*.065;p=o+e*(j-1.5)*1.2+Y*.06;c=rgb(('3f8a5a','57a468','2f6f4c','79bb6a')[j%4])
            for m in range(3):q=p+d*(.13-.04*m)-Y*(.22+.10*((j+m)%2));both([p-e,p+e,q+e*(.8-.25*m),q-e*(.8-.25*m)],[c,c,c*.8,c*.8],FIN);p=q
    def branch(o,d,l,r,k,c):
        b=o+d*l;stick(o,b,r,rgb(c)*(1+.10*(3-k)),HIDE,0,5,r*.72,True)
        if k:
            for s in(-1,1):q=d+v(g.uniform(-.35,.35),.15,s*.62+g.uniform(-.2,.2));branch(b,q/np.linalg.norm(q),l*.74,r*.70,k-1,c)
    branch(v(-1.15,.55,1.42),v(-.10,1,.22),.42,.085,3,'f0603f');branch(v(-1.20,.50,-1.50),v(-.15,1,-.25),.32,.075,2 if Q==1 else 1,'ffa64a')
    for p,r in((v(1.15,.58,-.72),.22),(v(.72,.48,-1.02),.17),(v(1.28,.66,-1.10),.14),(v(.95,.74,-.86),.13),(v(.35,.50,1.10),.19),(v(.02,.52,1.34),.13)):put(carve(lambda P:ball(P,p,r),p-r*1.4,p+r*1.4,r*.22,70),lambda m,n:mix('a98fc8','fbf2ff',n[:,1]*.75+.25),GLOW)
    # A starfish on the lip
    o=v(.55,1.00,2.02)
    for k in range(5):a=tau*k/5+.3;t=o+v(.30*cos(a),.05*sin(a)+.02,.30*sin(a)*.8);l=o+v(.10*cos(a-.6),.03,.10*sin(a-.6));r=o+v(.10*cos(a+.6),.03,.10*sin(a+.6));both([o+Y*.09,l,t,r],['ffd27a','f59a3c','e0762a','f59a3c'],HORN)

# ---- herself ---------------------------------------------------------------------------------------
def singer():
    SKIN,SHADE='ffd6b4','d98f76'
    hip=v(-.62,.78,0)
    TAIL=[(-.66,.72,0),(-.16,.74,.10),(.42,.86,.30),(1.02,1.04,.38),(1.62,1.20,.26),(2.16,1.02,.06),(2.56,.66,-.06)];W=[.34,.36,.31,.245,.18,.125,.075]
    def scales(m,n):
        t=np.clip((m[:,0]+.7)/3.3,0,1);c=mix('0a7f86','2bb39c',np.clip(n[:,1]*.6+.45,0,1));c=c*(1-.55*t[:,None])+geo.rgb('5a4fb8')*(.55*t[:,None]);band=(np.sin(m[:,0]*13.+m[:,2]*4)>.55)&(n[:,1]>-.1);return np.where(band[:,None],np.minimum(c*1.22+18,255),c)
    put(carve(lambda P:chain(P,TAIL,W,.10),(-1.1,.2,-.6),(2.8,1.6,.9),.05,430),scales,HIDE)
    # Fluke: two lobes with rays, hinged on the last bone
    o=v(2.54,.68,-.06)
    for s in(-1,1):
        pts=[o+v(-.04,.05,s*.05),o+v(.18,.26,s*.58),o+v(.52,.42,s*.92),o+v(.86,.30,s*.78),o+v(.62,.12,s*.38),o+v(.54,.02,s*.06)]
        for i,(a,b) in enumerate(zip(pts[1:],pts[2:])):both([pts[0],a,b],[rgb('37a89e'),rgb(('6f6cd0','a08ee8','6f6cd0','a08ee8')[i]),rgb(('a08ee8','6f6cd0','a08ee8','6f6cd0')[i])],FIN,3)
    for s in(-1,1):   # fins at the hip
        a=v(-.30,.90,s*.30+.05);both([a,a+v(.34,-.05,s*.12),a+v(.16,-.02,s*.46),a+v(-.16,.02,s*.36)],['3aa59c','7270c8','9a88dc','7270c8'],FIN)
    # Body
    def trunk(P):
        d=chain(P,[(-.64,.84,0),(-.70,1.14,0),(-.66,1.46,0)],[.27,.195,.235],.10)
        for s in(-1,1):d=join(d,ball(P,(-.50,1.47,s*.115),.125),.06);d=join(d,ball(P,(-.67,1.66,s*.235),.095),.10)
        d=join(d,limb(P,(-.67,1.66,0),(-.63,1.92,0),.085,.075),.08);h=turned(P,(-.56,2.13,0));d=join(d,ball(h,(0,.03,0),(.215,.245,.195)),.05);d=join(d,limb(P,(-.50,2.03,0),(-.41,2.00,0),.10,.055),.06);return join(d,limb(P,(-.36,2.12,0),(-.315,2.075,0),.022,.03),.03)
    def flesh(m,n):
        c=mix(SHADE,SKIN,np.clip(n[:,1]*.45+n[:,0]*.35+.55,0,1));top=(np.abs(m[:,1]-1.455)<.125)&(m[:,0]>-.62);c=np.where(top[:,None],mix('8d3fa0','d77be0',n[:,1]*.5+.5),c);belt=m[:,1]<.90;return np.where(belt[:,None],mix('b97a1e','ffd25a',n[:,1]*.5+.6),c)
    put(carve(trunk,(-1.15,.5,-.55),(-.1,2.6,.55),.034,620),flesh,HIDE,2,.03)
    # Face: closed lids with lashes, brows, a mouth that sings
    for s in(-1,1):
        q=lambda x,y,z:v(x,y,s*z)
        for a,b,w,c in((q(-.352,2.165,.045),q(-.395,2.150,.140),.018,'4a2030'),(q(-.352,2.235,.045),q(-.395,2.245,.145),.014,'b02a5c')):both([a+Y*w,b+Y*w,b-Y*w,a-Y*w],c,MOUTH,2)
        both([q(-.372,2.09,.095),q(-.398,2.10,.145),q(-.395,2.055,.14),q(-.37,2.045,.10)],'ff9f92',HIDE,2)
    both([v(-.338,2.018,-.040),v(-.338,2.018,.040),v(-.348,1.955,.026),v(-.348,1.955,-.026)],'8a1f3a',MOUTH,2)
    # The arm that holds the harp, and the one that plays
    def holds(P):return chain(P,[(-.67,1.66,-.27),(-.34,1.30,-.50),(.10,1.36,-.26)],[.080,.062,.045],.03)
    def plays(P):return join(chain(P,[(-.67,1.66,.27),(-.36,1.32,.52),(.02,1.52,.24)],[.080,.062,.045],.03),ball(P,(.08,1.55,.19),(.085,.045,.05)),.03)
    fl=lambda m,n:mix(SHADE,SKIN,np.clip(n[:,1]*.55+.6,0,1))
    put(carve(holds,(-.9,1.1,-.75),(.3,1.9,0),.032,130),fl,HIDE,2,.03);put(carve(plays,(-.9,1.1,0),(.3,1.9,.75),.032,150),fl,HIDE,1,.03)
    for p,part in((v(-.10,1.33,-.35),2),(v(-.10,1.45,.33),1)):stick(p-X*.05,p+X*.05,.072,'ffd25a',METAL,part,7,.072)
    # Harp: carved frame with a scroll, strings that catch the light
    F=[v(.02,1.02,-.16),v(.10,1.44,-.20),v(.04,1.86,-.20),v(.10,2.18,-.17),v(.32,2.30,-.10),v(.52,2.18,-.03),v(.60,1.98,.0),v(.72,1.92,.03),v(.78,2.04,.05)]
    for i,(a,b) in enumerate(zip(F,F[1:])):stick(a,b,(.075,.070,.062,.060,.058,.052,.046,.040)[i],('e0a032','ffd25a')[i%2],METAL,2,6,(.070,.062,.060,.058,.052,.046,.040,.030)[i],True)
    stick(F[0],F[6],.085,'f2b840',METAL,2,6,.05,True);ball_=F[8];stick(ball_-Y*.05,ball_+Y*.05,.07,'fff0b0',METAL,2,6,.07,True)
    for i in range(6):t=(i+.6)/6.4;a=F[0]+(F[6]-F[0])*t;b=F[1]+(F[3]-F[1])*t if t<.55 else F[3]+(F[5]-F[3])*(t-.55)/.45;stick(a,b,.011,'fffbe6',GLOW,2,3)
    # Hair: a cap parted in the middle, long locks down the back and one over the shoulder
    def hair(P):
        d=cut(ball(P,(-.61,2.20,0),(.29,.275,.265)),ball(P,(-.33,2.06,0),(.19,.25,.185)),.03)
        L=[[(-.72,2.34,0),(-1.00,2.10,.02),(-1.10,1.66,-.04),(-1.02,1.22,.06),(-1.14,.86,.02)],[(-.70,2.26,.17),(-.95,1.92,.30),(-.92,1.46,.36),(-1.06,1.08,.44)],[(-.70,2.26,-.17),(-.95,1.92,-.30),(-.96,1.50,-.40),(-.88,1.10,-.48)],[(-.55,2.22,.20),(-.60,1.90,.30),(-.48,1.58,.36),(-.50,1.24,.33)]]
        R=[[.20,.24,.22,.17,.03],[.13,.16,.13,.03],[.13,.16,.13,.03],[.10,.095,.085,.02]]
        for a,r in zip(L,R):d=join(d,chain(P,a,r,.06),.05)
        a=np.arctan2(P[:,2],P[:,0]+.6);return d+.016*np.sin(a*13+P[:,1]*5)
    def dye(m,n):t=np.clip((2.35-m[:,1])/1.5,0,1)[:,None];c=mix('d6336f','ff7aa8',np.clip(n[:,1]*.55+.45,0,1));return c*(1-.55*t)+geo.rgb('7a2c94')*.55*t
    put(carve(hair,(-1.5,.6,-.8),(-.1,2.7,.8),.040,640),dye,FIN,2,.05)
    # Diadem: a little star and pearls
    for s in(-1,0,1):o=v(-.44-.04*abs(s),2.43-.02*abs(s),s*.13);both([o+v(.03,.18-.05*abs(s),0),o+v(.02,-.02,.055),o+v(.0,-.05,0),o+v(.02,-.02,-.055)],['fff0b0','ffd25a','e0a032','ffd25a'],METAL,2)
def siren():
    valve();fan();reef();singer()

# ---- crocodile --------------------------------------------------------------------------------------
def croc():
    AX=[(-4.3,.16,0),(-3.4,.20,0),(-2.4,.24,0),(-1.5,.28,0),(-.5,.30,0),(.4,.30,0),(1.05,.34,0),(1.35,.36,0)];xs=[a[0] for a in AX]
    wide=[.05,.15,.30,.60,.84,.78,.56,.50];up=[.08,.24,.36,.50,.58,.54,.46,.38];low=[.05,.14,.24,.34,.40,.40,.34,.28]
    def body(P):
        x=np.clip(P[:,0],-4.3,1.35);w,u,l=(np.interp(x,xs,q) for q in(wide,up,low));y=P[:,1]-np.interp(x,xs,[a[1] for a in AX]);h=np.where(y>0,u,l);k=np.sqrt((P[:,2]/w)**2+(y/h)**2+((P[:,0]-x)/.14)**2);d=(k-1)*np.minimum(w,h)*.85
        # Cross folds of the hide, and the shoulder and hip
        d=d+.018*np.cos(P[:,0]*15.)*(y>-.05)
        for s in(-1,1):
            d=join(d,ball(P,(-1.35,.30,s*.62),(.36,.27,.26)),.10);d=join(d,ball(P,(.42,.32,s*.72),(.30,.24,.22)),.10)
            d=join(d,chain(P,[(-1.35,.28,s*.74),(-1.08,.16,s*1.22),(-.72,.06,s*1.44),(-.46,.04,s*1.54)],[.20,.15,.10,.12],.05),.05);d=join(d,chain(P,[(.45,.30,s*.80),(.74,.16,s*1.24),(1.06,.05,s*1.42),(1.28,.04,s*1.52)],[.17,.13,.09,.11],.05),.05)
        # Keel of the tail
        return join(d,np.maximum(np.abs(P[:,2])-.035,np.maximum(y-np.interp(x,xs,[.34,.58,.62,.5,.0,.0,.0,.0]),np.maximum(-y,P[:,0]+1.4))),.06)
    def hide(m,n):
        g=C.rough(m,.34,3)*.5+.5;top=np.clip((m[:,1]-.20)/.5,0,1);c=mix('32472b','526b36',g);c=c*(.80+.30*top[:,None]);dark=(np.sin(m[:,0]*3.7+.9*np.abs(m[:,2]))>.45)&(m[:,1]>.28);c=np.where(dark[:,None],c*.66,c);pale=np.clip((.30-m[:,1])/.14,0,1)*(np.abs(m[:,2])<1.0);return c*(1-pale[:,None])+mix('a3965e','c9bd84',n[:,1]*-.5+.5)*pale[:,None]
    put(carve(body,(-4.6,-.25,-1.8),(1.7,1.25,1.8),.065,1150),hide,HIDE)
    # Armour: four rows of keeled plates that close to two and then one on the tail
    for i,x in enumerate(np.arange(-4.0,1.0,.30)):
        rows=(0,) if x<-2.9 else ((-.13,.13) if x<-1.9 else (-.42,-.15,.15,.42))
        for z in rows:
            w=np.interp(x,xs,wide);u=np.interp(x,xs,up);y=np.interp(x,xs,[a[1] for a in AX])+u*np.sqrt(max(.05,1-(z/w)**2))-.035+(np.interp(x,[-4.3,-3.4,-2.4,-1.5],[.26,.34,.26,0]) if not z else 0);h=(.20 if not z else .15)*(1.15 if abs(z)<.2 else .8)*(.72+.28*sin(pi*(x+4.3)/5.5));a=v(x-.11,y+h,z*1.03);q=[v(x-.13,y-.02,z-.095),v(x+.16,y-.02,z),v(x-.13,y-.02,z+.095)]
            for m in range(3):c=rgb(('6c7e40','7f9048','4a5a2a')[m]);quad([q[m],a,q[(m+1)%3]],[c*.72,c*1.16,c*.72],FIN)
    # Jaws. Upper: long snout with a bump of nostrils, bone ridges before the eyes
    def upper(P):
        d=chain(P,[(1.22,.60,0),(1.75,.60,0),(2.5,.57,0),(3.25,.56,0),(3.52,.56,0)],[.30,.25,.16,.145,.13],.06);k=P*np.array([1,1,.62]);d=np.minimum(d,chain(k,[(1.22,.60,0),(1.75,.60,0),(2.5,.57,0),(3.25,.56,0),(3.50,.56,0)],[.32,.27,.20,.185,.15],.06))
        for s in(-1,1):d=join(d,ball(P,(1.42,.86,s*.27),(.20,.16,.16)),.06);d=join(d,ball(P,(3.38,.70,s*.10),(.11,.07,.075)),.05);d=join(d,limb(P,(1.6,.80,s*.20),(2.35,.70,s*.10),.05,.03),.06)
        return cut(d,P[:,1]-.50,.02) if False else np.maximum(d,.49-P[:,1])
    snout=lambda m,n:np.where((n[:,1]<-.7)[:,None],geo.rgb('b8404e'),hide(m+np.array([0,.3,0]),n))
    put(carve(upper,(.8,.3,-.8),(3.9,1.2,.8),.045,430),snout,HIDE,1)
    def lower(P):k=P*np.array([1,1,.62]);return np.maximum(chain(k,[(1.18,.30,0),(1.9,.30,0),(2.8,.31,0),(3.42,.32,0)],[.33,.27,.19,.13],.05),P[:,1]-.33)
    put(carve(lower,(.8,-.1,-.8),(3.8,.5,.8),.05,200),lambda m,n:np.where((n[:,1]>.6)[:,None],geo.rgb('c04a58'),mix('8f8a54','d8cd92',-n[:,1]*.5+.5)),HIDE,2)
    both([v(1.5,.36,-.16),v(2.8,.36,-.09),v(3.05,.36,0),v(2.8,.36,.09),v(1.5,.36,.16)],'e47a80',MOUTH,2)
    for s in(-1,1):
        put(carve(lambda P:ball(P,(1.50,.90,s*.34),.115),(1.2,.6,min(s*.1,s*.6)),(1.8,1.2,max(s*.1,s*.6)),.035,60),'f2b21e',EYE,1);e=v(1.56,.915,s*.450);both([e+Y*.085,e+X*.022,e-Y*.085,e-X*.022],'161008',HORN,1)
        both([v(3.44,.765,s*.13),v(3.50,.74,s*.10),v(3.44,.755,s*.07)],'14180e',HORN,1)
        for part,y,d in((1,.51,-1),(2,.32,1)):
            for i in range(8):
                x=1.50+i*.265+(0 if part==1 else .12)
                if x>3.45:continue
                w=np.interp(x,[1.2,1.8,2.5,3.5],[.47,.41,.285,.20]);h=(.24 if i in(1,5) else .15)*(1. if part==1 else .9);o=v(x,y,s*w);r=.055;t=o+v(-.02,d*h,s*.03)
                for k in range(3):a,b=tau*k/3,tau*(k+1)/3;quad([o+v(r*cos(a),0,r*sin(a)),t,o+v(r*cos(b),0,r*sin(b))] if d>0 else [o+v(r*cos(b),0,r*sin(b)),t,o+v(r*cos(a),0,r*sin(a))],['e6dcb0','fffdf0','e6dcb0'],HORN,part)
