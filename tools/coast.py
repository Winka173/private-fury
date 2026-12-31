"""Hand-placed villages, basalts, palms and harbor details."""
from geometry import *
from math import atan2
stone=['575669','5d6071','494d60','696976','6e6a6d']
grass=['79a942','85b341','709c35','94b74b']
tan='ffd894'
mortar='ad8865'
timber='502d24'
slate='344354'
red='cf4227'
ash='3b2c2c'
def cliff(x,z,r,h,top=True):
    n=pick([6,7,8])
    shape=[v(sin(a),0,cos(a))*r*rand(.87,1.14) for a in np.arange(n)*tau/n]
    c=rgb(pick(stone))
    col=rgb(pick(grass))
    prev=None
    for y,w,b in [(-.26,1.02,.45),(.16,1,.67),(h*.79,.91,.9),(h-.104,.775,1.2),(h,.729,1.2)]:
        ring=[v(x,y+rand(-.045,.045),z)+d*w for d in shape]
        if prev:
            for j in range(n):
                face((c*b if y<h or not top else col*.85)*rand(.92,1.06),prev[j-1],prev[j],ring[j],ring[j-1])
        prev=ring
    face(col if top else c*1.22,*prev)
    # Sedimentary ledges and splintered moss shelves, varied by outcrop.
    for i,d in enumerate(shape):
        if (i+int(x*7))%3:continue
        a=v(x,0,z)+d*.925
        b=v(x,0,z)+shape[i-1]*.93
        level=Y*(.19+h*(.24+.142*sin(5*x+i)))
        mid=(a+b)*.5+d*.24+level
        face(c*.64,a+level,b+level,mid-Y*.08)
        face(c*1.12,a+level,b+level,mid)
        face('66843c' if top else '66684e',a+level,mid,mid+Y*.053)
def ground(r,h,port):
    n=84
    def radius(a):return r*(1+.034*sin(a*4+.5)+.018*cos(a*9)+.014*sin(17*a))
    rings=[(1.016,-.37,'a07f59'),(1.,.077,'ffe3a4'),(.909,.206,'ffd481'),(.788,.302,'f6c270'),(.741,h-.08,'bbb349'),(.728,h,'a9c841'),(.612,h+.022,'8ec046'),(.353,h+.031,'85b443'),(0,h+.043,'84af3c')]
    if port:
        rings=[(.937,-.27,'3e4354'),(.932,h-.31,'696572'),(.879,h-.085,'767785'),(.86,h-.063,'618c2a'),(.857,h,'90af38'),(.729,h+.024,'9eba49'),(.5,h+.029,'88a73f'),(0,h+.041,'8cac41')]
    prev=None
    for rad,y,c in rings:
        ring=[v(sin(a),0,cos(a))*radius(a)*rad+Y*y for a in np.arange(n)*tau/n]
        if prev:
            for j in range(n):
                face(rgb(c)*rand(.98,1.02),prev[j-1],prev[j],ring[j],ring[j-1])
        prev=ring
    for j in range(49):
        a=tau*j/49
        d=v(sin(a),0,cos(a))
        if d[2]>.1 and abs(d[0])<.152:continue
        big=port or (sin(5*a+.5)>.35 and R.random()<.69)
        if big:
            x,_,z=d*radius(a)*(.896 if port else rand(.803,.92))
            if port:cliff(x,z,rand(.533,.812),h+rand(-.294,.14))
            else:lump((x,.23,z),(rand(.42,.811),rand(.53,.995),.66),pick(['755547','614c47','8c7051']),15)
        if j%2 and port:
            x,_,z=d*radius(a)*.986
            cliff(x,z,rand(.26,.44),rand(.339,.8),False)
        if big or R.random()<.41:
            for k in range(3):
                a2=a+rand(-.102,.102)
                x,_,z=v(sin(a2),0,cos(a2))*radius(a)*rand(.962,1.098)
                s=rand(.08,.27)
                lump((x,.079,z),(s,s*rand(.57,1.12),s),pick(stone),9)

    # Patches of folded grass blades. Keep the walk to the quay clear.
    for i in range(round(r*12)):
        a=i*2.4
        radius2=r*(.54+.143*sin(i*8.3))
        if cos(a)>.0 and abs(sin(a))*radius2<1.06:continue
        with at((sin(a)*radius2,h+.038,cos(a)*radius2),a):
            for j in range(6):
                root=v(.15*cos(j*1.6),0,.13*sin(j*1.6))
                tip=root*1.76+Y*(.11+.09*cos(i+j))
                face(['537a30','9ebe3d','b6d94f'][j%3],root-X*.038,root+X*.038,tip,wind=28)

def bush(radius=.6,flowers=False,shade=None):
    col=rgb(shade or pick(['619b32','428539','56972b','367230','488f28','80b338']))
    for j in range(6):
        p=v(cos(2.4*j)*.479,.34+rand(0,.36),sin(2.4*j)*.49)*radius
        lump(p,(.63*radius,.711*radius,.59*radius),col*rand(.77,1.128),10)
    if flowers:
        c=pick(['ff715b','ffb12b','f6dd87','f95463'])
        for i in range(10):
            p=v(rand(-.704,.704),rand(.866,1.28),rand(-.715,.715))*radius
            lump(p,(.088,.083,.088),c,7)
def fern():
    for j in range(8):
        with at((0,0,0),j*2.4,rand(.63,1.14)):
            h=rand(.215,.54)
            c=rgb(pick(['539831','bad534','769d24','308541','b2c834']))
            for k in [-1,1]:
                face(c*(1+.121*k),(0,0,0),(.28,h-.077,k*.127),(.514,h-.14,0),(.29,h,0))

def spray(p,r,col):
    # Distinct leaf fans beyond the low-poly core keep the treetop silhouette legible.
    for j in range(19):
        a=j*2.4+p[0]*18
        ray=v(cos(a),.24+sin(a*4)*.94,sin(a))
        ray/=np.linalg.norm(ray)
        left=v(-sin(a),.25,cos(a))*.146*r
        start=p+ray*r*.59
        tip=p+ray*r*(1.14+.14*cos(a*5))
        mid=(start+tip)*.5+Y*.084*r
        face(col*(.86+.23*sin(a)),start,mid-left,tip,mid+left,wind=36)
        for sign in [-1,1]:
            bud=mid+left*sign
            face(col*(1.17+.21*sin(a*6)),bud,mid,tip+left*sign*.81-Y*.035*r,wind=43)

def crown():
    post(0,0,0,1.68,.152,timber,7,.077)
    col=rgb(pick(['348750','386431','d44a20','e48422','528c31','378c46']))
    for j in range(7):
        a=j*2.4
        start=v(cos(a),0,sin(a))*rand(.315,.719)+Y*rand(1.44,2.31)
        cord(Y*.754,start,.076,timber)
        for k in range(4):
            p=start+v(rand(-.33,.33),rand(-.26,.286),rand(-.33,.33))
            t=rand(.32,.58)
            tint=col*(.752+.24*(p[1]-1.24))*rand(.893,1.172)
            k0=len(colors)
            lump(p,(t,t*.89,t),tint,13)
            for m in range(k0,len(colors)):colors[m]=colors[m][:3]+bytes([18])
            spray(p,t,tint)
            if k==0:cord(start,p-Y*.23,.041,timber)

def spruce(fall=False):
    post(0,0,0,2.938,.131,timber,7,.047)
    base=rgb(pick(['244e42','155534','1e6342','356642','3e663b','296652']) if not fall else pick(['c75c18','a5461a','dc801d']))
    for layer in range(8):
        y=.465+layer*.303
        r=1.02-layer*.111
        c=base*(.736+layer*.067)
        n=9
        for j in range(n):
            with at((0,y,0),j*tau/n+layer*1.131):
                length=r*rand(.72,1.082)
                a=v(.03,.53,0)
                b=v(length,rand(-.144,.097),0)
                top=v(.58*length,.36,0)
                for s in [-1,1]:
                    k=v(.51*length,.14,s*length*.327)
                    face(c*rand(.889,1.22),a,top,k)
                    face(c*rand(.831,1.16),b,top,k)
                    tip=v(.855*length,.036,s*.242*length)
                    face(c*rand(.776,1.14),top,k,tip)
                    face(c*.83,b,k,tip,wind=34)
                    face(c*1.24,k,tip,b+v(.14,-.16,.073*s),wind=43)
        post(0,0,y+.11,y+.746,r*.593,c*.875,7,.033)

def coconut():
    h=rand(1.95,3.25)
    bend=rand(.358,.839)
    for j in range(9):
        t=j/9
        a=v(bend*t*t,h*t,0)
        t+=1/9
        b=v(bend*t*t,h*t,0)
        rod(a,b,.16-.073*t,pick(['925a33','ad7443','99562b']),7,.121-.06*t)
        rod(a,.856*a+.144*b,.158-.069*t,'683e2a',7,caps=False)
    for j in range(13):
        with at((bend,h,0),j*2.4,rand(.854,1.256)):
            last=rand(-1.17,-.32) if j<8 else rand(.142,.963)
            thickness=.293 if j<8 else .235
            col=rgb(pick(['35983c','177738','69a439','509928','23753c']) if j<8 else pick(['80c03d','90c931','44b044']))
            def leaf(t,z=0):
                return v(t*1.477,.547*sin(t*pi)+t*last-abs(z)*.143,z*thickness*max(0.,sin(t*pi))**.58)
            for i in range(9):
                a,b=i/9,(i+1)/9
                for s in [-1,1]:
                    face(col*rand(.84,1.18),leaf(a),leaf(a+.023,s*.885),leaf(b,s),leaf(b-.023,s*.414),leaf(b),wind=57)
                    face(col*1.13,leaf(a+.026,s*.45),leaf(a+.048,s*1.23)-Y*.048,leaf(b-.033,s*.63),wind=62)
                if i%2==0:cord(leaf(a),leaf(b),.009,'bed051')
    for j in range(4):
        lump((bend+.165*sin(j*1.57),h-.155,.165*cos(j*1.57)),(.146,.19,.146),'855024',9)

def window(x,y,z,shutters=True):
    box((x,y,z),(.668,.689,.064),timber)
    box((x,y,z+.047),(.541,.531,.051),'16323b')
    for i in [-1,1]:
        for j in [-1,1]:
            box((x+i*.128,y+j*.126,z+.079),(.201,.207,.018),'65959b' if j==1 else '2c5561')
        box((x+i*.126,y,z+.093),(.25,.037,.031),tan)
        if shutters:
            box((x+i*.412,y,z+.039),(.163,.637,.084),'376567')
            for k in range(4):box((x+i*.412,y-.207+k*.137,z+.086),(.162,.039,.048),'25484f')
    box((x,y,z+.091),(.038,.54,.046),tan)
    box((x,y-.399,z+.076),(.764,.157,.221),wood)
    box((x,y-.331,z+.133),(.839,.053,.205),'ffdfa0')
    box((x,y+.359,z+.082),(.823,.079,.199),ash)
    for i in range(6):
        lump((x-.312+i*.117,y-.298+rand(0,.087),z+.101),(.112,.119,.103),pick(['e1493f','ffbf32','7d9e17','ec5921']),7)
def cottage(color='d04c25',shop=False,dormer=False):
    box((0,.097,0),(2.286,.194,1.883),'b99e7e')
    box((0,.904,0),(2.115,1.457,1.769),'ffe9bd')
    for s in [-1,1]:
        face('ffefcd',(-1.06,1.612,.879*s),(0,2.706,.879*s),(1.06,1.612,.879*s))
        for x in [-1.038,1.038]:box((x,.903,.882*s),(.103,1.46,.129),timber)
        for y in [.28,1.53]:
            box((0,y,.888*s),(2.17,.111,.114),timber)
            box((1.051*s,y,0),(.1,.111,1.817),timber)
        box((0,2.023,s*.916),(.089,1.11,.081),timber)
        for x in [-.61,.61]:
            cord((x*.4,1.558,s*.922),(x,1.985,s*.922),.063,timber)
        with at((1.066*s,0,0),-s*pi/2):window(0,.931,0)
        def roof(t,z):return v(s*1.306*t,2.849-t*1.413,z)
        face(ash,roof(0,-1.139),roof(0,1.139),roof(1,1.139),roof(1,-1.139))
        for i in range(8):
            a,b=i/8,(i+1)/8
            for j in range(8):
                z=-1.139+j*.28475
                face(rgb(color)*rand(.89,1.114),roof(a,z)+Y*.043,roof(a,z+.285)+Y*.043,roof(b,z+.285)+Y*.078,roof(b,z)+Y*.078)
                face(rgb(color)*.55,roof(b,z)+Y*.029,roof(b,z+.285)+Y*.029,roof(b,z+.285)+Y*.078,roof(b,z)+Y*.078)
                face(rgb(color)*1.22,roof(a,z)+Y*.045,roof(a,z+.022)+Y*.046,roof(b,z+.022)+Y*.08,roof(b,z)+Y*.08)
            rod(roof(b,-1.13)+Y*.047,roof(b,1.13)+Y*.047,.04,rgb(color)*.766,5)
        for side in [-1,1]:
            rod(roof(0,1.14*side),roof(1.032,1.14*side),.112,timber,5)
            rod(roof(0,1.14*side)+Y*.107,roof(1.032,1.14*side)+Y*.107,.059,rgb(color)*1.21,6)
        rod(roof(1,-1.15),roof(1,1.15),.079,ash)
    rod((0,2.91,-1.186),(0,2.91,1.186),.097,rgb(color)*1.194,8)
    box((.58,2.418,-.563),(.345,1.084,.334),'94543c')
    for y in [2.6,2.8,2.96]:box((.58,y,-.563),(.366,.042,.351),'bd8254')
    box((.58,2.978,-.563),(.46,.134,.46),'584646')
    box((.58,3.051,-.563),(.293,.024,.265),ash)
    box((-.54,.792,.942),(.734,1.34,.14),timber)
    for i in range(5):
        box((-.77+.116*i,.766,1.027),(.109,1.15,.06),pick(['995232','884329','915534']))
    for y in [.373,1.12]:box((-.715,y,1.065),(.224,.06,.03),ash)
    box((-.344,.79,1.09),(.072,.088,.037),gold)
    for j in range(2):box((-.54,.05+.073*j,1.259-.129*j),(.93,.12,.277),'d5bd95')
    window(.464,.967,.929,False)
    if shop:
        for j in range(10):
            col=cream if j%2 else pick(['bc2926','a52821'])
            x=-1.156+j*.231
            face(col,(x,1.628,1.),(x+.231,1.628,1.),(x+.231,1.302,1.737),(x,1.302,1.737))
            face(col,(x,1.302,1.737),(x+.231,1.302,1.737),(x+.21,1.158,1.737),(x+.116,1.117,1.737),(x,1.164,1.737))
        for x in [-1.08,1.08]:post(x,1.64,0,1.44,.045,timber)
    if dormer:
        box((0,2.036,.953),(.427,.436,.081),ash)
        box((0,2.036,1.001),(.31,.313,.05),'ffce64')
        box((0,2.036,1.036),(.04,.36,.02),timber)

def lighthouse():
    for a,b,r,R,c in [(0,.253,1.33,1.311,'60565b'),(.253,.526,1.238,1.167,'9f8c73'),(.526,.614,1.204,1.204,ash)]:
        post(0,0,a,b,r,c,20,R)
    for j in range(5):
        y=.61+j*.807
        r=1.071-.083*j
        post(0,0,y,y+.81,r,cream if j%2==0 else 'd83427',24,r-.083)
        for a in [0,pi/2,pi,pi*1.5]:
            with at((0,0,0),a):
                box((0,y+.398,r-.043),(.243,.409,.07),ash)
                box((0,y+.408,r+.003),(.164,.302,.028),'375870')
                box((0,y+.213,r+.022),(.306,.067,.106),'a48866')
    box((0,.907,1.075),(.61,1.241,.176),timber)
    box((0,.842,1.189),(.472,1.11,.065),'723b24')
    for j in range(3):box((0,.078+.11*j,1.64-.146*j),(.893,.167,.233),'c7ac88')
    for a,b,r,R,c in [(4.64,4.9,.746,1.146,slate),(4.9,5.,1.184,1.184,'1a2838'),(5.,5.06,1.19,1.19,gold),(5.06,5.25,.71,.71,slate),(5.25,6.203,.609,.609,'ffe489'),(6.203,6.334,.813,.813,slate),(6.334,6.491,1.,.882,red),(6.491,6.963,.884,.141,'d73826')]:
        post(0,0,a,b,r,c,20,R)
    for j in range(16):
        with at((0,0,0),tau*j/16):
            post(1.123,0,5.,5.598,.033,slate,5)
            for y in [5.306,5.586]:
                cord((1.123,y,0),(1.038,y,.4296),.029,slate)
            post(.64,0,5.23,6.27,.041,slate,5)
            cord((.93,6.427,0),(.13,6.988,0),.02,'8d251d')
    post(0,0,6.96,7.74,.042,timber)
    lump((0,7.168,0),(.14,.149,.14),gold)
    banner(v(0,7.71,0),.95,.302,'ba3524',gold)


def quay(r,h):
    for s in [-1,1]:
        box((s*.487,h-.21,r+.604),(.171,.199,4.218),timber)
    for j in range(21):
        t=j/20
        box((0,h-.029,r-1.46+t*4.16),(rand(1.592,1.72),.149,.195),pick(['a86231','925330','7f4325','ad6c39']))
    for s in [-1,1]:
        for j in range(5):
            x,z=s*.827,r-1.31+j*.986
            post(x,z,-.281,h+.493,.099,timber)
            post(x,z,h+.448,h+.532,.119,'aa7a49')
            post(x,z,h+.296,h+.406,.114,'d3ab68')
            if j<4:cable((x,h+.36,z),(x,h+.36,z+.986),.187,.022,'ae7c4c')
    # The net sags between mooring posts. A coil lies flat at its foot.
    for j in range(9):
        u=j/8
        def net(a,b):return (.879+.15*b,h+.32-.19*sin(a*pi)-b*.64,r-.32+a*.98)
        cord(net(u,0),net(u,1),.008,'cfa674')
        for i in range(4):cord(net(i/4,u),net((i+1)/4,u),.009,'8d6b45')
    curve([(-.41+.008*i*cos(.48*i),h+.073,r+.42+.008*i*sin(.48*i)) for i in range(36)],.025,'dcad73',4)
    for j in range(3):
        with at((.454 if j<2 else -.44,h+.054,r+1.143+j*.546),j*.26,.574):crate()

def crate():
    box((0,.424,0),(.83,.83,.83),'9c5828')
    for j in range(4):
        with at((0,0,0),j*pi/2):
            for k in range(5):box(((k-2)*.147,.417,.427),(.139,.766,.029),pick(['b86e33','ac5c23','cc8141']))
            for y in [.074,.792]:box((0,y,.458),(.893,.126,.06),'ecac52')
            for x in [-.38,.38]:box((x,.427,.456),(.116,.829,.062),'f3b55c')
            cord((-.33,.103,.481),(.33,.753,.481),.066,'edaa54')
            box((.327,.871,0),(.126,.076,.833),'ffbf6e')
            cord((-.284,.876,-.284),(.298,.876,.298),.054,'e6a755')

def lamp():
    post(0,0,0,1.254,.047,ash)
    post(0,0,1.216,1.34,.059,'372628',6,.159)
    post(0,0,1.336,1.602,.131,'ffe485',6)
    post(0,0,1.603,1.784,.193,ash,6,.047)
    for i in [0,pi/2,pi,pi*1.5]:
        post(.124*cos(i),.124*sin(i),1.315,1.606,.021,ash,4)

def path(z0,z1,x,h,w=3):
    n=max(2,round((z1-z0)/.325))
    box((x,h+.025,(z0+z1)/2-.157),(.319*w,.067,z1-z0),'796452')
    for i in range(n):
        for j in range(w):
            box((x+(j-(w-1)/2)*.317,h+.04,z0+(z1-z0)*i/n),(.294,.095+.011*sin(i*9+j),(z1-z0)/n*.92),pick(['f1d7a3','e6ca98','dec195','efdcbb']))
def windmill():
    post(0,0,0,2.9,1.007,'ffe4ae',14,.606)
    for y in [.05,.196,1.292,2.72]:post(0,0,y,y+.107,1.044-y*.134,timber,14)
    post(0,0,2.844,2.988,1.047,ash,16)
    post(0,0,2.988,3.924,1.026,red,16,.118)
    post(0,0,3.924,4.171,.072,gold)
    box((0,.655,.91),(.569,1.033,.14),timber)
    box((0,.62,1.),(.408,.941,.058),'a26538')
    for j in range(5):
        box((-.161+j*.082,.62,1.034),(.074,.9,.049),pick(['773420','91532c','905428']))
    for j in range(8):
        a=j*tau/8
        with at((0,0,0),a):
            box((0,2.159,.736),(.259,.476,.109),timber)
            box((0,2.159,.8),(.17,.353,.035),'75b5bf')
            box((0,2.159,.832),(.164,.028,.025),tan)
            box((.306,1.965,.725),(.076,1.603,.084),timber)
            box((0,1.418,.993),(.844,.075,.378),wood)
            for x in [-.401,0,.401]:post(x,1.122,1.43,1.737,.027,timber)
            cord((-.426,1.737,1.122),(.424,1.737,1.122),.028,timber)
            cord((.97,3.018,0),(.121,3.966,0),.027,'912d1b')
    for j in range(3):box((0,.051+.073*j,1.482-j*.138),(.702,.11,.174),'bead8a')
    rod((0,2.77,.416),(0,2.77,1.451),.137,timber)

def rotor():
    for i in range(4):
        a=i*pi/2+.59
        d=Y*cos(a)+X*sin(a)
        ortho=Y*sin(a)-X*cos(a)
        p=v(0,0,0)
        cord(p,p+d*2.827,.066,timber)
        for j in range(7):
            st=.751+.288*j
            face(cream,p+d*st,p+d*(st+.256),p+d*(st+.256)+ortho*.422,p+d*st+ortho*.422)
            cord(p+d*st,p+d*st+ortho*.457,.031,ash)
        cord(p+d*.688+ortho*.431,p+d*2.79+ortho*.431,.043,timber)
        cord(p+d*2.75,p+d*2.75+ortho*.431,.038,timber)
    rod((0,0,-.049),(0,0,.183),.244,'f6a431',10)
    save("rotor")

def town(r,light):
    h=1.445
    ground(r,h,True)
    # A raised, walled terrace above the harbor.
    rad=r*.566
    for y,s,t,c in [(0,rad,.46,'5b5657'),(.46,rad+.095,.11,'9b8f75'),(.57,rad+.046,.41,'746958'),(.98,rad+.105,.156,'b5a682'),(1.136,rad+.077,.122,'90aa40')]:
        post(0,-1.394,h+y,h+y+t,s,c,32)
    upper=h+1.258
    path(.225,r-1.2,0,h,4)
    for j in range(10):
        y=h+.122*(10-j)
        z=rad-1.603+j*.182
        box((0,y,z),(1.39,.132,.207),'debc8b')
        for s in [-1,1]:
            box((s*.713,y+.063,z),(.132,.264,.193),'9c7654')
    for s in [-1,1]:
        for i in range(3):
            post(s*.747,rad-1.59+.806*i,h+1.19-.533*i,h+1.81-.533*i,.059,timber)
        cord((s*.75,h+1.81,rad-1.59),(s*.75,h+.7,rad+.042),.055,timber)
        for z in [3.774,4.77]:
            with at((s*.849,h+.051,z),0,.79):lamp()
        with at((s*2.32,h+.046,2.34),s*.478,.821):
            cottage('bc4825' if s<0 else 'eb7127',s<0,True)
        with at((s*3.83,h+.012,2.667),s*.131,1.11):crown()
        for j in range(7):
            with at((s*(.942+.288*j),h+.034,4.14+rand(-.41,.31)),0,.994):
                if j%2:fern()
                else:bush(rand(.203,.351),True)
        with at((s*(r*.619),.764,r*.716),s*.454,.551):
            for k in range(12):
                box((0,-.09,-1.11+k*.243),(2.91,.18,.228),pick(['944423','a85a2e','9d553a']))
            for x in [-1.353,1.353]:
                for z in [-1.,.317,1.51]:post(x,z,-1.582,.272,.106,timber)
            cottage('324e61',True)
    if light:
        with at((.012,upper,-1.083),-.156,.947):lighthouse()
        with at((-1.867,upper,-1.589),-.5,.664):cottage('d4442c')
        with at((1.859,upper,-1.563),.345,.627):cottage('42657b')
    else:
        with at((0,upper,-2.615),-.051,1.047):cottage('a8301e',False,True)
        for s in [-1,1]:
            with at((s*1.462,upper,-.276),s*.456,.881):
                cottage('d44919' if s==1 else 'ec6629',False,True)
    for j in range(22):
        a=j*tau/22
        if cos(a)>.465:continue
        radius=r*rand(.682,.794)
        x,z=sin(a)*radius,cos(a)*radius
        with at((x,h+.02,z),a,rand(.745,1.243)):
            if j%4==0:crown()
            else:spruce(j%5==0)
    for j in range(45):
        a=rand(.185,tau-.185)
        radius=r*rand(.729,.883)
        with at((sin(a)*radius,h,cos(a)*radius),a):
            bush(rand(.172,.477),j%4==1)
    for j in range(26):
        a=rand(.344,tau-.344)
        with at((sin(a)*rad*.873,upper,cos(a)*rad*.873-1.394),a):bush(rand(.125,.31),j%4==0)
    with at((0,upper+.032,.73),0,.91):
        path(-.47,1.226,0,0,3)
    for s in [-1,1]:
        with at((s*1.426,upper,.968),s*.8,.58):garden()
    quay(r,h-.046)
    with at((-1.432,.062,r+1.103),1.396,.871):skiff()
    save('port' if light else 'village')

def coral():
    c=pick(['fe5658','f98d64','e066a3','efd28b','f59c83'])
    for j in range(7):
        x=(j-3)*.167
        a=v(x*.55,.244,.04)
        b=v(x+.062,.399+rand(0,.27),rand(-.148,.126))
        rod((0,0,0),a,.056,c,5,.042)
        rod(a,b,.044,c,5,.022)
        for k in [-1,1]:
            rod(b,b+v(.129*k,rand(.041,.22),.089),.025,c,5,.016)

def tropics(r,name):
    h=.425
    ground(r,h,False)
    if name=='lagoon':
        with at((.817,h,-.508),.255,1.13):windmill()
        with at((-1.326,h,.051),-.579,.759):cottage('e76522',False,True)
        quay(r,h)
        path(1.314,4.16,0,h,2)
        for x,y,z in [(1.,0,2.26),(1.536,0,2.225),(1.3,0,1.69),(1.25,.48,2.126)]:
            with at((x,h+.046+y,z),rand(-.22,.22),.551):crate()
        with at((-1.14,h+.052,2.116)):garden() 
    if name=='arch':
        for j in range(12):
            a=pi*j/11.
            lump((2.337*cos(a),.326+3.46*sin(a),-.588),(.896,.925,.916),pick(['76584a','644732','846148','6c4b40']),24)
            if j in [1,5,6,10]:
                with at((2.337*cos(a),.931+3.46*sin(a),-.587),a):bush(.45,True)
        for i in range(4):
            with at((-2.22+.31*i,.263,1.254),i*1.17):coral()
    for j in range(int(r*2.9)):
        a=j*2.4
        if cos(a)>.39:continue
        with at((sin(a)*r*.637,h,cos(a)*r*.637),a-pi*.44,rand(.799,1.017)):
            if name!='arch' and (name=='lagoon' or j%2==0):coconut()
    for j in range(int(r*10)):
        a=j*2.4
        if cos(a)>.955:continue
        radius=r*rand(.48,.723)
        with at((sin(a)*radius,h,cos(a)*radius),a,rand(.659,1.164)):
            if j%2:bush(rand(.244,.538),j%3==0)
            else:fern()
    for j in range(5):
        a=rand(.689,tau-.73)
        with at((sin(a)*r,.107,cos(a)*r),a,rand(.572,1.092)):coral()
    if name=='palm':
        with at((-.136,h+.041,.046),-.486,.892):treasure()
    if name=='arch':
        with at((.38,h+.052,.228),.581,.831):skiff(True)
    save(name)


def garden():
    for j in [-1,1]:
        box((0,.153,j*.438),(1.116,.286,.062),wood)
        box((j*.521,.15,0),(.06,.292,.895),wood)
    for i in range(5):
        with at((rand(-.384,.374),.135,rand(-.36,.362)),i):bush(.252,True)
    for i in range(3):
        with at((rand(-.42,.42),.136,rand(-.361,.361)),i,.841):fern()

def skiff(broken=False):
    rows=[(-1.417,.224),(-1.163,.406),(-.742,.507),(.07,.531),(.762,.451),(1.191,.274),(1.56,.02)]
    for sign in [-1,1]:
        for (x,z),(u,w) in zip(rows,rows[1:]):
            if broken and x<-.8:continue
            def rim(x,z,t):return v(x,t*.457+x*x*.072,z*sign*(.57+.43*t))
            for a,b,c in [(0,.25,ash),(.25,.62,'805038'),(.62,.87,'556a65'),(.87,1.,tan)]:
                face(c,rim(x,z,a),rim(u,w,a),rim(u,w,b),rim(x,z,b))
            face('63391f',rim(x,z,0),rim(u,w,0),rim(u,-w,0),rim(x,-z,0))
            if broken:cord(rim(x,z,.67),rim(x,z,1.57),.034,timber)
            else:cord(rim(x,z,1.),rim(u,w,1.),.037,wood)
        if not broken:face(wood,(-1.417,.171,-.135),(-1.417,.171,.135),(-1.417,.601,.224),(-1.417,.601,-.224))
    for x in [-.681,.099,.77]:
        box((x,.381,0),(.186,.089,.88),'c78b54')
    rod((-.86,.494,-.357),(1.236,.556,.241),.032,tan)
    rod((.896,.546,.141),(1.355,.556,.284),.059,tan,5,.099)
    if broken:
        post(.02,0,.284,1.876,.068,wood)
        banner(v(.02,1.756,0),.853,.391,'522a32',tan)
        cable((.02,1.862,0),(1.553,.628,0))
        cable((.02,1.862,0),(-.617,.492,.507))

def treasure():
    box((0,.297,0),(1.273,.581,.771),'824522')
    for i in range(6):box((0,.079+i*.082,.389),(1.187,.068,.031),'bf6826')
    for x in [-.52,0,.52]:
        box((x,.311,.422),(.124,.586,.096),gold)
        box((x,.64,0),(.113,.067,.851),gold)
    rod((-.621,.822,-.44),(.621,.822,-.44),.31,'934023',12)
    for x in [-.529,.53]:
        rod((x-.057,.822,-.44),(x+.057,.822,-.44),.347,gold,12)
    for i in range(51):
        x,z=rand(-.58,.58),rand(-.12,.38)
        y=rand(.533,.747)
        post(x,z,y,y+.061,.104,pick(['ffe057','ffbf2a','fff07a','f7990e']),7)
    for i in range(12):
        x,z=rand(-.688,.82),rand(.486,.977)
        post(x,z,.0,.103,.121,gold,8)
    box((0,.35,.491),(.242,.231,.046),tan)
    box((0,.35,.527),(.066,.122,.027),ash)

