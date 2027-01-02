"""The Margin Beast. blender -b --factory-startup --python tools/beast_margin.py -- [look|clips|export]
What a mapmaker of five hundred years ago drew where he knew nothing: a boar's head on a fish on a snake, hand coloured.
Ink blue scales over a parchment belly, vermilion fans, two blow pipes, round eyes that have never seen a real ship.
In the fight it lies flat on the chart first; fury/chart.gd presses it down, rigged.gdshader turns it to ink. See wyrm.py."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from wyrm import *
DO=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['look']
NAVY,DEEP,MAIN,LITE='1d2850','2f4685','4a6cb4','7fa3d6'
PAPER,CREAM,SHADE='f6e3b4','e6cb92','c79f62'
RED,VERM,ROSE='b8301f','e2503a','ff9a72'
GOLD,RICH,IVORY,BONE='ffc84a','d9922c','fff2d2','dcbd8c'
H=1.50
z_=lambda q:(q[0],q[1],-q[2]);FIN_=[('Root',(.35,.25,.95),(.25,.35,2.3)),(None,(.25,.35,2.3),(-.25,.20,3.5))]
W=Wyrm(4,.66,13,.98,(-.05,-.16,0),H,{'Spout':('Head',(-.10,.95,0),(-.35,2.2,0)),'EarL':('Head',(-.35,.25,-.85),(-.9,.5,-1.9)),'EarR':('Head',(-.35,.25,.85),(-.9,.5,1.9)),
    'WhiskL':('Head',(1.75,.10,-.45),(2.0,.1,-1.5)),'WhiskR':('Head',(1.75,.10,.45),(2.0,.1,1.5)),
    'FinL_0':('Root',z_(FIN_[0][1]),z_(FIN_[0][2])),'FinL_1':('FinL_0',z_(FIN_[1][1]),z_(FIN_[1][2])),'FinR_0':FIN_[0],'FinR_1':('FinR_0',FIN_[1][1],FIN_[1][2])})
RIG=W.rig;W.browcol=(DEEP,NAVY)
step=lambda a,b,x:np.clip((x-a)/(b-a),0,1)**2*(3-2*np.clip((x-a)/(b-a),0,1))
def fan(o,tips,dips,cols,t,ribs,bone,thick=.10):
    """A fan as an engraver draws one: scalloped edge, a dark rib to every point, a light stripe between."""
    P=[];n=len(tips)
    for i in range(n-1):
        m=(tips[i]+tips[i+1])*.5;m=o+(m-o)*dips;k=.52
        P.append((loft([[o,o,o],[o+(tips[i]-o)*k,o+(m-o)*k*1.06,o+(tips[i+1]-o)*k],[tips[i],m,tips[i+1]]],lambda a,b:cols[(i+a)%2] if b==0 else cols[(i+a+1)%2],t),bone))
    for q in tips:P.append((horn(o,(o+q)*.5+A(0,.06,0),q+(q-o)*.07,thick,ribs,t,5,3),bone))
    return P
def build():
    P=[]
    prof=[(-12.74,.12,.14),(-11.6,.34,.38),(-9.6,.66,.70),(-7.,.98,1.02),(-4.2,1.20,1.26),(-1.6,1.28,1.30),(0,1.22,1.20),(1.3,1.04,1.06),(2.64,.94,1.0)]
    # Scales in rows, each row a shade off the last; every third ring carries the engraver's dark line.
    def coat(i,b,x):
        dark=i%3==2;return [NAVY if dark else DEEP,DEEP if dark else MAIN,MAIN if (i+b)%2 else LITE,DEEP if dark else MAIN,CREAM if i%2 else PAPER,SHADE if i%2 else CREAM][b]
    m,r=W.trunk(prof,coat,.44,1.05);P.append((m,W.skin))
    # Hatching: short strokes on the flank, as if the burin slipped there
    for x in np.arange(2.0,-11.5,-.62):
        w,h=r(x)
        for z in(-1,1):
            for k in range(2):y=.42-.30*k;a=A(x,h*y,(w*(.93+.05*k))*z);P.append((shard(a+A(.16,.10,0),a+A(-.20,-.14,.02*z),.035,(0,.3,z),(NAVY,NAVY,NAVY),tag(HIDE),.6,.5),W.at(x)))
    # A saw of vermilion plates along the back
    xs=list(np.arange(1.7,-11.8,-.86))
    for k,x in enumerate(xs):
        w,h=r(x);l=(.50+.70*min(1,h/1.1));part=1 if x<-7. else 2;b=A(x,h*.86,0);t=A(x-.50*l,h*.9+l*.95,0);f=A(x+.34,h*.84,0);e=A(x-.46,h*.84,0)
        P.append((loft([[f,b+A(0,.1,.10),e],[t,t,t]],lambda i,j:VERM if k%2 else RED,tag(FIN,part)),W.at(x)));P.append((loft([[e,b+A(0,.1,-.10),f],[t,t,t]],lambda i,j:ROSE if k%2 else VERM,tag(FIN,part)),W.at(x)))
        P.append((shard(b+A(0,.1,0),t+(t-b)*.10,.07,(1,.3,0),(GOLD,RICH,RICH),tag(HORN,part),.8),W.at(x)))
    # The tail of an heraldic fish: two big lobes and a small one
    o=A(-12.5,.05,0)
    for s in(-1,1):P+=fan(o,[o+A(*q)*A(1,1,s) for q in((.35,.25,1.5),(-.55,.35,2.05),(-1.45,.35,1.95),(-1.75,.30,1.15),(-1.25,.26,.45))],.80,(VERM,ROSE),tag(FIN,1),RED,{'Body_12':1.},.12)
    P.append((shard(o,o+A(-1.7,.25,0),.26,(0,1,0),(GOLD,RICH,RICH),tag(HORN,1),.7),{'Body_12':1.}))
    # Head of a boar that heard about fish
    top=[(-.60,.72,-.16,.86),(0,1.06,-.16,1.06),(.46,1.06,-.12,1.04),(.95,.78,-.06,.78),(1.45,.66,-.02,.64),(1.95,.72,.02,.66),(2.22,.58,.08,.58)];jaw=[(-.14,-.14,-.66,.96),(.50,-.14,-.74,.94),(1.0,-.08,-.62,.72),(1.5,-.02,-.50,.58),(1.92,.02,-.38,.50),(2.10,.06,-.22,.34)]
    for m,b in W.skull(top,jaw,{'skull':[LITE,LITE,MAIN,MAIN,DEEP],'jaw':[LITE,CREAM,PAPER,PAPER],'gum':'c2452f','maw':'3a1420','tongue':'ff7a5e'}):P.append((W.put(m),b))
    # The flat snout of a boar
    sn=A(2.26,.36,0);ring=lambda x,q:[A(x,.36+.34*q*cos(k/10*tau),.58*q*sin(k/10*tau)) for k in range(11)];P.append((W.put(loft([ring(2.05,1.02),ring(2.30,1.06),ring(2.40,.86),[A(2.36,.36,0)]*11],lambda i,j:[MAIN,ROSE,'f0b48a'][min(i,2)],tag(HIDE))),'Head'))
    for s in(-1,1):P.append((W.put(blob((2.42,.38,.24*s),(.05,.15,.10),NAVY,tag(MOUTH),7,5)),'Head'))
    # Round eyes, wide open, gold rings round them: astonished rather than angry
    brow=[[(.12,1.02,.42),(.06,1.26,.86),(.06,.94,1.20)],[(.62,1.10,.30),(.74,1.28,.66),(.72,.92,1.06)],[(1.06,.90,.20),(1.16,.98,.36),(1.12,.74,.58)]]
    for m,b in W.eyes((.66,.64,.76),(.80,.50,.50),.315,GOLD,'fff3c4',RICH,brow,'1a2146'):P.append((W.put(m),b))
    P.append((W.put(teeth([(x,l,w) for x,_,l,w in top[2:]],-1,5,.26,(IVORY,BONE),tag(HORN))),'Head'));P.append((W.put(teeth([(x,l,w) for x,l,_,w in jaw[1:]],1,5,.25,(IVORY,BONE),tag(HORN,3))),'Jaw'))
    for s in(-1,1):
        m=lambda x,y,z:(x,y,z*s);hand='R' if s>0 else 'L'
        # Tusks: up out of the lower jaw, past the snout
        P.append((W.put(horn(m(1.55,-.05,.60),m(1.95,.35,1.05),m(1.70,1.15,.98),.20,IVORY,tag(HORN,3),7,6)),'Jaw'));P.append((W.put(horn(m(1.15,-.05,.70),m(1.35,.25,1.05),m(1.18,.72,1.02),.14,IVORY,tag(HORN,3),6,5)),'Jaw'))
        # Whiskers that end in a curl
        K=[A(*m(1.85,.16,.52)),A(*m(2.35,.10,1.0)),A(*m(2.15,.20,1.75)),A(*m(1.45,.42,2.0)),A(*m(1.25,.62,1.62)),A(*m(1.60,.60,1.48))];cv=spline(K,70);P.append((W.put(tube(lambda t,cv=cv:A(*[np.interp(t,np.linspace(0,1,len(cv)),cv[:,k]) for k in range(3)]),lambda t:.13*(1-t)**.7+.02,lambda u,t:GOLD if int(t*9)%2 else RICH,tag(FIN),6,14)),'Whisk'+hand))
        # Ears: fans
        o=A(*m(-.30,.25,.86));P+=[(W.put(q),b) for q,b in fan(o,[A(*m(*q)) for q in((.10,-.62,1.55),(-.35,-.25,2.1),(-.62,.40,2.25),(-.70,1.05,1.95),(-.55,1.45,1.35))],.80,(VERM,ROSE),tag(FIN),RED,'Ear'+hand,.11)]
        # Blow pipes: the map shows two, so there are two
        K=[A(*m(-.05,.95,.32)),A(*m(-.15,1.55,.42)),A(*m(-.35,2.0,.70))];cv=spline(K,40);P.append((W.put(tube(lambda t,cv=cv:A(*[np.interp(t,np.linspace(0,1,len(cv)),cv[:,k]) for k in range(3)]),lambda t:.24-.06*t+.12*(t>.85),lambda u,t:GOLD if t>.80 else (LITE if int(t*6)%2 else MAIN),tag(HIDE),8,7)),'Spout'))
        P.append((W.put(blob(tuple(K[-1]+A(-.03,.06,.02*s)),(.15,.05,.15),NAVY,tag(MOUTH),8,4)),'Spout'))
        # Side fins: a shoulder and a great fan that lies on the water
        a,b=(A(*m(*q)) for q in(FIN_[0][1],FIN_[0][2]));L=np.linalg.norm(b-a)
        def two(Q,a=a,b=b,hand=hand,L=L):t=(Q-a)@unit(b-a)/L;k=step(.75,1.1,t);return {'Fin%s_0'%hand:1-k,'Fin%s_1'%hand:k}
        P.append((limb_(a,b,[(-.25,.46),(.2,.52),(.7,.38),(1.08,.30)],[DEEP,MAIN,LITE,CREAM]),two));o=b-A(0,0,.10*s)
        P+=fan(o,[b+A(*m(*q)) for q in((1.25,-.10,.25),(1.15,-.14,1.15),(.45,-.14,1.75),(-.45,-.14,1.80),(-1.15,-.12,1.25),(-1.35,-.05,.45))],.82,(VERM,ROSE),tag(FIN),RED,'Fin%s_1'%hand,.14)
    for x,y,l in((.35,1.05,.55),(.85,.86,.42)):P.append((W.put(shard((x,y-.05,0),(x-.5*l,y+.8*l,0),.18*l+.05,(1,.5,0),(ROSE,VERM,RED),tag(FIN),.7)),'Head'))
    return P
def limb_(a,b,rs,cols,n=8):
    d=unit(b-a);side=unit(np.cross(d,A(0,1,0)));u=np.cross(side,d)
    return loft([[a+(b-a)*s+u*r*cos((k+.5)/n*tau)+side*r*sin((k+.5)/n*tau) for k in range(n+1)] for s,r in rs],lambda i,j:cols[min(len(cols)-1,min(j,n-1-j))],tag(HIDE))
K=lambda neck,body,look,jaw,ears=0.,fins=(0,0,0),uneven=0.:{'neck':neck,'body':body,'look':look,'jaw':[jaw],'ears':[ears],'fins':[*fins,uneven]}
# Three humps behind it, as such creatures are drawn
BODY=[(-.9,-1.1,.2),(-1.7,-.5,.7),(-2.5,.85,1.3),(-3.5,.9,1.5),(-4.3,-.7,1.1),(-4.9,-.8,-.1),(-4.7,.7,-1.3),(-4.3,1.0,-2.2),(-4.6,-.5,-3.1),(-5.6,-.4,-3.3),(-6.3,.9,-2.6),(-6.8,1.8,-2.0)]
def flow(dx=0.,dy=0.,dz=0.,k=1.):return [(x*k+dx*(1-i/11),y+dy*(1 if y>0 else .3),z*(1+dz)) for i,(x,y,z) in enumerate(BODY)]
REST=K([(-.3,-.9,0),(-.50,.3,0),(-.40,1.15,0),(.05,1.7,0),(.60,1.75,0)],BODY,(0,18,0),14)
UP=K([(-.7,-.8,0),(-1.2,.5,0),(-1.35,1.5,0),(-1.0,2.3,0),(-.4,2.6,0)],flow(-.3,.3,.06),(0,30,0),48,1.,(-18,34,10))
HIT=K([(.2,-.9,0),(.55,.0,0),(1.05,.6,0),(1.6,.85,0),(2.2,.7,0)],flow(.6,-.25,-.10,.96),(0,-4,0),4,-.8,(22,-14,-8))
COIL=K([(.5,-.9,.7),(-.2,.1,.8),(-.45,1.0,.5),(-.1,1.5,.2),(.5,1.55,0)],[(1.4,-.5,.3),(2.1,.2,-.8),(1.4,.5,-2.1),(-.3,.55,-2.8),(-2.1,.55,-2.3),(-3.0,.6,-.7),(-2.7,.65,1.1),(-1.5,.7,2.3),(.3,.75,2.7),(1.7,.8,2.0),(2.4,.8,1.0),(2.5,1.0,.2)],(12,14,0),10,.5,(-26,10,0))
ROAR=K([(-.3,-.9,0),(-.75,.4,0),(-.8,1.35,0),(-.25,1.95,0),(.35,1.9,0)],flow(-.1,.1,.05),(0,24,0),54,.8,(-8,18,0))
def extra(d):
    f=float(d['ears'][0]);x,y,h,u=(float(v) for v in d['fins']);o={'Spout':turn(0,-12*f),'EarL':turn(-22*f,0),'EarR':turn(22*f,0),'WhiskL':turn(-14*f,6*f),'WhiskR':turn(14*f,6*f)}
    for n,s in(('L',-1),('R',1)):o['Fin%s_0'%n]=turn(x*s,0,-(y+u*s)*s);o['Fin%s_1'%n]=turn(x*.4*s,-h,-(y+u*s)*.6*s)
    return o
def shift(k,**o):return {**k,**o}
def clips():
    beat=beat_of('02-Tripo/serpentine/march--boss_magma_wyrm.glb','tripo::Spine_0',sweep=True)
    more={'Spout':lambda b,t:turn(0,5*b(t-.3)),'EarL':lambda b,t:turn(-9*b(t-.35),0),'EarR':lambda b,t:turn(9*b(t-.35),0),'WhiskL':lambda b,t:turn(-10*b(t-.45),5*b(t-.2)),'WhiskR':lambda b,t:turn(10*b(t-.45),5*b(t-.2))}
    for n,s in(('L',-1),('R',1)):more['Fin%s_0'%n]=lambda b,t,s=s:turn(9*b(t-.1-.12*s)*s,0,-9*b(t-.35-.12*s)*s);more['Fin%s_1'%n]=lambda b,t,s=s:turn(6*b(t-.3-.12*s)*s,6*b(t-.4),-12*b(t-.5-.12*s)*s)
    o={'swim':W.swim(beat,6.5,3.0,1.2,more=more)};act=lambda keys,sec,lag=.05:W.act(keys,sec,lag,extra)
    gather=shift(UP,neck=[(-.8,-.8,0),(-1.4,.5,.05),(-1.7,1.55,.1),(-1.45,2.45,.1),(-.85,2.75,.1)],look=(0,36,0),jaw=[58],ears=[1.3],fins=[-24,44,14,0])
    lunge=shift(HIT,neck=[(0,-.9,0),(.15,.4,0),(.5,1.2,0),(1.05,1.5,0),(1.65,1.4,0)],look=(0,10,0),jaw=[54],ears=[.3],fins=[8,24,8,0])
    after=shift(HIT,neck=[(.25,-.9,0),(.6,-.1,0),(1.1,.45,.05),(1.7,.6,.1),(2.3,.35,.15)],look=(5,-10,5),jaw=[8],ears=[-1.],fins=[26,-18,-12,0])
    back=shift(REST,neck=[(-.1,-.9,0),(-.1,.3,.05),(.1,1.05,.1),(.55,1.45,.1),(1.15,1.4,.05)],look=(-4,12,0),jaw=[13],ears=[-.2],fins=[8,-4,-4,0])
    o['blow']=act([(0,REST),(.28,UP),(.42,gather),(.508,lunge),(.55,HIT),(.64,after),(.82,back),(1,REST)],2.4)
    high=shift(UP,neck=[(-.6,-.7,0),(-1.05,.6,0),(-1.1,1.6,0),(-.6,2.4,0),(.0,2.5,0)],look=(0,12,0),jaw=[5],ears=[1.3],fins=[-4,54,20,0])
    cry=lambda y,j:shift(ROAR,neck=[(.0,-.9,0),(-.1,.35,0),(.15,1.2,y*.008),(.7,1.6,y*.012),(1.3,1.5,y*.016)],look=(y,16,0),jaw=[j],ears=[1.],fins=[12,-16,-10,0])
    o['cast']=act([(0,REST),(.30,shift(high,look=(0,16,0))),(.42,high),(.52,cry(0,58)),(.62,cry(-9,50)),(.74,cry(9,56)),(.87,shift(cry(0,30),fins=[6,-6,-4,0])),(1,REST)],2.8)
    o['breath']=act([(0,ROAR),(.25,shift(ROAR,look=(8,25,4),jaw=[48],fins=[-8,20,0,8])),(.5,ROAR),(.75,shift(ROAR,look=(-8,23,-4),fins=[-8,20,0,-8])),(1,ROAR)],1.6,0)
    o['coil']=W.still(COIL,extra);o['hurt']=W.still(K([(-.4,-.9,0),(-1.0,.4,.3),(-1.2,1.3,.6),(-.8,1.95,.8),(-.2,2.1,.9)],flow(-.3,.2,.1),(20,32,-22),44,1.3,(-18,28,10),12),extra)
    rear=shift(UP,neck=[(-.5,-.7,0),(-.9,.7,0),(-1.0,1.7,.1),(-.55,2.5,.3),(.0,2.8,.5)],look=(12,44,-10),jaw=[60],ears=[1.4],fins=[-14,58,24,8]);over=K([(-.3,-.9,0),(-.2,.3,.5),(.1,.8,1.1),(.6,.9,1.7),(1.1,.6,2.1)],flow(-.2,-.3,.1),(-32,0,42),50,.3,(0,14,0),14)
    dead=K([(-.3,-1.,0),(-.1,-.1,.6),(.3,.2,1.2),(.8,.1,1.8),(1.3,-.1,2.2)],flow(-.1,-1.,.1),(-40,-12,76),42,-.3,(8,-8,-20),10);o['death']=act([(0,REST),(.28,rear),(.62,over),(1,dead)],1.6);return o
if __name__=='__main__':run('margin',11,W,build,clips,{'REST':REST,'UP':UP,'HIT':HIT,'COIL':COIL,'ROAR':ROAR},extra,DO)
