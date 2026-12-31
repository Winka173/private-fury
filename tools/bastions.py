"""Modular island meshes. The moving gun, masonry and ruins share the same local origin."""
from coast import *

def scatter(r):
    for j in range(13):
        a = j * 2.4
        x,z = np.array([cos(a),sin(a)])*r*rand(.69,.92)
        lump((x,.36,z),(.32,.35,.35),pick(stone),12)
        if j%3==0:
            with at((x,.34,z),a,.71):bush(.64,True)

def rampart():
    for i in range(4):
        y=.37+.38*i
        post(0,0,y,y+.37,1.72-i*.1,'443c40',16)
        for j in range(16):
            a=tau*(j+i*.5)/16
            with at((0,0,0),a):
                box((1.71-i*.1,y+.18,0),(.184,.353,.642-.039*i),pick(['9e8170','ad9781','baa58d','85736a']))
    post(0,0,1.87,2.01,1.68,'61423a',16)
    post(0,0,2.01,2.12,1.65,'e0b679',16)
    for j in range(10):
        with at((0,0,0),tau*j/10):
            box((1.41,2.29,0),(.36,.38,.59),'a58a77')
            box((1.41,2.51,0),(.39,.095,.63),'eed197')
    for side in [-1,1]:
        with at((side*1.31,.45,-1.2),side*.7):
            post(0,0,0,3.56,.068,rope)
            post(0,0,3.53,3.78,.112,gold,6,.01)
            banner(v(0,3.52,0),1.12,.64,'bd1f1d','ffcc53')
    for j in range(2):
        with at((0,0,0),-pi/2+j*pi):
            box((0,1.17,1.72),(.69,1.22,.14),red)
            box((0,.62,1.82),(.66,.11,.09),gold)
            box((0,1.2,1.82),(.44,.09,.08),cream)
            box((0,1.2,1.82),(.1,.47,.08),cream)
    save('coast34_wall')

    post(0,0,2.12,2.37,1.23,steel,16)
    post(0,0,2.37,2.44,1.16,gold,16)
    for side in [-1,1]:
        box((-.1,2.69,side*.515),(1.38,.52,.27),'994323')
        rod((0,2.86,side*.62),(0,2.86,side*.72),.23,gold,10)
    rod((-1,2.84,0),(1.98,3.26,0),.52,'253445',16,.36)
    for x in [-.9,-.45,.59,1.53,1.88]:
        y=2.98+x*.141
        rod((x,y,0),(x+.135,y+.019,0),.545-x*.05,gold if x<1.6 else 'e49542',16)
    rod((2,3.263,0),(2.03,3.267,0),.31,'100f17',16)
    save('coast34_gun')

    post(0,0,.31,.66,1.75,'453638',14)
    for i in range(50):
        r=rand(.22,1.63)
        with at((r*cos(i*2.4),.56+rand(0,.64)*(1-r*.37),r*sin(i*2.4)),rand(0,pi)):
            box((0,0,0),(.59,.31,.44),pick(['4b4540','83716b','53433e','322733','756052']))
    rod((-.71,.68,.5),(.94,1.12,.43),.325,steel,12)
    rod((.82,1.09,.44),(1,1.139,.43),.375,'ad6533',12)
    save('coast34_ruins')

def caldera():
    for j in range(14):
        a=tau*j/14
        for i in range(4):
            y=.41+i*.54
            radius=1.57-.29*i
            lump((radius*cos(a),y,radius*sin(a)),(.68,.69,.64),pick(['403746','55434d','313042','513940']),13)
    post(0,0,2.13,2.52,.82,'ff4f0b',14)
    post(0,0,2.51,2.56,.53,'ffcd26',11)
    for a in [.15,1.81,3.47,4.83]:
        with at((0,0,0),a):
            pts=[v(.59+2.02*t,2.59-2.11*t+.12*sin(4*t),.17*sin(10*t)) for t in np.linspace(0,1,11)]
            curve(pts,.142,'f84008')
            curve([p+.09*Y for p in pts],.071,'ffbe1f')
    save('coast34_lava')

def sanctuary():
    for i in range(3):
        post(0,0,.47+i*.17,.64+i*.17,1.76-.18*i,'dbc19b' if i!=1 else '627680',10)
    for j in range(5):
        with at((0,0,0),pi*j/4+pi):
            h=1.96+sin(pi*j/4)*1.68
            post(1.46,0,.49,h,.224,'eddbb8',8,.184)
            for y in [.91,h-.19,h]:
                post(1.46,0,y,y+.145,.28,gold if y==h else '39898e',8)
    for z in [-.05,.13]:
        pts=[v(1.25*cos(t),2.59+1.25*sin(t),z-.16) for t in np.linspace(0,tau,27)]
        curve(pts,.103,gold if z>0 else '71503a')
    for j in range(6):
        a=j*tau/6
        b=(j+1)*tau/6
        p=v(.56*cos(a),2.64,.56*sin(a))
        q=v(.56*cos(b),2.64,.56*sin(b))
        face(pick(['56f6ef','9bfffb','3abdd4']),p,q,v(0,3.71,0))
        face(pick(['1382a4','32bfb2','166298']),p,v(0,1.58,0),q)
    for side in [-1,1]:
        with at((1.79*side,.41,.3),.62*side,.74):coconut()
    save('coast34_shrine')

def yard():
    with at((-.65,.46,-.41),-.27,.75):cottage('278388',True,True)
    with at((1.17,.5,.06),-.12):
        post(0,0,0,3.43,.149,timber)
        post(0,0,3.35,3.56,.182,gold)
        rod((-.47,2.22,0),(.45,2.53,1.94),.13,wood,6)
        cord((0,3.38,0),(.45,2.53,1.94),.037)
        cord((.45,2.53,1.94),(.45,1.07,1.94),.03)
        with at((.45,.56,1.94),.6,.67):crate()
        banner(v(0,3.32,0),.95,.59,'1a908d',cream)
    for j in range(7):
        box((0,.46,1.44+j*.235),(2.,.13,.216),pick(['b5723b','ce8a45','8c4c2f']))
    for side in [-1,1]:
        post(side*.93,2.76,-.08,.88,.104,rope)
        with at((side*.91,.88,2.76),0,.59):lamp()
    with at((-.61,.55,2.01),.27,.61):crate()
    with at((-1.56,.5,1.),-.82,.69):coconut()
    save('coast34_yard')

if __name__=='__main__':
    for i,r in enumerate([2.45,3.25]):
        ground(r,.425,False)
        scatter(r)
        save('coast34_base'+str(i))
    rampart()
    caldera()
    sanctuary()
    yard()

