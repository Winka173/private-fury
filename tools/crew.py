"""Jointed crew and townsfolk.  python tools/crew.py, then bake.gd -- crew
A figure stands on y=0, faces +x, is .76 tall and is one mesh. crew.gdshader turns its limbs.
Alpha = (bone*8+dye)*4. Bone: 0 body, 1 left leg, 2 right leg, 3 left arm, 4 right arm, 5 head, 6 tool in the
right hand. Dye: 0 as painted, 1 coat, 2 sash, 3 hat, 4 skin. Dyed faces hold a grey that shades the dye."""
import geometry as geo
from geometry import *
TAG=[0]
real=geo.face
def tagged(c,*verts,wind=0):real(c,*verts,wind=TAG[0])
geo.face=tagged
COAT,SASH,HAT,SKIN='e8e8e8','e8e8e8','e8e8e8','f0f0f0'
def as_(bone,dye=0):TAG[0]=(bone*8+dye)*4
def ring(y0,y1,r0,r1,c,n=8,sx=1.,sz=1.,x=0.,z=0.,cap=True):
    a=[v(x+sx*r0*cos(i*tau/n),y0,z+sz*r0*sin(i*tau/n)) for i in range(n)];b=[v(x+sx*r1*cos(i*tau/n),y1,z+sz*r1*sin(i*tau/n)) for i in range(n)]
    for i in range(n):tagged(rgb(c)*(.92+.08*(i%2)),a[i-1],b[i-1],b[i],a[i])
    if cap:tagged(c,*b)
def legs(trousers='4a4a5e',boot='3a2820',bare=False):
    for s,bone in((-1,1),(1,2)):
        as_(bone,4 if bare else 0);rod((0,.26,s*.055),(.012,.145,s*.060),.050,SKIN if bare else trousers,6,.042)
        as_(bone);rod((.012,.15,s*.060),(0,.04,s*.060),.049,boot,6,.043);box((.028,.026,s*.060),(.135,.052,.078),boot)
def torso(kind='shirt'):
    as_(0,1);ring(.235,.335,.088,.098,COAT,8,.82);ring(.335,.445,.098,.118,COAT,8,.76,1.05);ring(.445,.475,.118,.060,'c8c8c8',8,.76,1.05)
    as_(0,2);ring(.232,.272,.101,.099,SASH,8,.86)
    as_(0)
    box((.083,.252,0),(.02,.036,.042),'f0c04e')
    if kind=='coat':
        as_(0,1)
        for i in range(8):
            a=.55+(2*pi-1.1)*i/8;b=.55+(2*pi-1.1)*(i+1)/8;p=lambda t,r,y:v(r*.92*cos(t),y,r*sin(t));tagged(rgb(COAT)*(.86+.08*(i%2)),p(a,.095,.25),p(b,.095,.25),p(b,.150,.115),p(a,.150,.115))
        as_(0)
        for y in(.31,.355,.40):lump((.089,y,.022),(.011,.011,.011),'f0c04e',6)
        for s in(-1,1):rod((-.03,.452,s*.135),(.03,.452,s*.135),.034,'f0c04e',6)
    elif kind=='vest':
        as_(0,4);tagged(SKIN,v(.092,.27,-.035),v(.092,.27,.035),v(.094,.45,.045),v(.094,.45,-.045))
    elif kind=='stripes':
        as_(0)
        for y in(.30,.35,.40):ring(y,y+.022,.101+(y-.3)*.17,.103+(y-.3)*.17,'fbf4e4',8,.80,1.04,cap=False)
    elif kind=='apron':
        as_(0);tagged('8a5a3c',v(.095,.16,-.075),v(.095,.16,.075),v(.092,.42,.055),v(.092,.42,-.055))
    elif kind=='dress':
        as_(0,1);ring(.06,.24,.170,.092,'d8d8d8',9,.95);as_(0);tagged('fbf4e4',v(.168,.07,-.065),v(.168,.07,.065),v(.09,.30,.045),v(.09,.30,-.045))
def arms(sleeve=True,cuff=None):
    for s,bone in((-1,3),(1,4)):
        as_(bone,1 if sleeve else 4);rod((0,.432,s*.128),(.012,.335,s*.148),.044,COAT if sleeve else SKIN,6,.037)
        as_(bone,1 if sleeve and cuff else 4);rod((.012,.335,s*.148),(.055,.262,s*.143),.034,COAT if sleeve and cuff else SKIN,6,.030)
        if cuff:as_(bone);rod((.040,.290,s*.145),(.055,.262,s*.143),.044,cuff,6,.044)
        as_(bone,4);lump((.066,.243,s*.142),(.036,.036,.034),SKIN,8)
def head(beard=None,hair=None,patch=False,lash=False):
    as_(5,4);ring(.462,.505,.040,.044,'c8c8c8',6,cap=False);ring(.495,.535,.050,.082,SKIN,8,1.,.93,.008);ring(.535,.600,.082,.084,SKIN,8,1.,.93,.008);ring(.600,.645,.084,.050,SKIN,8,1.,.93,.008)
    lump((.096,.556,0),(.022,.020,.017),SKIN,6)
    for s in(-1,1):lump((.0,.560,s*.082),(.018,.024,.012),'dcdcdc',6)
    as_(5)
    for s in(-1,1):
        if patch and s==1:tagged('1c1a22',v(.088,.552,s*.014),v(.076,.552,s*.050),v(.074,.592,s*.050),v(.088,.592,s*.014));continue
        box((.086,.572,s*.032),(.014,.024,.016),'1c1a22');box((.088,.594,s*.032),(.016,.008,.030),hair or '3a2a22')
    if beard:
        for z in(-.045,-.015,.015,.045):rod((.070,.528,z),(.082-abs(z)*.3,.455+abs(z)*.6,z*.8),.026,beard,5,.006)
        rod((.092,.536,-.045),(.092,.536,.045),.014,beard,5)
    if hair:ring(.545,.622,.092,.090,hair,8,.86,.98,-.016,cap=False);ring(.622,.655,.090,.040,hair,8,.86,.98,-.016)
def done(name):save('crew_'+name)
def tricorn(c='e8e8e8',trim='f0c04e',plume='f4f0e4'):
    as_(5,3);ring(.622,.700,.086,.066,c,8);n=12
    P=[(v(.150*cos(a)*(1+.10*cos(3*a)),.640+.050*(.5-.5*cos(3*a+pi))+.0,.150*sin(a)*(1+.10*cos(3*a))),v(.082*cos(a),.632,.082*sin(a))) for a in np.arange(n)*tau/n]
    for i in range(n):tagged(rgb(c)*(.82+.10*(i%2)),P[i-1][1],P[i-1][0],P[i][0],P[i][1])
    as_(5)
    for i in range(n):rod(P[i-1][0],P[i][0],.009,trim,4,caps=False)
    curve([v(-.02,.655,.10),v(-.07,.745,.12),v(-.15,.770,.10),v(-.21,.735,.08)],.024,plume,5)
def bandana(knot=True):
    as_(5,3);ring(.592,.632,.092,.090,HAT,8,.97,.96,.004,cap=False);ring(.632,.662,.090,.045,'d0d0d0',8,.97,.96,.004)
    if knot:rod((-.085,.606,0),(-.150,.560,.030),.022,HAT,5,.010);rod((-.085,.606,0),(-.140,.590,-.040),.020,HAT,5,.008)
R.seed(77)
# Captain: long coat with gold, tricorn and plume, sabre at the hip
legs('efe6d0','2a1e1a');torso('coat');arms(True,'f0c04e');head('5a3422');tricorn();as_(0);rod((-.02,.262,-.115),(-.19,.135,-.135),.013,'c9d3da',5,.006);rod((.0,.275,-.115),(-.025,.258,-.115),.026,'f0c04e',6);done('captain')
# Gunner: open vest, bandana, rammer
legs('6a5a4a','3a2820');torso('vest');arms(False);head('2e2420','2e2420');bandana();as_(6);rod((.066,.20,.142),(.066,.20+.50,.142),.012,'9b683d',5);rod((.066,.67,.142),(.066,.75,.142),.034,'d8cbb2',7);done('gunner')
# Deckhand: striped shirt and knitted cap
legs('38506e',bare=False);torso('stripes');arms(True);head(None,'6b3f22');as_(5,3);ring(.600,.640,.094,.092,HAT,8,cap=False);ring(.640,.700,.092,.030,'d4d4d4',8,x=-.008);as_(5);lump((-.02,.705,0),(.022,.022,.022),'fbf4e4',7);done('hand')
# Lookout: spyglass and a short cape
legs('5a4a3a');torso('shirt');arms(True);head('8a5a2c','8a5a2c',patch=True);bandana(False)
as_(0,2);[tagged(rgb(SASH)*(.85+.1*(i%2)),v(-.060,.462,-.10+.05*i),v(-.060,.462,-.05+.05*i),v(-.135,.23,-.07+.065*i),v(-.135,.23,-.135+.065*i)) for i in range(4)]
as_(6);rod((.05,.243,.142),(.16,.243,.142),.022,'f0c04e',7,.027);rod((.16,.243,.142),(.25,.243,.142),.028,'5a3a28',7,.033);done('lookout')
# Archer: hood, bow in the left hand, quiver
legs('3f4a3a','4a3426');torso('shirt');arms(True,'6b4226');head(None,'4a3020');as_(5,3);ring(.515,.625,.104,.100,HAT,8,.90,1.,-.018,cap=False);ring(.625,.690,.100,.022,'d4d4d4',8,.90,1.,-.022)
as_(3);pts=[v(.080+.085*(1-(j/4.)**2),.243+.062*j,-.142) for j in range(-4,5)];curve(pts,.014,'c08040',5);[rod(p,(.080,.243,-.142),.004,'fff3d8',3,caps=False) for p in(pts[0],pts[-1])]
as_(0);rod((-.105,.27,.045),(-.120,.47,-.045),.040,'7a4426',6,.046);[rod((-.120,.45,-.045),(-.128+.02*i,.545,-.075+.03*i),.008,('e2453a','fff3d8','f0c04e')[i],4,.015) for i in range(3)];done('archer')
# Townsfolk: smith, carpenter's mate with a load, market woman
legs('4a4a52');torso('apron');arms(False);head('8a3a1c');as_(5,3);ring(.612,.655,.090,.055,HAT,8);as_(6);rod((.066,.16,.142),(.066,.40,.142),.013,'9b683d',5);box((.066,.41,.142),(.12,.062,.062),'5a5c68');done('smith')
legs('5a4a3a');torso('stripes');arms(True);head(None,'2e2420');bandana();as_(0);box((.195,.335,0),(.20,.17,.25),'b98149');[box((.195,.335,z),(.21,.18,.022),'e0ac62') for z in(-.10,.10)];done('porter')
legs('8a5a4a','5a3426');torso('dress');arms(True);head(None,'8a4a22');as_(5);lump((-.085,.62,0),(.050,.048,.048),'8a4a22',9);as_(5,3);ring(.628,.650,.150,.146,HAT,10);ring(.650,.692,.080,.062,'d4d4d4',8);as_(6);rod((.066,.150,.142),(.066,.215,.142),.055,'c08a50',8,.075);[lump((.066+.03*cos(q),.226,.142+.03*sin(q)),(.026,.024,.026),c,6) for q,c in((0,'e2453a'),(2,'f0c04e'),(4,'7fb53c'))];done('woman')
# The two other bows. Short: a thick horn recurve. Long: taller than the archer, held at its lower third.
def bowman(name,kind):
    legs('3f4a3a','4a3426');torso('shirt');arms(True,'6b4226');head(None,'4a3020');as_(5,3);ring(.515,.625,.104,.100,HAT,8,.90,1.,-.018,cap=False);ring(.625,.690,.100,.022,'d4d4d4',8,.90,1.,-.022)
    as_(3);g=.243
    if kind==1:
        pts=[v(.080+.105*(1-(j/3.)**2)+.060*max(0,abs(j)-2),g+.058*j,-.142) for j in range(-3,4)];curve(pts,.024,'7a3a20',5)
        for s in(-1,1):rod((pts[3+3*s]),pts[3+3*s]+v(.045,.030*s,0),.020,'f4ead0',5,.006)
        rod(pts[2],pts[4],.030,'e0a93a',6)
    else:
        q=np.linspace(-.20,.50,10);top=.50;low=-.20;pts=[v(.070+.120*(1-((y-.15)/.35)**2),g+y,-.142) for y in q];curve(pts,.016,'e0b060',5)
        for k in(1,3,6,8):rod(pts[k]-Y*.010,pts[k]+Y*.010,.024,'8a2a20',5)
        rod(v(pts[3][0],g-.035,-.142),v(pts[3][0],g+.035,-.142),.026,'5a2a18',6)
    string=(.080,g,-.142) if kind==1 else (.062,g+.04,-.142);[rod(p,string,.004,'fff3d8',3,caps=False) for p in(pts[0],pts[-1])]
    as_(0);rod((-.105,.27,.045),(-.120,.47 if kind==1 else .54,-.045),.040,'7a4426' if kind==1 else '3a5a4a',6,.046);[rod((-.120,.45,-.045),(-.128+.02*i,.545+.07*(kind==2),-.075+.03*i),.008,('e2453a','fff3d8','f0c04e')[i],4,.015) for i in range(3)];done(name)
R.seed(78)
bowman('archer1',1);bowman('archer2',2)
