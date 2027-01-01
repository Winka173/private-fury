"""Two ships that are bought with gold: the Clockwork and the Floating Market. fleet20.py calls dress() once the bare hull stands.
python ships25.py  ->  the moving parts of the clock (clock_*.geo) and the wares that drift astern (ware_*.geo). Then bake.gd -- clock_ and -- ware_"""
import sys
from math import sin,cos,pi,tau
import numpy as np
import tier_hulls as T
import fitout as F
import geometry as geo
from tier_hulls import v,box,rod,post,face,cable,curve,save,rgb,X,Y,Z,mast,raised,lantern,crate
BRASS,GOLD,DEEP,IVORY,INK2,VERD,RED='d79a3c','f2c25a','8a5a22','fff4d6','2a2230','3fb39c','d5402c'

def disc(c,ex,ey,r,col,n=24,hole=0.,out=None):
    """A flat ring or plate seen from both sides."""
    for i in range(n):
        a,b=tau*i/n,tau*(i+1)/n;k=col[i%len(col)] if isinstance(col,(list,tuple)) else col
        p=lambda q,w:c+(ex*cos(q)+ey*sin(q))*w
        if hole:face(k,p(a,hole),p(a,r),p(b,r),p(b,hole));face(k,p(b,hole),p(b,r),p(a,r),p(a,hole))
        else:face(k,c,p(a,r),p(b,r));face(k,c,p(b,r),p(a,r))
def cog(c,ex,ey,r,th,n,col,rim,hub=.24,spokes=5,tooth=.15,inner=.70):
    """A spoked gear. Teeth stand out of the rim, so it reads as a gear at forty pixels."""
    c=np.array(c,float);z=np.cross(ex,ey)*th/2;P=[]
    for i in range(n):
        for u,w in((-.30,1.),(-.17,1.+tooth),(.17,1.+tooth),(.30,1.)):a=tau*(i+u)/n;P.append((a,r*w))
    at=lambda a,w,s:c+(ex*cos(a)+ey*sin(a))*w+z*s
    for i,(a,w) in enumerate(P):
        b,w2=P[(i+1)%len(P)];b+=tau*(i+1==len(P))
        for s in(-1,1):
            q=[at(a,r*inner,s),at(a,w,s),at(b,w2,s),at(b,r*inner,s)];face(rim if (i%4)==1 else col,*(q if s>0 else q[::-1]))
        face(rgb(col)*.72,at(a,w,-1),at(a,w,1),at(b,w2,1),at(b,w2,-1)) ;face(rgb(col)*.72,at(b,w2,-1),at(b,w2,1),at(a,w,1),at(a,w,-1))
        face(rgb(col)*.6,at(a,r*inner,-1),at(a,r*inner,1),at(b,r*inner,1),at(b,r*inner,-1))
    for k in range(spokes):
        d=ex*cos(tau*k/spokes)+ey*sin(tau*k/spokes);rod(c+d*r*hub*.8,c+d*r*(inner+.04),th*.55+.02*r,col,5)
    n2=z/np.linalg.norm(z);rod(c-n2*th*.9,c+n2*th*.9,r*hub,rim,9);rod(c+n2*th*.9,c+n2*(th*.9+.05*r+.02),r*hub*.5,DEEP,7)
def fruit(p,r,c,sq=1.,leaf=None):
    """Eight facets are a fruit from here."""
    p=np.array(p,float);t,b=p+Y*r*sq,p-Y*r*sq;k=[p+v(r*cos(a),0,r*sin(a)) for a in np.arange(4)*pi/2+.5]
    for i in range(4):q,w=k[i],k[(i+1)%4];face(rgb(c)*1.05,t,w,q);face(rgb(c)*.84,b,q,w)
    if leaf:rod(t-Y*r*.1,t+Y*r*.8,r*.45,leaf,5,r*.75 if sq<1.2 else .01)
def parasol(x,z,h,r,c1,c2,lo=.82,lean=(0,0),n=8,pole='7a4a28'):
    """Oiled-paper parasol: a shallow cone in two colours, rim cut in scallops."""
    top=v(x+lean[0],h,z+lean[1]);rod((x,lo,z),top+Y*.10,.026,pole,5);rod(top+Y*.02,top+Y*.14,.05,GOLD,6,.01)
    for i in range(n):
        a,b=tau*i/n,tau*(i+1)/n;m=(a+b)/2;c=[c1,c2][i%2];at=lambda q,w,d:top+v(r*w*cos(q),-d*r,r*w*sin(q))
        face(c,top,at(b,.62,.20),at(a,.62,.20));face(rgb(c)*.94,at(a,.62,.20),at(b,.62,.20),at(b,1.,.46),at(m,1.03,.40),at(a,1.,.46))
        face(rgb(c)*.55,at(a,1.,.46),at(m,1.03,.40),at(b,1.,.46),top-Y*.03*r)
def awning(x0,x1,w,h,c1,c2,P,n=6,sag=.10,lo=.82,slope=.34):
    """Striped cloth on four poles, both eaves hanging in a cut edge. It takes the colour of the sails."""
    for x in(x0+.05,x1-.05):
        for s in(-1,1):rod((x,lo,s*w*.94),(x,h-slope*.9,s*w*.94),.03,'7a4a28',5)
    xs=np.linspace(x0,x1,n+1)
    for i,(a,b) in enumerate(zip(xs,xs[1:])):
        c=P[5] if i%2 else c1
        for s in(-1,1):
            g=lambda x,u:v(x,h-slope*u*u-sag*sin(pi*(x-x0)/(x1-x0))*.5,s*w*u)
            for u0,u1 in((0,.5),(.5,1.)):
                q=[g(a,u0),g(a,u1),g(b,u1),g(b,u0)];face(c,*(q if s<0 else q[::-1]),wind=19)
            m=(a+b)/2;face(rgb(c)*.9,g(a,1.),g(a,1.)-Y*.10,v(m,g(m,1.)[1]-.17,s*w*1.01),g(b,1.)-Y*.10,g(b,1.),wind=19)
    rod((x0-.05,h,0),(x1+.05,h,0),.028,'7a4a28',5)
def tray(x,z,w,y,c,kind=0,s=.10,leaf=None,seed=0):
    """A shallow crate heaped with one kind of fruit, so each stall is one clear colour."""
    g=np.random.default_rng(seed+7);box((x,y+.07,z),(w,.14,w),'b17a42');box((x,y+.125,z),(w*1.05,.035,w*1.05),'7e4f27')
    k=2 if w<.34 else 3;e=(np.arange(k)-(k-1)/2)*w*.86/k
    for i in e:
        for j in e:fruit((x+i,y+.16+.02*g.random(),z+j),s,rgb(c)*(1+g.uniform(-.1,.1)),[1.,1.45,.8][kind],leaf)
    fruit((x,y+.16+s*1.15,z),s*1.05,c,[1.,1.45,.8][kind],leaf)
MANGO,MELON,DRAGON,LIME,PINE,CHILI,PLUM=('ffb52e',0,.095,None),('3d8f3a',2,.13,None),('f0468a',0,.095,'7fd04a'),('a8dc3c',0,.09,None),('e59a2a',1,.085,'3f9a3c'),('ef3b24',0,.08,None),('7b3fa8',0,.09,None)
def stall(x,z,w,y,k,seed=0):c,kind,s,leaf=k;tray(x,z,w,y,c,kind,s*w/.34 if w<.34 else s,leaf,seed)
def wares_pole(x,z,lo,h,goods,lean=.35):
    """The sign of a floating market: a long bamboo with a sample of everything on board tied to it."""
    a,b=v(x,lo,z),v(x+lean,h,z);rod(a,b,.04,'d9b65a',6,.022)
    for u in np.linspace(.15,.9,6):p=a*(1-u)+b*u;rod(p-Y*.012,p+Y*.012,.046,'8a6a2a',6)
    for i,k in enumerate(goods):
        u=.96-.15*i;p=a*(1-u)+b*u;d=v(.02,0,.20*(1 if i%2 else -1));rod(p,p+d+Y*.02,.014,'8a6a2a',4);rod(p+d,p+d-Y*.12,.008,'3a2a20',3);c,kind,s,leaf=k;fruit(p+d-Y*(.14+s*1.25),s*1.5,c,[1.,1.4,.85][kind],leaf)
def lamps(a,b,n,cols,sag=.45):
    a,b=np.array(a,float),np.array(b,float);at=lambda t:a*(1-t)+b*t-4*sag*t*(1-t)*Y;curve([at(t) for t in np.linspace(0,1,9)],.010,'3a2a20',3)
    for i in range(n):
        p=at((i+.7)/(n+.4))-Y*.05;c=cols[i%len(cols)];rod(p-Y*.05,p-Y*.15,.055,c,6,.10);rod(p-Y*.15,p-Y*.25,.10,c,6,.05);rod(p-Y*.0,p-Y*.05,.03,GOLD,4);rod(p-Y*.25,p-Y*.29,.03,GOLD,4)
def sampan(x,z,y,s,load):
    """The little boat tied alongside, where the haggling is done."""
    st=[(-.95,.05,.20),(-.60,.20,.05),(0,.27,0),(.60,.20,.05),(.98,.04,.24)]
    for d in(-1,1):
        for (a,w,h),(c,w2,h2) in zip(st,st[1:]):
            q=[v(x+a*s,y+h*s,z+d*w*.6*s),v(x+c*s,y+h2*s,z+d*w2*.6*s),v(x+c*s,y+(h2+.20)*s,z+d*w2*s),v(x+a*s,y+(h+.20)*s,z+d*w*s)];face('3f8f6a',*q);face('a8683a',*q[::-1])
        curve([v(x+a*s,y+(h+.20)*s,z+d*w*s) for a,w,h in st],.024*s,'d5402c',4)
    for (a,w,h),(c,w2,h2) in zip(st,st[1:]):face('8a5630',v(x+a*s,y+(h+.03)*s,z-w*.6*s),v(x+a*s,y+(h+.03)*s,z+w*.6*s),v(x+c*s,y+(h2+.03)*s,z+w2*.6*s),v(x+c*s,y+(h2+.03)*s,z-w2*.6*s))
    for i,k in enumerate(load):
        for j in range(5):a=j*1.257;c,kind,r,leaf=k;fruit((x+(-.42+.40*i)*s+.09*cos(a)*s,y+.16*s+(.09*s if j==4 else 0),z+.09*sin(a)*s),r*.95*s,c,[1.,1.4,.85][kind],leaf)

# Where the moving parts turn: fury/clockwork.gd reads the same numbers from clock_data below.
def clock_plan(t):
    g=[.80,.86,.92,.97,1.][t-1]
    return {'dial':(-.05,1.58+.05*t,.74+.062*t),'fore':[None,None,.40,.44,.47][t-1],'aft':[.34,.36,.38,.40,.42][t-1],'bob':[None,None,3.1,3.6,4.15][t-1],'key':.80+.085*t,'g':g}
def clock(t,g,pts,P,b,nose,ny,tail,ty,y1,fl):
    k=T.half;q=clock_plan(t);x0,yd,R=q['dial']
    # The dial: a great ivory face on a drum of brass, teeth all round.
    for a in np.arange(6)*tau/6+.3:rod((x0+R*.66*cos(a),.82,R*.66*sin(a)),(x0+R*.72*cos(a),yd-.10,R*.72*sin(a)),.055,BRASS,6)
    post(x0,0,.82,yd-.05,.16,DEEP,8);post(x0,0,.84,.96,.34,BRASS,10,.24)
    c=v(x0,yd,0);cog(c-Y*.05,X,Z,R*1.0,.12,24,BRASS,GOLD,.1,0,.13,.80)
    disc(c+Y*.035,X,-Z,R*.86,IVORY,24);disc(c+Y*.045,X,-Z,R*.90,[GOLD],24,R*.82);disc(c+Y*.042,X,-Z,R*.40,[VERD,'2c8877'],12,R*.30)
    for i in range(12):
        a=tau*i/12;d=v(cos(a),0,sin(a));e=v(-sin(a),0,cos(a));big=i%3==0;w=.055 if big else .03;r0,r1=(.55 if big else .64)*R,.79*R;col=RED if i==0 else INK2
        face(col,*[c+Y*.055+d*r+e*s*w*R*(1.5 if i==0 else 1.) for r,s in((r0,-1),(r1,-1),(r1,1),(r0,1))][::-1])
    # Gear sail: canvas stretched in a toothed ring, standing on the foremast.
    def gearsail(x,y,r,n):
        ex=v(.66,0,.751);ey=v(-.12,.985,.105);nrm=np.cross(ey,ex);m=12;c=v(x+.14,y,0)
        for i in range(m):
            for j,(r0,r1) in enumerate(((.20,.55),(.55,.90))):
                at=lambda u,w:c+(ex*cos(tau*u/m)+ey*sin(tau*u/m))*r*w+nrm*(.30*r*(1-w*w))
                u0,u1=i,i+1;f=[at(u0,r0),at(u0,r1),at(u1,r1),at(u1,r0)];face(VERD if (i+(j==0)*0)%3==2 else P[5],*f,wind=19)
        cog(c,ex,ey,r,.10,n,BRASS,GOLD,.20,6,.16,.86)
        curve([v(x,y-r*1.1,0),v(x-.25,.90,.5*b)],.012,T.INK,3);curve([v(x,y-r*1.1,0),v(x-.25,.90,-.5*b)],.012,T.INK,3)
    fx=[.95,1.0,1.78,1.80,1.82][t-1];r=[.90,1.02,1.04,1.14,1.26][t-1];h=1.45+2*r+[.15,.25,.25,.35,.45][t-1]
    mast(fx,h+.42,P,.085);gearsail(fx,h-r,r,16 if t<3 else 20);fl(fx,h+.42)
    if t>=3: # the tower that carries the pendulum, like a metronome across the beam
        x=-1.98;H=q['bob'];w=.72*b;F.MASTS.append(x)
        for s in(-1,1):rod((x,y1-.02,s*w),(x,H,s*.10),.07,P[1],7,.05);rod((x-.05,y1+.02,s*w),(x-.05,y1+.16,s*w),.12,BRASS,7)
        rod((x,y1+(H-y1)*.52,-w*.52),(x,y1+(H-y1)*.52,w*.52),.04,BRASS,6)
        box((x,H+.02,0),(.34,.20,.40),P[1]);box((x,H+.14,0),(.42,.07,.50),BRASS)
        if t>=4: # bells over the tower
            for s in(-1,1):rod((x,H+.18,s*.15),(x,H+.44,s*.15),.13,GOLD,8,.05)
            rod((x,H+.18,0),(x,H+.62,0),.03,BRASS,5);rod((x,H+.60,0),(x,H+.74,0),.07,RED,6,.01)
        if t>=5:
            for s in(-1,1):
                cc=v(x-.02,y1+(H-y1)*.52,s*w*.80);cog(cc,Z,Y,.27,.07,10,VERD,GOLD,.25,4,.22)
    # Brass along the stem and a clock-hand for a bowsprit.
    L=[.9,1.05,1.2,1.35,1.5][t-1];a=v(nose-.35,ny+.10,0);e=a+v(L+.3,.30+.05*t,0);rod(a,e,.055,INK2,6,.03);m=a*.34+e*.66
    for s in(-1,1):
        w=[m-X*.16-Y*.05,m+v(0,0,.0)+Z*s*.17,e+v(.16,.05,0)];face(RED,*w);face(RED,*w[::-1])
    curve([m-X*.34+v(.10*cos(u),.0,.10*sin(u)) for u in np.linspace(0,tau,9)],.026,GOLD,5)
    for s in(-1,1): # porthole gauges on the quarter
        for j in range(1+t//2):
            x=-1.55+.42*j
            if min(abs(x-gx) for gx in F.NOW)<.3:continue
            p=F.skin(pts,x,.56,s,.05);rod(p-Z*s*.03,p+Z*s*.02,.13,BRASS,10);rod(p+Z*s*.02,p+Z*s*.03,.095,IVORY,10);rod(p+Z*s*.035,p+Z*s*.035+v(.05,.06,0),.012,INK2,3)
    # Collar for the winding key.
    ky=ty+[.42,.56,.76,.86,.94][t-1];rod((tail+.55,ky,0),(tail-.10,ky,0),.11,BRASS,8);rod((tail-.02,ky,0),(tail-.12,ky,0),.17,GOLD,9);box((tail+.45,(ky+ty)/2,0),(.22,ky-ty+.1,.24),P[1])
    DATA.setdefault('clock',[]).append([round(float(u),3) for u in(x0,yd+.07,R,q['fore'] or 0,q['aft'],q['bob'] or 0,tail-.12,ky,q['key'],y1)])
    if len(DATA['clock'])==5:
        open('../game/fury/clock_data.gd','w',newline='\n').write('extends RefCounted\n# Written by tools/fleet20.py (ships25.py). Do not edit by hand. One row a tier:\n# dial x, dial height, dial radius, fore gear, aft gear, pendulum height, key x, key height, key size, quarterdeck.\nconst PLAN='+str(DATA.pop('clock')).replace('], [','],\n\t[').replace('[[','[\n\t[')+'\n')
DATA={}
def market(t,g,pts,P,b,nose,ny,tail,ty,y1,fl):
    k=T.half;GUNS=F.NOW
    # A red nose with a painted eye on each side, so the boat can find its way home.
    for s in(-1,1):
        q=lambda x,y,o=.03:F.skin(pts,x,y*T.sheer(pts,x),s,o);xs=np.linspace(nose-1.75,nose-.06,9)
        for a,c in zip(xs,xs[1:]):
            lo=lambda x:.18+.30*(1-(x-xs[0])/(xs[-1]-xs[0]))**2
            f=[q(a,lo(a)),q(c,lo(c)),q(c,.99),q(a,.99)];face(RED,*f);face(RED,*f[::-1])
        ex,ey=nose-1.14,.60*T.sheer(pts,nose-1.14);S=.88+.04*t
        for r,c,o,sq in((.25,'fff6dc',.045,.74),(.13,'1b1a20',.06,1.),(.045,'fff6dc',.07,1.)):F.disc(pts,s,c,ex+(.03 if r<.2 else 0)+(.03 if r<.1 else 0),ey+(.03 if r<.1 else 0),r*S,10,o,sq)
        curve([F.skin(pts,ex-.24*S+.08*j*S,ey+.15*S+.05*sin(j*.55)*S,s,.05) for j in range(7)],.022,GOLD,4)
    cols=[('e8402c','fff1cf'),('ffc22e','f07a22'),('19a89f','fff1cf'),('f0468a','ffd6e4'),('3f8fe0','fff1cf'),('8cc63a','fff1cf'),('9a5ad8','ffd76a'),('ff7a2e','fff1cf')]
    def junk(x,h,w,P,n):
        def f(u,q):s=u*2-1;W=w*(.84+.22*sin(pi*min(1,q*1.05)));return v(x+.1+.78*s*W+.10*sin(n*pi*q),h-(h-1.95)*q+.42*s*(1-q)+.06*abs(s),s*W)
        patch={(1,0):'e8402c',(4,1):'19a89f',(2,2):'ffc22e',(6,0):'f07a22',(5,3):'e8402c',(0,3):'19a89f',(3,4):'f0468a',(7,2):'3f8fe0',(6,4):'ffc22e'}
        for j in range(n):
            for i in range(8):
                c=patch.get((i,j));a=[f(i/8,j/n),f(i/8,(j+1)/n),f((i+1)/8,(j+1)/n),f((i+1)/8,j/n)];face(rgb(c or P[5])*(1-.05*(i%2)),*a,wind=19)
        for j in range(n+1):curve([f(u,j/n) for u in np.linspace(-.03,1.03,6)],.034,'8a5a2e',5)
        for u in(0,1):curve([f(u,q) for q in np.linspace(0,1,6)],.018,'8a5a2e',4)
    # Cargo first: stalls down the middle and along the rails, never in the way of a gun.
    clear=lambda x,d=.42:all(abs(x-q)>=d for q in GUNS);kinds=[MANGO,DRAGON,LIME,PINE,MELON,CHILI,PLUM];n=0
    for x in np.arange(-1.55,2.1,.40 if t>2 else .55):
        if clear(x):
            for s in(-1,1):
                w=k(pts,x)
                if w>.5:stall(x,s*(w-.27),.33,.83,kinds[(n*3+(s>0)*2)%7],n+(s>0)*20)
        n+=1
    for j,x in enumerate([-.95,.35,1.35][:1+min(2,t//2)] if t<5 else [-.95,-.15,.55,1.35]): # crates stacked high on the centreline
        for a,e,h,s in((-.16,-.15,0,.30),(.16,-.13,0,.28),(-.02,.18,0,.30),(.02,-.02,.30,.27))[:3+(t>2)]:crate(x+a,e,s,.83+h)
        stall(x+.02,.0,.30,1.12+.27*(t>2),kinds[(j*2+t)%7],50+j)
    # Parasols: the crown of the ship, each in its own colours.
    spots=[(1.05,-.30,2.05,.52),(-.95,.34,2.15,.56),(1.55,.42,1.80,.46),(.25,.46,2.30,.54),(-.35,-.52,1.95,.50),(.62,-.66,1.72,.42),(-1.55,-.55,1.90,.44),(2.05,-.02,1.95,.40)]
    for j,(x,z,h,r) in enumerate(spots[:[3,4,6,7,8][t-1]]):parasol(x,z,h+.05*t,r*(.94+.03*t),*cols[j],lean=(.05*(j%3-1),.07*(1 if z>0 else -1)))
    if t>=2:awning(tail+.30,-1.72+(.0 if t<4 else .0),.66*b,y1+1.02,RED,'fff1cf',P,5,lo=y1)
    if t>=4: # a second storey over the first, hung with lanterns
        awning(tail+.50,-1.95,.46*b,y1+1.52,'19a89f','fff1cf',P,4,lo=y1+.9)
        for s in(-1,1):
            for x in(tail+.35,-1.78):rod((x,y1+.60,s*.68*b),(x,y1+.42,s*.68*b),.05,'ff5a3c',6,.10);rod((x,y1+.42,s*.68*b),(x,y1+.28,s*.68*b),.10,'ffb03a',6,.05)
    mx=[-.45,-.45,-.30,-.25,-.25][t-1];h=[3.3,3.7,4.1,4.6,5.1][t-1];mast(mx,h+.25,P,.085);junk(mx,h,[1.0,1.12,1.25,1.36,1.48][t-1],P,[4,4,5,5,6][t-1]);fl(mx,h+.25)
    wares_pole(nose-.75,.0,ny-.10,ny+[1.7,1.95,2.2,2.5,2.8][t-1],[PINE,MELON,MANGO,DRAGON,CHILI][:[3,3,4,5,5][t-1]],.55)
    tip=v(nose-.20,ny+[1.7,1.95,2.2,2.5,2.8][t-1],0)
    if t>=3:lamps((mx,h*.86,0),tip,4+t//4,['ff5a3c','ffc22e'],.40);lamps((mx,h*.86,0),(tail+.45,y1+1.05+(.5 if t>=4 else 0),0),3,['ffc22e','ff5a3c'],.25)
    if t>=4:
        for s in((1,) if t==4 else (1,-1)):
            x=.15 if s>0 else .35;w=k(pts,x)+.34;sampan(x,s*w,.0,.86,[MELON,MANGO,DRAGON] if s>0 else [PINE,CHILI,LIME]);cable((x+.6,.24,s*(w-.06)),(x+.75,.86,s*(k(pts,x+.75)-.02)),.06,.014,F.ROPE,4)
def dress(n,t,g,pts,P,b,nose,ny,tail,ty,y1,fl):(clock if n=='clock' else market)(t,g,pts,P,b,nose,ny,tail,ty,y1,fl)
def parts():
    """Everything of the clock that turns. Each grows round its own pivot, one unit long. Alpha names the metal for bronze.gdshader, as in trim.py."""
    global face
    plain=geo.face
    def metal(c,*q,wind=0):plain(c,*q,wind=96 if sum(abs(rgb(c)-rgb(INK2)))<40 or sum(abs(rgb(c)-rgb(RED)))<40 else 64)
    geo.face=face=metal
    a=[v(-.22,0,0),v(.10,0,0),v(.66,0,0),v(1.,0,0)]                                 # the hand, pointing along +x
    for lo,hi,col in((0,.045,INK2),):
        o=[(-.24,.05),(.52,.045),(.60,.16),(.98,0),(.60,-.16),(.52,-.045),(-.24,-.05)]
        top=[v(x,hi,z) for x,z in o];bot=[v(x,lo,z) for x,z in o]
        for q,w in((0,1),):
            face(col,top[0],top[1],top[5],top[6]);face(col,top[6],top[5],top[1],top[0]);face(RED,top[2],top[3],top[4]);face(RED,top[4],top[3],top[2])
        for p,q,r,w in zip(top,top[1:]+top[:1],bot[1:]+bot[:1],bot):face(rgb(col)*.8,p,q,r,w);face(rgb(col)*.8,w,r,q,p)
    rod((0,0,0),(0,.09,0),.12,GOLD,10,.09);disc(v(-.32,.03,0),X,Z,.11,GOLD,10,.05);save('clock_hand')
    cog(v(0,0,0),X,Z,1.,.22,12,BRASS,GOLD,.24,5,.24,.62);save('clock_gear')
    # The key: two round wings on a shaft, pierced, turning about the keel line.
    rod((0,0,0),(-.62,0,0),.085,'b27428',8);rod((-.52,0,0),(-.66,0,0),.13,'cf9238',8)
    for s in(-1,1):
        c=v(-.80,s*.50,0);n=18
        for i in range(n):
            a0,a1=tau*i/n,tau*(i+1)/n;at=lambda a,r,d:c+v(.40*r*cos(a)*1.0,.50*r*sin(a),d)
            for d in(-.05,.05):f=[at(a0,.42,d),at(a0,1.,d),at(a1,1.,d),at(a1,.42,d)];face('b27428' if i%3 else 'cf9238',*(f if d>0 else f[::-1]))
            for r in(1.,.42):f=[at(a0,r,-.05),at(a1,r,-.05),at(a1,r,.05),at(a0,r,.05)];face(DEEP,*f);face(DEEP,*f[::-1])
    save('clock_key')
    rod((0,0,0),(0,-.86,0),.022,BRASS,5);rod((-.07,-.90,0),(.07,-.90,0),.20,GOLD,12);rod((.07,-.90,0),(.085,-.90,0),.11,RED,10);rod((-.085,-.90,0),(-.07,-.90,0),.11,RED,10);save('clock_bob')
    geo.face=face=plain
    # Wares adrift. About one unit across.
    box((0,.10,0),(.80,.56,.80),'b17a42')
    for s in(-1,1):
        box((0,.10+s*.24,0),(.86,.10,.86),'7e4f27')
        for q in(-1,1):box((s*.38,.10,q*.38),(.11,.58,.11),'7e4f27')
    for i in range(3):
        for j in range(3):fruit(((i-1)*.25,.44,(j-1)*.25),.16,['ffb52e','ff9a1f'][(i+j)%2])
    fruit((0,.64,0),.17,'ffb52e');save('ware_0')
    for a in np.arange(3)*tau/3: # melons lashed on a raft of bamboo
        d=v(.27*cos(a),.20,.27*sin(a));fruit(d,.30,'3d8f3a',.9)
        for q in range(2):w=d+v(.12*cos(q*2+a),.20,.12*sin(q*2+a));fruit(w,.10,'a8dc3c',.5)
    fruit((0,.52,0),.29,'e8402c',.85)
    for j in range(5):rod((-.52,-.04,-.36+.18*j),(.52,-.04,-.36+.18*j),.075,'d9b65a',6)
    save('ware_1')
    post(0,0,-.16,.20,.34,'c98a3e',10,.48);curve([v(.48*cos(a),.20,.48*sin(a)) for a in np.linspace(0,tau,11)],.05,'8a5a26',5)
    for a in np.arange(5)*tau/5:fruit((.26*cos(a),.30,.26*sin(a)),.17,'f0468a',1.,'7fd04a')
    fruit((0,.46,0),.18,'f0468a',1.,'7fd04a');save('ware_2')
    for i,(c,sq,leaf) in enumerate((('ffb52e',1.,None),('e8402c',.8,None),('f0468a',1.,'7fd04a'))):fruit((0,0,0),.24,c,sq,leaf);save('pulp_%d'%i)
if __name__=='__main__':parts()
