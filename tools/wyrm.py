"""What the Ice Sea Dragon and the Leviathan share: a body on a long spine, a head with a jaw, poses drawn as curves.
At rest the body lies straight along x: neck forward from the root, trunk and tail behind it. The root sits under the
water where the neck comes up. A pose is a curve for the neck, a curve for the body, and where the head looks."""
from rigkit import *
TOP,FLANK=(1.,0.),(0.,1.)
class Wyrm:
    def __init__(s,necks,nl,bodies,bl,hinge,head,more=None):
        """necks, bodies: number of bones. nl, bl: their length. hinge: of the jaw, from the head joint."""
        s.nn,s.nl,s.nb,s.bl,s.hinge=necks,nl,bodies,bl,A(*hinge)*head;s.neck=necks*nl;s.size=head;R=s.rig={'Root':(None,(0,0,0),(.4,0,0))}
        for i in range(bodies):R['Body_%d'%i]=('Body_%d'%(i-1) if i else 'Root',(-i*bl,0,0),(-(i+1)*bl,0,0))
        for i in range(necks):R['Neck_%d'%i]=('Neck_%d'%(i-1) if i else 'Root',(i*nl,0,0),((i+1)*nl,0,0))
        h=s.o=A(s.neck,0,0);R['Head']=('Neck_%d'%(necks-1),tuple(h),tuple(h+A(2*head,0,0)));R['Jaw']=('Head',tuple(h+s.hinge),tuple(h+s.hinge+A(1.6*head,0,0)))
        for b,(up,a,c) in (more or {}).items():
            q=h if up=='Head' else A(0,0,0);k=head if up=='Head' else 1.;R[b]=(up,tuple(q+A(*a)*k),tuple(q+A(*c)*k))
        s.line=['Body_%d'%i for i in reversed(range(bodies))]+['Neck_%d'%i for i in range(necks)]+['Head'];s.mid=[-(i+.5)*bl for i in reversed(range(bodies))]+[(i+.5)*nl for i in range(necks)]+[s.neck+.30*head]
    def skin(s,P):
        t=np.interp(P[:,0],s.mid,range(len(s.mid)));return {n:np.clip(1-np.abs(t-i),0,1) for i,n in enumerate(s.line)}
    def at(s,x):
        """Weights of one place on the back, for a thing that stands on it."""
        w={k:float(v[0]) for k,v in s.skin(A([x,0,0]).reshape(1,3)).items() if v[0]>.01};return w
    def put(s,m):
        """From head space (joint at 0, one unit = one head) to the straight body."""
        return m[0]*s.size+s.o,m[1]
    # --- pose
    def pose(s,neck,body,look,jaw,way=(0,0,0),extra=None,jawside=0):
        """neck, body: knots from the root outward. look: (yaw, pitch, roll) of the head in the world."""
        base=A(*neck[0]);p={};N=thread(neck,[s.nl]*s.nn);B=thread([base,*body],[s.bl]*s.nb)
        for J,name,d in((N,'Neck_',1),(B,'Body_',-1)):
            up=ONE
            for i,q in enumerate(ride(J,d)):p[name+str(i)]=up.inverted()@q;up=q
            if d>0:p['Head']=up.inverted()@turn(*look)
        p['Jaw']=turn(jawside,-jaw);p.update(extra or {});return p,tuple(base)
    def act(s,keys,seconds,lag=.05,extra=None):
        """keys: [(0..1, pose dict)]. Runs smoothly through them; the body follows the neck a little later, the tail last.
        extra(pose dict) -> turns of the bones a beast has besides."""
        T=[k for k,_ in keys];n=round(seconds*FPS)+1;K=lambda name:glide([(t,np.array(p[name],float).ravel()) for t,p in keys]);F={k:K(k) for k in keys[0][1]};C={};way=[];shape=np.array(keys[0][1]['body']).shape[0]
        for i in range(n):
            t=i/(n-1);d={k:f(t) for k,f in F.items()};raw=[F['body'](max(0,t-lag*(j+1)/shape) if t<1 else 1).reshape(-1,3)[j] for j in range(shape)]
            # The tail must be home when the clip ends.
            e=max(0,min(1,(t-.85)/.15));late=np.array(raw);now=d['body'].reshape(-1,3);p,w=s.pose(d['neck'].reshape(-1,3),late*(1-e)+now*e,d['look'],float(d['jaw'][0]),extra=extra(d) if extra else None)
            for b,q in p.items():C.setdefault(b,[]).append(q)
            way.append(Vector(w))
        for b,q in C.items():
            for i in range(1,n):
                if q[i].dot(q[i-1])<0:q[i]=-q[i]
        return C,way
    def still(s,key,extra=None):return s.act([(0,key),(1,key)],.1,0,extra)
    def swim(s,beat,yaw,lift,waves,n=45,more=None):
        """A library beat handed down the spine: each joint later, and wider toward the tail. Added on top of a pose."""
        o={}
        for i in range(s.nb):u=(i+1)/s.nb;o['Body_%d'%i]=[turn(yaw*(.35+.65*u)*beat(k/n-waves*u),lift*(.4+.6*u)*beat(k/n-waves*u-.27)) for k in range(n+1)]
        for i in range(s.nn):u=(i+1)/s.nn;o['Neck_%d'%i]=[turn(1.6*beat(k/n-.1*u),1.5*beat(k/n-.3-.12*u)) for k in range(n+1)]
        o['Head']=[turn(-2.6*beat(k/n-.18),-2.8*beat(k/n-.5)) for k in range(n+1)];o['Jaw']=[turn(0,2.2*beat(k/n-.6)-1.2) for k in range(n+1)];o.update({b:[f(beat,k/n) for k in range(n+1)] for b,f in (more or {}).items()});return o
    # --- body
    def trunk(s,prof,coat,step=.36,belly=1.07):
        """prof: [(x, half width, half height)]. coat(ring, band 0..6 from the back to the belly, x) -> colour or (colour, tag).
        The belly runs in plates: its rings step in and out."""
        X=[k[0] for k in prof];f=lambda x,i:float(np.interp(x,X,[k[i] for k in prof]));n=round((X[-1]-X[0])/step);xs=np.linspace(X[0],X[-1],n+1);R=[]
        for i,x in enumerate(xs):
            w,h=f(x,1),f(x,2);b=belly if i%2 else 2-belly;half=[(h,0),(.90*h,.40*w),(.52*h,.84*w),(.02*h,w),(-.46*h,.86*w*(b*.3+.7)),(-.84*h*b,.46*w*b),(-.94*h*b,0)]
            R.append([A(x,y,-z) for y,z in half]+[A(x,y,z) for y,z in reversed(half[:-1])])
        return loft(R,lambda i,j:coat(i,min(j,11-j),(xs[i]+xs[i+1])*.5),tag(HIDE)),lambda x:(f(x,1),f(x,2))
    # --- head
    def skull(s,top,jaw,c):
        """top: [(x, crown, lip, half width)], jaw: [(x, lip, chin, half width)], cheek to nose. c: colours."""
        P=[];hide=tag(HIDE)
        def half(x,t,l,w):
            h=t-l;q=[(t,0),(t-.03*h,.38*w),(t-.24*h,.80*w),(t-.58*h,w),(l+.16*h,.97*w),(l,.93*w)];return [A(x,y,-z) for y,z in reversed(q)]+[A(x,y,z) for y,z in q[1:]]
        H=[half(*r) for r in top];nose=A(top[-1][0]+.06,(top[-1][1]+top[-1][2])*.5,0)
        P.append((loft(H+[[nose]*11],lambda i,j:c['skull'][min(j,9-j)] if i<len(H)-1 else c['skull'][2],hide),'Head'));P.append((loft([[H[0][5]*0+A(top[0][0]-.1,.3,0)]*11,H[0]],lambda i,j:c['skull'][3],hide),'Head'))
        roof=[[A(x-.01,l,-.93*w),A(x-.04,l+.04,-.76*w),A(x-.04,l+.40*(t-l),-.42*w),A(x-.04,l+.46*(t-l),0),A(x-.04,l+.40*(t-l),.42*w),A(x-.04,l+.04,.76*w),A(x-.01,l,.93*w)] for x,t,l,w in top];P.append((loft(roof,lambda i,j:c['gum'] if j in(0,5) else c['maw'],tag(MOUTH)),'Head'))
        def chin(x,l,b,w):
            h=l-b;q=[(l,.94*w),(l-.30*h,w),(l-.72*h,.78*w),(b,.30*w),(b,0)];return [A(x,y,-z) for y,z in q]+[A(x,y,z) for y,z in reversed(q[:-1])]
        J=[chin(*r) for r in jaw];tip=A(jaw[-1][0]+.06,(jaw[-1][1]*.7+jaw[-1][2]*.3),0);P.append((loft(J+[[tip]*9],lambda i,j:c['jaw'][min(j,7-j)],tag(HIDE,3)),'Jaw'))
        bed=[[A(x-.01,l,-.94*w),A(x-.04,l-.03,-.76*w),A(x-.04,l-.40*(l-b),-.44*w),A(x-.04,l-.46*(l-b),0),A(x-.04,l-.40*(l-b),.44*w),A(x-.04,l-.03,.76*w),A(x-.01,l,.94*w)] for x,l,b,w in jaw];P.append((loft(bed,lambda i,j:c['gum'] if j in(0,5) else c['maw'],tag(MOUTH)),'Jaw'))
        a,b=jaw[0][0],jaw[-1][0];y=np.interp((a+b)/2,[r[0] for r in jaw],[r[1]*.62+r[2]*.38 for r in jaw]);P.append((blob(((a+b)*.5,y+.02,0),((b-a)*.40,.09,jaw[len(jaw)//2][3]*.44),c['tongue'],tag(MOUTH),8,5),'Jaw'));P.append((blob((top[0][0]+.35,.0,0),(.34,.40,top[0][3]*.74),c['maw'],tag(MOUTH),8,5),'Head'));return P
    def eyes(s,p,d,r,iris,core,lid,brow,slit='140a22'):
        """p: place of the right eye, d: where it looks, r: size. brow: three rings of an angry ridge over it, [(inner, top, outer)]."""
        P=[]
        for side in(-1,1):
            f=A(1,1,side);e0=unit(A(*d)*f);e=unit(np.cross(A(0,1,0),e0));u=np.cross(e0,e);o=A(*p)*f;T=lambda q,e0=e0,e=e,u=u,o=o:(q[0][:,:,0:1]*e0+q[0][:,:,1:2]*u+q[0][:,:,2:3]*e+o,q[1])
            P.append((T(blob((0,0,0),(.10,r*1.22,r*1.36),lid,tag(HIDE),10,6)),'Head'));P.append((T(blob((.05,0,0),(.11,r,r*1.14),iris,tag(EYE),10,6)),'Head'));P.append((T(blob((.10,-.02,0),(.09,r*.62,r*.62),core,tag(EYE),8,5)),'Head'));P.append((T(blob((.155,-.01,0),(.05,r*.66,r*.20),slit,tag(MOUTH),6,4)),'Head'));P.append((T(blob((.19,r*.30,-r*.30*side),(.03,r*.20,r*.20),'ffffff',tag(EYE),5,4)),'Head'))
            b=[[A(*q)*f for q in ring] for ring in brow];b=[q+[q[0]] for q in b];P.append((loft([[b[0][0]]*4]+b+[[sum(b[-1][:3])/3]*4],lambda i,j:lid if j==2 else (s.browcol[0] if j==0 else s.browcol[1]),tag(HIDE)),'Head'))
        return P
def run(name,number,W,build,clips,keys,extra,DO):
    RIG=W.rig;mesh=bound(RIG,dress(build(),.55,.30));print('TRIS',len(mesh[0]),'BONES',len(RIG));F='F:/ship-work/beasts3_files/'
    P={k:W.act([(0,v),(1,v)],.04,0,extra) for k,v in keys.items()};at=lambda k:posed(RIG,mesh,frame(P[k][0],0),P[k][1][0])
    if 'look' in DO:
        cam=lambda m,yaw=0,w=12.5,aim=(-1.,.6,0):(m,yaw,48,aim,w);r=at('REST')
        look(F+name+'_look.png',[cam(r,-8),cam(r,60),(r,-14,48,(1.2,2.6,0),6.5),(r,-30,12,(.6,2.2,0),7.5),cam(at('UP'),-8),cam(at('HIT'),-8),cam(at('COIL'),-8),cam(at('ROAR'),-8)],400,4)
    if 'clips' in DO or 'export' in DO:
        C=clips()
        if 'clips' in DO:
            def one(c,t):
                if isinstance(C[c],tuple):return frame(C[c][0],t),C[c][1][round(t*(len(C[c][1])-1))]
                a=frame(P['REST'][0],0);return {b:a.get(b,ONE)@q for b,q in {**{k:ONE for k in a},**frame(C[c],t)}.items()},P['REST'][1][0]
            look(F+name+'_clips.png',[(posed(RIG,mesh,*one(c,k/7)),-8,48,(-.8,.6,0),13.5) for c in C if c not in('coil','hurt') for k in range(8)],200,8)
        if 'export' in DO:export('rig_'+name,RIG,mesh,C);save('titan%d'%number,at('REST'),floor=-.35,plain=True)
