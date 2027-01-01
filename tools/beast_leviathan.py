"""Leviathan. blender -b --factory-startup --python tools/beast_leviathan.py -- [look|clips|export]
A heavy violet drake with golden ram horns, magenta frills and two webbed paws on the water. See wyrm.py."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from wyrm import *
DO=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['look']
DARK,DEEP,MAIN,LITE='3b1c86','5a30b4','7a46d8','a273f0'
TAN,SAND='f2c08a','cf9468'
MAG,ROSE,PINK='d42c8f','f4509f','ff8fc4'
GOLD,RICH,IVORY,BONE='ffc23a','e58a1c','fff0d2','d9b594'
H=1.30
PAW=[('Root',(.15,.85,1.0),(.45,1.35,2.45)),(None,(.45,1.35,2.45),(1.3,1.15,3.8))];z_=lambda q:(q[0],q[1],-q[2])
W=Wyrm(4,.72,14,1.0,(.10,-.20,0),H,{'ManeT':('Head',(-.35,.7,0),(-1.3,1.6,0)),'ManeL':('Head',(-.1,-.05,-.9),(-.6,.0,-1.9)),'ManeR':('Head',(-.1,-.05,.9),(-.6,.0,1.9)),
    'PawL_0':('Root',z_(PAW[0][1]),z_(PAW[0][2])),'PawL_1':('PawL_0',z_(PAW[1][1]),z_(PAW[1][2])),'PawR_0':PAW[0],'PawR_1':('PawR_0',PAW[1][1],PAW[1][2])})
RIG=W.rig;W.browcol=(DEEP,DARK)
step=lambda a,b,x:np.clip((x-a)/(b-a),0,1)**2*(3-2*np.clip((x-a)/(b-a),0,1))
def build():
    P=[]
    prof=[(-14.,.10,.11),(-12.6,.28,.30),(-10.5,.58,.60),(-8.,.90,.90),(-5.,1.10,1.08),(-2.,1.16,1.14),(0,1.14,1.12),(1.5,.98,1.0),(2.9,.84,.88)]
    def coat(i,b,x):
        bar=i%3==0;return [DARK,DEEP if bar else MAIN,MAIN if bar else LITE,DARK if bar else DEEP,TAN if i%2 else SAND,TAN if i%2 else SAND][b]
    m,r=W.trunk(prof,coat,.46);P.append((m,W.skin))
    # A sail of thorns along the back: violet spines, magenta skin between them
    xs=list(np.arange(1.9,-12.6,-.92))
    def spine(x):w,h=r(x);l=(.42+1.02*min(1,h/1.05))*(.85 if x>.5 else 1);return A(x,h*.86,0),A(x-.62*l,h*.9+l*1.08,0),l,(1 if x<-7.6 else 2)
    for k,x in enumerate(xs):
        b,t,l,part=spine(x);P.append((shard(b-A(0,.12,0),t,.15+.07*l,(1,.5,0),(PINK,ROSE,MAG),tag(HORN,part),.8,.22),W.at(x)))
        w,h=r(x)
        for z in(-1,1):P.append((shard((x-.3,h*.62,.52*w*z),(x-.3-.40*l,h*.66+l*.55,(.72*w+.38*l)*z),.11+.05*l,(1,.4,.5*z),(LITE,MAIN,DEEP),tag(HORN,part),.8,.26),W.at(x-.3)))
        if k+1<len(xs):
            b2,t2,_,p2=spine(xs[k+1]);mid=(t*.45+t2*.25+(b+b2)*.15);P.append((loft([[b,(b+b2)*.5,b2],[b+(t-b)*.72,mid,b2+(t2-b2)*.60]],lambda i,j:MAG if j else ROSE,tag(FIN,part)),W.skin))
    # Tail: a webbed fluke
    for s in(-1,1):
        o=A(-13.5,.02,0);tips=[o+A(-.35,.15,1.25*s),o+A(-1.25,.25,1.45*s),o+A(-1.75,.25,.75*s),o+A(-1.65,.22,.0)];P.append((web(o,tips,(ROSE,MAG),tag(FIN,1),.28),{'Body_13':1.}))
        for q in tips[:3]:P.append((horn(o,(o+q)*.5+A(0,.10,0),q+(q-o)*.10,.13,DEEP,tag(FIN,1),5,3),{'Body_13':1.}))
    # Head: long heavy muzzle, flared nostrils
    top=[(-.55,.66,-.20,.78),(0,.96,-.22,1.00),(.50,.98,-.20,1.02),(.98,.74,-.14,.78),(1.45,.58,-.10,.62),(1.92,.60,-.06,.58),(2.24,.44,.0,.42)];jaw=[(-.12,-.18,-.66,.92),(.50,-.21,-.72,.90),(1.02,-.16,-.62,.70),(1.50,-.11,-.52,.56),(1.90,-.06,-.40,.44),(2.12,.0,-.24,.26)]
    for m,b in W.skull(top,jaw,{'skull':[LITE,LITE,MAIN,MAIN,DEEP],'jaw':[LITE,MAIN,SAND,TAN],'gum':'c23a76','maw':'360b38','tongue':'ff6aa0'}):P.append((W.put(m),b))
    brow=[[(.10,.84,.40),(.02,1.08,.82),(.04,.78,1.16)],[(.66,.86,.26),(.80,1.04,.56),(.78,.70,.98)],[(1.14,.66,.14),(1.26,.74,.28),(1.20,.54,.48)]]
    for m,b in W.eyes((.72,.52,.72),(.80,.44,.50),.245,'ff4fae','ffe14a','22093f',brow):P.append((W.put(m),b))
    P.append((W.put(teeth([(x,l,w) for x,_,l,w in top[2:]],-1,6,.30,(IVORY,BONE),tag(HORN),big={4:2.0,2:1.25})),'Head'));P.append((W.put(teeth([(x,l,w) for x,l,_,w in jaw[1:]],1,6,.29,(IVORY,BONE),tag(HORN,3),big={4:1.9,1:1.2})),'Jaw'))
    for s in(-1,1):
        m=lambda x,y,z:(x,y,z*s);hand='R' if s>0 else 'L'
        P.append((W.put(leaf(m(2.14,.56,.18),m(2.02,.62,.30),m(1.86,.58,.38),.06,(0,1,.3*s),'22093f',tag(MOUTH),2,.4)),'Head'));P.append((W.put(shard(m(1.72,.54,.34),m(1.50,.98,.52),.13,(1,.4,0),(LITE,MAIN,DEEP),tag(HIDE),.8)),'Head'))
        # Golden ram horns: out, back and round to the front. The right one is the third station.
        K=[A(*m(-.05,.78,.55)),A(*m(-.55,1.25,1.05)),A(*m(-.85,2.00,1.62)),A(*m(-.35,2.62,1.95)),A(*m(.45,2.72,1.78))];cv=spline(K,70);P.append((W.put(tube(lambda t,cv=cv:A(*[np.interp(t,np.linspace(0,1,25),cv[:,k]) for k in range(3)]),lambda t:.33*(1-t)**.72+.015,lambda u,t:GOLD if int(t*11)%2 else ('ffd978' if t>.5 else RICH),tag(HORN,3) if s>0 else tag(HORN),7,11)),'Head'))
        # Frill: skin between long spines at the cheek
        o=A(*m(-.05,.02,.80));tips=[A(*m(.35,-.62,1.45)),A(*m(-.05,-.25,1.92)),A(*m(-.45,.28,2.05)),A(*m(-.72,.82,1.82))];P.append((W.put(web(o,tips,(ROSE,MAG),tag(FIN),.30)),'Mane'+hand))
        for q in tips:P.append((W.put(horn(o,(o+q)*.5+A(.08,.04,0),q+(q-o)*.10,.12,MAIN,tag(FIN),5,3)),'Mane'+hand))
        for k,(y,l) in enumerate(((.62,.85),(.34,.62))):P.append((W.put(shard(m(-.15,y,.86),m(-.75,y+.30-.2*k,.95+l),.15,(1,.5,0),(LITE,MAIN,DEEP),tag(HIDE),.7)),'Head'))
        # Paws: a strong arm, four fingers, webs between them, golden claws
        a,b,c=(A(*m(*q)) for q in(PAW[0][1],PAW[0][2],PAW[1][2]));L=np.linalg.norm(b-a)
        def two(P,a=a,b=b,hand=hand,L=L):t=(P-a)@unit(b-a)/L;k=step(.80,1.12,t);return {'Paw%s_0'%hand:1-k,'Paw%s_1'%hand:k}
        d=unit(b-a);u=unit(np.cross(np.cross(d,A(0,1,0)),d));v=np.cross(d,u);rings=[[a+(b-a)*t+u*(h*cos(i/8*tau))+v*(w*sin(i/8*tau)) for i in range(9)] for t,w,h in((-.25,.50,.46),(.10,.60,.54),(.45,.46,.42),(.80,.38,.32),(1.05,.44,.30),(1.2,.20,.16))];P.append((loft(rings,lambda i,j:[DEEP,LITE if i%2 else MAIN,MAIN,DARK,DARK,MAIN,LITE if i%2 else MAIN,DEEP][j],tag(HIDE)),two))
        P.append((shard(b+A(-.1,.2,0),b+A(-.75,.85,.25*s),.18,(1,.4,0),(PINK,ROSE,MAG),tag(HORN),.8),'Paw%s_0'%hand))
        tips=[b+A(*m(1.55,-.20,-.55)),b+A(*m(1.85,-.12,.30)),b+A(*m(1.45,-.10,1.10)),b+A(*m(.60,-.10,1.60)),b+A(*m(-.35,-.05,1.45))];P.append((web(b,tips,(ROSE,MAG),tag(FIN),.26),'Paw%s_1'%hand))
        for q in tips[:-1]:
            e=b+(q-b)*.94;P.append((horn(b,(b+q)*.5+A(0,.34,0),e,.20,MAIN,tag(HIDE),6,4),'Paw%s_1'%hand));P.append((horn(e-(q-b)*.06+A(0,.05,0),q+A(0,.06,0),q+(q-b)*.14-A(0,.16,0),.12,GOLD,tag(HORN),5,3),'Paw%s_1'%hand))
    # Mane: violet thorns swept back from the crown, magenta ones among them
    for row,(x,rad,n,L,w) in enumerate(((-.50,.74,11,1.55,.28),(-.25,.80,9,1.0,.22))):
        for k in range(n):
            a=(k-(n-1)/2)/((n-1)/2)*1.85;c,z=cos(a),sin(a);l=L*(1.15 if k%2==0 else .82)*(1.1 if c>.6 else .9);d=unit(A(-.85+.25*row,c*.9,z));b=A(x,.14+rad*c*.9,rad*1.1*z);P.append((W.put(shard(b,b+d*l,w,(1,.45,0),(LITE,MAIN,DEEP) if (k+row)%2 else (PINK,ROSE,MAG),tag(HORN,2 if row==0 and k%3==0 else 0),.65)),'ManeT' if c>.5 else ('ManeR' if z>0 else 'ManeL')))
    for x,y,l in((.55,.90,.95),(1.02,.68,.62),(1.45,.54,.42)):P.append((W.put(shard((x,y-.06,0),(x-.62*l,y+.72*l,0),.17*l+.05,(1,.5,0),(LITE,MAIN,DEEP) if x!=1.02 else (PINK,ROSE,MAG),tag(HORN),.8)),'Head'))
    return P
# --- poses -------------------------------------------------------------------
K=lambda neck,body,look,jaw,mane=0.,paws=(0,0,0),uneven=0.:{'neck':neck,'body':body,'look':look,'jaw':[jaw],'mane':[mane],'paws':[*paws,uneven]}
BODY=[(-.9,-1.0,.5),(-1.6,-.2,1.3),(-2.5,.75,1.6),(-3.6,.55,1.0),(-4.4,-.5,-.1),(-4.7,-.6,-1.5),(-4.6,.55,-2.5),(-5.4,1.0,-2.8),(-6.0,.1,-2.1),(-6.1,-.3,-1.1),(-6.1,.8,-.6),(-6.1,2.0,-.5)]
def flow(dx=0.,dy=0.,dz=0.,k=1.):return [(x*k+dx*(1-i/11),y+dy*(1 if y>0 else .3),z*(1+dz)) for i,(x,y,z) in enumerate(BODY)]
# paws: (how far forward, how high, how the hand hangs)
REST=K([(-.3,-.8,0),(-.55,.5,0),(-.45,1.5,0),(.05,2.1,0),(.65,2.2,0)],BODY,(0,20,0),17)
UP=K([(-.7,-.7,0),(-1.3,.7,0),(-1.5,1.9,0),(-1.1,2.8,0),(-.5,3.1,0)],flow(-.3,.3,.06),(0,34,0),50,1.,(-22,38,10))
HIT=K([(.2,-.8,0),(.6,.1,0),(1.1,.8,0),(1.7,1.1,0),(2.3,.9,0)],flow(.6,-.25,-.12,.96),(0,-2,0),4,-.8,(26,-14,-8))
COIL=K([(.5,-.8,.8),(-.2,.2,.9),(-.5,1.2,.6),(-.1,1.8,.2),(.5,1.9,0)],[(1.5,-.5,.3),(2.3,.2,-.8),(1.5,.5,-2.3),(-.3,.55,-3.0),(-2.2,.55,-2.5),(-3.2,.6,-.8),(-2.9,.65,1.2),(-1.6,.7,2.5),(.3,.75,2.9),(1.8,.8,2.2),(2.6,.8,1.1),(2.7,1.0,.2)],(12,16,0),12,.5,(-30,10,0))
ROAR=K([(-.3,-.8,0),(-.8,.6,0),(-.85,1.7,0),(-.25,2.3,0),(.4,2.3,0)],flow(-.1,.1,.05),(0,22,0),58,.8,(-10,20,0))
def extra(d):
    f=float(d['mane'][0]);x,y,h,u=(float(v) for v in d['paws']);o={'ManeT':turn(0,-14*f),'ManeL':turn(-20*f,0),'ManeR':turn(20*f,0)}
    for n,s in(('L',-1),('R',1)):o['Paw%s_0'%n]=turn(x*s,0,-(y+u*s)*s);o['Paw%s_1'%n]=turn(x*.4*s,-h,-(y+u*s)*.5*s)
    return o
def shift(k,**o):return {**k,**o}
def clips():
    beat=beat_of('02-Tripo/serpentine/march--kaiju_wyrm_arch.glb','bone_3',sweep=True)
    more={'ManeT':lambda b,t:turn(0,3*b(t-.3)),'ManeL':lambda b,t:turn(-7*b(t-.35),0),'ManeR':lambda b,t:turn(7*b(t-.35),0)}
    for n,s in(('L',-1),('R',1)):more['Paw%s_0'%n]=lambda b,t,s=s:turn(7*b(t-.1-.12*s)*s,0,-6*b(t-.35-.12*s)*s);more['Paw%s_1'%n]=lambda b,t,s=s:turn(5*b(t-.3-.12*s)*s,6*b(t-.4),-8*b(t-.5-.12*s)*s)
    o={'swim':W.swim(beat,6,3.0,1.2,more=more)};act=lambda keys,sec,lag=.05:W.act(keys,sec,lag,extra)
    gather=shift(UP,neck=[(-.8,-.7,0),(-1.5,.7,.05),(-1.85,1.9,.1),(-1.6,2.9,.1),(-1.0,3.25,.1)],look=(0,40,0),jaw=[60],mane=[1.3],paws=[-28,48,14,0])
    lunge=shift(HIT,neck=[(0,-.8,0),(.15,.5,0),(.55,1.4,0),(1.15,1.75,0),(1.75,1.7,0)],look=(0,12,0),jaw=[56],mane=[.3],paws=[10,26,8,0])
    after=shift(HIT,neck=[(.25,-.8,0),(.65,.0,0),(1.15,.6,.05),(1.8,.8,.1),(2.4,.5,.15)],look=(5,-9,5),jaw=[9],mane=[-1.],paws=[30,-18,-12,0])
    back=shift(REST,neck=[(-.1,-.8,0),(-.1,.45,.05),(.1,1.35,.1),(.6,1.8,.1),(1.2,1.8,.05)],look=(-4,14,0),jaw=[15],mane=[-.2],paws=[10,-4,-4,0])
    o['blow']=act([(0,REST),(.28,UP),(.42,gather),(.508,lunge),(.55,HIT),(.64,after),(.82,back),(1,REST)],2.4)
    # The roar that raises the sea: both paws go up, then beat the water as the cry breaks out.
    high=shift(UP,neck=[(-.6,-.6,0),(-1.1,.8,0),(-1.2,2.0,0),(-.7,2.9,0),(-.05,3.05,0)],look=(0,14,0),jaw=[6],mane=[1.3],paws=[-6,58,20,0])
    cry=lambda y,j:shift(ROAR,neck=[(.0,-.8,0),(-.1,.5,0),(.15,1.5,y*.008),(.75,1.95,y*.012),(1.4,1.85,y*.016)],look=(y,14,0),jaw=[j],mane=[1.],paws=[14,-16,-10,0])
    o['cast']=act([(0,REST),(.30,shift(high,look=(0,18,0))),(.42,high),(.52,cry(0,62)),(.62,cry(-9,54)),(.74,cry(9,60)),(.87,shift(cry(0,34),paws=[6,-6,-4,0])),(1,REST)],2.8)
    o['breath']=act([(0,ROAR),(.25,shift(ROAR,look=(8,25,4),jaw=[52],paws=[-10,20,0,8])),(.5,ROAR),(.75,shift(ROAR,look=(-8,23,-4),paws=[-10,20,0,-8])),(1,ROAR)],1.6,0)
    o['coil']=W.still(COIL,extra);o['hurt']=W.still(K([(-.4,-.8,0),(-1.1,.6,.3),(-1.3,1.6,.6),(-.9,2.4,.8),(-.3,2.6,.9)],flow(-.3,.2,.1),(20,34,-22),46,1.3,(-20,30,10),12),extra)
    rear=shift(UP,neck=[(-.5,-.6,0),(-.9,.9,0),(-1.0,2.1,.1),(-.6,3.0,.3),(.0,3.4,.5)],look=(12,46,-10),jaw=[62],mane=[1.4],paws=[-16,62,24,8]);over=K([(-.3,-.8,0),(-.2,.4,.5),(.1,1.0,1.1),(.6,1.1,1.7),(1.1,.8,2.1)],flow(-.2,-.3,.1),(-32,0,42),52,.3,(0,16,0),14)
    dead=K([(-.3,-.9,0),(-.1,.0,.6),(.3,.3,1.2),(.8,.2,1.8),(1.3,.0,2.2)],flow(-.1,-1.,.1),(-40,-12,76),44,-.3,(10,-8,-20),10);o['death']=act([(0,REST),(.28,rear),(.62,over),(1,dead)],1.6);return o
if __name__=='__main__':run('leviathan',5,W,build,clips,{'REST':REST,'UP':UP,'HIT':HIT,'COIL':COIL,'ROAR':ROAR},extra,DO)
