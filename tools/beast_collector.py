"""The Collector. blender -b --factory-startup --python tools/beast_collector.py -- [look|top|clips|export|props]
Two enormous old hands that come down through the neck of the bottle: velvet sleeves, lace cuffs, a signet ring. His right
holds tweezers, his left leans on the sea. The rest of him is behind the glass (fury/bottle.gd draws his eye). He always
faces the viewer: x runs towards the reader, z to the left of the screen. props: the loose hands that do his errands."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from wyrm import *
import struct
DO=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['look']
FAIR,SKIN,TAN,FOLD,NAIL='ffdcb6','f2bd92','d99a70','b87652','ffeadb'
PLUM,WINE,DEEP,IVO,LACE='7a3a86','5a2868','3c1a4a','fff4de','e8d8bc';GOL,SUN,HON='f0b53e','ffdf86','b97f26';BRS,BRL,BRD='d9a441','f6d27e','96691f'
band=lambda j,n,c:c[min(len(c)-1,min(j,n-1-j))]
def limb(a,b,rs,cols,t,n=8,up=(0,1,0),flat=1.):
    a,b=A(*a),A(*b);d=unit(b-a);side=unit(np.cross(d,A(*up)));u=np.cross(side,d)
    return loft([[a+(b-a)*s+u*r*flat*cos((k+.5)/n*tau)+side*r*sin((k+.5)/n*tau) for k in range(n+1)] for s,r in rs],lambda i,j:band(j,n,cols[i%len(cols)]),t)
# ---- one hand, in its own frame: wrist on the origin, fingers along x, back of the hand up, thumb towards -z
SPAN=[(2.10,-.02,-.92),(2.30,.06,-.30),(2.22,.05,.30),(2.0,-.03,.86)];LONG=[(1.18,.86,.66),(1.30,.96,.70),(1.20,.90,.68),(.98,.70,.58)];WAY=[-9,-2,5,14];THICK=[.40,.42,.40,.35]
R_=lambda yaw=0,pitch=0,roll=0:np.array(turn(yaw,pitch,roll).to_matrix())
def chain_of(curl,spread=1.):
    """Joints of the four fingers and the thumb. curl: degrees per joint, one triple for all or one each."""
    F=[]
    for k in range(4):
        c=curl[k] if isinstance(curl[0],(tuple,list)) else curl;m=R_(-WAY[k]*spread);P=[A(*SPAN[k])]
        for i in range(3):m=m@R_(0,-c[i]);P.append(P[-1]+m@A(LONG[k][i],0,0))
        F.append(P)
    return F
def thumb_of(c=(46,20,18)):
    P=[A(.70,-.18,-.92)];m=R_(c[0],-16)
    for i,l in enumerate((1.15,.92)):m=m@R_(-c[1+i],-6);P.append(P[-1]+m@A(l,0,0))
    return P
def hand_parts(F,T,ring=True):
    """[(mesh, bone name without the side)]"""
    P=[];hide,horn_,metal=tag(HIDE),tag(HORN),tag(METAL);C=[[FAIR,SKIN,TAN,FOLD],[FAIR,SKIN,TAN,FOLD],[mix(FAIR,SKIN,.5),SKIN,TAN,FOLD]]
    palm=[(-.45,.02,.62,.46),(.15,.04,.84,.52),(.9,.05,1.16,.52),(1.6,.04,1.28,.46),(2.15,.02,1.20,.36)];n=12
    P.append((loft([[A(x,y+h*cos((k+.5)/n*tau),w*sin((k+.5)/n*tau)) for k in range(n+1)] for x,y,w,h in palm],lambda i,j:band(j,n,[FAIR,mix(FAIR,SKIN,.5),SKIN,TAN,TAN,FOLD]),hide),'Hand'))
    # Tendons run from the wrist to each knuckle; old knuckles are big
    for k in range(4):
        q=F[k][0];P.append((shard((.35,.50,q[2]*.55),(q[0]-.05,q[1]+THICK[k]*.95,q[2]),.11,(0,1,0),(FAIR,SKIN,TAN),hide,.6,.6),'Hand'));P.append((blob(q+A(-.02,.10,0),(THICK[k]*1.02,THICK[k]*.86,THICK[k]*.98),SKIN,hide,7,5),'Hand'))
    for k in range(4):
        for i in range(3):
            a,b=F[k][i],F[k][i+1];r=THICK[k]*(1-.13*i);last=i==2
            P.append((limb(a,b,[(-.06,r*.92),(.18,r*1.02),(.55,r*.92),(.86,r*.98),(1.02,r*.84)] if not last else [(-.06,r*.94),(.25,r*1.0),(.70,r*.90),(.95,r*.62),(1.06,r*.22)],C,hide,8),'F%d_%d'%(k,i)))
            d=unit(b-a);side=unit(np.cross(d,A(0,1,0)));up=np.cross(side,d)
            if last:
                m=a+(b-a)*.62+up*r*.84;P.append((shard(m-d*.24,m+d*.34+up*-.06,r*.56,up,(NAIL,NAIL,'f3cdb4'),horn_,.35,.5),'F%d_%d'%(k,i)))
            elif i==1:
                for s in(-.10,.06):P.append((shard(a+d*s+up*r*.96-side*r*.6,a+d*s+up*r*.96+side*r*.6,.045,up,(FOLD,TAN,FOLD),hide,.5,.5),'F%d_%d'%(k,i)))
    if ring:
        a,b=F[2][0],F[2][1];d=unit(b-a);P.append((limb(a+d*.40,a+d*.66,[(0,THICK[2]*1.12),(.5,THICK[2]*1.18),(1,THICK[2]*1.12)],[[SUN,GOL,HON,HON]],metal,8),'F2_0'));m=a+d*.53+A(0,THICK[2]*1.15,0);P.append((shard(m-A(.24,0,0),m+A(.24,0,0),.24,(0,1,0),('8ff0e0','39b8b0','1f7f86'),tag(GLOW),.8,.5),'F2_0'))
    for i in range(2):
        a,b=T[i],T[i+1];r=(.50,.42)[i];P.append((limb(a,b,[(-.16,r*.9),(.25,r*1.08),(.7,r*.96),(1.02,r*.84)] if i==0 else [(-.06,r*.95),(.3,r*1.05),(.72,r*.90),(.95,r*.62),(1.06,r*.22)],C,hide,8),'T_%d'%i))
        if i==1:d=unit(b-a);side=unit(np.cross(d,A(0,1,0)));up=np.cross(side,d);m=a+(b-a)*.62+up*r*.86;P.append((shard(m-d*.26,m+d*.36,r*.58,up,(NAIL,NAIL,'f3cdb4'),horn_,.35,.5),'T_1'))
    return P
def sleeve(far=17.,bend=0.):
    """Cuff, lace, cufflink and a velvet sleeve that runs away from the wrist along -x."""
    P=[];cloth_,metal=tag(FIN),tag(METAL);hide=tag(HIDE);n=12
    P.append((limb((-.2,0,0),(-1.5,0,0),[(0,.62),(.5,.66),(1,.80)],[[FAIR,SKIN,TAN,FOLD]],hide,10),'Arm'))
    # Lace: three falls of it, gathered in folds, every second fold in the shade, with a scalloped hem
    for x0,x1,r0,r1,c,w,ph in((-1.15,-.38,.86,1.12,IVO,.12,0),(-1.50,-.78,.95,1.38,'f2e4c6',.16,.5),(-1.85,-1.20,1.02,1.56,IVO,.18,.25)):
        m_=60;T=[];C=[]
        for k in range(m_):
            a_,b_=tau*(k+ph)/m_,tau*(k+1+ph)/m_;f=lambda a,u:A(x0+(x1-x0)*u+.10*u*u*cos(a*3+1),(r0+(r1-r0)*u**1.5+w*u*cos(10*a))*cos(a),(r0+(r1-r0)*u**1.5+w*u*cos(10*a))*sin(a));deep=.90+.10*cos(10*(a_+b_)/2)
            for u0,u1 in((0,.5),(.5,1)):
                for tr in((f(a_,u0),f(b_,u0),f(a_,u1)),(f(b_,u0),f(b_,u1),f(a_,u1))):T.append(tr);C.append((*(hexa(c)*deep*(.82+.18*u1)),cloth_))
            T.append((f(a_,1),f(b_,1),f((a_+b_)/2,1.07)));C.append((*(hexa(c)*deep),cloth_))
        P.append(((np.array(T),np.array(C)),'Arm'))
    # A turned-back cuff with braid on both edges, then velvet that falls in folds: they wind round the arm and gather at the elbow
    n=22;B_=[mix(GOL,HON,.5),SUN,GOL,HON,'7a4c14'];V_=['8d4a98',PLUM,WINE,DEEP,'2c1338'];E_=['a8589f','8d4a98',PLUM,WINE,DEEP]
    L=[(-1.42,1.06,0,V_),(-1.50,1.50,0,B_),(-1.66,1.56,0,B_),(-1.72,1.50,.02,E_),(-2.55,1.72,.03,E_),(-2.62,1.80,0,B_),(-2.78,1.80,0,B_),(-2.84,1.66,0,V_),(-2.90,1.34,.05,V_)]
    L+=[(x,np.interp(-x,[2.9,4.2,7.,10.,far],[1.36,1.52,1.84,2.10,2.55]),q,V_) for x,q in((-3.4,.07),(-4.0,.11),(-4.7,.13),(-5.5,.15),(-6.4,.17),(-7.5,.17),(-9.,.16),(-11.,.14),(-14.,.12),(-far,.10))]
    def fold(x,a,q):return 1+q*(.62*sin(3*a+x*1.15+.6*sin(x*.9))+.38*sin(7*a-x*1.7))
    def col(i,j):
        a_=tau*(j+1)/n;x=(L[i][0]+L[i+1][0])/2;c=L[i][3];k=(1-cos(a_))*.5*(len(c)-1.001);t=mix(c[int(k)],c[int(k)+1],k%1)
        return np.clip(t*(1+.16*(fold(x,a_,1.)-1)) if c is V_ else t*(1.05 if j%2 else .95),0,255)
    P.append((loft([[A(x,r*fold(x,(k+.5)/n*tau,q)*cos((k+.5)/n*tau)+bend*max(0,-x-3)**2*.01,r*fold(x,(k+.5)/n*tau,q)*sin((k+.5)/n*tau)) for k in range(n+1)] for x,r,q,_ in L],col,cloth_),'Arm'))
    # Embroidery on the cuff: a row of lozenges; buttons with a raised rim down the arm, each in its loop of braid
    for k in range(9):
        a_=-1.5+3.0*k/8;q=lambda x,da,o=0.:A(x,(1.66+(x+2.13)*-.25+o)*cos(a_+da),(1.66+(x+2.13)*-.25+o)*sin(a_+da));m_=q(-2.13,0,.09)
        for u,w in((q(-1.86,0),q(-2.13,.105)),(q(-2.13,.105),q(-2.40,0)),(q(-2.40,0),q(-2.13,-.105)),(q(-2.13,-.105),q(-1.86,0))):P.append(((np.array([(u,w,m_),(w,u,m_)]),np.array([(*hexa(SUN if w[0]>u[0] else GOL),metal)]*2)),'Arm'))
    for s in(-1,1):P.append((blob((-2.13,.30,s*1.68),(.21,.21,.15),SUN,metal,9,6),'Arm'))
    for x in(-3.5,-4.25,-5.0,-5.75):
        r_=np.interp(-x,[2.9,4.2,7.],[1.36,1.52,1.84]);o=A(x,r_*1.04*cos(.30),r_*1.04*sin(.30));P.append((blob(o,(.20,.13,.20),GOL,metal,9,5),'Arm'));P.append((blob(o+A(0,.08,.02),(.11,.10,.11),SUN,metal,7,4),'Arm'));P.append((limb(o+A(0,.02,-.1),o+A(.0,-.10,-.62),[(0,.06),(1,.035)],[[SUN,GOL,HON]],metal,5),'Arm'))
    return P
def tweezers(nip=5.):
    """Two brass blades from a joint at the origin; they meet at x 4.4."""
    P=[];metal=tag(METAL)
    for s,b in((1,'TipA'),(-1,'TipB')):
        q=lambda x,z:A(*(R_(-s*nip)@A(x,0,s*z)));m=[(0,.10,.17),(.9,.44,.24),(2.2,.40,.26),(3.3,.18,.17),(4.3,.02,.07)]
        for (x0,z0,w0),(x1,z1,w1) in zip(m,m[1:]):P.append((limb(q(x0,z0),q(x1,z1),[(-.02,w0),(1.02,w1)],[[BRL,BRS,BRD,BRD]],metal,6,(0,1,0),1.35),b))
        for x in(.95,1.15,1.35):P.append((blob(q(x,.66),(.05,.26,.05),BRD,metal,5,4),b))
    P.append((blob((-.05,0,0),(.26,.36,.26),BRL,metal,8,6),'TipA'));return P
def place(parts,M,o,side=None):
    """Parts of a hand set down in the world: a turn, a place, and mirrored for the other hand."""
    out=[]
    for (t,c),b in parts:
        t=t.copy()
        if side=='L':t=(t*A(1,1,-1))[:,::-1]
        out.append((((t.reshape(-1,3)@np.asarray(M).T).reshape(t.shape)+A(*o),c.copy()),b+(side or '')));
    return out
# ---- where the two hands rest. R leans on the sea, L (mirrored) holds the tweezers
SET={'R':dict(o=A(-1.25,1.75,2.75),M=R_(-10,-12,0),curl=((-16,34,40),(-20,38,42),(-18,38,42),(-10,34,40)),thumb=(52,16,20)),
     'L':dict(o=A(-2.1,4.3,-3.0),M=R_(16,-34,-18),curl=((40,56,30),(50,62,40),(58,66,44),(64,66,46)),thumb=(30,8,-6))}
FAR={'R':R_(-11,-46,0),'L':R_(13,-52,0)}           # the way the sleeves run back, up and out of the picture
GRIP=A(1.95,-.95,-.95)                             # the joint of the tweezers, in the frame of the holding hand
RIG={'Root':(None,(0,.2,0),(0,1.2,0))};PLACES={}
for n in('R','L'):
    S_=SET[n];mz=A(1,1,-1 if n=='L' else 1);to=lambda p,S_=S_,mz=mz:tuple(float(x) for x in S_['M']@(A(*p)*mz)+S_['o']);back=FAR[n]
    far=S_['o']+back@A(-10.,0,0);RIG['Arm'+n]=('Root',tuple(float(x) for x in far),to((-.3,0,0)));RIG['Hand'+n]=('Arm'+n,to((-.2,0,0)),to((1.8,0,0)))
    F,T=chain_of(S_['curl']),thumb_of(S_['thumb']);PLACES[n]=(F,T)
    for k in range(4):
        for i in range(3):RIG['F%d_%d%s'%(k,i,n)]=(('F%d_%d%s'%(k,i-1,n)) if i else 'Hand'+n,to(F[k][i]),to(F[k][i+1]))
    for i in range(2):RIG['T_%d%s'%(i,n)]=('T_0'+n if i else 'Hand'+n,to(T[i]),to(T[i+1]))
TWM=SET['L']['M']@R_(-4,-22,0);TWO=SET['L']['M']@(GRIP*A(1,1,-1))+SET['L']['o']
for b,s in(('TipA',1),('TipB',-1)):RIG[b]=('HandL',tuple(float(x) for x in TWO),tuple(float(x) for x in TWM@A(4.3,0,0)+TWO))
def build():
    P=[]
    for n in('R','L'):
        S_=SET[n];F,T=PLACES[n]
        P+=[(m,b) for m,b in place(hand_parts(F,T,n=='R'),S_['M'],S_['o'],n)];P+=place(sleeve(20.),FAR[n],S_['o'],n)
    P+=[(m,b) for m,b in place(tweezers(),TWM,TWO)];return P
# ---- poses: arm (sweep, up, roll) from the far elbow, hand (sweep, up, roll) from the wrist, curl of all fingers, one number each finger, spread, thumb
K=dict(armR=(0,0,0),armL=(0,0,0),handR=(0,0,0),handL=(0,0,0),curlR=(0,),curlL=(0,),tapR=(0,0,0,0),spreadR=(0,),spreadL=(0,),thR=(0,),thL=(0,),nip=(0,),way=(0,0,0))
like=lambda k,**o:{**k,**o}
REST=like(K,nip=(3,))
UP=like(K,armL=(0,17,0),handL=(0,6,0),nip=(12,),armR=(-2,3,0),curlR=(-6,),spreadR=(.3,),handR=(0,4,0))
HIT=like(K,armL=(-3,-9,0),handL=(-4,-20,0),nip=(-4,),armR=(0,-2,0),curlR=(8,))
CAST=like(K,armR=(0,21,0),handR=(0,30,0),curlR=(-30,),spreadR=(.9,),thR=(-14,),armL=(3,7,0),handL=(0,8,0),nip=(9,))
SLAP=like(K,armR=(2,-6,0),handR=(0,-10,0),curlR=(-24,),spreadR=(1.3,),thR=(-18,),armL=(0,3,0),nip=(5,))
BREATH=like(K,armR=(-5,15,0),handR=(-6,24,6),curlR=(-26,),spreadR=(1.2,),thR=(-16,),armL=(6,15,0),handL=(6,18,0),nip=(14,))
COIL=like(K,armR=(7,4,0),handR=(14,0,0),curlR=(46,),thR=(20,),armL=(-7,4,0),handL=(-10,0,0),curlL=(6,),nip=(0,))
def pose(d):
    v=lambda k,i=0:float(d[k][i]);o={}
    for n,s in(('R',1),('L',-1)):
        o['Arm'+n]=turn(s*v('arm'+n,0),v('arm'+n,1),s*v('arm'+n,2));o['Hand'+n]=turn(s*v('hand'+n,0),v('hand'+n,1),s*v('hand'+n,2));side=turn(s*v('hand'+n,0),0,0)
        for k in range(4):
            c=v('curl'+n)+(v('tapR',k) if n=='R' else 0);w=v('spread'+n)
            o['F%d_0%s'%(k,n)]=turn(-s*WAY[k]*w,-c*.55);o['F%d_1%s'%(k,n)]=turn(0,-c*.8);o['F%d_2%s'%(k,n)]=turn(0,-c*.6)
        o['T_0'+n]=turn(-s*v('th'+n),-v('curl'+n)*.2);o['T_1'+n]=turn(-s*v('th'+n)*.8)
    o['TipA']=turn(-v('nip'));o['TipB']=turn(v('nip'));return o
def clips():
    C={};way=[];n=96
    for i in range(n+1):
        t=i/n;w=lambda a,l=0.:float(sin(tau*(t*a-l)));tap=[-34*max(0.,w(2,.06*k))**2*(1. if t<.5 else .35) for k in range(4)]
        d=like(REST,armR=(1.0*w(1),1.0*w(1,.2),0),armL=(1.4*w(1,.4),1.6*w(1,.1),0),handR=(0,1.5*w(2,.1),0),handL=(3*w(1,.3),4*w(1,.2),3*w(1)),tapR=tap,curlL=(2*w(2),),nip=(4+6*max(0,w(2,.3)),),way=(0,.05*w(2,.1),0))
        q=pose({k:np.atleast_1d(np.array(x,float)) for k,x in d.items()})
        for b,x in q.items():C.setdefault(b,[]).append(x)
        way.append(Vector(d['way']))
    o={'idle':(tidy(C),way)};lag={'handR':.35,'handL':.35,'curlR':.6,'nip':.4,'spreadR':.5};act=lambda keys,sec,late=.05:act_by(pose,keys,sec,lag,late)
    o['blow']=act([(0,REST),(.28,UP),(.42,like(UP,armL=(0,21,0),handL=(0,9,0),nip=(15,))),(.55,HIT),(.64,like(HIT,armL=(-3,-11,0),nip=(-5,))),(.84,like(REST,armL=(0,4,0),nip=(8,))),(1,REST)],2.2)
    o['cast']=act([(0,REST),(.28,CAST),(.42,like(CAST,armR=(0,24,0),handR=(0,36,0))),(.53,SLAP),(.64,like(SLAP,armR=(2,-8,0))),(.84,like(REST,armR=(0,3,0),curlR=(-8,))),(1,REST)],2.2)
    o['breath']=act([(0,BREATH),(.25,like(BREATH,armR=(-8,16,0),armL=(3,13,0))),(.5,BREATH),(.75,like(BREATH,armR=(-3,13,0),armL=(8,16,0))),(1,BREATH)],1.6,0)
    still=lambda k:act_by(pose,[(0,k),(1,k)],.1);o['coil']=still(COIL)
    o['hurt']=still(like(REST,armR=(-4,12,0),handR=(-10,20,8),curlR=(-20,),spreadR=(1.2,),armL=(-3,10,0),handL=(8,16,-8),nip=(18,)))
    limp=like(K,armR=(0,2,0),handR=(0,-16,0),curlR=(26,),armL=(0,-3,0),handL=(0,-20,0),nip=(16,),way=(0,-.2,0));wide=like(BREATH,armR=(-10,20,0),armL=(10,22,0),spreadR=(1.6,),nip=(24,))
    o['death']=act([(0,REST),(.25,wide),(.6,limp),(1,limp)],1.6,.07);return o
# ---- the errand hands: one mesh each, in alpha tags of rigged.gdshader. They come down from above: the point that strikes is the origin
def props():
    def out(name,parts,power=.30):
        m=join([p for p,_ in parts]);save(name,m,floor=None,plain=name=='jar_bust')
    O=(0,0,0);I=np.eye(3)
    def set_(parts,M,o):return place(parts,M,o)
    # Tweezers that point straight down: tips at the origin. The hand sits above and behind them
    down=R_(0,-74,0);tip=down@A(4.3,0,0);q=place(tweezers(4.),down,-tip)
    M=R_(0,-38,0)@R_(0,0,10);F,T=chain_of(((34,58,34),(46,62,40),(54,66,44),(60,66,46))),thumb_of((26,6,-8));o=-tip-M@A(1.95,-.95,-.95)+A(-.05,.1,0)
    out('jar_pinch',q+set_(hand_parts(F,T,False),M,o)+set_(sleeve(18.),R_(0,-50,0),o))
    # A palm that comes down flat: the middle of the palm is the origin
    # The golden statue for the home port: the hand held up out of a short cuff.
    M=R_(0,80,0);F,T=chain_of((10,24,20),1.5),thumb_of((40,16,16));o=A(0,0,1.);out('jar_bust',set_(hand_parts(F,T),M,o)+set_(sleeve(2.2),M,o))
    M=R_(0,-4,0);F,T=chain_of((-4,8,6),1.7),thumb_of((60,12,14));o=A(-1.6,.62,0);out('jar_palm',set_(hand_parts(F,T),M,o)+set_(sleeve(18.),R_(0,-46,0),o))
    # The magnifying glass: the middle of the glass is the origin, the handle runs to the hand
    rim=[];metal=tag(METAL);n=20
    for r0,r1,h0,h1,c in((1.95,2.25,.16,.16,BRL),(2.25,2.25,.16,-.16,BRS),(2.25,1.95,-.16,-.16,BRD),(1.95,1.95,-.16,.16,BRS)):
        t=[];cc=[]
        for k in range(n):
            a,b=tau*k/n,tau*(k+1)/n;p=lambda a,r,h:A(r*cos(a),h,r*sin(a))
            for tr in((p(a,r0,h0),p(a,r1,h1),p(b,r1,h1)),(p(a,r0,h0),p(b,r1,h1),p(b,r0,h0))):t.append(tr);cc.append((*hexa(c if k%2 else mix(c,SUN,.25)),metal))
        rim.append(((np.array(t),np.array(cc)),'x'))
    rim.append((limb((-2.2,0,0),(-2.9,.1,0),[(0,.20),(1,.26)],[[BRL,BRS,BRD]],metal,7),'x'));rim.append((limb((-2.9,.1,0),(-5.2,.5,0),[(0,.30),(.1,.36),(.9,.34),(1,.22)],[['8a4a2c','6b3420','4a2214']],tag(HIDE),8),'x'))
    M=R_(0,-10,0);F,T=chain_of(((52,60,40),(58,62,42),(60,64,44),(62,64,44))),thumb_of((24,4,-10));o=A(-6.0,1.15,.25);out('jar_lens',rim+set_(hand_parts(F,T,False),M,o)+set_(sleeve(18.),R_(0,-44,0),o))
    # Fingers pressed together that sweep the sea, and the finger that taps
    M=R_(0,-30,0);F,T=chain_of(((2,66,58),(8,74,60),(10,76,60),(12,74,60))),thumb_of((20,10,0));o=A(-1.9,2.6,0);out('jar_poke',set_(hand_parts([ [A(*SPAN[0])]+chain_of((4,10,8))[0][1:] ]+F[1:],T,False),M,o)+set_(sleeve(18.),R_(0,-46,0),o))
if __name__=='__main__':
    if 'props' in DO:props()
    bench('collector',10,RIG,build,pose,{'REST':REST,'UP':UP,'HIT':HIT,'CAST':CAST,'SLAP':SLAP,'BREATH':BREATH,'COIL':COIL},clips,DO,20.,(-1.,2.2,0),((.5,1.6,1.5),9.),.55,.26)
