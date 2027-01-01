"""Island Turtle. blender -b --factory-startup --python tools/beast_turtle.py -- [look|top|clips|export]
An old sea turtle with a golden beak under a heavy brow. On the stone plates of the shell grows an island: grass, palms,
rocks and a shrine. Swims with 01-Meshy/Animals/turtle/1243-Sea Turtle-Swim01: its four legs, laid out sideways as flippers."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from wyrm import *
DO=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['look']
DARK,DEEP,GREEN,LEAF,LIME='0f3d3a','176052','23876a','3fae7c','8fd486'
GILT,SUN,HONEY,IVORY='d9a43a','f6c750','b57a26','fff0c4'
STONE=('6d4a35','85603f','9a7350','b08a5e');SEAM='3a2620';RIMS=('c89a58','a97c44')
GRASS=('3f9a3c','55b848','7ed058');MARBLE=('d9d6cc','bdb9b0','97938e')
INK='0b1f20'
RIG={'Root':(None,(-.4,.5,0),(-.4,1.3,0)),'Neck_0':('Root',(1.75,.62,0),(2.25,.85,0)),'Neck_1':('Neck_0',(2.25,.85,0),(2.75,1.15,0)),'Head':('Neck_1',(2.75,1.15,0),(3.9,1.35,0)),'Jaw':('Head',(3.05,1.05,0),(4.2,.9,0)),
    'Tail_0':('Root',(-3.05,.40,0),(-3.5,.38,0)),'Tail_1':('Tail_0',(-3.5,.38,0),(-4.1,.34,0))}
ARM=[A(1.20,.46,1.85),A(1.62,.52,2.95),A(1.15,.46,3.95),A(.25,.40,4.85)];LEG=[A(-2.15,.36,1.55),A(-2.85,.36,2.25),A(-3.45,.30,2.85)]
z_=lambda p:(p[0],p[1],-p[2])
for n,f in(('L',z_),('R',tuple)):
    for k in range(3):RIG['Fin%s_%d'%(n,k)]=('Fin%s_%d'%(n,k-1) if k else 'Root',tuple(f(ARM[k])),tuple(f(ARM[k+1])))
    for k in range(2):RIG['Leg%s_%d'%(n,k)]=('Leg%s_%d'%(n,k-1) if k else 'Root',tuple(f(LEG[k])),tuple(f(LEG[k+1])))
# Palms: foot, middle, crown
PALM=[(A(-.55,2.50,-1.10),A(-.45,3.45,-1.42),A(-.20,4.35,-1.50)),(A(-.95,2.45,1.15),A(-.95,3.20,1.45),A(-.72,3.95,1.62)),(A(-1.75,2.25,-.25),A(-1.95,3.10,-.30),A(-2.02,4.00,-.15))]
for i,(a,b,c) in enumerate(PALM):RIG['Palm%d_0'%i]=('Root',tuple(a),tuple(b));RIG['Palm%d_1'%i]=('Palm%d_0'%i,tuple(b),tuple(c))
step=lambda a,b,x:np.clip((x-a)/(b-a),0,1)**2*(3-2*np.clip((x-a)/(b-a),0,1))
def plate(q,up,inset,high,top,side,t):
    """A raised plate on four corners (in order): a flat top in one colour, sloping edges in another."""
    q=[A(*p) for p in q];m=sum(q)/4;up=A(*up);i=[p+(m-p)*inset+up*high for p in q];T=[(i[0],i[1],i[2]),(i[0],i[2],i[3])];C=[(*(hexa(top)*RNG.uniform(.95,1.05)),t)]*2
    for k in range(4):a,b,c,d=q[k],q[(k+1)%4],i[(k+1)%4],i[k];T+=[(a,b,c),(a,c,d)];C+=[(*(hexa(side)*RNG.uniform(.94,1.06)),t)]*2
    return np.array(T,float),np.array(C)
def dome(a,v):
    """The shell: a goes round (degrees, 0 is ahead), v from the rim 0 to the top 1."""
    r=np.radians(a);c,s=cos(r),sin(r);v=max(0.,v);w=cos(v*pi/2*.96)**.80;return A(-.42+2.78*w*c*(1+.03*c),.42+2.10*sin(v*pi/2)**.92,2.72*w*s)
def build():
    P=[];hide=tag(HIDE);horn_=tag(HORN)
    # Shell: dark body, ten broad plates, twenty along the rim
    P.append((loft([[A(-.42,.12,0)]*21,[dome(k*18,0)*A(.94,0,.94)+A(0,.10,0) for k in range(21)]]+[[dome(k*18,v)*A(.985,.985,.985) for k in range(21)] for v in(0,.2,.45,.7,.9)]+[[A(-.42,2.42,0)]*21],lambda i,j:SEAM,hide),'Root'))
    for k in range(20):
        a,b=k*18-8.3,k*18+8.3;out=dome(k*18,.05)-A(-.42,.5,0);out=unit(out*A(1,0,1));q=[dome(a,-.015)+out*.16,dome(b,-.015)+out*.16,dome(b,.21),dome(a,.21)];P.append((plate(q,unit(out+A(0,.9,0)),.13,.13,RIMS[k%2],HONEY if k%2 else STONE[1],hide),'Root'))
    for k in range(10):
        a,b=k*36+1.2,k*36+34.8;m=(a+b)/2
        for (u,v,c,h) in((.235,.545,(k*7)%3+1,.17),(.575,.80,(k*5+1)%3,.13)):
            up=unit(dome(m,(u+v)/2)-A(-.42,-.5,0));f=.5 if u>.5 else 0;q=[dome(a+18*f,u),dome(b+18*f,u),dome(b+18*f-2.5,v),dome(a+18*f+2.5,v)]
            e=[dome(m+18*f,u)+up*.05];P.append((plate(q,up,.16,h,STONE[c],STONE[max(0,c-1)],hide),'Root'))
    # The island: a green cap with a torn edge, running down between the plates
    n=20;rag=[.60,.72,.58,.66,.54,.70,.62,.52,.68,.60,.48,.64,.56,.70,.60,.52,.66,.57,.71,.63];up=lambda p,h:p+unit(p-A(-.42,-.6,0))*h
    edge=[up(dome(k*18+5,rag[k%n]),.20) for k in range(n+1)];mid=[up(dome(k*18+9,rag[k%n]*.35+.60),.30+.05*(k%2)) for k in range(n+1)];low=[dome(k*18+5,rag[k%n]-.03) for k in range(n+1)];inner=[up(dome(k*18,.93),.26+.05*((k*3)%4==0)) for k in range(n+1)]
    P.append((loft([low,edge,mid,inner,[A(-.42,2.66,0)]*(n+1)],lambda i,j:['2f7a34',GRASS[(j*3)%2],GRASS[1+(j%2)],GRASS[1+((j*7)%3==0)]][min(i,3)],tag(METAL)),'Root'))
    # Shrine: three steps, four pillars, a lintel, a golden light under it. It faces the bow.
    box=lambda p,s,c,t=tag(METAL),yaw=0.:put((lambda V:(np.array([(V[a],V[b],V[d]) for a,b,d in((0,1,2),(0,2,3),(4,6,5),(4,7,6),(0,4,5),(0,5,1),(1,5,6),(1,6,2),(2,6,7),(2,7,3),(3,7,4),(3,4,0))]),np.array([(*(hexa(c[q])*RNG.uniform(.97,1.03)),t) for q in(2,2,0,0,1,1,1,1,1,1,1,1)])))([A(x*s[0]/2,y,z*s[2]/2) for y in(0,s[1]) for x,z in((-1,-1),(1,-1),(1,1),(-1,1))]),p,yaw)
    o=A(-.35,2.58,.05)
    P.append((box(o,(1.45,.16,1.50),MARBLE),'Root'));P.append((box(o+A(-.04,.16,0),(1.12,.14,1.18),MARBLE),'Root'))
    for x in(-.34,.28):
        for z in(-.40,.40):P.append((box(o+A(x,.30,z),(.22,.86,.22),MARBLE),'Root'))
    P.append((box(o+A(-.03,1.14,0),(1.06,.20,1.20),MARBLE),'Root'));r=[A(.56,1.34,-.66),A(.56,1.34,.66),A(-.62,1.34,.66),A(-.62,1.34,-.66)];ridge=[A(.56,1.74,0),A(-.62,1.74,0)]
    roof=[(r[0],r[3],ridge[1]),(r[0],ridge[1],ridge[0]),(r[1],ridge[0],ridge[1]),(r[1],ridge[1],r[2]),(r[0],ridge[0],r[1]),(r[3],r[2],ridge[1])];P.append(((np.array(roof)+o,np.array([(*hexa(c),tag(METAL)) for c in('2f8f9a','2f8f9a','3aa9ad','3aa9ad',MARBLE[0],MARBLE[1])])),'Root'))
    P.append((shard(o+A(-.03,.34,0),o+A(-.03,1.10,0),.20,(1,0,.2),('ffe98a','ffd24a','ffb52e'),tag(GLOW),.9,.5),'Root'))
    # Broken pillars, rocks, bushes
    for x,z,h,w in((.72,-.98,.55,.24),(.80,.95,.38,.26),(-1.15,.62,.30,.24)):P.append((box(A(x,2.28 if abs(x)>.9 else 2.20,z),(w,h,w),MARBLE,yaw=.4),'Root'))
    for x,y,z,s in((.95,2.05,-.35,.30),(1.02,2.02,.25,.24),(-1.5,2.15,.95,.34),(-.1,2.20,1.55,.26),(-1.55,2.2,-1.0,.32)):P.append((blob((x,y,z),(s,s*.9,s*1.1),STONE[2] if s>.25 else STONE[3],tag(METAL),6,4),'Root'))
    for x,y,z,s in((-1.05,2.50,.25,.30),(.35,2.42,-1.15,.27),(.25,2.42,1.25,.30),(-1.35,2.40,-.70,.28)):P.append((blob((x,y,z),(s,s*.95,s),GRASS[(x>0)*1+1],tag(METAL),7,4),'Root'))
    for i,(a,b,c) in enumerate(PALM):
        ctrl=2*b-(a+c)/2;L=c[1]-a[1]
        def bend(Q,i=i,a=a,L=L):t=(Q[:,1]-a[1])/L;k=step(.30,.70,t);return {'Palm%d_0'%i:1-k,'Palm%d_1'%i:k}
        P.append((tube(arc(a-A(0,.2,0),ctrl,c),lambda t:.15-.055*t,lambda u,t:'8c6239' if int(t*7)%2 else 'a97c48',tag(METAL),6,7),bend));l=[1.25,1.05,1.15][i]
        for k in range(8):
            r=k/8*tau+i*.5;d=A(cos(r),0,sin(r));q=l*(1.08 if k%2 else .92);P.append((plume(c,c+d*q*.60+A(0,.42,0),c+d*q-A(0,.42,0),[(0,.06),(.25,.19),(.55,.22),(.82,.13),(1,.01)],(0,1,0),lambda i_,j,k=k:[('2f8f3a','4fb648'),('49ad44','78d058')][k%2][j],tag(METAL),.5),'Palm%d_1'%i))
        for k in range(3):r=k/3*tau+.4;P.append((blob(c+A(.15*cos(r),-.12,.15*sin(r)),(.09,.10,.09),'7a4a24',tag(METAL),5,3),'Palm%d_1'%i))
    # Head: broad skull, golden hooked beak, heavy brow. The face is turned up to the camera.
    H=lambda m:put(m,(2.66,1.24,0),0,17,0,1.30)
    ring=lambda x,t,b,w,c:[A(x,t,0),A(x,t*.90,w*.50),A(x,c,w),A(x,b*.55,w*.90),A(x,b,w*.42),A(x,b,-w*.42),A(x,b*.55,-w*.90),A(x,c,-w),A(x,t*.90,-w*.50),A(x,t,0)]
    P.append((H(loft([ring(-.35,.38,-.30,.44,.02),ring(0,.62,-.42,.76,.08),ring(.45,.74,-.46,.90,.10),ring(.90,.66,-.40,.80,.06),ring(1.22,.46,-.30,.56,.02),[A(1.24,.05,0)]*10],lambda i,j:[LEAF,GREEN,DEEP,LIME,LIME,LIME,DEEP,GREEN,LEAF][j] if i%2 else [GREEN,LEAF,GREEN,LIME,LIME,LIME,GREEN,LEAF,GREEN][j],hide)),'Head'))
    # Plates on the crown and the cheek
    for s in(-1,1):
        m=lambda x,y,z,s=s:A(x,y,z*s)
        for q,c in(([m(-.02,.66,.06),m(.42,.78,.06),m(.44,.70,.40),m(.02,.60,.34)],LEAF),([m(.50,.77,.05),m(.86,.70,.05),m(.84,.64,.30),m(.50,.71,.38)],LIME),([m(.0,.30,.76),m(.40,.34,.90),m(.38,-.08,.90),m(.0,-.10,.76)],LEAF),([m(.46,.16,.90),m(.80,.14,.82),m(.76,-.20,.80),m(.44,-.20,.88)],GREEN)):P.append((H(plate(q,(0,.9,.0) if q[0][1]>.5 else (0,.1,s),.16,.06,c,DEEP,hide)),'Head'))
        P.append((H(shard(m(-.02,.34,.66),m(-.85,.62,1.02),.20,(0,1,0),(LIME,LEAF,GREEN),hide,.6)),'Head'));P.append((H(shard(m(-.06,.0,.68),m(-.75,.02,1.05),.17,(0,1,0),(LEAF,GREEN,DEEP),hide,.6)),'Head'))
    beak=lambda x,t,b,w:[A(x,t,0),A(x,t*.55+b*.45,w),A(x,b,w*.78),A(x,b,-w*.78),A(x,t*.55+b*.45,-w),A(x,t,0)]
    P.append((H(loft([beak(1.06,.56,-.10,.56),beak(1.36,.48,-.14,.44),beak(1.64,.28,-.20,.28),beak(1.82,.02,-.34,.13),[A(1.85,-.50,0)]*6],lambda i,j:[SUN,GILT,HONEY,GILT,SUN][j] if i<2 else [IVORY,SUN,HONEY,SUN,IVORY][j],horn_)),'Head'))
    P.append((H(loft([beak(.55,-.18,-.52,.62),beak(1.05,-.20,-.52,.54),beak(1.35,-.20,-.46,.36),beak(1.55,-.20,-.38,.18),[A(1.66,-.22,0)]*6],lambda i,j:['7a2c34',GILT,HONEY,GILT,'7a2c34'][j],horn_)),'Jaw'))
    P.append((H(shard((.70,-.20,0),(1.50,-.15,0),.24,(0,1,0),('e0707a','c2505e','a03c4c'),tag(MOUTH),.3)),'Jaw'))
    face=type('F',(),{'browcol':(LIME,GREEN)})();brow=[[(1.34,.36,.14),(1.16,.74,.16),(1.02,.54,.34)],[(1.20,.46,.50),(.84,.98,.60),(.88,.60,.80)],[(.66,.56,.96),(.18,.86,1.12),(.34,.48,1.08)]]
    for m,b in Wyrm.eyes(face,(.98,.30,.66),(.80,.42,.50),.245,'ffd638','ff9f1c',INK,brow):P.append((H(m),b))
    # Neck and tail
    def neck(Q):x=Q[:,0];a,b,c=step(1.55,1.95,x),step(2.05,2.45,x),step(2.55,2.90,x);return {'Root':1-a,'Neck_0':a*(1-b),'Neck_1':b*(1-c),'Head':c}
    P.append((hull([(1.2,.60,.50,.72),(1.75,.66,.56,.70),(2.25,.86,.54,.66),(2.70,1.12,.50,.62),(3.05,1.25,.42,.56)],10,lambda i,j:[DEEP,GREEN,DARK,LIME,GILT][min(j,9-j)] if i%2 else [GREEN,DEEP,DEEP,LIME,GILT][min(j,9-j)],hide),neck))
    P.append((hull([(-2.8,.42,.30,.40),(-3.5,.38,.20,.26),(-4.15,.32,.02,.03)],8,lambda i,j:[LEAF,GREEN,DEEP,LIME][min(j,7-j)],tag(FIN,1)),lambda Q:{'Tail_0':1-step(-3.3,-3.7,Q[:,0]),'Tail_1':step(-3.3,-3.7,Q[:,0])}))
    # Flippers: a flat blade along the arm, plates in two rows, a pale edge in front, golden seams
    def blade(J,chord,thick,names,side,count,t):
        J=[j*A(1,1,side) for j in J];E=np.concatenate([[0],np.cumsum([np.linalg.norm(J[k+1]-J[k]) for k in range(len(J)-1)])]);ctr=np.array(J);f=lambda s:A(*[np.interp(s,E,ctr[:,k]) for k in range(3)]);R=[];n=9
        # One smooth line through the joints, so the blade has no corners
        g=lambda s:(f(max(0,s-.35))+f(s)*2+f(min(E[-1],s+.35)))/4;S=np.linspace(0,E[-1],n);C=[g(s) for s in S]
        rows=[]
        for s,c in zip(S,C):
            d=unit(g(min(E[-1],s+.1))-g(max(0,s-.1)));w=unit(np.cross(A(0,1,0),d))*side;u=s/E[-1];a,b=(np.interp(u,np.linspace(0,1,len(chord)),[q[k] for q in chord]) for k in(0,1));h=thick*(1-.8*u)+.02
            rows.append([c+w*a,c+w*a*.55+A(0,h,0),c+A(0,h*1.15,0)-w*b*.15,c-w*b*.60+A(0,h*.7,0),c-w*b,c-A(0,h*.6,0),c+w*a])
        P.append((loft(rows,lambda i,j:[SUN if i%2 else GILT,HONEY,HONEY,HONEY,DEEP,DARK][j],t),skin_(E,names,J)))
        for i in range(n-2):
            for j,cs in((1,(LEAF,GREEN)),(2,(GREEN,DEEP)),(3,(DEEP,GREEN)))[:3 if i<n-3 else 2]:
                q=[rows[i][j],rows[i+1][j],rows[i+1][j+1],rows[i][j+1]];P.append((plate(q,(0,1,0),.12,.05,[LIME,LEAF][i%2] if j==1 else cs[i%2],DEEP,t),skin_(E,names,J)))
    def skin_(E,names,J):
        def f(Q):
            o={};c=np.array(J);s=np.array([min((np.linalg.norm(p-(c[k]+(c[k+1]-c[k])*u)),E[k]+(E[k+1]-E[k])*u) for k in range(len(c)-1) for u in np.linspace(0,1,9))[1] for p in Q]);left=np.ones(len(Q))
            for k,nm in enumerate(names):
                a=step(E[k+1]-.35,E[k+1]+.35,s) if k<len(names)-1 else np.zeros(len(Q));o[nm]=left*(1-a);left=left*a
            return o
        return f
    for side,n in((1,'R'),(-1,'L')):
        blade(ARM,[(.52,.62),(.60,.86),(.54,.98),(.40,.82),(.05,.06)],.26,['Fin%s_%d'%(n,k) for k in range(3)],side,9,tag(FIN,2 if side<0 else 0));blade(LEG,[(.40,.48),(.52,.66),(.40,.52),(.05,.06)],.20,['Leg%s_%d'%(n,k) for k in range(2)],side,7,tag(FIN))
        for q in((A(1.25,.55,1.75),.62),(A(-2.0,.45,1.45),.46)):P.append((blob(q[0]*A(1,1,side),(q[1],.34,q[1]*.9),DEEP,hide,8,5),'Root'))
    return P
# --- poses ------------------------------------------------------------------------------
# arm: shoulder, elbow, hand, each (sweep forward, up); leg: the same for two joints
K=dict(root=(0,0,0),neck=(0,0),nyaw=(0,),head=(0,0,0),jaw=(3,),arm=(0,0,0,0,0,0),leg=(0,0,0,0),uneven=(0,),tail=(0,0),palm=(0,0),way=(0,0,0))
def like(k,**o):return {**k,**o}
REST=K
UP=like(K,root=(0,9,0),neck=(30,24),head=(0,-34,0),jaw=(34,),arm=(26,16,10,8,8,10),leg=(-14,-4,-10,0),palm=(6,8),way=(-.62,.16,0))
HIT=like(K,root=(0,-7,0),neck=(-12,-10),head=(0,16,0),jaw=(6,),arm=(-34,-10,-14,-4,-12,0),leg=(-26,8,-14,6),palm=(-9,-12),tail=(0,10),way=(.62,-.10,0))
COIL=like(K,root=(0,0,0),neck=(0,0),head=(0,0,0),jaw=(2,),arm=(-50,4,-30,0,-20,0),leg=(30,0,20,0),palm=(0,0),way=(0,-.12,0))
ROAR=like(K,root=(0,6,0),neck=(16,12),head=(0,-6,0),jaw=(40,),arm=(12,12,6,8,4,6),leg=(-6,0,-4,0),palm=(4,5),way=(-.2,.10,0))
def pose(d):
    o={'Root':turn(*d['root'])};v=lambda k,i=0:float(d[k][i]);u=v('uneven')
    o['Neck_0']=turn(v('nyaw')*.3,v('neck',0));o['Neck_1']=turn(v('nyaw')*.35,v('neck',1));o['Head']=turn(v('head',0)+v('nyaw')*.35,v('head',1),v('head',2));o['Jaw']=turn(0,-v('jaw'));o['Tail_0']=turn(v('tail',0),v('tail',1)*.5);o['Tail_1']=turn(v('tail',0)*1.4,v('tail',1)*.5)
    for n,s in(('L',-1),('R',1)):
        for k in range(3):o['Fin%s_%d'%(n,k)]=turn(s*(v('arm',2*k)+u*s*(.5,.4,.3)[k]),0,-s*(v('arm',2*k+1)+u*s*(.6,.3,.2)[k]))
        for k in range(2):o['Leg%s_%d'%(n,k)]=turn(s*v('leg',2*k),0,-s*v('leg',2*k+1))
    for i in range(3):o['Palm%d_0'%i]=turn(0,v('palm',0)*(1,1.15,.9)[i]);o['Palm%d_1'%i]=turn(0,v('palm',1)*(1,1.2,.9)[i])
    return o
def swim(frames):
    """The stroke of the library turtle. There the legs hang down; here they lie sideways, so every turn is rolled a
    quarter: what swings forward still does, what swings outward now lifts. Taken from the mean pose, scaled."""
    c,_=library('01-Meshy/Animals/turtle/1243-Sea Turtle-Swim01.glb',frames=frames+1);W={};up={'chest':'root','neck1':'chest','head':'neck1','hips':'spine_03','spine_03':'chest','tail1':'hips'}
    for s in 'LR':up.update({'clavicle.'+s:'chest','frontLwr.'+s:'clavicle.'+s,'frontHorselink.'+s:'frontLwr.'+s,'rearLeg.%s_01'%s:'hips','rearLwr.'+s:'rearLeg.%s_01'%s,'rearHorselink.'+s:'rearLwr.'+s})
    def world(b,i):
        if (b,i) not in W:W[b,i]=(world(up[b],i) if b in up else ONE)@c[b][i]
        return W[b,i]
    def moved(b,k,M=ONE):
        q=[world(b,i) for i in range(frames+1)];m=unit(sum(np.array(x)*(1 if x.dot(q[0])>=0 else -1) for x in q));m=Quaternion(m).inverted();o=[]
        for x in q:e=x@m;e=e if e.w>=0 else -e;a,g=e.to_axis_angle();o.append(M@Quaternion(a,g*k)@M.inverted())
        return o
    out={}
    for s,g in(('R',-90),('L',90)):
        M=turn(0,0,g);last=[ONE]*(frames+1)
        for k,(b,w) in enumerate((('clavicle.',.50),('frontLwr.',.60),('frontHorselink.',.62))):now=moved(b+s,w,M);out['Fin%s_%d'%(s,k)]=[a.inverted()@b_ for a,b_ in zip(last,now)];last=now
        last=[ONE]*(frames+1)
        for k,(b,w) in enumerate((('rearLeg.%s_01'%s,.34),('rearHorselink.'+s,.42))):now=moved(b,w,M);out['Leg%s_%d'%(s,k)]=[a.inverted()@b_ for a,b_ in zip(last,now)];last=now
    a=moved('neck1',.28);out['Neck_0']=a;out['Head']=[x.inverted() for x in a];out['Tail_0']=moved('tail1',1.5);return out
def clips():
    n=108;S=swim(n);C={};way=[];push=[S['FinR_0'][i].to_euler().y for i in range(n+1)]
    for i in range(n+1):
        t=i/n;slow=lambda a,l=0.:float(sin(tau*(t*a-l)));d=like(K,root=(0,1.8*slow(1,.30),1.5*slow(1,.05)),nyaw=(6*slow(1,.1),),head=(3*slow(1,.2),2*slow(2,.1),2*slow(1,.3)),neck=(2*slow(1,.5),-1.5*slow(1,.55)),jaw=(4+3*slow(1,.4),),tail=(9*slow(1,.5),3*slow(2)),palm=(2.2*slow(1,.52)+1.*slow(2,.1),3.*slow(1,.62)+1.6*slow(3,.2)),way=(.07*slow(1,.40),.05*slow(1,.2),0))
        q=pose({k:np.atleast_1d(np.array(v,float)) for k,v in d.items()})
        for b,x in S.items():q[b]=q[b]@x[i]
        for b,x in q.items():C.setdefault(b,[]).append(x)
        way.append(Vector(d['way']))
    o={'idle':(tidy(C),way)};lag={'head':.4,'jaw':.2,'tail':1.,'palm':1.5,'neck':.2};act=lambda keys,sec,late=.05:act_by(pose,keys,sec,lag,late)
    gather=like(UP,neck=(36,28),head=(0,-42,0),jaw=(42,),arm=(34,22,14,12,10,14),palm=(8,11),way=(-.85,.22,0),root=(0,12,0))
    lunge=like(HIT,root=(0,1,0),neck=(6,2),head=(0,0,0),jaw=(44,),arm=(-4,-12,-4,-8,0,-6),way=(.15,.10,0),palm=(8,12))
    after=like(HIT,root=(0,-9,0),neck=(-14,-12),head=(3,10,4),jaw=(2,),arm=(-40,-6,-18,0,-16,4),way=(.58,-.22,0),palm=(-12,-17))
    back=like(K,root=(0,2,0),neck=(6,4),head=(0,-6,0),jaw=(6,),arm=(-10,2,-4,2,-2,2),way=(.2,.03,0),palm=(4,6))
    o['blow']=act([(0,REST),(.28,UP),(.42,gather),(.505,lunge),(.55,HIT),(.63,after),(.82,back),(1,REST)],2.4)
    # He bucks: down at the bow, then the whole island jumps and its rocks fly.
    duck=like(K,root=(0,-10,0),neck=(-16,-10),head=(0,14,0),jaw=(4,),arm=(14,26,8,14,4,14),leg=(0,16,0,8),palm=(-8,-10),way=(.15,-.42,0))
    buck=like(K,root=(0,17,0),neck=(18,16),head=(0,-16,0),jaw=(44,),arm=(-14,-20,-8,-14,-6,-10),leg=(-10,-16,-8,-8),palm=(18,26),tail=(0,-14),way=(-.25,.62,0))
    land=like(K,root=(0,-6,0),neck=(0,2),head=(0,4,0),jaw=(18,),arm=(-6,10,-2,8,0,8),leg=(0,8,0,4),palm=(-14,-20),way=(0,-.30,0))
    o['cast']=act([(0,REST),(.30,like(duck,way=(.1,-.34,0))),(.42,duck),(.53,buck),(.60,like(buck,way=(-.22,.50,0))),(.74,land),(.87,like(K,root=(0,2,0),palm=(6,9),way=(0,.06,0))),(1,REST)],2.6)
    o['breath']=act([(0,ROAR),(.25,like(ROAR,nyaw=(12,),jaw=(34,))),(.5,ROAR),(.75,like(ROAR,nyaw=(-12,),jaw=(34,))),(1,ROAR)],1.6,0)
    still=lambda k:act_by(pose,[(0,k),(1,k)],.1)
    o['coil']=still(COIL);o['hurt']=still(like(UP,root=(8,7,-9),neck=(10,8),nyaw=(26,),head=(6,-16,-14),jaw=(36,),arm=(-14,20,-8,14,-6,12),uneven=(14,),palm=(12,16),way=(-.5,.05,.1)))
    rear=like(ROAR,root=(0,15,-5),neck=(26,20),head=(4,-14,0),jaw=(48,),arm=(20,24,10,16,8,16),palm=(12,18),way=(-.35,.35,0));over=like(K,root=(14,-10,26),neck=(-20,-22),nyaw=(-30,),head=(0,-14,14),jaw=(36,),arm=(-26,-16,-20,-16,-14,-14),leg=(-20,-14,-10,-10),uneven=(10,),palm=(-10,-14),tail=(10,10),way=(.1,-.65,.3))
    o['death']=act([(0,REST),(.28,rear),(.66,like(over,root=(8,-4,14),way=(0,-.25,.15))),(1,over)],1.6,.07);return o
if __name__=='__main__':bench('turtle',7,RIG,build,pose,{'REST':REST,'UP':UP,'HIT':HIT,'COIL':COIL,'ROAR':ROAR},clips,DO,13.,(.2,.9,0),((2.8,1.6,0),6.2),.7,.30)
