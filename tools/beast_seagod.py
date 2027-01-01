"""Sea God. blender -b --factory-startup --python tools/beast_seagod.py -- [look|export]
Stands in the water to his belt (y 0), arms hanging 45 degrees out, as the people of the library do at rest."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from rigkit import *
DO=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['look']
SKIN,LIGHT,DEEP='35b6c4','62d8d9','2191a8'
WHITE,GREY,GOLD,RICH,NAVY,BLUE='dce2f3','b0bddf','ffcb42','eda12c','2b489c','4470cf'
MINT,MINT2,PALE='7fe8cb','3fb9a3','f2fff8'
S0,S1,S2,S3=(-.05,3.0,1.30),(-.08,2.10,2.20),(.06,1.28,3.02),(.16,.86,3.44)
m=lambda p,s:(p[0],p[1],p[2]*s)
RIG={'Sea':(None,(0,-.6,0),(0,0,0)),'Hips':('Sea',(0,.1,0),(0,1.1,0)),'Chest':('Hips',(0,1.1,0),(0,2.05,0)),'UpperChest':('Chest',(0,2.05,0),(0,3.2,0)),
    'Neck':('UpperChest',(.02,3.2,0),(.08,3.6,0)),'Head':('Neck',(.08,3.6,0),(.12,5.0,0))}
for n,s in(('Left',-1),('Right',1)):RIG.update({n+'Shoulder':('UpperChest',(0,2.95,.35*s),m(S0,s)),n+'UpperArm':(n+'Shoulder',m(S0,s),m(S1,s)),n+'LowerArm':(n+'UpperArm',m(S1,s),m(S2,s)),n+'Hand':(n+'LowerArm',m(S2,s),m(S3,s)),
    'Hair'+n:('Head',(-.25,4.3,.55*s),(-.7,3.0,1.0*s))})
RIG.update({'Beard_0':('Head',(.62,3.75,0),(.86,3.1,0)),'Beard_1':('Beard_0',(.86,3.1,0),(.98,2.4,0)),'Beard_2':('Beard_1',(.98,2.4,0),(1.0,1.6,0))})
for n,s in(('L',-1),('R',1)):RIG.update({'Cape%s_0'%n:('UpperChest',(-.62,2.95,.9*s),(-1.05,1.9,1.35*s)),'Cape%s_1'%n:('Cape%s_0'%n,(-1.05,1.9,1.35*s),(-1.4,.9,1.8*s)),'Cape%s_2'%n:('Cape%s_1'%n,(-1.4,.9,1.8*s),(-1.7,-.2,2.2*s))})
step=lambda a,b,x:np.clip((x-a)/(b-a),0,1)**2*(3-2*np.clip((x-a)/(b-a),0,1))
def trunk(P):
    y=P[:,1];a,b,c=step(.8,1.5,y),step(1.75,2.4,y),step(3.15,3.4,y);return {'Hips':1-a,'Chest':a*(1-b),'UpperChest':b*(1-c),'Neck':c}
def arm(n,s):
    a,b,c=(np.array(m(q,s)) for q in(S0,S1,S2))
    def f(P):
        d=unit(c-a);t=(P-a)@d;e=(b-a)@d;w=(c-a)@d;i,j,k=step(-.35,.25,t),step(e-.28,e+.28,t),step(w-.12,w+.12,t);return {n+'Shoulder':1-i,n+'UpperArm':i*(1-j),n+'LowerArm':j*(1-k),n+'Hand':k}
    return f
def loft(rings,col,t=0):
    q=[];c=[]
    for i in range(len(rings)-1):
        for j in range(len(rings[0])-1):
            a,b,d,e=map(np.array,(rings[i][j],rings[i][j+1],rings[i+1][j+1],rings[i+1][j]));k=col(i,j);k,w=k if isinstance(k,tuple) else (k,t);k=hexa(k)
            for tr in(((a,b,d),(a,d,e)) if (i+j)%2 else ((a,b,e),(b,d,e))):
                if np.linalg.norm(np.cross(tr[1]-tr[0],tr[2]-tr[0]))>1e-6:q.append(tr);c.append((*(k*RNG.uniform(.94,1.05)),w))
    return np.array(q,float),np.array(c)
def hoop(c,rx,rz,y,n=12,bulge=()):
    """A level ring. bulge: {index: factor}."""
    return [A(c+rx*cos(i/n*tau)*(1+dict(bulge).get(i%n,0)),y,rz*sin(i/n*tau)*(1+dict(bulge).get(i%n,0))) for i in range(n+1)]
def limb(a,b,rad,col,t,n=8,up=(1,0,0)):
    """rad: [(s, r across, r along up)]"""
    a,b=A(*a),A(*b);d=unit(b-a);u=unit(A(*up)-d*(A(*up)@d));v=np.cross(d,u);return loft([[a+(b-a)*s+u*(ru*cos(i/n*tau))+v*(r*sin(i/n*tau)) for i in range(n+1)] for s,r,ru in rad],col,t)
def build():
    P=[];hide=tag(HIDE);gold=tag(METAL);hair=tag(FIN);plate=tag(METAL,2);ward=tag(HIDE,2)
    # Trunk: narrow waist, wide chest. Front of the ring is index 0.
    rows=[(0,.74,1.02,-.5),(0,.76,1.04,.2),(0,.72,1.0,.75),(.02,.78,1.08,1.3),(.02,.90,1.36,1.95),(0,.98,1.62,2.55),(-.05,.88,1.55,2.98),(-.06,.60,.95,3.28),(.0,.40,.44,3.5),(.05,.38,.40,3.9)]
    P.append((loft([hoop(c,a,b,y) for c,a,b,y in rows],lambda i,j:(DEEP if j in(3,4,5,6,7,8) else SKIN) if i>1 else DEEP,hide),trunk))
    lay=lambda c,r,yaw,pitch,col,n=8,k=5,t=hide:move(blob((0,0,0),r,col,t,n,k),c,1,np.radians(yaw),np.radians(pitch))
    for s in(-1,1):
        P.append((lay((.66,2.58,.66*s),(.38,.50,.68),-16*s,10,LIGHT,10,6),trunk));P.append((lay((.52,2.16,.98*s),(.28,.40,.40),-40*s,0,SKIN),trunk))    # chest
        for k,(y,w,h) in enumerate(((1.86,.33,.24),(1.42,.31,.235),(1.0,.29,.22))):P.append((lay((.74-.03*k,y,.32*s),(.20,h,w),-8*s,0,LIGHT if k<2 else SKIN,8,5),trunk))    # belly
        for k in range(3):P.append((lay((.36,1.80-.34*k,(1.02-.05*k)*s),(.26,.20,.26),-50*s,-20,SKIN),trunk))
        P.append((lay((-.45,2.9,.75*s),(.5,.42,.75),20*s,0,DEEP),trunk))
        n='Right' if s>0 else 'Left';a=arm(n,s);S=[m(q,s) for q in(S0,S1,S2,S3)];two=lambda i,j:[LIGHT,SKIN,SKIN,DEEP,DEEP,DEEP,SKIN,SKIN][j%8] if i%3 else [SKIN,SKIN,DEEP,DEEP,DEEP,DEEP,SKIN,SKIN][j%8]
        d=unit(A(*S[2])-A(*S[0]));L=np.linalg.norm(A(*S[2])-A(*S[0]))
        P.append((limb(S[0],S[2],[(-.10,.42,.40),(.05,.58,.58),(.18,.60,.60),(.30,.50,.56),(.42,.42,.44),(.50,.37,.37),(.58,.46,.44),(.70,.47,.44),(.86,.34,.32),(1.0,.26,.25),(1.06,.26,.25)],two,hide),a))
        P.append((lay(A(*S[0])+d*.95+A(.34,.06,0),(.24,.42,.30),0,0,LIGHT),a))    # biceps
        for k,(u,r) in enumerate(((.84,.44),(.95,.40))):P.append((limb(A(*S[0])+d*L*(u-.045),A(*S[0])+d*L*(u+.045),[(0,r*.9,r*.9),(.25,r*1.08,r*1.08),(.75,r*1.08,r*1.08),(1,r*.9,r*.9)],lambda i,j:GOLD if i==1 else RICH,gold),a))
        # Pauldron: a dome with a gold lip, three horns and a pearl. The second station.
        o=A(*S[0])+A(0,.16,.06*s);dome=[]
        for q in range(5):
            h=q/4*.5*pi;dome.append([o+A(.86*cos(h)*cos(i/10*tau),.10+.66*sin(h),(.90*cos(h)*sin(i/10*tau)+.10*cos(h))*s) for i in range(11)])
        hold={n+'Shoulder':.6,n+'UpperArm':.4};P.append((loft(dome,lambda i,j:BLUE if (i+j)%3==0 else NAVY,ward),hold))
        lip=[[o+A(k*.86*cos(i/10*tau),y,(k*.90*sin(i/10*tau)+.10)*s) for i in range(11)] for k,y in((.98,.16),(1.14,.10),(1.10,-.10),(.94,-.06))];P.append((loft(lip,lambda i,j:GOLD if i<2 else RICH,plate),hold))
        for x,l in((.50,.62),(0,.86),(-.50,.62)):P.append((horn(o+A(x*.9,.10,.82*s),o+A(x*1.15,.20,1.25*s),o+A(x*1.3,.10+l,(1.35)*s),.17,GOLD,plate,5,4),hold))
        P.append((blob(o+A(.58,.44,.16*s),(.15,.15,.15),'eafcff',tag(HORN,2),6,5),hold))
        # Hands. Right: a fist round the staff. Left: an open palm, fingers spread.
        h=A(*S[2]);e=unit(A(*S[3])-h);f=A(1,0,0);w=np.cross(e,f)
        T=lambda q,f=f,e=e,w=w,h=h:(q[0][:,:,0:1]*1.22*f+q[0][:,:,1:2]*1.22*e+q[0][:,:,2:3]*1.22*w+h,q[1])
        if s>0:
            P.append((T(blob((0,.34,0),(.36,.34,.34),SKIN,hide,8,6)),n+'Hand'))
            for k in range(4):P.append((T(tube(arc((.27-.18*k,.52,-.26),(.27-.18*k,.80,.10),(.27-.18*k,.40,.36)),lambda t:.115,LIGHT,hide,6,3)),n+'Hand'))
            P.append((T(tube(arc((.34,.20,-.10),(.52,.45,.10),(.36,.55,.30)),lambda t:.115,LIGHT,hide,6,3)),n+'Hand'))
        else:
            P.append((T(blob((0,.36,0),(.40,.40,.17),SKIN,hide,8,6)),n+'Hand'))
            for k in range(4):x=.30-.20*k;P.append((T(tube(arc((x,.60,0),(x*1.25,.88,.03),(x*1.65,1.16-.10*abs(k-1.3),-.02)),lambda t:.105-.03*t,LIGHT if k%2 else SKIN,hide,6,3)),n+'Hand'))
            P.append((T(tube(arc((.34,.25,0),(.58,.42,.02),(.70,.64,.04)),lambda t:.115-.03*t,LIGHT,hide,6,3)),n+'Hand'))
    # Trident through the right fist, along x at rest. The third station.
    o=A(*m(S2,1))+unit(A(*S3)-A(*S2))*.40+np.cross(unit(A(*S3)-A(*S2)),A(1,0,0))*.06;g3=tag(METAL,3);H='RightHand';q=[]
    Q=lambda x,y=0,z=0:o+A(x,y,z)
    q.append(rod(Q(-2.9),Q(3.1),.115,.115,GOLD,g3,6));q.append(horn(Q(-2.85),Q(-3.1),Q(-3.5),.20,RICH,g3,6,3))
    for x in(-2.5,-1.3,.75,1.7,2.9):q.append(rod(Q(x),Q(x+.22),.19,.19,RICH,g3,6))
    for z in(-1,0,1):
        if z:q.append(tube(arc(Q(3.0),Q(2.95,0,.85*z),Q(3.75,0,.82*z)),lambda t:.15,GOLD,g3,6,5))
        x=3.7 if z else 3.1;l=1.15 if z else 2.1;q.append(rod(Q(x,0,.82*z),Q(x+l*.5,0,.82*z),.13,.12,GOLD,g3,6))
        b=x+l*.42;k=.36 if z else .42;q.append(loft([[Q(b,0,.82*z)]*5,[Q(b-.05,0,.82*z+k),Q(b+.12,.13,.82*z),Q(b-.05,0,.82*z-k),Q(b+.12,-.13,.82*z),Q(b-.05,0,.82*z+k)],[Q(b+l*.72,0,.82*z)]*5],lambda i,j:'ffe08a' if j%2 else GOLD,g3))
    q.append(blob(Q(2.75),(.30,.24,.24),'7af4ff',tag(GLOW,3),8,5));P.append((join(q),H))
    # Belt, and the cloth that goes down into the sea
    P.append((loft([hoop(.02,.86,1.14,.30),hoop(.02,.94,1.22,.36),hoop(.02,.94,1.22,.66),hoop(.02,.86,1.12,.72)],lambda i,j:GOLD if i==1 else RICH,gold),trunk));P.append((lay((.96,.51,0),(.12,.26,.30),0,0,'7af4ff',8,5,tag(GLOW)),trunk))
    P.append((loft([hoop(.02,.84,1.12,.34),hoop(.0,1.0,1.30,-.5)],lambda i,j:BLUE if j%2 else '5f8ce0',tag(HIDE)),trunk))
    # Head: mask of a face, hair and beard in a few heavy locks
    hd=lambda p:A(*p);X='Head'
    face=[(3.52,.34,.40,.16),(3.80,.56,.54,.18),(4.12,.66,.62,.14),(4.42,.66,.64,.10),(4.72,.60,.62,.05),(5.0,.38,.42,0)]
    P.append((loft([hoop(c+.10,a,b,y,10) for y,a,b,c in face]+[[A(.05,5.1,0)]*11],lambda i,j:(WHITE if j%2 else GREY) if i>2 else LIGHT if j in(0,9) else SKIN,hide),X))
    P.append((loft([[A(.80,4.40,-.10),A(.90,4.40,0),A(.80,4.40,.10)],[A(.84,4.10,-.16),A(1.10,4.05,0),A(.84,4.10,.16)],[A(.84,3.96,-.14),A(.92,3.95,0),A(.84,3.96,.14)]],lambda i,j:LIGHT,hide),X))    # nose
    for s in(-1,1):
        P.append((leaf((.86,4.17,.09*s),(.93,4.28,.32*s),(.72,4.38,.62*s),.155,(1,.45,.30*s),'fff6a8',tag(EYE),3,.5,.5,.55),X));P.append((leaf((.80,4.13,.03*s),(.86,4.25,.32*s),(.64,4.38,.72*s),.235,(1,.45,.30*s),'0d3f5c',hide,3,.3,.5,.6),X))
        P.append((leaf((.92,4.34,.05*s),(.96,4.56,.38*s),(.62,4.80,.84*s),.115,(1,.5,.2*s),WHITE,hair,3,.7,.45,.7),X))    # brow
        P.append((lay((.66,3.96,.40*s),(.24,.17,.24),0,0,LIGHT,7,5),X))
        P.append((leaf((.98,3.86,.04*s),(1.06,3.72,.48*s),(.74,3.24,.88*s),.16,(1,.2,.3*s),WHITE,hair,4,.8,.45,.6),X))    # moustache
        for a,b,c,w,k in(((.22,4.82,.60),(.05,4.5,1.08),(.0,3.35,1.20),.28,WHITE),((.05,4.85,.56),(-.25,4.5,1.12),(-.55,2.95,1.30),.36,GREY),((-.3,4.85,.42),(-.85,4.4,.85),(-1.05,2.75,.95),.38,WHITE),((-.5,4.8,.12),(-1.0,4.3,.34),(-1.10,2.6,.36),.36,GREY)):
            sd='HairRight' if s>0 else 'HairLeft';P.append((leaf(m(a,s),m(b,s),m(c,s),w,(-c[0]*.3-.1 if c[0]<-.5 else .5,.25,s*.9 if c[2]>.6 else .2*s),k,hair,5,.6,.5,.6),lambda P,sd=sd:{sd:step(4.5,3.6,P[:,1]),'Head':1-step(4.5,3.6,P[:,1])}))
    beard=lambda P:{'Head':1-step(3.9,3.5,P[:,1]),'Beard_0':step(3.9,3.5,P[:,1])*(1-step(3.0,2.7,P[:,1])),'Beard_1':step(3.0,2.7,P[:,1])*(1-step(2.2,1.9,P[:,1])),'Beard_2':step(2.2,1.9,P[:,1])}
    for z,y,w,k,x in((-.78,2.75,.34,'b9c8e6',.66),(.78,2.75,.34,'b9c8e6',.66),(-.50,2.05,.38,GREY,.88),(.50,2.05,.38,GREY,.88),(-.22,1.55,.34,WHITE,1.06),(.24,1.70,.34,WHITE,1.06),(0,1.15,.30,WHITE,1.18)):
        P.append((leaf((.74-.25*abs(z),3.74+.10*abs(z),z*.75),(1.20-.25*abs(z),3.0,z*1.25),(x,y,z*.75+.12*np.sign(z)),w,(1,.15,z*.7),k,hair,6,.8,.45,.6),beard))
    # Crown
    back=lambda q:((q[0]-A(.1,4.62,0))@np.array(turn(0,13).to_matrix()).T+A(.0,4.74,0),q[1]);n=14;band=[hoop(.10,.76,.74,4.62,n),hoop(.10,.82,.80,4.66,n),hoop(.10,.84,.82,4.92,n),hoop(.10,.76,.74,4.94,n)];P.append((back(loft(band,lambda i,j:GOLD if i==1 else RICH,gold)),X))
    for i in range(n):
        if i%2:continue
        a=i/n*tau;l=(1.55 if i==0 else (1.12 if i in(2,12) else .82));c=A(.10+.81*cos(a),4.86,.79*sin(a));u=A(cos(a),0,sin(a));v=A(-sin(a),0,cos(a));w=.20;tip=c+u*(.16*l)+A(0,l,0)
        r=[c-v*w-A(0,.05,0),c+u*.10,c+v*w-A(0,.05,0),c-u*.08];P.append((back(loft([r+[r[0]],[tip]*5],lambda i,j:'ffe07a' if j in(0,) else (GOLD if j==1 else RICH),gold)),X))
        P.append((back(blob(c+u*.07-A(0,.07,0),(.10,.11,.10),'7af4ff' if i%4==0 else 'e9473f',tag(GLOW) if i%4==0 else tag(HORN),6,4)),X))
    # Cape: the first station. Heavy folds, a white hem.
    N,M=12,7
    def drape(i,j):
        u=i/N*2-1;v=j/M;f=(.16*v+.05)*(1 if i%2 else -1);w=1.45+2.65*v**.75;return A(-.50-1.75*v**.8+.75*abs(u)**2*v+f,3.05-.15*abs(u)-3.35*v+.55*v*v*abs(u)**3+.12*(i%2)*(v>.99),u*w)
    C=[[drape(i,j) for i in range(N+1)] for j in range(M+1)];ct=tag(FIN,1)
    def hang(P):
        y=P[:,1];r=step(-.5,.5,P[:,2]);a,b,c=step(3.0,2.5,y),step(2.1,1.5,y),step(1.0,.5,y);o={'UpperChest':1-a}
        for n,k in(('L',1-r),('R',r)):o['Cape%s_0'%n]=a*(1-b)*k;o['Cape%s_1'%n]=b*(1-c)*k;o['Cape%s_2'%n]=c*k
        return o
    P.append((loft(C,lambda i,j:PALE if i==M-1 or j in(0,N-1) else (MINT if j%2 else MINT2),ct),hang))
    # Broken water round his waist
    dice=np.random.default_rng(8)
    for i in range(44):
        a=(i+dice.uniform(-.4,.4))/44*tau;k=dice.uniform(.13,.40)*(.7+.3*cos(a*3+1));r=1.18+dice.uniform(0,.42);P.append((move(blob((0,0,0),(k,k*.62,k*1.35),['ffffff','d9f5f8','a5e3ea'][i%3],tag(FIN),6,4),(r*cos(a),dice.uniform(-.04,.10),r*1.14*sin(a)),1,-a+dice.uniform(-.6,.6),dice.uniform(-.3,.3)),'Sea'))
    return P
def grip(rig,pose,staff):
    """Turns the right hand, and nothing else, until the trident points along staff."""
    W=solve(rig,{k:v for k,v in pose.items() if k!='RightHand'});up=W['RightLowerArm'][0];have=(up@pose.get('RightHand',ONE))@Vector((1,0,0));return {**pose,'RightHand':up.inverted()@(have.rotation_difference(Vector(staff).normalized())@(up@pose.get('RightHand',ONE)))}
STAND={'Head':turn(0,20),'Neck':turn(0,6),'RightUpperArm':turn(25,0,28),'RightLowerArm':turn(0,0,0),'LeftUpperArm':turn(0,0,0)}
def aim(rig,pose,arm,elbow,hand,twist=0):
    """Points an arm: where the upper arm and the forearm go, in the world."""
    p=dict(pose)
    for b,to in((arm+'UpperArm',elbow),(arm+'LowerArm',hand)):
        p[b]=ONE;W=solve(rig,p);up=W[rig[b][0]][0];d=(up@(Vector(rig[b][2])-Vector(rig[b][1]))).normalized();p[b]=up.inverted()@d.rotation_difference(Vector(to).normalized())@up
    d=(Vector(rig[arm+'Hand'][2])-Vector(rig[arm+'Hand'][1])).normalized();p[arm+'Hand']=Quaternion(d,np.radians(twist));return p
def stance(pose):
    p=aim(RIG,pose,'Right',(.25,-.75,.75),(.95,.35,.10));p=aim(RIG,p,'Left',(.15,-.05,-1),(.35,.95,-.30),90);return grip(RIG,p,(.05,1,.06))
def clips():
    keep=lambda c:{b:v for b,v in c.items() if b in RIG};L='01-Meshy/';rest=stance(STAND)
    def worn(c,yaw,bend,head=14):
        # The library crouches on two legs. He stands in the sea, so his trunk does less and looks where he strikes.
        c=keep(c)
        for b,k in(('Hips',yaw),('Chest',bend),('UpperChest',bend)):c[b]=[(lambda e:turn(np.degrees(e[1])*yaw,np.degrees(e[2])*k,np.degrees(e[0])*k*.6))(euler(q)) for q in c[b]]
        c['Head']=[q@turn(0,head) for q in c['Head']];return c
    def euler(q):e=q.to_euler('XZY');return e.x,e.y,e.z
    def acted(c,seconds,staff,hold,over=None):
        def f(t):
            p=blend(rest,frame(c,t),float(hold(t)))
            if over:p=over(t,p)
            return grip(RIG,p,staff(t))
        return film(f,seconds)
    up=(.05,1,.06);out={}
    idle,_=library(find('0253'),start=0,end=.56);idle=loop(level(keep(idle)),12);idle=swell(idle,{'Hips':.35,'RightUpperArm':.35,'RightLowerArm':.30,'LeftUpperArm':.8,'LeftLowerArm':.9,'Head':.6,'LeftHand':.6,'RightHand':0.})
    out['idle']=film(lambda t:grip(RIG,{b:rest.get(b,ONE)@q for b,q in {**{b:ONE for b in rest},**frame(idle,t)}.items()},up),5.6,20)
    slam,_=library(find('0127'));slam=worn(slam,.25,.40,32)
    reach=track([(0,0),(.16,0),(.40,0),(.545,1),(.72,1),(.92,0),(1,0)]);high=track([(0,0),(.22,1),(.42,1),(.52,0),(1,0)])
    def strike(t,p):
        a=aim(RIG,p,'Right',(-.15,.62,.80),(.25,.97,.10));p=blend(p,a,float(high(t))*.9)
        a=aim(RIG,p,'Right',(.88,-.20,.36),(.98,-.12,-.10));p=blend(p,a,float(reach(t))*.92);p['Head']=p['Head']@turn(0,22*float(reach(t)));return p
    out['blow']=acted(slam,2.4,track([(0,up),(.26,(.10,1,-.10)),(.42,(-.10,1,-.15)),(.55,(1,-.30,-.12)),(.72,(1,-.36,-.10)),(.95,up),(1,up)]),track([(0,0),(.14,1),(.80,1),(1,0)]),strike)
    call,_=library(find('0125'));call=worn(call,.3,.5,24)
    out['cast']=acted(call,2.2,track([(0,up),(.3,(.25,1,.35)),(.5,(.3,1,.5)),(.72,(-.12,1,.28)),(1,up)]),track([(0,0),(.16,1),(.84,1),(1,0)]))
    hurt,_=library(find('0178'),end=.5);out['hurt']=acted(worn(hurt,.5,1.),.6,track([(0,up),(.5,(-.15,1,.25)),(1,up)]),track([(0,0),(.3,1),(.7,1),(1,0)]))
    fall,_=library(find('0188'),end=.42);out['death']=acted(worn(fall,.5,.8),1.6,track([(0,up),(.5,(.4,.8,.5)),(1,(.3,.2,1))]),track([(0,0),(.35,1),(1,1)]))
    return out
def find(c):
    import glob;return sorted(glob.glob(str(LIBRARY/'01-Meshy/*'/(c+'-*.glb'))))[0]
if __name__=='__main__':
    mesh=bound(RIG,dress(build(),.6,.34));print('TRIS',len(mesh[0]))
    if 'look' in DO:
        s=posed(RIG,mesh,stance(STAND))
        look('F:/ship-work/beasts3_files/god_look.png',[(s,0,48,(0,2.2,0),10.5),(s,35,48,(0,2.2,0),10.5),(s,0,15,(0,2.9,0),8.5)],520,3)
    if 'try' in DO:
        import glob
        shots=[]
        for c in DO[1:]:
            f=glob.glob(str(LIBRARY/'01-Meshy/*'/(c+'-*.glb')))[0];q,w=library(f);n=len(q['Hips'])
            for k in range(8):
                p={b:v[round(k*(n-1)/7)] for b,v in q.items()};shots.append((posed(RIG,mesh,p),0,48,(0,2.2,0),12))
        look('F:/ship-work/beasts3_files/god_try.png',shots,200,8)
    if 'clips' in DO or 'export' in DO:
        C=clips();mesh=bound(RIG,dress(build(),.6,.34)) if 'export' in DO else mesh
        if 'clips' in DO:
            look('F:/ship-work/beasts3_files/god_clips.png',[(posed(RIG,mesh,frame(C[c],k/7)),0,48,(0,2.0,0),13) for c in C for k in range(8)],200,8)
        if 'export' in DO:
            export('rig_seagod',RIG,mesh,C);whole=posed(RIG,mesh,frame(C['idle'],0));save('titan4',(whole[0]*1.,whole[1]),floor=-.35,plain=True)
