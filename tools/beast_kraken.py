"""Kraken. blender -b --factory-startup --python tools/beast_kraken.py -- [look|clips|export]
A crowned dome with angry yellow eyes and a beard of feelers, on eight arms of eight joints each.
Also writes rig_arm, the single arm that guards, lashes and slams (game/abyss47.gd lays it along a curve)."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from wyrm import *
DO=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['look']
INK,INDIGO,VIOLET,LILAC='2f2370','4c3aa6','6a4cc4','8f6be0'
PLUM,ROSE,PINK,PALE='a63f93','d65a9c','f58cb4','ffc2c9'
CYAN='5cf2ff'
BEAR=[36,76,117,156,-156,-117,-76,-36]           # where each arm points, degrees to his right of straight ahead
LONG=[5.5,6.1,6.3,5.3,5.3,6.3,6.1,5.5]
PART=[1.16,1.12,1.07,1.02,.96,.90,.82,.72];PART=[x/sum(PART) for x in PART]
FOOT=(-.10,.42);RIM=.95
ray=lambda b:A(cos(np.radians(b)),0,sin(np.radians(b)))
RIG={'Root':(None,(-.1,0,0),(-.1,.8,0)),'Mantle_0':('Root',(-.1,.5,0),(-.15,2.2,0)),'Mantle_1':('Mantle_0',(-.15,2.2,0),(-1.3,4.6,0)),'EarL':('Mantle_0',(-.1,2.2,-1.4),(-.3,2.5,-2.9)),'EarR':('Mantle_0',(-.1,2.2,1.4),(-.3,2.5,2.9))}
for n,z in(('L',-.75),('M',0),('R',.75)):x=1.5-.35*abs(z);RIG['Beard%s_0'%n]=('Mantle_0',(x-.25,1.25,z),(x+.15,.7,z*1.1));RIG['Beard%s_1'%n]=('Beard%s_0'%n,(x+.15,.7,z*1.1),(x+.3,-.2,z*1.2))
for i,b in enumerate(BEAR):
    p=A(FOOT[0],FOOT[1],0)+ray(b)*RIM
    for k in range(8):q=p+ray(b)*LONG[i]*PART[k];RIG['A%d_%d'%(i,k)]=('A%d_%d'%(i,k-1) if k else 'Root',tuple(p),tuple(q));p=q
step=lambda a,b,x:np.clip((x-a)/(b-a),0,1)**2*(3-2*np.clip((x-a)/(b-a),0,1))
def dome(P):a=step(.2,.9,P[:,1]);b=step(2.3,3.6,P[:,1]);return {'Root':1-a,'Mantle_0':a*(1-b),'Mantle_1':b}
def chain(names,ends):
    """Weights along a limb. ends: how far each joint is from its start."""
    mid=[(ends[k]+ends[k+1])/2 for k in range(len(names))]
    def f(s):t=np.interp(s,mid,range(len(mid)));return {n:np.clip(1-np.abs(t-k),0,1) for k,n in enumerate(names)}
    return f
def limb(L,part=0,n=18,thick=.56,cups=11):
    """One arm along x from 0 to L, back up: three colours on the back, rose below, two rows of cups."""
    r=lambda s:.035+thick*(1-s)**.78*(1+.16*max(0,1-s*9));R=[];hide=tag(HIDE,part)
    for i in range(n+1):
        s=(i/n)**.94;w=r(s);R.append([A(s*L,w*y,w*z) for y,z in((1,0),(.74,.70),(.05,1.04),(-.60,.72),(-.78,0),(-.60,-.72),(.05,-1.04),(.74,-.70),(1,0))])
    R.append([A(L+.04,0,0)]*9);c=[VIOLET,INDIGO,PLUM,PINK,PINK,PLUM,INDIGO,VIOLET];d=[LILAC,VIOLET,PLUM,ROSE,ROSE,PLUM,VIOLET,LILAC];q=[loft(R,lambda i,j:(d if i%3==1 else c)[j],hide)]
    for k in range(cups):
        s=.07+.84*(k/(cups-1))**.92;w=r(s);a=.17*(1-s)**.7+.045
        for z in(-1,1):q.append(blob((s*L,-.70*w,.40*w*z),(a,a*.62,a),PALE,hide,6,3))
    for k in range(5):s=.12+.13*k;q.append(blob((s*L,1.0*r(s),0),(.085-.008*k,.05,.085-.008*k),CYAN,tag(GLOW),5,3))
    return join(q)
def turned(m,b,p):c,s=cos(np.radians(b)),sin(np.radians(b));t=m[0];return np.stack([t[:,:,0]*c-t[:,:,2]*s,t[:,:,1],t[:,:,0]*s+t[:,:,2]*c],-1)+p,m[1]
def build():
    P=[];hide=tag(HIDE)
    rows=[(-.1,1.25,1.28,-.5),(-.08,1.32,1.42,.35),(-.02,1.30,1.54,1.0),(.0,1.28,1.66,1.65),(-.10,1.36,1.84,2.25),(-.36,1.46,1.94,2.85),(-.72,1.40,1.78,3.42),(-1.06,1.10,1.38,3.92),(-1.32,.62,.76,4.28),(-1.48,.08,.08,4.5)];n=14
    hoop=lambda c,a,b,y:[A(c+a*cos(k/n*tau),y-.10*(k%2)*(y>1.9),b*sin(k/n*tau)) for k in range(n+1)]
    def coat(i,j):
        k=min(j,n-1-j)
        if i<2:return PLUM if j%2 else INDIGO
        if i<4:return INDIGO if k<3 else INK
        return [VIOLET,INDIGO,LILAC,INDIGO,VIOLET,INK,INK][k] if i%2 else [VIOLET,INDIGO,VIOLET,INDIGO,INDIGO,INK,INK][k]
    P.append((loft([hoop(*r) for r in rows],coat,hide),dome))
    def skinat(a,y):
        """The point of the dome at a bearing and height."""
        Y=[r[3] for r in rows];c,rx,rz=(np.interp(y,Y,[r[k] for r in rows]) for k in range(3));return A(c+rx*cos(np.radians(a)),y,rz*sin(np.radians(a)))
    lit=(PINK,ROSE,PLUM)
    # Lights down the brow
    for k,y in enumerate((2.85,3.22,3.58,3.90)):P.append((blob(skinat(0,y)+A(.03,0,0),(.10,.17-.015*k,.17-.015*k),CYAN,tag(GLOW),7,5),dome))
    # The crown: spikes in the middle, at the temples and down the back
    for a,y,l,w,part in((0,4.2,1.35,.27,0),(36,3.70,1.45,.29,0),(72,3.35,1.35,.29,0),(112,3.6,1.2,.27,0),(180,3.9,1.1,.26,0),(20,4.02,.75,.17,0),(150,3.3,1.0,.26,0)):
        for s in((1,-1) if a not in(0,180) else (1,)):
            b=skinat(a*s,y);o=unit(b-A(-.8,y-.9,0));P.append((shard(b-o*.22,b+o*l+A(-.12,.18*l,0),w,(1,.4,.1*s),lit,hide,.8,.24),dome))
    for s in(-1,1):
        # Ears: three long spikes a side, a broad silhouette from above
        for k,(y,l,w,up,back) in enumerate(((2.75,1.55,.30,.62,-.30),(2.15,1.75,.32,.22,-.18),(1.60,1.15,.25,-.10,.02))):
            b=skinat(80*s,y);d=unit(A(back,up,s));P.append((shard(b-d*.30,b+d*l,w,(.8,.7,0),lit if k!=1 else (LILAC,VIOLET,INDIGO),hide,.7,.26),'EarR' if s>0 else 'EarL'))
    # Eyes: the right one is the second station
    face=type('F',(),{'browcol':(LILAC,VIOLET)})();brow=[[(1.34,2.02,.02),(1.02,2.52,.06),(.95,2.10,.20)],[(1.66,2.12,.36),(1.32,2.62,.52),(1.20,2.20,.62)],[(1.44,2.44,1.00),(1.06,3.00,1.22),(.90,2.46,1.24)],[(.82,2.78,1.66),(.62,3.20,1.82),(.55,2.76,1.74)]]
    E=Wyrm.eyes(face,(1.20,1.86,.76),(.80,.48,.34),.37,'ffd21f','ff9a14',INK,brow)
    for k,(m,_) in enumerate(E):
        right=k>=len(E)//2;st=m[1][:,3]//24
        if right:m[1][:,3]=np.where(st==EYE,tag(EYE,2),np.where(st==MOUTH,tag(MOUTH,2),m[1][:,3]))
        P.append((m,'Mantle_0'))
    P.append((shard((1.48,1.95,0),(1.02,2.98,0),.19,(1,.4,0),(PINK,ROSE,PLUM),hide,.7,.35),'Mantle_0'))
    # Beak, the third station
    beak=lambda a,b,c,w,col:loft([[A(*a)+A(0,y*w,z*w) for y,z in((.7,0),(.1,.8),(-.6,.35),(-.6,-.35),(.1,-.8),(.7,0))],[A(*b)+A(0,y*w*.7,z*w*.7) for y,z in((.7,0),(.1,.8),(-.6,.35),(-.6,-.35),(.1,-.8),(.7,0))],[A(*c)]*6],lambda i,j:col[j%2],tag(HORN,3))
    P.append((beak((1.20,1.12,0),(1.86,1.06,0),(2.16,.44,0),.42,('ffd98a','d99a3e')),'Mantle_0'))
    # A beard of feelers
    def hang(z):
        n='L' if z<-.35 else ('R' if z>.35 else 'M');return lambda P:{'Mantle_0':1-step(1.35,1.0,P[:,1]),'Beard%s_0'%n:step(1.35,1.0,P[:,1])*(1-step(.75,.40,P[:,1])),'Beard%s_1'%n:step(.75,.40,P[:,1])}
    for row,(zs,L,w,x0) in enumerate((((-1.20,-.80,-.42,.42,.80,1.20),1.45,.27,1.12),((-1.02,-.60,-.26,.26,.60,1.02),1.05,.24,1.26))):
        for k,z in enumerate(zs):
            x=x0-.30*abs(z)**1.6;l=L*(1.12-.18*abs(z))*(1.1 if k%2 else .94);P.append((leaf((x-.05,1.42-.06*row,z*.92),(x+.62,.98-.10*row,z*1.16),(x+.50,1.30-l,z*1.34),w,(1,.55,.3*z),[[ROSE,PLUM],[PINK,ROSE]][row][k%2],hide,5,.55,.34,.75),hang(z)))
    # Arms. Numbers 1 and 6 are the first station.
    for i,b in enumerate(BEAR):
        ends=np.concatenate([[0],np.cumsum(PART)])*LONG[i];o=A(FOOT[0],FOOT[1],0)+ray(b)*RIM;f=chain(['A%d_%d'%(i,k) for k in range(8)],ends);P.append((turned(limb(LONG[i],1 if i in(1,6) else 0),b,o),lambda P,f=f,o=o,b=b:f((P-o)@ray(b))))
    return P
# --- poses ---------------------------------------------------------------------
# An arm is four slopes (degrees above level) and four swings (degrees to his right), at the foot, one third, two thirds, the tip.
def arm(i,slope,swing,roll=0):
    o={};up=ONE;b=BEAR[i];s=1 if i<4 else -1;ax=ray(b)
    for k in range(8):
        u=k/7*3;S=float(np.interp(u,range(4),slope));L=float(np.interp(u,range(4),swing))*s;q=turn(-(b+L))@turn(0,S)@turn(b)@Quaternion(Vector(ax),np.radians(roll*s*k/7));o['A%d_%d'%(i,k)]=up.inverted()@q;up=q
    return o
def key(arms,mantle=(0,0),root=(0,0,0),way=(0,0,0),ears=0,beard=0,top=(0,0)):
    """arms: for the four pairs from front to back (slope, swing)."""
    return {'arms':np.array([arms[min(i,7-i)] for i in range(8)],float).ravel(),'mantle':mantle,'root':root,'way':way,'ears':[ears],'beard':[beard],'top':top}
def pose(d):
    a=np.array(d['arms']).reshape(8,2,4);p={}
    for i in range(8):p.update(arm(i,a[i,0],a[i,1]))
    p['Root']=turn(*d['root'])
    # The arms stand on the sea floor, not on him: he leans, they do not.
    for i in range(8):p['A%d_0'%i]=p['Root'].inverted()@p['A%d_0'%i]
    p['Mantle_0']=turn(d['mantle'][0],d['mantle'][1]);p['Mantle_1']=turn(d['top'][0],d['top'][1]);e=float(d['ears'][0]);p['EarL']=turn(-e,0,-e*.5);p['EarR']=turn(e,0,e*.5)
    for n in 'LMR':p['Beard%s_0'%n]=turn(0,float(d['beard'][0]));p['Beard%s_1'%n]=turn(0,float(d['beard'][0])*.7)
    return p
REST=key([((-10,-4,8,120),(0,6,14,10)),((36,66,34,-150),(-6,4,14,20)),((52,84,120,250),(4,4,0,-10)),((8,26,70,190),(0,-8,-14,-10))],mantle=(0,4))
UP=key([((58,88,70,0),(30,34,30,26)),((54,82,60,-20),(8,6,2,0)),((40,64,40,-60),(6,8,10,12)),((4,10,40,150),(6,0,-8,-8))],mantle=(0,12),way=(-.45,.45,0),root=(0,8,0),ears=14,beard=16,top=(0,10))
# His reach in every blow stays within the marks the boss script lays: about 4.7 ahead, 5 to the sides (F:/ship-work/foes_files/kreach.py).
HIT=key([((34,-16,-30,62),(-14,-10,-2,0)),((40,-10,-34,58),(-30,-36,-26,-14)),((40,70,96,190),(4,4,0,-10)),((10,30,72,170),(2,-6,-10,-10))],mantle=(0,-8),way=(.05,-.25,0),root=(0,-9,0),ears=-10,beard=-12,top=(0,-10))
COIL=key([((-4,10,24,40),(40,100,160,220)),((6,16,30,44),(30,90,150,210)),((6,16,28,40),(30,90,150,210)),((0,12,24,40),(30,90,150,210))],mantle=(0,-6),way=(0,-.55,0),ears=-18,beard=-10,top=(0,-6))
# The clock-wise wrap: every arm turns the same way round him.
for i in range(4,8):COIL['arms'].reshape(8,2,4)[i,1]*=-1
OPEN=key([((16,40,78,170),(22,26,26,20)),((44,70,74,60),(0,2,6,10)),((58,84,90,70),(0,0,0,0)),((30,50,80,130),(0,-4,-8,-8))],mantle=(0,16),way=(-.2,.55,0),root=(0,6,0),ears=20,beard=30,top=(0,8))
AHEAD,ASIDE=4.45,4.80
def within(arms,way):
    """An arm that would reach past the marks on the water arches its back until its tip comes home."""
    for i in range(8):
        b=BEAR[i];side=1 if i<4 else -1;u=np.arange(8)/7*3;L=np.interp(u,range(4),arms[i,1])*side;l=LONG[i]*np.array(PART)
        def far(k):
            S=np.radians(np.interp(u,range(4),arms[i,0]+k*A(1,.35,-1,-.6)));o=A(FOOT[0]+way[0],FOOT[1],0)+ray(b)*RIM;q=o+np.cumsum([ray(b+L[j])*l[j]*cos(S[j]) for j in range(8)],0);return max((q[:,0]-AHEAD).max(),(abs(q[:,2])-ASIDE).max())
        if far(0)<=0:continue
        lo,hi=0.,60.
        for _ in range(12):
            m=(lo+hi)/2
            if far(m)>0:lo=m
            else:hi=m
        arms[i,0]+=hi*A(1,.35,-1,-.6)
    return arms
def act(keys,seconds,wave=.05,near=False):
    """keys: [(0..1, key)]. The arms come one after the other, and every arm from its foot to its tip."""
    T=[t for t,_ in keys];n=round(seconds*FPS)+1;F={k:glide([(t,np.array(v[k],float)) for t,v in keys]) for k in keys[0][1]};C={};way=[];order=[0,.35,.7,.2,.9,.55,.15,.3]
    for i in range(n):
        t=i/(n-1);d={k:f(t) for k,f in F.items()};e=max(0,min(1,(t-.86)/.14));now=d['arms'].reshape(8,2,4)
        if wave:
            a=now.copy()
            for m in range(8):
                for c in range(4):a[m,:,c]=F['arms'](max(0,t-wave*(.45*order[m]+.55*c/3))).reshape(8,2,4)[m,:,c]
            now=a*(1-e)+now*e
        d['arms']=within(now.copy(),d['way']) if near else now
        for b,q in pose(d).items():C.setdefault(b,[]).append(q)
        way.append(Vector(d['way']))
    for q in C.values():
        for i in range(1,n):
            if q[i].dot(q[i-1])<0:q[i]=-q[i]
    return C,way
def clips():
    # The Kraken of the library walks on tentacles: one step moves root, middle and tip of an arm a quarter beat apart.
    # Those three curves, slowed to a swell, work every arm here, each arm at its own moment of the step.
    f='02-Tripo/octopod/walk--boss_kraken.glb';root,mid,tip=(beat_of(f,'tripo::0_Right_Limb_%d'%k,1/3) for k in range(3));side=beat_of(f,'tripo::0_Left_Limb_2',1/3);n=96;base=REST['arms'].reshape(8,2,4);C={};way=[]
    LAG=[0,.37,.68,.18,.55,.90,.27,.62]
    for i in range(n+1):
        t=i/n;d={**REST};a=base.copy()
        for m in range(8):
            u=t+LAG[m];k=.55 if m in(0,7) else 1.;a[m,0]+=A(7*root(u),15*mid(u-.04),20*mid(u-.14)+8*tip(u),34*tip(u-.10)+16*mid(u-.3))*k;a[m,1]+=A(5*side(u),9*side(u-.10),15*side(u-.22),22*side(u-.34))
        b=lambda x:float(sin(tau*(t-x)));d['arms']=a.ravel();d['mantle']=(2.5*b(.1),4+1.8*b(.3));d['top']=(3.5*b(.22),3*b(.45));d['ears']=[6*b(.4)];d['beard']=[7*b(.35)];d['way']=(.05*b(.2),.10*b(0),0)
        for k,q in pose(d).items():C.setdefault(k,[]).append(q)
        way.append(Vector(d['way']))
    o={'idle':(C,way)}
    def like(k,**v):return {**k,**{a:np.array(b,float) for a,b in v.items()}}
    first=pose({**REST,'arms':base.ravel()})
    gather=like(UP,way=(-.60,.55,0),mantle=(0,15),root=(0,10,0),ears=[20],beard=[22])
    after=like(HIT,way=(.10,-.38,0),root=(0,-12,0),beard=[-18],top=(0,-14));back=like(REST,way=(.15,-.05,0),mantle=(0,2),root=(0,-2,0))
    o['blow']=act([(0,REST),(.28,UP),(.42,gather),(.55,HIT),(.65,after),(.84,back),(1,REST)],2.4,.03,True)
    # Whirlpool and ink: he draws himself together like a fist, then throws every arm open.
    fist=key([((30,70,130,230),(20,40,50,50)),((30,66,120,220),(20,40,50,50)),((30,66,120,220),(20,40,50,50)),((24,60,120,220),(20,40,50,50))],mantle=(0,-10),way=(-.1,-.75,0),root=(0,-5,0),ears=-22,beard=-16,top=(0,-10))
    burst=key([((30,38,48,80),(-6,-8,-10,-8)),((40,48,58,80),(-6,-10,-12,-10)),((40,52,62,70),(-6,-10,-10,-8)),((24,34,46,80),(-6,-8,-10,-8))],mantle=(0,16),way=(0,.55,0),root=(0,6,0),ears=26,beard=34,top=(0,14))
    o['cast']=act([(0,REST),(.30,like(fist,way=(-.1,-.6,0))),(.42,fist),(.54,burst),(.66,like(burst,way=(.1,.40,0),top=(0,6))),(.84,like(REST,way=(0,.1,0))),(1,REST)],2.6,.03,True)
    roar=lambda y,h:like(OPEN,mantle=(y,16+h),top=(y,8-h))
    o['breath']=act([(0,roar(0,0)),(.25,roar(7,3)),(.5,roar(0,0)),(.75,roar(-7,3)),(1,roar(0,0))],1.6,0)
    o['coil']=act([(0,COIL),(1,COIL)],.1,0)
    o['hurt']=act([(0,like(OPEN,mantle=(14,14),root=(10,12,-16),way=(-.5,.1,.2)))]*1+[(1,like(OPEN,mantle=(14,14),root=(10,12,-16),way=(-.5,.1,.2)))],.1,0)
    slack=key([((-10,-22,-24,-18),(10,24,40,60)),((4,-20,-34,-50),(4,20,40,60)),((20,-10,-40,-70),(6,20,30,40)),((-4,-16,-26,-30),(4,10,20,30))],mantle=(-16,-22),way=(.1,-1.1,.3),root=(-14,-8,26),ears=-20,beard=-14,top=(-12,-20))
    o['death']=act([(0,REST),(.28,like(OPEN,mantle=(8,26),root=(8,14,-10),way=(-.4,.7,-.1),top=(6,16))),(.66,like(slack,way=(0,-.5,.2),root=(-10,0,16))),(1,slack)],1.6,.06);return o
# --- the single arm ------------------------------------------------------------
def single():
    """Ten loose joints along x, 5 metres. The game lays them along a curve, so they are not chained."""
    n=10;L=5.;R={'J%d'%k:(None,(k*L/n,0,0),((k+1)*L/n,0,0)) for k in range(n)};f=chain(list(R),[k*L/n for k in range(n+1)]);return R,bound(R,dress([(limb(L,0,16,.50,10),lambda P:f(P[:,0]))],.4,.25))
if __name__=='__main__':
    parts=build();arms=dress(parts,.55,.30);mesh=bound(RIG,arms);print('TRIS',len(mesh[0]),'BONES',len(RIG));F='F:/ship-work/foes_files/';at=lambda k:posed(RIG,mesh,pose(k),k['way'])
    if 'look' in DO:
        cam=lambda m,yaw=0,w=14,aim=(0,.8,0):(m,yaw,48,aim,w);r=at(REST)
        look(F+'kraken_look.png',[cam(r,-8),cam(r,60),(r,-14,48,(.4,2.0,0),7.5),(r,-25,12,(.4,1.8,0),9),cam(at(UP),-8),cam(at(HIT),-8),cam(at(COIL),-8),cam(at(OPEN),-8)],400,4)
    if 'clips' in DO or 'export' in DO:
        C=clips()
        if 'clips' in DO:look(F+'kraken_clips.png',[(posed(RIG,mesh,frame(C[c][0],k/7),C[c][1][round(k/7*(len(C[c][1])-1))]),-8,48,(0,.8,0),15) for c in C if c not in('coil','hurt') for k in range(8)],200,8)
        if 'export' in DO:
            export('rig_kraken',RIG,mesh,C);save('titan1',at(REST),floor=-.35,plain=True);R,m=single();export('rig_arm',R,m,{'still':{'J0':[ONE,ONE]}})
