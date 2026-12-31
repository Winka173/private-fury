"""Expansion parts for ranks, flags, harbor buildings and sea monsters."""
from coast import *
R.seed(2607)

def tower(x,z,height,roof='b23e30',r=.36):
    post(x,z,0,height,r,'ead5ac',12,r*.85)
    for t in [.1,.67,.94]:post(x,z,t*height,t*height+.092,r*1.04,slate,12)
    post(x,z,height,height+r*1.6,r*1.3,roof,12,.028)
    post(x,z,height+r*1.6,height+r*1.94,.05,gold)
    for i in range(6):
        a=i*pi/3
        with at((x,0,z),a):box((0,height*.78,r*.89),(.085,.24,.057),steel)

def brazier(x,z,h):
    post(x,z,0,h,.084,timber)
    post(x,z,h,h+.13,.094,gold,8,.185)
    post(x,z,h+.13,h+.52,.15,'ff6e1f',6,.012)
    post(x,z,h+.12,h+.35,.16,'ffed75',6,.012)

def palace(i):
    post(0,0,0,.12,1.26,'d4b58f',12)
    if i==0:
        for j in range(4):
            x,z=.75*(1 if j%2 else -1),.63*(1 if j>=2 else -1)
            tower(x,z,1.4 if z>0 else 1.88)
        box((0,.77,0),(1.48,1.4,1.26),'c6b491')
        tower(0,-.15,2.01,'933632',.57)
        box((0,.52,.66),(.61,1.,.1),timber)
        for s in [-1,1]:brazier(s*.42,.85,.74)
    elif i==1:
        with at((-.17,.11,0),.38,.62):skiff()
        for s in [-1,1]:
            post(.58,.62*s,.09,1.6,.08,timber)
            rod((.58,.74,.62*s),(-.67,1.95,.62*s),.068,wood)
            cable((-.67,1.95,.62*s),(-.67,.61,.26*s),.04,.026)
            rod((.58,1.6,.62*s),(-.67,1.95,.62*s),.076,timber)
        rod((-.67,1.95,-.66),(-.67,1.95,.66),.085,gold)
    elif i==2:
        with at((-.31,.11,0),.16,.61):cottage('384766')
        for j in range(12):post(.65,-.3,.1+j*.182,.1+(j+1)*.182,.35-.013*j,'843d28' if j%2 else 'cf6336')
        post(.65,-.3,2.21,2.34,.26,slate)
        brazier(.65,.37,.67)
        for s in [-1,1]:
            box((.44,.26,.87+s*.091),(.51,.21,.164),steel)
    elif i==3:
        with at((0,.12,0),-.13,.68):cottage('903342',True,True)
        for j in [-1,1]:
            post(j*.88,.56,0,.53,.204,wood)
            for t in [.15,.42]:post(j*.88,.56,t,t+.07,.211,steel)
    elif i==4:
        for j in [-1,1]:
            x=j*.54
            box((x,.34,0),(.88,.52,.81),wood)
            for z in [-.44,.44]:
                for k in [-1,1]:post(x+.41*k,z,0,1.44,.044,timber)
            for k in range(6):
                c=cream if k%2 else ('d74628' if j==1 else '117376')
                for s in [-1,1]:
                    face(c,(x-.52+k*.174,1.62,0),(x-.346+k*.174,1.62,0),(x-.346+k*.174,1.27,.75*s),(x-.52+k*.174,1.27,.75*s))
            for k in range(20):lump((x+rand(-.34,.34),.62,rand(-.4,.4)),(.09,.105,.1),pick([gold,'ef4019','90c83a']))
    elif i==5:
        with at((0,.11,0),0,.68):lighthouse()
    elif i==6:
        with at((-.24,.11,-.22),-.06,.51):cottage('16857a',True)
        with at((.19,.13,.62),-.13,.55):skiff()
        for k in range(4):
            rod((.82,.14,-.66),(.99,1.62,.27+.13*k),.033,timber)
            cable((.99,1.62,.27+.13*k),(.21,.67,.61),.25,.014)
    elif i==7:
        with at((0,.11,0),0,.54):windmill()
        with at((-.58,.11,.39),.21,.38):cottage('2d6188')
    elif i==8:
        for j in range(3):box((0,.14+j*.14,0),(2.-.15*j,.14,1.64-.13*j),'fff1cb')
        for z in [-.53,.53]:
            for x in [-.72,-.24,.24,.72]:
                post(x,z,.42,1.41,.1,cream,9)
                post(x,z,1.32,1.45,.13,gold,9)
        box((0,1.54,0),(2.,.2,1.6),'eee6c8')
        post(0,0,1.64,1.97,.78,'21747f',18,.51)
        post(0,0,1.97,2.08,.5,gold,18,.04)
    else:
        for j in range(3):
            with at((.58*cos(tau*j/3),.12,.56*sin(tau*j/3)),j,.48):coconut()
            with at((.73*cos(tau*j/3+1),.12,.73*sin(tau*j/3+1))):bush(.32,True)
for i in range(10):
    palace(i)
    save('house'+str(i))
for i in range(4):
    for s in [-1,1]:
        if i==0:
            for z in [-.67,.67]:post(s*.96,z,0,.32,.12,'958573')
            rod((s*.96,.19,-.68),(s*.96,.19,.68),.082,'968376')
        if i==1:brazier(s*.71,.92,.82)
        if i==2:tower(s*.81,-.78,1.68,'274562',.24)
        if i==3:
            post(s*.88,.45,.15,2.1,.041,gold)
            banner(v(s*.88,2.1,.45),.55,.36,'a52641',gold)
    save('upgrade'+str(i))
for i in range(5):
    col=['136882','aa2646','734094','19885a','171523'][i]
    post(-2.74,0,1.14,2.96,.055,timber)
    banner(v(-2.74,2.96,0),.93,.49,col,gold)
    lump((-2.74,3,0),(.085,.11,.085),gold,18)
    save('ensign'+str(i))
for i,c in enumerate(['78ddff','9db5c0','ffc653','bf3440','43fcd2','349cf9','ff5428','b16df7']):
    for s in [-1,1]:
        for j in range(3+i%3):
            x=3.05-j*.17
            rod((x,.96,.19*s),(x-.57,1.56+.08*j,(.83+.19*j)*s),.182,c,6,.014)
        rod((3.18,1.03,0),(3.92,1.84,.35*s),.168,gold,7,.02)
    lump((3.53,1.51,0),(.27,.26,.275),c,25)
    save('prow'+str(i))
for i in range(4):
    for s in [-1,1]:
        if i==0:
            for j in range(8):box((-1.94+.49*j,.68,1.02*s),(.44,.31,.096),gold if j%2 else 'bb7024')
        if i==1:
            # Reinforce the existing belt below the working guns.
            for j in range(8):
                x=-1.94+.49*j
                box((x,.68,1.075*s),(.359,.207,.038),'2a435d')
                for dx in (-.13,.13):
                    rod((x+dx,.68,1.094*s),(x+dx,.68,1.111*s),.031,gold,6)
        if i==2:
            post(-2.37,.66*s,1.22,2.29,.074,timber)
            post(-2.37,.66*s,1.92,2.08,.21,gold,8,.18)
            post(-2.37,.66*s,2.08,2.38,.166,'ffdf73')
            post(-2.37,.66*s,2.38,2.58,.237,'195978',8,.046)
            for j in range(4):
                post(-2.37+.17*cos(pi*j/2),.66*s+.17*sin(pi*j/2),2.08,2.39,.027,timber)
        if i==3:
            for j in range(5):
                rod((-2.61,1.36,.48*s),(-3.51+j*.16,2.53-j*.1,(.67+.23*j)*s),.17,gold if j%2==0 else cream,5,.02)
    save('rank'+str(i))
for i in range(5):
    if i==0:
        with at((0,0,0),0,.5):coconut()
    if i==1:bush(.48,True)
    if i==2:brazier(0,0,.85)
    if i==3:
        with at((0,0,0),0,.56):treasure()
    if i==4:
        post(0,0,0,.167,.45,slate)
        post(0,0,.16,.69,.24,cream)
        lump((0,.92,0),(.35,.43,.35),'42cfff',15)
    save('deco'+str(i))


for k in [2,6,7]:
    tone=['e2679d','ffe599','b388ff'][[2,6,7].index(k)]
    for j in range(12):
        with at((0,0,0),j*tau/12):
            if k==2:
                rod((.9,1.78,0),(1.64,2.65+.32*(j%2),0),.19,tone,6,.018)
            if k==6:
                post(.96,0,1.82,2.44,.29,gold,6)
                post(.96,0,2.44,3.17+.46*(j%2),.29,tone,6,.019)
                lump((1.21,2.37,0),(.105,.176,.136),'3ff9ff',15)
            if k==7:
                for i in range(3):
                    rod((.4+.42*i,2.2-.24*i,0),(.84+.54*i,3.47-.31*i,0),.26,tone if i==0 else '7231ac',5,.014)
                lump((1.44,1.22,0),(.18,.28,.18),'ff5b30',13)
    save('crown'+str(k))

