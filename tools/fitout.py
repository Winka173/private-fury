"""Everything fixed to a hull once the bare planks are done.
Guns stand evenly apart with clear deck between them. Shrouds land in the gaps on channels,
the lower ports sit between the upper guns, and every ship carries its own painted band."""
from math import sin,cos,pi,tau
import numpy as np
import geometry as geo
from geometry import box,rod,post,face,cable,curve,rgb
X,Y,Z=np.eye(3)
v=lambda *a:np.array(a,float)
IRON='30363d';ROPE='c9a873';SHOT='23282e';CANVAS='e9dfc6'
NAMES=['wood','eagle','rhino','hive','twins','fort','fish','iron','corsair','thunder','fire','ghost','demon','tide','turtle','admiral','emperor','saw','decoy','storm','tiger','qilin','phoenix','clock','market']
PAIRS=[1,1,1,1,1,3,1,2,2,1,2,1,2,2,3,2,3,1,2,2,2,2,2,2,1]   # same table as fury/loadout.gd
BASE={1:[-.35],2:[-.85,.75],3:[-.05,1.2,-1.3]}
OWN={'eagle':{1:[-.35],2:[-.55,1.0]},'fish':{1:[-1.2],2:[-1.2,1.3]},'iron':{1:[-.1],2:[-.25,1.15]},'decoy':{1:[-.1],2:[-.25,1.1]},'hive':{1:[-.35],2:[-.75,.8]}}
def table(name):return {**BASE,**OWN.get(name,{})}
def pairs(name,t):
    n=PAIRS[NAMES.index(name)];first=[5,3,2][n-1];return 1+int(t>=first)+int(n==3 and t>=4)
def stations(name,t):return table(name)[pairs(name,t)]
NOW=[-.35];MASTS=[]
BLOCK={'decoy':[(-2.1,-.9)],'hive':[(-3,-1.45)],'twins':[(-1.95,-1.1)],'turtle':[(-3,3)],'iron':[(-.05,.90)],'clock':[(-3,1.9)],'market':[(-3,3)]}
def begin(name,t):
    global NOW
    NOW=stations(name,t);MASTS.clear()
def stow(name,t,P):
    """Boat, hatch and cargo on the centreline, wherever the masts leave room."""
    import tier_hulls as T
    taken=[(m-.13,m+.13) for m in MASTS]+BLOCK.get(name,[]);want=(['boat'] if t>=3 else [])+['hatch','cargo','cargo']
    seen=0
    for k in want:
        r={'boat':.72,'hatch':.31,'cargo':.34}[k];spots=[x for x in np.arange(-1.95+r,1.75-r,.05) if all(x+r<a or x-r>b for a,b in taken)]
        if not spots:continue
        x=min(spots,key=lambda q:abs(q-(.1 if k!='cargo' else -1.2)));taken.append((x-r-.05,x+r+.05))
        if k=='boat':T.dinghy(x,P)
        elif k=='hatch':T.grate(x)
        else:cargo(name,x,P,seen);seen+=1
def cargo(name,x,P,n):
    y=.83
    kind={'corsair':'chest','emperor':'chest','admiral':'chest','fire':'keg','demon':'keg','rhino':'keg','hive':'keg','fish':'basket','saw':'basket','twins':'basket','decoy':'basket','tide':'basket','qilin':'chest','phoenix':'chest'}.get(name,'crate')
    if n:kind='sack'
    if kind=='chest':
        box((x,y+.13,0),(.40,.24,.30),'7a4321');rod((x-.20,y+.25,0),(x+.20,y+.25,0),.15,'8f5228',8)
        for q in(-.15,.15):box((x+q,y+.13,0),(.05,.26,.32),'e0a540');rod((x+q-.025,y+.25,0),(x+q+.025,y+.25,0),.158,'e0a540',8)
        box((x+.21,y+.22,0),(.03,.09,.08),'ffd76a')
    elif kind=='keg':
        c={'fire':'a8321a','demon':'5b2a78','hive':'ffc928'}.get(name,'8a5a2e')
        for a,b,h in((-.16,-.16,0),(-.16,.16,0),(.16,-.16,0),(.16,.16,0),(0,0,.27)):
            for lo,hi,w in((0,.08,.125),(.08,.20,.15),(.20,.28,.125)):post(x+a,b,y+h+lo,y+h+hi,w,c,8)
            post(x+a,b,y+h+.05,y+h+.075,.152,IRON,8);post(x+a,b,y+h+.21,y+h+.235,.145,IRON,8)
    elif kind=='basket':
        for a,b,c in((-.15,-.13,'c98a3e'),(.15,-.10,'b97a32'),(0,.17,'d49a4c')):
            post(x+a,b,y,y+.17,.10,c,8,.145);curve([v(x+a+.145*cos(q),y+.17,b+.145*sin(q)) for q in np.linspace(0,tau,9)],.02,'8a5a26',4)
            for j in range(5):q=j*1.257;p=v(x+a+.07*cos(q),y+.18,b+.07*sin(q));rod(p,p+v(.05*cos(q),.07,.05*sin(q)),.04,['8fc3cf','e58a5a','a8d6d0'][j%3],5,.01)
    elif kind=='sack':
        for a,b,h in((-.12,-.12,0),(.12,-.10,0),(0,.14,0),(0,-.02,.16)):
            p=v(x+a,y+h,b);rod(p,p+Y*.10,.13,'cdb58a',7,.15);rod(p+Y*.10,p+Y*.20,.15,'d8c297',7,.05);rod(p+Y*.20,p+Y*.25,.035,'b99c6b',5,.06)
    else:
        for a,b,h,q in((-.14,-.14,0,.27),(.15,-.12,0,.24),(0,.17,0,.28),(-.02,-.06,.27,.24)):
            box((x+a,y+h+q/2,b),(q,q,q),'b17a42')
            for d in(-1,1):box((x+a,y+h+q/2+d*q*.42,b),(q*1.06,q*.13,q*1.06),'7e4f27');box((x+a+d*q*.44,y+h+q/2,b),(q*.13,q*1.02,q*1.05),'8d5a2e')
    if kind in('crate','sack'):                                                 # net over the load
        for q in(-.2,0,.2):curve([v(x+q,y+.02,-.33),v(x+q*.8,y+.33,-.2),v(x+q*.6,y+.50,0),v(x+q*.8,y+.33,.2),v(x+q,y+.02,.33)],.012,ROPE,3)
def half(pts,x):return np.interp(x,[p[0] for p in pts],[p[1] for p in pts])
def sheer(pts,x):return np.interp(x,[p[0] for p in pts],[p[2] for p in pts])
def skin(pts,x,y,s,out=.012):
    """A point on the planking at height y, on side s. The ends rake in towards the keel."""
    w=np.interp(y/sheer(pts,x),[-.10,.10,.24,.38,.52,.66,.80,1.],[.62,.81,.91,.965,.995,1.01,1.02,1.022])
    rake=.13*(1-min(1.,y/sheer(pts,x)))*max(0.,min(1.,(abs(x)-1.7)/.6))
    return v(x*(1-rake),y,s*(half(pts,x)*w+out))
def poly(pts,s,c,q,out=.02):
    """Painted shape on the side. q is a list of (x,y)."""
    p=[skin(pts,x,y,s,out) for x,y in q]
    for a,b in zip(p[1:],p[2:]):face(c,p[0],a,b);face(c,p[0],b,a)
def disc(pts,s,c,x,y,r,n=7,out=.02,sq=1.):poly(pts,s,c,[(x+r*cos(a),y+r*sq*sin(a)) for a in np.arange(n)*tau/n],out)
def free(x,gap=.52):
    """Nearest place to x that is clear of every gun."""
    best=min((abs(q-x),q) for q in np.arange(-1.95,2.0,.05) if all(abs(q-g)>=gap for g in NOW));return best[1]
def shroud(x,h,pts,n=3):
    """Shrouds land outboard on a channel, never across a gun."""
    f=free(x-.12)
    for s in(-1,1):
        z=half(pts,f)+.10;box((f,.80,s*(z-.05)),(.46,.045,.15),'4a2e1b');ends=[]
        for k in range(n):
            q=f+(k-(n-1)/2)*.17;a=v(q,.98,s*z);b=v(x,h,s*.05);cable(a,b,0,.012,'2a2622',2);ends.append((a,b))
            for y in(.86,.98):rod((q,y,s*(z-.022)),(q,y,s*(z+.022)),.042,'1f1712',6)
            rod((q,.86,s*z),(q,.98,s*z),.012,ROPE,3);p=skin(pts,q,.50,s,.03);rod((q,.80,s*z),p,.013,IRON,4);rod(p-Z*s*.02,p+Z*s*.025,.032,IRON,5)
        for u in np.arange(.10,.72,.11):curve([a*(1-u)+b*u for a,b in ends],.008,ROPE,3)
def band(name,t,pts,P):
    """Each ship's own paint, readable across the water."""
    x0,x1=pts[0][0]+.25,pts[-1][0]-.35;n=int((x1-x0)/.42);W='f4ead2'
    for s in(-1,1):
        at=[x0+(x1-x0)*(i+.5)/n for i in range(n)]
        lo=min(1.,.82+.05*t)
        for i,x in enumerate(at):
            y=.47+.55*(sheer(pts,x)-.81)
            if name=='wood':
                if i%3==0:poly(pts,s,['c79a5e','7f6a4a','a9834f'][i//3%3],[(x-.2,y-.09),(x+.17,y-.08),(x+.18,y+.07),(x-.19,y+.08)]);[disc(pts,s,IRON,x+a,y+b,.017,5,.027) for a in(-.15,.13) for b in(-.05,.04)]
            elif name=='eagle':
                for k in(0,1):poly(pts,s,[W,'f2c14e'][k],[(x+.18-.13*k,y+.11),(x-.10-.13*k,y-.11),(x-.17-.13*k,y-.11),(x+.06-.13*k,y+.11)])
            elif name=='hive':
                for k in((0,.07),(.2,-.08)):disc(pts,s,'2a1a0c',x-.1+k[0],y+k[1],.115,6);disc(pts,s,'ffcf3a',x-.1+k[0],y+k[1],.075,6,.028)
            elif name=='twins':
                poly(pts,s,'dffff8',[(x-.19,y-.09),(x+.19,y-.09),(x,y+.10)]);poly(pts,s,'0f4d4d',[(x-.08,y-.06),(x+.08,y-.06),(x,y+.03)],.028)
            elif name=='fort':
                if t>=2:poly(pts,s,P[4],[(x-.13,y),(x,y-.12),(x+.13,y),(x,y+.12)]);poly(pts,s,P[3],[(x-.06,y),(x,y-.055),(x+.06,y),(x,y+.055)],.028)
            elif name=='fish':
                for r,c in((.17,'eafcff'),(.12,P[0] if i%2 else 'ff8f5a')):poly(pts,s,c,[(x+r*cos(a),y+.06-r*sin(a)*1.15) for a in np.linspace(0,pi,7)],.02 if r>.15 else .028)
            elif name=='corsair':
                poly(pts,s,'c23a2a',[(x-.2,y+.11),(x+.2,y+.11),(x,y-.13)])
            elif name=='thunder':poly(pts,s,'ffd94a',[(x-.21,y-.09),(x,y+.07),(x,y+.13),(x-.21,y-.03)]);poly(pts,s,'ffd94a',[(x,y+.07),(x+.21,y-.09),(x+.21,y-.03),(x,y+.13)])
            elif name=='fire':
                poly(pts,s,'ff8a1c',[(x-.2,y-.16),(x+.2,y-.16),(x+.05,y),(x-.16,y+.16)]);poly(pts,s,'ffd24a',[(x-.11,y-.16),(x+.11,y-.16),(x-.08,y+.04)],.028)
            elif name=='ghost':
                if i%2:disc(pts,s,'0c1413',x,y,.13,7,.02,.8);disc(pts,s,'7dffc4',x,y-.01,.05,6,.03)
                else:poly(pts,s,'56706a',[(x-.2,y-.05),(x+.1,y-.12),(x+.2,y+.03),(x-.05,y+.09)])
            elif name=='demon':poly(pts,s,'ff4fae',[(x-.19,y),(x,y-.09),(x+.19,y),(x,y+.09)]);poly(pts,s,'1c0a2a',[(x-.03,y),(x,y-.09),(x+.03,y),(x,y+.09)],.03)
            elif name=='turtle':disc(pts,s,'c8d86a',x,y,.155,6);disc(pts,s,'4f8a3a',x,y,.11,6,.028)
            elif name=='emperor':
                for r,c in((.16,'ffcf4a'),(.10,'b3231b'),(.05,'ffcf4a')):disc(pts,s,c,x,y,r,8,.02+(.16-r)*.12)
            elif name=='saw':
                poly(pts,s,'2b3f4a',[(x-.17,y+.12),(x+.17,y+.12),(x+.06,y-.12)])
            elif name=='decoy':
                poly(pts,s,['e8c878','a3402c','8a9a5a'][i%3],[(x-.18,y-.1),(x+.18,y-.1),(x+.18,y+.1),(x-.18,y+.1)]);poly(pts,s,'6f4a22',[(x-.02,y-.1),(x+.02,y-.1),(x+.02,y+.1),(x-.02,y+.1)],.028)
            elif name=='storm':
                for a in range(5):
                    q=lambda k,r:(x+r*cos(k*.95),y+r*sin(k*.95))
                    poly(pts,s,'4fe3f2',[q(a,.05+.024*a),q(a,.09+.024*a),q(a+1,.114+.024*a),q(a+1,.074+.024*a)])
            elif name=='tiger':                                                # stripes from rail to waterline, tapering down
                h=sheer(pts,x);d=.05*(1 if i%2 else -1)
                poly(pts,s,'1b1a20',[(x-.11,h*.99),(x+.09,h*.99),(x+.05+d,h*.55),(x-.02-d,h*.12),(x-.07+d,h*.55)],.022)
            elif name=='qilin':                                                # gold scales in two rows
                for r,c,o in((.17,'f6be3c',.02),(.125,['17a673','2fc48c'][i%2],.028)):poly(pts,s,c,[(x+r*cos(a),y+.06-r*sin(a)*1.1) for a in np.linspace(0,pi,7)],o)
                poly(pts,s,'f6be3c',[(x+.21+.07*cos(a),y-.12+.07*sin(a)) for a in np.arange(6)*tau/6])
            elif name=='phoenix':                                              # licking flames, red over the gold
                poly(pts,s,'c4141f',[(x-.21,y+.15),(x+.21,y+.15),(x+.02,y+.02),(x-.20,y-.17)]);poly(pts,s,'ffe9a8',[(x-.13,y+.15),(x+.13,y+.15),(x-.11,y-.05)],.028)
            elif name=='clock':                                                # a row of little gears
                poly(pts,s,'f2c25a',[(x+r*cos(a),y+r*sin(a)) for a,r in [(tau*(j+d)/8,.155 if d in(.15,.35) else .115) for j in range(8) for d in(0.,.15,.35,.5)]]);disc(pts,s,'3a2420',x,y,.055,8,.03)
            elif name=='market':                                               # bunting: pennants in every colour
                poly(pts,s,['e8402c','ffc22e','19a89f','f0468a','fff1cf'][i%5],[(x-.19,y+.12),(x+.19,y+.12),(x,y-.13)])
            elif name=='admiral':
                # Painted ports on a white band, the look of a ship of the line.
                poly(pts,s,'151d2b',[(x-.09,y-.075),(x+.09,y-.075),(x+.09,y+.075),(x-.09,y+.075)],.045)
def side(name,t,pts,P):
    """Hull sides: wales, treenails, scuppers, steps, lower ports, anchor, quarter windows."""
    plank,dark,deck,accent,bnd,_,trim=P
    xa,xb=pts[0][0]+.04,pts[-1][0]-.06
    line=lambda s,k,out,a=xa,b=xb:[skin(pts,x,k*sheer(pts,x),s,out) for x in np.linspace(a,b,16)]
    thin=max(q[1] for q in pts)<.45
    band(name,t,pts,P)
    for s in(-1,1):
        curve(line(s,.27,.012),.036,dark,5)                                   # wale at the waterline
        if t>=2:curve(line(s,.79,.012),.030,trim if t>=4 else plank,5)          # rubbing strake
        if t>=4:curve(line(s,.36,.010),.018,trim,4)
        for i,x in enumerate(np.arange(xa+.12,xb-.1,.21)):                       # treenails
            disc(pts,s,dark,x,(.17 if i%2 else .22)*sheer(pts,x),.014,4,.02)
        for x in np.arange(-1.7,1.9,.62):                                        # scuppers and their stains
            y=.90*sheer(pts,x);poly(pts,s,'140e0a',[(x-.05,y-.02),(x+.05,y-.02),(x+.05,y+.02),(x-.05,y+.02)],.03)
            poly(pts,s,rgb(dark)*.8,[(x-.02,y-.13),(x+.02,y-.13),(x+.035,y-.02),(x-.035,y-.02)],.016)
        if thin:continue
        # Skids under each gun protect the planks.
        for g in NOW:
            for d in(-.17,.17):curve([skin(pts,g+d,y,s,.03) for y in(.38,.60,.80)],.026,dark,4)
            for d in(-.25,.25):p=skin(pts,g+d,.80,s,-.05);rod(p,p+Y*.30,.040,dark,5);rod(p+Y*.29,p+Y*.34,.055,trim if t>2 else plank,6)
        # Lower ports only on the bigger rates, between the upper guns.
        if t>=3 and name not in('saw','iron','turtle','fish','decoy','admiral'):
            spots=[q for q in np.arange(-1.6,1.75,.1) if all(abs(q-g)>=.45 for g in NOW)];use=[]
            for q in spots:
                if not use or q-use[-1]>=.62:use.append(q)
            for x in use:
                for hw,hh,c,o in((.15,.115,dark,.03),(.115,.085,'110d0c',.038)):poly(pts,s,c,[(x-hw,.42-hh),(x+hw,.42-hh),(x+hw,.42+hh),(x-hw,.42+hh)],o)
                if t>=4:
                    a=skin(pts,x,.42,s,.0);rod(a,a+Z*s*.16,.055,'3b4249',7,.048);rod(a+Z*s*.14,a+Z*s*.18,.062,'59626b',7)
                p=[skin(pts,x+d,.53,s,.03) for d in(-.13,.13)];o=v(0,.13,s*.15);face(accent,p[0],p[1],p[1]+o,p[0]+o);face('a5342a',p[0]+o,p[1]+o,p[1],p[0])
        # Boarding steps amidships.
        f=free(.0,.34)
        for k in range(3):p=skin(pts,f,.30+.17*k,s,.03);box(p,(.24,.035,.07),deck)
        # Anchor hung from the cathead, with its cable to the hawse.
        ax=pts[-1][0]-.62;top=sheer(pts,ax);z=half(pts,ax);g=.75+.06*t
        a=v(ax,top+.10,s*(z-.12));b=v(ax+.04,top+.13,s*(z+.24));rod(a,b,.045,dark,5);rod(b-Y*.05,b+Y*.05,.055,trim,6)
        r=b-Y*.10;f2=r-Y*.40*g;rod(b,r,.013,ROPE,4);rod(r,f2,.030,IRON,6);rod(r-Y*.07-X*.15*g,r-Y*.07+X*.15*g,.030,'6b4526',5)
        curve([f2+v(.21*g*cos(q),.07*g+.12*g*sin(q)-.02,0) for q in np.linspace(pi,tau,8)],.030,IRON,5)
        for d in(-1,1):rod(f2+v(d*.21*g,.03*g,0),f2+v(d*.17*g,.13*g,0),.05*g,IRON,4,.01)
        hx=pts[-1][0]-.30;h=skin(pts,hx,.72*sheer(pts,hx),s,.02);disc(pts,s,'140e0a',hx,h[1],.05,7,.03);cable(h,r,.10,.016,ROPE,5)
        # Quarter windows and carving say how grand the ship has become.
        if t>=3:
            for j in range(min(3,t-1)):
                x=pts[0][0]+.27+.27*j;y=sheer(pts,x)-.20
                for hw,hh,c,o in((.115,.115,trim,.03),(.085,.085,'ffcf73',.04),(.012,.085,dark,.046)):poly(pts,s,c,[(x-hw,y-hh),(x+hw,y-hh),(x+hw,y+hh*.8),(x,y+hh*1.15),(x-hw,y+hh*.8)],o)
        if t>=5:
            q=[skin(pts,pts[0][0]+.95+.10*k-.02*k,sheer(pts,pts[0][0]+.95)-.2+.07*sin(k*1.1),s,.04) for k in range(7)];curve(q,.026,trim,5)
        if t<=2:                                                                # rope fenders on working boats
            for x in(free(1.35,.36),free(-1.55,.36)):
                p=skin(pts,x,.52,s,.07);rod(p+Y*.12,p-Y*.12,.062,ROPE,7,.05);rod(p+Y*.12,p+Y*.36-Z*s*.05,.012,'8b6b41',3)
def shot_rack(x,z,s):
    box((x,.86,z),(.10,.05,.34),'6b4526')
def goods(name,t,pts,P):
    """Working gear on deck. Everything sits by the bulwark or on the centreline, clear of the guns."""
    if name=='turtle':return
    plank,dark,deck,accent,_,_,trim=P;fl=.845
    for s in(-1,1):
        for g in NOW:
            for d,c in((.40,'shot'),(-.40,'tub')):
                x=g+d
                if any(abs(x-q)<.36 for q in NOW) or abs(x)>1.85:continue
                z=s*(half(pts,x)-.13)
                if c=='shot':
                    box((x,fl+.03,z),(.22,.05,.15),'6b4526')
                    for k in((-.06,-.03,.075),(.06,-.03,.075),(0,.035,.075),(0,0,.15)):
                        p=v(x+k[0],fl+k[2]+.02,z+k[1]);rod(p-Y*.045,p,.030,SHOT,6,.052);rod(p,p+Y*.045,.052,'39414a',6,.02)
                else:
                    post(x,z,fl,fl+.13,.065,'8a5a2e',7,.08);post(x,z,fl+.05,fl+.075,.082,IRON,7);rod((x-.02,fl+.10,z),(x+.10,fl+.34,z+.02*s),.014,'d8b98a',4);rod((x+.09,fl+.31,z+.02*s),(x+.12,fl+.38,z+.02*s),.04,CANVAS,5)
        # Hammocks rolled along the rail, a coil on every free pin.
        x=-1.7
        while x<1.75:
            if all(abs(x-g)>.40 for g in NOW):
                y=sheer(pts,x)+[.09,.13,.18,.20,.22][t-1];z=half(pts,x)*1.01*s
                if t>=3:rod((x-.075,y+.055,z),(x+.075,y+.055,z),.062,[CANVAS,'d9cdb0'][int(x*10)%2],7);rod((x-.012,y+.055,z),(x+.012,y+.055,z),.068,'8b6b41',7)
                elif int(round((x+1.7)/.17))%3==0:curve([v(x+.055*cos(a),y-.09+.08*sin(a),z-s*.045) for a in np.linspace(0,tau,8)],.018,ROPE,4)
            x+=.17
    if name in('twins','iron','decoy'):return
    # Windlass or capstan ahead of the mast, bitts at the bow.
    wx=pts[-1][0]-1.05;w=half(pts,wx)*.55;y=max(fl,sheer(pts,wx))
    if t<4:
        for s in(-1,1):box((wx,y+.12,s*w),(.10,.26,.07),dark)
        rod((wx,y+.17,-w),(wx,y+.17,w),.062,'8a5a2e',8)
        for z in(-.5,0,.5):rod((wx,y+.17,z*w*1.2),(wx+.13,y+.33,z*w*1.2),.016,'d8b98a',4)
        for k in(-1,0,1):curve([v(wx+.075*cos(a),y+.17+.075*sin(a),.05*k) for a in np.linspace(0,tau,9)],.018,ROPE,4)
    if t>=3:                                                                     # the ship's bell
        bx=wx-.42
        for s in(-1,1):rod((bx,fl,.15*s),(bx,fl+.42,.15*s),.024,dark,5)
        rod((bx,fl+.42,-.19),(bx,fl+.42,.19),.028,trim,5);rod((bx,fl+.40,0),(bx,fl+.25,0),.035,'f2bf4f',8,.075)

def rudder(tail,top,P):
    """A real blade hung on the sternpost, following the rake of the stern."""
    a,b,c,d=v(tail+.03,top-.10,0),v(tail-.13,top-.12,0),v(tail*.87-.22,-.12,0),v(tail*.87+.06,-.12,0)
    for s in(-1,1):
        o=Z*.04*s;face(P[1],*[q+o for q in(a,b,c,d)]);face(P[1],*[q+o for q in(d,c,b,a)])
    face(P[0],b-Z*.04,b+Z*.04,c+Z*.04,c-Z*.04);face(P[0],b+Z*.04,b-Z*.04,c-Z*.04,c+Z*.04)
    for u in(.2,.6):
        p=a*(1-u)+d*u;q=b*(1-u)+c*u;rod(p+X*.05,q-X*.01,.05,IRON,5)
