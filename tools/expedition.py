from coast import *
from fleet import square_rig, plank_hull, gallery, jib
R.seed(31)
with at((0,0,0),0,1.85):skiff()
post(-.45,0,.5,1.5,.086,wood)
square_rig(-.45,3.68,1.25,2,cream,'187482',False,False)
for s in [-1,1]:
    cable((-.45,3.82,0),(s*2.37,1,0),.09,.025)
section('hull')
box((1.3,.85,0),(.64,.3,.53),'b35b22')
rod((1.17,1.12,0),(2.01,1.22,0),.17,steel,10,.126)
rod((1.91,1.21,0),(2.,1.22,0),.14,gold,10)
save('wood')
import sys
if '--wood-only' in sys.argv:sys.exit(0)
for i,accent in enumerate(['125669','405069','812935','1b1f29','147558','17278b','bb2815','543589']):
    plank_hull(accent,'frigate',ports=False)
    gallery(accent,i%2)
    rigs=[(-1.79,4.1,.94,2),(-.25,5.35,1.23,3),(1.52,4.28,1.05,2)]
    for j,(x,h,w,n) in enumerate(rigs):
        if (i in (0,4) and j==0) or (i==1 and j==2):continue
        c=[cream,'abc4da','ffedac','67414e','70e4cf','72b1ee','f64c2c','f6d9ff'][i]
        square_rig(x,h,w,n,c,accent,j==0,j==1)
        section('stays')
        cable((x,h+.28,0),(x+1.86,1.42,0))
    section('fore' if i!=1 else 'hull')
    jib(accent,c,1.52,4.28)
    save('ship'+str(i))
if '--fleet-only' in sys.argv:sys.exit(0)
ground(6.35,.85,True)
quay(6.35,.92)
path(-4.22,5.,0,.87,2)
for i in range(28):
    a=tau*i/28
    if cos(a)>.94:continue
    with at((sin(a)*4.86,.86,cos(a)*4.86),a,.76):
        if i%3==1:coconut()
        else:bush(.69,True)
save('home')
for i,c in enumerate(['bd3732','225182','453846','b43328','df8832','ffffff','409294','324593','8c3255','ffffff']):
    post(0,0,-.04,.09,1.2,'dbba7f',12)
    with at((0,.09,0),.14 if i%2 else -.24,.68):
        if i==5:lighthouse()
        elif i==9:coconut()
        else:cottage(c,i in (3,4,6),i%2==0)
    save('house'+str(i))
for i,c in enumerate(['ff962f','41e7fc','fa365b','b77aff']):
    box((0,0,0),(.89,.42,.56),timber)
    rod((-.18,.35,0),(.8,.53,0),.21,steel,9,.15)
    rod((.58,.49,0),(.73,.52,0),.19,c)
    lump((0,.55,0),(.21,.2,.21),c)
    save('gun'+str(i))
for i,c in enumerate(['286287','67258a','33bbee','e9461a','218c91','382659']):
    squid=i in (1,4,5)
    lump((0,.69,0),(1.6,2.25,1.57) if squid else (3.36,1.37,1.35),c,80)
    for s in [-1,1]:
        x=1.07 if squid else 1.86
        lump((x,1.26,s*.93),(.36,.31,.31),gold,22)
        lump((x+.15,1.26,s*1.12),(.13,.24,.12),dark)
        if squid:continue
        face(c,(-2,.5,0),(-4.4,1.7,s*1.86),(-3,.13,0))
        for j in range(6):
            rod((2.6-j*.21,.63,s*(.54+j*.081)),(2.66-j*.21,.24,s*(.62+j*.081)),.094,cream,5,.008)
        for j in range(6 if i==3 else 1):
            z=5.3-.36*j if i==3 else 2.76
            rod((.57-j*.23,1,s*.67),(-1.62-j*.4,1.78+j*.16,s*z),.41,c if j%2==0 else gold,6,.01)
    if squid:
        for j in range(8):
            with at((0,0,0),tau*j/8):
                for k in range(12):
                    def pt(t):return v(.96+.252*t,.7+.57*sin(t*.6+j)+.089*t,.31*cos(t*.68))
                    rod(pt(k),pt(k+1),.46-.035*k,c,8,.425-.035*k)
                    lump(pt(k)+Y*(.46-.035*k),(.098,.071,.095),'ff8189')
    else:
        for j in range(4 if i==2 else 1):
            rod((.27-j*.65,1.6,0),(-.65-j*.65,3.21-.22*j,0),.52,'a2eafa' if i==2 else c,5,.01)
    save('beast'+str(i))

