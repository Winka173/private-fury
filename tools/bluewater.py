"""Additional low-poly geometry for the sea, deck fittings and chapter harbors."""
from coast import *
R.seed(728)
brass='e7a346'
ink='1a2931'
# Chains, striped gun carriages, rope coils and aft lifelines.
for small in (False,True):
    for s in (-1,1):
        z=s*(.74 if small else .86)
        for j in range(3):
            x=-1.24+j*.84
            post(x,z,.89,1.24,.032,brass,6)
            if j:cable((x-.84,1.24,z),(x,1.24,z),.12,.018,'e1bb70')
        for j in range(3):
            curve([v(.82+(.11+.034*j)*cos(t),.913+.02*j,.32*s+(.11+.034*j)*sin(t)) for t in np.linspace(0,tau,13)],.023,'ffcd7a')
        top=(-.45,3.22,0) if small else (-.25,4.72,0)
        for x in [-1.35,1.06]:
            cable(top,(x,1.15,z),.049,.016,'e1b065')
        if not small:
            # brass stock anchor
            a=v(1.95,.81,.83*s)
            rod(a-.49*Y,a+.32*Y,.049,ink)
            box(a+.14*Y,(.52,.07,.08),brass)
            curve([a+v(.36*cos(t),-.19-.29*sin(t),.025*s) for t in np.linspace(0,pi,9)],.046,ink)
            for k in [-1,1]:rod(a+X*.36*k-.25*Y,a+X*.34*k-.064*Y,.091,brass,5,.012)
    save('blue_deck'+str(int(small)))
# One re-usable carriage per active gun. X is the firing axis.
box((.07,.046,0),(.49,.144,.292),'833327')
rod((-.16,.18,0),(.46,.249,0),.135,ink,10,.091)
for x in [-.09,.27,.416]:
    y=.198+x*.11
    rod((x,y,0),(x+.045,y+.005,0),.144-.075*x,brass,10)
rod((.46,.25,0),(.467,.251,0),.067,'07090d',10)
for x in [-.116,.197]:
    for sign in [-1,1]:rod((x,0,sign*.13),(x,0,sign*.17),.079,ink,8)
save('carriage36')
import sys
if '--deck-only' in sys.argv:sys.exit(0)
# Gates are centered over the lane between the village and its pier.
for j,col in enumerate(['168994','78402b','435775','9bd9f0','522f39','513c62','0c8784','2e2948']):
    trim=['f9ce6f','ec8750','94cee4','effbff','fd7021','86e6b9','ffdc74','ce83ed'][j]
    for s in [-1,1]:
        with at((s*.94,0,0)):
            post(0,0,0,.28,.38,'534843',8)
            post(0,0,.28,2.08,.245,col,8,.183)
            for y in [.28,.5,1.79,2.]:post(0,0,y,y+.08,.27,trim,8)
            if j in (3,4,7):
                for t in [-1,0,1]:
                    rod((t*.16,1.94,0),(t*.47,3.81-.86*abs(t),0),.216,col if t else trim,5,.015)
            elif j in (0,1,5):post(0,0,2.04,2.86,.423,col,7,.018)
            if j in (1,4,5,7):banner(v(0,1.83,.23),.51,.86,trim,ink)
    if j in (0,2,6):
        for i in range([2,1,1,1,1,1,3,1][j]):
            y=2.09+.42*i
            w=1.68-i*.29
            box((0,y,0),(w*2,.13,.75),trim)
            for s in [-1,1]:
                for k in range(7):
                    x=w*k/7.
                    rod((x*s,y+.17,0),((x+w/7)*s,y+.17+.28*(k/6)**5,0),.33,col,5,.29)
            post(0,0,y+.17,y+.83,.14,trim,6,.018)
    elif j in (3,5,7):
        curve([v(.94*cos(t),1.88+.8*sin(t),0) for t in np.linspace(0,pi,14)],.16,trim,7)
        if j==7:
            for k in range(-3,4):post(k*.205,0,1.9+.21*abs(k)/3,2.69-.042*k*k,.008,trim,6,.1)
    else:
        box((0,1.96,0),(2.85,.26,.54),col)
        for i in range(-3,4):box((i*.398,2.18,0),(.22,.23,.48),trim)
    rod((0,1.79,.12),(0,1.79,.41),.28,brass,10)
    rod((0,1.79,.42),(0,1.79,.45),.19,trim,8)
    save('blue_gate'+str(j))
# Tapered cetaceans. Tail movement is weighted by distance from the shoulders.
for idx in range(3):
    fish=idx==2
    back=['37769a','203b52','195363'][idx]
    def point(x,w,t):
        return v(x,w*cos(t),w*.89*sin(t))
    rings=[(-1.31,.035),(-1.1,.069),(-.52,.166),(.1,.31),(.48,.325),(.75,.243),(1.,.058)]
    for (a,w),(b,W) in zip(rings,rings[1:]):
        for i in range(10):
            t=i*tau/10
            u=(i+1)*tau/10
            face(back if cos(t+.31)>-.35 else ('f1cf48' if fish else 'cbe6df'),point(a,w,t),point(a,w,u),point(b,W,u),point(b,W,t))
    if idx==0:rod((.76,-.085,0),(1.23,-.074,0),.121,back,8,.045)
    for s in [-1,1]:
        face(back,v(-.88,0,0),v(-1.32,0,s*.44),v(-1.24,.024,0))
        face(back,v(.36,0,s*.19),v(-.34,-.2,s*.67),v(-.08,-.1,s*.19))
        lump(v(.689,.021,s*.234),(.045,.048,.034),ink)
        face(back,v(-.45,.16,0),v(-.34,.59,0),v(.11,.26,.047*s))
    save('blue_swim'+str(idx))
for s in [-1,1]:
    face('ffffef',v(-.29,0,0),v(.17,.04,0),v(.07,.14,s*.57),v(-.12,.15,s*.59))
    face('d5e3e8',v(.07,.14,s*.57),v(-.12,.15,s*.59),v(-.19,.02,s*.96))
    face('293e4c',v(-.13,.077,s*.82),v(-.19,.02,s*.96),v(-.28,-.08,s*1.13))
rod((-.36,0,0),(.24,0,0),.061,cream,5,.08)
rod((.23,0,0),(.41,0,0),.06,gold,5,.001)
save('blue_gull')
for i in range(2):
    if i:
        with at((0,.07,0),.3,1.34):skiff(True)
        rod((0,.17,0),(1.26,.17,1.5),.079,wood)
    for j in range(14):
        a=tau*j/14
        with at((cos(a)*rand(1.,1.88),0,sin(a)*rand(.65,1.)),a,rand(.58,1.2)):
            lump(v(0,0,0),(.45,.26,.38),pick(['75785e','d1c490','415961']))
            if j%2:coral()
    save('blue_reef'+str(i))

