"""Phoenix. blender -b --factory-startup --python tools/beast_phoenix.py -- [look|top|clips|export]
One bird: a red and gold body, an angry head with a golden beak and a crown of flames, two wings of three layers of
feathers on shoulder, elbow and wrist, and a tail of five long flames. The egg of her second life is in the same file.
Wing beat and nod: curves of 07-Runavelle-Unity/enemy_beast_dire_eagle__Fly. Poses and blows are made here."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from wyrm import *
DO=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['look']
WINE,CRIMSON,RED,FLAME,ORANGE,AMBER,GOLD,CREAM='5e0f1c','9c1a20','d8301c','f2551c','ff7f22','ffa62e','ffcf45','fff0b8'
INK='2a0a12'
# --- skeleton: shoulder, elbow, wrist, tip of the right wing
SH,EL,WR,TI=A(.50,2.35,.50),A(-.05,2.70,1.75),A(.75,3.00,2.85),A(.35,3.28,4.05)
z_=lambda p:(p[0],p[1],-p[2])
RIG={'Root':(None,(0,1.6,0),(0,2.2,0)),'Bird':('Root',(0,1.9,0),(0,2.5,0)),'Body':('Bird',(-.2,1.9,0),(.5,2.3,0)),
    'Neck_0':('Body',(.75,2.45,0),(1.05,2.85,0)),'Neck_1':('Neck_0',(1.05,2.85,0),(1.25,3.25,0)),'Head':('Neck_1',(1.25,3.25,0),(2.0,3.3,0)),'Jaw':('Head',(1.55,3.12,0),(2.2,3.0,0)),'Crest':('Head',(1.05,3.60,0),(.5,4.4,0))}
for n,f in(('L',z_),('R',tuple)):
    for k,(a,b) in enumerate(((SH,EL),(EL,WR),(WR,TI))):RIG['Wing%s_%d'%(n,k)]=('Wing%s_%d'%(n,k-1) if k else 'Body',tuple(f(a)),tuple(f(b)))
    RIG['Leg'+n]=('Body',tuple(f(A(.1,1.65,.42))),tuple(f(A(-.3,1.0,.5))))
RIG['Tail']=('Body',(-1.05,1.75,0),(-1.5,1.7,0))
FAN=[-40,-20,0,20,40];LONG=[3.3,3.8,4.1,3.8,3.3]
for i,a in enumerate(FAN):
    d=A(-cos(np.radians(a)),.02,sin(np.radians(a)));o=A(-1.35,1.75,0)+d*.1
    for k in range(3):p=o+d*LONG[i]*k/3;RIG['T%d_%d'%(i,k)]=('T%d_%d'%(i,k-1) if k else 'Tail',tuple(p),tuple(p+d*LONG[i]/3))
RIG['EggLow']=('Root',(0,1.0,0),(0,1.6,0));RIG['EggTop']=('EggLow',(-.9,1.75,0),(0,1.9,0))
step=lambda a,b,x:np.clip((x-a)/(b-a),0,1)**2*(3-2*np.clip((x-a)/(b-a),0,1))
SHELL=('EggLow','EggTop')
def build():
    P=[];hide,fire=tag(HIDE),tag(FIRE)
    # Body: a deep chest, slim waist. Back wine and red, breast orange with golden plates
    body=[(-1.55,1.72,.10,.12),(-1.20,1.76,.34,.36),(-.60,1.88,.60,.62),(.05,2.08,.78,.80),(.60,2.36,.72,.74),(.95,2.72,.50,.52),(1.15,3.05,.38,.40),(1.28,3.30,.34,.36)];n=10
    def coat(i,j):
        k=min(j,n-1-j);return [CRIMSON if i%2 else RED,RED if i%2 else CRIMSON,FLAME if i%2 else RED,ORANGE if i%2 else FLAME,AMBER if i%2 else ORANGE][k]
    def trunk(Q):
        s=Q[:,0]*.75+(Q[:,1]-2.)*.66;a,b=step(.45,.85,s),step(.95,1.35,s);return {'Body':1-a,'Neck_0':a*(1-b),'Neck_1':b}
    P.append((hull(body,n,coat,hide),trunk))
    # Breast plates: three rows of golden scales, the ember of her heart between them (second station)
    for r,(x,y,m,l) in enumerate(((.98,2.02,3,.50),(.72,1.66,3,.50),(.30,1.44,2,.46))):
        for k in range(m):
            z=(k-(m-1)/2)*.40;P.append((shard((x-.04*abs(z)+.03,y+.24,z*.8),(x-.18-.1*abs(z),y-l*.72,z*1.05),.20,(1,.1,.5*z),(GOLD,AMBER,ORANGE),hide,.35,.4),'Body'))
    P.append((blob((1.20,2.30,0),(.14,.22,.19),'fff6c8',tag(GLOW,2),6,5),'Body'))
    for a in range(6):d=A(.12,cos(a/6*tau),sin(a/6*tau));P.append((shard(A(1.13,2.30,0)+d*.20,A(1.05,2.30,0)+d*.46,.11,(1,0,0),(GOLD,AMBER,ORANGE),tag(HORN,2),.4),'Body'))
    # A ruff of flames where the neck leaves the shoulders
    for k in range(9):
        a=(k-4)/4*2.3;d=A(-.62,cos(a)*.55,sin(a)*1.0);b=A(.72,2.62+.34*cos(a),.50*sin(a));P.append((shard(b,b+unit(d)*(.95 if k%2==0 else .70),.20,(.3,1,0),(GOLD,ORANGE,RED) if k%2 else (AMBER,FLAME,CRIMSON),fire,.35),'Neck_0'))
    # Head: wedge skull, brow, hooked beak. Built looking along x, then put on the neck with its face turned up.
    H=lambda m:put(m,(1.18,3.50,0),0,17,0,1.22)
    ring=lambda x,t,b,w,c:[A(x,t,0),A(x,t*.86,w*.55),A(x,c,w),A(x,b*.55,w*.82),A(x,b,w*.35),A(x,b,-w*.35),A(x,b*.55,-w*.82),A(x,c,-w),A(x,t*.86,-w*.55),A(x,t,0)]
    skull=[ring(-.42,.30,-.25,.34,.05),ring(-.15,.50,-.40,.58,.08),ring(.25,.52,-.42,.66,.06),ring(.62,.40,-.36,.54,.02),ring(.86,.24,-.26,.34,.0)]
    P.append((H(loft([[A(-.5,0,0)]*10]+skull+[[A(.9,0,0)]*10],lambda i,j:[RED,FLAME,ORANGE,AMBER,AMBER,AMBER,ORANGE,FLAME,RED][j] if i%2 else [FLAME,RED,ORANGE,ORANGE,AMBER,ORANGE,ORANGE,RED,FLAME][j],hide)),'Head'))
    beak=lambda x,t,b,w:[A(x,t,0),A(x,t*.55+b*.45,w),A(x,b,w*.72),A(x,b,-w*.72),A(x,t*.55+b*.45,-w),A(x,t,0)]
    P.append((H(loft([beak(.70,.33,-.10,.36),beak(1.0,.31,-.12,.29),beak(1.32,.20,-.16,.19),beak(1.56,.02,-.24,.09),[A(1.60,-.40,0)]*6],lambda i,j:[CREAM,GOLD,AMBER,GOLD,CREAM][j] if i else [GOLD,AMBER,ORANGE,AMBER,GOLD][j],tag(HORN))),'Head'))
    P.append((H(loft([beak(.52,-.14,-.34,.33),beak(.95,-.15,-.34,.24),beak(1.25,-.17,-.28,.12),[A(1.40,-.20,0)]*6],lambda i,j:[INK,AMBER,ORANGE,AMBER,INK][j],tag(HORN))),'Jaw'))
    P.append((H(shard((.60,-.16,0),(1.15,-.13,0),.14,(0,1,0),(CRIMSON,WINE,WINE),tag(MOUTH),.4)),'Jaw'))
    face=type('F',(),{'browcol':(GOLD,ORANGE)})();brow=[[(.84,.28,.09),(.66,.52,.10),(.60,.36,.24)],[(.76,.38,.34),(.42,.66,.40),(.46,.42,.60)],[(.36,.52,.68),(-.10,.84,.84),(.08,.44,.82)]]
    for m,b in Wyrm.eyes(face,(.60,.20,.44),(.78,.42,.52),.215,'ffe23a','ffb01c',INK,brow):P.append((H(m),b))
    # Crown: seven tongues of flame
    for k,(a,l,w) in enumerate(((0,1.55,.24),(20,1.15,.19),(-20,1.15,.19),(40,1.20,.20),(-40,1.20,.20),(62,.80,.17),(-62,.80,.17))):
        s=np.radians(a);o=A(-.02-.10*abs(s),.44*cos(s)+.04,.46*sin(s));d=unit(A(-.62,.95*cos(s),1.05*sin(s)));P.append((H(shard(o,o+d*l,w,(1,.35,0),(CREAM,GOLD,AMBER) if k==0 else ((GOLD,AMBER,ORANGE) if k<3 else (AMBER,FLAME,RED)),fire,.55,.30)),'Crest'))
    for s in(-1,1):
        for y,l in((.02,.62),(-.24,.46)):P.append((H(shard((.05,y,.56*s),(-.55,y+.10,(.60+l*.62)*s),.15,(1,.5,0),(GOLD,ORANGE,RED),fire,.5)),'Head'))
    # Wings. Everything for the right one, then mirrored.
    joints=np.array([SH,EL,WR,TI]);ends=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(joints,axis=0),axis=1))])
    on=lambda s:A(*[np.interp(s,ends,joints[:,k]) for k in range(3)])
    def grip(s):
        """Weights of a place s metres out along the arm."""
        a,b=step(ends[1]-.30,ends[1]+.30,s),step(ends[2]-.30,ends[2]+.30,s);b2=b;return [(1-a),a*(1-b2),a*b2]
    for side,name in((1,'R'),(-1,'L')):
        st=1 if side<0 else 0;m_=lambda m,side=side:m if side>0 else mirror(m);hang=lambda s,name=name:{'Wing%s_%d'%(name,k):float(w) for k,w in enumerate(grip(s))}
        def along(Q,side=side,name=name):
            q=Q*A(1,1,side);s=np.array([min((np.linalg.norm(p-on(x)),x) for x in np.linspace(0,ends[-1],40))[1] for p in q]);w=[grip(x) for x in s];return {'Wing%s_%d'%(name,k):np.array([x[k] for x in w]) for k in range(3)}
        feathers=[]
        def add(s,ang,l,w,lift,cols,t,drop=.10,bend=.12):
            o=on(s)+A(0,lift,0);r=np.radians(ang);d=A(-sin(r),-drop,cos(r));mid=o+d*l*.5+A(.10*l*cos(r),bend*l,.05*l);P.append((m_(plume(o,mid,o+d*l,[(0,w*.45),(.30,w*.92),(.62,w),(.80,w*.78),(1,.01)],(0,1,0),lambda i,j:cols[min(i,3)][j],t)),hang(s)))
        W_=ends[2];E_=ends[1];T_=ends[3]
        long_=[(CRIMSON,RED),(RED,FLAME),(FLAME,ORANGE),(GOLD,CREAM)];mid_=[(WINE,CRIMSON),(CRIMSON,RED),(CRIMSON,RED),(FLAME,ORANGE)];low_=[(RED,FLAME),(FLAME,ORANGE),(ORANGE,AMBER),(AMBER,GOLD)]
        # Long feathers: seven fingers at the wrist, then the trailing edge to the body
        for k in range(7):u=k/6;add(W_+(T_-W_)*(1-u)*.92+.05,4+u*64,2.15+.55*sin(u*2.4),.30,-.03*k,long_,tag(FIRE,st),.02+.05*u)
        for k in range(5):u=k/4;add(E_+(W_-E_)*(1-u)*.92+.02,74+u*14,2.75-.25*u,.34,-.20-.02*k,long_,tag(FIRE,0),.10)
        for k in range(3):u=k/2;add(E_*(1-u)*.9+.12,90+u*10,2.35-.25*u,.34,-.30,long_,tag(FIRE,0),.14)
        # Second layer, half as long, and the small ones under the edge
        for k in range(5):u=k/4;add(W_+(T_-W_)*(1-u)*.80+.05,18+u*52,1.35,.29,.10-.01*k,mid_,tag(FIRE,st),.02)
        for k in range(7):u=k/6;add(.15+(W_-.15)*(1-u)*.96,74+u*24,1.60-.15*u,.34,.04,mid_,tag(FIRE,0),.06)
        for k in range(8):u=k/7;add(.10+(T_-.4)*(1-u),40+u*55,.72,.27,.17,low_,tag(FIRE,0),.0,.22)
        # The arm itself and its golden edge
        ring_=lambda s,h,w:[on(s)+A(w*cos(a),h*sin(a),0) for a in np.linspace(0,tau,7)]
        P.append((m_(loft([ring_(s,h,w) for s,h,w in((0,.34,.42),(E_*.5,.27,.32),(E_,.23,.27),((E_+W_)/2,.19,.23),(W_,.19,.23),((W_+T_)/2,.10,.14),(T_,.02,.03))],lambda i,j:[AMBER,RED,CRIMSON,CRIMSON,WINE,ORANGE][j] if i%2 else [GOLD,FLAME,RED,CRIMSON,WINE,AMBER][j],hide)),along))
        for k in range(9):
            s=.25+(T_-.5)*k/8;o=on(s)+A(.14,.10,0);t=on(min(T_,s+.75))+A(.38-.03*k,.16,.10);P.append((m_(shard(o,t,.15,(.5,1,0),(CREAM,GOLD,AMBER),tag(HORN),.5,.35)),hang(s)))
        # Leg: thigh of feathers, gold shank, three claws
        L=lambda m:m_(m);leg='Leg'+name
        P.append((L(hull([(.15,1.75,.05,.05),(.08,1.55,.30,.24),(-.16,1.22,.18,.15),(-.24,1.08,.06,.06)],6,lambda i,j:[RED,CRIMSON,ORANGE][(i+j)%3],hide)),leg));i=len(P)-1;P[i]=((P[i][0][0]+A(0,0,.42*side),P[i][0][1]),leg)
        P.append((L(rod((-.22,1.16,.42),(.0,.74,.46),.075,.065,AMBER,tag(HORN),6)),leg))
        for a in(-34,0,34):r=np.radians(a);P.append((L(horn((-.0,.76,.46),(.22*cos(r),.80,.46+.24*sin(r)),(.44*cos(r),.52,.46+.42*sin(r)),.085,GOLD,tag(HORN),5,3)),leg))
    # Tail: five long flames and short ones between them
    def tongue(o,d,l,w,cols,t,wave=1):
        """A flame: its edge bulges and narrows, so it licks."""
        u=A(0,1,0);s=unit(np.cross(d,u));R=[]
        for k,(x,a,y) in enumerate(((0,.35,0),(.14,.80,.03),(.30,1.0,-.03),(.44,.72,.05),(.58,.95,-.04),(.72,.60,.05),(.86,.42,-.03),(1,.01,.0))):
            c=o+d*l*x+s*y*wave*l*.5;g=w*a;R.append([c+s*g,c+s*g*.45+u*g*.16,c+u*g*.30,c-s*g*.45+u*g*.16,c-s*g])
        return loft(R,lambda i,j:cols[min(i//2,3)][min(j,3-j)],t)
    hot=[(WINE,CRIMSON),(CRIMSON,FLAME),(RED,ORANGE),(AMBER,GOLD)];dim=[(WINE,WINE),(WINE,CRIMSON),(CRIMSON,RED),(FLAME,ORANGE)]
    for i,a in enumerate(FAN):
        r=np.radians(a);d=A(-cos(r),.02,sin(r));o=A(-1.35,1.75,0)+d*.1;l=LONG[i];J=[l/3,2*l/3]
        def soft(Q,o=o,d=d,l=l,i=i):t=(Q-o)@d;a,b=step(l/3-.35,l/3+.35,t),step(2*l/3-.35,2*l/3+.35,t);return {'T%d_0'%i:1-a,'T%d_1'%i:a*(1-b),'T%d_2'%i:b}
        P.append((tongue(o+A(0,-.06*abs(i-2),0),d,l,.50,hot,fire,1 if i%2 else -1),soft))
    for i,a in enumerate((-52,-30,-10,10,30,52)):
        r=np.radians(a);d=unit(A(-cos(r),-.05,sin(r)));P.append((tongue(A(-1.15,1.66,0),d,2.1 if abs(a)<50 else 1.7,.34,dim,fire),'Tail'))
    for a in(-38,-13,13,38):r=np.radians(a);d=unit(A(-cos(r),.10,sin(r)));P.append((shard(A(-.85,1.98,.25*sin(r)),A(-.85,1.98,0)+d*1.25,.27,(.2,1,0),(GOLD,ORANGE,RED),fire,.3,.4),'Tail'))
    # The egg: dark shell with golden plates, hot seams between them, a zigzag where it will open, a nest of flames
    rows=[(0,.02),(.10,.55),(.42,.98),(.85,1.16),(1.25,1.10),(1.62,.88),(1.92,.55),(2.12,.02)];n=10
    def egg(a,b,zig):
        R=[]
        for q,(y,r) in enumerate(rows[a:b]):
            edge=(zig=='top' and q==b-a-1) or (zig=='low' and q==0);R.append([A(r*cos(k/n*tau),y+.55+(.16*(1 if k%2 else -1) if edge else 0),r*sin(k/n*tau)) for k in range(n+1)])
        return loft(R,lambda i,j:([CRIMSON,RED,WINE][(i+2*j)%3] if (i+j)%4 else GOLD,tag(HIDE)))
    P.append((egg(0,5,'top'),'EggLow'));P.append((egg(4,8,'low'),'EggTop'))
    for y,r,b in((1.02,1.10,'EggLow'),(1.80,1.11,'EggLow'),(2.17,.90,'EggTop')):
        for k in range(5):a=(k+.25*y)/5*tau;e=a+.50;f=lambda q,h:A(r*1.03*cos(q),y+h,r*1.03*sin(q));P.append((loft([[f(a,-.10),f(a,-.05)],[f((a+e)/2,.13),f((a+e)/2,.20)],[f(e,-.05),f(e,.0)]],lambda i,j:'ffd95a',tag(GLOW)),b))
    for k in range(11):
        a=k/11*tau;d=A(cos(a),0,sin(a));l=1.25 if k%2 else .9;P.append((shard(d*.95+A(0,.30,0),d*1.5+A(0,.30+l,0),.34,tuple(d+A(0,.3,0)),(GOLD,ORANGE,RED) if k%2 else (AMBER,FLAME,CRIMSON),fire,.4,.35),'EggLow'))
    return P
# --- poses. flap: how far up shoulder, elbow and wrist are; sweep: how far forward; twist: front edge up -------------
K=dict(flap=(6,4,6),sweep=(0,0,0),twist=(0,),uneven=(0,),body=(0,0,0),neck=(0,0),head=(0,0,0),jaw=(3,),crest=(0,),legs=(0,),tail=(0,6),curl=(0,),spread=(1,),way=(-.35,0,0))
def like(k,**o):return {**k,**o}
REST=K
UP=like(K,flap=(46,12,4),sweep=(44,4,-4),twist=(0,),body=(0,18,0),neck=(12,8),head=(0,-16,0),jaw=(22,),crest=(18,),legs=(40,),tail=(-20,-4),curl=(-10,),spread=(1.25,),way=(-.70,.40,0))
HIT=like(K,flap=(-14,-16,-10),sweep=(30,6,8),twist=(-16,),body=(0,-14,0),neck=(-16,-12),head=(0,16,0),jaw=(30,),crest=(-22,),legs=(70,),tail=(12,8),curl=(12,),spread=(.75,),way=(-.50,-.45,0))
COIL=like(K,flap=(-10,-30,-26),sweep=(34,34,34),twist=(-8,),body=(0,8,0),neck=(-10,-12),head=(0,-8,0),jaw=(2,),crest=(-14,),legs=(0,),tail=(-10,10),curl=(8,),spread=(.6,),way=(-.6,.1,0))
ROAR=like(K,flap=(36,12,6),sweep=(40,6,0),body=(0,14,0),neck=(2,-4),head=(0,-4,0),jaw=(44,),crest=(26,),legs=(20,),tail=(-8,0),spread=(1.3,),way=(-.40,.25,0))
def pose(d):
    o={};v=lambda k,i=0:float(d[k][i]);u=v('uneven')
    for n,s in(('L',-1),('R',1)):
        up=ONE
        for k in range(3):o['Wing%s_%d'%(n,k)]=turn(s*v('sweep',k),0,-s*(v('flap',k)+u*s*(1,.6,.4)[k]))@turn(0,v('twist')*(.5,.3,.3)[k])
        o['Leg'+n]=turn(0,v('legs'))
    o['Bird']=ONE;o['Body']=turn(*d['body']);p=v('body',1)
    o['Neck_0']=turn(d['head'][0]*.25,v('neck',0)-p*.35);o['Neck_1']=turn(d['head'][0]*.25,v('neck',1)-p*.35);o['Head']=turn(d['head'][0]*.5,v('head',1)-p*.3,v('head',2));o['Jaw']=turn(0,-v('jaw'));o['Crest']=turn(0,v('crest'))
    o['Tail']=turn(0,v('tail',0))
    for i,a in enumerate(FAN):
        o['T%d_0'%i]=turn(a*(v('spread')-1),v('tail',1)*.5)
        for k in(1,2):o['T%d_%d'%(i,k)]=turn(a*.12*(v('spread')-1),v('tail',1)*.5+v('curl'))
    return o
def clips():
    f='07-Runavelle-Unity/enemy_beast_dire_eagle/enemy_beast_dire_eagle__Fly.fbx';wing=beat_of(f,'tripo::0_Right_Limb_0',.5);nod=beat_of(f,'tripo::Spine_0',.5);print('WING',[round(wing(k/8),2) for k in range(8)],[round(nod(k/8),2) for k in range(8)])
    n=150;C={};way=[]
    # Two full beats and a glide. Down is quick, up is slow and folds the wrist.
    for i in range(n+1):
        t=i/n;x=t*3;b=lambda l:wing((x-l)+.07*sin(tau*(x-l)));g=lambda x:1-.62*(.5-.5*cos(tau*min(1,max(0,((x%3)-1.9)/1.1))));e=g(x);slow=lambda a,l=0.:float(sin(tau*(t*a-l)))
        up=b(.0)*e;d=like(K,flap=(7+25*up,2+19*b(.13)*g(x-.13),4+21*b(.24)*g(x-.24)),sweep=(5*b(.25)*e,-7*max(0,b(-.18))*e,-10*max(0,b(-.10))*e),twist=(9*b(.25)*e,),uneven=(3*slow(1,.2),),body=(2*slow(1,.1),2.2*nod(x)*e,2.5*slow(1,.3)),neck=(-2*nod(x-.06)*e,2*slow(1,.5)),head=(7*slow(1,.15),2.5*slow(2,.2),3*slow(1,.4)),jaw=(4+3*slow(2),),crest=(5*slow(3,.2)+3*slow(4,.1),),tail=(4*b(.35)*e,6+4*b(.5)*e),way=(-.35+.05*slow(1),-.20*b(.22)*e,.06*slow(1,.35)),legs=(6*slow(1),))
        q=pose({k:np.atleast_1d(np.array(v,float)) for k,v in d.items()})
        # Each tail flame has its own moment
        for m in range(5):
            for k in range(3):q['T%d_%d'%(m,k)]=q['T%d_%d'%(m,k)]@turn((3+2.5*k)*slow(3,.11*m+.16*k),(3+3*k)*slow(3,.07*m+.14*k+.3))
        for k,v in q.items():C.setdefault(k,[]).append(v)
        way.append(Vector(d['way']))
    o={'idle':(tidy(C),way)};lag={'flap':.0,'neck':.3,'head':.5,'crest':1.4,'tail':1.0,'curl':1.6,'spread':1.0,'legs':.6};act=lambda keys,sec,late=.05:act_by(pose,keys,sec,lag,late)
    gather=like(UP,flap=(54,16,6),sweep=(50,4,-6),body=(0,23,0),neck=(16,10),head=(0,-20,0),way=(-.85,.60,0),crest=(26,),jaw=(10,))
    half=like(HIT,flap=(18,16,20),sweep=(36,2,-4),body=(0,4,0),neck=(-4,-4),head=(0,4,0),jaw=(40,),way=(-.55,.05,0),legs=(66,))
    after=like(HIT,flap=(-20,-20,-16),sweep=(33,10,12),body=(0,-17,0),way=(-.55,-.60,0),jaw=(12,),head=(0,10,0),neck=(-22,-16))
    back=like(K,flap=(-6,8,12),sweep=(10,0,-4),body=(0,-5,0),neck=(-5,-3),jaw=(6,),way=(-.3,-.15,0),crest=(8,),tail=(-6,0))
    o['blow']=act([(0,REST),(.28,UP),(.42,gather),(.50,half),(.55,HIT),(.63,after),(.82,back),(1,REST)],2.4)
    # The cry that lights the sea: she hangs on spread wings, folds them over her breast and throws them open.
    fold=like(COIL,flap=(4,-26,-20),sweep=(26,26,30),body=(0,-4,0),neck=(-14,-14),head=(0,-18,0),crest=(-20,),way=(-.5,.10,0),spread=(.5,),tail=(6,10))
    burst=lambda y=0,j=46:like(ROAR,flap=(32,14,10),sweep=(20,-2,-6),head=(y,2,0),jaw=(j,),crest=(34,),way=(-.35,.55,0),spread=(1.45,),body=(0,18,0))
    o['cast']=act([(0,REST),(.30,like(fold,way=(-.45,0,0))),(.42,fold),(.53,burst()),(.66,burst(-8,40)),(.78,like(burst(6,30),way=(-.35,.35,0))),(1,REST)],2.6)
    o['breath']=act([(0,ROAR),(.25,like(ROAR,head=(8,0,3),flap=(30,10,4),jaw=(38,),way=(-.40,.10,0))),(.5,like(ROAR,flap=(40,14,8))),(.75,like(ROAR,head=(-8,0,-3),flap=(30,10,4),jaw=(38,),way=(-.40,.10,0))),(1,ROAR)],1.6,0)
    still=lambda k:act_by(pose,[(0,k),(1,k)],.1)
    o['coil']=still(COIL);o['hurt']=still(like(UP,flap=(20,34,30),sweep=(-22,-20,-20),uneven=(16,),body=(10,16,-16),neck=(18,16),head=(22,-6,-16),jaw=(36,),crest=(-20,),way=(-.75,.1,.1)))
    rear=like(UP,flap=(44,26,24),head=(8,-10,0),jaw=(48,),uneven=(10,),way=(-.6,.7,0));limp=like(K,flap=(30,44,40),sweep=(-34,-30,-26),uneven=(14,),body=(18,-22,30),neck=(-16,-20),head=(-24,-14,24),jaw=(30,),crest=(-34,),legs=(-20,),tail=(24,10),curl=(14,),spread=(.5,),way=(-.3,-.6,.2))
    o['death']=act([(0,REST),(.26,rear),(.62,like(limp,body=(8,-6,16),way=(-.3,-.1,.1))),(1,limp)],1.6,.07);return o
if __name__=='__main__':bench('phoenix',3,RIG,build,pose,{'REST':REST,'UP':UP,'HIT':HIT,'COIL':COIL,'ROAR':ROAR},clips,DO,13.,(-.9,2.,0),((1.2,2.9,0),5.2),hide=SHELL)
