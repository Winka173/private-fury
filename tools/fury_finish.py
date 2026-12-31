"""Layered fittings for the Pirate Fury fleet, baked with the main hulls."""
from math import pi, sin, cos, tau
from geometry import X,Y,Z,v,rod,post,curve,box,cable,face,rgb,at
from fleet import shrouds

INK, OAK, BRASS, GOLD, IVORY = "171829","58291d","bb6621","ffbd42","fff1ab"
# Enamel, inset stone. Also used for the contrasting cloth of the flying sails.
HOUSE = [
 ("1a5472","81efec"),("103862","73ebff"),("9e2420","ffb41f"),("4c1e26","ffb419"),
 ("055164","adfff9"),("122054","50d7ff"),("0a5994","8bffdd"),("252545","ff7558"),
 ("aa151e","ff6151"),("26349a","abf4ff"),("8e130c","ffb63a"),("102142","55ffbf"),
 ("481265","ff4fbc"),("1b519c","77ffff"),("074934","a9ff61"),("102658","eb4042"),
 ("610d23","5bf8af"),("0b3961","e4ffff"),("7d3421","ffbb47"),("2b145d","ca8dff")]

def wheel(x,y):
    # Spoked wheel with grips and a brass axle.
    post(x,0,1.04,y,.069,OAK)
    p=v(x-.066,y,0)
    ring=[]
    for a in range(12):
        axis=Y*cos(a*tau/12)+Z*sin(a*tau/12)
        ring.append(p+.23*axis)
        if a%3!=2:
            rod(p,p+.296*axis,.021,OAK,5)
            rod(p+.258*axis,p+.316*axis,.026,GOLD,5)
    curve(ring+[ring[0]],.029,BRASS)
    rod(p-.061*X,p+.072*X,.08,GOLD,8)

def belaying(style,form,masts):
    for x,h,w,n,k in masts:
        if k not in ("square","crab","spiral","rag","patch") and style!="turtle":
            shrouds(x,1.72 if x<-1.46 else .94,h-.61,.79 if x<-1.46 else .98)
    for side in [-1,1]:
        # Sheaves and running rigging to the foot of the foremast.
        x,h,_,_,kind=masts[-1]
        a=v(1.39,1.03,side*.79)
        b=v(x,h-.32,.76*side if kind=="crab" else 0)
        for shift in [-.057,.057]:
            cable(a+shift*X,b,.044,.010,INK)
        for t in [0,.052]:
            p=a*(1-t)+b*t
            rod(p-.049*Z,p+.049*Z,.089,OAK,8)
            rod(p-.054*Z,p+.054*Z,.047,BRASS,7)
        for j in range(3):
            p=v(-1.53+.22*j,1.01,side*.80)
            rod(p-.04*Y,p+.16*Y,.032,OAK,6)
            rod(p+.14*Y,p+.18*Y,.045,GOLD,6)
    if style in ("skiff","eagle","corsair","fish","tide","saw","storm","ghost","twins"):
        wheel(-2.28,2.11 if style in ("corsair","eagle","ghost") else 1.52)

def quarterdeck(style,stern,back,house,gem):
    # Rounded projecting stern walk. Match an existing upper deck where present.
    level=1.74 if style in ("corsair","eagle","ghost","fire","admiral","emperor","fort","iron","decoy","hive") else 1.12
    if style=="twins":level=1.22
    x=stern-.12
    width=.75*back+.12
    if level>1.6:width=max(width,.94)
    # Scalloped foundation, window lights, crown cornice, rail.
    path=[v(x+.62,0,-width),v(x-.18,0,-width)]
    for j in range(9):
        a=pi*j/8
        path.append(v(x-.18-.43*sin(a),0,-width*cos(a)))
    path.append(v(x+.62,0,width))
    del path[1]
    deck=v(x+.22,0,0)
    for j,(p,q) in enumerate(zip(path,path[1:])):
        def panel(y,h,c,out=0):
            u=(p-deck)*out
            w=(q-deck)*out
            face(c,p+Y*y+u,q+Y*y+w,q+Y*(y+h)+w,p+Y*(y+h)+u)
        for y,h,c,d in [(-.16,.1,INK,-.04),(-.06,.074,GOLD,.02),(.01,.41,house,0),(.418,.071,BRASS,.065),(.49,.042,IVORY,.045)]:
            panel(level+y,h,c,d)
        face(OAK,deck+Y*(level+.531),p+Y*(level+.531),q+Y*(level+.531))
        count=3 if j in (0,9) else 1
        for a in range(count):
            def window(u,h):
                f=p+(q-p)*(a+u)/count
                return f+Y*(level+h)+.014*(f-deck)
            for l,r in [(.125,.45),(.54,.875)]:
                face("ff9127",window(l,.085),window(r,.085),window(r,.248),window(l,.248))
                face("ffe987",window(l,.248),window(r,.248),window(r,.32),window(.5*(l+r),.391),window(l,.32))
            rod(window(0,.04),window(0,.43),.027,GOLD,5)
            rod(window(.5,.53),window(.5,.795),.023,BRASS,5)
        rod(p+Y*(level+.53),p+Y*(level+.797),.037,GOLD,6)
        rod(p+Y*(level+.8),q+Y*(level+.8),.034,house,6)
        rod(p+Y*(level+.829),q+Y*(level+.829),.016,IVORY,5)
        # Tapering support strakes running from the lower hull.
        rod((p+deck)*.5+Y*.86,p+Y*(level-.1),.075,BRASS,5,.047)
    box((x+.60,level+.23,0),(.058,.55,2*width),house)
    rod((x-.63,level+.54,0),(x-.71,level+.54,0),.214,GOLD,8,.174)
    rod((x-.71,level+.54,0),(x-.77,level+.54,0),.121,gem,8,.055)

def crow(x,h,z,house):
    for low,high,lo,hi,c in [(-.245,-.10,.105,.302,OAK),(-.10,-.052,.33,.33,GOLD),(-.052,.069,.29,.32,house),(.069,.108,.336,.336,IVORY)]:
        post(x,z,h+low,h+high,lo,c,10,hi)
    post(x,z,h+.108,h+.116,.292,INK,10)
    for j in range(10):
        a=j*tau/10
        post(x+.298*cos(a),z+.298*sin(a),h-.062,h+.096,.017,BRASS,5)

def staysail(a,b,d,cloth,house,flame=False):
    # Triangular, cut with a curved leech and a broad, inset chevron.
    def p(t,u):
        snap=sin(pi*t)*sin(pi*u)
        return a*(1-t)+(b*(1-u)+d*u)*t+v(.055*snap,-.115*t*sin(pi*u),.23*snap)
    cable(a,b,.01,.018,INK)
    cable(a,d,.018,.015,INK)
    curve([p(1,j/8) for j in range(9)],.023,BRASS)
    for j in range(10):
        for k in range(12):
            t,u=j/10,k/12
            col=rgb(cloth)*(.91+.05*(k%2)+.07*sin(t*pi))
            if k in (0,11) or j==9:col=house
            elif j==8 or k in (1,10):col=GOLD
            elif abs(k-5.5)<1.+.6*abs(j-5):col=house
            if flame and j==9 and k%3==1:continue
            face(col,p(t,u),p(t+.1,u),p(t+.1,u+1/12),p(t,u+1/12),wind=19)

def carving(i,nose,y,house,gem):
    # Folded vanes, recurved horns or webbed fins around the original figurehead.
    swept=i in (1,4,6,9,13,17,19)
    low=i in (2,5,7,14)
    scales=i in (10,11,12,16)
    for s in [-1,1]:
        a=v(nose-.08,y+.06,s*.32)
        outward=Z*s
        rod(a-.58*X-.39*Y,a+.13*X,.154,BRASS,8,.103)
        for off,r,c in [(.10,.235,house),(.165,.18,GOLD),(.212,.112,gem)]:
            rod(a+outward*off,a+outward*(off+.065),r,c,9,r*.77)
        prev=None
        for j in range(7):
            t=j/6
            heel=a+v(-.76*t,-.36*t,s*(.19+.31*t))
            if low:tip=heel+v(-.38-.31*t,.46-.31*t,s*.24)
            elif scales:tip=heel+v(-.41-.46*t,.91-.46*t+.14*(j%2),s*(.27+.36*t))
            elif swept:tip=heel+v(-.43-.89*t,.87-.63*t,s*(.24+1.02*t))
            else:tip=heel+v(-.59-.59*t,.89-.71*t,s*(.14+.51*t))
            fold=(tip+heel)*.5+.12*Y+outward*.09
            for side,c in [(-1,BRASS),(1,IVORY)]:
                edge=(heel+tip)*.5+v(.11*side,.12*side,0)
                face(c,heel,edge,tip,fold)
            rod(heel,fold,.044,house,5,.028)
            rod(fold,tip,.03,GOLD,5,.005)
            if prev is not None and swept:face(house,prev,tip,heel,heel+.126*X)
            prev=tip

def finish(step,i,plan):
    style,edge,cloth,form,masts=plan
    house,gem=HOUSE[i]
    stern=-1-1.7*form[0] if i!=4 else -2.7
    nose=1+2.13*form[1] if i!=4 else 3.1
    y=1.18+form[4]
    x,h,w,n,kind=max(masts,key=lambda m:m[1])
    if step==1:
        belaying(style,form,masts)
    if step==2:
        # Enamelled wale, brass-bound knees and scuppers.
        for side in [-1,1]:
            for j in range(10):
                def wale(k,t):
                    u=-1.94+.38*k
                    beam=1.085-.036*u*u
                    beam*=1+max(0,abs(u)-1)/1.6*(form[2 if u<0 else 3]-1)
                    if i==4:beam=.76+.39*beam
                    return v(u,.635+.043*u*u+t,side*beam)
                a,b=wale(j,0),wale(j+1,0)
                face(house,a,b,b+.155*Y,a+.155*Y)
                rod(a+.15*Y,b+.15*Y,.026,GOLD,5)
                rod(a,a+.15*Y,.026,BRASS,5)
                p=(a+b)*.5+.075*Y
                rod(p,p+.031*side*Z,.065,GOLD,7)
                rod(p+.032*side*Z,p+.038*side*Z,.041,INK,7)
    if step==3:
        for z in ([-.76,.76] if i==4 else [0]):
            crow(x,h-.24,z,house)
        if i in (0,2,3,4,6,7,11,13,17,18):
            f,hf=masts[-1][:2]
            a=v(f,hf-.27,0)
            b=v(f+.46,1.48,0)
            d=v(nose+.49,y+.32,0)
            rod((nose-.64,y-.41,0),d,.068,OAK,7,.031)
            staysail(a,b,d,cloth,edge,i==11)
        else:
            # Signal line along the aft stay.
            a=v(x,h-.09,0)
            b=v(stern,2.38,.72)
            def signal(t):return a*(1-t)+b*t-.16*4*t*(1-t)*Y
            curve([signal(j/12) for j in range(13)],.014,INK)
            for j in range(7):
                u=.12+j*.113
                face([GOLD,house,gem][j%3],signal(u),signal(u+.094),signal(u+.05)-.32*Y-.11*X,wind=170)
    if step==4:
        quarterdeck(style,stern,form[2],house,gem)
    if step==5:
        if style=="emperor":
            # Jade crest and curled golden ridge tiles on the palace roof.
            for s in [-1,1]:
                for j in range(7):
                    u=(j-3)/3
                    p=v(stern+.27+.62*u,2.31,.80*s)
                    rod(p,v(stern+.27+.34*u,2.58,0),.026,BRASS,6)
                a=v(stern+.27+.43*s,2.58,0)
                curve([a,a+X*s*.17+.035*Y,a+X*s*.25+.145*Y],.055,GOLD)
            post(stern+.27,0,2.48,2.71,.125,GOLD,8,.074)
            post(stern+.27,0,2.71,2.85,.094,gem,8,.011)
        if style=="fort":
            # Two miniature spires at the after castle.
            for s in [-1,1]:
                z=1.04*s
                post(stern-.32,z,2.38,2.76,.23,house,8,.117)
                post(stern-.32,z,2.76,2.99,.138,GOLD,8,.014)
        carving(i,nose,y,house,gem)
        # A gaff-rigged mizzen for small hulls and paired studding sails
        # for the royal ships. Keep the main rig silhouette visible.
        if i in (5,8,9,10,11,15,16,19):
            for s in [-1,1]:
                a=v(x+.52*w*s,h-.22,w*.91*s)
                b=a+v(-.55,-min(1.95,h*.40),s*.22)
                d=b+v(.35,.31,s*1.06)
                rod((x,h-.36,0),a,.049,BRASS,7,.032)
                rod((x,b[1],0),d,.047,OAK,6,.024)
                staysail(a,b,d,house,GOLD,i in (8,11))
        else:
            z=.0
            h2=min(4.19,h+.13)
            a=v(stern+.31,h2,z)
            b=v(stern+.13,2.38,z)
            d=v(stern-1.02,2.86,z)
            rod((stern+.14,1.49,z),a+.12*Y,.059,OAK,7,.036)
            rod(b,d,.046,BRASS,6,.029)
            staysail(a,b,d,house,GOLD)
            cable(a,(x,h+.43,0),.13)
