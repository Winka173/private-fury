"""One visible tool for each trade of the common ships, and where it stands on each hull: art/kit_*.geo and art/kits.json.
python tools/trade_kits.py   then   bake.gd -- kit_      Read by game/fury/trade_kits.gd. Axes as in tools/foes.py.
Alpha: 19 sailcloth, 250 a light of its own (paint.gdshader)."""
import sys,json,re,pathlib
from math import sin,cos,pi,tau
import numpy as np
import geometry as geo
from geometry import v,box,rod,face,rgb,X,Y,Z
from foes import ball,cloth,jit,INK,IRON,STEEL,BRASS,RED,BONE
OAK,DARK='8a5a33','4a2f1c'
def lit(k):
    for i in range(k,len(geo.colors)):geo.colors[i]=geo.colors[i][:3]+bytes([250])
def staff(x,z,h,col,shape,mark=None):
    """A signal staff: the shape of the flag tells the trade from afar."""
    rod((x,0,z),(x,h,z),.045,DARK,4,.03);ball((x,h+.04,z),.075,BRASS,5,3)
    n=5
    def f(u,q):
        w=.10*sin(u*5.)*u;t={'tail':1-.42*abs(2*q-1)**.01*(1-abs(2*q-1))*u,'tri':1.,'square':1.}[shape];half=.34*(1-u*.92) if shape=='tri' else .34;return v(x-1.15*u*t,h-.36+half*(1-2*q)-.06*u,z+w)
    cloth(f,lambda u,q:mark if mark and .28<u<.66 and abs(q-.5)<.26 else col,n,4)
def wheels(x0,x1,z,r=.17):
    for x in(x0,x1):
        for s in(-1,1):rod((x,r,s*z),(x,r,s*(z+.10)),r,DARK,8);rod((x,r,s*(z+.10)),(x,r,s*(z+.13)),r*.4,STEEL,6)
def gun():
    # A long brass chaser on a swivel: the ship that keeps its distance.
    rod((0,0,0),(0,.16,0),.58,DARK,12,.54);rod((0,.16,0),(0,.20,0),.50,BRASS,12,.48);box((-.05,.36,0),(.9,.34,.44),OAK);box((-.05,.56,0),(.72,.10,.50),DARK)
    P=[(-.86,.20),(-.74,.27),(-.30,.25),(.30,.21),(1.15,.165),(1.32,.17),(1.38,.235),(1.56,.215)];a=lambda x:v(x,.74+.10*x,0)
    for i,((x0,r0),(x1,r1)) in enumerate(zip(P,P[1:])):rod(a(x0),a(x1),r0,jit(('b9781f','e0a540','d3952f','e0a540','b9781f','f6cd6a','f6cd6a')[i],.03),10,r1,caps=False)
    for x in(-.30,.30,.78):rod(a(x-.05),a(x+.05),.285-.06*(x+.3),jit('f6cd6a'),10)
    rod(a(1.50),a(1.562),.155,INK,9);rod(a(-.86),a(-.84),.20,jit(BRASS),10);ball(a(-1.0),.13,BRASS,6,4);rod((0,.72,-.34),(0,.72,.34),.08,IRON,6)
    for i in range(5):ball((-.86+.22*(i%3),.13+.17*(i//3),-.62+.10*(i//3)),.12,IRON,6,4)
    staff(-.95,.0,2.5,'f4ead0','tail',RED)
def mortar():
    # A pot of bronze that looks straight up, glowing inside, shells beside it.
    rod((0,0,0),(0,.20,0),.80,DARK,14,.76);rod((0,.20,0),(0,.26,0),.70,IRON,14,.66)
    P=[(.22,.46),(.45,.62),(.80,.64),(1.02,.58),(1.10,.70),(1.26,.70)];tilt=v(.20,1,0)
    for i,((y0,r0),(y1,r1)) in enumerate(zip(P,P[1:])):rod(tilt*y0,tilt*y1,r0,jit(('3b4250','4a5364','e0a540','4a5364','e0a540')[i],.03),12,r1,caps=False)
    n=12;ring=lambda y,r:[tilt*y+v(r*cos(tau*k/n),0,r*sin(tau*k/n)) for k in range(n)];A,B,C=ring(1.26,.70),ring(1.26,.50),ring(.95,.42)
    for k in range(n):m=(k+1)%n;face(jit('f6cd6a'),A[k],B[k],B[m],A[m]);face(jit('3a1c14'),B[k],C[k],C[m],B[m])
    k=len(geo.colors);face('ff8a2a',*C[::-1]);face('ffd76a',*[p*v(.55,1,.55)+Y*.01+v(.085,0,0) for p in C[::-1]]);lit(k)
    for s in(-1,1):box((.05,.42,s*.68),(.60,.46,.12),OAK);rod((.10,.62,s*.60),(.10,.62,s*.80),.12,STEEL,7)
    for x,z,y in((-.95,-.34,.20),(-.95,.10,.20),(-1.02,-.12,.52),(-.72,.52,.20)):ball((x,y,z),.21,INK,8,5,lambda d:'e2452f' if abs(d[1])<.26 else None);rod((x,y+.19,z),(x+.03,y+.32,z),.035,'e8d8b0',4)
    staff(-.60,-.72,2.7,'e2452f','tri',INK)
def ram():
    # Origin: the stem at the water. An iron beak with a shark's grin.
    R=[(-.70,.52,.62),(-.15,.44,.52),(.55,.30,.36),(1.30,.10,.12)];P=[[v(x,.42+h*cos(a),w*sin(a)) for a in (tau*(k+.5)/8 for k in range(8))] for x,w,h in R]
    for i in range(3):
        for k in range(8):m=(k+1)%8;face(jit(('5a6475','6d788a','8d98a8')[i] if k in(6,7,0) else ('3b4250','4a5364','5a6475')[i],.05),P[i][k],P[i][m],P[i+1][m],P[i+1][k])
    tip=v(1.95,.44,0)
    for k in range(8):face(jit('dfe6ee' if k in(6,7,0) else '9aa5b4'),P[3][k],P[3][(k+1)%8],tip)
    for x in(-.42,.18):w=np.interp(x,[r[0] for r in R],[r[1] for r in R])+.05;h=np.interp(x,[r[0] for r in R],[r[2] for r in R])+.05;q=lambda a,x:v(x,.42+h*cos(a),w*sin(a));[face(jit(BRASS),q(a,x-.07),q(b,x-.07),q(b,x+.07),q(a,x+.07)) for a,b in ((tau*(k+.5)/8,tau*(k+1.5)/8) for k in range(8))]
    for s in(-1,1):
        for x,l in((-.50,.62),(-.02,.55),(.45,.42)):w=np.interp(x,[r[0] for r in R],[r[1] for r in R]);rod((x,.50,s*w*.9),(x+.28,.56,s*(w+l)),.13,jit(STEEL),5,.01)
        ball((.72,.62,s*.20),.105,'ffe27a',6,4,lambda d:INK if d[0]>.55 else None)
    for i in range(5):x=.10+.24*i;w=np.interp(x,[r[0] for r in R],[r[1] for r in R]);h=np.interp(x,[r[0] for r in R],[r[2] for r in R]);[face(jit(BONE),v(x-.10,.42+.30*h,s*w*.98),v(x+.12,.42+.30*h,s*w*.96),v(x+.01,.42-.42*h,s*w*1.10)) if s>0 else face(jit(BONE),v(x+.12,.42+.30*h,s*w*.96),v(x-.10,.42+.30*h,s*w*.98),v(x+.01,.42-.42*h,s*w*1.10)) for s in(-1,1)]
def shield(hand):
    # Hung outboard, one for every post of the rail. Origin on the rail, face towards +z.
    o=v(0,-.02,.10);n=10;ring=lambda r,z:[o+v(r*cos(tau*k/n),r*sin(tau*k/n)*.98,z+.10*r*0) for k in range(n)];A,B,C,D=ring(.44,-.05),ring(.44,.03),ring(.34,.08),ring(.15,.12)
    q=lambda c,*p:face(jit(c),*(p if hand>0 else p[::-1]))
    f=lambda p:p*v(1,1,hand)
    for k in range(n):
        m=(k+1)%n
        for a,b,c in((A,B,'b9781f'),(B,C,'f0bd4a'),(C,D,'c23a2e' if k%2 else 'f4ead0')):q(c,f(a[m]),f(a[k]),f(b[k]),f(b[m]))
        q('f6cd6a',f(D[m]),f(D[k]),f(o+v(0,0,.24)))
def guard():
    # A keep amidships: an iron turret with crenels and a red cone for the watch.
    rod((0,0,0),(0,.95,0),.56,jit('5a6475'),10,.50);rod((0,.95,0),(0,1.10,0),.62,jit('7a8596'),10,.62)
    for k in range(0,10,2):a=tau*k/10;box((.53*cos(a),1.22,.53*sin(a)),(.22,.26,.22),'8d98a8')
    for y in(.30,.68):rod((0,y-.04,0),(0,y+.04,0),.585-.04*y,jit(BRASS),10,caps=False)
    rod((0,1.08,0),(0,1.14,0),.40,DARK,8);staff(0,0,2.9,'c23a2e','square','f0bd4a')
def mend():
    # The floating workshop: a green awning with a white cross, planks, a pot of glue with a lamp.
    for x in(-.62,.62):
        for z in(-.50,.50):rod((x,0,z),(x,.95,z),.05,DARK,4)
    G=('4fae5a','43994e');n=4
    for s in(-1,1):
        for k in range(n):
            a,b=-.80+1.6*k/n,-.80+1.6*(k+1)/n;q=[v(a,1.34,0),v(b,1.34,0),v(b,.92,s*.70),v(a,.92,s*.70)];c=G[k%2] if k in(0,3) else 'f4f0dc';c=G[k%2];face(rgb(c),*(q[::-1] if s>0 else q),wind=19);face(rgb('2f6f3a'),*(q if s>0 else q[::-1]),wind=19)
            e=[v(a,.92,s*.70),v(b,.92,s*.70),v((a+b)/2,.72,s*.73)];face(rgb('f4f0dc'),*(e[::-1] if s>0 else e),wind=19);face(rgb('f4f0dc'),*(e if s>0 else e[::-1]),wind=19)
        p=lambda x,t:v(x,1.355-.42*t,s*.70*t)
        for x0,x1,t0,t1 in((-.13,.13,.14,.86),(-.38,.38,.36,.64)):q=[p(x0,t0),p(x1,t0),p(x1,t1),p(x0,t1)];face(rgb('fffdf0'),*(q[::-1] if s>0 else q),wind=19)
    for i in range(4):box((-1.12+.06*i,.08+.09*i,0),(.16,.07,1.2-.1*i),('b98a55','c99a62')[i%2])
    rod((1.02,0,.30),(1.02,.42,.30),.24,jit('8a5a33'),8,.22);rod((1.02,.14,.30),(1.02,.22,.30),.25,STEEL,8);k=len(geo.colors);rod((1.02,.42,.30),(1.02,.46,.30),.19,'8dffb0',8);lit(k)
    rod((1.0,.0,-.34),(1.16,.95,-.34),.06,'c99a62',5);box((1.17,1.0,-.34),(.24,.24,.50),STEEL)
def call():
    # A great horn on a stand: it calls the next ship.
    for a in(.5,2.6,4.7):rod((.34*cos(a),0,.34*sin(a)),(0,.72,0),.07,DARK,5,.05)
    P=[(v(-1.02,1.52,0),.05),(v(-.80,1.18,0),.075),(v(-.44,.92,0),.11),(v(.02,.84,0),.16),(v(.50,.98,0),.24),(v(.88,1.26,0),.38),(v(1.10,1.50,0),.62)]
    for i,((a,r),(b,q)) in enumerate(zip(P,P[1:])):rod(a,b,r,jit(('b9781f','d3952f','e0a540','d3952f','e0a540','f6cd6a')[i],.03),10,q,caps=False)
    a=P[-1][0];u=v(.62,.78,0)/np.linalg.norm(v(.62,.78,0));rod(a-u*.02,a+u*.06,.64,jit('f6cd6a'),10,.64,caps=False);n=10;e=np.cross(u,Z);R=lambda r,o:[a+u*o+(cos(tau*k/n)*e+sin(tau*k/n)*Z)*r for k in range(n)];A,B=R(.64,.06),R(.22,-.34)
    for k in range(n):m=(k+1)%n;face(jit('8a4a1c'),A[m],A[k],B[k],B[m]);face(jit('8a4a1c'),A[k],A[m],B[m],B[k])
    face(rgb(INK),*B);face(rgb(INK),*B[::-1]);rod((-.1,.80,0),(.14,.88,0),.20,jit(RED),8)
    # Signal line with three flags
    rod((-1.2,0,0),(-1.2,2.5,0),.045,DARK,4,.03)
    for i,c in enumerate(('3f7fd0','ffd25a','e2452f')):
        h=2.35-.46*i;f=lambda u,q:v(-1.2-.78*u,h-.40*q-.05*u,.10*sin(u*5+i)*u);cloth(f,c,3,2)
KITS=dict(gun=gun,mortar=mortar,ram=ram,guard=guard,mend=mend,call=call)
def mounts():
    """For every common hull: the emptiest round of deck, the stem, and the line of the rail."""
    from atlas_world import EmbreeScene,TriangleMesh
    src=pathlib.Path('game/fury/voyage.gd').read_text(encoding='utf8');hulls=sorted(set(re.findall(r'"([a-z]+_\d)"',src[src.index('const FACTION'):src.index('func hull_of')])));out={}
    for h in hulls:
        b=(geo.out/f'tier_{h}.geo').read_bytes();n=int.from_bytes(b[:4],'little');t=np.frombuffer(b,'<f4',n*3,4).reshape(-1,3,3).copy();al=np.frombuffer(b,'u1',n*4,4+12*n).reshape(-1,3,4)[:,0,3]
        sc=EmbreeScene();TriangleMesh(sc,t.astype('f').copy());xs=np.arange(-3.4,3.4,.1);zs=np.arange(-1.6,1.61,.1);G=np.stack(np.meshgrid(xs,zs,indexing='ij'),-1).reshape(-1,2);o=np.c_[G[:,0],np.full(len(G),20.),G[:,1]].astype('f');r=sc.run(o,np.tile(np.array([0,-1,0],'f'),(len(o),1)),output=1);H=np.where(r['primID']>=0,20-r['tfar'],-1.).reshape(len(xs),len(zs))
        best=None
        for i,x in enumerate(xs):
            if abs(x)>2.7:continue
            for rad in(.75,.65,.55,.45,.35):
                m=((xs[:,None]-x)**2+zs[None,:]**2)<=rad**2;q=H[m];y=np.median(q);bad=(q>y+.5).mean()+(q<y-.25).mean()*.6
                if y>.3 and y<2.1 and bad<.16:
                    s=rad-.10*abs(x+.6)*.3-bad*.5
                    if best is None or s>best[0]:best=(s,float(x),float(np.percentile(q,70)),rad)
                    break
        low=t.reshape(-1,3);near=low[(low[:,1]<.75)&(low[:,1]>.05)];stem=near[abs(near[:,2])<(.3 if (abs(near[:,2])<.3).any() else 9.)][:,0].max();rail=[]
        hullish=low[np.repeat(al<14,3)]
        for x in np.linspace(-1.9,1.7,5):q=hullish[(abs(hullish[:,0]-x)<.45)&(hullish[:,1]<1.35)&(hullish[:,1]>.5)];k=abs(q[:,2]).max() if len(q) else 1.;y=q[abs(q[:,2])>k-.08][:,1].max() if len(q) else .9;rail.append([round(float(x),3),round(float(y),3),round(float(k),3)])
        out[h]=dict(deck=[round(best[1],3),round(best[2],3),round(best[3],3)] if best else None,stem=round(float(stem),3),rail=rail);print(h,out[h]['deck'],out[h]['stem'],[r[1:] for r in rail])
    (geo.out/'kits.json').write_text(json.dumps(out),newline='\n')
if __name__=='__main__':
    for n,f in KITS.items():f();geo.save('kit_'+n)
    shield(1);geo.save('kit_shield_r');shield(-1);geo.save('kit_shield_l')
    mounts()
