"""Sculpt the six sea creatures in layered scale, fin and feather strips."""
from geometry import *
R.seed(82)
ivory='fceac7'
ink='12152a'
gold='e9ac41'

def ball(p,r,c,n=16,m=9):
    def pt(a,j):
        b=pi*(j/m-.5)
        return p+v(cos(a)*cos(b),sin(b),sin(a)*cos(b))*r
    for i in range(n):
        a,b=i*tau/n,(i+1)*tau/n
        for j in range(m):
            col=rgb(c)*(.78+.22*j/m+rand(-.025,.025))
            face(col,pt(a,j),pt(a,j+1),pt(b,j+1),pt(b,j))

def tooth(p,q,r,c=ivory):rod(p,q,r,c,7,.008)
def eye(p,s,size,col):
    for off,r,c in [(0,(.4,.26,.13),ink),(.06,(.28,.205,.119),col),(.14,(.077,.186,.05),ink),(.176,(.037,.066,.022),ivory)]:
        ball(p+Z*off*s*size,np.array(r)*size,c,12,6)
    rod(p+v(-.46,.33,.05*s)*size,p+v(.42,.065,.08*s)*size,.105*size,ink,7,.052*size)

def shark():
    rows=[(-4,.99,.05,.05),(-3.4,.92,.3,.27),(-2.2,.84,.61,.76),(-1,1.,1.07,1.),(.5,1.15,1.19,1.13),(1.4,1.08,1.08,1.04),(2.28,.99,.8,.81),(3.1,.93,.32,.33),(3.5,.91,.08,.06)]
    def pt(i,a):
        x,y,w,h=rows[i]
        return v(x,y+cos(a)*h,sin(a)*w)
    for i in range(1,len(rows)):
        for j in range(24):
            a,b=j*tau/24,(j+1)*tau/24
            c='b8c9cb' if cos(a+.13)<-.29 else ('25446a' if cos(a+.13)>.43 else '456784')
            face(rgb(c)*rand(.87,1.08),pt(i-1,a),pt(i-1,b),pt(i,b),pt(i,a))
    for s in (-1,1):
        eye(v(2.17,1.27,s*.808),s,.74,'f6963c')
        face('25446a',v(.68,1.2,s*.92),v(-1.45,.45,s*3.1),v(-.7,1.1,s*.87))
        for j in range(4):
            x=1.12-j*.24
            rod(v(x,1.49,s*1.1),v(x-.12,.86,s*1.14),.044,ink)
        face(ink,v(1.44,.88,s*1.1),v(2.9,.85,s*.55),v(2.35,.25,s*.91),v(1.8,.52,s*1.07))
        for j in range(10):
            t=j*.112
            p=v(1.55+t*1.29,.855,s*(1.14-.51*t))
            tooth(p,p+v(.035,-.14-.12*sin(pi*t),0),.07)
        face('1c3753',v(-1.23,1.8,s*.16),v(-1.17,3.52,0),v(.2,2.1,s*.075))
        face('305173',v(-3.39,.96,s*.14),v(-4.76,2.58,0),v(-3.73,.92,0),v(-4.27,-.3,0))

def bird():
    ball((0,1.43,0),(1.54,.87,.75),'ac2614')
    rod((.54,1.42,0),(1.42,2.93,0),.72,'dc4415',12,.37)
    ball((1.56,2.95,0),(.67,.56,.52),'f65f13')
    tooth((2.,2.9,0),(2.88,2.57,0),.32,gold)
    for j in range(-3,4):
        tooth((1.46,3.21,.1*j),(.38,4.1-.12*abs(j),.14*j),.157,pick([gold,'ff6221','a93113']))
        tooth((-1.,1.25,.15*j),(-4.7+.19*abs(j),1.33+.8*cos(j),j*.62),.355,pick([gold,'ff6221','a93113']))
    for s in (-1,1):
        eye(v(1.84,3.08,.44*s),s,.64,'fff488')
        for tier in range(3):
            for j in range(17):
                t=j/16.
                a=v(.78-t*2.,1.83-.49*t+.18*tier,s*.38)
                b=v(1.-t*3.98,3.72-t*3.57+.3*sin(t*6.),s*(4.47-t*1.8))*(1.-tier*.2)+a*tier*.2
                q=a*.6+b*.4+Y*(.7-.1*tier)
                offset=v(.18,.175,0)
                for k in (-1,1):
                    face(rgb(['a82c1a','ee5417','f5a325'][tier])*rand(.82,1.16),a,q+offset*k,b,q+Y*.16)
                rod(q,b,.058,ivory if tier==2 else gold,5,.005)

def serpent(dark):
    c,edge,accent=('34235d','9955cb','f94c98') if dark else ('217d9c','97eaff','c7fcff')
    def pt(j):
        t=j/27
        return v(-4.+5.6*t,.42+sin(2.3*pi*t)*.62+2.28*t**5,1.6*sin(t*7.8)-1.37*t**5)
    for i in range(27):
        a,b=pt(i),pt(i+1)
        radius=.21+.54*sin(i*.077)
        rod(a,b,radius,c,12,radius*1.01)
        if i%2==0:tooth(a+Y*radius*.6,a+v(-.56,radius*1.97,0),radius*.37,edge)
        for s in [-1,1]:
            q=a+v(0,.42,.82*s)*radius
            tooth(q,q+v(-.39,.23,.18*s),.175,edge if i%3 else accent)
    p=pt(27)
    ball(p,(.99,.75,.81),c)
    ball(p+v(.87,-.04,0),(.84,.33,.55),edge)
    ball(p+v(.79,-.65,0),(.91,.162,.52),c)
    for s in [-1,1]:
        eye(p+v(.37,.245,.66*s),s,.95,accent)
        for j in range(7):
            q=p+v(.45+.173*j,-.21,s*.45)
            tooth(q,q-Y*(.23+.12*(j%2)),.092)
            a=p+v(-.53,.46-j*.165,.43*s)
            tooth(a,a+v(-.86,1.12-j*.31,s*(1.04-.077*j)),.26,edge)
        tooth(p+v(-.28,.52,.45*s),p+v(-1.07,1.82,s*.98),.23,gold if dark else ivory)
        if dark:
            for j in range(9):
                rod(v(-1.92+j*.31,1.+.8*sin(j*.5),s*(1.35+.19*j)),v(-1.61+j*.31,1.+.8*sin((j+1)*.5),s*(1.54+.19*j)),.3-j*.029,c,7,.27-j*.029)

def tentacles(king):
    c='15686b' if king else '512054'
    glow='4fffe0' if king else 'ff8d3b'
    ball((0,1.27,0),(1.6,1.73,1.57),c,24,14)
    for s in [-1,1]:
        ball((1.43,1.89,.65*s),(.23,.33,.45),ink)
        ball((1.58,1.9,.64*s),(.16,.227,.32),glow)
        ball((1.71,1.89,.64*s),(.06,.2,.077),ink)
        ball((1.763,1.99,.67*s),(.04,.062,.044),ivory)
        rod((1.61,1.99,.23*s),(1.31,2.32,1.07*s),.09,ink,7,.16)
        for i in range(5):
            q=v(1.49-.067*i,1.43-.11*i,s*(.19+i*.13))
            tooth(q,q+v(.48,-.99-.42*sin(i),.18*s),.156,gold if king else 'a14470')
        for i in range(7):
            p=v(.44-.25*i,2.29,s*.83)
            tooth(p,p+v(-.28,.92+.16*cos(i),.36*s),.22,gold if king else '983e79')
    for j in range(8):
        with at((0,0,0),(j+.5)*tau/8):
            def pt(k):
                t=k/18.
                return v(.95+3.05*t+.42*sin(t*5.9),.61+.39*sin(t*7+j)+t**2*(3.25 if j in (1,2,5,6) else .82),.39*cos(t*7.25+j))
            for k in range(18):
                r=.48-.024*k
                rod(pt(k),pt(k+1),r,c,9,r-.024)
                q=pt(k)+v(0,r*.61,-r*.63)
                if k%2==0:ball(q,(r*.4,r*.39,r*.4),glow,7,4)

for i,sculpt in enumerate([shark,lambda:tentacles(False),lambda:serpent(False),bird,lambda:tentacles(True),lambda:serpent(True)]):
    sculpt()
    save('titan'+str(i))

