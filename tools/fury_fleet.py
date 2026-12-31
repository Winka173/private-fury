"""Bake the 20 playable ships and their incremental tier fittings.
Coordinates are local X bow, Y up, Z beam. Keep the centre gun deck registered
to battery.gd. Each plan specifies hull stations, rig, topside and figurehead.
Run this file, then game/bake.gd -- fury_ship and tools/fury_icons.gd.
"""
from math import sin, cos, pi, tau
import numpy as np
import geometry as geo
from fury_finish import finish, HOUSE
from geometry import v, at, box, rod, post, face, cable, banner, curve, save, R, rgb, X, Y, Z
from fleet import plank_hull, gallery, square_rig, jib

G, H, O, I, S = 'e9a544','ffe286','562d22','241f2c','afcbd7'
# Transom length, bow length, transom beam, bow beam, raised stem.
# The stations are scaled *outside* the broadside gun and archer positions.
PLANS = [
 ("skiff","884a2a","f2d6a0",(.77,.80,.75,.80,-.16),[(0,3.12,1.03,1,"lug")]),
 ("eagle","155382","fff4d0",(.91,1.16,.80,.70,.06),[(-1.25,4.10,1.33,1,"lateen"),(.68,5.13,1.76,1,"lateen")]),
 ("rhino","7f3920","ffc978",(.9,.85,1.06,1.39,-.14),[(-.85,3.57,1.72,2,"bull")]),
 ("hive","9a4a20","ffce42",(.99,.87,1.16,1.07,.12),[(-1.44,3.74,1.,1,"honey"),(.55,4.85,1.52,1,"honey")]),
 ("twins","0e676b","adfff0",(1.,1.1,1.,.93,.25),[(-.48,4.51,1.27,1,"crab")]),
 ("fort","163465","f0ead0",(1.13,.96,1.33,1.32,.16),[(-.95,4.63,1.12,2,"square"),(1.05,4.63,1.12,2,"square")]),
 ("fish","1a96ba","c6fffc",(.77,1.11,.63,.68,.25),[(.02,4.92,1.86,1,"kite")]),
 ("iron","344256","96d1cb",(1.,1.,1.23,1.12,-.16),[(.32,3.87,1.49,2,"steel")]),
 ("corsair","5f181f","423645",(1.04,1.03,1.22,.79,.29),[(-1.42,4.12,1.,2,"torn"),(.37,5.12,1.55,2,"torn")]),
 ("thunder","222477","c9ddff",(.94,1.03,.83,.74,.38),[(-1.5,3.54,.88,1,"bolt"),(.25,5.29,1.58,3,"bolt")]),
 ("fire","a02d11","ffa336",(1.09,.87,.94,1.04,.28),[(-1.55,4.98,1.12,1,"fin"),(-.04,4.4,1.,1,"fin"),(1.37,3.56,.88,1,"fin")]),
 ("ghost","137278","a5f2e7",(1.12,.97,.84,.82,.53),[(-1.68,4.39,.88,1,"rag"),(-.12,5.15,1.23,2,"rag"),(1.34,3.56,.74,1,"rag")]),
 ("demon","662283","df9dec",(.79,.86,.84,1.2,.13),[(-1.,4.91,1.51,1,"crescent"),(.88,3.94,1.14,1,"crescent")]),
 ("tide","17447c","95e8ff",(1.19,1.13,.76,.88,.2),[(-.3,4.68,1.73,1,"shell")]),
 ("turtle","33684b","a6ca65",(.83,.79,1.21,1.45,.03),[(1.25,3.23,.78,1,"lug")]),
 ("admiral","154474","fff2c8",(1.18,1.09,1.14,.87,.06),[(-1.96,4.21,.88,2,"square"),(-.5,5.38,1.17,3,"square"),(1.,4.5,1.02,2,"square"),(2.21,3.28,.71,1,"square")]),
 ("emperor","a32617","ed4227",(1.09,.95,1.19,1.04,.3),[(-1.64,4.35,.93,1,"junk"),(-.03,5.13,1.22,1,"junk"),(1.59,3.92,.95,1,"junk")]),
 ("saw","1c5976","cbf5fa",(.94,.79,.67,.66,-.27),[(-.7,4.44,1.68,1,"knife")]),
 ("decoy","80432c","e7b76a",(.81,.9,1.2,1.21,.01),[(.06,4.1,1.36,1,"patch")]),
 ("storm","3d2882","c0aefb",(.95,.94,.77,.78,.57),[(0,5.26,1.44,3,"spiral")]),
]

def station(p,form):
    x,y,z=p
    stern,bow,back,front,rise=form
    aft=max(0.,-x-1.)
    fore=max(0.,x-1.)
    a,b=min(1.,aft/1.6),min(1.,fore/1.6)
    return v(x-(stern-1)*aft+(bow-1)*fore,y+rise*b*b*min(1,y),z*(1+a*(back-1)+b*(front-1)))

def hull(style,edge,form):
    if style=="twins":
        for side in [-1,1]:
            with at((0,0,side*.76),s=v(1.,1.,.39)):
                plank_hull(edge,"galley",False)
        for x in [-1.68,-.1,1.49]:
            box((x,.67,0),(.22,.18,2.14),O)
        box((0,.79,0),(3.74,.14,1.44),O)
        for j in range(17):box(((j-8)*.216,.86,0),(.205,.04,1.2),"b27244")
        return
    plank_hull(edge,"galley" if style in ["skiff","fish","tide","saw"] else "frigate",False)
    cloud=np.asarray(geo.points)
    x,y,z=cloud.T
    aft,fore=np.maximum(0.,-x-1.),np.maximum(0.,x-1.)
    a,b=np.minimum(1.,aft/1.6),np.minimum(1.,fore/1.6)
    x+=-(form[0]-1)*aft+(form[1]-1)*fore
    y+=form[4]*b*b*np.minimum(1.,y)
    z*=1+a*(form[2]-1)+b*(form[3]-1)
    geo.points[:]=list(cloud)

def sheet(x,top,bottom,w,kind,j,side=0):
    # Wind-filled sail. The same surface drives its seams, spars and embroidery.
    def point(u,t):
        z=u*w*(.87+.13*t)
        y=top-(top-bottom)*t+.14*t*(1-u*u)
        dx=.58*z+.08+.31*sin(t*pi)*(1-.54*u*u)
        if kind in ("lateen","knife"):
            z=u*w*.55*t
            dx=-w*.9*(1-t)+u*w*t+.22*sin(pi*t)+.18
            y+=.4*u*t
        elif kind=="crab":
            z=side*(.76+(u+1)*.5*w*(1-t*.83))
            dx=.86*u+.23*sin(t*pi)
            y+=u*.3
        elif kind=="honey":
            z*=1.12-.62*abs(2*t-1)
            dx=.57*z+.39*sin(pi*t)
        elif kind=="kite":
            z=u*w*(1.-abs(t-.42)*1.64)
            dx=.47*z+.41*sin(pi*t)
        elif kind=="crescent":
            z*=1.15-.7*t
            y+=abs(u)**2*(.66-.11*t)-.47
        elif kind=="bull":
            z*=1.21-.32*t
            y+=.28*u*u-.16
        elif kind=="shell":
            z*=1.19-.83*t
            y+=(1-t)*(.19*cos(4*pi*u)-.37*u*u)
        elif kind=="fin":
            z*=.29+.72*t
            dx=.59*z-.72*(1-t)+.35*sin(t*pi)
            y+=.48*u*(1-t)
        elif kind=="bolt":
            dx+=.55*(1-t)-.16*j
            y+=.88*u-.25*(1-abs(u))
        elif kind=="junk":
            z*=.85+.21*sin(pi*t)
            y+=.69*u*(1-t)
            dx=.72*z+.32*sin(pi*t)-.35*(1-t)
        elif kind=="spiral":
            a=1.18*t+j*1.29
            dx=.23+cos(a)*w*u
            z=sin(a)*w*u+.11*sin(pi*t)
            y+=.3*u
        elif kind in ("torn","rag"):
            y+=t**4*(.45 if kind=="torn" else 1.15)*(.6+.52*cos(8*pi*u))
            if kind=="rag":dx-=.4*(1-t)
        elif kind=="lug":y+=.31*u*(1.-t)
        dx+=.032*cos(8*pi*u)*sin(pi*t)
        y+=.037*cos(8*pi*u)*t*t
        return v(x+dx,y,z)
    return point

def rig(plan,cloth,edge,tip,side=0):
    x,h,w,n,k=plan
    if k=="square":
        square_rig(x,h,w,n,cloth,edge,x<-1.7,tip)
        return
    z=side*.76
    post(x,z,.84,h+.31,.086,O,9,.03)
    for sign in [-1,1]:
        cable((x,h-.46,z),(x-.46,.91,sign*.93 if not side else z+.34*sign),.07)
    for y in [1.12,h-.32,h+.17]:post(x,z,y,y+.08,.088,G,7)
    if k!="patch":banner(v(x,h+.29,z),.74,.21,edge,H)
    for j in range(n):
        span=(h-(1.55 if x>-1.5 else 2.04))/n
        p=sheet(x,h-span*j,h-span*(j+.95),w*(.8+.2*j if n>1 and k!="spiral" else 1.),k,j,side)
        grid=[[p(i/8-1,t/10) for i in range(17)] for t in range(11)]
        for m in range(10):
            for a in range(16):
                if k=="rag" and ((a+3*j)%5==0 and m>=6 or a in (3,11) and m in (3,4)):continue
                color=rgb(cloth)*(.89+.1*sin(m*.33)+.045*(a%2))
                if k=="patch" and (a//4+m//4)%2:color=rgb("a66a36")
                if k=="honey" and m in (2,6):color=rgb("bc6514")
                if k=="steel" and a%3==0:color=rgb("506679")
                if k=="bolt" and a in [m//2+3,m//2+4]:color=rgb("ffdc56")
                if k=="shell" and a%4==0:color=rgb("3588bd")
                if m in (0,9) or a in (0,15):color=rgb(edge)*(.84+.16*(a%2))
                if m==8 and k!="rag":color=rgb(G)
                face(color,grid[m][a],grid[m+1][a],grid[m+1][a+1],grid[m][a+1],wind=19)
        if k in ("lateen","knife","kite","fin"):
            rod(p(0,0),p(1,1),.039,O)
            rod(p(0,0),p(-1,1),.039,G)
            if k!="kite":cable((x,h,z),p(0,0))
        else:
            curve(grid[0],.043,O)
            for a in [0,-1]:cable(grid[0][a],(x,h+.24,z),.07)
        if k in ("junk","steel","fin","honey"):
            for m in [2,4,6,8]:curve(grid[m],.022,I)
        if k in ("rag","torn"):
            for a in [0,8,16]:cable(grid[-1][a],(x-.3,.97,grid[-1][a][2]*.6),.06)
        if k=="torn" and j==1 and tip:
            # Ivory skull and crossed spars, placed on the billowed cloth.
            for s in [-1,1]:
                def q(u,t):return p(u,t)+X*s*.06
                for a in [-1,1]:
                    rod(q(a*.38,.13),q(-a*.38,.71),.044,H)
                for a in range(10):
                    b,c=a*tau/10,(a+1)*tau/10
                    face("fff3cd",q(0,.35),q(.26*cos(b),.35+.24*sin(b)),q(.26*cos(c),.35+.24*sin(c)))
                for a in [-1,1]:
                    rod(q(.12*a,.36),q(.12*a,.36)+.04*X*s,.077,I,7)

def roof(cx,y,r,edge,levels):
    for i in range(levels):
        a=r-.15*i
        box((cx,y+.19,0),(a*1.18,.42,1.56*a),edge)
        for side in [-1,1]:
            for j in [-1,0,1]:box((cx+j*.29*a,y+.18,side*.79*a),(.17,.23,.025),H)
        for side in [-1,1]:
            p=v(cx-.85*a,y+.43,side*a)
            q=v(cx+.85*a,y+.43,side*a)
            face(edge,p,q,(cx+.48*a,y+.69,0),(cx-.48*a,y+.69,0))
            curve([p+Y*.12,p+.21*X,q-.21*X,q+Y*.12],.045,G)
        y+=.65

def horns(style,side,x,y):
    a=v(x,y,side*.28)
    for i in range(9):
        b=a+v(.179-.017*i,-.098+.068*i,side*(.2-.04*i))
        rod(a,b,.215-.021*i,G if i%3==0 else ('efdbba' if style=='demon' else 'a34422'),7,max(.012,.194-.021*i))
        a=b

def dragon(p,scale,edge):
    with at(p,s=scale):
        rod((-.68,-.58,0),(.05,.13,0),.26,edge,9,.3)
        # Carved cheekbones, flared nostrils, antler forks and a long moustache.
        rod((-.30,.12,0),(.224,.17,0),.397,edge,9,.275)
        rod((.12,.045,0),(.60,.054,0),.159,"821828",8,.114)
        for side in [-1,1]:
            rod((-.1,.26,side*.18),(-.57,.88,side*.47),.097,H,7,.012)
            def cheek(x,y,z):return v(x,y,z*side)
            rod(cheek(-.35,.57,.33),cheek(-.71,.64,.45),.065,G,6,.011)
            rod(cheek(-.21,.33,.27),cheek(.166,.34,.312),.11,"8d3419",7,.057)
            rod(cheek(.04,.24,.24),cheek(.039,.237,.413),.134,"391e26",9,.088)
            rod(cheek(.039,.237,.413),cheek(.065,.24,.439),.075,"80ffd4",8,.054)
            rod(cheek(.063,.24,.439),cheek(.069,.24,.453),.032,I)
            rod(cheek(.39,.24,.14),cheek(.69,.27,.125),.103,edge,7,.087)
            rod(cheek(.69,.27,.125),cheek(.71,.279,.125),.056,I,7)
            curve([cheek(.49,.16,.123),cheek(.67,.26,.25),cheek(.58,.39,.42),
                   cheek(.33,.45,.51),cheek(-.07,.48,.55),cheek(-.29,.67,.51)],.026,H)
            for j in range(4):
                rod((-.25,.26-j*.114,side*.19),(-.55,.54-j*.18,side*.63),.13,("b02a1c" if j%2 else H),6,.012)
                post(.28+.105*j,side*.145,-.036,.139,.014,"fff2d8",5,.046)
        rod((.07,.15,0),(.71,.22,0),.22,G,7,.154)
        rod((0,-.02,0),(.61,-.115,0),.16,edge,7,.094)
        for j in range(5):
            a=v(.45-.095*j,-.10,0)
            rod(a,a+v(-.115,-.22-.088*sin(j*pi/4),0),.067,"bc2c16",5,.007)

def fittings(style,edge,form):
    stern=station((-3.,1.27,0),form)[0]
    nose,y,_=station((3.19,1.31,0),form)
    if style in ("eagle","corsair","admiral","ghost","fire"):
        with at((stern+2.98,0,0)):gallery(edge,False)
    if style=="fort":
        for x,level,w in [(stern+.55,1.96,1.04),(2.32,1.5,.71)]:
            box((x,level-.5,0),(1.23,1.,w*2),edge)
            for a in [level-.44,level-.04]:box((x,a,0),(1.31,.088,w*2+.14),G)
            for s in [-1,1]:
                for j in range(4):
                    box((x-.46+j*.31,level+.098,s*w),(.185,.2,.13),"f6d298")
                    box((x-.46+j*.31,level-.22,s*w),(.163,.19,.1),I)
                for j in [-1,1]:
                    post(x+j*.52,s*w,.75,level+.34,.22,edge,8)
                    post(x+j*.52,s*w,level+.3,level+.46,.245,G,8)
                    post(x+j*.52,s*w,level+.46,level+.48,.178,I,8)
                    # Castellated lookout, granite courses and splayed arrow slits.
                    for k in range(6):
                        ang=k*tau/6
                        post(x+j*.52+.186*cos(ang),s*w+.186*sin(ang),level+.46,level+.568,.054,"ffe2a7",5)
                    for a in [-.39,-.06,.245]:
                        post(x+j*.52,s*w,level+a,level+a+.029,.231,"33507b",8)
                    post(x+j*.52,s*w,level-.28,level-.23,.234,G,8)
                    box((x+j*.52,level+.08,s*(w+.216)),(.089,.294,.03),I)
                    box((x+j*.52,level+.08,s*(w+.235)),(.043,.203,.02),H)
        banner(v(stern+.52,3.02,0),1.,.47,edge,H)
        post(stern+.52,0,1.95,3.06,.053,G)
    if style=="rhino":
        rod((nose-.79,.66,0),(nose+1.34,1.05,0),.411,S,9,.01)
        for i in range(5):
            a=nose-.24+.23*i
            rod((a,.79+i*.043,0),(a+.085,.81+i*.043,0),.35-i*.051,G,8)
        for j in range(4):
            post(stern+.54,0,1.23+.14*j,1.39+.14*j,.79-j*.07,I if j%2 else edge,8)
    if style=="iron":
        roof(-2.38,1.18,.89,I,1)
        for x in [-1.95,-1.46]:
            post(x,0,1.27,2.7,.156,I)
            for h in [2.29,2.52,2.7]:post(x,0,h,h+.076,.182,G)
    if style=="emperor":roof(stern+.57,1.24,.94,edge,2)
    if style=="admiral":roof(stern+.49,1.77,.82,edge,1)
    if style=="fire":dragon((nose+.43,y+.47,0),1.16,edge)
    if style=="decoy":
        # Woven cabin with a pitched straw awning and a straw hat on the yard.
        box((-1.96,1.31,0),(1.21,.77,1.37),O)
        for s in [-1,1]:
            for j in range(17):
                x=-2.68+.084*j
                rod((x,2.15,0),(x,1.55,s*(.91+.068*cos(j*2))),.069,R.choice([H,"c6863e","996036"]),5)
        post(.06,0,4.27,4.34,.65,O,14)
        post(.06,0,4.34,4.65,.46,G,14,.25)
        for i in range(6):
            x=-2.45+.14*i
            post(x,0,1.65,2.33,.07,G)
    if style=="turtle":
        # A dome of individual overlapping scutes with a continuous brass rim.
        def shell(a,t):return v(-.98+1.69*cos(a)*sin(t),1.23+1.48*cos(t),1.13*sin(a)*sin(t))
        for i in range(14):
            a,b=i*tau/14,(i+1)*tau/14
            rod(shell(a,pi/2),shell(a,pi/2)-Y*.41,.051,O)
            for j in range(4):
                l,u=j*pi/8,(j+1)*pi/8
                face(["435533","719541","52744d"][(i+j)%3],shell(a,l),shell(a,u),shell(b,u),shell(b,l))
                rod(shell(a,u),shell(b,u),.045 if j==3 else .022,G,5)
                rod(shell(a,l),shell(a,u),.026,"cb983e",5)
        rod((nose-.48,.9,0),(nose+.52,1.,0),.28,edge,8,.36)
        for s in [-1,1]:rod((nose+.34,1.08,.24*s),(nose+.4,1.08,.35*s),.074,H)
    if style=="saw":
        rod((nose-.22,.54,0),(nose+1.65,.85,0),.228,S,6,.012)
    if style=="tide":
        rod((nose-.7,1.,0),(nose+1.,1.58,0),.063,H)
        for s in [-1,1]:
            curve([v(nose,1.3,0),v(nose+.19,1.38,s*.39),v(nose+.78,1.53,s*.39)],.052,G)
    if style=="storm":
        for j in range(3):
            a=j*tau/3
            curve([v(nose-.42+.47*cos(a+u*3),1.04+u*.85,.42*sin(a+u*3)) for u in np.linspace(0,1,11)],.058,G)
    for s in [-1,1]:
        if style=="emperor":dragon((nose+.21,y+.26,s*.46),.79,G)
        if style=="demon":horns(style,s,nose-.21,y-.29)
        if style=="twins":
            rod((2.68,.82,.76*s),(3.63,1.41,.76*s),.14,G,7,.028)
            rod((-2.7,.9,.76*s),(-3.32,1.8,.76*s),.15,edge,7,.024)
        if style=="iron":
            center=v(-1.94,.82,s*1.12)
            rod(center-.27*s*Z,center+.22*s*Z,.67,O,14)
            rod(center+.23*s*Z,center+.33*s*Z,.57,I,14)
            for j in range(12):
                a=tau*j/12
                p=center+v(.72*cos(a),.72*sin(a),s*.34)
                rod(center+.35*s*Z,p,.051,G,5)
                box(p-Z*s*.2,(.135,.13,.5),S)
            rod(center+.35*s*Z,center+.43*s*Z,.17,G,8)
        if style=="hive":
            for j in range(3):
                x=stern+.24+.42*(j%2)
                z=s*(.63 if j<2 else 1.07)
                for k in range(5):
                    post(x,z,1.08+k*.21,1.3+k*.21,[.27,.38,.39,.33,.14][k],[O,G,edge,H,O][k],6)
            rod((stern+.63,1.19,s*.58),(stern-.36,.18,s*1.24),.18,edge,7)
        if style=="saw":
            for j in range(7):
                a=v(nose+.21*j,.59+.035*j,.08*s)
                face(S,a,a+.17*X,a+v(.14,.02,s*(.38-.041*j)))
                rod(a,a+v(.14,.02,s*(.38-.041*j)),.038,G,5,.01)
        if style in ("eagle","fish","saw","thunder","turtle"):
            for j in range(6):
                x=(nose-.5 if style in ("eagle","thunder") else -1.08)-.18*j
                src=v(x,.78,s*(.54+.048*j))
                delta={"eagle":(-.69,.64,.54),"fish":(-.22,.43,1.42),"saw":(-.61,.82,.56),
                       "thunder":(-.69,.76,.72),"turtle":(.18,-.47,1.11)}[style]
                end=src+v(delta[0]-.14*j,delta[1]+.08*j,s*delta[2]*(1-.063*j))
                face(G if j%2 else S,src,src-.32*X,end-.26*X,end)
                rod(src,end,.067,edge,6,.011)
        if style=="tide":
            for j in range(9):
                start=v(-1.48+j*.354,.61,s*.87)
                end=start+v(-.82,-.46,1.12*s)
                rod(start,end,.034,O,5,wind=243)
                rod(.23*start+.77*end,end,.08,H,5,.055,wind=243)
        if style in ("ghost","corsair"):
            for j in range(5):
                p=v(nose-.17*j,y-.54,s*(.24+.1*j))
                rod(p,p+v(.37,.38+.085*j,.27*s),.074,H if style=="corsair" else "8effdf",6,.01)
        if style in ("rhino","iron","fort","fire"):
            for j in range(9):
                x=-1.64+.41*j
                a=station((x,.51,s*(1.07-.034*x*x)),form)
                rod(a-Z*s*.09,a+Z*s*.08,.214,S if style=="iron" else G,8)
                rod(a+Z*s*.08,a+Z*s*.12,.155,edge,8)

def tiers(i,plan):
    style,edge,cloth,form,masts=plan
    stern=station((-2.7,1.27,0),form)[0]
    nose,y,_=station((3.13,1.18,0),form)
    # II. A stepped armoured belt, rivets and brass rub rails.
    for s in [-1,1]:
        for t,r in [(.29,.041),(.79,.036)]:
            pts=[]
            for x,w,h in [(-3.08,.48,1.30),(-2.8,.704,1.23),(-2.47,.87,1.14),(-2.08,.972,.98),
                          (-1.77,1.005,.9),(-1.34,1.04,.85),(-.62,1.064,.818),(0,1.06,.81),(.87,1.02,.816),
                          (1.54,.932,.83),(2.07,.778,.886),(2.48,.60,.95),(2.81,.38,1.05),(3.06,.175,1.18)]:
                w*=.962 if t<.5 else 1.032
                pos=(x*(.845+.155*t),h*t,s*w)
                pts.append(station(pos,form) if style!="twins" else v(pos[0],pos[1],s*(.76+.39*w)))
            curve(pts,r,H)
        if style in ("rhino","iron","fort","fire"):
            for j in range(9):
                x=-1.64+.41*j
                a=station((x,.51,s*(1.07-.034*x*x)),form)
                rod(a+Z*s*.124,a+Z*s*.16,.086,H,8,.061)
            continue
        for j in range(12):
            x=-2.17+.38*j
            p=station((x,.42,s*(1.1-.038*x*x if style!="twins" else 1.16-.016*x*x)),form)
            rod(p,p+s*.059*Z,.138,edge,6,.169)
            rod(p+s*.059*Z,p+s*.079*Z,.074,G,6,.046)
    finish(2,i,plan)
    save(f"fury_ship{i}_2")
    # III. Gold-embroidered sunbursts on the main sails, twin stern colours.
    for x,h,w,n,k in masts:
        for offset in ([-1,1] if k=="crab" else [0]):
            post(x,.76*offset,h-.45,h+.25,.066,G)
            for j in range(n):
                if k=="square":
                    span=(h-(1.95 if x<-1.7 else 1.43))/n
                    p=sheet(x,h-span*j,h-span*(j+.95),w*(.74+.17*j),k,j,offset)
                else:
                    span=(h-(1.55 if x>-1.5 else 2.04))/n
                    p=sheet(x,h-span*j,h-span*(j+.95),w*(.8+.2*j if n>1 and k!="spiral" else 1.),k,j,offset)
                if k!="rag":
                    for u in [-.78,.78]:
                        for a in range(9):
                            t,T=a/10,(a+1)/10
                            face(H,p(u,t)+.034*X,p(u+.064,t)+.034*X,p(u+.064,T)+.034*X,p(u,T)+.034*X,wind=19)
                if j!=0 or k in ["rag","spiral"]:continue
                for sign in [-1,1]:
                    def dot(u,t):
                        return p(u,t)+sign*(Z*(-.095 if k in ("knife","lateen") else -.042)+X*.058)
                    # Two-tone compass roses cut along the curved canvas.
                    field,stone=HOUSE[i]
                    count=[4,6,5,8,7][i%5]
                    for m in range(count*2):
                        a=m*pi/count
                        length=.316 if m%2==0 else .195
                        point=dot(1.52*cos(a)*length,.485+length*sin(a))
                        def root(ang):return dot(.135*cos(ang),.485+.093*sin(ang))
                        for side in [-1,1]:
                            b=a+.5*side*pi/count
                            face(H if side==1 else field,point,root(a),root(b),wind=19)
                            face(stone if m%2 else G,root(a),root(b),dot(0,.485),wind=19)
    for s in [-1,1]:
        z=s*.72
        post(stern,z,.95,2.43,.041,O)
        banner(v(stern,2.4,z),.76,.47,edge,H)
    finish(3,i,plan)
    save(f"fury_ship{i}_3")
    # IV. Paired lantern galleries and a gilded prow guard.
    for s in [-1,1]:
        z=s*1.02
        rod((stern,1.12,s*.58),(stern,1.64,z),.097,G)
        for y0,y1,r,c in [(1.48,1.66,.166,I),(1.66,1.72,.22,G),(1.72,2.05,.16,"fff19a"),(2.05,2.13,.22,G),(2.13,2.34,.168,edge)]:
            post(stern,z,y0,y1,r,c,8,.036 if y1==2.34 else r)
        for a in range(4):post(stern+.151*cos(a*pi/2),z+.151*sin(a*pi/2),1.72,2.06,.022,O)
        start=v(nose-.71,y-.49,.58*s)
        curve([start,start+v(.48,.27,-.24*s),start+v(.9,.41,-.32*s)],.082,G)
        for j in range(4):
            a=start+v(.18*j,.11*j,-.065*j*s)
            rod(a,a+v(-.17,.47+.09*j,.28*s),.09,H,6,.01)
    finish(4,i,plan)
    save(f"fury_ship{i}_4")
    # V. Tall split streamers, crown and paired laurel branches at the tallest mast.
    x,h,w,n,k=max(masts,key=lambda m:m[1])
    for z in ([-.76,.76] if k=="crab" else [0]):
        post(x,z,h-.25,h+.8,.044,G)
        banner(v(x,h+.78,z),1.33,.24,"9d151e",H)
        banner(v(x,h+.49,z),1.08,.12,G,H)
        post(x,z,h+.14,h+.24,.21,G)
        for j in range(7):
            a=j*tau/7
            rod((x+.16*cos(a),h+.2,z+.16*sin(a)),(x+.36*cos(a),h+.44,z+.36*sin(a)),.062,H,6,.016)
    for s in [-1,1]:
        for j in range(8):
            x=-1.49+.34*j
            a=station((x,.4,s*(1.16-.032*x*x)),form)
            if style in ("rhino","iron","fort","fire"):a+=s*.09*Z
            rod(a,a+v(.26,.236,.015*s),.064,H,5,.014)
        a=v(stern,1.99,s*.69)
        rod(a,a+Y*.77,.032,G)
        banner(a+Y*.77,1.17,.28,edge,G)
    finish(5,i,plan)
    save(f"fury_ship{i}_5")

def build(i,plan):
    style,edge,cloth,form,masts=plan
    R.seed(1902+i)
    hull(style,edge,form)
    fittings(style,edge,form)
    x,h,_,_,_=max(masts,key=lambda m:m[1])
    for side in [-1,1]:
        if style!="turtle":
            for a in [-1.48,1.19]:
                cable((x,h-.21,.76*side if style=="twins" else 0),(a,1.04,.89*side),.067,.013,"b7773b")
        for j in range(3):
            x0=-1.23+.85*j
            post(x0,side*.89,.87,1.189,.032,G,6)
            if j:cable((x0-.85,1.19,side*.89),(x0,1.19,side*.89),.10,.013,H)
            rad=.12+.029*j
            curve([v(.82+rad*cos(t),.929+.017*j,.32*side+rad*sin(t)) for t in np.linspace(0,tau,12)],.018,H)
        if style not in ("twins","saw","fish","eagle","rhino"):
            anchor=station((1.91,.66,side*.89),form)
            rod(anchor-Y*.29,anchor+Y*.3,.041,I)
            box(anchor+Y*.17,(.41,.067,.078),G)
            curve([anchor+v(.25*cos(t),-.15-.17*sin(t),0) for t in np.linspace(0,pi,9)],.046,I)
    for j,mast in enumerate(masts):
        if style=="twins":
            for s in [-1,1]:rig(mast,cloth,edge,True,s)
            rod((mast[0],mast[1]-.2,-.76),(mast[0],mast[1]-.2,.76),.039,G)
        else:rig(mast,cloth,edge,mast[1]==max(a[1] for a in masts))
        if j:
            a,b=masts[j-1][:2]
            cable((a,b+.16,0),(mast[0],mast[1]+.14,0))
    if style in ("corsair","admiral","eagle"):jib(edge,cloth,*masts[-1][:2])
    assert np.isfinite(geo.points).all(),style
    finish(1,i,plan)
    save("fury_ship"+str(i))
    tiers(i,plan)

if __name__=="__main__":
    for i,plan in enumerate(PLANS):build(i,plan)
