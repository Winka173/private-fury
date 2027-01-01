"""The Star Eater. blender -b --factory-startup --python tools/beast_eater.py -- [look|top|clips|export]
What sat down in the empty place of the Mother Star: a giant of black and violet crystal, a white mask without a mouth,
because the mouth is in the chest. Behind the head stands the eclipse with ten star pieces on its ring, one of each ruler.
Four arms: two raised, two resting on the clouds. Shoulders and waist fray into rags of darkness. Poses are our own."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from wyrm import *
DO=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['look']
VOID,DARK,DUSK,PLUM,LILAC,EDGE='0a0716','171030','291c4e','3c2a74','5c44ae','9a86f0'
BONE,PALE,ASH='fffaf0','efe4f0','b8a8d0';CORE,FLAME,GOLD='fff6d2','ffdc84','ffb648'
# One piece of every ruler, in the order they fell
PIECES=('ff5a4a','3fd0b0','a070ff','8fdcff','ff9a3c','7be08a','4ac8ff','e860e0','ff9fc8','ffd24a')
RIG={'Root':(None,(0,.2,0),(0,1.0,0)),'Waist':('Root',(-.05,.9,0),(.0,2.0,0)),'Chest':('Waist',(.0,2.0,0),(.0,3.7,0)),'Neck':('Chest',(.15,4.05,0),(.35,4.6,0)),'Head':('Neck',(.35,4.6,0),(.5,6.0,0)),
    'Maw':('Chest',(1.25,2.95,0),(1.9,3.2,0)),'Halo':('Chest',(-.75,4.3,0),(-1.3,6.1,0)),'Ring':('Halo',(-1.45,5.75,0),(-.9,6.4,0))}
O=A(-1.45,5.75,0);N=unit(A(.80,.60,0));U=unit(A(-.60,.80,0));S_=A(0,0,1);BIG=2.55      # the eclipse: middle, where it looks, its up
on=lambda a,r,h=0.:O+(U*cos(a)+S_*sin(a))*r+N*h
for k in range(10):a=tau*k/10;RIG['S%d'%k]=('Ring',tuple(on(a,BIG)),tuple(on(a,BIG+.7)))
HIGH=[A(.05,3.75,1.45),A(-.25,4.35,3.35),A(1.05,5.75,4.55),A(1.95,6.35,4.35)]          # shoulder, elbow, wrist, knuckles
LOW=[A(.35,2.35,1.15),A(1.05,1.75,2.95),A(3.05,1.05,3.25),A(4.05,.80,2.95)]
q_=lambda p,s:(float(p[0]),float(p[1]),float(p[2])*s)
for n,s in(('L',-1),('R',1)):
    for h,J in(('High',HIGH),('Low',LOW)):
        RIG[h+n+'_0']=('Chest',q_(J[0],s),q_(J[1],s));RIG[h+n+'_1']=(h+n+'_0',q_(J[1],s),q_(J[2],s));RIG[h+n+'_2']=(h+n+'_1',q_(J[2],s),q_(J[3],s));RIG[h+n+'_3']=(h+n+'_2',q_(J[3],s),q_(J[3]+unit(J[3]-J[2]),s))
RAG=[[A(-.75,4.0,1.35),A(-1.55,3.0,2.05),A(-2.15,1.75,2.55),A(-2.75,.35,2.95)],[A(-.95,3.7,.55),A(-1.95,2.6,.85),A(-2.75,1.45,1.05),A(-3.60,.20,1.30)],[A(.15,1.7,1.20),A(.25,.95,1.95),A(.35,.45,2.75),A(.50,.05,3.45)]]
for n,s in(('L',-1),('R',1)):
    for i,J in enumerate(RAG):
        for k in range(3):RIG['Rag%s%d_%d'%(n,i,k)]=('Rag%s%d_%d'%(n,i,k-1) if k else ('Waist' if i==2 else 'Chest'),q_(J[k],s),q_(J[k+1],s))
band=lambda j,n,c:c[min(len(c)-1,min(j,n-1-j))]
step=lambda a,b,x:np.clip((x-a)/(b-a),0,1)**2*(3-2*np.clip((x-a)/(b-a),0,1))
def limb(a,b,rs,cols,t,n=6,up=(0,1,0)):
    a,b=A(*a),A(*b);d=unit(b-a);side=unit(np.cross(d,A(*up)));u=np.cross(side,d)
    return loft([[a+(b-a)*s+u*r*cos((k+.5)/n*tau)+side*r*sin((k+.5)/n*tau) for k in range(n+1)] for s,r in rs],lambda i,j:band(j,n,cols[i%len(cols)]),t)
def body(rings,n,cols,t):
    """rings: (x, y, half depth, half width), from below to the top. j runs from the front round to the back."""
    R=[[A(x+d*cos((k+.5)/n*tau),y,w*sin((k+.5)/n*tau)) for k in range(n+1)] for x,y,d,w in rings];return loft(R,lambda i,j:band(j,n,cols[i%len(cols)]),t)
def flat(r0,r1,n,col,t,h=0.,wave=None):
    T=[];C=[]
    for k in range(n):
        a,b=tau*k/n,tau*(k+1)/n;p,q=(r0,r0),(r1,r1)
        if wave:q=(r1*(1+wave*(k%2)),r1*(1+wave*((k+1)%2)))
        for tr in((on(a,p[0],h),on(a,q[0],h),on(b,q[1],h)),(on(a,p[0],h),on(b,q[1],h),on(b,p[1],h))):
            if np.linalg.norm(np.cross(tr[1]-tr[0],tr[2]-tr[0]))>1e-7:T.append(tr);C.append((*hexa(col(k) if callable(col) else col),t))
    return np.array(T),np.array(C)
def build():
    P=[];hide,fin_,horn_,glow=tag(HIDE),tag(FIN),tag(HORN),tag(GLOW)
    # Trunk: a column of dark crystal that opens into a broad chest
    def trunk(Q):y=Q[:,1];a,b=step(.5,1.5,y),step(1.7,2.5,y);return {'Root':1-a,'Waist':a*(1-b),'Chest':b}
    P.append((body([(-.1,-.5,1.50,1.75),(-.1,.30,1.05,1.25),(-.05,1.05,.78,.98),(.0,1.75,.84,1.05),(.02,2.45,1.10,1.48),(.0,3.15,1.20,1.85),(-.05,3.75,1.02,1.80),(-.02,4.15,.66,1.05),(.08,4.40,.42,.50)],14,
        [[DUSK,DARK,DARK,VOID,VOID,VOID,VOID],[PLUM,DUSK,DARK,DARK,VOID,VOID,VOID],[LILAC,PLUM,DUSK,DARK,DARK,VOID,VOID],[PLUM,PLUM,DUSK,DUSK,DARK,VOID,VOID],[PLUM,DUSK,PLUM,DUSK,DARK,DARK,VOID],[LILAC,PLUM,LILAC,PLUM,DUSK,DARK,VOID],[PLUM,LILAC,PLUM,DUSK,DARK,DARK,VOID],[DUSK,DARK,DUSK,DARK,VOID,VOID,VOID]],hide),trunk))
    # Crystals break out of the clouds all round the waist
    for k in range(13):
        a=k/13*tau;d=A(cos(a),0,sin(a));l=(1.0,.62,.84)[k%3];b=d*A(1.15,0,1.35);P.append((shard(b+A(0,-.35,0),b+d*.75*l+A(0,1.35*l,0),.30*(.7+.3*l),d,(EDGE if k%3==0 else LILAC,PLUM,DARK),hide,.7,.25),'Root'))
    # Plates of the belly and ribs of light between them
    for k,(y,w,x) in enumerate(((1.05,.52,.80),(1.55,.58,.88),(2.0,.66,1.06))):
        for s in(-1,1):P.append((shard((x,y+.02,s*.06),(x-.42,y+.34,s*(w+.45)),.17,(1,.25,.2*s),(LILAC,PLUM,DUSK),hide,.7,.4),'Waist' if k<2 else 'Chest'))
        P.append((shard((x+.10,y-.12,0),(x+.06,y+.30,0),.07,(1,0,0),(CORE,FLAME,GOLD),glow,.8,.5),'Waist' if k<2 else 'Chest'))
    # The mouth in the chest: a ring of crystal lips, teeth, and the light of all it ate
    c=A(1.34,3.06,0);n=unit(A(.86,.51,0));u=unit(np.cross(S_,n));p=lambda a,r,h=0.:c+(u*cos(a)+S_*sin(a))*r+n*h
    P.append((loft([[p(k/12*tau,r,h) for k in range(13)] for r,h in((1.24,-.42),(1.12,.16),(.88,.26),(.78,.06))],lambda i,j:[PLUM,EDGE if j%2 else LILAC,DARK][i],hide),'Chest'))
    P.append((loft([[p(k/12*tau,r,h) for k in range(13)] for r,h in((.84,.08),(.50,.10),(.0,.16))],lambda i,j:[GOLD if j%2 else 'ff9a3a',CORE][i],glow),'Maw'))
    for k in range(12):
        a=(k+.5)/12*tau;l=.52 if k%2 else .36;q=p(a,.86,.20);P.append((shard(q,p(a,.86-l,.30),.115,n,(BONE,PALE,ASH),horn_,.7,.2),'Chest'))
    # Shoulders: two great crystal plates with spikes that run outward and back
    for s in(-1,1):
        m=lambda x,y,z,s=s:A(x,y,z*s);nm='L' if s<0 else 'R'
        P.append((hull([(-.72,3.72,.20,.22),(-.38,3.92,.62,.66),(.10,4.0,.78,.82),(.55,3.86,.62,.62),(.86,3.62,.20,.20)],8,lambda i,j:band(j,8,[[PLUM,DUSK,DARK,VOID],[LILAC,PLUM,DUSK,DARK],[EDGE,LILAC,PLUM,DARK],[LILAC,PLUM,DUSK,DARK]][i]),hide),'Chest'));t,col=P.pop()[0];P.append(((t+m(0,0,1.62),col),'Chest'))
        for a,b,w in((m(.35,4.45,1.9),m(-.35,5.85,2.75),.26),(m(.0,4.35,2.25),m(-.75,5.05,3.45),.24),(m(.45,4.35,1.35),m(.20,5.35,1.60),.19),(m(-.30,4.40,1.45),m(-1.15,5.35,1.95),.22)):P.append((shard(a,b,w,(.6,.4,.5*s),(EDGE,LILAC,DUSK),hide,.8,.22),'Chest'))
        # Arms: knotted crystal, long forearms, hands like rakes
        for h,J,big in(('High',HIGH,1.),('Low',LOW,.88)):
            J=[m(*j) for j in J];z=h+nm
            P.append((limb(J[0],J[1],[(-.05,.44*big),(.25,.50*big),(.7,.36*big),(1.02,.30*big)],[[PLUM,DUSK,DARK],[LILAC,PLUM,DARK],[PLUM,DUSK,VOID]],hide,8),z+'_0'))
            P.append((blob(J[1],(.40*big,)*3,LILAC,hide,6,4),z+'_0'))
            P.append((limb(J[1],J[2],[(-.04,.30*big),(.22,.50*big),(.65,.42*big),(1.0,.26*big)],[[LILAC,DUSK,DARK],[EDGE,PLUM,DARK],[PLUM,DUSK,VOID]],hide,8),z+'_1'))
            out=unit(J[1]-(J[0]+J[2])/2);P.append((shard(J[1]+(J[2]-J[1])*.05,J[1]+out*1.05-(J[2]-J[1])*.10,.22*big,(0,1,0),(EDGE,LILAC,DUSK),hide,.8,.25),z+'_1'))
            d=unit(J[3]-J[2]);side=unit(np.cross(d,A(0,1,0)));up=np.cross(side,d)
            for r_ in(.30,.52):P.append((limb(J[2]-d*(r_-.10),J[2]-d*(r_-.22),[(0,.36*big),(1,.36*big)],[[FLAME,GOLD,GOLD]],glow,8),z+'_1'))
            P.append((limb(J[2],J[3],[(-.05,.27*big),(.4,.50*big),(1.02,.46*big)],[[LILAC,DUSK,DARK],[EDGE,PLUM,DARK]],hide,8),z+'_2'))
            for f in range(4):
                e=(f-1.5)*.27*big;a=J[3]+side*e-d*.05;l=(1.25,1.55,1.5,1.15)[f]*big;curl=-up*.42*l
                b=a+d*l*.52+side*e*.55+up*.06;P.append((limb(a,b,[(-.05,.17*big),(.5,.18*big),(1,.13*big)],[[LILAC,DUSK,VOID]],hide,5),z+'_3'));P.append((shard(b-d*.08,b+d*l*.62+side*e*.35+curl,.15*big,up,(BONE,PALE,ASH),horn_,.9,.15),z+'_3'))
            a=J[2]+d*.35-side*s*.40*big;P.append((limb(a,a-side*s*.55+d*.25-up*.1,[(0,.16*big),(1,.12*big)],[[LILAC,DUSK,VOID]],hide,5),z+'_2'));P.append((shard(a-side*s*.5+d*.2-up*.1,a-side*s*.85+d*1.0-up*.35,.13*big,up,(BONE,PALE,ASH),horn_,.9,.15),z+'_2'))
        # Rags of darkness
        for i,J in enumerate(RAG):
            J=[m(*j) for j in J];E=np.cumsum([0]+[np.linalg.norm(J[k+1]-J[k]) for k in range(3)])
            def hang(Q,J=J,E=E,i=i,nm=nm):
                s_=np.array([min((np.linalg.norm(q-(J[k]+(J[k+1]-J[k])*v)),E[k]+(E[k+1]-E[k])*v) for k in range(3) for v in np.linspace(0,1,7))[1] for q in Q]);a,b=step(E[1]-.4,E[1]+.4,s_),step(E[2]-.4,E[2]+.4,s_);return {'Rag%s%d_0'%(nm,i):1-a,'Rag%s%d_1'%(nm,i):a*(1-b),'Rag%s%d_2'%(nm,i):b}
            for w,o,l in((.62,A(0,0,0),1.),(.40,A(.25,-.05,.50*s),.82),(.36,A(-.20,-.05,-.45*s),.88)):
                R=[];f=lambda v:A(*[np.interp(v*E[-1]*l,E,[j[k] for j in J]) for k in range(3)])+o*min(1,.35+v);up=unit(A(-.7,.6,.3*s)) if i<2 else A(0,1,0)
                for v,wd in((0,.45),(.25,.95),(.5,1.),(.72,.72),(.88,.50),(1.,.02)):
                    d=unit(f(min(1,v+.05))-f(max(0,v-.05)));e=unit(np.cross(d,up));nn=np.cross(e,d);p0=f(v);R.append([p0+e*w*wd,p0-nn*w*wd*.22,p0-e*w*wd])
                P.append((loft(R,lambda i_,j:[DUSK,DARK,DARK,VOID,VOID][i_] if j else [PLUM,DUSK,DUSK,DARK,DUSK][i_],fin_),hang))
    # Neck and the mask: long, smooth, pale, tilted up to the viewer
    P.append((limb((.05,4.2,0),(.40,4.95,0),[(0,.46),(1,.40)],[[DUSK,DARK,VOID]],hide,8,(1,0,0)),'Neck'))
    H=lambda q:put(q,(.45,5.25,0),0,20,0,1.22)
    P.append((H(blob((-.12,.28,0),(.68,.82,.72),DARK,hide,10,7)),'Head'))
    f=lambda y,x,w,e:[A(x-e,y,-w),A(x-e*.30,y,-w*.62),A(x,y,-w*.18),A(x,y,w*.18),A(x-e*.30,y,w*.62),A(x-e,y,w)]
    P.append((H(loft([[A(.52,-.86,0)]*6,f(-.62,.60,.20,.10),f(-.25,.74,.46,.26),f(.15,.80,.62,.36),f(.50,.74,.68,.42),f(.85,.58,.60,.38),f(1.12,.34,.40,.25),[A(.10,1.30,0)]*6],lambda i,j:[BONE,BONE,BONE,BONE,BONE,PALE,PALE][i] if j==2 else ([PALE,BONE,PALE,BONE,PALE,PALE,ASH][i] if j in(1,3) else ASH),tag(HORN))),'Head'))
    for s in(-1,1):
        m=lambda x,y,z,s=s:A(x,y,z*s)
        P.append((H(shard(m(.84,.10,.07),m(.50,.52,.66),.21,(1,.1,.3*s),(VOID,VOID,VOID),hide,.34,.45)),'Head'))
        P.append((H(shard(m(.90,.16,.14),m(.60,.50,.58),.115,(1,.1,.3*s),(CORE,CORE,FLAME),tag(EYE),.8,.45)),'Head'))
        P.append((H(shard(m(.82,-.16,.30),m(.66,-.62,.16),.045,(1,0,.3*s),(DUSK,DARK,DARK),hide,.5,.4)),'Head'))
        # Horns in three sweeps, the crown of the thing
        for a,b,c_,r in((m(.20,1.05,.34),m(.05,2.05,.95),m(-1.00,2.95,.95),.26),(m(.0,.85,.58),m(-.1,1.45,1.65),m(-1.25,1.95,2.15),.24),(m(-.1,.45,.70),m(-.2,.50,1.60),m(-.95,.65,2.15),.19)):P.append((H(tube(arc(a,b,c_),lambda s_,r=r:.012+r*(1-s_)**.85,lambda u_,s_:[EDGE,LILAC,PLUM,DUSK,DARK,DUSK][int(u_*6)%6] if s_<.82 else FLAME,hide,6,7)),'Head'))
    P.append((H(shard(A(.62,.86,0),A(.15,1.75,0),.13,(1,.3,0),(CORE,FLAME,GOLD),tag(GLOW),.8,.3)),'Head'))
    # The eclipse
    P.append((flat(0,2.18,24,lambda k:VOID if k%2 else '120b24',fin_,-.05),'Halo'))
    P.append((flat(2.16,2.36,24,CORE,glow,.0),'Halo'));P.append((flat(2.36,2.58,24,lambda k:FLAME if k%2 else 'ffe7a6',glow,-.01),'Halo'))
    for k in range(40):
        a=k/40*tau;l=(.62,.28,.44,.26)[k%4];T=[];w=.075 if k%2 else .10;T=[(on(a-w,2.52),on(a,2.58+l),on(a+w,2.52))];P.append(((np.array(T),np.array([(*hexa(FLAME if k%2 else GOLD),glow)])),'Halo'))
    for k in range(10):
        a=tau*k/10;c_=hexa(PIECES[k]);o=on(a,BIG,.22);r=U*cos(a)+S_*sin(a)
        P.append((shard(o-r*.56,o+r*.98,.40,N,(mix(c_,'ffffff',.45),c_,c_*.78),glow,.9,.42),'S%d'%k))
    return P
# --- poses ------------------------------------------------------------------------------
# high and low: one arm is shoulder (sweep, up), elbow (sweep, up), hand (sweep, up), claws (close)
K=dict(root=(0,0,0),waist=(0,0,0),chest=(0,0,0),neck=(0,0,0),head=(0,0,0),highL=(0,)*7,highR=(0,)*7,lowL=(0,)*7,lowR=(0,)*7,rag=(0,0),way=(0,0,0))
def like(k,**o):return {**k,**o}
REST=like(K,highL=(0,-6,0,0,0,0,10),highR=(0,-6,0,0,0,0,10))
# Both high hands go up and back, then rake down in front
UP=like(K,root=(0,4,0),waist=(0,8,0),chest=(0,9,0),head=(0,4,0),highL=(-26,16,-30,20,-20,14,-16),highR=(-26,16,-30,20,-20,14,-16),lowL=(-10,8,-6,10,0,6,-6),lowR=(-10,8,-6,10,0,6,-6),rag=(8,8),way=(-.45,.35,0))
HIT=like(K,root=(0,-6,0),waist=(0,-9,0),chest=(0,-10,0),head=(0,12,0),highL=(52,-15,-5,-37,-45,2,14),highR=(52,-15,-5,-37,-45,2,14),lowL=(10,-4,8,-4,0,0,18),lowR=(10,-4,8,-4,0,0,18),rag=(-12,-16),way=(.60,-.25,0))
# It spreads all four arms and the mouth in the chest opens to the sky; then everything closes round what it has caught
CAST=like(K,root=(0,8,0),waist=(0,8,0),chest=(0,12,0),head=(0,8,0),highL=(-34,2,-14,10,-10,10,-24),highR=(-34,2,-14,10,-10,10,-24),lowL=(-40,34,-24,36,-10,24,-22),lowR=(-40,34,-24,36,-10,24,-22),rag=(14,18),way=(-.25,.70,0))
GRAB=like(K,root=(0,-3,0),waist=(0,-6,0),chest=(0,-6,0),head=(0,6,0),highL=(36,-16,20,-34,12,-10,36),highR=(36,-16,20,-34,12,-10,36),lowL=(26,10,34,12,20,4,40),lowR=(26,10,34,12,20,4,40),rag=(-10,-12),way=(.30,-.10,0))
COIL=like(K,root=(0,-4,0),waist=(0,-10,0),chest=(0,-10,0),head=(0,-16,0),highL=(52,-30,60,-10,20,0,40),highR=(52,-30,60,-10,20,0,40),lowL=(36,0,44,0,20,0,40),lowR=(36,0,44,0,20,0,40),way=(0,-.30,0))
def pose(d):
    v=lambda k,i=0:float(d[k][i]);o={b:turn(*d[k]) for b,k in(('Root','root'),('Waist','waist'),('Chest','chest'),('Neck','neck'),('Head','head'))}
    for n,s in(('L',-1),('R',1)):
        for h,k in(('High','high'),('Low','low')):
            a=k+n;o[h+n+'_0']=turn(s*v(a,0),0,-s*v(a,1));o[h+n+'_1']=turn(s*v(a,2),v(a,3));o[h+n+'_2']=turn(s*v(a,4),v(a,5));o[h+n+'_3']=turn(0,-v(a,6))
        for i in range(3):
            for k in range(3):o['Rag%s%d_%d'%(n,i,k)]=turn(0,-v('rag',min(k,1))*(.6 if i==2 else 1.)*(.8+.2*k))
    return o
def clips():
    C={};way=[];n=132
    for i in range(n+1):
        t=i/n;w=lambda a,l=0.:float(sin(tau*(t*a-l)))
        hi=lambda l:(5*w(1,l),-6+5*w(1,l+.1),6*w(1,l+.15),5*w(1,l+.2),7*w(1,l+.25),6*w(2,l),10+10*w(2,l+.2));lo=lambda l:(4*w(1,l),3*w(1,l+.1),5*w(1,l+.2),3*w(1,l+.2),4*w(1,l+.3),4*w(1,l+.35),4+9*w(2,l+.3))
        d=like(REST,root=(0,1.2*w(1),1.*w(1,.3)),waist=(2*w(1,.1),1.6*w(1,.05),0),chest=(2*w(1,.15),2.2*w(1,.12),1.5*w(1,.4)),neck=(3*w(1,.35),0,2*w(1,.2)),head=(5*w(1,.4),2.5*w(2,.1),3*w(1,.15)),highL=hi(0.),highR=hi(.35),lowL=lo(.5),lowR=lo(.85),rag=(4*w(1,.2),6*w(1,.35)),way=(0,.10*w(1,.05),0))
        q=pose({k:np.atleast_1d(np.array(x,float)) for k,x in d.items()})
        for b,x in q.items():C.setdefault(b,[]).append(x)
        way.append(Vector(d['way']))
    o={'idle':(tidy(C),way)};lag={'head':.5,'rag':1.4,'neck':.3,'lowL':.25,'lowR':.25};act=lambda keys,sec,late=.05:act_by(pose,keys,sec,lag,late)
    gather=like(UP,root=(0,6,0),chest=(0,13,0),highL=(-34,22,-36,26,-26,20,-24),highR=(-34,22,-36,26,-26,20,-24),way=(-.62,.50,0))
    past=like(HIT,root=(0,-8,0),chest=(0,-17,0),highL=(56,-24,-2,-42,-42,-6,24),highR=(56,-24,-2,-42,-42,-6,24),way=(.72,-.42,0));back=like(REST,chest=(0,3,0),highL=(8,-10,6,-4,4,0,12),highR=(8,-10,6,-4,4,0,12),way=(.05,.05,0))
    o['blow']=act([(0,REST),(.28,UP),(.42,gather),(.50,like(HIT,chest=(0,-2,0),waist=(0,-2,0),highL=(22,10,-14,-6,-22,6,-10),highR=(22,10,-14,-6,-22,6,-10),way=(.15,.15,0))),(.55,HIT),(.64,past),(.84,back),(1,REST)],2.6)
    o['cast']=act([(0,REST),(.28,like(CAST,way=(-.15,.45,0))),(.42,CAST),(.53,GRAB),(.62,like(GRAB,way=(.35,-.22,0))),(.84,back),(1,REST)],2.6)
    o['breath']=act([(0,CAST),(.25,like(CAST,chest=(7,13,0),head=(6,10,4))),(.5,CAST),(.75,like(CAST,chest=(-7,13,0),head=(-6,10,-4))),(1,CAST)],2.0,0)
    still=lambda k:act_by(pose,[(0,k),(1,k)],.1);o['coil']=still(COIL)
    o['hurt']=still(like(K,root=(6,8,-8),chest=(10,12,-6),head=(18,-10,-16),highL=(40,-6,50,10,20,0,30),highR=(-26,10,-20,10,-10,0,-10),lowL=(10,16,10,10,0,0,0),lowR=(-20,20,-14,14,0,0,0),way=(-.45,.1,.1)))
    rear=like(CAST,root=(0,12,-4),head=(0,26,0),way=(-.35,.9,0));over=like(K,root=(8,-10,14),waist=(0,-14,0),chest=(6,-18,8),head=(10,-26,10),highL=(40,-50,40,-50,10,-30,40),highR=(20,-56,20,-40,0,-20,40),lowL=(0,-10,0,-10,0,0,30),lowR=(0,-10,0,-10,0,0,30),rag=(-20,-26),way=(.2,-.9,.1))
    o['death']=act([(0,REST),(.28,rear),(.66,like(over,root=(5,-5,8),way=(.1,-.4,.1))),(1,over)],1.8,.07);return o
if __name__=='__main__':bench('eater',9,RIG,build,pose,{'REST':REST,'UP':UP,'HIT':HIT,'CAST':CAST,'GRAB':GRAB,'COIL':COIL},clips,DO,15.,(.4,3.2,0),((.8,5.0,0),6.4),.7,.24)
