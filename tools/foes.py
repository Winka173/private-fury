"""The enemies of the later seas: minelayer, whaler, bomb ketch and storm ray. All four made here, about 1,500 triangles each.
python tools/foes.py   then   bake.gd -- tier_miner  (tier_whaler, tier_mortar, titan_ray, foe_, shade_tier_..., wreck_tier_...)
Axes: x forward, y up, z to the right, water at y 0. The ships go through paint.gdshader (alpha 19 = sailcloth),
the ray through rigged.gdshader (alpha = what it is made of, see tools/sculpt.py)."""
import struct,sys
from collections import defaultdict
from math import sin,cos,pi,tau
import numpy as np
import geometry as geo
from geometry import v,box,rod,face,curve,rgb,X,Y,Z
from fracture310 import clip,cap
rng=np.random.default_rng(23)
jit=lambda c,a=.05:rgb(c)*(1+rng.uniform(-a,a))
INK,IRON,STEEL,BRASS,RED,BONE='1b1a20','2c313c','8d98a8','e0a540','ff4a35','efe3c8'

def hull(pts,cols,deck,rail,keel='2a1c18',lift=.16):
    """pts: (x, half beam, height of the side) from stern to bow. cols: four strakes from the water up."""
    rows=[(-.12,.66),(.26,.90),(.52,.98),(.78,1.02),(1.,1.)]
    ring=lambda k,w:[v(x*(.90+.10*k),max(k*y,-.12),z*w) for x,z,y in pts]
    R=[ring(k,w) for k,w in rows]
    for i,c in enumerate([keel]+cols[1:]):
        for s in(-1,1):
            q=v(1,1,s)
            for j in range(len(pts)-1):
                col=c(j) if callable(c) else c
                face(jit(col),R[i][j]*q,R[i][j+1]*q,R[i+1][j+1]*q,R[i+1][j]*q)
        for j in(0,len(pts)-1):face(jit(c(j) if callable(c) else c),R[i][j],R[i][j]*v(1,1,-1),R[i+1][j]*v(1,1,-1),R[i+1][j])
    top=R[-1]
    for j,(a,b) in enumerate(zip(top,top[1:])):
        for k in range(-2,2):
            p=lambda q,u:q*v(1,1,u/2.)-Y*.05
            face(jit(deck,.10),p(a,k),p(a,k+1),p(b,k+1),p(b,k))
    for s in(-1,1):
        line=[q*v(1,1,s) for q in top]
        for a,b in zip(line,line[1:]):
            face(jit(rail),a-Y*.02,b-Y*.02,b+Y*lift,a+Y*lift);n=v(0,0,-s*.10)
            face(jit(rail),a+Y*lift,b+Y*lift,b+Y*lift+n,a+Y*lift+n);face(jit(rail),a+Y*lift+n,b+Y*lift+n,b+n-Y*.05,a+n-Y*.05)
    return top

def ball(c,r,col,n=8,m=5,tint=None,squash=1.):
    """Faceted ball. tint(direction) may change a face."""
    c=np.array(c,float);p=lambda i,j:c+r*v(sin(pi*j/m)*cos(tau*(i+.5*(j%2))/n),squash*cos(pi*j/m),sin(pi*j/m)*sin(tau*(i+.5*(j%2))/n))
    for j in range(m):
        for i in range(n):
            o=(j%2)
            A=[p(i,j),p(i+1,j)];B=[p(i+(0 if o else 0),j+1),p(i+1,j+1)]
            for q in((A[0],A[1],B[1] if o else B[0]),(B[0],B[1],A[0] if o else A[1])):
                q=list(q)
                if np.linalg.norm(np.cross(q[1]-q[0],q[2]-q[0]))<1e-7:continue
                if np.cross(q[1]-q[0],q[2]-q[0])@(sum(q)/3-c)>0:q[1],q[2]=q[2],q[1]
                d=sum(q)/3-c;k=tint(d/np.linalg.norm(d)) if tint else None
                face(jit(k or col,.07),*q)

def mine(c,r,flag=True):
    """A yellow drum with black bands, a white lid and a red pennant. The player's own mines are dark balls with red horns,
    so these have another shape and another colour. The same thing stands on the racks and in the water."""
    c=np.array(c,float);H=[(-.95,.52,INK),(-.60,.98,'f6c12c'),(-.16,1.02,INK),(.16,1.02,'f6c12c'),(.58,.94,INK),(.74,.72,'f4ead0'),(.98,.40,None)]
    for (a,ra,k),(b,rb,_) in zip(H,H[1:]):rod(c+Y*a*r,c+Y*b*r,ra*r,jit(k),8,rb*r,caps=False)
    face(jit('f4ead0'),*[c+r*v(.40*cos(-q*tau/8),.98,.40*sin(-q*tau/8)) for q in range(8)])
    if flag:
        rod(c+Y*r*.9,c+Y*r*2.5,r*.09,INK,4,caps=False)
        q=[c+Y*r*2.5,c+Y*r*1.75,c+r*v(-1.05,2.12,.12)];face(jit(RED),*q);face(jit(RED),*q[::-1])

def cloth(f,col,nu=6,nv=5):
    g=[[f(i/nu,j/nv) for i in range(nu+1)] for j in range(nv+1)]
    for j in range(nv):
        for i in range(nu):
            c=col((i+.5)/nu,(j+.5)/nv) if callable(col) else col
            if c is not None:face(rgb(c)*(1-.05*(i%2)),g[j][i],g[j+1][i],g[j+1][i+1],g[j][i+1],wind=19)

def miner():
    # A broad barge with an open stern: mines roll off the back. One low sail, so the black balls are what you see.
    P=[(-2.75,1.12,.74),(-2.1,1.26,.76),(-1.1,1.34,.78),(0.,1.34,.80),(1.1,1.22,.84),(1.9,.94,.96),(2.45,.52,1.12),(2.62,.30,1.20)]
    warn=lambda j:'f6c12c' if j%2 else INK
    hull(P,[INK,'4e6b3a','5f8246',warn],'b08a58','3c532d')
    # Striped ramp at the stern and two rails that carry the mines
    for k in range(6):box((-2.86,.80,-.90+.36*k),(.34,.14,.36),'f6c12c' if k%2 else INK)
    for z in(-.62,.62):
        for dz in(-.26,.26):rod((-3.05,.86,z+dz),(.25,1.16,z+dz),.055,'8a5a30',5)
        for i in range(3):mine((-2.42+.98*i,1.34+.09*i,z),.45,i==0)
    # Wheelhouse forward with a yellow roof
    box((1.05,1.10,0),(.80,.62,.96),'7a5a36');box((1.05,1.14,0),(.84,.20,.72),'ffe08a')
    for s in(-1,1):face(jit('f6c12c'),v(.50,1.40,0)+Y*.24,v(1.60,1.40,0)+Y*.24,v(1.60,1.38,s*.66),v(.50,1.38,s*.66));face(jit('f6c12c'),v(1.60,1.40,0)+Y*.24,v(.50,1.40,0)+Y*.24,v(.50,1.38,s*.66),v(1.60,1.38,s*.66))
    rod((.36,.8,0),(.36,3.25,0),.075,'4a3019',6,.05);rod((.44,3.05,-1.02),(.44,3.05,1.02),.05,'4a3019',5)
    def sail(u,q):s=u*2-1;return v(.50+.34*sin(pi*q)*(1-.4*s*s)+.10*q,3.05-1.42*q,s*(1.0+.06*q))
    def paint(u,q):
        d=np.hypot((u-.5)*2.,(q-.5)*1.45)
        return RED if d<.24 else (INK if d<.62 else 'f4ead0')
    cloth(sail,paint,10,8)
    rod((2.35,1.12,0),(3.15,1.42,0),.08,'4a3019',6,.04)

def whaler():
    # Long and low, with the ribs of a whale for bulwarks and a great crossbow on the bow.
    P=[(-3.15,.48,1.10),(-2.6,.70,.96),(-1.6,.84,.82),(-.2,.88,.78),(1.2,.80,.82),(2.3,.56,.98),(3.0,.26,1.22),(3.3,.07,1.38)]
    hull(P,[INK,'17444f','1f5f6b',BONE],'a9825a','123640')
    # Ribs: five pairs, tips bent in, tallest amidships
    for i,x in enumerate((-2.05,-1.42,-.79,-.16,.47)):
        h=(1.05,1.30,1.42,1.34,1.08)[i]
        for s in(-1,1):
            w=np.interp(x,[p[0] for p in P],[p[1] for p in P]);q=[v(x,.74,s*(w+.02)),v(x-.05,.90+h*.34,s*(w+.34)),v(x-.12,.90+h*.76,s*(w+.24)),v(x-.20,.90+h,s*(w-.16))]
            for (a,b),r0,r1 in zip(zip(q,q[1:]),(.115,.105,.085),(.105,.085,.025)):rod(a,b,r0,jit(BONE,.03),6,r1,caps=False)
    # Mast aft with one ochre sail cut to a point
    rod((-1.0,.8,0),(-1.15,4.1,0),.08,'5a3b22',6,.045);rod((-.86,1.72,0),(-3.05,1.86,.34),.05,'5a3b22',5)
    a,b,c=v(-1.16,4.0,0),v(-1.02,1.74,0),v(-3.05,1.90,.34)
    cloth(lambda u,q:a*(1-q)+(b*(1-u)+c*u)*q+v(0,0,.34)*sin(pi*u)*sin(pi*q),lambda u,q:BONE if .46<q<.62 else ('e2733a' if q<.9 else 'b9502a'),6,8)
    # The harpoon gun: bone arms, a steel shaft out over the bow, a barbed red head
    box((2.25,1.14,0),(.50,.34,.42),'5a3b22');rod((1.35,1.30,0),(3.05,1.62,0),.10,'5a3b22',6)
    for s in(-1,1):
        q=[v(2.72,1.58,0),v(2.66,1.64,s*.62),v(2.34,1.66,s*1.16),v(2.02,1.74,s*1.34)]
        for (m,n),r0,r1 in zip(zip(q,q[1:]),(.12,.10,.075),(.10,.075,.03)):rod(m,n,r0,BONE,6,r1,caps=False)
        rod(q[-1],(1.55,1.42,0),.022,INK,4)
    harpoon(v(1.5,1.50,0),v(1,.17,0),2.55)
    rod((-2.95,1.0,0),(-3.3,1.75,0),.05,'5a3b22',5)

def harpoon(o,d,L):
    d=np.array(d,float);d/=np.linalg.norm(d);o=np.array(o,float);e=o+d*L;side=np.cross(d,Y);side/=np.linalg.norm(side);up=np.cross(side,d)
    rod(o,e,.055,STEEL,6)
    for q in(side,-side,up):
        face(jit(RED),e+d*.42,e-d*.34+q*.27,e-d*.10);face(jit('c8321f'),e-d*.10,e-d*.34+q*.27,e+d*.42)

def mortar():
    # A round tub with one enormous barrel. Cream sides, so the black mouth stands out.
    P=[(-2.65,.78,1.06),(-2.2,1.16,.96),(-1.3,1.42,.86),(-.2,1.50,.82),(.9,1.44,.86),(1.8,1.14,.98),(2.4,.66,1.16),(2.62,.34,1.26)]
    hull(P,[INK,'7d2a24','a2382c','f0dcae'],'b88c58','7d2a24')
    # Turntable
    for r,y,c in((1.12,.80,BRASS),(.92,.94,'5a3b22')):rod((-.15,y-.10,0),(-.15,y+.12,0),r,c,12)
    # Barrel: thick, tilted to the bow, brass hoops, fire in the throat
    a=v(-.72,1.05,0);d=v(.60,.80,0);d/=np.linalg.norm(d)
    for s0,s1,r0,r1,c in((0,.30,.50,.62,IRON),(.30,.46,.69,.69,BRASS),(.46,1.16,.58,.60,'3a4150'),(1.16,1.34,.70,.70,BRASS),(1.34,1.78,.62,.74,IRON)):rod(a+d*s0,a+d*s1,r0,c,10,r1,caps=s0==0)
    e=np.cross(d,Z);ring=lambda r,s:[a+d*s+r*(cos(i*tau/10)*e+sin(i*tau/10)*Z) for i in range(10)];o,i1,i2=ring(.74,1.78),ring(.54,1.80),ring(.42,1.52)
    for i in range(10):face(jit(BRASS),o[i-1],o[i],i1[i],i1[i-1]);face(jit('ff8a2a'),i1[i-1],i1[i],i2[i],i2[i-1])
    face('ffd25e',*i2);face('ffd25e',*i2[::-1])
    for s in(-1,1):box((-.35,1.18,s*.72),(.62,.62,.16),'7d2a24');rod((-.35,1.42,s*.84),(-.35,1.42,s*.60),.13,BRASS,8)
    # Shells stacked on both ends, a stub mast aft with a black pennon sail
    for x,z in((1.42,-.42),(1.42,.42),(1.86,0)):ball((x,1.10,z),.27,IRON,7,5,lambda q:'ff8a2a' if q[1]>.72 else None)
    ball((1.55,1.46,0),.27,IRON,7,5,lambda q:'ff8a2a' if q[1]>.72 else None)
    rod((-1.95,.9,0),(-1.95,3.0,0),.08,'4a3019',6,.05);rod((-1.90,2.84,-.92),(-1.90,2.84,.92),.045,'4a3019',5)
    def sail(u,q):s=u*2-1;return v(-1.86+.26*sin(pi*q),2.84-1.34*q+.22*q*abs(s),s*(.9-.10*q))
    def paint(u,q):
        s=abs(u-.5)*2;return 'ffd25e' if s<.20+.22*q and q>.42 and q<.86 else ('ff8a2a' if s<.42+.16*q and q>.20 and q<.92 else '2a2730')
    cloth(sail,paint,10,7)

# --- the ray ------------------------------------------------------------------
HIDE,FIN,HORN,EYE,GLOW,MOUTH=range(6)
def ray():
    T=lambda s:s*24
    NAVY,BLUE,SKY,GOLD,PALE='26327e','3d55c4','57c9ff','ffd53a','dfeaf5'
    SPAN=3.1;n,m=8,6
    lead=lambda w:1.55-.55*w-.95*w**2.4;trail=lambda w:-1.25+.15*w+.95*w**1.5-.75*max(0,w-.62)
    thick=lambda w,u:(.50*(1-w)**1.5+.05)*sin(pi*min(1,max(0,u*.94+.03)))**.7
    def p(w,u,s,top):x=lead(w)*(1-u)+trail(w)*u;return v(x,.34+(1 if top else -.55)*thick(w,u),s*SPAN*w)
    def put(c,q,t):face(jit(c),*q,wind=t)
    for s in(-1,1):
        for i in range(n):
            a,b=i/n,(i+1)/n
            for j in range(m):
                c0,c1=j/m,(j+1)/m;w=(a+b)/2
                top=SKY if j==0 or i>=n-1 else (GOLD if (j==m-1 and i>0) else (BLUE if (i+j)%3==0 or i<2 and j<3 else NAVY))
                q=[p(a,c0,s,True),p(b,c0,s,True),p(b,c1,s,True),p(a,c1,s,True)]
                put(top,q if s<0 else q[::-1],T(FIN if i>2 else HIDE))
                q=[p(a,c0,s,False),p(b,c0,s,False),p(b,c1,s,False),p(a,c1,s,False)];put(PALE,q if s>0 else q[::-1],T(HIDE))
        # A bolt of lightning down each wing, proud of the skin
        Zg=[(.10,.30),(.34,.52),(.40,.24),(.66,.50),(.70,.30),(.96,.46)]
        for k in range(len(Zg)-1):
            (w0,u0),(w1,u1)=Zg[k],Zg[k+1];g=lambda w,u:p(w,u,s,True)+Y*.10;h=.105*(1-.35*k/5)
            face(jit(GOLD,.02),g(w0,u0-h),g(w1,u1-h),g(w1,u1+h),g(w0,u0+h),wind=T(GLOW))
        # Horns that frame the mouth, eye on the shoulder
        b=v(1.42,.42,s*.34);rod(b-X*.25,b+v(.34,.06,s*.10),.17,jit(NAVY),6,.12,wind=T(HIDE));rod(b+v(.34,.06,s*.10),b+v(.78,.02,-s*.02),.12,jit(SKY),6,.02,wind=T(HIDE))
        c=len(geo.points);ball((1.10,.80,s*.48),.21,GOLD,8,5,lambda d:INK if d[0]>.35 and abs(d[2]-s*.1)<.5 and d[1]>-.3 else None)
        for q in range(c//3,len(geo.colors)//3):
            for r in range(3):geo.colors[q*3+r]=geo.colors[q*3+r][:3]+bytes([T(EYE)])
    # Ridge down the back, and a whip of a tail with a forked bolt at its end
    R=[v(1.05,.90,0),v(.35,1.02,0),v(-.45,.92,0),v(-1.15,.58,0)]
    for a,b in zip(R,R[1:]):
        for s in(-1,1):put(SKY,[a,b,b+v(0,-.20,s*.22),a+v(0,-.20,s*.22)][::s],T(HIDE))
    L=[v(-1.1,.45,0),v(-1.9,.42,0),v(-2.7,.40,0),v(-3.5,.40,0),v(-4.2,.42,0)]
    for k,(a,b) in enumerate(zip(L,L[1:])):rod(a,b,.15-.03*k,jit([NAVY,BLUE,NAVY,GOLD][k]),6,.12-.03*k,caps=False,wind=T(GLOW if k==3 else HIDE))
    for s in(-1,1):
        q=[v(-4.1,.44,0),v(-4.55,.48,s*.52),v(-4.50,.48,s*.20),v(-5.0,.48,s*.10)];put(GOLD,[q[0],q[1],q[2]],T(GLOW));put(GOLD,[q[0],q[2],q[3]],T(GLOW))

def pieces(name,beam):
    """Break a hull as tools/fleet_wreck.py does."""
    d=(geo.out/f'tier_{name}.geo').read_bytes();n=struct.unpack('<I',d[:4])[0];xyz=np.frombuffer(d,'<f4',n*3,4).reshape(-1,3);col=np.frombuffer(d,np.uint8,n*4,4+12*n).reshape(-1,4).astype(float);parts=defaultdict(list)
    for tri in np.column_stack((xyz,col)).reshape(-1,3,7):
        if tri[:,1].mean()>1.38 and abs(tri[:,0].mean())<2.6:parts['main'].extend(tri);continue
        for i,(lo,hi) in enumerate([(-9.,-.89),(-.89,.99),(.99,9.)]):
            q=clip(tri,lo,1)
            if q:q=clip(q,hi,-1)
            for j in range(2,len(q)):parts[str(i)].extend([q[0],q[j-1],q[j]])
    for i,k in enumerate([-.89,.99]):
        for a,s in((i,1),(i+1,-1)):c=[];cap(c,k,s,False);c=np.array(c);c[:,2]*=beam;parts[str(a)].extend(c)
    for key,rows in parts.items():a=np.array(rows);(geo.out/f'wreck_tier_{name}_{key}.geo').write_bytes(struct.pack('<I',len(rows))+a[:,:3].astype('<f4').tobytes()+a[:,3:].astype('u1').tobytes())

def shadow(name):
    d=(geo.out/f'tier_{name}.geo').read_bytes();n=struct.unpack('<I',d[:4])[0];t=np.frombuffer(d,'<f4',n*3,4).reshape(-1,3,3);area=np.linalg.norm(np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]),axis=1);q=t[np.sort(np.argsort(-area)[:420])]
    (geo.out/f'shade_tier_{name}.geo').write_bytes(struct.pack('<I',len(q)*3)+q.astype('<f4').tobytes()+bytes(len(q)*12))

if __name__=='__main__':
    for name,make,beam in(('miner_1',miner,1.30),('whaler_1',whaler,.86),('mortar_1',mortar,1.46)):
        make();geo.save('tier_'+name);pieces(name,beam);shadow(name)
    ray();geo.save('titan_ray')
    mine((0,0,0),.62);geo.save('foe_mine')
    harpoon(v(-2.4,0,0),X,2.4);geo.save('foe_harpoon')
    ball((0,0,0),.5,IRON,8,6,lambda q:'ff8a2a' if abs(q[0])<.28 else None);geo.save('foe_shell')
    rod((0,0,0),(1,0,0),.5,'d8b27a',5,caps=False);geo.save('foe_rope')
