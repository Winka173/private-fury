"""Giant Shark. blender -b --factory-startup --python tools/beast_shark.py -- [look|export]
Stands straight along x at rest. The water is at y 0 once the clips have bent him."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from rigkit import *
DO=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['look']
DARK,BACK,SIDE,PALE,WHITE='213262','3f5c9c','6a8fca','b9d2e6','fbfaf2'
MAW,GUM,TONGUE,IVORY='3b1230','b8425c','e0697a','fff7e0'
# The fish of the library: one root at the gills, a spine that runs to the tail, two lobes, two paddles. Plus a head and a jaw.
NECK=(1.05,.10,0);HINGE=(1.35,-.20,0)
SHORT=.80   # the tail of the drawing, pulled in so he covers the water the old one did
X=[.95,.15]+[x*SHORT for x in(-.65,-1.5,-2.5,-3.5,-4.55)]
RIG={'Root':(None,(.95,.1,0),(.55,.1,0))}
for i in range(5):RIG['Spine_%d'%i]=('Spine_%d'%(i-1) if i else 'Root',(X[i],.1,0),(X[i+1],.1,0))
RIG.update({'Tail_0':('Spine_4',(-2.8,.1,0),(-3.64,.1,0)),'Upper_0':('Tail_0',(-3.64,.2,0),(-4.08,1.0,0)),'Upper_1':('Upper_0',(-4.08,1.0,0),(-4.72,2.1,0)),
    'Lower_0':('Tail_0',(-3.64,0,0),(-3.96,-.5,0)),'Lower_1':('Lower_0',(-3.96,-.5,0),(-4.32,-1.1,0)),'Dorsal':('Spine_2',(-.36,1.0,0),(-.96,2.7,0)),
    'FinL_0':('Spine_0',(.55,-.45,-.95),(.1,-.55,-2.2)),'FinL_1':('FinL_0',(.1,-.55,-2.2),(-1.1,-.75,-3.6)),
    'FinR_0':('Spine_0',(.55,-.45,.95),(.1,-.55,2.2)),'FinR_1':('FinR_0',(.1,-.55,2.2),(-1.1,-.75,3.6)),
    'Head':('Root',NECK,(3.4,.35,0)),'Jaw':('Head',HINGE,(3.2,-.3,0))})
NAME={'tripo::Root':'Root','tripo::Tail_0':'Tail_0','bone_7':'Upper_0','bone_8':'Upper_1','tripo::Tail_1':'Lower_0','tripo::Tail_2':'Lower_1','bone_13':'FinL_0','bone_14':'FinL_1','bone_15':'FinR_0','bone_16':'FinR_1',**{'tripo::Spine_%d'%i:'Spine_%d'%i for i in range(5)}}
def skin(P):
    """Weight along the body: every ring belongs to the two nearest joints."""
    names=['Spine_%d'%i for i in range(5)]+['Tail_0'];mid=[(X[i]+X[i+1])/2 for i in range(6)];x=P[:,0];w={n:np.clip(1-np.abs(x-mid[i])/abs(mid[max(0,i-1)]-mid[i] or 1),0,1) for i,n in enumerate(names)}
    out={};t=np.interp(-x,[-m for m in mid],range(6))
    for i,n in enumerate(names):out[n]=np.clip(1-np.abs(t-i),0,1)
    h=np.clip((x-.75)/.75,0,1);h=h*h*(3-2*h)
    for n in out:out[n]=out[n]*(1-h)
    out['Head']=h;return out
def loft(rings,col,t=0,close=False):
    """rings: list of equal point lists. col(i ring, j band) -> colour or (colour, tag)."""
    q=[];c=[]
    for i in range(len(rings)-1):
        for j in range(len(rings[0])-1):
            a,b,d,e=map(np.array,(rings[i][j],rings[i][j+1],rings[i+1][j+1],rings[i+1][j]));k=col(i,j);k,w=k if isinstance(k,tuple) else (k,t);k=hexa(k)
            for tr in(((a,b,d),(a,d,e)) if (i+j)%2 else ((a,b,e),(b,d,e))):
                if np.linalg.norm(np.cross(tr[1]-tr[0],tr[2]-tr[0]))>1e-6:q.append(tr);c.append((*(k*RNG.uniform(.93,1.06)),w))
    return np.array(q,float),np.array(c)
def fin(root,mid,tip,thick,cols,t,cut=None):
    """A blade with a leading edge, a ridge and a trailing edge. root, mid, tip: (front, back) points."""
    R=[]
    for (f,b),th in((root,thick),(mid,thick*.62),(tip,.02)):
        f,b=A(*f),A(*b);R.append((f,b,th))
    n=unit(np.cross(R[1][0]-R[0][0],R[0][1]-R[0][0]));rows=[]
    S=[]
    for k in range(len(R)-1):
        for s in(0,.5):S.append((R[k][0]*(1-s)+R[k+1][0]*s,R[k][1]*(1-s)+R[k+1][1]*s,R[k][2]*(1-s)+R[k+1][2]*s))
    S.append(R[-1])
    for i,(f,b,th) in enumerate(S):
        if cut and i in cut:b=b*(1-cut[i])+f*cut[i]
        r=f*.68+b*.32;v=f*.25+b*.75;rows.append([f,r+n*th,v+n*th*.5,b,v-n*th*.5,r-n*th,f])
    return loft(rows,lambda i,j:(cols[0] if j in(0,5) else (cols[1] if j in(1,4) else cols[2])) if i<len(rows)-2 else cols[3],t)
def build():
    parts=[]
    # Body rings: x, top, bottom, half width. Seven points from the spine down to the keel on each side.
    body=[(-4.62,.24,-.04,.10),(-4.1,.34,-.20,.20),(-3.5,.46,-.34,.36),(-2.75,.68,-.52,.62),(-1.9,.94,-.72,.92),(-1.0,1.16,-.90,1.16),(-.1,1.28,-1.0,1.30),(.7,1.30,-1.02,1.36),(1.35,1.26,-.98,1.34)]
    def ring(x,top,bot,w,j=0.):
        h=top-bot;half=[(top,0),(top-.03*h,.34*w),(top-.17*h,.76*w),(top-.40*h,w),(top-.60*h,.97*w),(top-.82*h,.66*w),(bot,0)]
        return [A(x+j*((k%2)-.5),y,-z) for k,(y,z) in enumerate(half)]+[A(x+j*((k%2)-.5),y,z) for k,(y,z) in reversed(list(enumerate(half[:-1])))]
    def coat(i,j):
        b=min(j,11-j);bar=i in(1,3,5)
        return [DARK,DARK if bar else BACK,DARK if bar else SIDE,PALE,WHITE,WHITE][b]
    parts.append((loft([ring(*r,.16) for r in body],coat,tag(HIDE)),skin))
    # Head: brow, cheek and snout as broad planes. The half profile runs from the middle of the skull to the lip.
    head=[(1.05,1.27,-.22,1.37),(1.60,1.25,-.20,1.40),(2.15,1.16,-.10,1.34),(2.70,1.00,.02,1.14),(3.15,.84,.14,.86),(3.50,.70,.24,.54),(3.66,.56,.32,.24)]
    def skull(x,top,lip,w):
        h=top-lip;half=[(top,0),(top-.02*h,.36*w),(top-.20*h,.74*w),(top-.52*h,w),(lip+.17*h,1.0*w),(lip,.97*w)]
        return [A(x,y,-z) for y,z in reversed(half)]+[A(x,y,z) for y,z in half[1:]]
    H=[skull(*r) for r in head]
    def face(i,j):
        b=min(j,9-j);return [WHITE,PALE,SIDE,BACK,BACK][b]
    parts.append((loft(H,face,tag(HIDE)),'Head'));nose=[[p*.0+A(3.66,.44,0)]*11 for p in [A(0,0,0)]]
    parts.append((loft([H[-1],nose[0]],lambda i,j:WHITE if min(j,9-j)<1 else (PALE if min(j,9-j)<2 else BACK),tag(HIDE)),'Head'))
    # The roof of the mouth, with a band of gum along the lip
    roof=[]
    for x,top,lip,w in head:
        h=top-lip;roof.append([A(x-.02,lip,-.97*w),A(x-.06,lip+.05,-.80*w),A(x-.06,lip+.42*h,-.45*w),A(x-.06,lip+.50*h,0),A(x-.06,lip+.42*h,.45*w),A(x-.06,lip+.05,.80*w),A(x-.02,lip,.97*w)])
    parts.append((loft(roof,lambda i,j:GUM if j in(0,5) else MAW,tag(MOUTH)),'Head'))
    parts.append((blob((1.25,.0,0),(.45,.80,1.12),MAW,tag(MOUTH),10,6),'Head'))
    # Lower jaw: a white scoop
    jaw=[(1.05,-.22,-.95,1.30),(1.60,-.20,-.98,1.30),(2.15,-.10,-.90,1.20),(2.70,.02,-.68,.98),(3.10,.13,-.42,.70),(3.36,.20,-.18,.40)]
    def chin(x,lip,bot,w):
        h=lip-bot;half=[(lip,.96*w),(lip-.25*h,w),(lip-.62*h,.84*w),(lip-.92*h,.42*w),(bot,0)];return [A(x,y,-z) for y,z in half]+[A(x,y,z) for y,z in reversed(half[:-1])]
    J=[chin(*r) for r in jaw];parts.append((loft(J,lambda i,j:[WHITE,WHITE,'dfe6e6','cdd9df'][min(j,7-j)],tag(HIDE,3)),'Jaw'));parts.append((loft([J[-1],[A(3.44,.06,0)]*9],lambda i,j:WHITE,tag(HIDE,3)),'Jaw'))
    bed=[[A(x-.02,lip,-.96*w),A(x-.05,lip-.03,-.78*w),A(x-.05,lip-.42*(lip-b),-.5*w),A(x-.05,lip-.5*(lip-b),0),A(x-.05,lip-.42*(lip-b),.5*w),A(x-.05,lip-.03,.78*w),A(x-.02,lip,.96*w)] for x,lip,b,w in jaw]
    parts.append((loft(bed,lambda i,j:GUM if j in(0,5) else MAW,tag(MOUTH)),'Jaw'));parts.append((blob((2.05,-.33,0),(.95,.20,.52),TONGUE,tag(MOUTH),8,5),'Jaw'))
    # Teeth: few and large, one row above and one below, biggest in front
    def row(edge,down,n,size,bone):
        E=[A(x,lip,w*.90) for x,lip,w in edge];s=np.cumsum([0]+[np.linalg.norm(E[i+1]-E[i]) for i in range(len(E)-1)])
        for k in range(n):
            t=s[-1]*(k+.5)/n;i=min(len(E)-2,int(np.searchsorted(s,t)-1));i=max(i,0);u=(t-s[i])/(s[i+1]-s[i]);p=E[i]*(1-u)+E[i+1]*u;d=unit(E[i+1]-E[i]);l=size*(.72+.5*(k/(n-1)));o=unit(A(-d[2],0,d[0]));o=o if o[2]>0 else -o
            for side in(-1,1):
                f=A(1,1,side);w=d*.155*(.8+.35*k/(n-1));b=o*.10;up=A(0,-down*.10,0);base=[p-w+up,p+b+up,p+w+up,p-b+up];tip=p+A(0,down*l,0)-o*.05+d*.02
                q=np.array([(base[m],base[(m+1)%4],tip) for m in range(4)])*f;c=np.array([(*hexa(IVORY if m in(0,1) else 'd9cfc0'),tag(HORN,3)) for m in range(4)]);parts.append(((q,c),bone))
    row([(x,l,w) for x,_,l,w in head[1:]],-1,7,.46,'Head');row([(x,l,w) for x,l,_,w in jaw[1:]],1,6,.42,'Jaw')
    for side in(-1,1):
        m=lambda x,y,z:(x,y,z*side)
        # Eye under a heavy brow, turned forward and up so the camera finds it
        d=unit(A(.66,.52,.60*side));e=unit(np.cross(A(0,1,0),d));u=np.cross(d,e);p=A(2.30,.74,.99*side)
        T=lambda q:(q[0][:,:,0:1]*d+q[0][:,:,1:2]*u+q[0][:,:,2:3]*e+p,q[1])
        parts.append((T(blob((0,0,0),(.17,.37,.42),'141a38',tag(HIDE),10,6)),'Head'));parts.append((T(blob((.07,0,0),(.17,.30,.345),'ffcb1f',tag(EYE),10,6)),'Head'));parts.append((T(blob((.14,-.02,0),(.13,.21,.22),'ff8612',tag(EYE),8,5)),'Head'))
        parts.append((T(blob((.225,-.01,0),(.07,.225,.07),'120a18',tag(MOUTH),6,4)),'Head'));parts.append((T(blob((.26,.11,-.10*side),(.05,.07,.07),'ffffff',tag(EYE),5,4)),'Head'))
        b=[[A(*m(1.62,1.20,1.16)),A(*m(1.66,1.14,1.46)),A(*m(1.70,.90,1.30))],[A(*m(2.08,1.26,.92)),A(*m(2.26,1.16,1.24)),A(*m(2.22,.95,1.10))],[A(*m(2.56,1.10,.56)),A(*m(2.78,1.0,.76)),A(*m(2.66,.84,.70))],[A(*m(3.0,.90,.30))]*3]
        b=[r+[r[0]] for r in b];parts.append((loft(b,lambda i,j:'141d40' if j else '22315f',tag(HIDE)),'Head'));parts.append((loft([[b[0][0]]*4,b[0]],lambda i,j:DARK,tag(HIDE)),'Head'))
        # Gills, nostril
        for k in range(4):
            x=1.02-.27*k;parts.append((leaf(m(x+.10,.66,1.27),m(x-.02,.20,1.44),m(x+.02,-.34,1.33),.065,(0,0,side),'141d3c',tag(MOUTH),4,.5,.35,.7),skin))
        parts.append((leaf(m(3.34,.72,.40),m(3.26,.69,.52),m(3.14,.64,.60),.05,(0,1,.4*side),'141d3c',tag(MOUTH),2,.4),'Head'))
        # Paddles
        two=lambda P,side=side:{('FinL' if side<0 else 'FinR')+'_0':np.clip((2.75-np.abs(P[:,2]))/1.1,0,1)*np.clip((np.abs(P[:,2])-.7)/.5,0,1),('FinL' if side<0 else 'FinR')+'_1':1-np.clip((2.75-np.abs(P[:,2]))/1.1,0,1),'Spine_0':np.clip((1.2-np.abs(P[:,2]))/.5,0,1)}
        parts.append((fin((m(1.0,-.20,1.0),m(-.95,-.14,.95)),(m(.50,-.16,2.45),m(-1.25,-.06,2.25)),(m(-1.25,-.18,3.85),m(-1.75,-.14,3.75)),.20,(DARK,BACK,SIDE,DARK),tag(FIN)),two))
        parts.append((fin((m(-2.0,-.45,.55),m(-2.75,-.40,.42)),(m(-2.45,-.62,1.15),m(-2.95,-.62,1.0)),(m(-3.1,-.75,1.62),m(-3.2,-.75,1.6)),.09,(DARK,BACK,SIDE,DARK),tag(FIN)),skin))
    # Back fin, the second station, with a bite out of it. Tail, the first.
    parts.append((fin((( .55,1.15,0),(-1.35,.95,0)),((-.35,2.10,0),(-1.45,1.85,0)),((-1.35,3.05,0),(-1.62,3.0,0)),.20,(DARK,BACK,SIDE,DARK),tag(FIN,2),{1:.05,2:.42,3:.06}),'Dorsal'))
    parts.append((fin(((-2.75,.62,0),(-3.45,.42,0)),((-3.15,.95,0),(-3.55,.85,0)),((-3.6,1.22,0),(-3.72,1.2,0)),.09,(DARK,BACK,SIDE,DARK),tag(FIN)),skin))
    lobe=lambda a,b,s:lambda P:{a:1-np.clip((np.abs(P[:,1]-.1)-s*.5)/s,0,1),b:np.clip((np.abs(P[:,1]-.1)-s*.5)/s,0,1)}
    parts.append((fin(((-4.0,.30,0),(-4.75,-.05,0)),((-4.85,1.15,0),(-5.35,.75,0)),((-5.95,2.45,0),(-6.1,2.35,0)),.14,(DARK,BACK,SIDE,DARK),tag(FIN,1)),lobe('Upper_0','Upper_1',.9)))
    parts.append((fin(((-4.0,-.10,0),(-4.75,.16,0)),((-4.75,-.75,0),(-5.20,-.45,0)),((-5.50,-1.50,0),(-5.62,-1.42,0)),.12,(DARK,BACK,SIDE,DARK),tag(FIN,1)),lobe('Lower_0','Lower_1',.6)))
    # Two harpoons someone left in him, and a scar across one eye
    for (x,y,z),(dx,dy,dz),l,bone in(((-.15,1.05,.70),(-.55,1.,.62),1.35,'Spine_1'),((-2.0,.72,-.45),(-.75,1.,-.45),1.10,'Spine_3')):
        d=unit(A(dx,dy,dz));a=A(x,y,z);parts.append((join([rod(a,a+d*l,.075,.06,'a06a38',tag(METAL),6),rod(a-d*.1,a+d*.30,.13,.09,'c3ccd6',tag(METAL),6),rod(a+d*(l-.30),a+d*(l-.16),.10,.10,'e9d7a0',tag(METAL),6),leaf(a+d*(l-.2),a+d*(l-.35)+A(-.45,.02,.05),a+d*(l-.75)+A(-.95,.0,.1),.13,(0,.4,1),'e04434',tag(FIN),4,.1,.2,.9)]),bone))
    parts.append((leaf((2.62,.98,-.50),(2.30,1.14,-.78),(1.75,1.20,-.95),.055,(0,1,-.4),'e7c3c0',tag(HORN),4,.5,.4,.4),'Head'))
    parts.append((leaf((2.60,.52,-1.17),(2.45,.40,-1.24),(2.20,.18,-1.33),.05,(.2,.3,-1),'e7c3c0',tag(HORN),3,.5,.4,.4),'Head'))
    for p,_ in parts:p[0][:,:,0]=np.where(p[0][:,:,0]<0,p[0][:,:,0]*SHORT,p[0][:,:,0])
    return parts
# --- poses: what each bone adds to rest ---------------------------------------
def spine(yaw=(0,)*7,pitch=(0,)*7):return {n:turn(yaw[i],pitch[i]) for i,n in enumerate(['Root','Spine_1','Spine_2','Spine_3','Spine_4','Tail_0','Upper_0'])}
def body(pitch,yaw=(0,)*7,head=(0,0,0),jaw=0,fins=(0,0),roll=0,dorsal=0):
    """pitch and yaw run Root, Spine_1..4, Tail_0, tail lobe. fins: (lift, sweep) of both paddles."""
    p={}
    for i,n in enumerate(['Root','Spine_1','Spine_2','Spine_3','Spine_4','Tail_0']):p[n]=turn(yaw[i],pitch[i],roll if i==0 else 0)
    p['Head']=turn(*head);p['Jaw']=turn(0,-jaw);p['Dorsal']=turn(0,-dorsal)
    for s,n in((-1,'FinL'),(1,'FinR')):p[n+'_0']=turn(fins[1]*s,0,-fins[0]*s);p[n+'_1']=turn(fins[1]*.5*s,0,-fins[0]*.6*s)
    return p
REST=(body((20,-7,-7,-4,-2,0),head=(0,4,0),jaw=24,fins=(8,0)),(-.35,.62,0))
UP=(body((34,-10,-13,-9,-6,2),(0,10,16,16,12,8),head=(0,12,0),jaw=52,fins=(26,-22),dorsal=-8),(-1.05,.85,0))
HIT=(body((6,2,0,-2,-4,-6),(0,-3,-4,-5,-8,-12),head=(0,-6,0),jaw=3,fins=(-16,26),dorsal=14),(1.15,.62,0))
COIL=(body((8,-3,-3,-1,0,0),(20,34,38,40,38,30),head=(14,4,0),jaw=16,fins=(6,10),roll=14),(.4,.45,-.6))
DEAD=(body((-14,6,10,8,4,2),(8,-12,-16,-14,-10,-8),head=(0,-14,0),jaw=46,fins=(34,20),roll=58),(-.4,-.25,0))
def act(keys,seconds):
    """keys: [(0..1, pose, way)] -> (clip, way of the root)"""
    c=keyed([(t,p) for t,p,_ in keys],seconds);n=len(next(iter(c.values())));w=glide([(t,v) for t,_,v in keys]);return c,[w(i/(n-1)) for i in range(n)]
def clips():
    # The fish of the library beats up and down, with two joints. Its beat is kept (same curve, same pace), laid on its
    # side as a shark swims, closed by running its one full sweep there and back, and handed down the spine: each joint a little later and a little wider.
    fish,_=library('02-Tripo/aquatic/march--fish.glb',NAME);beat=[2*np.degrees(q.z*(1 if q.w>=0 else -1)) for q in fish['Spine_2'][:-1]];i,j=sorted((int(np.argmin(beat)),int(np.argmax(beat))));beat=beat[i:j+1]+beat[i+1:j][::-1];beat=np.array(beat)/max(map(abs,beat));n=len(beat);at=lambda k,lag:float(np.interp((k-lag*n)%n,range(n+1),[*beat,beat[0]]))
    WAVE={'Root':(-3,.0),'Head':(-2.5,-.05),'Spine_1':(4,.10),'Spine_2':(6,.20),'Spine_3':(8,.32),'Spine_4':(10,.44),'Tail_0':(13,.58),'Upper_0':(9,.68),'Lower_0':(9,.68),'Upper_1':(8,.80),'Lower_1':(7,.80)}
    swim={b:[turn(a*at(k,l),.25*a*at(k,l+.3) if b=='Root' else 0) for k in range(n+1)] for b,(a,l) in WAVE.items()}
    for s,b in((-1,'FinL'),(1,'FinR')):swim[b+'_0']=[turn(0,0,5*at(k,.15+.2*s)) for k in range(n+1)];swim[b+'_1']=[turn(0,0,6*at(k,.35+.2*s)) for k in range(n+1)]
    gather=(body((40,-12,-15,-10,-7,2),(0,13,19,19,15,10),head=(0,14,0),jaw=58,fins=(30,-26),dorsal=-10),(-1.30,.90,0))
    lunge=(body((18,-3,-7,-5,-5,-4),(0,2,0,-4,-10,-16),head=(0,6,0),jaw=46,fins=(0,8),dorsal=6),(.55,1.0,0))
    after=(body((-2,5,4,1,-3,-6),(0,-7,-10,-12,-14,-16),head=(0,-12,0),jaw=8,fins=(-10,20),dorsal=16,roll=-5),(1.35,.36,0))
    back=(body((12,-3,-4,-3,-2,0),(0,-3,-5,-6,-6,-4),head=(0,0,0),jaw=16,fins=(2,6)),(.45,.50,0))
    out={'swim':swim,'blow':act([(0,*REST),(.28,*UP),(.42,*gather),(.49,*lunge),(.55,*HIT),(.64,*after),(.82,*back),(1,*REST)],2.4)}
    roar=(body((30,-9,-12,-7,-4,0),head=(0,14,0),jaw=60,fins=(18,-10)),(-.55,.85,0));roar2=(body((31,-9,-12,-7,-4,0),head=(7,16,5),jaw=54,fins=(22,-12)),(-.55,.88,0));roar3=(body((30,-9,-12,-7,-4,0),head=(-7,14,-5),jaw=60,fins=(18,-10)),(-.55,.85,0))
    out['breath']=act([(0,*roar),(.25,*roar2),(.5,*roar),(.75,*roar3),(1,*roar)],1.6)
    out['coil']=act([(0,*COIL),(1,*COIL)],.1)
    hurt=(body((26,-4,-10,-8,-4,0),(-6,9,12,8,4,0),head=(16,10,-14),jaw=40,fins=(24,-10),roll=-10),(-.75,.62,.15));out['hurt']=act([(0,*hurt),(1,*hurt)],.1)
    rear=(body((48,-8,-16,-12,-8,0),(0,-6,-8,-8,-6,-4),head=(8,18,0),jaw=60,fins=(40,-20)),(-.9,1.15,0));over=(body((20,4,0,0,0,0),(10,-10,-14,-12,-8,-4),head=(6,2,0),jaw=52,fins=(36,0),roll=42),(-.6,.55,0))
    out['death']=act([(0,*REST),(.28,*rear),(.62,*over),(1,*DEAD)],1.6);return out
if __name__=='__main__':
    mesh=bound(RIG,dress(build(),.55,.36));print('TRIS',len(mesh[0]))
    if 'look' in DO:
        cam=lambda m,yaw=0,w=10.5,aim=(0,.6,0):(m,yaw,48,aim,w)
        look('F:/ship-work/beasts3_files/shark_look.png',[cam(posed(RIG,mesh,*REST),-8),cam(posed(RIG,mesh,*REST),55),cam(posed(RIG,mesh,*REST),150),(posed(RIG,mesh,*REST),-25,14,(1.2,1.2,0),6.5),cam(posed(RIG,mesh,*UP),-8),cam(posed(RIG,mesh,*HIT),-8),cam(posed(RIG,mesh,*COIL),-8),cam(posed(RIG,mesh,*DEAD),-8)],400,4)
    if 'clips' in DO or 'export' in DO:
        C=clips()
        if 'clips' in DO:
            at=lambda c,t:(frame(C[c][0],t),C[c][1][round(t*(len(C[c][1])-1))]) if isinstance(C[c],tuple) else ({k:REST[0].get(k,ONE)@v for k,v in frame(C[c],t).items()},REST[1])
            look('F:/ship-work/beasts3_files/shark_clips.png',[(posed(RIG,mesh,*at(c,k/7)),-8,48,(0,.6,0),12) for c in C for k in range(8)],200,8)
        if 'export' in DO:
            export('rig_shark',RIG,mesh,C);whole=posed(RIG,mesh,*REST);save('titan0',whole,floor=-.35,plain=True);save('titan_shark_lite',whole,floor=-.6,tris=900)
