"""The two rulers of the Starfall Sea: the Jellyfish Queen and the Island Turtle, and the small things they throw.
blender -b --factory-startup --python tools/starbeasts.py [-- jelly turtle small]
Then: godot --headless --path game --script res://bake.gd -- titan
Posed by game/starborn.gd. They face +x with the water at y 0. titan6 and titan7 are the whole beasts at rest without
tags, for the chart, the trophy lawn and the boss icons."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from sculpt import *
PICK=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['jelly','turtle','small']
def eye(p,r,iris,side,look=(1,.1,.6),slit='140b18'):
    p=A(*p)*A(1,1,side);d=unit(A(*look)*A(1,1,side));e=unit(np.cross(A(0,1,0),d));u=np.cross(d,e)
    turn=lambda m:(m[0][:,:,0:1]*d+m[0][:,:,1:2]*u+m[0][:,:,2:3]*e+p,m[1])
    return join([turn(blob((0,0,0),(r*.72,r,r),iris,tag(EYE),10,7)),turn(blob((r*.46,0,0),(r*.36,r*.78,r*.24),slit,tag(MOUTH),8,5)),turn(blob((r*.62,r*.40,-r*.30*side),(r*.20,r*.20,r*.20),'ffffff',tag(EYE),6,4))])
def whole(index,m,tris):
    save('titan%d'%index,m,floor=-.35,plain=True,tris=tris)
# ------------------------------------------------------------------ Jellyfish Queen: part 2 marks the arms, they move in the shader
PINK,DEEP_,PEARL,GOLD='ff86a6','d23f78','fff0ee','f4b63f'
ROWS=[(0,3.55),(.62,3.50),(1.28,3.24),(1.84,2.78),(2.24,2.20),(2.50,1.60),(2.68,1.12),(2.60,.92)]
def bell(k=1.,lobes=16,rows=ROWS,t=0):
    R=np.array(rows,float)
    def pt(u,s):
        i=s*(len(R)-1);r,y=[np.interp(i,range(len(R)),R[:,j]) for j in(0,1)];a=u*tau;w=max(0.,(s-.55)/.45);r*=1+.055*w*cos(lobes*a);y-=.20*w*abs(sin(lobes*.5*a));return A(r*cos(a),y,r*sin(a))*k
    def col(u,s):
        rib=int(u*lobes*2)%4
        if s<.16:return PEARL
        if s>.84:return DEEP_
        return mix([PINK,'ffb3c4',PINK,'ff6f98'][rib],PEARL if rib==1 else DEEP_,(.55-.5*s) if rib==1 else s*.35)
    return grid(pt,lobes*2,(len(R)-1),col,t)
def arm(a,reach,rad,wave,c=PINK,k=18,bead=True,y0=1.05,r0=2.30):
    P=spline_([A(r0*cos(a),y0,r0*sin(a)),A((r0+.55)*cos(a),.62,(r0+.55)*sin(a))]+[A(q*cos(a+wave*sin((q-r0)*1.5)),.22+.10*sin(q*2.+a*3),q*sin(a+wave*sin((q-r0)*1.5))) for q in np.linspace(r0+1.3,reach,4)])
    f=lambda s:A(*[np.interp(s,np.linspace(0,1,len(P)),P[:,j]) for j in range(3)])
    q=[tube(f,lambda s:rad*(1-s)**.7+.030,lambda u,s:mix(c,PEARL,.15+.6*s) if int(s*k)%2 else c,tag(FIN,2),6,k)]
    if bead:
        for j in range(4):s=.30+.20*j;q.append(blob(f(s)+A(0,rad*.5,0),(rad*.62,)*3,'ffe9a8',tag(GLOW,2),6,4))
    q.append(blob(f(1.),(.11,.11,.11),'fff3c4',tag(GLOW,2),6,4));return join(q)
def spline_(P,n=40):
    P=[A(*p) for p in P];P=[2*P[0]-P[1]]+P+[2*P[-1]-P[-2]];q=[]
    for u in np.linspace(0,len(P)-3-1e-6,n):
        i=int(u);t=u-i;a,b,c,d=P[i:i+4];q.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    return np.array(q)
def crest(k=1.,n=16):
    """The gold rim: a band and points, a crown worn low."""
    q=[grid(lambda u,s:A((2.70+.10*sin(s*pi))*cos(u*tau),1.22-.16*s-.10*abs(sin(8*u*tau)),(2.70+.10*sin(s*pi))*sin(u*tau))*k,n*2,2,lambda u,s:mix(GOLD,'ffe08a',s),tag(EYE))]
    for j in range(n):
        a=(j+.5)*tau/n;h=.62 if j%2 else .38;b=A(2.66*cos(a),1.20,2.66*sin(a));q.append(leaf(b*k,(b+A(.14*cos(a),h*.6,.14*sin(a)))*k,(b+A(.02*cos(a),h,.02*sin(a)))*k,.17*k,(cos(a),0,sin(a)),'ffd257',tag(EYE),3,.3,.3,.9))
    return join(q)
def jelly():
    q=[bell(),crest()]
    # The heart shines through the crown of the bell
    for j in range(8):
        a=(j+.5)*tau/8;q.append(leaf((.35*cos(a),3.53,.35*sin(a)),(1.05*cos(a),3.42,1.05*sin(a)),(1.66*cos(a),3.00,1.66*sin(a)),.15,(cos(a)*.5,1,sin(a)*.5),'ffe48f',tag(GLOW),5,.25,.5,.25))
        for r,y,s in((2.10,2.50,.13),(2.43,1.86,.10)):b=(j+(.0 if r<2.3 else .5))*tau/8;q.append(blob((r*cos(b),y,r*sin(b)),(s,s,s),'fff6cf',tag(GLOW),7,5))
    q.append(blob((0,3.56,0),(.34,.14,.34),'fff6cf',tag(GLOW),9,5))
    q.append(grid(lambda u,s:A(2.5*(1-s)*cos(u*tau),1.05+.3*s,2.5*(1-s)*sin(u*tau)),16,2,'ffc27a',tag(GLOW)))
    for s in(-1,1):
        q.append(blob((2.02,2.06,.80*s),(.34,.40,.42),'7a1f4e',tag(HIDE),10,7));q.append(eye((2.18,2.06,.84),.33,'ffe45c',s,look=(1,.25,.42)))
        q.append(leaf((2.38,2.34,.34*s),(2.34,2.62,.92*s),(1.82,2.62,1.40*s),.17,(1,.7,.3*s),'7a1f4e',tag(HIDE),5,.5,.4,.6))
    arms=[]
    for j in range(16):
        a=(j+.5)*tau/16;back=.5-.5*cos(a);arms.append(arm(a,[4.5,3.7,5.0,3.9][j%4]+1.5*back,[.21,.12,.17,.11][j%4],.13*(1 if j%2 else -1),[PINK,'ffc9d6','e8588a','ffdfe6'][j%4],bead=j%2==0))
    # Frilled mouth arms trail astern
    for j in range(4):
        z=(j-1.5)*.52;f=lambda u,z=z,j=j:A(-.9-4.2*u,.60-.36*u+.06*sin(u*9+j),z*(1+1.1*u)+.22*sin(u*6+j));arms.append(sheet(f,lambda u,f=f,j=j:f(u)+A(.05*sin(u*30),.10+.05*cos(u*26),(.42-.25*u)*(1 if j%2 else -1)*(1+.3*sin(u*24))),16,2,lambda u,s:mix('ffe3e8',PINK,s),tag(FIN,2)))
    m=shade(join(q+arms),.8,.45);save('titan_jelly',m);whole(6,m,3600)
# ------------------------------------------------------------------ Island Turtle
HIDE_,DARK,PALE,SHELL,MOSS,BONE='3f8a5f','28583f','cfd39a','7c6236','6d9440','eadfbc'
def palm(x,y,z,s,lean):
    f=arc((x,y,z),(x+.10*cos(lean),y+.8*s,z+.10*sin(lean)),(x+.45*s*cos(lean),y+1.45*s,z+.45*s*sin(lean)));q=[tube(f,lambda t:.095*s*(1-.45*t),lambda u,t:'9a6a3c' if int(t*8)%2 else '7c5230',tag(METAL),6,8)];top=f(1.)
    for j in range(8):a=j*tau/8+lean;d=A(cos(a),0,sin(a));q.append(leaf(top,top+d*.55*s+A(0,.28*s,0),top+d*1.10*s+A(0,-.22*s,0),.17*s,(0,1,0),['5fae45','84c84f'][j%2],tag(FIN),5,.25,.45,.4))
    for j in range(3):q.append(blob(top+A(.10*cos(j*2.1),-.08,.10*sin(j*2.1))*s,(.075*s,)*3,'6b4226',tag(METAL),6,4))
    return join(q)
def column(x,z,h,y=2.22,r=.105,whole_=True):
    q=[rod((x,y-.1,z),(x,y+.10,z),r*1.6,r*1.5,'cfc6ac',tag(METAL),8),rod((x,y+.10,z),(x,y+h,z),r,r*.88,'efe7cf',tag(METAL),8)]
    if whole_:q.append(rod((x,y+h,z),(x,y+h+.10,z),r*1.5,r*1.6,'cfc6ac',tag(METAL),8))
    return join(q)
def box(c,s,col,t=tag(METAL)):
    c,s=A(*c),A(*s)*.5;V=[c+s*A(a,b,d) for a in(-1,1) for b in(-1,1) for d in(-1,1)];F=[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)];T=[];C=[]
    for f in F:k=hexa(col)*RNG.uniform(.94,1.05);T+=[[V[f[0]],V[f[1]],V[f[2]]],[V[f[0]],V[f[2]],V[f[3]]]];C+=[(*k,t)]*2
    return np.array(T),np.array(C)
def turtle():
    # Shell: a dark bed with bevelled plates, moss on the upper rows
    dome=[(3.02,.02),(2.96,.42),(2.58,1.02),(1.98,1.58),(1.20,1.96),(0,2.12)];wide=.86;q=[]
    P=lambda a,r,y:A(r*cos(a),y,r*wide*sin(a))
    q.append(grid(lambda u,s:P(u*tau,np.interp(s*5,range(6),[d[0] for d in dome]),np.interp(s*5,range(6),[d[1] for d in dome])),24,10,'3a2e1c',tag(HIDE)))
    for k,n in enumerate((18,12,10,8)):
        r0,y0=dome[k+(k>0)*0];r1,y1=dome[k+1]
        for i in range(n):
            o=.5*(k%2);V=[P((i+o)*tau/n,r0,y0),P((i+o+.5)*tau/n,r0,y0),P((i+o+1)*tau/n,r0,y0),P((i+o+1)*tau/n,r1,y1),P((i+o+.5)*tau/n,r1,y1),P((i+o)*tau/n,r1,y1)]
            c=sum(V)/6;N=unit(c*A(.5,1.1,.7));lift=[.05,.15,.15,.10][k];W=[c+(p-c)*.93 for p in V];U=[c+(p-c)*.66+N*lift for p in V];hi=c+N*(lift+.05);base=[SHELL,'8a6e3c','75703a',MOSS][k] if (i+k)%3 else ['6a5230','94783f','86873f','86ab4c'][k]
            T=[];C=[]
            for j in range(6):
                a,b=j,(j+1)%6
                for tri,sh in(((W[a],W[b],U[b]),.80),((W[a],U[b],U[a]),.80),((U[a],U[b],hi),1.08)):
                    T.append(tri);C.append((*np.clip(hexa(base)*sh*RNG.uniform(.95,1.05),0,255),tag(HIDE)))
            q.append((np.array(T),np.array(C)))
    q.append(blob((0,.02,0),(2.95,.34,2.55),PALE,tag(HIDE),22,5))
    # The island
    f=Field();f.ball((-.15,1.92,0),(1.62,.46,1.36),'e6cf94',tag(HIDE),.2).ball((-.25,2.02,.05),(1.36,.50,1.12),'74b348',tag(HIDE),.12).ball((-.75,2.10,-.25),(.62,.56,.55),'62a040',tag(HIDE),.12)
    q.append(f.mesh(900,.06))
    for x,z,s,l in((-.95,-.45,1.15,2.6),(-.55,.70,1.0,1.2),(-1.25,.25,.85,3.4),(.45,-.85,.80,-.9)):q.append(palm(x,2.35 if x<-.4 and z<.5 else 2.2,z,s,l))
    q+=[box((.42,2.36,.18),(1.10,.14,1.05),'cfc6ac'),box((.42,2.49,.18),(.92,.12,.88),'e2dabf'),column(.06,-.16,.95,2.55),column(.06,.52,.95,2.55),column(.78,-.16,.62,2.55,whole_=False),column(.78,.52,.34,2.55,whole_=False),box((.06,3.66,.18),(.28,.16,1.02),'efe7cf'),box((1.05,2.34,.72),(.36,.20,.20),'d8cfb4')]
    q.append(blob((.42,2.72,.18),(.15,.19,.15),'ffd25e',tag(GLOW),7,5))
    for x,y,z,s in((1.62,1.52,-.95,.62),(-1.9,1.20,1.15,.72),(-1.72,1.34,-1.20,.50),(1.40,1.55,1.05,.42)):
        o=unit(A(x,1.6,z))
        for j in range(4):a=j*1.7;d=unit(o+A(cos(a),0,sin(a))*.42*(j>0));q.append(leaf(A(x,y,z),A(x,y,z)+d*.55*s,A(x,y,z)+d*(1.25-.18*j)*s,.17*s,unit(np.cross(d,A(.3,.1,1))),'ffcf5a' if j%2 else 'ffe9a0',tag(GLOW),4,.8,.45,.7))
    q.append(horn((-2.75,.25,0),(-3.3,.22,.05),(-3.85,.08,.12),.30,HIDE_,tag(HIDE)))
    body=shade(join(q),.8,.55);save('titan_turtle_body',body)
    # Head: its origin is the root of the neck
    def skin(p,n,c):
        k=sin(p[0]*5.1+1.7*sin(p[2]*4.3))*cos(p[2]*5.7+p[1]*3.);return PALE if n[1]<-.45 else (DARK if k>.42 else (mix(HIDE_,'7fbf7a',.5) if k<-.6 else None))
    f=Field();f.limb((-.75,-.10,0),(.85,.30,0),.66,.54,HIDE_,tag(HIDE),.2).ball((1.52,.52,0),(.88,.60,.68),HIDE_,tag(HIDE),.25).ball((1.10,.72,0),(.62,.48,.62),DARK,tag(HIDE),.2)
    for s in(-1,1):f.limb((1.30,.98,.30*s),(2.02,.86,.44*s),.17,.13,DARK,tag(HIDE),.10)
    h=[dye(f.mesh(1500,.05,carve=[((1.75,.10,0),(.95,.20,.52))]),skin)]
    h.append(tube(arc((1.85,.66,0),(2.62,.66,0),(2.60,.02,0)),lambda t:.05+.36*(1-t)**.8,lambda u,t:mix('d9a24a','6b4423',t),tag(HORN),9,7))
    for s in(-1,1):
        h.append(eye((1.88,.66,.52),.215,'ffb52e',s,look=(.8,.25,.75)));h.append(leaf((2.22,.84,.30*s),(1.95,1.02,.62*s),(1.35,1.02,.78*s),.13,(.3,1,.5*s),DARK,tag(HIDE),5,.6,.4,.7))
        for j in range(3):h.append(horn((1.05-.38*j,.95-.16*j,.34*s),(.85-.4*j,1.28-.14*j,.46*s),(.55-.42*j,1.36-.12*j,.52*s),.12,BONE,tag(HORN),6,4))
    jaw=[blob((.55,-.06,0),(.88,.17,.50),HIDE_,tag(HIDE),12,6),blob((.60,.06,0),(.70,.07,.38),'a8424e',tag(MOUTH),10,4),horn((1.05,-.02,0),(1.45,.02,0),(1.52,.24,0),.24,'c08a3c',tag(HORN),7,5)]
    hinge=A(1.20,.14,0);both_=shade(join(h+[(jaw_[0]+hinge,jaw_[1]) for jaw_ in jaw]),.7,.5);n=len(join(h)[0]);head=(both_[0][:n],both_[1][:n]);jaw=(both_[0][n:]-hinge,both_[1][n:])
    save('titan_turtle_head',head);save('titan_turtle_jaw',jaw)
    # Flippers: origin at the joint, they reach out to +z
    def fin(l,w,back):
        a=leaf((.10,.02,-.35),(.42,.12,l*.45),(-back,.0,l),w,(0,1,0),lambda u,s:[HIDE_,'56a06f',DARK][int(s*9+u*4)%3],tag(HIDE),9,.20,.45,.62);k=[a]
        for j in range(4):s=.22+.17*j;p=arc((.10,.02,-.35),(.42,.12,l*.45),(-back,.0,l))(s);k.append(blob(p+A(.12,.10,0),(w*.30*(1-.5*s),.06,w*.34*(1-.5*s)),'9ccf8a' if j%2 else DARK,tag(HIDE),7,4))
        for j in range(3):p=arc((.10,.02,-.35),(.42,.12,l*.45),(-back,.0,l))(.66+.12*j);k.append(horn(p+A(w*.45*(1-.25*j),.02,0),p+A(w*.45*(1-.25*j)+.16,.03,.06),p+A(w*.45*(1-.25*j)+.18,0,.24),.06,BONE,tag(HORN),5,3))
        return shade(join(k),.5,.35)
    front,rear=fin(3.0,.74,1.0),fin(1.55,.52,.75);save('titan_turtle_fin',front);save('titan_turtle_paddle',rear)
    at=lambda m,p,yaw=0.:move(m,p,1.,yaw);NECK,SHOULDER,HIP=(2.45,.62,0),(1.55,.22,1.95),(-2.05,.15,1.50)
    m=[body,move(head,NECK,pitch=.10),move((jaw[0]+hinge,jaw[1]),NECK,pitch=.04),both(at(front,SHOULDER,-.10)),both(at(rear,HIP,.35))];whole(7,join(m),4200)
# ------------------------------------------------------------------ what they throw
def small():
    k=.30;rows=[(0,1.9),(1.15,1.72),(1.85,1.2),(2.2,.55),(2.1,.3)]
    q=[bell(k,8,rows),grid(lambda u,s:A(2.15*(1-s)*cos(u*tau),.42+.2*s,2.15*(1-s)*sin(u*tau))*k,10,1,'ffd98a',tag(GLOW)),blob((0,1.92*k,0),(.9*k,.25*k,.9*k),'fff3c4',tag(GLOW),8,4)]
    for j in range(8):a=(j+.5)*tau/8;q.append(tube(arc((1.9*k*cos(a),.4*k,1.9*k*sin(a)),(2.3*k*cos(a),-.8*k,2.3*k*sin(a)),(1.5*k*cos(a+.5),-2.3*k,1.5*k*sin(a+.5))),lambda s:.045*(1-s)+.012,PINK if j%2 else PEARL,tag(FIN),5,5))
    save('titan_jelly_mini',shade(join(q),.4,.35))
    # One stinging arm along +x, twelve units long, laid on the water
    f=lambda s:A(12.*s,.16+.10*sin(s*19),.22*sin(s*13));q=[tube(f,lambda s:.30*(1-s)**.6+.05,lambda u,s:[PINK,'ffc9d6'][int(s*26)%2],tag(FIN),7,40)]
    for j in range(12):q.append(blob(f(.04+.08*j)+A(0,.24*(1-.07*j)**.6,0),(.17*(1-.05*j),)*3,'ffe9a8',tag(GLOW),7,5))
    save('titan_jelly_arm',join(q))
    # A boulder off the turtle's back, moss still on it
    f=Field();[f.ball(c,r,k,tag(HIDE),.12) for c,r,k in(((0,0,0),(.62,.50,.55),'a39a86'),((.28,.16,.20),(.40,.36,.36),'b8ae98'),((-.30,-.10,-.18),(.38,.36,.40),'8d8472'))];save('titan_rock',dye(f.mesh(170,.07),lambda p,n,c:'7fb04c' if n[1]>.72 else None))
    # A falling star. The tail points up along +y.
    q=[blob((0,0,0),(.52,.52,.52),'ffe28a',tag(EYE),9,6)]
    for j in range(5):a=j*tau/5;q.append(rod((.30*cos(a),0,.30*sin(a)),(.92*cos(a),.10,.92*sin(a)),.20,.01,'fff2c0',tag(EYE),4))
    for w,l,c in((.50,2.6,'ffb83e'),(.34,4.2,'ffd877'),(.18,6.0,'fff3cc')):q.append(rod((0,.1,0),(0,l,0),w,.01,c,tag(EYE),7))
    save('titan_star',join(q))
for name in PICK:globals()[name]()
