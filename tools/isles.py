"""Islands met in battle, six for each of the eight seas, built from the same kit and light as the
chart so that both worlds match.  python tools/isles.py [sea ...]
Round enough for the circular shore used by the fight and by the surf."""
import sys
import atlas_world as W
from atlas_world import *
W.ROUGH=.055
W.room=lambda x,d:9.
from coast import cottage,lighthouse,treasure,crate,lamp,windmill
REACH={'port':6.35,'village':5.9,'lagoon':5.1,'arch':3.25,'palma':2.45,'palmb':2.45}
C=['b45cff','5de0ff','ff5fc4']
J=('2f7a3a','468f38','256b3c')
def r(a,b):return W.rng.uniform(a,b)
def part(fn,x,d,y,yaw=0,s=1.,*k,**kw):
    with at(x,d,y,yaw,s):fn(*k,**kw)
def ringed(k,rad,fn,a0=0.,arc=tau):
    """Things set round the rim. Angle 0 is east, pi/2 is away from the reader."""
    for i in range(k):
        a=a0+arc*(i+.5)/k+r(-.12,.12);fn(cos(a)*rad*r(.92,1.06),sin(a)*rad*r(.92,1.06))
def tufts(R,h,k,fn):
    for i in range(k):
        a=i*2.4+r(0,.6);q=R*.78*np.sqrt((i+.5)/k);fn(cos(a)*q,sin(a)*q,h)
def boulders(R,k,s=.4,c=None,tall=1.):
    for i in range(k):
        a=i*2.4+r(0,.7);rock(cos(a)*R*r(.97,1.05),sin(a)*R*r(.97,1.05),s*r(.6,1.25),c,tall=tall*r(.8,1.2))
def flowers(R,h,k,cs):
    for i in range(k):
        a=r(0,tau);q=R*np.sqrt(r(.05,.5));p=v(cos(a)*q,h+.05,-sin(a)*q);lump(p,(.10,.09,.10),cs[i%len(cs)],7)
def chest(x,d,y,s=.8,yaw=.0):part(treasure,x,d,y,yaw,s)
def torch(x,d,y,c='ffb04a'):lantern(x,d,y,1.25,c)
def dock(R,yaw=0.,n=6):
    a=-pi/2+yaw;jetty(cos(a)*(R*.90),sin(a)*(R*.90),-yaw if yaw else 0,n)
# ------------------------------------------------------------------ one set per sea
def coral(kind,R):
    if kind=='palma':
        isle(0,0,R,.45,seed=1);grove(-.1,.5,.45,1.5,4,palm,s=1.12);chest(.35,-.85,.42,.62,-.25);flowers(R*.8,.45,7,('ff7fa8','ffd84a','fff6e8'));boulders(R,6,.34,'d9a877')
    elif kind=='palmb':
        isle(0,0,R,.5,seed=4);palm(-1.,.7,.5,1.25,2.6);palm(.9,.9,.45,1.,.5);part(cottage,.15,-.1,.5,.25,.72,'2b8fa0');bush(1.2,-.7,.4,.42);bush(-1.3,-.6,.4,.36);dock(R,.25,5);boulders(R,4,.3,'d9a877')
    elif kind=='arch':
        isle(0,.2,R*.98,.4,seed=2);arch(0,.9,1.7,2.1,'d3a06c',.12);palm(-1.9,-.3,.35,1.05);palm(2.,.2,.35,.9);flag(1.5,1.4,2.3,1.5,'e2453a');bush(.6,-1.2,.35,.4);boulders(R,8,.42,'cf9a68');flowers(R*.8,.4,6,('ff7fa8','fff6e8'))
    elif kind=='lagoon':
        isle(0,0,R,.55,seed=6);isle(-1.2,1.5,2.7,1.9,True,seed=2);brook(-1.2,1.5,2.7,1.9,2,-1.15,1.1);grove(-1.4,2.,2.,1.8,5,palm,s=1.1);palm(2.8,-.4,.5,1.2);palm(3.,1.2,.5,1.);palm(-3.2,-1.6,.5,1.);hut(1.9,-1.9,.5,1.25,-.3,'d9a066','cf5a3c');bush(.6,-2.6,.5,.5);chest(-1.9,-2.7,.5,.6,.3);boulders(R,9,.45,'d9a877');flowers(R*.8,.55,10,('ff7fa8','ffd84a'))
    elif kind=='village':
        isle(0,0,R,.6,seed=3);part(cottage,-2.3,1.6,.6,.2,1.,'d5553a',True);part(cottage,1.9,2.,.6,-.25,1.,'2b8fa0',False,True);part(cottage,.1,-.6,.6,.05,.85,'e0a33c');grove(0,3.9,.6,1.3,3,palm,s=1.25);palm(-4.3,.2,.5,1.2);palm(4.2,.2,.5,1.2);palm(3.2,-2.4,.5,1.);dock(R,0,8);part(crate,-1.3,-3.1,.6,.4,.7);part(crate,-1.9,-2.7,.6,-.2,.6);flag(3.,-1.2,.6,2.2,'e2453a');[bush(x,d,.55,.45) for x,d in((-3.4,-1.6),(1.7,-2.4),(-.9,1.2),(3.9,1.6))];boulders(R,10,.45,'d9a877');flowers(R*.8,.6,12,('ff7fa8','ffd84a','fff6e8'))
    else:harbour(R,'d5553a','2b8fa0',palm,'d9a877')
def harbour(R,c1,c2,tree_fn,stone,snow=None,flagc='e2453a',**kw):
    """Home waters: a lighthouse on a knoll, two houses, a long pier."""
    isle(0,0,R,.6,seed=2);isle(-2.5,2.3,2.3,1.35,True,seed=5);part(lighthouse,-2.5,2.4,1.4,0,.62)
    part(cottage,1.4,2.3,.6,-.2,1.05,c1,True);part(cottage,3.4,-.4,.6,-.5,.9,c2,False,True);part(cottage,-3.,-1.4,.6,.45,.82,c2)
    dock(R,0,10);dock(R,.62,6);[part(crate,x,d,.6,q,s) for x,d,q,s in((-.9,-3.6,.3,.75),(-1.5,-3.3,.9,.6),(1.1,-3.5,-.3,.7))]
    for x,d in((3.4,3.),(-.4,4.4),(4.7,1.4),(-4.6,.4),(2.6,-3.)):tree_fn(x,d,.55,1.15,**kw)
    part(lamp,-.75,-4.6,.5,0,1.);part(lamp,.75,-4.6,.5,0,1.);flag(-1.1,-1.,.6,2.6,flagc);boulders(R,12,.48,stone)
def jungle(kind,R):
    T=lambda x,d,y=.4,s=1.,**k:tree(x,d,y,s*1.1,c=J)
    if kind=='palma':isle(0,0,R,1.1,True,seed=2);tufts(R*.9,1.15,6,lambda x,d,y:T(x,d,y));brook(0,0,R,1.1,2,-1.2,.8);boulders(R,5,.35)
    elif kind=='palmb':isle(0,0,R,.45,seed=7);ribs(-.1,.1,.42,.72,.4);palm(1.3,1.1,.4,1.1);T(-1.3,1.3,.4);bush(-1.5,-.8,.4,.4,J);boulders(R,6,.36)
    elif kind=='arch':
        isle(0,0,R,.5,seed=5)
        for i in range(6):a=.25+i*.52;spire(cos(a)*2.1,sin(a)*1.7+.3,.62,1.7+1.3*sin(i*1.7)**2,'74584a',4)
        ribs(.1,-1.1,.45,.6,.1);T(-2.2,-.6,.4,.8);bush(2.1,-1.,.45,.45,J)
    elif kind=='lagoon':isle(0,0,R,.6,seed=3);isle(.4,1.1,3.5,2.7,True,seed=9);brook(.4,1.1,3.5,2.7,9,-1.35,1.5);tufts(3.3,2.85,10,lambda x,d,y:T(x+.4,d+1.3,y));[T(x,d,.55,1.) for x,d in((-3.7,-.9),(3.9,-1.),(-2.6,-2.8))];hut(2.5,-2.6,.6,1.2,-.35,'8a6a45','7f9b45');bush(-1.4,-3.3,.55,.5,J);boulders(R,10,.45)
    elif kind=='village':
        isle(0,0,R,.6,seed=1)
        for x,d,q in((-2.6,1.2,.3),(0,2.4,0),(2.7,1.,-.3),(-1.5,-1.6,.2),(1.9,-1.8,-.2)):hut(x,d,.6,1.65,q,'8a6a45',('7f9b45','a98b4a')[int(d>0)])
        [T(x,d,.55,1.2) for x,d in((-4.3,1.5),(-3.3,3.3),(-1.3,4.3),(1.5,4.4),(3.7,3.),(4.5,.6),(-4.3,-1.5))];flag(.1,.2,.6,3.,'d8c39a');torch(-.8,-2.9,.6);torch(.8,-2.9,.6);dock(R,0,7);boulders(R,10,.45)
    else:harbour(R,'5f7f3a','8a5a34',T,'8a6246',flagc='d8c39a')
def storm(kind,R):
    S='58617f'
    if kind=='palma':isle(0,0,R,1.,True,seed=3);spire(-.5,.6,1.,4.,S,6);spire(.9,.2,.7,2.6,S);deadtree(-1.,-.9,.95,.9);boulders(R,6,.4,S,1.4)
    elif kind=='palmb':isle(0,0,R,.5,seed=5);wreck(.1,-.1,.5,.42,.15,.72,.25,'7d7f8c');lantern(-1.4,-.6,.45,1.4,'ffd27a');deadtree(1.3,1.1,.45,1.);boulders(R,6,.38,S,1.3)
    elif kind=='arch':isle(0,0,R,.8,True,seed=8);arch(0,.7,1.8,2.6,S,.15);spire(2.,1.5,.8,3.6,S,5);lantern(-1.8,-1.,.8,1.4,'ffd27a');boulders(R,8,.45,S,1.5)
    elif kind=='lagoon':isle(0,0,R,1.9,True,seed=4);spire(-1.9,1.8,1.4,5.2,S,6);spire(.6,2.5,1.1,3.8,S);put('coast34_wall',1.6,-.7,1.6,.2,.8);deadtree(-2.6,-1.6,1.9,1.2);torch(-.4,-2.6,1.9,'ffd27a');boulders(R,11,.5,S,1.5)
    elif kind=='village':
        isle(0,0,R,.9,seed=2);put('coast34_wall',-2.2,1.7,.6,.2,.85);put('coast34_wall',2.5,2.1,.6,-.2,.72);part(cottage,.4,-.5,.9,-.1,1.,'46527e',True);part(cottage,-3.1,-1.7,.85,.4,.8,'5a6a94');spire(.2,4.1,1.2,4.6,S,6)
        lantern(-1.2,-3.1,.8,1.6,'ffd27a');lantern(1.6,-3.1,.8,1.6,'ffd27a');deadtree(3.8,-1.,.85,1.2);dock(R,0,7);boulders(R,12,.5,S,1.4)
    else:harbour(R,'46527e','5a6a94',lambda x,d,y,s:deadtree(x,d,y,s),S,flagc='8fa0cc')
def ice(kind,R):
    if kind=='palma':isle(0,0,R,.5,seed=3);tufts(R*.8,.5,5,lambda x,d,y:pine(x,d,y,1.1));crystal(1.2,-1.,.45,.5,'8fe9ff',3);[floe(cos(a)*3.1,sin(a)*3.1,r(.25,.5)) for a in(.6,2.2,3.6,5.2)]
    elif kind=='palmb':berg(0,.2,R*.92,4.4,5);[floe(cos(a)*2.9,sin(a)*2.9,r(.3,.6)) for a in(.2,1.5,3.,4.1,5.4)]
    elif kind=='arch':isle(0,0,R,.5,seed=6);berg(-1.3,.9,1.5,3.8,2);berg(1.6,1.,1.2,2.8,7);crystal(.4,-1.,.45,.9,'8fe9ff',5);pine(-2.,-1.,.45,1.);[floe(cos(a)*3.9,sin(a)*3.9,r(.3,.6)) for a in(.4,2.5,4.4,5.5)]
    elif kind=='lagoon':isle(0,0,R,.6,seed=2);isle(-.7,1.4,3.1,2.1,True,seed=6);tufts(2.8,2.2,6,lambda x,d,y:pine(x-.7,d+1.6,y,1.1));berg(2.9,1.,1.4,3.6,4);hut(1.4,-2.1,.6,1.4,-.2,'a8653c','f4fbff');pine(-3.3,-1.5,.55,1.2);crystal(-1.2,-2.9,.55,.6,'8fe9ff');boulders(R,7,.45,'a9d6ec')
    elif kind=='village':
        isle(0,0,R,.6,seed=4);part(cottage,-2.3,1.3,.6,.2,1.,'eaf6ff',True);part(cottage,2.1,1.7,.6,-.25,1.,'dcefff',False,True);part(cottage,.1,-1.2,.6,.05,.85,'f4fbff')
        [pine(x,d,.55,s) for x,d,s in((-4.3,.2,1.2),(-3.5,3.1,1.3),(-.9,3.7,1.4),(1.,4.4,1.2),(4.2,2.6,1.3),(4.5,-.4,1.1),(-3.6,-2.2,1.),(3.1,-2.4,1.))];torch(-1.,-3.3,.6);torch(1.,-3.3,.6);dock(R,0,7);[floe(cos(a)*6.6,sin(a)*6.6,r(.4,.8)) for a in(.3,1.4,2.7,3.8,5.6)]
    else:
        harbour(R,'eaf6ff','dcefff',lambda x,d,y,s:pine(x,d,y,s),'a9d6ec',flagc='4aa6d8');[floe(cos(a)*7.,sin(a)*7.,r(.4,.8)) for a in(.3,1.2,2.4,3.6,5.5)]
def cone(x,d,r0,h):
    """A small cone with a burning mouth."""
    n=16;a=np.arange(n)*tau/n;pr=None
    for k,(w,y) in enumerate(((1.,.0),(.8,h*.22),(.58,h*.55),(.38,h),(.29,h*.95),(0,h*.9))):
        q=[v(x+r0*w*(1+.08*sin(5*t))*cos(t),y+(r(-.06,.06) if 0<k<4 else 0),-d-r0*w*(1+.08*sin(5*t))*sin(t)) for t in a]
        if pr:
            for i in range(n):hot=k>3 or (k in(1,2,3) and i in(11,12,4));face('ff8a22' if hot else shade(('3b2d33','4a353c','2f2530')[i%3],.1),pr[i-1],pr[i],q[i],q[i-1],wind=LAVA if hot else 0)
        pr=q
def fire(kind,R):
    D=lambda x,d,y,s=1.:deadtree(x,d,y,s,'2c2024')
    if kind=='palma':isle(0,0,R,.5,seed=2);cone(0,.5,1.7,2.3);crack(.2,-1.2,.56,1.8,.2);D(-1.5,-.7,.45,.8);boulders(R,7,.4,'4a3238',1.4)
    elif kind=='palmb':isle(0,0,R,1.1,True,seed=5);spire(-.7,.7,.8,2.8,'4a3238');spire(.7,.9,.6,2.,'4a3238');crack(0,-.7,1.2,2.2,.1);crack(.9,-.1,1.22,1.2,1.1);boulders(R,7,.42,'4a3238',1.5)
    elif kind=='arch':isle(0,0,R,.6,seed=3);arch(0,.8,1.8,2.4,'4a3238',.1);crack(-.2,-.9,.68,2.6,.1);crack(1.4,-.1,.68,1.4,.9);D(-2.1,-.4,.55,1.);boulders(R,9,.45,'4a3238',1.5)
    elif kind=='lagoon':isle(0,0,R,.6,seed=7);cone(-.5,1.2,3.1,4.);crack(-1.6,-2.6,.68,2.4,.2);crack(2.4,-1.6,.68,1.8,-.6);D(3.4,.6,.6,1.3);D(-3.6,-1.2,.6,1.1);boulders(R,11,.5,'4a3238',1.5)
    elif kind=='village':
        isle(0,0,R,.6,seed=6);cone(-2.4,2.3,2.2,3.);part(cottage,2.1,1.5,.6,-.2,1.,'6b2d28',True);part(cottage,.1,-1.,.6,.1,.85,'7d3a2c');put('coast34_wall',-3.,-1.4,.55,.3,.6,tint='6a4a50')
        crack(1.9,-2.4,.7,2.2,.3);D(4.2,.4,.55,1.3);D(.6,4.2,.6,1.4);torch(-1.,-3.2,.6,'ff8a2a');torch(1.,-3.2,.6,'ff8a2a');dock(R,0,7);boulders(R,12,.5,'4a3238',1.4)
    else:harbour(R,'7d3a2c','6b2d28',lambda x,d,y,s:D(x,d,y,s),'4a3238',flagc='ff8a2a');crack(.9,.3,.75,2.,.4)
def ghost(kind,R):
    G='6d766f'
    if kind=='palma':isle(0,0,R,.5,seed=2);[grave(-1.2+.8*(i%4)+r(-.1,.1),-1.+.9*(i//4),.48,.95) for i in range(8)];deadtree(-.9,1.3,.5,1.3);lantern(1.4,.9,.45,1.4);boulders(R,5,.36,G)
    elif kind=='palmb':isle(0,0,R,.45,seed=4);wreck(0,.1,2.6,.4,.1,.75,.25);lantern(1.5,-.8,.4,1.4);boulders(R,7,.38,G,1.2)
    elif kind=='arch':isle(0,0,R,.55,seed=3);arch(0,.8,1.8,2.4,G,-.15);deadtree(-2.1,-.3,.5,1.1);[grave(x,-1.3,.5,.95) for x in(-.9,0,.9)];lantern(1.9,-.4,.5,1.5);boulders(R,8,.42,G)
    elif kind=='lagoon':isle(0,0,R,.6,seed=5);skullrock(-.4,.9,.98,'8f9a90','86ffae');deadtree(2.9,.9,.6,1.6);deadtree(-3.5,-.5,.6,1.2);[grave(1.6+.9*(i%2),-1.6-1.*(i//2),.58) for i in range(4)];lantern(-2.4,-2.4,.55,1.5);lantern(.7,-3.1,.55,1.4);boulders(R,10,.45,G)
    elif kind=='village':
        isle(0,0,R,.6,seed=1);put('house8',-1.9,1.7,.6,.3,.95,tint='8b9a8c');part(cottage,2.2,1.6,.6,-.3,.95,'4d6660');part(cottage,1.2,-1.6,.6,.15,.8,'5d7a6d')
        [grave(-3.6+.95*(i%3),-1.2-1.*(i//3),.58) for i in range(6)];deadtree(-4.2,1.2,.55,1.5);deadtree(.3,4.2,.6,1.6);deadtree(4.3,-.3,.55,1.3);lantern(-.6,-3.2,.6,1.6);lantern(3.4,-2.,.6,1.5);dock(R,0,7);boulders(R,11,.46,G)
    else:harbour(R,'5d7a6d','4d6660',lambda x,d,y,s:deadtree(x,d,y,s),G,flagc='9fc4ae')
def temple_sea(kind,R):
    M='d9cdb4';B=('3fa88a','62c49a')
    if kind=='palma':isle(0,0,R,.6,seed=6);[column(1.45*cos(a),.2+1.25*sin(a),.55,1.7,.18,broken=i in(1,4)) for i,a in enumerate(np.arange(7)*tau/7)];crystal(0,.2,.6,.55,'6ff4ff',4);bush(-1.3,-1.1,.5,.38,B);boulders(R,5,.34,M)
    elif kind=='palmb':isle(0,0,R,1.3,True,seed=2);trident(0,.3,1.3,2.5,.72);bush(-1.1,-.5,1.35,.42,B);bush(1.2,-.3,1.35,.38,B);brook(0,0,R,1.3,2,-1.5,.9);boulders(R,5,.34,M)
    elif kind=='arch':isle(0,0,R,.6,seed=5);column(-1.4,.7,.55,2.4,.26);column(1.4,.7,.55,2.4,.26);box(v(0,3.2,-.7),(3.7,.34,.75),'f4ead2');box(v(0,3.42,-.7),(3.9,.12,.9),'f0c04e');[column(q*2.2,-.7,.5,1.2,.18,broken=True) for q in(-1,1)];bush(0,1.7,.6,.6,B);boulders(R,7,.4,M)
    elif kind=='lagoon':isle(0,0,R,.6,seed=3);isle(-.2,1.2,3.5,2.3,True,seed=4);temple(-.2,1.6,2.4,1.35,.1);brook(-.2,1.2,3.5,2.3,4,-1.55,1.6);[column(q*3.6,-1.3,.55,1.6,.2,broken=q>0) for q in(-1,1)];[bush(x,d,.55,.5,B) for x,d in((-2.2,-3.),(2.4,-2.8),(4.,.6))];boulders(R,8,.42,M)
    elif kind=='village':
        isle(0,0,R,.6,seed=2);temple(0,1.9,.65,1.7,0.);[column(q*1.5,x,.6,1.7,.19) for q in(-1,1) for x in(-3.1,-1.6,-.2)];trident(-3.8,.6,.6,2.4,.7);part(cottage,3.7,-.4,.6,-.45,.8,'2f9fb0');[bush(x,d,.6,.55,B) for x,d in((-3.6,-2.),(3.2,-2.7),(4.4,1.8),(-3.2,3.3),(2.9,3.6))];dock(R,0,7);boulders(R,10,.44,M)
    else:harbour(R,'2f9fb0','f0c04e',lambda x,d,y,s:palm(x,d,y,s,c=('2f9f86','55c49a')),M,flagc='2f9fb0')
def abyss(kind,R):
    S='4a3a86'
    if kind=='palma':isle(0,0,R,.8,True,seed=1);crystal(0,.3,.8,1.35,C[0],6);crystal(-1.2,-.8,.8,.55,C[1],3);crystal(1.3,-.6,.8,.6,C[2],3);boulders(R,5,.38,S,1.4)
    elif kind=='palmb':isle(0,0,R,.6,seed=6);spire(-.6,.8,.95,3.8,S,6);spire(.9,.8,.7,2.6,S);crystal(.2,-.8,.55,.8,C[1],5);boulders(R,6,.4,S,1.5)
    elif kind=='arch':isle(0,0,R,.6,seed=4);arch(0,.8,1.8,2.5,S,.1);crystal(0,.7,.6,1.1,C[2],5);crystal(-2.1,-.7,.55,.7,C[0],4);crystal(2.1,-.6,.55,.6,C[1],4);boulders(R,8,.44,S,1.5)
    elif kind=='lagoon':isle(0,0,R,.6,seed=7);isle(-.4,1.2,3.3,2.4,True,seed=3);crystal(-.4,1.7,2.4,1.9,C[0],7);spire(-2.5,2.1,1.1,5.,S,6);crystal(2.9,-.8,.55,1.2,C[1],5);crystal(-1.6,-2.9,.55,.8,C[2],4);boulders(R,10,.5,S,1.5)
    elif kind=='village':
        isle(0,0,R,.6,seed=5);spire(-2.3,2.2,1.5,5.6,S,7);spire(2.6,2.6,1.2,4.4,S,6);arch(.1,1.5,1.7,2.6,S,0.);crystal(.1,1.5,.6,1.3,C[2],6);crystal(-3.2,-1.2,.55,1.,C[1],5);crystal(3.3,-1.1,.55,1.1,C[0],5);[column(q*1.3,-2.3,.6,1.5,.2,'8d7fd0',False,q>0) for q in(-1,1)];put('coast34_wall',0,-.6,.5,.2,.55,tint='5a4a9a');dock(R,0,6);boulders(R,11,.5,S,1.5)
    else:harbour(R,'6a4ac0','4a3a9a',lambda x,d,y,s:crystal(x,d,y,.75*s,C[int(abs(x*3))%3],4),S,flagc='c070ff')
SETS=[coral,jungle,storm,ice,fire,ghost,temple_sea,abyss]
# Dim seas are lifted: in battle an island must still read against dark water.
LIFT=[1.,1.06,1.22,1.,1.2,1.2,1.,1.18]
def refine(tri,col,most=.85):
    """Corner light needs corners: cut every long edge of the ground."""
    for _ in range(6):
        e=np.linalg.norm(np.roll(tri,-1,1)-tri,axis=-1);k=e.argmax(1);cut=(e.max(1)>most)&(col[:,0,3]<FLOW)&(np.abs(np.cross(tri[:,1]-tri[:,0],tri[:,2]-tri[:,0])[:,1])>.12)
        if not cut.any():break
        t,j=tri[cut],k[cut];n=np.arange(len(t));a,b,c=t[n,j],t[n,(j+1)%3],t[n,(j+2)%3];m=(a+b)*.5
        tri=np.concatenate([tri[~cut],np.stack([a,m,c],1),np.stack([m,b,c],1)]);col=np.concatenate([col[~cut],col[cut],col[cut]])
    return tri.astype('f'),col
def make(z):
    for j,(kind,R) in enumerate(REACH.items()):
        W.sea=z;W.rng=np.random.default_rng(400+z*10+j);geo.R.seed(700+z*10+j);chunks.clear();shores.clear()
        SETS[z](kind,R);take();tri=np.concatenate([c[0] for c in chunks]).astype('f');col=np.concatenate([c[1] for c in chunks])
        # Only the fixed battle pitch and the low victory shot look at these.
        tri,col=light(*refine(tri,col),z);c=col.astype(float);k=(c[:,0,3]<FLOW);c[k,:,:3]*=LIFT[z];write('isle%d_%s'%(z,kind),tri,np.clip(c,0,255).astype('u1'))
if __name__=='__main__':
    for q in sys.argv[1:] or range(8):make(int(q))
