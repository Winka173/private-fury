"""Ice Sea Dragon. blender -b --factory-startup --python tools/beast_dragon.py -- [look|clips|export]
A teal serpent with a mane of ice, ivory horns and a cream belly. See wyrm.py."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from wyrm import *
DO=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['look']
DARK,DEEP,MAIN,LITE='0c5266','11758a','1a9aa6','46c6c4'
CREAM,SAND='fbe9bd','dfc389'
ICE1,ICE2,ICE3='dff1fb','a4d6f0','6cb0da'
IVORY,BONE='fdf0d2','d8b98c'
H=1.34
W=Wyrm(5,.80,16,1.0,(.12,-.16,0),H,{'ManeT':('Head',(-.35,.6,0),(-1.,1.6,0)),'ManeL':('Head',(-.3,.1,-.7),(-.8,.2,-1.7)),'ManeR':('Head',(-.3,.1,.7),(-.8,.2,1.7)),'Chin':('Head',(-.2,-.4,0),(-.3,-1.3,0))})
RIG=W.rig;W.browcol=(DARK,'0f6577')
def build():
    P=[]
    prof=[(-16.,.08,.09),(-14.6,.20,.22),(-12.5,.42,.45),(-9.5,.68,.70),(-6.5,.84,.84),(-3.,.90,.90),(0,.90,.90),(1.5,.80,.80),(3.0,.66,.68),(4.1,.60,.64)]
    def coat(i,b,x):
        bar=i%4<2
        return [DARK if bar else DEEP,DEEP if bar else MAIN,MAIN if bar else LITE,DEEP if bar else MAIN,CREAM if i%2 else SAND,CREAM if i%2 else SAND][b]
    m,r=W.trunk(prof,coat,.44);P.append((m,W.skin))
    # Ice along the back: one tall crystal, two low ones beside it. Front half is the second station, the tail the first.
    for k,x in enumerate(np.arange(3.4,-15.2,-.72)):
        w,h=r(x);l=(.34+.92*min(1,h/.8))*(1.12 if k%2 else .82)*(.8 if x>1.5 else 1);part=1 if x<-9. else 2;on=W.at(x)
        P.append((shard((x+.18,h*.72,0),(x-.50*l,h*.9+l,0),.20+.10*l,(1,.3,0),(ICE1,ICE2,ICE3),tag(ICE,part),.8),on))
        for z in(-1,1):P.append((shard((x+.05,h*.66,.30*w*z),(x-.42*l,h*.80+l*.52,.95*w*z),.13+.05*l,(1,.4,.5*z),(ICE1,ICE2,ICE3),tag(ICE,part),.8),on))
    # Tail: a fan of ice
    for a,l in((-64,1.0),(-34,1.45),(0,1.95),(34,1.45),(64,1.0)):
        c,s_=cos(np.radians(a)),sin(np.radians(a));P.append((shard((-15.4,0,0),(-15.4-l*c,l*s_*.95,0),.20,(0,0,1),(ICE1,ICE2,ICE3),tag(ICE,1),.5,.45),{'Body_15':1.}))
    # Head
    top=[(-.50,.62,-.12,.66),(0,.90,-.16,.88),(.45,.92,-.14,.90),(.90,.70,-.10,.66),(1.35,.54,-.06,.50),(1.80,.52,-.02,.46),(2.10,.38,.04,.32)];jaw=[(-.10,-.14,-.56,.80),(.45,-.15,-.60,.78),(.95,-.12,-.50,.58),(1.40,-.07,-.40,.44),(1.78,-.02,-.28,.34),(1.98,.02,-.16,.20)]
    for m,b in W.skull(top,jaw,{'skull':[LITE,LITE,MAIN,MAIN,DEEP],'jaw':[LITE,MAIN,SAND,CREAM],'gum':'b8425c','maw':'3a1236','tongue':'e0697a'}):P.append((W.put(m),b))
    brow=[[(.10,.80,.34),(.02,1.0,.74),(.06,.72,1.02)],[(.62,.80,.24),(.74,.95,.50),(.74,.66,.88)],[(1.06,.62,.12),(1.16,.68,.24),(1.10,.50,.42)]]
    for m,b in W.eyes((.66,.50,.62),(.80,.44,.52),.235,'fdfdf2','8ff4ff','07303f',brow):P.append((W.put(m),b))
    for i,(t,down) in enumerate((([r_[:1]+(r_[2],r_[3]) for r_ in top[2:]],-1),([r_[:2]+(r_[3],) for r_ in jaw[1:]],1))):P.append((W.put(teeth(t,down,6,.27,(IVORY,BONE),tag(HORN,3) if i else tag(HORN),big={4:1.9,1:1.1} if i==0 else {4:1.6})),'Jaw' if i else 'Head'))
    for s in(-1,1):
        m=lambda x,y,z:(x,y,z*s)
        P.append((W.put(leaf(m(1.98,.50,.14),m(1.88,.54,.24),m(1.74,.50,.30),.045,(0,1,.3*s),'07303f',tag(MOUTH),2,.4)),'Head'))
        # Ivory horns, back and up, the tips turned in
        K=[A(*m(-.12,.72,.50)),A(*m(-.62,1.30,.92)),A(*m(-.98,2.10,1.22)),A(*m(-.86,2.95,1.20))];cv=spline(K,60);P.append((W.put(tube(lambda t,cv=cv:A(*[np.interp(t,np.linspace(0,1,25),cv[:,k]) for k in range(3)]),lambda t:.24*(1-t)**.8+.015,lambda u,t:[IVORY,'f3ddb2'][int(t*9)%2] if t>.15 else BONE,tag(HORN,3) if s>0 else tag(HORN),7,9)),'Head'))
        # Cheek spines
        for k,(y,l) in enumerate(((.30,.62),(.02,.50))):P.append((W.put(shard(m(.15,y,.80),m(-.20,y+.06-.2*k,.86+l),.13,(1,.5,0),(ICE1,ICE2,ICE3),tag(ICE),.6)),'Head'))
    # The mane: a burst of ice round the neck, two rows
    for row,(n,x,rad,L,w,lean) in enumerate(((15,-.42,.66,1.55,.25,.55),(12,-.20,.72,.95,.20,.28))):
        for k in range(n):
            a=(k+.5*(row))/n*tau;c,z=cos(a),sin(a);l=L*(1.12 if k%2 else .80)*(1.15 if c>.55 else (.80 if c<-.5 else 1.0));d=A(-lean,c,z*1.05);b=A(x,.18+rad*c*.9,rad*z);P.append((W.put(shard(b,b+unit(d)*l,w*(1.1 if l>1.2 else .9),(1,.35,0),(ICE1,ICE2,ICE3) if row or k%2 else (ICE2,ICE3,'5fa9d2'),tag(ICE,2 if row==0 and k%3==0 else 0),.55)),'ManeT' if c>.62 else ('Chin' if c<-.62 else ('ManeR' if z>0 else 'ManeL'))))
    P.append((W.put(shard((.30,.80,0),(-.55,2.15,0),.26,(1,.5,0),(ICE1,ICE2,ICE3),tag(ICE),.7,.34)),'Head'));P.append((W.put(shard((.72,.74,0),(.28,1.28,0),.14,(1,.5,0),(ICE1,ICE2,ICE3),tag(ICE),.7,.34)),'Head'))
    return P
# --- poses -------------------------------------------------------------------
K=lambda neck,body,look,jaw,mane=0.:{'neck':neck,'body':body,'look':look,'jaw':[jaw],'mane':[mane]}
BODY=[(-.8,-1.2,-.9),(-1.2,-.1,-2.1),(-1.9,1.0,-2.6),(-2.9,.6,-2.2),(-3.4,-.7,-1.0),(-3.2,-.6,.7),(-2.9,.7,1.9),(-3.6,1.2,2.4),(-4.5,.1,2.1),(-5.1,-.3,1.2),(-5.5,.8,.6),(-5.7,2.0,.5)]
def flow(dx=0.,dy=0.,dz=0.,k=1.):return [(x*k+dx*(1-i/11),y+dy*(1 if y>0 else .3),z*(1+dz)) for i,(x,y,z) in enumerate(BODY)]
REST=K([(0,-.9,0),(-.25,.4,0),(-.35,1.6,0),(.10,2.55,0),(.75,2.75,0)],BODY,(0,20,0),15)
UP=K([(-.3,-.9,0),(-1.0,.5,.05),(-1.65,1.9,.1),(-1.45,3.1,.1),(-.75,3.6,.1)],flow(-.3,.25,.10),(0,34,0),46,1.)
HIT=K([(.3,-.9,0),(1.0,.1,0),(1.9,.85,0),(2.7,.95,0),(3.3,.65,0)],flow(.5,-.25,-.15,.95),(0,-4,0),4,-.6)
COIL=K([(.6,-.9,-.9),(-.3,.1,-.9),(-.7,1.3,-.5),(-.1,2.1,-.1),(.6,2.2,.1)],[(1.6,-.5,-.2),(2.1,.15,.9),(1.3,.35,2.3),(-.5,.40,2.75),(-2.2,.45,1.9),(-2.9,.55,.1),(-2.3,.6,-1.7),(-.8,.65,-2.5),(.8,.7,-2.3),(1.9,.8,-1.4),(2.2,.8,-.3),(2.0,1.0,.6)],(-14,16,0),12,.5)
ROAR=K([(0,-.9,0),(-.5,.5,0),(-.65,1.75,0),(-.05,2.55,0),(.7,2.5,0)],flow(-.1,.1,.05),(0,22,0),56,.7)
def extra(d):
    f=float(d['mane'][0]);return {'ManeT':turn(0,-16*f),'ManeL':turn(-16*f,0),'ManeR':turn(16*f,0),'Chin':turn(0,12*f)}
def shift(k,**o):return {**k,**o}
def clips():
    beat=beat_of('02-Tripo/serpentine/march--boss_magma_wyrm.glb','tripo::Spine_0',sweep=True);S='ManeT','ManeL','ManeR','Chin'
    fan={'ManeT':lambda b,t:turn(0,3*b(t-.3)),'ManeL':lambda b,t:turn(-4*b(t-.35),0),'ManeR':lambda b,t:turn(4*b(t-.35),0),'Chin':lambda b,t:turn(0,4*b(t-.45))}
    o={'swim':W.swim(beat,6.5,3.2,1.25,more=fan)};act=lambda keys,sec,lag=.05:W.act(keys,sec,lag,extra)
    gather=shift(UP,neck=[(-.4,-.9,0),(-1.2,.5,.1),(-1.95,1.8,.15),(-1.9,3.0,.1),(-1.2,3.65,.1)],look=(0,40,0),jaw=[54],mane=[1.2])
    lunge=shift(HIT,neck=[(.2,-.9,0),(.5,.5,0),(1.1,1.6,0),(2.1,1.9,0),(2.95,1.75,0)],look=(0,12,0),jaw=[50],mane=[.2])
    after=shift(HIT,neck=[(.3,-.9,0),(1.0,.0,0),(1.95,.65,.05),(2.95,.65,.1),(3.4,.30,.15)],look=(6,-10,5),jaw=[8],mane=[-.8])
    back=shift(REST,neck=[(.1,-.9,0),(.2,.4,.05),(.35,1.5,.1),(1.0,2.1,.1),(1.75,2.1,.05)],look=(-4,14,0),jaw=[14],mane=[-.2])
    o['blow']=act([(0,REST),(.28,UP),(.42,gather),(.508,lunge),(.55,HIT),(.64,after),(.82,back),(1,REST)],2.4)
    # Breath: he fills his chest, then pours the cold out along the water, sweeping his head across it.
    fill=shift(UP,neck=[(-.3,-.9,0),(-1.1,.6,0),(-1.5,2.0,0),(-.9,3.1,0),(-.1,3.3,0)],look=(0,10,0),jaw=[4],mane=[1.3])
    pour=lambda y:shift(ROAR,neck=[(.2,-.9,0),(.35,.4,0),(.75,1.5,y*.01),(1.6,1.95,y*.015),(2.4,1.75,y*.02)],look=(y,8,0),jaw=[58],mane=[.2])
    o['cast']=act([(0,REST),(.30,shift(fill,look=(0,16,0))),(.42,fill),(.52,pour(0)),(.62,pour(-13)),(.76,pour(13)),(.88,shift(pour(0),jaw=[30])),(1,REST)],2.8)
    o['breath']=act([(0,ROAR),(.25,shift(ROAR,look=(8,25,4),jaw=[50])),(.5,ROAR),(.75,shift(ROAR,look=(-8,23,-4))),(1,ROAR)],1.6,0)
    o['coil']=W.still(COIL,extra);o['hurt']=W.still(K([(0,-.9,0),(-.8,.5,.3),(-1.3,1.7,.6),(-1.0,2.6,.9),(-.3,2.9,1.0)],flow(-.3,.2,.15),(20,34,-22),42,1.3),extra)
    rear=shift(UP,neck=[(-.2,-.9,0),(-.7,.7,0),(-1.0,2.2,.1),(-.7,3.5,.3),(-.1,4.1,.5)],look=(12,46,-10),jaw=[58],mane=[1.4]);over=K([(-.1,-.9,0),(-.2,.5,.6),(.0,1.4,1.5),(.6,1.5,2.4),(1.2,1.0,3.0)],flow(-.2,-.3,.1),(-35,0,45),48,.3)
    dead=K([(-.1,-.9,0),(0,-.1,.8),(.3,.2,1.7),(.9,.15,2.5),(1.5,-.1,3.1)],flow(-.1,-1.0,.1),(-42,-12,80),40,-.3);o['death']=act([(0,REST),(.28,rear),(.62,over),(1,dead)],1.6);return o
if __name__=='__main__':run('dragon',2,W,build,clips,{'REST':REST,'UP':UP,'HIT':HIT,'COIL':COIL,'ROAR':ROAR},extra,DO)
