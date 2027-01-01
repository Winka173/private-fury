"""Star Scorpion. blender -b --factory-startup --python tools/beast_scorpion.py -- [look|top|clips|export]
The guard of the gate of the sky: sapphire plates with golden edges, a small star at every joint and lines of light
between the stars, as a constellation is drawn. Two great claws in front, the tail carried over the back. Poses are our own."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from wyrm import *
DO=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['look']
NIGHT,DEEP,BLUE,SKY,ICE='141c4e','1f3186','2c50c4','4a86ec','9cc8ff'
GILT,SUN,HONEY='d99a34','f8ca58','a86c24'
STAR,LINE='fff3c4','ffdf8a';INK='0a0d26'
TAIL=[A(-2.75,.95,0),A(-3.85,1.55,0),A(-4.50,2.70,0),A(-4.30,4.00,0),A(-3.40,5.00,0),A(-2.10,5.45,0),A(-.85,5.20,0)];TIP=A(.55,4.05,0)
ARM=[A(1.55,.80,1.15),A(2.35,1.20,2.65),A(3.75,1.00,2.85)];PALM=A(5.30,.95,2.25);CLAW=A(7.45,.85,1.05)
BIG=1.26      # the claws are out of all proportion, as they should be
LEGS=[(A(1.05,.62,1.25),A(1.75,1.55,2.60),A(2.15,-.25,3.75)),(A(.30,.62,1.45),A(.45,1.65,2.95),A(.55,-.25,4.20)),(A(-.50,.62,1.45),A(-.95,1.60,2.90),A(-1.35,-.25,4.05)),(A(-1.30,.62,1.25),A(-2.30,1.45,2.50),A(-3.05,-.25,3.45))]
RIG={'Root':(None,(-.4,.5,0),(-.4,1.3,0)),'Head':('Root',(1.1,.85,0),(2.3,.95,0))}
for k in range(6):RIG['Tail_%d'%k]=('Tail_%d'%(k-1) if k else 'Root',tuple(TAIL[k]),tuple(TAIL[k+1]))
RIG['Sting']=('Tail_5',tuple(TAIL[6]),tuple(TIP))
for n,s in(('L',-1),('R',1)):
    q=lambda p,s=s:(p[0],p[1],p[2]*s)
    RIG['Arm%s_0'%n]=('Root',q(ARM[0]),q(ARM[1]));RIG['Arm%s_1'%n]=('Arm%s_0'%n,q(ARM[1]),q(ARM[2]));RIG['Claw'+n]=('Arm%s_1'%n,q(ARM[2]),q(PALM));RIG['Snap'+n]=('Claw'+n,q(PALM+A(-.05,0,-.42)),q(CLAW))
    for k,(a,b,c) in enumerate(LEGS):RIG['Leg%s%d_0'%(n,k)]=('Root',q(a),q(b));RIG['Leg%s%d_1'%(n,k)]=('Leg%s%d_0'%(n,k),q(b),q(c))
band=lambda i,j,n,c:c[min(len(c)-1,min(j,n-1-j))]
def limb(a,b,rs,cols,t,n=6,up=(0,1,0),flat=1.):
    """A plated piece from a to b. rs: [(0..1, radius)]. cols from the top band to the underside."""
    a,b=A(*a),A(*b);d=unit(b-a);side=unit(np.cross(d,A(*up)));u=np.cross(side,d)
    return loft([[a+(b-a)*s+u*r*flat*cos((k+.5)/n*tau)+side*r*sin((k+.5)/n*tau) for k in range(n+1)] for s,r in rs],lambda i,j:band(i,j,n,cols[i%len(cols)]),t)
def star(p,r,up=(0,1,0),c=STAR):
    """A small four-pointed star round a bright bead, standing a little off the plate."""
    p=A(*p);up=unit(A(*up));e=unit(np.cross(up,A(0,0,1) if abs(up[2])<.8 else A(1,0,0)));f=np.cross(up,e);T=[]
    for k in range(8):
        q=lambda m:p+(e*cos(m*tau/8)+f*sin(m*tau/8))*r*(1. if m%2==0 else .34)
        T.append((q(k),q(k+1),p+up*r*.42))
    return np.array(T),np.array([(*hexa(c if k%2 else 'ffe49a'),tag(GLOW)) for k in range(8)])
def beam(a,b,r=.035):return rod(a,b,r,r,LINE,tag(GLOW),4)
def build():
    P=[];hide,horn_=tag(HIDE),tag(HORN)
    # Head shield: wide, with a golden front edge turned up to the viewer
    P.append((hull([(-.1,.72,.55,1.35),(.55,.84,.76,1.66),(1.25,.90,.78,1.62),(1.90,.86,.60,1.34),(2.35,.76,.32,.86)],12,lambda i,j:band(i,j,12,[[SKY,BLUE,BLUE,DEEP,NIGHT,NIGHT],[BLUE,SKY,BLUE,DEEP,NIGHT,NIGHT]][i%2]),hide),'Head'))
    for s in(-1,1):
        m=lambda x,y,z,s=s:A(x,y,z*s)
        # The shield's rim in two long golden leaves, and the horns over the eyes
        P.append((shard(m(.2,.98,1.52),m(2.35,.98,.55),.17,(.3,1,.4*s),(SUN,GILT,HONEY),horn_,.8,.45),'Head'))
        P.append((shard(m(.2,1.38,.62),m(1.35,1.66,.34),.24,(0,1,0),(ICE,SKY,BLUE),hide,.5,.5),'Head'))
        # Jaw hooks
        P.append((shard(m(2.05,.62,.34),m(2.85,.48,.14),.15,(0,1,0),(SUN,GILT,HONEY),horn_,.8,.25),'Head'))
    # Long slanting eyes on the upper front, a golden ridge over each
    for s in(-1,1):
        m=lambda x,y,z,s=s:A(x,y,z*s);n=(.55,.8,.25*s)
        P.append((shard(m(2.48,1.02,.14),m(1.22,1.58,1.34),.36,n,(INK,INK,INK),hide,.34,.45),'Head'))
        P.append((shard(m(2.36,1.12,.24),m(1.34,1.64,1.22),.25,n,('ffd24a','ffb02e','ff8a1f'),tag(EYE),.42,.45),'Head'))
        P.append((shard(m(2.02,1.42,.50),m(1.74,1.56,.80),.10,n,(INK,INK,INK),tag(EYE),.9,.5),'Head'))
        P.append((shard(m(2.50,1.26,.04),m(1.02,1.98,1.20),.20,(.3,1,-.3*s),(SUN,GILT,HONEY),horn_,.9,.42),'Head'))
    P.append((star((1.0,1.66,0),.34,(.25,1,0)),'Head'))
    # Six back plates, each over the next, golden at the hem
    spine=[(.15,.92,.82,1.62),(-.45,.98,.86,1.70),(-1.05,.99,.82,1.60),(-1.62,.98,.74,1.40),(-2.15,.96,.64,1.14),(-2.65,.95,.52,.84)]
    for k,(x,y,h,w) in enumerate(spine):
        n=12;P.append((hull([(x-.66,y-.02,h*.86,w*.86),(x-.50,y+.03,h*1.02,w*.99),(x-.10,y,h,w),(x+.12,y-.06,h*.80,w*.86)],n,lambda i,j,k=k:band(i,j,n,[[SUN,GILT,SUN,GILT,HONEY,NIGHT],[SKY,BLUE,BLUE,DEEP,NIGHT,NIGHT] if k%2==0 else [ICE,SKY,BLUE,DEEP,NIGHT,NIGHT],[BLUE,DEEP,DEEP,NIGHT,NIGHT,NIGHT]][i]),hide),'Root'))
        P.append((star((x-.30,y+h*1.02+.04,0),.25-.015*k,(0,1,0)),'Root'))
        if k:q=spine[k-1];P.append((beam((x-.30,y+h*1.02+.08,0),(q[0]-.30,q[1]+q[2]*1.02+.08,0)),'Root'))
        for s in(-1,1):
            P.append((shard((x-.15,y+.10,s*w*.94),(x-.75,y+.02,s*(w+.42)),.16,(0,1,0),(SUN,GILT,HONEY),horn_,.7,.25),'Root'))
    P.append((beam((spine[0][0]-.3,1.84,0),(1.0,1.72,0)),'Head'))
    # Tail: seven links that grow slimmer, a star on the outside of each bend
    for k in range(6):
        a,b=TAIL[k],TAIL[k+1];r=.66-.05*k;out=unit(np.cross(A(0,0,1),unit(b-a)));bone='Tail_%d'%k
        P.append((limb(a,b,[(-.10,r*.66),(.12,r),(.62,r*1.06),(.86,r*.94),(1.02,r*.60)],[[BLUE,DEEP,NIGHT],[SKY,BLUE,DEEP],[ICE if k%2 else SKY,BLUE,DEEP],[SUN,GILT,HONEY]],hide,8,out),bone))
        P.append((shard(a+(b-a)*.35+out*r*.8,a+(b-a)*.95+out*(r*1.55),.15,(0,0,1),(SUN,GILT,HONEY),horn_,.8,.3),bone))
        for s in(-1,1):P.append((star(a+(b-a)*.40+A(0,0,s*r*1.02),.22,(0,0,s)),bone))
        for s in(-1,1):P.append((beam(a+A(0,0,s*r*.95),b+A(0,0,s*(r-.04)*.95)),bone))
    # The sting: a golden star with one long ray
    d=unit(TIP-TAIL[6]);P.append((limb(TAIL[6]-d*.1,TAIL[6]+d*.62,[(0,.30),(.4,.52),(.8,.46),(1,.26)],[[SKY,BLUE,DEEP],[SUN,GILT,HONEY],[GILT,HONEY,HONEY]],hide,8,(0,1,0)),'Sting'))
    c=TAIL[6]+d*.62;e=unit(np.cross(d,A(0,0,1)))
    for k in range(5):
        a=k/5*tau;r=e*cos(a)+A(0,0,1)*sin(a);P.append((shard(c,c+r*.98+d*.16,.20,d,('fff3c4','ffdc7a','ffb83e'),tag(GLOW),.9,.25),'Sting'))
    P.append((shard(c-d*.15,TIP+d*.25,.26,e,('fffbe2','ffe28a','ffc04a'),tag(GLOW),1.,.25),'Sting'))
    for n,s in(('L',-1),('R',1)):
        m=lambda p,s=s:A(p[0],p[1],p[2]*s)
        # Arms
        P.append((limb(m(ARM[0]),m(ARM[1]),[(-.1,.34),(.2,.42),(.8,.40),(1.02,.28)],[[BLUE,DEEP,NIGHT],[SKY,BLUE,DEEP],[SUN,GILT,HONEY]],hide,8),'Arm%s_0'%n))
        P.append((limb(m(ARM[1]),m(ARM[2]),[(-.12,.30),(.2,.46),(.75,.48),(1.02,.34)],[[BLUE,DEEP,NIGHT],[SKY,BLUE,DEEP],[SUN,GILT,HONEY]],hide,8),'Arm%s_1'%n))
        for p,b in((ARM[1]+A(0,.46,0),'Arm%s_1'%n),(ARM[2]+A(0,.50,0),'Claw'+n),(ARM[0]+A(.1,.42,.1),'Arm%s_0'%n)):P.append((star(m(p),.27),b))
        P.append((beam(m(ARM[0]+A(.1,.46,.1)),m(ARM[1]+A(0,.50,0))),'Arm%s_0'%n));P.append((beam(m(ARM[1]+A(0,.50,0)),m(ARM[2]+A(0,.54,0))),'Arm%s_1'%n))
        # The great claw: a broad hand, a fixed outer finger and a moving inner one, each hooked and golden along the bite
        o=ARM[2];first=len(P);H=[(o+A(-.1,0,0),.36,.34),(o+A(.55,.05,-.02),.78,.58),(o+A(1.25,.02,-.22),.92,.62),(o+A(1.85,0,-.42),.74,.50)];n_=10;R=[]
        for p,w,h in H:R.append([m(p+A(0,h*cos((k+.5)/n_*tau),w*sin((k+.5)/n_*tau))) for k in range(n_+1)])
        P.append((loft(R,lambda i,j:band(i,j,n_,[[BLUE,DEEP,DEEP,NIGHT,NIGHT],[SKY,BLUE,BLUE,DEEP,NIGHT],[ICE,SKY,BLUE,DEEP,NIGHT]][i]),hide),'Claw'+n))
        def finger(pts,bone,flip):
            """pts: (centre, half width, half height)"""
            R=[[m(c_+A(0,h*cos(k/8*tau),w*sin(k/8*tau))) for k in range(9)] for c_,w,h in pts]
            P.append((loft(R,lambda i,j:[SKY,BLUE,DEEP,NIGHT,NIGHT,DEEP,BLUE,ICE][j] if i<len(pts)-2 else [SUN,GILT,HONEY,HONEY][min(j,7-j)],hide),bone))
            for k in range(len(pts)-2):
                a,w,h=pts[k];b=pts[k+1][0];q=(a+b)/2+A(0,.08,-flip*w*.9);P.append((shard(m(q),m(q+A(.10,.05,-flip*.34)),.15,(0,1,0),(SUN,GILT,HONEY),horn_,.9,.3),bone))
        finger([(o+A(1.45,0,.10),.44,.44),(o+A(2.15,0,.16),.38,.38),(o+A(2.80,-.02,-.10),.30,.30),(o+A(3.30,-.05,-.55),.20,.22),(o+A(3.55,-.08,-1.15),.02,.03)],'Claw'+n,1)
        finger([(o+A(1.20,0,-.78),.40,.40),(o+A(1.85,0,-1.20),.34,.34),(o+A(2.45,-.02,-1.42),.26,.26),(o+A(2.95,-.05,-1.38),.16,.18),(o+A(3.35,-.08,-1.18),.02,.03)],'Snap'+n,-1)
        P.append((star(m(o+A(1.15,.68,-.20)),.42,(0,1,0)),'Claw'+n));P.append((beam(m(o+A(0,.54,0)),m(o+A(1.15,.74,-.20))),'Claw'+n));P.append((star(m(o+A(1.9,.38,-1.2)),.22,(0,1,0)),'Snap'+n));P.append((star(m(o+A(2.5,.36,.02)),.22,(0,1,0)),'Claw'+n))
        w_=m(o)
        for k in range(first,len(P)):(t_,c_),b_=P[k];P[k]=(((t_-w_)*BIG+w_,c_),b_)
        # Legs
        for k,(a,b,c_) in enumerate(LEGS):
            P.append((limb(m(a),m(b),[(-.1,.22),(.3,.27),(.9,.20),(1.04,.15)],[[BLUE,DEEP,NIGHT],[SKY,BLUE,DEEP],[SUN,GILT,HONEY]],hide,6),'Leg%s%d_0'%(n,k)));P.append((limb(m(b),m(c_),[(-.05,.16),(.25,.20),(.72,.12),(1.,.015)],[[BLUE,DEEP,NIGHT],[SKY,DEEP,NIGHT],[SUN,GILT,HONEY]],hide,6,(1,0,0)),'Leg%s%d_1'%(n,k)));P.append((star(m(b+A(0,.20,0)),.18),'Leg%s%d_1'%(n,k)))
    return P
# --- poses ------------------------------------------------------------------------------
# tail: six turns (minus bends it forward), sting, arm L and R: shoulder (sweep, up), elbow (sweep, up), claw (sweep, up), bite: how far the claws stand open
K=dict(root=(0,0,0),head=(0,0,0),tail=(0,0,0,0,0,0),sway=(0,),sting=(0,),armL=(0,0,0,0,0,0),armR=(0,0,0,0,0,0),bite=(8,8),legs=(0,)*8,lift=(0,)*8,way=(0,0,0))
def like(k,**o):return {**k,**o}
open_=(-14,24,-10,14,-12,8)
REST=like(K,bite=(14,14))
# Tail and claws go up and back; then the tail comes over the head while both claws shut in front.
UP=like(K,root=(0,7,0),head=(0,-4,0),tail=(20,12,8,4,-4,-10),sting=(-20,),armL=open_,armR=open_,bite=(44,44),way=(-.55,.22,0))
HIT=like(K,root=(0,-9,0),head=(0,6,0),tail=(-26,-22,-17,-13,-8,-2),sting=(24,),armL=(20,-4,14,-6,16,0),armR=(20,-4,14,-6,16,0),bite=(-3,-3),way=(.75,-.12,0))
CAST=like(K,root=(0,13,0),head=(0,-10,0),tail=(-10,-6,-4,4,14,24),sting=(40,),armL=(-34,44,-16,26,-20,10),armR=(-34,44,-16,26,-20,10),bite=(46,46),way=(-.35,.42,0))
CALL=like(K,root=(0,-4,0),head=(0,4,0),tail=(-20,-14,-8,-2,4,8),sting=(6,),armL=(8,8,10,2,8,0),armR=(8,8,10,2,8,0),bite=(4,4),way=(.15,-.25,0))
COIL=like(K,root=(0,0,0),tail=(-14,-12,-10,-14,-16,-16),sting=(-10,),armL=(36,-2,40,0,30,0),armR=(36,-2,40,0,30,0),bite=(0,0),way=(0,-.22,0))
def pose(d):
    v=lambda k,i=0:float(d[k][i]);o={'Root':turn(*d['root']),'Head':turn(*d['head'])}
    for k in range(6):o['Tail_%d'%k]=turn(v('sway')*(.4+.2*k),v('tail',k))
    o['Sting']=turn(v('sway'),v('sting'))
    for n,s in(('L',-1),('R',1)):
        a='arm'+n
        o['Arm%s_0'%n]=turn(s*v(a,0),0,-s*v(a,1));o['Arm%s_1'%n]=turn(s*v(a,2),v(a,3));o['Claw'+n]=turn(s*v(a,4),v(a,5));o['Snap'+n]=turn(s*v('bite',0 if s<0 else 1),0)
        for k in range(4):i=k+(0 if s<0 else 4);o['Leg%s%d_0'%(n,k)]=turn(s*v('legs',i),0,-s*v('lift',i));o['Leg%s%d_1'%(n,k)]=turn(s*v('legs',i)*.3,0,s*v('lift',i)*.9)
    return o
def clips():
    C={};way=[];n=72
    for i in range(n+1):
        t=i/n;w=lambda a,l=0.:float(sin(tau*(t*a-l)));g=[];h=[]
        for s in(0,1):
            for k in range(4):f=(k*.25+s*.5)%1.;g.append(13*w(2,f));h.append(16*max(0.,w(2,f+.25)))
        d=like(REST,root=(1.5*w(1),1.2*w(2,.1),1.6*w(1,.2)),head=(2*w(1,.3),1.5*w(2,.3),0),tail=tuple(3.2*w(1,.06*k)+1.5*w(2,.1*k) for k in range(6)),sway=(4*w(1,.25),),sting=(6*w(2,.5),),armL=(4*w(1,.1),4*w(2,.1),5*w(1,.2),3*w(2,.2),4*w(1,.3),0),armR=(4*w(1,.55),4*w(2,.35),5*w(1,.65),3*w(2,.45),4*w(1,.75),0),bite=(14+12*max(0,w(2,.1)),14+12*max(0,w(2,.4))),legs=g,lift=h,way=(0,.05*w(2,.1),0))
        q=pose({k:np.atleast_1d(np.array(x,float)) for k,x in d.items()})
        for b,x in q.items():C.setdefault(b,[]).append(x)
        way.append(Vector(d['way']))
    o={'idle':(tidy(C),way)};lag={'tail':.5,'sting':1.1,'bite':.3,'head':.2};act=lambda keys,sec,late=.05:act_by(pose,keys,sec,lag,late)
    gather=like(UP,root=(0,10,0),tail=(26,17,11,6,-4,-12),bite=(50,50),way=(-.80,.28,0));past=like(HIT,root=(0,-11,0),tail=(-30,-25,-20,-15,-9,-2),sting=(34,),bite=(-5,-5),way=(.85,-.24,0));back=like(REST,root=(0,2,0),tail=(6,5,4,2,0,-4),bite=(20,20),way=(.1,.05,0))
    o['blow']=act([(0,REST),(.28,UP),(.42,gather),(.50,like(HIT,tail=(-12,-10,-8,-6,-4,0),root=(0,-2,0),bite=(24,24),way=(.3,.1,0))),(.55,HIT),(.64,past),(.84,back),(1,REST)],2.2)
    o['cast']=act([(0,REST),(.28,like(CAST,way=(-.25,.30,0))),(.42,CAST),(.53,CALL),(.62,like(CALL,way=(.2,-.32,0))),(.82,back),(1,REST)],2.2)
    o['breath']=act([(0,CAST),(.25,like(CAST,sway=(7,),bite=(30,46))),(.5,CAST),(.75,like(CAST,sway=(-7,),bite=(46,30))),(1,CAST)],1.6,0)
    still=lambda k:act_by(pose,[(0,k),(1,k)],.1);o['coil']=still(COIL)
    o['hurt']=still(like(UP,root=(8,6,-10),head=(10,-10,-8),sway=(16,),armL=(-20,30,-10,10,0,0),bite=(40,10),way=(-.5,.05,.1)))
    rear=like(CAST,root=(0,20,-5),sway=(12,),way=(-.4,.5,0));over=like(K,root=(14,-8,24),head=(0,-8,0),tail=(34,26,20,16,12,10),sway=(-16,),sting=(20,),armL=(-10,-18,-20,-14,0,0),armR=(-30,10,-26,-20,0,0),bite=(40,30),lift=(20,)*8,way=(0,-.35,.15))
    o['death']=act([(0,REST),(.28,rear),(.66,like(over,root=(8,-4,14),way=(0,-.15,.15))),(1,over)],1.6,.07);return o
if __name__=='__main__':bench('scorpion',8,RIG,build,pose,{'REST':REST,'UP':UP,'HIT':HIT,'CAST':CAST,'CALL':CALL,'COIL':COIL},clips,DO,15.,(.6,1.9,0),((2.0,1.3,0),6.4),.55,.28)
