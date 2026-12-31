"""Giant Shark, Ice Sea Dragon, Leviathan, Phoenix and the Kraken's head.
blender -b --factory-startup --python tools/titans.py [-- shark dragon leviathan phoenix kraken]
Then: godot --headless --path game --script res://bake.gd -- titan   (and -- deep47_mantle)
Swimmers are three meshes: body (x = distance along the spine), head and jaw. titanN is the whole beast at
rest without tags, for the chart, the trophy lawn and the title card. Parts sit at x -1.85, 0, 1.85."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from sculpt import *
PICK=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['shark','dragon','leviathan','phoenix','kraken']
def sweep(L,rows,col,t,n=14,m=44,square=0.):
    """Hide around the spine. rows: (s 0..1, half height up, half height down, half width)."""
    R=np.array(rows,float);r=lambda s:[np.interp(s,R[:,0],R[:,k]) for k in(1,2,3)]
    def pt(u,s):
        a=u*tau;h,d,w=r(s);c,q=cos(a),sin(a);k=1/(abs(c)**(2+square)+abs(q)**(2+square))**(1/(2+square));return A(s*L,(h if c>0 else d)*c*k,w*q*k)
    return grid(pt,n,m,lambda u,s:col(s,cos((u)*tau),sin(u*tau)),t),r
def eye(p,r,iris,side,part=0,look=(1,.1,.6),slit='140b18'):
    """Ball, slit and spark, turned outward."""
    p=A(*p)*A(1,1,side);d=unit(A(*look)*A(1,1,side));e=unit(np.cross(A(0,1,0),d));u=np.cross(d,e)
    turn=lambda m:(m[0][:,:,0:1]*d+m[0][:,:,1:2]*u+m[0][:,:,2:3]*e+p,m[1])
    return join([turn(blob((0,0,0),(r*.72,r,r),iris,tag(EYE,part),10,7)),turn(blob((r*.46,0,0),(r*.36,r*.78,r*.24),slit,tag(MOUTH),8,5)),turn(blob((r*.62,r*.40,-r*.30*side),(r*.20,r*.20,r*.20),'ffffff',tag(EYE),6,4))])
def finish(name,index,parts,L,scale,lite=0,far=3400):
    body,head,jaw,hinge=parts;P=poses()[name];S=spline(P['idle']);print(name,'spine',round(float(np.linalg.norm(np.diff(S,axis=0),axis=1).sum()),2),'declared',P['length'])
    whole=join([body,head,(jaw[0]+A(*hinge),jaw[1])])if False else None
    head_,body_=shade(join([head,(jaw[0]+A(*hinge),jaw[1])])),shade(body)
    k=len(head[0]);head,jaw=(head_[0][:k],head_[1][:k]),(head_[0][k:]-A(*hinge),head_[1][k:])
    save('titan_%s_body'%name,body_);save('titan_%s_head'%name,head);save('titan_%s_jaw'%name,jaw)
    op=.38 if name=='shark' else .30;opened=move(jaw,hinge,pitch=-op)
    whole=join([bend(body_,S,L),seat(join([head,opened]),S,scale)])
    save('titan%d'%index,whole,floor=-.35,plain=True,tris=far)
    if lite:save('titan_%s_lite'%name,whole,floor=-.35,tris=lite)
# ------------------------------------------------------------------ Giant Shark: scarred, wearing the harpoons of everyone who tried
def shark():
    L=7.2;BACK,SIDE,BELLY='22405c','3d6483','dfe8e2'
    def col(s,c,q):
        if c<-.18:return mix(BELLY,'c3d2d2',max(0,s*.4))
        k=c+.12*sin(s*37)+.10*sin(q*5+s*19);return BACK if k>.52 else (SIDE if k>.02 else '7f9ca6')
    body,r=sweep(L,[(0,.10,.10,.05),(.05,.17,.17,.08),(.12,.22,.20,.16),(.28,.52,.46,.48),(.48,.86,.74,.86),(.66,1.0,.86,1.04),(.82,.95,.84,1.02),(.93,.84,.76,.92),(1.,.80,.72,.88)],col,lambda u,s:tag(HIDE,1 if s<.20 else 0),16,30)
    q=[body];s0=.06*L
    # Crescent tail, the first station
    for sy,h,b in((1,2.05,-1.25),(-1,1.35,-.95)):
        q.append(leaf((s0+.55,.05*sy,0),(s0+.15,.95*sy,0),(b,h*sy,0),.58,(0,0,1),'2b4f6d',tag(FIN,1),6,.16,.25,.9))
    # Dorsal fin with a bite out of it and a rag of a flag: the second station
    fin=lambda u:A(3.25+1.95*u,.80+.10*sin(u*pi),0)
    edge=lambda u:A(2.62+1.02*u+.55*u*u,2.95-1.25*(1-u)**1.1-.95*u**3.2-(.42 if .22<u<.44 else 0.),0)
    for z in(-1,1):q.append(sheet(lambda u:fin(u)+A(0,0,.17*z*sin(pi*u)),lambda u:edge(u)+A(0,0,.02*z),9,4,lambda u,s:mix(BACK,'4b7795',s*.8) if (int(u*9)+int(s*4))%3 else '1d3850',tag(FIN,2)))
    q.append(leaf((1.6,.62,0),(1.45,.95,0),(1.0,1.15,0),.30,(0,0,1),BACK,tag(FIN),3,.2,.3,.9))
    for s in(-1,1):
        # Long pectoral blades held out like wings
        q.append(leaf((5.0,-.10,.72*s),(4.75,.02,2.2*s),(3.35,-.02,3.55*s),.72,(0,1,0),'2d5270',tag(FIN),6,.14,.30,.95))
        q.append(leaf((2.35,-.18,.40*s),(2.1,-.16,1.0*s),(1.55,-.16,1.35*s),.30,(0,1,0),'2d5270',tag(FIN),4,.14,.3,.9))
        for j in range(5):x=5.86-.23*j;q.append(leaf((x+.04,.42,.955*s),(x-.05,.08,1.06*s),(x-.02,-.30,.97*s),.055,(0,0,s),'16293a',tag(MOUTH),3,.5,.3,.6))
        # Old scars, pale and raised
        for x,y,l in((4.2,.45,.7),(3.9,.38,.62),(2.9,.36,.5)):
            w=r(x/L);z=w[2]*(1-(y/w[0])**2)**.5;q.append(leaf((x,y+.12,z*s*.99),(x-l*.5,y+.04,z*s*1.03),(x-l,y-.12,z*s*.97),.045,(0,.3,s),'c9b9ad',tag(HORN),3,.5,.4,.4))
    # Harpoons with a rope and a torn pennant
    for (x,y,z),(dx,dy,dz),ln in(((4.35,.72,.52),(-.45,1.,.55),1.55),((3.05,.62,-.42),(-.65,1.,-.35),1.30),((5.35,.80,-.35),(-.30,1.,-.62),1.05)):
        d=unit(A(dx,dy,dz));a=A(x,y,z);q.append(rod(a,a+d*ln,.045,.04,'8a5a32',tag(METAL),5));q.append(rod(a-d*.05,a+d*.26,.075,.06,'aeb9c0',tag(METAL),6))
        q.append(tube(arc(a+d*(ln-.12),a+d*(ln-.3)+A(-.7,.05,.1),a+A(-1.45,.18,.05*np.sign(z))),lambda t:.022,'d8c08c',tag(FIN),4,6))
    q.append(leaf((3.52,1.62,.94),(3.2,1.72,1.1),(2.75,1.50,1.0),.19,(.2,.3,1),'c23a2c',tag(FIN),4,.05,.2,.95))
    # Barnacles
    for j in range(13):
        x=RNG.uniform(1.8,5.6);a=RNG.uniform(-1.1,1.1);w=r(x/L);p=A(x,w[0]*cos(a),w[2]*sin(a));n=unit(A(0,cos(a),sin(a)));k=RNG.uniform(.05,.10);q.append(rod(p-n*.02,p+n*k*.9,k,k*.55,'cfd2c0',tag(HORN),6))
    # Head: blunt wedge, brows like a frown, teeth in two rows. Neck joins at x=0.
    f=Field();f.ball((.05,.04,0),(.86,.80,.90),SIDE,tag(HIDE),.3).limb((.2,.22,0),(1.75,.38,0),.66,.34,SIDE,tag(HIDE),.25).ball((1.95,.42,0),(.42,.24,.36),SIDE,tag(HIDE),.15)
    for s in(-1,1):f.limb((.55,.62,.50*s),(1.30,.56,.42*s),.17,.12,BACK,tag(HIDE),.10).limb((.1,-.08,.72*s),(1.25,.02,.52*s),.24,.16,SIDE,tag(HIDE),.12)
    head=f.mesh(1500,carve=[((1.02,-.42,0),(1.12,.50,.58))])
    head=dye(head,lambda p,n,c:'7d2a33' if (p[1]<.10 and abs(p[2])<.56 and .0<p[0]<1.95 and n[1]<.2 and (p[0]-1.02)**2/1.4+(p[2]/.62)**2<1) else (BELLY if p[1]<-.05+.10*sin(p[0]*7) else (BACK if n[1]>.35+.12*sin(p[0]*9) else SIDE)))
    h=[head]
    for s in(-1,1):
        h.append(eye((.92,.40,.545*s*s),.165,'ffb52e',s,0,(.55,.25,1.)));h.append(leaf((.52,.62,.60*s),(.95,.70,.70*s),(1.34,.42,.56*s),.13,(0,1,.4*s),'152b40',tag(HIDE),3,.5,.4,.5))
        for j in range(2):h.append(leaf((1.98,.52,.14*s),(2.05,.56,.18*s),(2.12,.50,.20*s),.035,(0,1,0),'10202e',tag(MOUTH),2,.5))
    def rim(t,back,front,w):a=(t-.5)*pi*1.12;return A(back+(front-back)*cos(a)**.8 if cos(a)>0 else back+.3*cos(a),0,w*sin(a))
    for row,(k,fr,w,l) in enumerate(((17,1.80,.56,.38),(13,1.62,.45,.24))):
        for j in range(k):
            t=(j+.5)/k;p=rim(t,.42,fr,w)+A(0,.06+.06*row,0);c=1-abs(t-.5);h.append(leaf(p+A(0,.10,0),p+A(.05,-.10,0),p+A(-.05,-l*c*1.15,0)*A(1,1,1)*1.,.085,unit(p-A(.8,0,0)),'fff6e2',tag(HORN,3),2,.5,.25,.95))
    # Lower jaw, the third station. Hinge at its origin.
    f=Field()
    for s in(-1,1):f.limb((-.05,.0,.62*s),(.95,-.10,.52*s),.20,.17,SIDE,tag(HIDE,3),.12).limb((.95,-.10,.52*s),(1.45,-.06,.0),.17,.16,SIDE,tag(HIDE,3),.12)
    f.ball((.72,-.20,0),(.85,.14,.52),'8f3540',tag(MOUTH),.10)
    jaw=dye(f.mesh(620,.045),lambda p,n,c:'9c3a45' if (n[1]>.45 and abs(p[2])<.48 and p[0]<1.32) else (BELLY if n[1]<.25 else 'a9bdc0'))
    j_=[jaw,blob((.60,-.05,0),(.52,.09,.24),'d0626a',tag(MOUTH),9,5)]
    for row,(k,fr,w,l) in enumerate(((15,1.44,.55,.36),(11,1.25,.42,.22))):
        for j in range(k):
            t=(j+.5)/k;p=rim(t,.12,fr,w)+A(0,.02,0);c=1-abs(t-.5);j_.append(leaf(p-A(0,.06,0),p+A(.06,.12,0),p+A(-.03,l*c*1.15,0),.08,unit(p-A(.5,0,0)),'fff6e2',tag(HORN,3),2,.5,.25,.95))
    finish('shark',0,(join(q),join(h),join(j_),(.42,-.36,0)),L,1.,1050)
# ------------------------------------------------------------------ Ice Sea Dragon: a Vietnamese rồng with a mane of frost and antlers of ice
def dragon():
    L=14.6;BACK,MID,BELLY,ICE_,PALE='0f4a72','1f7fa8','f4e9c8','a9ecff','eafcff'
    r_=[(0,.10,.10,.10),(.05,.24,.22,.22),(.18,.42,.38,.40),(.36,.60,.54,.60),(.56,.68,.60,.70),(.74,.62,.55,.62),(.88,.50,.45,.50),(1.,.52,.46,.52)]
    def col(s,c,q):
        if c<-.45:return BELLY if int(s*88)%2 else 'd9c795'
        k=(int(s*44)+int((q+1)*3))%2;return mix(BACK,MID,.75*k) if c>.15 else mix(MID,'46b3cf',.6*k)
    body,r=sweep(L,r_,col,lambda u,s:tag(HIDE,1 if s<.16 else (2 if .34<s<.66 else 0)),12,62)
    q=[body]
    # Ice fan at the tail
    for a,l in((-1.0,1.25),(-.62,1.75),(-.22,2.15),(.22,2.15),(.62,1.75),(1.0,1.25)):q.append(leaf((.55,.0,.0),(-.2*cos(a),.55*l*sin(a)*.9,.16*sin(a*3)),(.35-l*cos(a),l*sin(a)*1.05,.10*sin(a*5)),.26,(0,0,1),mix(ICE_,PALE,.5+.5*sin(a*4)),tag(ICE,1),4,.45,.45,.45))
    # Crest: tall frost blades over the coil are the scales that can be broken off
    for j in range(40):
        s=.09+.88*(j+.5)/40;h=r(s)[0];mid=.34<s<.66;l=(.62+.22*sin(j*2.1)) if mid else (.34+.14*sin(j*1.7)+.30*max(0,(s-.82)*5))
        q.append(leaf((s*L+.16,h*.82,0),(s*L-.05,h+l*.55,0),(s*L-.55*l-.10,h+l,.05*sin(j*2.3)),.21 if mid else .15,(0,0,1),lambda u,t,j=j:mix(['2f8fc4','3ba6d6','2579b4'][j%3],PALE,t**1.6),tag(ICE,2 if mid else 0),3,.5,.4,.8))
        if mid:
            for z in(-1,1):a=.72;w=r(s);q.append(leaf((s*L+.2,w[0]*cos(a)*.95,w[2]*sin(a)*.95*z),(s*L-.02,w[0]*cos(a)+l*.38,(w[2]*sin(a)+l*.34)*z),(s*L-.45,w[0]*cos(a)+l*.58,(w[2]*sin(a)+l*.72)*z),.18,(.2,.6,-.8*z),lambda u,t,j=j:mix('2f8fc4',PALE,t**1.4),tag(ICE,2),3,.5,.4,.8))
    # Side fins like oars of ice, and two clawed arms under the neck
    for s,l in((.27,.9),(.70,1.0)):
        for z in(-1,1):
            for k in range(3):x=s*L-.22*k;w=r(s)[2];q.append(leaf((x,-.05,w*.85*z),(x-.15,.05,(w+l*.6)*z),(x-.75-.15*k,-.05,(w+l*(1.1-.2*k))*z),.17,(0,1,0),['46b3cf',ICE_,PALE][k],tag(FIN),3,.3,.4,.7))
    for z in(-1,1):
        x=.80*L;f=Field();f.ball((x,-.12,.45*z),(.30,.32,.26),MID,tag(HIDE),.12).limb((x,-.18,.52*z),(x-.42,-.72,1.02*z),.20,.15,MID,tag(HIDE),.10).limb((x-.42,-.72,1.02*z),(x+.18,-1.15,1.22*z),.15,.11,MID,tag(HIDE),.08).ball((x+.24,-1.20,1.24*z),(.17,.13,.17),MID,tag(HIDE),.06)
        q.append(f.mesh(230,.05))
        for k in range(4):b=A(x+.26,-1.20,1.24*z);d=A(.30*cos((k-1.5)*.7),-.06,.30*sin((k-1.5)*.7));q.append(horn(b+d*.4,b+d*1.0+A(0,.06,0),b+d*1.5+A(0,-.22,0),.065,'fff2cf',tag(HORN),5,3))
    # Mane: three rings of frost blades behind the skull
    for ring,(s,n,l) in enumerate(((.985,13,1.05),(.955,12,.95),(.92,10,.75))):
        for j in range(n):
            a=(j-(n-1)/2)*(2*2.2/(n-1));w=r(s);b=A(s*L,w[0]*cos(a)*.9,w[2]*sin(a)*.9);d=A(-.55,cos(a),sin(a));q.append(leaf(b,b+d*l*.42+A(.1,0,0),b+d*l*.75+A(-.75*l,.0,.10*sin(j*3.1)),.20,(0,-sin(a),cos(a)),lambda u,t,j=j:mix(['2a86bd','49b4dd'][j%2],PALE,t**1.3),tag(FIN),4,.25,.4,.6))
    f=Field();f.ball((.22,.22,0),(.66,.50,.56),MID,tag(HIDE),.2).limb((.55,.12,0),(1.72,.02,0),.40,.28,MID,tag(HIDE),.2).ball((1.88,.08,0),(.27,.22,.33),'46b3cf',tag(HIDE),.12)
    for s in(-1,1):f.ball((2.0,.14,.19*s),(.14,.13,.13),'46b3cf',tag(HIDE),.05).limb((.40,.56,.36*s),(1.02,.46,.30*s),.16,.10,BACK,tag(HIDE),.06).ball((.12,-.02,.46*s),(.36,.30,.20),MID,tag(HIDE),.10)
    head=dye(f.mesh(1500,.045,carve=[((1.15,-.44,0),(1.05,.34,.34))]),lambda p,n,c:'a83347' if (abs(p[2])<.30 and p[1]<-.06 and n[1]<.1 and p[0]>.3) else (BACK if n[1]>.72 and p[0]<1.5 else ('7fd0e2' if n[1]<-.35 else c)))
    h=[head]
    for s in(-1,1):
        h.append(eye((.74,.35,.375),.19,'ffd23e',s,0,(.62,.30,1.)));h.append(leaf((.30,.62,.42*s),(.80,.76,.52*s),(1.26,.40,.36*s),.16,(0,1,.35*s),PALE,tag(ICE),4,.5,.35,.6))
        # Antlers of ice with four points, the third station
        a,b,c=A(.10,.56,.28*s),A(-.45,1.45,.55*s),A(-1.55,2.05,1.10*s);main=arc(a,b,c);h.append(tube(main,lambda t:.025+.165*(1-t)**.75,lambda u,t:mix('e8a93c','fff2c0',t),tag(HORN,3),6,7))
        for t,d in((.24,(.35,.62,.10)),(.46,(-.05,.78,-.12)),(.66,(-.62,.30,.42)),(.82,(-.15,.60,.10))):p=main(t);d=A(*d)*A(1,1,s);h.append(horn(p,p+d*.6,p+d*1.15+A(-.15,.08,0),.095,'ffd98a',tag(HORN,3),5,3))
        # Ears, whiskers, jaw frills
        for k in range(3):h.append(leaf((.02,.20-.16*k,.46*s),(-.25,.42-.22*k,.85*s),(-.85,.62-.42*k,1.10*s),.17,(1,.3,0),[ICE_,PALE,'7fd6f2'][k],tag(FIN),4,.2,.35,.5))
        h.append(tube(lambda t,s=s:A(1.90-1.5*t*t+.25*t,.10+.75*sin(t*pi*.9)-.75*t*t,(.30+1.45*t)*s),lambda t:.05*(1-t)+.012,'fff0b8',tag(FIN),5,9))
        h.append(horn((1.35,.32,.22*s),(1.5,.52,.26*s),(1.3,.70,.34*s),.07,PALE,tag(ICE),5,3))
        for j in range(8):x=.72+.155*j;l=.34 if j==6 else (.15+.05*(j%2));h.append(leaf((x,-.10,.285*s-.006*j*s),(x+.03,-.10-l*.6,.31*s),(x-.03,-.12-l,.28*s),.055,(0,0,1),'fffaf0',tag(HORN),2,.7,.25,.95))
    f=Field()
    for s in(-1,1):f.limb((-.10,.02,.34*s),(.85,-.05,.24*s),.17,.12,MID,tag(HIDE),.10)
    f.limb((.2,-.08,0),(1.38,-.03,0),.17,.15,MID,tag(HIDE),.12)
    j_=[dye(f.mesh(420,.045),lambda p,n,c:'b83f50' if n[1]>.5 and abs(p[2])<.24 else (BELLY if n[1]<-.2 else c)),leaf((.35,.10,0),(.95,.26,0),(1.42,.22,0),.15,(0,1,0),'e2606b',tag(MOUTH),4,.35,.4,.6)]
    for s in(-1,1):
        for j in range(7):x=.40+.155*j;l=.30 if j==6 else .15;j_.append(leaf((x,.02,.235*s),(x+.03,.02+l*.6,.25*s),(x-.02,.04+l,.22*s),.05,(0,0,1),'fffaf0',tag(HORN),2,.7,.25,.95))
        for k in range(3):j_.append(leaf((.95-.38*k,-.14,.15*s),(.95-.42*k,-.50,.26*s),(.55-.42*k,-.95+.12*k,.22*s),.12,(1,0,0),[PALE,ICE_][k%2],tag(FIN),4,.3,.35,.5))
    finish('dragon',2,(join(q),join(h),join(j_),(.30,-.28,0)),L,1.42)
# ------------------------------------------------------------------ Leviathan: a drowned fortress with a furnace in its chest
def leviathan():
    L=11.6;DARK,MID,PLATE,EDGE,HOT='1d1236','3a2466','53358c','e0a03c','ff4fb0'
    r_=[(0,.14,.14,.12),(.05,.30,.28,.26),(.18,.52,.46,.52),(.36,.86,.74,.90),(.52,1.06,.90,1.12),(.70,.92,.82,.98),(.86,.80,.72,.86),(1.,.82,.74,.90)]
    def col(s,c,q):
        if c<-.35:return '8a5b9e' if int(s*64)%2 else '6c4486'
        return mix(DARK,MID,.5+.5*sin(s*70+q*5))
    body,r=sweep(L,r_,col,lambda u,s:tag(HIDE,1 if s<.16 else (2 if .40<s<.64 else 0)),14,44);q=[body]
    # Overlapping back plates with gold rims. Over the core they stand open like a grate.
    for j in range(15):
        s=.13+.84*(j+.5)/15;w=r(s);core=.40<s<.64
        for z in(-1,1):
            for k,a in enumerate((.42,1.12)):
                b=A(s*L+.28,w[0]*cos(a)*.98,w[2]*sin(a)*.98*z);d=A(-.95,.0,0);n=unit(A(-.0,cos(a),sin(a)*z));up=.30 if core else .13;W=.44*w[2]+.06
                e=b+d*(1.05 if not core else .72)+n*up
                q.append(leaf(b,b+d*.5+n*.16,e,W,n,PLATE if (j+k)%2 else '45297a',tag(HORN,2 if core else 0),3,.16,.35,.9));q.append(leaf(b+d*.74+n*(.10+up*.6),b+d*.86+n*(.08+up*.8),e+d*.09+n*.03,W*.62,n,EDGE,tag(METAL,2 if core else 0),2,.14,.2,.85))
        l=(.62+.55*sin(pi*min(1,s*1.1))) ;q.append(horn((s*L+.15,w[0]*.9,0),(s*L+.05,w[0]+l*.7,0),(s*L-.75*l,w[0]+l*1.05,0),.17+.05*core,'e9d7b2',tag(HORN,2 if core else 0),5,4))
    # The core: a molten ball seen between the ribs
    x=.52*L;q.append(blob((x,.30,0),(1.02,1.02,1.16),HOT,tag(GLOW,2),14,9))
    for j in range(5):
        for z in(-1,1):s=(x-.95+.47*j)/L;w=r(s);q.append(tube(arc((x-.95+.47*j,w[0]*1.02,.16*z),(x-1.02+.47*j,w[0]*1.10,w[2]*1.02*z),(x-.98+.47*j,-.10,w[2]*1.12*z)),lambda t:.075,'e9d7b2',tag(HORN,2),5,6))
    for j in range(16):
        s=.18+.78*j/16;w=r(s)
        for z in(-1,1):q.append(blob((s*L,.02,w[2]*1.0*z),(.10,.075,.05),'ff7fd0',tag(GLOW),6,4))
    # Three-bladed tail
    for a,l,wd in((0.,2.0,.46),(.85,1.75,.36),(-.85,1.75,.36)):
        q.append(leaf((.55,0,0),(-.35,.50*sin(a)*l,.05),(.35-l*cos(a)*1.15,l*sin(a)*1.05,0),wd,(0,0,1),PLATE,tag(HORN,1),5,.22,.4,.5));q.append(leaf((.0-.45*cos(a),.45*sin(a),.0),(-.45,.55*sin(a)*l,.05),(.25-l*cos(a)*1.22,l*sin(a)*1.12,0),wd*.45,(0,0,1),EDGE,tag(METAL,1),4,.75,.4,.5))
    for z in(-1,1):
        # Paddles
        for s0,l in((.76,2.0),(.33,1.35)):
            x=s0*L;w=r(s0)[2];q.append(leaf((x,-.25,w*.8*z),(x-.15,-.20,(w+l*.6)*z),(x-1.25,-.30,(w+l)*z),.52*l/2+.12,(0,1,0),'45297a',tag(FIN),5,.16,.3,.7));q.append(leaf((x+.22,-.18,w*.9*z),(x+.10,-.10,(w+l*.65)*z),(x-1.25,-.22,(w+l*1.04)*z),.11,(0,1,0),EDGE,tag(METAL),4,.6,.3,.6))
    # Skull: broad, armoured, three eyes a side, a crown of horns and a lure
    f=Field();f.ball((.30,.30,0),(.98,.66,1.02),MID,tag(HIDE),.25).limb((.8,.22,0),(1.95,.10,0),.60,.40,MID,tag(HIDE),.25)
    for s in(-1,1):f.limb((1.0,.10,.50*s),(2.05,.02,.28*s),.34,.24,MID,tag(HIDE),.18).limb((.45,.72,.55*s),(1.55,.50,.40*s),.19,.13,DARK,tag(HIDE),.08).ball((.05,-.05,.82*s),(.50,.42,.28),DARK,tag(HIDE),.12)
    head=dye(f.mesh(1500,.055,carve=[((1.30,-.50,0),(1.30,.46,.56))]),lambda p,n,c:'c22c6d' if (abs(p[2])<.50 and p[1]<-.02 and n[1]<.1 and p[0]>.4) else ('6c4486' if n[1]<-.3 else c));h=[head]
    h.append(leaf((-.35,.90,0),(.75,1.14,0),(2.12,.50,0),.42,(0,1,0),PLATE,tag(HORN),5,.22,.35,.6));h.append(leaf((-.2,1.02,0),(.75,1.24,0),(2.22,.56,0),.13,(0,1,0),EDGE,tag(METAL),5,.5,.35,.6))
    for s in(-1,1):
        for j,(p,rr) in enumerate((((1.22,.34,.60),.17),((.80,.42,.80),.14),((.42,.40,.96),.11))):h.append(eye(p,rr,'ff5bb8' if j else 'ffd040',s,0,(.55,.35,1.)))
        h.append(leaf((.10,.60,.95*s),(.9,.92,.86*s),(1.62,.46,.56*s),.20,(0,1,.5*s),PLATE,tag(HORN),4,.4,.35,.6))
        for j,(a,b,c,w) in enumerate((((-.05,.72,.45),(-.5,1.75,.85),(-1.75,2.35,1.05),.26),((-.15,.50,.80),(-.65,1.15,1.65),(-1.75,1.35,2.15),.23),((-.15,.10,.98),(-.75,.25,1.85),(-1.55,.05,2.35),.19),((.45,.86,.25),(.35,1.35,.38),(-.15,1.75,.48),.13))):
            z=A(1,1,s);p=arc(A(*a)*z,A(*b)*z,A(*c)*z);h.append(tube(p,lambda t,w=w:.02+w*(1-t)**.85,lambda u,t:mix('6b4a86','ffe2a0',min(1,max(0,t*1.6-.25))),tag(HORN),7,7))
        for j in range(7):x=.78+.20*j;l=.55 if j==5 else (.22+.10*(j%2));h.append(leaf((x,-.08,(.56-.045*j)*s),(x+.05,-.08-l*.6,(.62-.045*j)*s),(x-.05,-.10-l,(.54-.045*j)*s),.085,(0,0,1),'fff0d0',tag(HORN,3),2,.7,.25,.95))
    h.append(tube(arc((.75,1.10,0),(1.55,2.55,0),(2.75,1.75,.0)),lambda t:.075*(1-t)+.03,MID,tag(FIN),6,9));h.append(blob((2.80,1.60,0),(.19,.22,.19),'ffd76a',tag(GLOW),9,6))
    # Lower jaw with tusks that close over the snout: the third station
    f=Field()
    for s in(-1,1):f.limb((-.15,.0,.80*s),(1.25,-.18,.62*s),.27,.24,MID,tag(HIDE,3),.14).limb((1.25,-.18,.62*s),(2.0,-.10,.18*s),.24,.20,MID,tag(HIDE,3),.14)
    f.ball((.95,-.26,0),(1.15,.17,.62),'8d2a5f',tag(MOUTH),.12)
    j_=[dye(f.mesh(620,.055),lambda p,n,c:'b03672' if n[1]>.5 and abs(p[2])<.55 and p[0]<1.8 else ('6c4486' if n[1]<-.2 else c)),blob((.85,-.04,0),(.80,.10,.26),'ff6aa8',tag(MOUTH),9,5)]
    for s in(-1,1):
        j_.append(horn((1.42,-.10,.62*s),(1.95,.35,.98*s),(1.80,1.18,.74*s),.19,'ffe9bd',tag(HORN,3),7,6));j_.append(horn((.75,-.12,.82*s),(1.10,.10,1.25*s),(1.30,.62,1.12*s),.14,'ffe9bd',tag(HORN,3),6,5))
        for j in range(7):x=.35+.24*j;j_.append(leaf((x,.02,(.62-.05*max(0,j-3)*2)*s),(x+.05,.18,(.66-.05*max(0,j-3)*2)*s),(x-.03,.34+.08*(j%2),(.58-.05*max(0,j-3)*2)*s),.08,(0,0,1),'fff0d0',tag(HORN,3),2,.7,.25,.95))
        for k in range(3):j_.append(leaf((1.35-.5*k,-.36,.30*s),(1.30-.5*k,-.70,.42*s),(.85-.5*k,-1.0+.1*k,.40*s),.16,(1,0,0),PLATE,tag(HORN),3,.3,.35,.6))
    finish('leviathan',5,(join(q),join(h),join(j_),(.10,-.34,0)),L,1.)
# ------------------------------------------------------------------ Phoenix: one mesh. Fire feathers in four tiers, a furnace heart, five plumes behind
def phoenix():
    RED,ORANGE,GOLD,WHITE,DEEP='b3200f','f4581a','ffb32c','fff0a8','5e0f12'
    f=Field();f.ball((-.10,1.62,0),(1.15,.62,.62),RED,tag(HIDE),.3).ball((.62,1.82,0),(.70,.66,.66),ORANGE,tag(HIDE),.3).limb((.85,2.1,0),(1.42,3.05,0),.42,.27,ORANGE,tag(HIDE),.2).ball((1.58,3.22,0),(.46,.38,.36),ORANGE,tag(HIDE),.14).limb((-.9,1.55,0),(-1.7,1.42,0),.42,.22,RED,tag(HIDE),.2)
    body=dye(f.mesh(1150,.05),lambda p,n,c:mix(ORANGE,GOLD,.8) if (n[0]>.55 and p[1]<2.6) else (DEEP if n[1]<-.55 else None));q=[body]
    # Heart: a blazing gem in a gold collar, the second station
    q.append(blob((1.18,1.78,0),(.27,.36,.33),WHITE,tag(GLOW,2),10,7))
    for j in range(12):
        a=j*tau/12;q.append(leaf((1.10,1.78+.34*sin(a),.34*cos(a)),(1.22,1.78+.52*sin(a),.52*cos(a)),(1.02,1.78+.78*sin(a),.78*cos(a)),.13,(1,0,0),GOLD if j%2 else 'e8871c',tag(METAL,2),3,.3,.4,.6))
    # Breast and neck feathers in rows
    for k in range(6):
        for j in range(7):
            a=(j-3)*.40+(.2 if k%2 else 0);x,y,w=.92+.10*k,1.98+.20*k,.54-.045*k;b=A(x-.10+w*.35*cos(a),y+.05,w*sin(a));q.append(leaf(b+A(.10,.05,0),b+A(.22*cos(a)+.06,-.10,.16*sin(a)),b+A(.02,-.36,.12*sin(a)),.11,(cos(a),.4,sin(a)),mix(ORANGE,GOLD,(k%2)*.7+.1*j%.3),tag(FIRE),2,.3,.4,.6))
    # Head: gold beak (third station), burning eyes, seven crest flames
    q.append(tube(arc((1.86,3.24,0),(2.36,3.34,0),(2.52,2.82,0)),lambda t:.02+.21*(1-t)**.8,lambda u,t:mix(GOLD,'fff3c0',t),tag(METAL,3),7,6));q.append(horn((1.84,3.08,0),(2.12,3.02,0),(2.22,2.86,0),.12,'d98516',tag(METAL,3),6,3))
    for s in(-1,1):
        q.append(eye((1.74,3.34,.285),.125,'fff27a',s,0,(.6,.2,1.)));q.append(leaf((1.46,3.52,.26*s),(1.78,3.58,.36*s),(2.06,3.32,.22*s),.095,(0,1,.4*s),GOLD,tag(METAL),3,.5,.35,.6))
        for k in range(3):q.append(leaf((1.42,3.15-.12*k,.30*s),(1.05,3.18-.16*k,.62*s),(.55,3.35-.40*k,.78*s),.12,(0,.6,s),[GOLD,ORANGE,RED][k],tag(FIRE),4,.2,.4,.5))
    for j in range(7):
        a=(j-3);q.append(leaf((1.55-.06*abs(a),3.48-.03*abs(a),.07*a),(1.15,4.25-.10*abs(a),.20*a),(.10-.06*abs(a),4.62-.26*abs(a),.40*a),.15,(0,-.2*a,1),[GOLD,WHITE,ORANGE][j%3],tag(FIRE,0),5,.2,.45,.4))
    # Wings. Bone runs shoulder, wrist, tip; feathers fan backward from it.
    bone=spline([(.55,2.02,.42),(1.05,2.50,1.35),(1.12,2.66,2.25),(.65,2.58,3.10),(.05,2.40,3.70)],60)
    at_=lambda t:A(*[np.interp(t,np.linspace(0,1,25),bone[:,k]) for k in range(3)])
    w=[tube(at_,lambda t:.20*(1-t)+.06,ORANGE,tag(HIDE),7,10)]
    for j in range(23):
        t=(j+.5)/23;b=at_(t);out_=max(0,(t-.45)/.55);d=unit(A(-1.15+.40*out_,-.05,.14+.95*out_));l=1.75+.55*sin(t*2.2)+1.15*out_**.8-(.55*out_**4)
        st=1 if t>.40 else 0
        w.append(leaf(b+A(0,-.06,0),b+d*l*.5+A(0,.14,0),b+d*l+A(-.12,-.02+.10*out_,.05),.205,(0,1,0),(lambda u,s,j=j:mix(RED,DEEP,s*.9) if s<.72 else (ORANGE if j%2 else GOLD)),tag(FIRE,st),5,.12,.30,.62))
        if j%1==0 and t<.93:
            w.append(leaf(b+A(.04,.03,0),b+d*l*.30+A(0,.16,0),b+d*l*.60+A(-.05,.08,0),.18,(0,1,0),(lambda u,s,j=j:ORANGE if s<.6 else GOLD),tag(FIRE,st),4,.14,.30,.62))
        if j%2==0:w.append(leaf(b+A(.10,.08,0),b+d*l*.14+A(.02,.17,0),b+d*l*.32+A(0,.12,0),.19,(0,1,0),GOLD if j%4 else WHITE,tag(FIRE),3,.16,.30,.62))
    for j in range(4):b=at_(.60+.03*j);w.append(leaf(b,b+A(.42,.12,.10+.06*j),b+A(.72-.10*j,.10,.45+.12*j),.09,(0,1,0),WHITE,tag(FIRE),3,.2,.4,.5))
    q.append(both(join(w)))
    # Tail: five long plumes with an eye of fire on each
    for j in range(5):
        a=(j-2);l=4.5-.50*abs(a);p0,p1,p2=A(-1.45,1.45,.12*a),A(-2.4,1.75-.06*abs(a),.95*a),A(-1.45-l,1.35+.30*sin(j*2.),1.22*a);p=arc(p0,p1,p2)
        q.append(leaf(p0,p1,p2,.24,(0,1,0),lambda u,s:mix(RED,ORANGE,s*1.1) if s<.8 else GOLD,tag(FIRE),8,.14,.7,.35))
        for s in(-1,1):
            for k in range(5):t=.30+.14*k;b=p(t);q.append(leaf(b,b+A(-.25,.08,.22*s),b+A(-.75,.02,.36*s),.085,(0,1,0),[ORANGE,GOLD][k%2],tag(FIRE),3,.2,.4,.5))
        b=p(.93);q.append(blob(b+A(.05,.05,0),(.24,.08,.19),WHITE,tag(GLOW),9,5));q.append(blob(b+A(.05,.09,0),(.13,.075,.10),'d43612',tag(METAL),8,5))
    for s in(-1,1):
        q.append(rod((-.05,1.15,.28*s),(-.45,.72,.34*s),.10,.07,'e8871c',tag(METAL),6))
        for k in range(3):q.append(horn((-.45,.72,.34*s),(-.30+.05*k,.55,(.34+.16*(k-1))*s),(-.62+.10*k,.36,(.34+.24*(k-1))*s),.055,'fff0c8',tag(HORN),5,3))
    m=shade(join(q),.6,.45);save('titan_phoenix',m);save('titan3',m,plain=True,tris=3400)
# ------------------------------------------------------------------ Kraken's head. Tags follow abyss47.gdshader: 50 beard, 100/110 eyes, 160 phosphor, 200 pale, 210 beak, 220 wreckage
def kraken():
    SKIN,DARK,LIGHT,GLOWC='7a2f86','3b1b52','c0508c','49ffe4'
    f=Field();f.ball((-.10,1.10,0),(1.55,1.05,1.50),SKIN,0,.35).ball((-.75,2.75,0),(1.50,1.75,1.45),SKIN,0,.55).ball((-1.55,4.05,0),(.95,1.15,.95),SKIN,0,.6).limb((-1.7,4.4,0),(-2.35,5.35,0),.55,.16,SKIN,0,.4)
    for s in(-1,1):f.limb((1.05,2.45,.22*s),(.72,2.62,1.32*s),.26,.30,DARK,0,.10).ball((.85,1.75,.95*s),(.48,.44,.48),DARK,0,.16).ball((.55,.75,1.05*s),(.62,.45,.50),SKIN,0,.2)
    def paint(p,n,c):
        k=sin(p[1]*4.2+1.6*sin(p[2]*2.3))*cos(p[2]*3.1+p[0]*2.);return DARK if n[0]<-.35 and k>-.1 else (LIGHT if n[1]<-.25 else (mix(SKIN,DARK,.55) if k>.45 else (mix(SKIN,LIGHT,.45) if k<-.55 else c)))
    q=[dye(f.mesh(3000,.07),paint)]
    for s in(-1,1):
        # Mantle fins like a torn cape, brow horns
        q.append(sheet(lambda u,s=s:A(-.55-1.45*u,2.2+2.7*u,(1.30-.45*u)*s),lambda u,s=s:A(-1.15-1.55*u-.25*sin(u*19),2.35+2.75*u+.22*cos(u*19),(2.15+.75*sin(pi*u)+.24*cos(u*19))*s),12,3,lambda u,v:[SKIN,'9a3f8e',LIGHT][min(2,int(v*3))],0))
        for k in range(4):q.append(horn((.45-.42*k,2.72+.28*k,.95*s-.05*k*s),(.35-.5*k,3.35+.25*k,1.55*s),(-.25-.55*k,3.75+.30*k,1.62*s),.22-.02*k,'e8a679',200,6,5))
        # Eyes: heavy lids, amber iris, a flat pupil
        for c,rr,col,t in(((1.12,1.92,.90),(.40,.42,.50),'140a22',0),((1.24,1.93,.92),(.36,.36,.45),'ff6a1c',100),((1.31,1.94,.93),(.33,.27,.36),'ffc53a',100),((1.42,1.95,.93),(.24,.095,.27),'12081c',110),((1.58,2.08,.82),(.06,.07,.08),'fffde0',100)):q.append(blob((c[0],c[1],c[2]*s),rr,col,t,14,9))
        q.append(leaf((1.42,2.18,.30*s),(1.62,2.42,.95*s),(.92,2.62,1.62*s),.30,(.5,1,0),DARK,0,5,.55,.4,.6))
        for k in range(7):x=.95-.36*k;q.append(blob((x,1.42+.40*k,(1.50+.04*k-.035*k*k)*s),(.10,.10,.06),GLOWC,160,7,5))
        for k in range(6):
            z=s*(.52+.17*k);x=1.36-.055*k*k;q.append(tube(arc((x,.95,z),(x+.75,.45,z*1.25),(x+.35+.1*(k%2),-.25,z*1.5)),lambda t:.16*(1-t)+.03,LIGHT if k%2 else 'a9437f',50,6,7))
    # Beak: a great black-gold hook, the third station, with a ring of gums
    q.append(blob((1.28,.85,0),(.42,.46,.55),'b8406a',0,12,7));q.append(tube(arc((1.20,1.12,0),(2.05,1.22,0),(2.12,.42,0)),lambda t:.03+.30*(1-t)**.75,lambda u,t:mix('1f1a28','a87f45',min(1,t*t*1.2)),210,8,7));q.append(tube(arc((1.25,.42,0),(1.80,.25,0),(1.92,.62,0)),lambda t:.03+.26*(1-t)**.8,lambda u,t:mix('2c2432','c98a3c',t),210,7,5))
    # A ship it has already eaten: broken mast through the mantle, torn sail, an anchor on its chain
    q.append(rod((-1.65,2.6,-.9),(-.35,5.35,-1.75),.12,.08,'8a5a32',220,7));q.append(rod((-.72,4.35,-2.35),(-.62,4.75,-.55),.06,.05,'8a5a32',220,5))
    q.append(sheet(lambda u:A(-.74+.08*u,4.33+.40*u,-2.25+1.6*u),lambda u:A(-1.25+.15*u,3.10+.55*sin(u*9)*.5+.3*u,-2.35+1.45*u),6,4,lambda u,v:'efe2c4' if int(u*6)%2 else 'b8352c',50))
    q.append(tube(lambda t:A(.85*cos(t*5.2)-.75,2.95+.30*sin(t*5.2),1.42*sin(t*5.2)*1.02),lambda t:.055,'6d7a86',220,5,26));q.append(rod((.42,2.98,-.55),(.62,2.05,-.42),.055,.055,'8b98a3',220,6));q.append(tube(arc((.42,2.25,-.88),(.75,1.78,-.42),(.62,2.25,.02)),lambda t:.07,'8b98a3',220,6,7))
    from sculpt import shade as sh
    t,c=join(q);n=len(c);keep=c[:,3].copy();c[:,3]=[tag(GLOW) if k in(100,110,160) else 0 for k in keep];t,c=sh((t,c),.9,.55);c[:,3]=keep;save('deep47_mantle',(t,c),floor=-.6)
    # Whole beast at rest with eight arms, for the chart and the statue
    a=[(t,c)]
    for i in range(8):
        b=(i+.5)*tau/8;lift=[.35,1.5,2.0,.7,1.0,1.9,1.6,.3][i];d=A(cos(b),0,sin(b));e=A(-sin(b),0,cos(b));p=spline([d*.6+A(0,.9,0),d*1.9+A(0,.45,0),d*3.1+A(0,.2+lift*.5,0)+e*.4,d*3.9+A(0,.4+lift,0)-e*.1,d*3.5+A(0,1.0+lift*1.3,0)-e*.5],60)
        g=lambda s,p=p:A(*[np.interp(s,np.linspace(0,1,25),p[:,k]) for k in range(3)]);a.append(tube(g,lambda s:.50*(1-s)**.8+.05,lambda u,s:LIGHT if u>.72 or u<.05 else SKIN,0,8,16))
        for k in range(8):s=.12+.1*k;a.append(blob(g(s)-A(0,.35*(1-s)+.03,0),(.17*(1-s)+.03,.09,.17*(1-s)+.03),'ffc08a',0,6,3))
    m=join(a);save('titan1',m,floor=-.35,plain=True,tris=4200)
for name in PICK:globals()[name]()
# The title card used to add horns of its own to these two. They now grow on the skull.
for i in(2,7):
    if PICK!=['x']:save('crown%d'%i,(np.array([[[0,.5,0],[.01,.5,0],[0,.51,0]]]),np.array([[20.,20,20,0]])))
