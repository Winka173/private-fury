"""The Chartmaker. blender -b --factory-startup --python tools/beast_drafter.py -- [look|top|clips|export|props]
Nobody has ever seen who draws the charts. It is the tools themselves: a pair of dividers for legs, an inkwell for a belly, a
ship's compass for a face, a hat folded out of a spoiled sheet. Right a quill, left a ruler. props: the same tools at the
size of the whole sea, for fury/chart.gd: quill, ruler, dividers, rubber, seal, and the gilt bust of the home port."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from wyrm import *
DO=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['look']
BRL,BRS,BRD,BRK='ecc476','c48f38','8f6022','5c3b14';INK,NAVY,GLASS,SHINE='141b3c','22306a','3558a8','8fb8ee'
PAPER,CREAM,SHADE,LINE='f8e9c4','ead3a0','c8a468','5a6ea8';RED,WAX,ROSE='8e1f1c','cf3a2c','f27a5c';WOOD,OAK,BARK='d09a52','a87036','6e431c';WHITE,PALE,DOVE='fff8ea','dfe3ee','aab4cc';STEEL,IRON='c9d3e2','76829c'
hide,horn_,metal,glow,cloth=tag(HIDE),tag(HORN),tag(METAL),tag(GLOW),tag(FIN)
R_=lambda yaw=0,pitch=0,roll=0:np.array(turn(yaw,pitch,roll).to_matrix())
def limb(a,b,rs,cols,t,n=8,up=(0,1,0),flat=1.,cap=True):
    a,b=A(*a),A(*b);d=unit(b-a);side=unit(np.cross(d,A(*up)));u=np.cross(side,d);o=[(rs[0][0],.001)]+list(rs)+[(rs[-1][0],.001)] if cap else rs
    return loft([[a+(b-a)*s+u*r*flat*cos((k+.5)/n*tau)+side*r*sin((k+.5)/n*tau) for k in range(n+1)] for s,r in o],lambda i,j:(cols[i%len(cols)] if isinstance(cols[0],(list,tuple)) else cols)[min(len(cols[0]) if isinstance(cols[0],(list,tuple)) else len(cols),99)*0+min((len(cols[i%len(cols)]) if isinstance(cols[0],(list,tuple)) else len(cols))-1,min(j,n-1-j))],t)
BR=[BRL,BRS,BRD,BRK]
def lathe(H,cols,t,n=10,o=(0,0,0),turned=0.):
    o=A(*o);return loft([[o+A(r*cos((k+turned)/n*tau),y,r*sin((k+turned)/n*tau)) for k in range(n+1)] for y,r in H],lambda i,j:cols[i][j%len(cols[i])] if isinstance(cols[i],(list,tuple)) else cols[i],t)
def poly(pts,col,t):
    """A flat face seen from both sides."""
    T=[];P=[A(*p) for p in pts]
    for i in range(2,len(P)):T+=[(P[0],P[i-1],P[i]),(P[0],P[i],P[i-1])]
    return np.array(T),np.array([(*hexa(col),t)]*len(T))
# ---- the tools, each in a frame of its own: the working point at the origin, the rest above it along y
def quill(L=8.,lean=0.):
    """White goose feather, golden nib."""
    P=[];nib=1.0
    for s in(-1,1):P.append(poly([(0,0,0),(.02,nib,.17*s),(.16,nib*1.02,.02*s),(.10,nib*.35,.0)],BRL if s>0 else BRS,metal));P.append(poly([(0,0,0),(.02,nib,.17*s),(-.14,nib*1.02,.04*s),(-.08,nib*.35,.0)],BRS if s>0 else BRD,metal))
    P.append(poly([(.125,.30,-.05),(.155,.62,-.06),(.155,.62,.06),(.125,.30,.05)],INK,metal))
    cv=spline([A(0,.9,0),A(-.03*L,.30*L,.02*L),A(-.02*L,.62*L,.05*L),A(.07*L,L,.03*L)],50);at=lambda t:A(*[np.interp(t,np.linspace(0,1,len(cv)),cv[:,k]) for k in range(3)])
    P.append(tube(at,lambda t:.13*(1-t)+.03,lambda u,t:CREAM if t<.3 else PALE,horn_,6,14))
    # Vanes: blades off the shaft, longer in the middle, split here and there
    n=15
    for s in(-1,1):
        for k in range(n):
            u=.26+.72*k/n;v_=.26+.72*(k+1.04)/n;a,b=at(u),at(min(1,v_));w=L*(.155 if s>0 else .115)*sin(min(1,(k+1.6)/(n*.55))*pi/2)*(1-max(0,(k-n*.62)/(n*.40))**2*.8);tip=b+A(-.04*L*.6,L*.075,s*w);m=a+A(-.02*L,L*.035,s*w*.86)
            P.append(poly([a,b,tip,m],('fffaf0','eef0f4')[k%2] if s>0 else ('e2e6ef','d0d7e6')[k%2],glow))
            if k in(5,10):P.append(poly([a+A(.01,0,0),m+A(.01,0,0),m+(a-m)*.2+A(.01,-.05*L*.3,0)],DOVE,glow))
    return P
def ruler(L=8.,w=.52):
    P=[];h=.10
    P.append(move(box_(w*2,L,h*2,WOOD,OAK,BARK,hide),(0,L*.5,0)))
    for k in range(int(L/.5)):
        y=.25+k*.5;l=.52 if k%2==0 else .30
        for s in(-1,1):P.append(poly([(s*(h+.005),y,-w),(s*(h+.005),y+.09,-w),(s*(h+.005),y+.09,-w+l),(s*(h+.005),y,-w+l)],INK,hide))
    for y in(.12,L-.12):P.append(move(box_(w*2.12,.28,h*2.5,BRL,BRS,BRD,metal),(0,y,0)))
    return P
def box_(z,y,x,a,b,c,t):
    """a top and front, b sides, c below"""
    X_,Y_,Z_=x/2,y/2,z/2;q=[(A(1,0,0)*X_,A(0,Y_,0),A(0,0,Z_),a),(A(-1,0,0)*X_,A(0,Y_,0),A(0,0,-Z_),a),(A(0,0,1)*Z_,A(0,Y_,0),A(-X_,0,0),b),(A(0,0,-1)*Z_,A(0,Y_,0),A(X_,0,0),b),(A(0,1,0)*Y_,A(X_,0,0),A(0,0,-Z_),a),(A(0,-1,0)*Y_,A(X_,0,0),A(0,0,Z_),c)];T=[];C=[]
    for o,u,v,k in q:T+=[(o-u-v,o+u-v,o+u+v),(o-u-v,o+u+v,o-u+v)];C+=[(*hexa(k),t)]*2
    return np.array(T),np.array(C)
def leg(top,tip,knee=.52):
    """One leg of the dividers: brass down to the clamp, then steel to a point."""
    a,b=A(*top),A(*tip);m=a+(b-a)*knee;P=[(limb(a,m,[(0,.30),(.12,.36),(.5,.26),(.92,.22),(1,.30)],BR,metal,6,(0,0,1),1.25),0),(limb(m,m+(b-a)*.07,[(0,.36),(.5,.40),(1,.34)],[BRL,BRL,BRS,BRD],metal,8,(0,0,1)),0),(limb(m+(b-a)*.06,b,[(0,.20),(.6,.14),(1,.015)],[STEEL,STEEL,IRON,IRON],metal,6,(0,0,1)),0)]
    s=unit(b-a);P.append((limb(m+(b-a)*.035-A(.45,0,0),m+(b-a)*.035+A(.45,0,0),[(0,.14),(.2,.10),(.8,.10),(1,.14)],BR,metal,6),0));return [p for p,_ in P]
# ---- how it stands
HIP=(0,3.0,0);TIP=(.1,-.9,2.0);SHO=(.05,4.15,1.18);ELB=(.35,3.55,2.25);HND=(1.35,3.35,2.55)
m_=lambda p:(p[0],p[1],-p[2])
RIG={'Root':(None,(0,.2,0),(0,1.2,0)),'LegR':('Root',HIP,TIP),'LegL':('Root',HIP,m_(TIP)),'Body':('Root',(0,2.7,0),(0,4.4,0)),'Head':('Body',(0,4.75,0),(.2,5.9,0)),'Needle':('Head',(.62,5.88,0),(1.1,6.3,0)),'Hat':('Head',(-.05,6.55,0),(-.2,7.6,0)),
     'UpR':('Body',SHO,ELB),'LowR':('UpR',ELB,HND),'HandR':('LowR',HND,(1.9,3.2,2.6)),'UpL':('Body',m_(SHO),m_(ELB)),'LowL':('UpL',m_(ELB),m_(HND)),'HandL':('LowL',m_(HND),(1.9,3.2,-2.6)),
     'CapeU':('Body',(-.95,4.3,0),(-1.35,3.0,0)),'CapeD':('CapeU',(-1.35,3.0,0),(-1.7,1.3,0)),'Seal':('Body',(1.12,4.05,0),(1.3,3.3,0))}
# It stands tall: everything over the hinge goes up, the legs and the shafts of the tools are stretched on the way.
rise=lambda y:y+.85*np.clip((y+.9)/3.9,0,1)
RIG={b:(up,*[(p[0],float(rise(p[1])),p[2]) for p in(a,c)]) for b,(up,a,c) in RIG.items()}
FM=R_(0,38,0)                      # the dial leans back to look up at the reader
def face(big=1.):
    """A compass: case, dial, eyes, needle for a moustache. [(mesh, bone)], middle of the dial at the origin, looking along x."""
    P=[];n=16;ring=lambda x,r:[A(x,r*cos(k/n*tau),r*sin(k/n*tau)) for k in range(n+1)]
    P.append((loft([[A(-.50,0,0)]*(n+1),ring(-.50,.80),ring(-.34,1.12),ring(.02,1.26),ring(.16,1.24),ring(.16,1.02)],lambda i,j:[BRD,BRD,BRS,BRL,'fff0b8'][i] if (j%4) else [BRK,BRD,BRD,BRS,BRL][i],metal),'Head'))
    P.append((loft([ring(.10,1.04),[A(.10,0,0)]*(n+1)],lambda i,j:WHITE if j%2 else PAPER,glow),'Head'))
    for k in range(16):
        a=k/16*tau;c,s=cos(a),sin(a);l=.86 if k%4 else .80;P.append((poly([(.115,1.0*c-.035*s,1.0*s+.035*c),(.115,1.0*c+.035*s,1.0*s-.035*c),(.115,l*c,l*s)],NAVY if k%4 else WAX,glow),'Head'))
    # Rose, pale, behind the features
    for k in range(8):
        a=k/8*tau;l=.70 if k%2==0 else .46;q=lambda a,r:(.118,r*cos(a),r*sin(a));P.append((poly([q(a,l),q(a+.39,.16),(.118,0,0)],'d9bb7c',glow),'Head'));P.append((poly([q(a,l),q(a-.39,.16),(.118,0,0)],'f0dcae',glow),'Head'))
    for s in(-1,1):
        P.append((blob((.17,.30,.40*s),(.08,.25,.20),INK,tag(MOUTH),10,6),'Head'));P.append((blob((.245,.39,.40*s-.05),(.03,.08,.07),'ffffff',glow,6,4),'Head'));P.append((move(box_(.52,.11,.08,NAVY,INK,INK,tag(MOUTH)),(.20,.66,.42*s),roll=-.22*s),'Head'))
    for s,c,d in((1,WAX,RED),(-1,NAVY,INK)):P.append((poly([(.27,-.20,.0),(.24,-.08,.14*s),(.24,-.20,.86*s),(.24,-.32,.14*s)],c,tag(HORN)),'Needle'));P.append((poly([(.275,-.20,.0),(.25,-.20,.84*s),(.25,-.32,.14*s)],d,tag(HORN)),'Needle'))
    P.append((blob((.27,-.20,0),(.09,.13,.13),BRL,metal,8,5),'Needle'));return P
def hat():
    """An admiral's hat folded from a sheet with a coast on it."""
    P=[]
    for s in(-1,1):
        P.append(poly([(.10*s-.1,0,-1.55),(.34*s-.1,.18,0),(.02*s-.1,1.45,.0)],PAPER if s>0 else CREAM,glow));P.append(poly([(.10*s-.1,0,1.55),(.34*s-.1,.18,0),(.02*s-.1,1.45,0)],'e6d09e' if s>0 else SHADE,glow))
        P.append(poly([(.16*s-.1,-.02,-1.62),(.46*s-.1,.10,0),(.40*s-.1,.46,0),(.15*s-.1,.20,-1.50)],WHITE if s>0 else PAPER,glow));P.append(poly([(.16*s-.1,-.02,1.62),(.46*s-.1,.10,0),(.40*s-.1,.46,0),(.15*s-.1,.20,1.50)],PAPER if s>0 else CREAM,glow))
    for q in([(.30,.62,-.62),(.28,.78,-.30),(.25,.95,-.38),(.24,.86,-.66)],[(.27,.66,.22),(.22,.92,.18),(.20,.88,.52),(.25,.68,.60)]):P.append(poly([(x+.03,y,z) for x,y,z in q],'8fb58a',glow))
    P.append(poly([(.36,.52,-.9),(.37,.56,-.9),(.33,.60,.95),(.32,.56,.95)],LINE,glow));return P
def build():
    P=[];add=lambda ms,b:P.extend((m,b) for m in ms)
    for s,b in((1,'LegR'),(-1,'LegL')):add(leg((0,3.05,.16*s),(TIP[0],TIP[1],TIP[2]*s)),b)
    # Hinge of the dividers
    add([limb((-.62,3.0,0),(.66,3.0,0),[(0,.42),(.15,.50),(.85,.50),(1,.42)],BR,metal,10),limb((.60,3.0,0),(.86,3.0,0),[(0,.30),(1,.24)],[BRL,BRL,BRS,BRD],metal,6)],'Root')
    # The inkwell: eight sides of thick glass, ink to the shoulder
    G=[[GLASS,NAVY],[GLASS,'2c4690'],[SHINE,GLASS],[NAVY,INK],[BRL,BRS],[BRS,BRD],[BRL,BRS],[BRD,BRK],[INK,NAVY]]
    add([lathe([(3.05,.95),(3.25,1.42),(3.95,1.50),(4.22,1.20),(4.38,.74),(4.44,.92),(4.62,.94),(4.68,.80),(4.66,.62),(4.55,.10)],G,metal,8,turned=.5)],'Body')
    for k,(y,h,w) in enumerate(((3.72,.34,.20),(3.72,.34,.09))):P.append((poly([(1.37,y-h,-.62+.34*k),(1.37,y-h,-.62+w+.34*k),(1.41,y+h*.6,-.60+w+.34*k),(1.41,y+h*.6,-.60+.34*k)],'dcecff',glow),'Body'))
    for s in(-1,1):add([blob((SHO[0],SHO[1],SHO[2]*s),(.36,.36,.36),BRS,metal,8,6)],'Body')
    # Head, its neck a little gimbal
    add([limb((0,4.5,0),(.02,5.0,0),[(0,.22),(.5,.16),(1,.26)],BR,metal,8)],'Head');c=A(.22,5.88,0)
    for (t,k),b in face():P.append((((t.reshape(-1,3)@FM.T).reshape(t.shape)+c,k),b))
    HM=R_(0,16,0)
    for t,k in hat():P.append((((t.reshape(-1,3)@HM.T).reshape(t.shape)+A(-.18,6.72,0),k),'Hat'))
    # Arms: thin brass rods with joints, like a pantograph
    for s,a in((1,'R'),(-1,'L')):
        q=lambda p:(p[0],p[1],p[2]*s);add([limb(q(SHO),q(ELB),[(0,.17),(.5,.13),(1,.17)],BR,metal,6)],'Up'+a);add([limb(q(ELB),q(HND),[(0,.16),(.5,.12),(1,.16)],BR,metal,6),blob(q(ELB),(.26,.26,.26),BRL,metal,8,6)],'Low'+a)
        h=A(*q(HND));add([blob(h,(.28,.26,.28),BRS,metal,8,6)],'Hand'+a)
        for k in(-1,0,1):add([horn(h+A(.05,.17*k,0),h+A(.42,.24*k,.16*s),h+A(.60,.16*k,-.10*s),.13,BRL if k else BRS,metal,6,4)],'Hand'+a)
    M=R_(0,-9,0)@R_(0,0,7);o=A(*HND)+A(.42,0,0)-M@A(-.026*8.2,.43*8.2,.034*8.2)
    P+=[(((t.reshape(-1,3)@M.T).reshape(t.shape)+o,c),'HandR') for t,c in quill(8.2)]
    M=R_(-24,0,0)@R_(0,0,-5);o=A(*m_(HND))+A(.40,0,0)-M@A(0,.52*7.2,.46);P+=[(((t.reshape(-1,3)@M.T).reshape(t.shape)+o,c),'HandL') for t,c in ruler(7.2)]
    # Cloak: a chart that was rolled up too long
    nu,nv=7,7;pt=lambda u,w:A(-.95-.55*w-.25*sin(pi*u)-.10*cos(u*9.)*w,4.45-3.35*w,(u-.5)*(2.1+1.7*w));T=[];C=[]
    for i in range(nu):
        for j in range(nv):
            a,b,c,d=(pt((i+x)/nu,(j+y)/nv) for x,y in((0,0),(1,0),(1,1),(0,1)));k=CREAM if (i+j)%2 else PAPER
            if (i,j) in((1,2),(2,2),(2,3),(4,4),(5,4),(5,5),(3,4)):k='9ec0a0' if (i+j)%2 else '86ad8c'
            if j==nv-1 or i in(0,nu-1):k=SHADE if (i+j)%2 else CREAM
            for tr in((a,b,c),(a,c,d)):T.append(tr);C.append((*hexa(k),cloth))
    def drape(Q):w=np.clip((4.15-Q[:,1])/1.1,0,1);return {'CapeU':1-w,'CapeD':w}
    P.append(((np.array(T),np.array(C)),drape))
    for s in(-1,1):P.append((limb((-.95,4.5,.0),(-.9,4.5,1.15*s),[(0,.16),(1,.16)],[PAPER,CREAM,SHADE],cloth,7),'CapeU'));
    # A seal on a ribbon at the collar
    P.append((poly([(1.05,4.35,-.12),(1.05,4.35,.12),(1.50,3.62,.16),(1.50,3.62,-.02)],ROSE,cloth),'Seal'));P.append((poly([(1.05,4.35,-.10),(1.05,4.35,.06),(1.46,3.45,-.20),(1.46,3.45,-.36)],WAX,cloth),'Seal'))
    P.append((limb((1.44,3.70,0),(1.64,3.76,0),[(0,.46),(.5,.50),(1,.40)],[WAX,WAX,RED,RED],hide,9),'Seal'));P.append((limb((1.60,3.75,0),(1.68,3.77,0),[(0,.26),(1,.22)],[ROSE,ROSE,WAX],hide,6),'Seal'))
    for (t,c),_ in P:t[...,1]=rise(t[...,1])
    return P
# ---- poses. arm: (out, up, roll) of each joint; quill and ruler follow the hand
K=dict(body=(0,0,0),head=(0,0,0),needle=(0,),hat=(0,0),legs=(0,0),upR=(0,0,0),lowR=(0,0,0),handR=(0,0,0),upL=(0,0,0),lowL=(0,0,0),handL=(0,0,0),cape=(0,0),way=(0,0,0))
like=lambda k,**o:{**k,**o}
REST=like(K)
UP=like(K,body=(-8,8,0),head=(6,6,0),needle=(-24,),hat=(8,0),upR=(-10,38,0),lowR=(-6,30,0),handR=(8,-60,0),upL=(6,-4,0),cape=(6,2),legs=(4,0))
HIT=like(K,body=(12,-14,0),head=(-4,-8,0),needle=(22,),hat=(-10,0),upR=(14,-14,0),lowR=(8,-22,0),handR=(0,70,0),upL=(-8,4,0),cape=(-8,2),legs=(-2,6))
CAST=like(K,body=(8,8,0),head=(-4,8,0),needle=(40,),hat=(8,0),upL=(-10,40,0),lowL=(-6,34,0),handL=(4,-66,0),upR=(-12,8,0),handR=(-4,-8,0),cape=(6,2),legs=(6,0))
SLAP=like(K,body=(-10,-16,0),head=(4,-6,0),needle=(-30,),hat=(-12,0),upL=(12,-8,0),lowL=(8,-16,0),handL=(6,-44,0),upR=(-10,10,0),handR=(-8,0,0),cape=(-10,2),legs=(-2,8))
BREATH=like(K,body=(0,10,0),head=(0,10,0),needle=(180,),hat=(12,0),upR=(-14,40,0),lowR=(-10,30,0),handR=(-4,-62,-8),upL=(-14,40,0),lowL=(-10,30,0),handL=(-4,-62,8),cape=(8,4),legs=(8,0))
COIL=like(K,body=(0,-10,0),head=(0,-12,0),needle=(8,),hat=(-10,0),upR=(26,-4,0),lowR=(24,4,0),handR=(-20,12,0),upL=(26,-4,0),lowL=(24,4,0),handL=(-20,12,0),cape=(-6,0),legs=(10,0),way=(0,-.8,0))
def pose(d):
    v=lambda k,i=0:float(d[k][i]);o={'Body':turn(*(v('body',i) for i in range(3))),'Head':turn(*(v('head',i) for i in range(3)))}
    q=Quaternion(tuple(FM@A(1,0,0)),np.radians(v('needle')));o['Needle']=q;o['Hat']=turn(0,v('hat'),v('hat',1));o['LegR']=turn(0,v('legs',1),-v('legs'));o['LegL']=turn(0,-v('legs',1),v('legs'))
    for n,s in(('R',1),('L',-1)):
        for b in('up','low','hand'):o[b.capitalize()+n]=turn(s*v(b+n,0),v(b+n,1),s*v(b+n,2))
    o['CapeU']=turn(0,-v('cape'));o['CapeD']=turn(0,-v('cape',1));o['Seal']=turn(0,-v('body',1)*.6);return o
def clips():
    C={};way=[];n=96
    for i in range(n+1):
        t=i/n;w=lambda a,l=0.:float(sin(tau*(t*a-l)))
        # It hums, measures, dips the pen; the needle never quite finds north
        d=like(REST,body=(2.2*w(1),1.4*w(2,.1),1.2*w(1,.25)),head=(7*w(1,.12),3*w(2,.3),3*w(1,.4)),needle=(16*w(2,.2)+9*w(5),),hat=(3*w(2,.35),1.5*w(1,.5)),legs=(1.4*w(2,.25),2.2*w(1)),upR=(3*w(1,.2),3.5*w(2,.15),0),lowR=(2*w(2,.3),4*w(2,.3),0),handR=(4*w(1,.35),3*w(2,.45),4*w(1,.1)),upL=(2*w(1,.6),2.5*w(2,.55),0),lowL=(0,3*w(2,.65),0),handL=(2*w(1,.7),2*w(2,.8),0),cape=(4*w(2,.4),7*w(2,.55)),way=(0,.07*w(2,.1),0))
        for b,x in pose({k:np.atleast_1d(np.array(x,float)) for k,x in d.items()}).items():C.setdefault(b,[]).append(x)
        way.append(Vector(d['way']))
    o={'idle':(tidy(C),way)};lag={'lowR':.4,'lowL':.4,'handR':.8,'handL':.8,'hat':1.1,'cape':1.3,'needle':.9,'head':.3};act=lambda keys,sec,late=.05:act_by(pose,keys,sec,lag,late)
    o['blow']=act([(0,REST),(.28,UP),(.42,like(UP,upR=(-12,44,0),handR=(8,-66,0))),(.55,HIT),(.64,like(HIT,body=(13,-19,0))),(.84,like(REST,upR=(-4,6,0),needle=(-10,))),(1,REST)],2.2)
    o['cast']=act([(0,REST),(.28,CAST),(.42,like(CAST,upL=(-12,46,0),handL=(4,-70,0))),(.53,SLAP),(.64,like(SLAP,body=(-11,-20,0))),(.84,like(REST,upL=(-4,6,0),needle=(12,))),(1,REST)],2.2)
    o['breath']=act([(0,BREATH),(.25,like(BREATH,needle=(270,),body=(6,13,0))),(.5,like(BREATH,needle=(360,))),(.75,like(BREATH,needle=(450,),body=(-6,13,0))),(1,like(BREATH,needle=(540,)))],1.6,0)
    still=lambda k:act_by(pose,[(0,k),(1,k)],.1);o['coil']=still(COIL);o['hurt']=still(like(REST,body=(-8,16,6),head=(-14,14,10),needle=(70,),hat=(22,8),upR=(-20,18,0),upL=(-20,18,0),cape=(6,2),legs=(8,0)))
    limp=like(K,body=(6,-34,8),head=(10,-26,14),needle=(95,),hat=(-34,10),upR=(-8,-30,0),lowR=(0,-30,0),handR=(-20,20,-50),upL=(-8,-26,0),lowL=(0,-26,0),handL=(-16,10,50),cape=(-26,-4),legs=(26,0),way=(0,-1.5,0))
    o['death']=act([(0,REST),(.25,like(BREATH,needle=(140,))),(.6,like(limp,way=(0,-1.1,0))),(1,limp)],1.6,.07);return o
# ---- props for the whole sea
def props():
    def out(name,P):save(name,join(P),floor=None,plain=True)
    place=lambda P,M,o=(0,0,0):[((t.reshape(-1,3)@np.asarray(M).T).reshape(t.shape)+A(*o),c.copy()) for t,c in P]
    out('chart_quill',quill(13.))
    # The ruler lies along x on its long edge, the near end at the origin, one unit long so that it can be stretched? No: 22 long, as the lane is
    out('chart_ruler',place(ruler(23.,.80),R_(0,-90,0)))
    # Dividers: the still point at the origin, the other leg along x; the spread is that of the circle they draw
    top=(2.35,8.2,0);out('chart_divider',leg(top,(0,-.4,0))+leg(top,(4.7,-.4,0))+[limb((top[0],top[1],-.5),(top[0],top[1],.5),[(0,.50),(.2,.62),(.8,.62),(1,.50)],BR,metal,10,(0,1,0)),limb(top,(top[0],top[1]+1.5,0),[(0,.34),(.3,.22),(.8,.30),(1,.20)],BR,metal,8,(0,0,1))])
    # A rubber: grey-rose, one corner worn round, a paper band
    P=[];n=12;prof=[(-1.9,.80),(-1.5,.98),(.2,1.0),(.25,1.06),(1.5,1.06),(1.55,1.0),(1.9,.98)];sq=lambda x,k:[A(x,.85+.85*k*a,1.75*k*b) for a,b in((-1,-.86),(-.8,-1),(.8,-1),(1,-.86),(1,.86),(.8,1),(-.8,1),(-1,.86),(-1,-.86))]
    R=[[A(-1.95,.8,0)]*9]+[sq(x,k) for x,k in prof]+[[A(1.9,.85,0)]*9];col=[['e9a29a','d98a86'],['f0b0a4','e39a90'],['f0b0a4','e39a90'],[NAVY,INK],[GLASS,NAVY],[NAVY,INK],['f0b0a4','e39a90'],['f6c0b2','e9a29a']];out('chart_rubber',[loft(R,lambda i,j:'ffd0c0' if j==3 and i not in(3,4,5) else col[min(i,7)][j%2],hide)])
    # The seal: brass face down, turned handle
    face_=[lathe([(0,.1),(0,2.5),(.15,2.7),(.85,2.7),(1.0,2.35),(1.05,1.15),(1.5,.72),(2.8,.55),(3.0,1.0),(4.0,1.35),(5.4,1.2),(6.2,.65),(6.45,.05)],[[BRD,BRK],[BRL,BRS],[BRS,BRD],[BRL,BRS],[BRS,BRD],[BRL,BRS],[BRS,BRD],[BRL,BRS],[OAK,BARK],[WOOD,OAK],[WOOD,OAK],[OAK,BARK]],metal,14)];out('chart_seal',face_)
    # What it leaves: a cake of wax with a compass rose in it
    W_=[lathe([(-.10,2.9),(.16,2.75),(.34,2.35),(.26,1.95),(.22,.02)],[[RED,'7a1a18'],[WAX,RED],[ROSE,WAX],[WAX,RED]],hide,18)]
    for k in range(8):
        a=k/8*tau;l=1.7 if k%2==0 else 1.05;q=lambda a,r,y=.30:(r*cos(a),y,r*sin(a));W_.append(poly([q(a,l,.26),q(a+.39,.45,.27),(0,.42,0)],ROSE,hide));W_.append(poly([q(a,l,.26),q(a-.39,.45,.27),(0,.42,0)],RED,hide))
    for k in range(7):a=k*2.4;W_.append(blob((2.8*cos(a),.06,2.8*sin(a)),(.5+.2*(k%3),.16,.5),WAX,hide,8,5))
    out('chart_wax',W_)
    q=[(((t.reshape(-1,3)@R_(0,8,0).T).reshape(t.shape)+A(.25,1.9,0),c)) for (t,c),_ in face()]+[move(h,(-.1,2.85,0)) for h in hat()]+[lathe([(0,1.0),(.15,1.1),(.45,1.1),(.62,.62),(.95,.32),(1.1,.40)],[[BRS,BRD],[BRL,BRS],[BRS,BRD],[BRL,BRS],[BRS,BRD]],metal,10)];out('chart_bust',q)
if __name__=='__main__':
    if 'props' in DO:props()
    bench('drafter',12,RIG,build,pose,{'REST':REST,'UP':UP,'HIT':HIT,'CAST':CAST,'SLAP':SLAP,'BREATH':BREATH,'COIL':COIL},clips,DO,14.,(.2,3.6,0),((.6,5.8,0),6.5),.55,.26,floor=None)
