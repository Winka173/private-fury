"""Shipwright's models. All dimensions in local x (bow), y (height), z (beam)."""
from geometry import *
from math import atan2
oak='502f28'
ebony='251e23'
gilt='e5a548'
bright='ffe18b'
canvas='fff2cb'
teal='106070'
ink='352428'
def plank_hull(accent,kind,ports=True):
    stern=1 if kind=='galley' else 1.32
    # Each station sets the profile, deck sheer and half beam.
    stations=[(-3.08,.48,stern),(-2.8,.704,stern-.06),(-2.47,.87,stern-.175),
        (-2.08,.972,.98),(-1.77,1.005,.9),(-1.34,1.04,.85),(-.62,1.064,.818),
        (0,1.06,.81),(.87,1.02,.816),(1.54,.932,.83),(2.07,.778,.886),
        (2.48,.60,.95),(2.81,.38,1.05),(3.06,.175,1.18),(3.22,.018,1.36)]
    def hull(t,w):
        return [v(x*(.845+.155*t),t*y,z*w) for x,z,y in stations]
    prev=hull(-.12,.67)
    for i,(h,b,col) in enumerate([(.095,.807,'382027'),(.15,.868,'a55631'),(.201,.905,oak),
            (.244,.935,gilt),(.29,.945,ebony),(.39,.974,'603525'),(.45,.986,'362024'),
            (.51,1,gilt),(.77,1.008,accent),(.821,1.018,bright),(.86,1.,ink),(.94,1.,'723823'),(1.,1.008,'ac6935')]):
        cur=hull(h,b)
        for sign in [-1,1]:
            s=v(1,1,sign)
            for j in range(len(cur)-1):
                face(rgb(col)*rand(.94,1.05),prev[j]*s,prev[j+1]*s,cur[j+1]*s,cur[j]*s)
        face(col,prev[0],prev[0]*sides,cur[0]*sides,cur[0])
        prev=cur
    for a,d in zip(cur,cur[1:]):
        for k in range(-8,8):
            def p(point,t):return point*v(1,1,t/8.)
            face(pick(['9f603d','a96842','955937','b27648','ad7046']),p(a,k),p(a,k+.95),p(d,k+.95),p(d,k))
            face(oak,p(a,k+.945),p(a,k+1),p(d,k+1),p(d,k+.945))
    for sign in [-1,1]:
        line=[p*v(1,1,sign) for p in cur]
        curve(line,.058,ink)
        curve([p+Y*.19 for p in line],.038,gilt)
        curve([p+Y*.093 for p in line],.017,oak,4)
        for a,b in zip(line,line[1:]):
            for t in (0,.5):
                q=a*(1-t)+b*t
                cord(q,q+Y*.2,.032,oak)
        for x in (np.arange(-1.83,1.96,.486) if ports else []):
            w=np.interp(x,*zip(*[(x,z) for x,z,y in stations]))
            a=v(x,.54+.03*x*x,w*sign)
            box(a,(.268,.21,.066),ebony)
            rod(a,a+sign*Z*.235,.078,'31323c',8,.064)
            rod(a+sign*Z*.181,a+sign*Z*.225,.082,'a28151',8)
            rod(a+sign*Z*.228,a+sign*Z*.241,.048,'141323',8)
        for i in range(3):
            x=2.18+.24*i
            cord((x,.78+.087*i,sign*(.765-.133*i)),(x+.17,1.13+.062*i,sign*(.68-.134*i)),.022,gilt)
    # Coamings, hatch gratings, capstan and barrels.
    section('grate')
    for x in [-1.18,.65]:
        if x>0:section('hull')
        box((x,.867,0),(.6,.101,.66),ink)
        box((x,.921,0),(.51,.035,.56),'50382a')
        for i in range(-2,3):
            for a,b in [(i*.093,.27),(.26,i*.1)]:
                box((x+(a if b==.27 else 0),.95,(b if b!=.27 else 0)),(.021 if b==.27 else .51,.02,.54 if b==.27 else .02),'c4864e')
    for x,z in [(-1.56,.62),(-1.55,-.62),(.18,.61),(1.198,-.55)]:
        section('keg' if x==.18 else 'hull')
        post(x,z,.835,1.19,.123,'865131')
        for y in [.92,1.125]:post(x,z,y,y+.028,.134,steel)
    section('hull')
    for y,r,c in [(1.037,.17,oak),(1.17,.12,'8a4f26'),(1.279,.175,gilt)]:post(2.31,0,y,y+.112,r,c)
    for angle in np.arange(0,pi,pi/4):
        with at((2.31,1.29,0),angle):box((0,0,0),(.69,.035,.039),oak)

sides=v(1,1,-1)
def gallery(accent,boss):
    # Curved quarter galleries with lit transom windows and an inset afterdeck.
    for a,b,w,c in [(1.,1.16,.813,ebony),(1.16,1.22,.85,gilt),(1.22,1.61,.774,accent),(1.61,1.68,.861,gilt),(1.68,1.763,.836,ink)]:
        box((-2.575,(a+b)/2,0),(1.13,b-a,w*2),c)
    for j in range(-5,6):
        box((-2.57,1.775,j*.144),(1.05,.03,.133),pick(['975a2e','af6936','874921']))
    for j in range(-3,4):
        z=j*.211
        box((-3.155,1.413,z),(.04,.31,.172),ebony)
        box((-3.18,1.413,z),(.036,.237,.123),'ffcd66')
        box((-3.21,1.46,z),(.018,.028,.135),oak)
    for side in [-1,1]:
        for j in range(4):
            x=-2.97+j*.26
            box((x,1.414,side*.78),(.216,.306,.047),ebony)
            box((x,1.43,side*.812),(.137,.223,.034),'ffa545')
            box((x,1.43,side*.839),(.024,.223,.024),oak)
            box((x,1.455,side*.835),(.14,.028,.024),oak)
        for j in range(6):
            post(-3.09+j*.204,side*.798,1.76,1.97,.037,gilt,5)
        cord((-3.15,1.97,side*.798),(-2.,1.97,side*.798),.038,oak)
        x,z=-3.04,.754*side
        for low,h,r,c in [(1.92,.22,.036,ink),(2.14,.055,.13,gilt),(2.195,.249,.102,'ffdf83'),(2.444,.074,.121,ink)]:
            post(x,z,low,low+h,r,c,6)
        post(x,z,2.51,2.629,.125,gilt,6,.02)
        for j in range(5):
            box((-2.05+.078*j,1.67-j*.145,side*.62),(.15,.075,.27),'ad7142')
    # Brass stern sunburst above the gallery.
    for i in range(13):
        z=(i-6)*.119
        post(-3.099,z,1.767,1.96+.213*cos(z*2.13),.037,gilt,5)
    curve([(-3.099,(1.96+.213*cos(z*2.13)),z) for z in np.linspace(-.72,.72,14)],.052,accent)
    rod((-3.105,1.962,0),(-3.22,1.962,0),.179,gilt,10)
    rod((-3.221,1.962,0),(-3.237,1.962,0),.122,accent,10)
    # Wheel.
    p=v(-2.37,2.03,0)
    post(-2.37,0,1.76,2.08,.05,oak)
    wheel=[p+.244*(Y*sin(a)+Z*cos(a)) for a in np.linspace(0,tau,13)]
    curve(wheel,.025,oak)
    for pt in wheel[:-1]:cord(p,p+(pt-p)*1.26,.016,gilt)
    post(-3.04,0,1.7,2.99,.043,oak,7,.026)
    banner(v(-3.04,2.91,0),.86,.47,accent,bright)

def jib(accent,c,x,h):
    tip=v(4.19,1.974,0)
    rod((2.56,.978,0),tip,.09,oak,8,.032)
    for i in range(3):
        a=v(2.97,1.22,0)+(tip-v(2.97,1.22,0))*(i+.4)/3.
        rod(a,a+v(.07,.04,0),.076,gilt)
    cord((3.038,.467,0),tip,.015,ink)
    cord((x,h+.247,0),tip,.016,ink)
    for a,b,d in [((1.993,h-.138,0),(2.798,1.613,0),(3.932,1.948,0)),((2.138,h-.775,0),(2.217,1.305,0),(3.196,1.63,0))]:
        a,b,d=map(np.array,[a,b,d])
        def panel(u,t):
            return a*(1-u)+u*(b*(1-t)+d*t)+Z*.165*sin(u*pi)*(1-.6*t)
        for i in range(8):
            u=i/8
            for j,k in [(0,.09),(.09,.48),(.48,1)]:
                face(accent if j==0 else rgb(c)*(.93+.07*cos(i*.6)),panel(u,j),panel(u,k),panel(u+.125,k),panel(u+.125,j),wind=22)
        cord(a,b,.015,oak)

def shrouds(x,level,height,width):
    for side in [-1,1]:
        q=v(x,height,.068*side)
        def rat(t,u):return q*(1-t)+v(x+u,level,side*width)*t
        for i in [-.371,-.147,.077,.303]:
            a=rat(1.,i)
            cord(a,q,.011,'34252a')
            rod(a,a+Y*.115,.033,oak,6)
        for t in np.arange(.25,1,.083):
            cord(rat(t,-.37),rat(t,.30),.0095,'62412e')
def square_rig(x,h,w,count,c,edge,stern,mark):
    section('aft' if x<-1 else ('main' if x<1 else 'fore'))
    post(x,0,1.045 if stern else .82,h+.54,.089,oak,9,.032)
    shrouds(x,1.77 if stern else .985,h-1.04,.794 if stern else 1.)
    for y in np.arange(1.31,h,.51):
        post(x,0,y,y+.05,.084,gilt)
    post(x,0,h-1.25,h-1.111,.122,ebony,9,.236)
    post(x,0,h-1.11,h-1.038,.238,gilt,10)
    for j in range(count):
        # Braced yards and individually curved gores of canvas.
        H=(h-(1.95 if stern else 1.43))/count
        y=h-H*j
        width=w*(.74+.17*j)
        slant=.73 if not stern else .54
        def sail(u,t):
            beam=u*width*(.957+.082*t)
            belly=(.13+.31*sin(pi*t))*(1-.44*u*u)
            return v(x+.045+belly+slant*beam-.103*t+.017*cos(7*pi*u)*sin(pi*t), y-H*t*.935+.15*t*t*(1-u*u)-.034*sin(t*pi),beam)
        a,b=sail(-1.13,0),sail(1.13,0)
        rod(a,b,.034,'43251b',8)
        for s in [-1,1]:
            tip=sail(s*1.12,0)
            rod(sail(s*.978,0),tip,.04,gilt,7)
            cord(tip,(x,y+.386,0),.0125)
            if j==count-1:cable(sail(s,1),(x-.35,1.79 if stern else 1.,s*.85),.048,.013)
        uvs=np.linspace(-1,1,17)
        ts=[0,.041,.106,.245,.407,.59,.78,.893,.947,1.]
        for i,(u,U) in enumerate(zip(uvs,uvs[1:])):
            for k,(t,T) in enumerate(zip(ts,ts[1:])):
                color=rgb(c)*(.9+.09*cos((t-.45)*pi))*(1 if i%2 else .968)
                if k in (0,8):color=rgb(edge)
                elif k==7:color=rgb('e8c27d')
                face(color,sail(u,t),sail(U,t),sail(U,T),sail(u,T),wind=100 if mark and j==1 else 19)
        if mark and j==count-1:
            def motif(u,t):return sail(u,t)+X*.022
            for a in np.arange(0,tau,pi/4):
                length=.327 if abs(sin(2*a))<.5 else .202
                def star(ang,r):return motif(.88*r*cos(ang),.478+r*sin(ang))
                face(edge,star(a,0),star(a-.73,.127),star(a,length))
                face('b6742d',star(a,0),star(a+.73,.127),star(a,length))
    post(x,0,h+.49,h+.59,.062,gilt,8)
    banner(v(x,h+.5,0),1.008 if count==3 else .824,.198,edge,bright)

def frigate(boss=False):
    edge='6c1643' if boss else '07536a'
    c='b0334d' if boss else 'ffefc6'
    plank_hull(edge,'frigate')
    gallery(edge,boss)
    masts=[(-1.947,4.08,.93,2),(-.28,5.41,1.272,3),(1.542,4.588,1.156,2)]
    for i,(x,h,w,n) in enumerate(masts):
        square_rig(x,h,w,n,c,'f5ae45' if boss else edge,i==0,i==1)
        if i>0:
            section('stays')
            prev,top,_,_=masts[i-1]
            cable((prev,top+.17,0),(x,h+.19,0),.124)
            cable((prev,top-.48,0),(x,h-2.21,0),.17)
    section('fore')
    jib(edge,c,1.542,4.588)
    save('admiral' if boss else 'azure')

def junk():
    plank_hull('a52e1e','junk')
    gallery('8d251b',False)
    for i,(x,h,width) in enumerate([(-1.698,3.94,.863),(-.143,4.684,1.045),(1.637,3.613,.77)]):
        section('aft' if x<-1 else ('main' if x<1 else 'fore'))
        post(x,0,.95,h+.53,.081,ink,9,.038)
        banner(v(x,h+.46,0),.84,.22,'1d222b',gilt)
        shrouds(x,1.18,h-.16,.93)
        def sail(u,t):
            return v(x+.14+.465*(1-u*u)*sin(pi*t)+width*u*.73-.394*(1-t),
                     h+u*.55*(1.-t)-t*(h-1.5)+.184*(1.-u*u),u*width*(.82+.238*sin(t*pi)))
        for j in range(6):
            for i in range(10):
                a,b=i*.2-1,i*.2-.8
                t,T=j/6,(j+1)/6
                face(rgb('e23924')*(.84+.16*sin(i*.3)),sail(a,t),sail(a,T),sail(b,T),sail(b,t),wind=16)
                cord(sail(a,t),sail(b,t),.023,ink if j!=0 else gilt)
                if j==5:cord(sail(a,1),sail(b,1),.042,'7e1a16')
            for s in [-1,1]:
                cord(sail(s,t),sail(s,T),.031,oak)
                if j%2==0:cord(sail(s,t),(x+.16,1.18,.69*s),.011,ink)
    section('hull')
    rod((2.66,1.006,0),(3.94,1.74,0),.066,gilt,6,.018)
    save('scarlet')

def galley():
    plank_hull('8c2020','galley')
    for x in [-2.66,-1.77,-.81,.16]:
        for s in [-1,1]:
            post(x,s*.67,1.01,1.86,.05,gilt)
    for j in range(14):
        def roof(x,t):return (x,1.78+.40*sin(pi*t),1.651*(t-.5))
        a,b=j/14,(j+1)/14
        face(['165260','1c6e74'][j%2],roof(-2.845,a),roof(.29,a),roof(.29,b),roof(-2.845,b))
        for x in [-2.82,-1.803,-.81,.26]:
            cord(roof(x,a),roof(x,b),.036,gilt)
    for sign in [-1,1]:
        for x in np.arange(-2.12,1.52,.41):
            a=v(x,.974,sign*.79)
            b=v(x-.58,.064,sign*2.045)
            rod(a,b,.043,'cf9048',5,wind=245)
            rod(b*.8+a*.2,b,.061,'a36732',4,.113,wind=245)
        for x in np.arange(-2.54,2.,.621):
            p=v(x,1.154,sign*.952)
            rod(p,p+Z*sign*.065,.204,gilt,10)
            rod(p+Z*sign*.068,p+Z*sign*.093,.175,'a12a24',10)
            rod(p+Z*sign*.095,p+Z*sign*.129,.058,bright,8)
    section('main')
    post(.734,0,.863,3.245,.06,oak,8,.034)
    banner(v(.734,3.224,0),1.41,.481,'b92419',gilt)
    for s in [-1,1]:
        cable((.734,3.141,0),(2.651,1.22,s*.35))
        cable((.734,3.141,0),(-2.673,1.885,s*.67))
    section('hull')
    curve([(2.75,.418,0),(3.49,1.46,0),(3.67,1.83,0),(3.57,2.24,0),(3.37,2.32,0),(3.24,2.122,0)],.119,gilt)
    save('galley')

