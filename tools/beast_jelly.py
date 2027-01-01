"""Jellyfish Queen. blender -b --factory-startup --python tools/beast_jelly.py -- [look|top|clips|export]
A cut-glass bell, lilac above and glowing at the hem, in eight lobes that beat; an angry golden mask; four broad ribbons
and four thin ones that trail on the sea. All opaque: the glow is paint, so nothing has to be sorted against the water.
Also writes titan_jelly_mini (her young) and titan_jelly_arm (the arm that strikes along a lane)."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from wyrm import *
DO=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['look']
PEARL,LILAC,MAUVE,ORCHID,PINK,ROSE,MAGENTA='f3e6ff','d0b4ff','b184f2','c76ae0','ff8fd0','f45fae','c2388f'
PEACH,GLOWS,GOLD,RICH,CREAM='ffb48c','ffd08a','ffc83c','e8922a','fff0c0'
AQUA,ICE_='7fe9ff','c9f7ff';INK='3a1040'
BEAR=[24,66,112,156,-156,-112,-66,-24]
LONG=[4.7,5.2,5.3,4.9,4.9,5.3,5.2,4.7];N=6
PART=[1.2,1.12,1.05,.98,.9,.75];PART=[x/sum(PART) for x in PART]
RIM=1.55;FOOT=.70
ray=lambda b:A(cos(np.radians(b)),0,sin(np.radians(b)))
RIG={'Root':(None,(0,.9,0),(0,1.6,0)),'Crown':('Root',(0,1.5,0),(0,3.0,0))}
LOBE=[i*45. for i in range(8)]
for i,b in enumerate(LOBE):RIG['Lobe_%d'%i]=('Crown',tuple(ray(b)*1.55+A(0,2.35,0)),tuple(ray(b)*2.7+A(0,1.0,0)))
for n,b in(('F',0),('R',90),('B',180),('L',-90)):p=ray(b)*.75;RIG['Frill%s_0'%n]=('Root',tuple(p+A(0,1.0,0)),tuple(p*1.5+A(0,.55,0)));RIG['Frill%s_1'%n]=('Frill%s_0'%n,tuple(p*1.5+A(0,.55,0)),tuple(p*1.9+A(0,-.1,0)))
for i,b in enumerate(BEAR):
    p=A(0,FOOT,0)+ray(b)*RIM
    for k in range(N):q=p+ray(b)*LONG[i]*PART[k];RIG['A%d_%d'%(i,k)]=('A%d_%d'%(i,k-1) if k else 'Root',tuple(p),tuple(q));p=q
step=lambda a,b,x:np.clip((x-a)/(b-a),0,1)**2*(3-2*np.clip((x-a)/(b-a),0,1))
ROWS=[(0,3.12),(.62,3.06),(1.22,2.86),(1.78,2.50),(2.24,2.02),(2.56,1.48),(2.74,1.02)]
def skinned(Q):
    """The bell: the crown above, two lobes share every place below the hinge."""
    r=np.hypot(Q[:,0],Q[:,2]);a=np.degrees(np.arctan2(Q[:,2],Q[:,0]))%360;k=step(1.0,2.1,r);o={'Crown':1-k};x=a/45.;i=np.floor(x).astype(int);f=x-i;f=f*f*(3-2*f)
    for m in range(8):o['Lobe_%d'%m]=k*np.where(i%8==m,1-f,np.where((i+1)%8==m,f,0))
    return o
def chain(names,ends):
    mid=[(ends[k]+ends[k+1])/2 for k in range(len(names))]
    def f(s):t=np.interp(s,mid,range(len(mid)));return {n:np.clip(1-np.abs(t-k),0,1) for k,n in enumerate(names)}
    return f
def ribbon(L,broad,part=0,n=15,ruff=.20):
    """An arm along x: a pale spine, two bands, a frilled edge. It goes from rose through pearl to aqua."""
    R=[];w0=.56 if broad else .27
    for i in range(n+1):
        s=i/n;w=w0*(.62+.50*sin(pi*min(1,s*1.15))**1.2)*(1-s)**.38*(1 if s<1 else 0)+.012;y=(1 if i%2 else -1)*ruff*(.35+.65*s)*(1-.45*s)*(1 if broad else .6);R.append([A(s*L,y,w),A(s*L,.06,w*.55),A(s*L,.15,0),A(s*L,.06,-w*.55),A(s*L,-y,-w),A(s*L,-.10,0),A(s*L,y,w)])
    hot=[('a82a7e','d8459a','f27a98'),('c23c92','e65cb0','f792b4'),('c552b4','e47acb','f4aede'),('a866cf','c98fe6','dcbcf4'),('5f9fe6','8fb4f2','b4def8'),('3fc0e6','68d4f0','a4ecfa')];cold=[('6d42c0','8a5cd8','a985ea'),('7d5ad2','9c7ce6','bea6f4'),('7a7ee2','9aa0ee','bcc6f8'),('5aa0e6','84c0f2','aee0f8'),('3fc0e6','68d4f0','a4ecfa'),('52cdea','86e0f4','b8f2fc')]
    def col(i,j):
        x=min(4.999,i/n*5.6);a=int(x);u=x-a;c=hot if broad else cold;k=[0,2,1,0,0,0][j];return mix(c[a][k],c[a+1][k],u)
    return loft(R,col,tag(HIDE,part),wear=.025)
def turned(m,b,p):c,s=cos(np.radians(b)),sin(np.radians(b));t=m[0];return np.stack([t[:,:,0]*c-t[:,:,2]*s,t[:,:,1],t[:,:,0]*s+t[:,:,2]*c],-1)+p,m[1]
def bell(rows=ROWS,lobes=8,sub=2,hem=1.):
    """Cut like a gem: every ring of corners is turned half a step against the last. Two tones to a ring, lilac above,
    rose below, and warm light at the hem."""
    n=lobes*sub;m=len(rows);T=[];C=[]
    def pt(j,i):
        a=(j+.5*((m-1-i)%2))/n*tau;r,y=rows[i];u=i/(m-1);c=.5+.5*cos(a*lobes);r=r*(1+.10*u**2*(c-.4)+.03*u*(c-.5));return A(r*cos(a),y-.24*u**4*c+.05*u*c,r*sin(a))
    tones=[('d9c6fb','c3a6f5'),('b794f0','9a72e2'),('a77be6','8459d2'),('c56fd8','a04fc4'),('e667bd','c9459f'),('ee5c98','d23c86'),('ff9a72','f4706c')]
    for i in range(m-1):
        up,down=tones[min(6,i+8-m)];s=(m-1-i)%2
        for j in range(n):
            a,b=pt(j,i),pt(j+1,i);c,d=(pt(j+1,i+1),pt(j+2,i+1)) if s else (pt(j,i+1),pt(j+1,i+1))
            if s:tri=((a,c,b,down),(pt(j,i+1),c,a,up))
            else:tri=((a,c,b,down),(b,c,d,up))
            # between a ring that is turned and one that is not, each corner sees the two below it
            for x,y,z,k in tri:
                if np.linalg.norm(np.cross(y-x,z-x))>1e-6:T.append((x,y,z));C.append((*(hexa(k)*RNG.uniform(.97,1.03)),tag(HIDE)))
    q=[(np.array(T),np.array(C))];r0=[pt(j,m-1) for j in range(n+1)];o=A(0,rows[-1][1],0);out=[unit(p*A(1,0,1)) for p in r0]
    H=[[p+A(0,.12*hem,0) for p in r0],[p+d*.16*hem+A(0,-.03*hem,0) for p,d in zip(r0,out)],[p+d*.05*hem+A(0,-.22*hem,0) for p,d in zip(r0,out)],[p*A(.90,1,.90)+A(0,-.14*hem,0) for p in r0],[p*A(.55,1,.55)+A(0,.10*hem,0) for p in r0],[o]*(n+1)]
    q.append(loft(H,lambda i,j:[('ffe08a',GOLD)[j%2],(GOLD,RICH)[j%2],PEACH,MAGENTA,'8a2470'][i],tag(HORN) if i<2 else tag(HIDE),wear=.03));return join(q)
def eyes():
    face=type('F',(),{'browcol':('ffdf7a',GOLD)})();brow=[[(2.62,1.44,.05),(2.28,1.98,.05),(2.20,1.68,.24)],[(2.58,1.78,.44),(2.16,2.34,.52),(2.14,2.04,.72)],[(2.24,2.14,1.10),(1.74,2.66,1.28),(1.78,2.24,1.42)],[(1.66,2.32,1.66),(1.26,2.66,1.78),(1.28,2.34,1.80)]];return Wyrm.eyes(face,(2.33,1.64,.88),(.84,.46,.36),.34,'ffe34a','ff9a1e',INK,brow)
def build():
    P=[(bell(),skinned)]
    for m,_ in eyes():P.append((m,lambda Q:{'Crown':np.full(len(Q),.55),'Lobe_0':np.full(len(Q),.45)}))
    # The mask runs down to a golden point, like a beak, and up to a crest
    P.append((shard((2.86,.78,0),(2.02,2.42,0),.24,(1,.5,0),('ffe08a',GOLD,RICH),tag(HORN),.55,.42),lambda Q:{'Crown':np.full(len(Q),.5),'Lobe_0':np.full(len(Q),.5)}))
    # Crown of glass: a star on top and a bead on the ridge of every lobe (second station)
    for i in range(8):
        d=ray(i*45);o=A(0,3.06,0)+d*.10;P.append((shard(o,A(0,2.98,0)+d*(1.02 if i%2==0 else .72)+A(0,.02,0),.17,(0,1,0),(CREAM,PEARL,LILAC),tag(HORN,2),.35,.45),'Crown'))
        if i:b=ray(i*45);P.append((blob(b*2.44+A(0,1.90,0),(.13,.13,.13),GLOWS,tag(GLOW),6,4),skinned))
        e=ray(i*45+22.5);P.append((blob(e*1.62+A(0,2.58,0),(.10,.08,.10),ICE_,tag(GLOW),5,3),skinned))
    P.append((shard((0,2.95,0),(0,3.75,0),.22,(1,0,.3),(CREAM,PEARL,LILAC),tag(HORN,2),.9,.35),'Crown'))
    # Golden points hang from the hem between the lobes
    for i in range(8):e=ray(i*45+22.5);P.append((shard(e*2.66+A(0,1.08,0),e*2.92+A(0,.52,0),.13,tuple(e+A(0,.5,0)),(CREAM,GOLD,RICH),tag(HORN,3),.6,.3),skinned))
    # Frills round the mouth: warm, in the light of the bell
    for n,b in(('F',0),('R',90),('B',180),('L',-90)):
        for k,(da,l,w) in enumerate(((-30,1.25,.26),(0,1.5,.30),(30,1.25,.26))):
            d=ray(b+da);o=d*.85+A(0,1.0,0);P.append((plume(o,o+d*l*.55+A(0,-.15,0),o+d*l+A(0,-.95,0),[(0,w*.6),(.2,w),(.4,w*.7),(.6,w*.95),(.8,w*.55),(1,.01)],(d[0]*.3,1,d[2]*.3),lambda i,j:[(PEACH,GLOWS),(GLOWS,CREAM),(PEACH,PINK),(PINK,ROSE),(ROSE,ROSE)][min(i,4)][j],tag(HIDE)),lambda Q,n=n:{'Frill%s_0'%n:1-step(.75,.35,Q[:,1]),'Frill%s_1'%n:step(.75,.35,Q[:,1])}))
    for i,b in enumerate(BEAR):
        ends=np.concatenate([[0],np.cumsum(PART)])*LONG[i];o=A(0,FOOT,0)+ray(b)*RIM;f=chain(['A%d_%d'%(i,k) for k in range(N)],ends);P.append((turned(ribbon(LONG[i],i%2==0 if i<4 else i%2==1,1 if i in(1,6) else 0),b,o),lambda Q,f=f,o=o,b=b:f((Q-o)@ray(b))))
    return P
# --- poses: for the four pairs of arms from front to back (slope, swing) at four places; lobes: how far they open -----
def key(arms,lobes=0,front=0,crown=(0,0,0),root=(0,0,0),way=(0,0,0),frill=0):return {'arms':np.array([arms[min(i,7-i)] for i in range(8)],float).ravel(),'lobes':(lobes,),'front':(front,),'crown':crown,'root':root,'way':way,'frill':(frill,)}
def like(k,**o):return {**k,**o}
REST=key([((-6,-4,10,40),(8,26,-20,-120)),((4,0,8,40),(-8,-34,10,110)),((4,2,8,40),(10,36,-10,-120)),((2,2,8,36),(-10,-30,16,130))])
UP=key([((-34,-10,50,130),(18,30,10,-20)),((-34,-10,60,140),(-10,-14,0,20)),((-34,-10,60,140),(10,14,0,-20)),((-34,-10,50,130),(-14,-20,0,20))],lobes=-20,crown=(0,10,0),way=(-.25,.85,0),frill=-14)
HIT=key([((6,6,0,-4),(4,10,6,-10)),((6,6,2,0),(-4,-10,-6,10)),((6,6,2,0),(4,10,6,-10)),((6,6,2,0),(-4,-10,-6,10))],lobes=15,front=-13,crown=(0,-3,0),way=(.18,-.15,0),frill=26)
COIL=key([((0,6,14,20),(50,110,170,230)),((0,8,16,22),(50,110,170,230)),((0,8,16,22),(50,110,170,230)),((0,6,14,20),(50,110,170,230))],lobes=-14,way=(0,-.1,0),frill=-10)
for i in range(4,8):COIL['arms'].reshape(8,2,4)[i,1]*=-1
ROAR=key([((2,10,24,50),(6,16,-10,-90)),((6,12,24,50),(-6,-24,6,90)),((6,12,24,50),(8,24,-6,-90)),((6,12,24,50),(-8,-20,10,90))],lobes=14,front=-14,crown=(0,8,0),way=(-.1,.45,0),frill=22)
def arm(i,slope,swing):
    o={};up=ONE;b=BEAR[i];s=1 if i<4 else -1
    for k in range(N):u=k/(N-1)*3;S=float(np.interp(u,range(4),slope));L=float(np.interp(u,range(4),swing))*s;q=turn(-(b+L))@turn(0,S)@turn(b);o['A%d_%d'%(i,k)]=up.inverted()@q;up=q
    return o
def pose(d):
    a=np.array(d['arms']).reshape(8,2,4);p={};r=turn(*d['root'])
    for i in range(8):p.update(arm(i,a[i,0],a[i,1]));p['A%d_0'%i]=r.inverted()@p['A%d_0'%i]
    p['Root']=r;p['Crown']=turn(*d['crown']);l=float(d['lobes'][0]);f=float(d['front'][0])
    for i,b in enumerate(LOBE):x=l+f*max(0,cos(np.radians(b)))+(float(d['wave'][i]) if 'wave' in d else 0);p['Lobe_%d'%i]=turn(-b)@turn(0,x)@turn(b)
    for n,b in(('F',0),('R',90),('B',180),('L',-90)):
        for k in(0,1):p['Frill%s_%d'%(n,k)]=turn(-b)@turn(0,float(d['frill'][0])*(1,.8)[k])@turn(b)
    return p
def act(keys,seconds,wave=.06):
    """The arms follow one after the other, each from its root to its tip."""
    T=[t for t,_ in keys];n=round(seconds*FPS)+1;F={k:glide([(t,np.atleast_1d(np.array(v[k],float))) for t,v in keys]) for k in keys[0][1]};C={};way=[];order=[0,.5,.2,.8,.6,.1,.7,.3]
    for i in range(n):
        t=i/(n-1);d={k:f(t) for k,f in F.items()};e=max(0,min(1,(t-.86)/.14));now=d['arms'].reshape(8,2,4)
        if wave:
            a=now.copy()
            for m in range(8):
                for c in range(4):a[m,:,c]=F['arms'](max(0,t-wave*(.3*order[m]+.7*c/3))).reshape(8,2,4)[m,:,c]
            now=a*(1-e)+now*e
        d['arms']=now
        for b,q in pose(d).items():C.setdefault(b,[]).append(q)
        way.append(Vector(d['way']))
    return tidy(C),way
def pulse(x):
    """One beat of the bell, 0 open to 1 shut: shuts in a third of the time, opens slowly."""
    x=x%1.;f=lambda u:u*u*(3-2*u);return f(x/.30) if x<.30 else 1-f((x-.30)/.70)
def clips():
    n=180;C={};way=[];base=REST['arms'].reshape(8,2,4);LAG=[0,.30,.62,.15,.48,.85,.22,.70]
    # Two beats to a round of the arms, so no two beats look the same.
    for i in range(n+1):
        t=i/n;x=2*t;w=lambda a,l=0.:float(sin(tau*(t*a-l)));a=base.copy()
        for m in range(8):
            for c in range(4):
                u=c/3;l=.10+.16*c;a[m,0,c]+=-(4+5*c)*(pulse(x-l)-.45)+(1.5+3*c)*w(1,LAG[m]+.15*c);a[m,1,c]+=(3+9*c)*w(1,LAG[m]+.13*c)+(2+4*c)*w(2,LAG[m]*1.7+.16*c)
        d=dict(REST);d['arms']=a.ravel();d['lobes']=(6-19*pulse(x),);d['wave']=[2.5*w(1,k/8) for k in range(8)];d['crown']=(2*w(1,.1),2.*w(1,.3)+2*pulse(x-.1),2.*w(1,.55));d['way']=(.05*w(1,.2),.26*pulse(x-.12)-.08,.05*w(1,.45));d['frill']=(14-26*pulse(x-.15),);d['root']=(1.5*w(1,.7),0,1.5*w(1,.4))
        for k,q in pose(d).items():C.setdefault(k,[]).append(q)
        way.append(Vector(d['way']))
    o={'idle':(tidy(C),way)}
    gather=like(UP,lobes=(-26,),way=(-.30,1.05,0),crown=(0,13,0),frill=(-20,));after=like(HIT,lobes=(18,),way=(.22,-.30,0),crown=(0,-5,0),frill=(34,))
    back=like(REST,lobes=(-9,),way=(0,.18,0),crown=(0,3,0),frill=(-8,))
    o['blow']=act([(0,REST),(.28,UP),(.42,gather),(.55,HIT),(.64,after),(.82,back),(1,REST)],2.4,.03)
    # She opens like a flower and lets her young go.
    shut=like(UP,arms=COIL['arms']*.45+UP['arms']*.55,lobes=(-28,),way=(0,-.25,0),crown=(0,-6,0),frill=(-24,))
    bloom=like(ROAR,lobes=(25,),front=(-20,),way=(0,.75,0),crown=(0,10,0),frill=(40,));hold=like(bloom,lobes=(20,),way=(0,.50,0))
    o['cast']=act([(0,REST),(.30,like(shut,lobes=(-22,),way=(0,-.18,0))),(.42,shut),(.54,bloom),(.68,hold),(.85,like(REST,lobes=(-6,),way=(0,.05,0))),(1,REST)],2.6,.04)
    o['breath']=act([(0,ROAR),(.25,like(ROAR,lobes=(8,),crown=(6,7,3),way=(-.1,.58,0))),(.5,ROAR),(.75,like(ROAR,lobes=(8,),crown=(-6,7,-3),way=(-.1,.58,0))),(1,ROAR)],1.6,0)
    still=lambda k:act([(0,k),(1,k)],.1,0)
    o['coil']=still(COIL);o['hurt']=still(like(UP,lobes=(13,),crown=(14,12,-16),root=(8,8,-10),way=(-.5,.1,.2),frill=(30,)))
    slack=key([((-14,-20,-16,-10),(10,24,30,40)),((-10,-18,-20,-14),(4,20,30,40)),((-8,-16,-20,-20),(6,20,30,40)),((-10,-16,-18,-16),(4,10,20,30))],lobes=-34,crown=(-12,-18,22),root=(-16,-6,18),way=(.1,-1.0,.25),frill=-30)
    o['death']=act([(0,REST),(.26,like(ROAR,lobes=(26,),way=(-.2,.8,0),crown=(6,14,-8))),(.62,like(slack,lobes=(-16,),way=(0,-.35,.15),root=(-10,0,10))),(1,slack)],1.6,.06);return o
def mini():
    """Her young: the same bell in five lobes, two eyes, five short ribbons."""
    rows=[(0,.70),(.24,.67),(.46,.52),(.60,.30),(.64,.14)];q=[bell(rows,5,2,.42)]
    for s in(-1,1):q+=[blob((.52,.36,.20*s),(.07,.12,.10),'ffe34a',tag(EYE),7,5),blob((.57,.36,.20*s),(.04,.08,.035),INK,tag(MOUTH),6,4)]
    q.append(shard((.0,.66,0),(0,.98,0),.09,(1,0,.3),(CREAM,PEARL,LILAC),tag(HORN),.9,.35))
    for k in range(5):b=k*72+36;m=ribbon(1.0,True,0,7,.10);m=(m[0]*A(1,.6,.42),m[1]);m=put(m,(0,0,0),0,-24);q.append(turned(m,b,ray(b)*.34+A(0,.10,0)))
    return join(q)
def lane():
    """One arm stretched along x for twelve metres, with golden barbs: it rises out of the sea and strikes."""
    m=ribbon(12.,True,0,26,.22);t=m[0].copy();s=t[:,:,0]/12;t[:,:,1]=t[:,:,1]*1.5+.42*np.sin(s*pi*3.4)*(1-s*.5)+.25;t[:,:,2]=t[:,:,2]*1.7+.34*np.sin(s*pi*4.2);q=[(t,m[1])]
    for k in range(9):
        u=.06+.10*k;y=.42*sin(u*pi*3.4)*(1-u*.5)+.30;z=.34*sin(u*pi*4.2)
        for side in(-1,1):q.append(shard((u*12-.1,y,z+.2*side),(u*12+.25,y+.42,z+(.95-.5*u)*side),.14,(0,1,0),(CREAM,GOLD,RICH),tag(HORN),.6,.3))
    return join(q)
if __name__=='__main__':
    bench('jelly',6,RIG,build,pose,{'REST':REST,'UP':UP,'HIT':HIT,'COIL':COIL,'ROAR':ROAR},clips,DO,13.,(0,.9,0),((1.6,1.8,0),6.4),.7,.26)
    if 'small' in DO:
        a,b=(shade(m,.5,.22) for m in(mini(),lane()));look('F:/ship-work/beasts3_files/jelly_small.png',[(a,-14,48,(0,.3,0),3),(b,-60,48,(6,.2,0),13)],400,2)
        if 'export' in DO:save('titan_jelly_mini',a);save('titan_jelly_arm',b)
