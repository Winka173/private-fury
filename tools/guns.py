"""Deck guns that match their icons, four kinds in four qualities, and the fifteen unique weapons as deck pieces.
python tools/guns.py, then bake.gd -- gun_  and  -- unique_
Muzzle toward +x, wheels on y=-.08, barrel axis near y=.26. Alpha names the stuff for bronze.gdshader:
0 wood, 1 iron, 2 brass, 3 enamel, 4 own light, 5 bone and stone, 6 ice and glass, 7 cloth and flesh. times 32."""
import geometry as geo
from geometry import *
STUFF=[0];real=geo.face
def tagged(c,*verts,wind=0):real(c,*verts,wind=STUFF[0]*32)
geo.face=tagged
WOOD,IRON,BRASS,ENAMEL,GLOW,BONE,ICE,SOFT=range(8)
def stuff(k):STUFF[0]=k
R.seed(9)
#         barrel     bands     cheeks    accent
LOOK=[('454b58','c9983a','8a532c','6b3d20'),('2f5f9e','cfe6f7','7a4a2a','3fa3ff'),('5a2f86','f0b83c','4a2a3a','d07bff'),('d9962a','fff0b0','5a1f16','ff7a1e')]
def lathe(rows,c,n=12,y=.26,z=0,turn=0.,at_=(0,0)):
    """Rings along the barrel: (x, radius). turn lifts the muzzle about at_."""
    P=[]
    for x,r in rows:
        ring=[]
        for i in range(n):
            a=i*tau/n;p=np.array([x,y+r*cos(a),z+r*sin(a)]);dx,dy=p[0]-at_[0],p[1]-at_[1];ring.append(v(at_[0]+dx*cos(turn)-dy*sin(turn),at_[1]+dx*sin(turn)+dy*cos(turn),p[2]))
        P.append(ring)
    for a,b in zip(P,P[1:]):
        for i in range(n):tagged(rgb(c)*(1.05 if i%2 else .95),a[i-1],b[i-1],b[i],a[i])
    return P
def disc(ring,c,flip=False):tagged(c,*(ring[::-1] if flip else ring))
def wheel(x,z,r,c,rim,n=9):
    s=np.sign(z);stuff(WOOD);rod((x,-.08+r,z),(x,-.08+r,z+s*.045),r*.92,c,n);stuff(IRON);rod((x,-.08+r,z+s*.004),(x,-.08+r,z+s*.040),r,rim,n,caps=False);stuff(BRASS);rod((x,-.08+r,z+s*.040),(x,-.08+r,z+s*.066),r*.34,'d8a53c',7)
def carriage(q,l=.44,w=.115,h=.20):
    bar,band,wood,acc=LOOK[q]
    for s in(-1,1):
        stuff(WOOD);z=s*w
        for k,(x0,x1,top) in enumerate(((-.21,-.05,h*.62),(-.05,.10,h*.86),(.10,-.21+l,h*1.12))):box(((x0+x1)/2,(top+.0)/2-.005,z),(x1-x0+.004,top,.040),rgb(wood)*(1.+.06*k))
        for x in(-.145,.16):wheel(x,s*(w+.028),.082,wood,'33343f')
        if q:stuff(ENAMEL if q<3 else BRASS);box((.0,.055,z+s*.023),(.26,.030,.008),acc if q<3 else band);stuff(BRASS);[rod((x,.055,z+s*.022),(x,.055,z+s*.034),.017,band,6) for x in(-.10,.03,.14)]
    stuff(WOOD);box((-.03,.03,0),(.34,.035,w*2),rgb(wood)*.8)
def crown(x,y,r,q,turn=0.,o=(0,0),n=8):
    """The best pieces wear a crown of flames, the violet ones a collar of teeth."""
    if q<2:return
    stuff(GLOW if q==3 else BRASS)
    for i in range(n):
        a=i*tau/n;p=lambda x_,r_:(lambda dx,dy:v(o[0]+dx*cos(turn)-dy*sin(turn),o[1]+dx*sin(turn)+dy*cos(turn),r_*sin(a)))(x_-o[0],y+r_*cos(a)-o[1])
        rod(p(x-.02,r*.98),p(x+(.03 if q==2 else -.12),r*(1.32 if q==2 else 1.50)),.020 if q==2 else .026,('f0b83c','ffb03a')[q-2],4,.003)
def runes(rows,y,q,turn=0.,o=(0,0)):
    if q==0:return
    stuff(ENAMEL if q<3 else GLOW)
    for x,r in rows:lathe([(x-.020,r+.004),(x+.020,r+.004)],LOOK[q][3],12,y,0,turn,o)
def shot(kind,q):
    bar,band,wood,acc=LOOK[q];M=BRASS if q==3 else (ENAMEL if q else IRON)
    if kind==0:
        carriage(q);stuff(M);P=lathe([(-.235,.02),(-.225,.092),(-.12,.100),(.04,.092),(.24,.074),(.415,.066)],bar);stuff(BRASS)
        for x,r in((-.215,.104),(-.075,.106),(.10,.098),(.27,.084)):lathe([(x-.016,r-.012),(x-.012,r),(x+.012,r),(x+.016,r-.012)],band)
        L=lathe([(.395,.066),(.425,.098),(.462,.100),(.470,.060)],band);stuff(IRON);disc(L[-1],'0e0f16');stuff(BRASS);lump(v(-.262,.26,0),(.032,.032,.032),band,8);runes(((.015,.095),(.185,.082)),.26,q);crown(.43,.26,.098,q)
    elif kind==1:
        carriage(q,w=.125)
        for i,(y,z) in enumerate(((.225,-.068),(.225,.068),(.330,-.068),(.330,.068),(.278,0))):
            stuff(M);lathe([(-.20,.015),(-.195,.043),(.10,.040),(.40,.036)],bar,8,y,z);stuff(BRASS);L=lathe([(.385,.036),(.40,.050),(.435,.050),(.440,.030)],band,8,y,z);stuff(IRON);disc(L[-1],'0e0f16')
        for x in(-.13,.06,.25):
            stuff(BRASS);box((x,.278,0),(.030,.215,.235),band)
            if q:stuff(ENAMEL if q<3 else GLOW);box((x,.392,0),(.034,.022,.12),acc)
        stuff(WOOD);rod((-.20,.30,0),(-.33,.36,0),.020,wood,6);stuff(BRASS);lump(v(-.345,.367,0),(.032,.032,.032),band,8);crown(.40,.278,.115,q)
    elif kind==2:
        carriage(q,w=.125);stuff(M);lathe([(-.225,.03),(-.215,.120),(-.08,.128),(.06,.122),(.17,.120),(.27,.150)],bar,14,.275);stuff(BRASS)
        for x,r in((-.19,.132),(-.03,.137),(.13,.130)):lathe([(x-.016,r-.010),(x-.012,r),(x+.012,r),(x+.016,r-.010)],band,14,.275)
        L=lathe([(.255,.150),(.350,.215),(.385,.222),(.392,.186),(.330,.150)],band,14,.275);stuff(IRON);disc(L[-1],'11121a')
        stuff(BONE)
        for i in range(7):a=i*tau/6;rr=0 if i==6 else .085;lump(v(.355,.275+rr*cos(a),rr*sin(a)),(.040,.040,.040),'d8dee6',9)
        runes(((.05,.126),),.275,q);crown(.36,.275,.215,q,n=10);stuff(BRASS);lump(v(-.255,.275,0),(.038,.038,.038),band,8)
    else:
        t=.95;o=(.02,.17);stuff(IRON);box((.02,-.055,0),(.50,.05,.36),'33343f');stuff(WOOD);box((.02,-.005,0),(.46,.055,.32),wood)
        for s in(-1,1):
            tagged(rgb(wood)*1.1,v(-.17,.02,s*.165),v(.21,.02,s*.165),v(.13,.26,s*.165),v(-.07,.26,s*.165));tagged(rgb(wood)*1.1,v(-.17,.02,s*.125),v(.21,.02,s*.125),v(.13,.26,s*.125),v(-.07,.26,s*.125))
            for a,b in((v(-.17,.02,0),v(-.07,.26,0)),(v(-.07,.26,0),v(.13,.26,0)),(v(.13,.26,0),v(.21,.02,0))):tagged(rgb(wood)*.9,a+Z*s*.125,a+Z*s*.165,b+Z*s*.165,b+Z*s*.125)
        stuff(BRASS);[rod((.03,.19,s*.16),(.03,.19,s*.20),.046,band,8) for s in(-1,1)]
        stuff(M);lathe([(-.17,.03),(-.155,.105),(-.06,.128),(.12,.130),(.20,.135)],bar,14,.17,0,t,o);stuff(BRASS)
        for x,r in((-.09,.130),(.07,.140)):lathe([(x-.016,r-.010),(x-.012,r),(x+.012,r),(x+.016,r-.010)],band,14,.17,0,t,o)
        L=lathe([(.185,.135),(.215,.172),(.262,.176),(.270,.120),(.235,.112)],band,14,.17,0,t,o);stuff(IRON);disc(L[-1],'0e0f16');runes(((-.01,.134),),.17,q,t,o);crown(.24,.17,.17,q,t,o)
    save('gun_%d_%d'%(kind,q))
for k in range(4):
    for q in range(4):shot(k,q)
# ------------------------------------------------------------------ unique weapons, about .6 tall, standing on y=0
def ball(p,r,c,n=10):lump(np.array(p,float),(r,r,r) if np.isscalar(r) else r,c,n*2)
def pivot(c='5a3a28'):
    stuff(WOOD);rod((0,0,0),(0,.10,0),.17,c,9,.13);stuff(IRON);rod((0,.10,0),(0,.22,0),.045,'3a3c48',7)
    for s in(-1,1):rod((0,.20,0),(0,.33,s*.10),.022,'3a3c48',5)
def swivel(c,band,n=11):
    M=STUFF[0];lathe([(-.24,.03),(-.23,.085),(-.02,.082),(.26,.062)],c,n,.35);stuff(BRASS)
    for x,r in((-.19,.096),(-.02,.093),(.15,.082)):lathe([(x-.015,r-.01),(x-.011,r),(x+.011,r),(x+.015,r-.01)],band,n,.35)
    L=lathe([(.24,.062),(.27,.088),(.31,.088),(.315,.055)],band,n,.35);stuff(IRON);disc(L[-1],'0e0f16');stuff(M)
def flame(x,y,z,s=1.,d=(1,.35,0)):
    stuff(GLOW);d=np.array(d,float);p=v(x,y,z)
    for a,b,c in((0,.17,'ff6a1c'),(.05,.12,'ffb03a'),(.08,.07,'fff0a0')):rod(p+d*a*s,p+d*(.12+a)*s,b*.62*s,c,6,b*.75*s,caps=False);rod(p+d*(.12+a)*s,p+d*(.42-a)*s,b*.75*s,c,6,.004,caps=False)
def u0():pivot();stuff(BRASS);lathe([(-.26,.10),(-.25,.13),(-.02,.12),(.10,.07),(.24,.055),(.28,.075),(.30,.072)],'d39a42',11,.35);stuff(IRON);[lathe([(x-.02,.136),(x+.02,.134)],'44464f',11,.35) for x in(-.18,-.06)];flame(.29,.35,0,.9)
def u1():
    stuff(ICE);rod((0,.02,0),(0,.14,0),.15,'8fd4ee',10,.24);rod((0,.14,0),(0,.30,0),.24,'a9e4f7',10,.13);rod((0,.30,0),(0,.48,0),.075,'c4f0fb',9,.070);stuff(BRASS);rod((0,.29,0),(0,.33,0),.10,'d8a53c',9);stuff(WOOD);rod((0,.47,0),(0,.57,0),.062,'b87545',8);stuff(ICE)
    for i in range(6):a=i*tau/6;rod((.14*cos(a),.05,.14*sin(a)),(.34*cos(a),.18+.08*(i%2),.34*sin(a)),.055,'eafaff',5,.004)
def u2():
    stuff(BRASS);G='e0a93a';rod((0,.06,0),(0,.62,0),.040,G,7);rod((0,.52,-.18),(0,.52,.18),.028,G,6);curve([v(0,.72+.065*cos(a),.065*sin(a)) for a in np.linspace(0,tau,9)],.022,G,5);P=[v(0,.30-.27*cos(a),.30*sin(a)) for a in np.linspace(-1.35,1.35,9)];curve(P,.045,G,6)
    for s,p in((-1,P[0]),(1,P[-1])):rod(p-Y*.03,p+Y*.13,.085,G,4,.004)
    stuff(BONE);ball((.05,.30,0),(.05,.065,.055),'f3e6c8')
def u3():
    def mine(x,y,z,r):
        stuff(IRON);ball((x,y,z),r,'3f4352',14);stuff(BRASS)
        for i in range(12):h=1-2*(i+.5)/12;a=i*2.4;q=v(cos(a)*sqrt(1-h*h),h,sin(a)*sqrt(1-h*h));rod(v(x,y,z)+q*r*.85,v(x,y,z)+q*r*1.45,r*.17,'d8a53c',5,.004)
    mine(0,.27,0,.19);stuff(ENAMEL);rod((0,.25,0),(0,.29,0),.196,'d3342c',12,caps=False);mine(.27,.09,.14,.075);mine(-.20,.08,.23,.065);mine(.16,.08,-.25,.07)
def u4():
    stuff(BRASS);G='e0a93a';curve([v(0,.44+.20*cos(a),.17*sin(a)) for a in np.linspace(0,tau,13)],.030,G,6);rod((0,.25,0),(0,.02,0),.034,G,7,.028);ball((0,.02,0),.045,G);stuff(ICE);tagged('bfe6ee',*[v(0,.44+.18*cos(a),.15*sin(a)) for a in np.arange(12)*tau/12]);stuff(ENAMEL);ball((0,.67,0),.045,'e2453a');stuff(SOFT);[curve([v(.02,.24,0),v(.04,.20,s*.13),v(.02,.30,s*.25)],.018,'1f9a86',5) for s in(-1,1)]
def u5():
    stuff(WOOD);rod((0,0,0),(0,.95,0),.028,'8a5a34',6);stuff(BRASS);ball((0,.97,0),.045,'f0c04e');stuff(SOFT)
    f=lambda t,q:v(-.03-.52*t,.90-.36*q-.03*sin(t*6),.045*sin(t*7));n=6
    for i in range(n):
        for j in range(3):tagged('23242e',f(i/n,j/3),f((i+1)/n,j/3),f((i+1)/n,(j+1)/3+(.08*(i%2) if j==2 else 0)),f(i/n,(j+1)/3+(.08*((i+1)%2) if j==2 else 0)))
    stuff(BONE);[ball((-.28,.74,s*.055),(.085,.085,.012),'f6efdc') for s in(-1,1)];stuff(IRON);[ball((-.28+q,.755,s*.068),(.020,.024,.006),'14151c',6) for q in(-.032,.032) for s in(-1,1)]
def u6():
    stuff(BRASS);rod((0,0,0),(0,.09,0),.19,'b8693a',10,.17)
    for i in range(7):y=.11+.052*i;rod((0,y,0),(0,y+.030,0),.145-.011*i,'d07a42',10,.140-.011*i)
    stuff(IRON);rod((0,.46,0),(0,.54,0),.045,'454754',7);stuff(GLOW);ball((0,.61,0),.085,'dff4ff',12)
    for a in(.3,2.3,4.4):p=[v(.08*cos(a),.61,.08*sin(a)),v(.17*cos(a),.67,.17*sin(a)),v(.21*cos(a+.2),.60,.21*sin(a+.2)),v(.32*cos(a),.68,.32*sin(a))];curve(p,.011,'bfe8ff',4)
def u7():
    stuff(WOOD)
    for a,b,q,p in((0,.16,.15,.19),(.16,.32,.19,.19),(.32,.48,.19,.155)):rod((0,a,0),(0,b,0),q,'56643a',10,p)
    stuff(IRON);[rod((0,y,0),(0,y+.035,0),r,'3a3c48',10,caps=False) for y,r in((.05,.175),(.15,.196),(.30,.196),(.41,.176))];stuff(GLOW);rod((0,.475,0),(0,.505,0),.15,'8cff3a',10,.13)
    for a,l in((.2,.24),(1.0,.12),(-.6,.17)):rod((.165*cos(a),.49,.165*sin(a)),(.20*cos(a),.49-l,.20*sin(a)),.030,'7be82e',5,.022)
    ball((.06,.57,.03),.045,'a8ff5a');ball((-.08,.66,-.05),.028,'a8ff5a');stuff(BONE);ball((.19,.25,.0),(.035,.055,.05),'f3e6c8')
def u8():
    for s in(-1,1):
        stuff(BONE);P=[v(.02+.10*abs(cos(a)),.30+s*(.05+.20*abs(cos(a))**.7),.30*sin(a)) for a in np.linspace(-1.5,1.5,11)];curve(P,.050,'e8dcc0',6)
        for a in np.linspace(-1.2,1.2,9):p=v(.02+.10*cos(a),.30+s*(.05+.20*cos(a)**.7),.30*sin(a));rod(p,p-Y*s*(.10+.05*cos(a)),.034,'ffffff',4,.003)
    stuff(WOOD);rod((-.06,0,0),(-.06,.55,0),.035,'8a5a34',6)
def u9():
    pivot();stuff(IRON);swivel('3f4352','d8a53c');stuff(SOFT);P=[v(-.16+.36*t,.35+.125*cos(t*9.5),.125*sin(t*9.5)) for t in np.linspace(0,1,17)]+[v(.22,.52,.06),v(.25,.64,.02),v(.18,.70,-.03)];n=len(P)
    for i in range(n-1):rod(P[i],P[i+1],.042*(1-.6*i/n),'a5308f',6,.042*(1-.6*(i+1)/n),caps=False)
    [ball(P[i]+(P[i]-v(P[i][0],.35,0))*.32,.022,'ffc0d0',5) for i in range(1,16,2)]
def u10():
    pivot('3f5a70');stuff(ICE);swivel('7cc6ea','d8a53c');stuff(ICE)
    for i in range(6):x=-.20+.075*i;rod((x+.02,.42,0),(x-.05,.55-.012*i,0),.038,'d9f4ff',4,.003)
    for s in(-1,1):rod((.10,.42,s*.03),(-.06,.60,s*.13),.026,'f2fbff',5,.003)
    for a in range(5):rod((.31,.35,0),(.45,.35+.07*cos(a*1.257),.07*sin(a*1.257)),.026,'ffffff',4,.003)
def u11():
    pivot('6b2a1a');stuff(BRASS);swivel('e0a02c','fff0b0');stuff(SOFT)
    for i in range(9):a=(i-4)*.26;rod((-.10,.42,.02*(i-4)),(-.36-.02*(i%3),.66-.05*abs(i-4),.34*sin(a)),.030,('ff5a1c','ffb52e','e02f16')[i%3],4,.004)
    flame(.31,.35,0,.72)
def u12():
    stuff(IRON);rod((0,0,0),(0,.07,0),.17,'3a3c48',9,.15);rod((0,.46,0),(0,.60,0),.20,'4a4d5a',9,.05);stuff(BRASS);[rod((.125*cos(a),.07,.125*sin(a)),(.125*cos(a),.46,.125*sin(a)),.014,'d8a53c',5) for a in np.arange(5)*tau/5];curve([v(0,.66+.055*cos(a),.055*sin(a)) for a in np.linspace(0,tau,8)],.014,'d8a53c',5)
    stuff(GLOW);rod((0,.10,0),(0,.22,0),.02,'5fe8d8',7,.085);rod((0,.22,0),(0,.42,0),.085,'8ffff0',7,.004)
def u13():
    stuff(BRASS);G='f0c04e';rod((0,0,0),(0,.62,0),.028,G,7);curve([v(0,.60+.17*(1-cos(a)),.17*sin(a)) for a in np.linspace(-1.5,1.5,9)],.026,G,6)
    for z,y in((-.17,.76),(0,.62),(.17,.76)):rod((0,y,z),(0,y+.10,z),.024,G,6);rod((0,y+.09,z),(0,y+.27,z),.055,'ffe08a',4,.003)
    stuff(GLOW);curve([v(.02,.93,-.17),v(.05,.86,-.09),v(.03,.96,0),v(.05,.87,.09),v(.02,.94,.17)],.011,'d6f0ff',4);curve([v(0,.70,.17),v(.05,.60,.26),v(-.02,.54,.22),v(.04,.44,.32)],.010,'d6f0ff',4)
def u14():
    stuff(ENAMEL);rows=[(.02,.02),(.14,.13),(.34,.22),(.52,.20),(.66,.09),(.70,.01)];n=10;pr=None
    for y,r in rows:
        ring=[v(.075*cos(a)*r/.22,y,r*sin(a)) for a in np.arange(n)*tau/n]
        if pr:[tagged(rgb('5b2f92')*(1.12 if i%2 else .88),pr[i-1],ring[i-1],ring[i],pr[i]) for i in range(n)]
        pr=ring
    stuff(GLOW)
    for s in(-1,1):
        for y,zs in((.52,(-.09,0,.09)),(.38,(-.10,0,.10)),(.24,(0,))):
            for z in zs:curve([v(s*.080,y+.05,z-.045),v(s*.088,y-.02,z-.02),v(s*.088,y-.02,z+.02),v(s*.080,y+.05,z+.045)],.010,'ff9af4',4)
    stuff(BRASS);rod((0,-.0,0),(0,.05,0),.10,'d8a53c',8,.07)
for i in range(15):globals()['u%d'%i]();save('unique_%d'%i)
