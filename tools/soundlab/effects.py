"""Every effect of the game, synthesised in layers. Files end in _0, _1 ... for the variations. Run: python effects.py [key ...]"""
import sys
import numpy as np
import dsp
from dsp import *
import players as I
OUT={}
def sound(count=1,**how):
    def keep(f):
        OUT[f.__name__]=(f,count,how)
        return f
    return keep
def u(a,b):return dsp.rng.uniform(a,b)
def blast(sec,f0,f1,sweep,tail,crack,body,grit=2.2):
    """Powder: shock front (Friedlander pulse), falling body with audible overtones, burning noise, smoke tail."""
    t=T(sec)
    w=.0011/crack
    shock=(1-t/w)*np.exp(-t/w)*(t<w*7)
    p=phase(f1+(f0-f1)*np.exp(-t/sweep))
    tone=np.sin(p)*np.exp(-t/body)+.5*np.sin(1.9*p+.7)*np.exp(-t/(body*.6))+.28*np.sin(2.9*p)*np.exp(-t/(body*.42))
    fire=band(sec,160,1500)*np.exp(-t/(body*.75))*.42+band(sec,1200,6500)*np.exp(-t/(.022/crack))*.55
    smoke=lp(band(sec,90,900),700)*np.clip(t/.05,0,1)*np.exp(-t/tail)*.26*(1+.35*drift(sec,14,1.))
    return drive(shock*1.6+tone*1.05+fire,grit)+smoke
def knock(sec,modes,taus,hit=.004,noise_to=4000,body=1.):
    """Struck wood or iron: damped modes and a contact click."""
    t=T(sec)
    y=sum(np.sin(TAU*f*u(.97,1.03)*t+u(0,6))*np.exp(-t/d)/(1+.35*i) for i,(f,d) in enumerate(zip(modes,taus)))
    return y*body*.5+band(sec,300,noise_to)*np.exp(-t/hit)*.8
def splinters(sec,n,a,b,start=0.,spread=.25):
    y=np.zeros(int(sec*SR))
    for j in range(n):
        at=start+spread*u(0,1)**1.7
        f=u(a,b)
        s=knock(.09,[f,f*1.72,f*2.6],[u(.006,.02),u(.004,.012),.005],.0015,9000)
        i=int(at*SR)
        m=min(len(s),len(y)-i)
        if m>0:y[i:i+m]+=s[:m]*u(.25,1.)*np.exp(-at*3.5)
    return y
def bubbles(sec,rate,a,b,e=None):
    """Rising sine blips: the sound of air leaving water."""
    y=np.zeros(int(sec*SR))
    for j in range(int(rate*sec)):
        at=u(0,sec*.92)
        f=np.exp(u(np.log(a),np.log(b)))
        d=u(.018,.075)*(400/f)**.3
        t=T(d*4)
        s=np.sin(TAU*(f*t+f*u(.8,3.)*t*t))*np.exp(-t/d)*np.clip(t/.002,0,1)
        i=int(at*SR)
        m=min(len(s),len(y)-i)
        y[i:i+m]+=s[:m]*u(.2,1.)*(1. if e is None else e(at))
    return y
def water(sec,impact,attack,fall,heavy):
    t=T(sec)
    e=np.clip(t/attack,0,1)*np.exp(-np.maximum(0,t-attack)/fall)
    sheet=band(sec,420,2600)*e*.55+band(sec,2600,9000)*np.exp(-((t-attack*2.4)/(fall*.9))**2)*.30
    low=band(sec,120,480)*np.exp(-t/(fall*.5))*heavy
    grain=1+.55*np.clip(drift(sec,60,1.),-1.4,2.5)
    slap=band(sec,250,1800)*np.exp(-t/.012)*impact
    return (sheet*grain+low+slap)*np.clip(t/.002,0,1)+bubbles(sec,38,500,2100,lambda a:np.exp(-a/fall))*.35
def voice(sec,f,vowels,rough=0.,breath=.1,scale=1.):
    """A throat with moving formants. f is a curve in Hz, vowels a list of formant sets blended over time."""
    x=saw(f*(1+drift(sec,14,.008)),44,1.)
    if rough:x=x*(1+rough*np.sin(phase(f*.5+3)))+rough*band(sec,200,2500)*.35
    x=x+band(sec,300,6000)*breath
    t=np.linspace(0,1,len(x))
    y=np.zeros(len(x))
    n=len(vowels)
    for i,v in enumerate(vowels):
        w=np.clip(1-abs(t*(n-1)-i),0,1) if n>1 else 1.
        y+=formants(x,[(a*scale,g,q) for a,g,q in v])*w
    return y
AH=[(720,1.,6),(1180,.7,7),(2600,.35,8)];OH=[(460,1.,6),(850,.6,7),(2500,.2,8)];EH=[(560,1.,6),(1750,.6,8),(2600,.4,8)];OO=[(320,1.,6),(720,.35,7),(2300,.1,8)]
def crew(sec,men,f0,shape,vowels,spread=.05,rough=.35):
    y=np.zeros(int((sec+.3)*SR))
    for j in range(men):
        k=2**(u(-4,4)/12)
        at=int(abs(dsp.rng.normal(0,spread))*SR)
        t=T(sec)
        f=curve(sec,shape)*f0*k
        e=np.clip(t/u(.03,.07),0,1)*np.clip((sec-t)/(sec*.45),0,1)**1.4
        s=voice(sec,f,vowels,u(.1,rough),.12,u(.92,1.1))*e
        s=s/(np.std(s)+1e-9)*u(.6,1.)
        m=min(len(s),len(y)-at)
        y[at:at+m]+=s[:m]
    return wet(y,.35,.9)

# --- guns: one voice per type, then a layer for quality ---------------------------
@sound(3,target=-11.5,ceiling=-1.5)
def gun0(i):   # cannon
    return wet(mix(1.3,(blast(1.3,190,62*u(.94,1.06),.035,.34,1.,.17),0,1.),(knock(.3,[310,760],[.05,.03],.004),.075,.12)),.22,1.1,3600)
@sound(4,target=-13.,ceiling=-1.5)
def gun1(i):   # repeater: short, dry, high
    return wet(blast(.5,420*u(.94,1.06),150,.014,.09,2.1,.05,1.7),.12,.6,5000)
@sound(3,target=-11.5,ceiling=-1.5)
def gun2(i):   # cluster shot: a cannon that throws gravel
    return wet(mix(1.2,(blast(1.1,240*u(.95,1.05),84,.024,.25,1.4,.12,2.6),0,1.),(splinters(.6,26,1500,5200,.01,.18),0,.35)),.2,1.,4400)
@sound(3,target=-11.5,ceiling=-1.5)
def gun3(i):   # mortar: a hollow cough, then the shell leaving
    t=T(1.4)
    tube=np.sin(phase(118*u(.95,1.05)+90*np.exp(-t/.03)))*np.exp(-t/.13)+.5*np.sin(phase(262+60*np.exp(-t/.03)))*np.exp(-t/.09)
    whoosh=bp(white(1.4),500,1500)*np.exp(-((t-.22)/.12)**2)*.10
    return wet(blast(1.4,150,52,.05,.42,.7,.2,2.4)+tube*.8+whoosh,.25,1.3,3000)
@sound(2,target=-17.)
def gem1(i):   # blue: a tight steel ring in the report
    t=T(.5)
    return sum(np.sin(TAU*f*u(.99,1.01)*t)*np.exp(-t/d) for f,d in [(1480,.10),(2230,.07),(3710,.04)])*.5+band(.5,2500,8000)*np.exp(-t/.012)
@sound(2,target=-16.)
def gem2(i):   # purple: a growl under it and a harmonic halo
    t=T(.8)
    return drive(np.sin(phase(96+130*np.exp(-t/.04)))*np.exp(-t/.2)+band(.8,300,900)*np.exp(-t/.09)*.4,2.5)*.8+sum(np.sin(TAU*f*t)*np.exp(-t/.16) for f in [740,1110,1660])*.16
@sound(2,target=-15.)
def gem3(i):   # orange: fire that keeps burning after the shot
    t=T(1.1)
    crackle=(dsp.rng.random(len(t))>.9985)*dsp.rng.normal(size=len(t))
    return drive(np.sin(phase(74+150*np.exp(-t/.05)))*np.exp(-t/.26),2.)+band(1.1,350,2400)*np.clip(t/.05,0,1)*np.exp(-t/.26)*.45+bp(crackle,900,6000)*3*np.exp(-t/.4)+sum(np.sin(TAU*f*t)*np.exp(-t/.25) for f in [587,880,1319])*.10
@sound(4,target=-14.)
def gun_far(i):
    x=blast(1.6,120*u(.9,1.1),58,.05,.5,.45,.2,1.6)
    return wet(lp(x,1300,2)+hp(lp(x,2600),500)*.25,.5,1.8,2200)
@sound(3,target=-10.5,ceiling=-2.)
def broadside(i):
    parts=[(blast(1.6,u(170,240),u(56,78),.035,.45,1.,.18),.0+.055*j+u(0,.02),1. if j==0 else .75) for j in range(5)]
    return wet(mix(2.1,*parts,(knock(.6,[140,230,410],[.09,.07,.05],.01,2500),.05,.35)),.3,1.7,3400)
@sound(2,target=-10.5,ceiling=-2.)
def boom(i):   # magazines, big kills
    x=mix(2.8,(blast(2.6,130,46,.09,.8,.8,.34,3.),0,1.),(blast(1.,210,80,.03,.3,1.2,.1),.13,.5),(splinters(1.6,40,350,2400,.1,.9),0,.5),(band(2.4,250,1900)*decay(2.4,.5)*.25,.02,1.))
    return wet(x,.35,2.2,3000)
@sound(3,target=-15.)
def thump(i):  # hull hit felt from inside
    t=T(.6)
    return drive(np.sin(phase(105+120*np.exp(-t/.02)))*np.exp(-t/.11)+.5*np.sin(phase(212+60*np.exp(-t/.02)))*np.exp(-t/.07)+band(.6,120,600)*np.exp(-t/.04)*.4,2.)
# --- impacts ------------------------------------------------------------------------
@sound(5,target=-13.)
def wood(i):
    return wet(mix(.5,(knock(.3,[u(210,300),u(430,560),u(800,1100),1900],[.05,.035,.02,.012],.004,5200),0,1.),(splinters(.4,7,900,4200,.01,.12),0,.5)),.12,.5)
@sound(4,target=-12.)
def wood_big(i):
    return wet(mix(1.,(knock(.6,[u(115,150),u(240,300),u(420,520),960],[.12,.08,.05,.02],.008,3800),0,1.),(splinters(.9,24,350,3600,.01,.4),0,.75),(band(.5,150,900)*decay(.5,.05),0,.5)),.18,.8)
@sound(4,target=-14.)
def iron(i):
    f=u(480,640)
    return wet(knock(.7,[f,f*2.42,f*4.1,f*6.3,f*8.9],[.13,.10,.06,.035,.02],.002,9000),.12,.6)
@sound(3,target=-12.5)
def iron_big(i):
    f=u(170,220)
    return wet(mix(1.3,(knock(1.2,[f,f*2.3,f*3.9,f*5.8,f*9.1,f*13.],[.30,.22,.16,.10,.06,.03],.004,7000,1.3),0,1.),(knock(.3,[130,240],[.07,.05],.01),0,.7)),.2,1.)
@sound(4,target=-15.)
def snap(i):   # rigging and spars
    t=T(.45)
    twang=np.sin(phase(u(240,420)*(1+.35*np.exp(-t/.03))))*np.exp(-t/.07)*.35
    return wet(splinters(.45,9,700,5200,.0,.10)+hp(white(.45),1800)*np.exp(-t/.007)*.35+twang,.15,.5)
@sound(3,target=-17.,fade=.12)
def flyby(i):
    t=T(.75)
    f=curve(.75,[(0,u(980,1150)),(.38,850),(.75,520)])
    e=np.exp(-((t-.36)/.14)**2)
    return (np.sin(phase(f))*.18+ring(white(.75),820,5)*.8+band(.75,400,1400)*.22)*e
@sound(5,target=-15.)
def splash(i):return water(.8,.7,.03,u(.11,.16),.5)
@sound(3,target=-13.)
def splash_big(i):return wet(water(1.7,1.1,.06,u(.28,.36),1.1),.15,1.)
@sound(3,target=-19.,fade=.25)
def wash(i):   # a sheet of water along the hull
    t=T(1.4)
    return (band(1.4,300,2200)*.7+band(1.4,2200,7000)*.25)*np.sin(np.pi*np.clip(t/1.4,0,1))**2*(1+.3*drift(1.4,22,1.))
# --- the ship's body ----------------------------------------------------------------
def creak_line(sec,rate,f,rough=1.):
    """Stick and slip: a train of small releases exciting the timber."""
    n=int(sec*SR)
    p=np.cumsum(np.clip(rate*(1+drift(sec,5,.35)),4,400))/SR
    k=np.flatnonzero(np.diff(np.floor(p)))
    x=np.zeros(n)
    x[k]=dsp.rng.uniform(.4,1.,len(k))
    x=np.convolve(x,np.exp(-np.arange(90)/18.),"full")[:n]
    return formants(x,[(f,1.,9),(f*1.83,.8,10),(f*2.9,.55,9),(f*4.6,.3,8)])*rough
@sound(4,target=-18.,fade=.1)
def creak(i):
    s=u(.7,1.1)
    t=T(s)
    return wet(creak_line(s,curve(s,[(0,u(28,45)),(s*.6,u(70,120)),(s,30)]),u(260,420))*np.sin(np.pi*t/s)**.6,.25,.7)
@sound(3,target=-13.,fade=.12)
def scrape(i): # hull along hull
    s=1.15
    t=T(s)
    e=np.clip(t/.06,0,1)*np.clip((s-t)/.4,0,1)
    return wet((creak_line(s,curve(s,[(0,150),(.5,u(80,110)),(s,55)]),u(200,280))*1.3+band(s,250,1600)*.22*(1+.7*drift(s,40,1.))+splinters(s,16,500,2800,0,.9)*.6)*e,.18,.7)
@sound(3,target=-11.5,ceiling=-1.5)
def ram(i):    # bow into planks
    return wet(mix(1.5,(blast(.9,140,64,.03,.2,.35,.16,2.),0,.8),(knock(.7,[u(100,125),205,330,610],[.16,.11,.07,.03],.012,3000,1.3),0,1.),(splinters(1.3,34,300,3200,.02,.6),0,.9),(knock(.4,[420,980,1700],[.08,.05,.03],.003),.02,.25),(water(1.2,.6,.1,.25,.8),.12,.35)),.2,.9)
@sound(2,target=-12.5,fade=.3)
def wreck(i):  # a ship breaks
    s=2.6
    t=T(s)
    y=mix(s,(knock(.8,[95,180,290],[.2,.14,.09],.02,2400,1.4),0,.8),(knock(.6,[130,260,470],[.12,.09,.05],.01,3000,1.2),u(.35,.5),.7),(knock(.6,[110,205,390],[.14,.1,.06],.01,3000,1.2),u(.9,1.1),.55),(splinters(s,70,280,3400,0,1.7),0,.9))
    return wet(y+creak_line(s,curve(s,[(0,60),(1.2,130),(s,40)]),210)*np.sin(np.pi*t/s)**2*.7,.3,1.3)
@sound(2,target=-15.,fade=.5)
def sink(i):   # swallowed by the sea
    s=3.
    t=T(s)
    return wet(bubbles(s,60,130,900,lambda a:np.sin(np.pi*min(1,a/s))**.7)*.9+band(s,140,800)*np.sin(np.pi*t/s)**2*.22+creak_line(s,curve(s,[(0,70),(s,18)]),170)*np.exp(-t/1.2)*.8,.35,1.4,3000)
@sound(4,target=-16.)
def bow(i):
    t=T(.35)
    return np.sin(phase(u(230,280)*(1+.25*np.exp(-t/.012))))*np.exp(-t/.038)+hp(white(.35),2400)*np.exp(-t/.010)*.22+band(.35,700,2600)*np.exp(-((t-.09)/.05)**2)*.22
@sound(4,target=-16.)
def arrow(i):
    t=T(.3)
    f=u(330,430)
    return knock(.3,[f,f*2.1,f*3.7],[.03,.02,.01],.002,6500)+np.sin(phase(f*.8+18*np.sin(TAU*24*t)))*np.exp(-t/.07)*.16
@sound(3,target=-18.,fade=.2)
def sail(i):   # canvas takes the wind
    s=.9
    t=T(s)
    flap=sum(np.exp(-np.maximum(0,t-a)/u(.03,.06))*(t>=a)*g for a,g in [(0,.5),(.13,.8),(.25,1.),(.42,.5)])
    return (band(s,130,800)*flap+band(s,800,4200)*flap*.30+band(s,250,1300)*np.sin(np.pi*t/s)**2*.35)
@sound(3,target=-17.)
def rope(i):   # line through a block
    s=.55
    t=T(s)
    return wet((creak_line(s,curve(s,[(0,130),(s,u(240,320))]),u(620,820))+band(s,1200,5200)*.10)*np.sin(np.pi*np.clip(t/s,0,1))**.5+knock(s,[480,1050],[.04,.02],.003)*decay(s,.06)*.7,.12,.4)
# --- people -------------------------------------------------------------------------
@sound(3,target=-15.,fade=.12)
def heave(i):  # a wordless pull
    return crew(.42,5,u(150,170),[(0,.9),(.12,1.22),(.42,.8)],[OH,AH])
@sound(2,target=-14.,fade=.25)
def cheer(i):
    return mix(1.9,(crew(1.25,9,175,[(0,.85),(.25,1.5),(.8,1.35),(1.25,.9)],[EH,AH,AH],.12,.5),0,1.),(crew(.7,6,185,[(0,1.),(.2,1.5),(.7,1.)],[AH,AH],.12,.5),.65,.7))
@sound(2,target=-14.,fade=.2)
def board(i):  # hooks, feet, steel, a shout
    parts=[(crew(.6,6,170,[(0,.9),(.2,1.45),(.6,1.)],[AH,AH],.06,.5),.12,.8)]
    parts+=[(knock(.35,[u(140,190),310],[.07,.05],.006),.05+.11*j,.6) for j in range(4)]
    parts+=[(knock(.6,[f,f*2.7,f*4.4],[.14,.09,.05],.001,10000),.28+.17*j+u(0,.05),.45) for j,f in enumerate([1250,1520,1100,1690])]
    return wet(mix(1.6,*parts,(creak_line(.4,np.full(int(.4*SR),190.),560),0,.5)),.2,.8)
@sound(2,target=-13.5,fade=.2)
def rake(i):   # a shot down the length of a deck
    return wet(mix(1.3,*[(knock(.4,[u(150,260),u(380,560),1100],[.07,.05,.02],.004,4500),.075*j,1.-.07*j) for j in range(8)],(splinters(1.,40,500,4600,0,.7),0,.8),(I.bell(74,1.,"ship"),.02,.25)),.2,.8)
# --- warnings: always wooden or brass, never like a gun -------------------------------
@sound(3,target=-17.)
def ports(i):  # gun ports slam open, a fuse is lit
    t=T(.9)
    fuse=hp(white(.9),3200)*np.clip(t/.1,0,1)*np.clip((.9-t)/.1,0,1)*.05*(1+t*1.8)*(1+.6*np.sign(np.sin(TAU*37*t)))
    return fuse+mix(.9,*[(knock(.2,[u(300,380),u(650,800)],[.03,.02],.003),.06*j,.8) for j in range(3)])
@sound(2,target=-18.,fade=.02)
def incoming(i):
    t=T(1.)
    f=curve(1.,[(0,1650),(1.,560)])*u(.95,1.05)
    return (np.sin(phase(f+8*np.sin(TAU*19*t)))*.4+ring(white(1.),900,3)*.5)*(.15+.85*t)*np.clip((1.-t)/.04,0,1)*np.clip(t/.05,0,1)
def conch(sec,m,bend=1.5):
    t=T(sec)
    f=hz(m)*2**(-bend/12*np.exp(-t/.10))*(1+.004*np.sin(TAU*4.6*t))
    p=phase(f)
    e=np.clip(t/.10,0,1)*np.clip((sec-t)/.28,0,1)
    return sum(np.sin(k*p)*np.exp(-.42*(k-1)*(1.45-.5*e)) for k in range(1,14))*e+band(sec,400,1700)*e*.07
@sound(2,target=-16.,fade=.2)
def charge(i): # something is about to run you down
    return wet(conch(.95,[50,48][i])+.6*conch(.95,[57,55][i]),.35,1.2)
@sound(1,target=-15.,fade=.3)
def alarm(i):  # low hull
    return wet(mix(1.5,(I.bell(67,1.3,"ship"),0,1.),(I.bell(67,1.3,"ship"),.26,.9)),.25,1.)
# --- rulers -------------------------------------------------------------------------
def beast(sec,shape,vowels,rough,scale,extra=None,room_s=2.2,amount=.45):
    t=T(sec)
    f=curve(sec,shape)
    e=np.clip(t/.14,0,1)*np.clip((sec-t)/(sec*.4),0,1)**1.2
    y=voice(sec,f,vowels,rough,.35,scale)+.7*voice(sec,f*1.498,vowels,rough,.2,scale*1.1)
    y=drive(y/np.std(y)*.5,1.6)*e
    if extra is not None:y=y+extra(t)
    return wet(y,amount,room_s,3800)
@sound(2,target=-12.,fade=.4)
def boss0(i):  # pirate king: war horn, drum, his crew
    return wet(mix(2.6,(conch(1.9,43,2.),0,1.),(conch(1.7,50,2.),.12,.7),(I.drum("taiko"),0,.9),(I.drum("taiko",1),.42,.7),(crew(1.1,8,135,[(0,.9),(.3,1.35),(1.1,1.)],[OH,AH],.08,.6),.7+.2*i,1.3)),.35,1.6)
@sound(2,target=-12.,fade=.4)
def boss1(i):  # shark: water torn open, a throat below it
    return beast(1.9,[(0,62),(.4,96-10*i),(1.9,48)],[OO,AH,OH],1.1,.72,lambda t:water(1.9,1.2,.08,.35,1.)[:len(t)]*.8)
@sound(2,target=-12.,fade=.4)
def boss2(i):  # kraken: wet, many throats
    return beast(2.3,[(0,88),(.5,150+20*i),(1.2,112),(2.3,58)],[OO,OH,AH,OO],1.,.8,lambda t:bubbles(2.3,70,140,800)[:len(t)]*.9)
@sound(2,target=-12.5,fade=.4)
def boss3(i):  # ice dragon: a high cry that cracks like a glacier
    return beast(2.1,[(0,210),(.35,520+60*i),(1.2,430),(2.1,170)],[EH,AH,EH],.5,1.25,lambda t:splinters(2.1,40,1800,7500,.1,1.2)[:len(t)]*.8,2.8,.55)
@sound(2,target=-12.5,fade=.4)
def boss4(i):  # phoenix: falling cry over a roar of flame
    return beast(1.9,[(0,430),(.18,980+80*i),(.7,820),(1.9,390)],[EH,EH,AH],.35,1.45,lambda t:band(1.9,220,1800)[:len(t)]*np.sin(np.pi*t/1.9)**2*.5)
@sound(2,target=-13.,fade=.5)
def boss5(i):  # ghost ship: a bell under water, a moan without a mouth
    t=T(2.8)
    moan=sum(voice(2.8,curve(2.8,[(0,f),(1.2,f*1.19),(2.8,f*.88)]),[OO,OH,OO],0.,.5,.95) for f in [131,139+4*i,196])
    return wet(moan/np.std(moan)*.28*np.sin(np.pi*t/2.8)+mix(2.8,(I.bell(55,2.8,"ship"),.05,.9),(I.bell(55,1.8,"ship"),1.2,.6)),.7,2.8,3000)
@sound(2,target=-12.,fade=.5)
def boss6(i):  # sea god: a choir the size of the sea
    y=mix(2.9,*[(I.choir(m,1.9,1.,"ah",True,5),.0,1.) for m in [41,48,53+i*2]],(I.drum("gong"),0,1.1))
    return wet(y+water(2.9,.6,.2,.6,1.)*.3,.5,2.6)
@sound(2,target=-12.,fade=.6)
def boss7(i):  # leviathan: a whale song sunk to the bottom, harmonics carry it on small speakers
    t=T(3.2)
    f=curve(3.2,[(0,58),(.9,98+8*i),(1.7,74),(3.2,42)])
    y=saw(f,26,.75)*(1+.6*np.sin(phase(np.full(len(t),13.))))
    y=formants(y,[(190,1.,3),(430,1.,4),(860,.6,5),(1500,.3,5)])
    return wet(drive(y/np.std(y)*.6,1.8)*np.sin(np.pi*t/3.2)**.8,.6,3.2,2600)
@sound(1,target=-13.,fade=.5)
def boss_card(i): # the card slams in
    return wet(mix(2.8,(I.rise(.42),0,.8),(I.drum("taiko"),.42,1.2),(I.drum("gong"),.42,1.1),(conch(1.5,38,1.),.42,.7),(conch(1.5,45,1.),.44,.5),(I.drum("anvil"),.42,.25)),.4,2.)
@sound(1,target=-15.,fade=.3)
def boss_hurt(i): # a station breaks
    return wet(mix(1.4,(knock(.8,[105,190,420,900],[.2,.14,.08,.04],.01,4000,1.3),0,1.),(splinters(1.2,40,400,4800,0,.7),0,1.),(I.bell(62,1.2,"ship"),.02,.45)),.3,1.2)
# --- skills and pickups ----------------------------------------------------------------
@sound(1,target=-15.)
def ready(i):  # salvo charged
    return mix(1.1,(I.bell(74,1.,"ship"),0,.7),(I.bell(81,1.,"glass"),.09,.7),(knock(.2,[420,900],[.03,.02],.002),0,.5))
@sound(2,target=-16.,fade=.2)
def dash(i):
    s=.85
    t=T(s)
    f=curve(s,[(0,500),(.25,1500+200*i),(s,420)])
    return (band(s,300,1500)*.5+np.sin(phase(f))*0+band(s,1500,6000)*.25)*np.sin(np.pi*(t/s)**.6)**2+mix(s,(sail(0)[:int(.6*SR)],.05,.18))
@sound(1,target=-17.)
def heal(i):return mix(1.1,*[(I.pluck(m,.9,"harp"),.06*j,.8) for j,m in enumerate([62,66,69,74])])
@sound(1,target=-16.)
def shield(i):
    t=T(.9)
    return sum(np.sin(TAU*f*t)*np.exp(-t/d) for f,d in [(392,.3),(588,.25),(1176,.15)])*.5*np.clip(t/.03,0,1)+band(.9,900,4000)*np.exp(-((t-.08)/.07)**2)*.35
@sound(3,target=-15.)
def crate(i):  # a chest swung aboard
    return mix(.8,(knock(.35,[u(170,210),u(360,420),820],[.06,.04,.02],.005,3600),0,1.),(I.pluck(69+[0,2,4][i],.7,"harp"),.05,.5),(I.pluck(76+[0,2,4][i],.7,"harp"),.12,.5),(coin(0)[:int(.4*SR)],.06,.35))
def clink(f,sec=.4):
    t=T(sec)
    return sum(a*np.sin(TAU*f*r*t+r)*np.exp(-t/d) for r,a,d in [(1,1.,.09),(1.48,.7,.07),(2.76,.6,.05),(4.1,.35,.03)])+hp(white(sec),5000)*np.exp(-t/.0015)*.5
@sound(5,target=-17.)
def coin(i):return mix(.45,(clink(u(2050,2450)),0,1.),(clink(u(2700,3300)),u(.035,.06),.7))
@sound(1,target=-15.,fade=.2)
def purse(i):  # a whole pour
    return mix(1.3,*[(clink(u(1700,3600)),(j/26)**1.2*.9+u(0,.02),u(.35,1.)) for j in range(26)],(knock(.25,[190,330],[.05,.03],.006,1600),.02,.5))
@sound(1,target=-16.)
def gem(i):return mix(1.2,*[(I.bell(m,1.,"glass"),.05*j,.6) for j,m in enumerate([79,86,91])])
# --- interface: wood, rope, brass, paper. Small and close, no room ------------------------
@sound(4,target=-20.,low=140)
def tap(i):return knock(.12,[u(520,600),u(1150,1350),2500],[.016,.010,.005],.0015,5000)
@sound(2,target=-20.,low=140)
def back(i):return mix(.2,(knock(.12,[430,930],[.02,.012],.002,3800),0,1.),(knock(.12,[330,760],[.02,.012],.002,3000),.05,.7))
@sound(3,target=-20.,low=140)
def page(i):
    s=.34
    t=T(s)
    e=np.exp(-((t-.07)/.05)**2)+.7*np.exp(-((t-.2)/.05)**2)
    return band(s,1100,7500)*e*(1+.7*np.clip(drift(s,90,1.),-1,3))*.4
@sound(1,target=-19.,low=140)
def switch(i):return mix(.3,(clink(1350,.25),0,.25),(knock(.15,[700,1600],[.02,.012],.002,6000),0,1.),(knock(.15,[560,1300],[.02,.012],.002,5000),.045,.6))
@sound(2,target=-23.,low=200)
def tick(i):return knock(.06,[u(1450,1700),3300],[.007,.004],.0008,8000)
@sound(1,target=-17.,low=110)
def denied(i): # a dull double knock on a shut chest
    return mix(.42,(knock(.2,[165,300,470],[.045,.03,.02],.006,1300),0,1.),(knock(.2,[150,270,430],[.045,.03,.02],.006,1200),.11,.85),(clink(900,.15),.115,.06))
@sound(3,target=-17.,low=110)
def seat(i):   # a gun runs in on its carriage
    return mix(.75,(creak_line(.25,np.full(int(.25*SR),u(120,160)),520)*.8,0,.8),(knock(.4,[u(180,220),400,900],[.06,.04,.02],.006,3500),.2,1.),(knock(.4,[720,1720,2900],[.06,.04,.02],.002,8000),.23,.45))
@sound(2,target=-17.)
def paper(i): # a scroll opens
    s=.8
    t=T(s)
    return band(s,800,6000)*np.clip(t/.1,0,1)*np.exp(-t/.28)*(1+.8*np.clip(drift(s,60,1.),-1,3))*.4+mix(s,(knock(.15,[300,620],[.03,.02],.003),0,.4))
@sound(1,target=-15.)
def stamp(i): # season stamp
    return mix(.6,(knock(.3,[120,230,390],[.07,.05,.03],.006,2400,1.3),.0,1.),(band(.3,900,4000)*decay(.3,.03),0,.35),(clink(1500,.4),.05,.14))
@sound(3,target=-14.)
def hammer(i): # three blows, each brighter
    f=560*[1.,1.122,1.335][i]
    return wet(mix(1.3,(knock(1.2,[f,f*2.42,f*3.9,f*6.1,f*8.7],[.28,.24,.15,.08,.04],.0025,9000,1.2),0,1.),(knock(.3,[150,290],[.06,.04],.006,1600),0,.8),(splinters(.6,8+7*i,4000,9000,.01,.3),0,.12)),.15,.8)
@sound(1,target=-16.,fade=.3)
def quench(i):
    s=1.7
    t=T(s)
    return (hp(white(s),2200)*.35*np.exp(-t/.45)+band(s,500,2200)*np.exp(-t/.3)*.4)*(1+.5*drift(s,50,1.))*np.clip(t/.012,0,1)+bubbles(s,60,350,1500,lambda a:np.exp(-a/.6))*.3
@sound(1,target=-15.)
def thud(i):return mix(.6,(knock(.5,[110,205,330],[.10,.07,.04],.008,1900,1.3),0,1.))
def reveal(level):
    """One family, four rungs: more voices, more height, more light for each quality."""
    scale=[[62,69],[62,69,74],[62,69,74,78],[62,69,74,78,81,86]][level]
    sec=[1.2,1.6,2.1,3.][level]
    parts=[(I.pluck(m,min(sec,1.9),"harp"),.075*j,.8) for j,m in enumerate(scale)]
    parts+=[(I.bell(m+12,sec*.8,"glass"),.075*j+.02,.22+.05*level) for j,m in enumerate(scale[-1-level:])]
    if level>0:parts.append((I.drum("low"),0,.6))
    if level>1:
        parts+=[(I.choir(m,.8,1.,"ah",True,5),.12,.55) for m in [50,57,62]]
        parts.append((I.drum("taiko"),0,.8))
    if level>2:
        parts+=[(I.horn(m,1.35,1.),.42,.5) for m in [50,57,62,66]]
        parts+=[(I.drum("cymbal"),.42,.6),(I.rise(.42),0,.5),(I.drum("taiko",1),.42,1.)]
        parts+=[(I.bell(m,1.6,"glass"),.6+.08*j,.22) for j,m in enumerate([86,90,93,98])]
    return wet(mix(sec+.4,*parts),.3,1.5,6500)
@sound(1,target=-18.)
def reveal0(i):return reveal(0)
@sound(1,target=-17.)
def reveal1(i):return reveal(1)
@sound(1,target=-15.5)
def reveal2(i):return reveal(2)
@sound(1,target=-14.,fade=.4)
def reveal3(i):return reveal(3)
@sound(1,target=-15.,fade=.4)
def grow(i):   # a hull grows a rank: ropes, planks, wind
    s=1.8
    return wet(mix(s,(rope(0),0,.7),(rope(1),.3,.7),(knock(.5,[140,280,520],[.09,.06,.04],.006),.55,.9),(knock(.5,[125,250,480],[.09,.06,.04],.006),.8,.9),(sail(0),.8,1.2),(crew(.42,5,160,[(0,.9),(.12,1.22),(.42,.8)],[OH,AH]),.35,.16)),.2,1.)
@sound(1,target=-15.,fade=.4)
def depart(i): # sailing card: anchor chain, sail, bell
    chain=[(knock(.2,[u(800,1000),2300,3900],[.03,.02,.012],.002,8000),.055*j,.5) for j in range(11)]
    return wet(mix(2.6,*chain,(sail(1),.45,1.1),(I.bell(69,1.8,"ship"),.75,.7),(crew(.45,6,165,[(0,.9),(.12,1.25),(.45,.8)],[OH,AH]),.32,.2),(I.pluck(50,1.6,"guitar"),.75,.5),(I.pluck(57,1.6,"guitar"),.77,.5),(I.pluck(66,1.6,"guitar"),.79,.5)),.25,1.2)
@sound(1,target=-17.,fade=.5)
def dawn(i):   # light over a won sea
    s=4.
    y=mix(s,*[(I.choir(m,2.8,1.,"ah",m<60,5),.12*j,.6) for j,m in enumerate([50,57,62,66,69])],*[(I.bell(m,2.,"glass"),1.+.13*j,.2) for j,m in enumerate([74,78,81,86,90])])
    return wet(y,.5,2.5,6500)
@sound(2,target=-16.,fade=.4)
def statue(i):return wet(mix(2.6,(I.bell([50,55][i],2.4,"ship"),0,1.),(I.bell([62,67][i],2.,"glass"),.02,.25)),.35,1.6)
# --- the sea and its creatures -------------------------------------------------------------
@sound(5,target=-20.,fade=.1)
def gull(i):
    parts=[]
    at=0.
    for j in range([1,3,2,4,2][i]):
        s=u(.22,.38)
        t=T(s)
        f=curve(s,[(0,u(900,1050)),(s*.3,u(1500,1800)),(s,u(850,1000))])
        x=(saw(f,9,.7)*(1+.4*np.sin(TAU*u(70,95)*t))+band(s,900,5000)*.25)*np.sin(np.pi*t/s)**.7
        parts.append((formants(x,[(1500,1.,4),(2900,.8,5)]),at,u(.7,1.)))
        at+=s+u(.03,.12)
    return wet(mix(at+.1,*parts),.45,1.4)
@sound(3,target=-18.,fade=.05)
def dolphin(i):
    s=.55
    t=T(s)
    f=curve(s,[(0,2400),(.15,u(3800,4600)),(.3,2900),(s,u(4200,5200))])
    clicks=np.zeros(len(t));clicks[np.cumsum(dsp.rng.integers(500,900,26))]=1
    return wet(np.sin(phase(f))*np.sin(np.pi*t/s)*.6+ring(clicks,3400,4)*2.4*(t<.35),.3,.9)
@sound(3,target=-12.,ceiling=-1.5,fade=.6)
def thunder(i):
    s=3.8
    t=T(s)
    rolls=sum(np.exp(-((t-a)/w)**2)*g for a,w,g in [(.05,.07,1.),(.35,.25,.75),(1.,.35,u(.4,.6)),(1.9,.6,.35)])
    return (band(s,85,420)*rolls+band(s,420,2400)*rolls**2*.45+hp(white(s),1500)*np.exp(-t/.05)*.5*(i<2))*(1+.3*drift(s,20,1.))
def spot(name,target=-21.):
    def dec(f):
        f.__name__=name
        OUT[name]=(f,2,dict(target=target,fade=.5))
        return f
    return dec
# One small sign of life per sea, heard now and then on the chart and under way.
@spot("sea0")
def _s0(i):return mix(2.,(gull(i),0,1.),(gull(i+1),.7,.5),(I.bell(81,1.4,"marimba"),.2,.1))
@spot("sea1")
def _s1(i):
    def bird(f,n,g):return mix(1.8,*[(np.sin(phase(curve(.11,[(0,f),(.05,f*1.3),(.11,f*.9)])))*np.sin(np.pi*T(.11)/.11),.16*j+u(0,.02),g) for j in range(n)])
    return wet(bird(u(1900,2400),5,1.)+np.roll(bird(u(2800,3300),3,.6),int(.6*SR)),.5,1.2)
@spot("sea2")
def _s2(i):
    s=2.8
    t=T(s)
    return ring(white(s),420,3)*np.sin(np.pi*t/s)**2*(1+.5*drift(s,4,1.))+lp(band(s,90,300),300)*np.exp(-((t-1.6)/.5)**2)*.5
@spot("sea3")
def _s3(i):
    x=mix(2.2,*[(knock(.7,[u(700,1500),u(2100,3300),u(4200,6000)],[.12,.08,.05],.001,9000),u(0,1.),u(.3,1.)) for j in range(5)])
    t=T(2.2)
    return wet(x+np.sin(phase(curve(2.2,[(0,1200),(.35,330),(2.2,240)])))*np.exp(-t/.25)*.6,.7,2.4,7500)
@spot("sea4")
def _s4(i):
    s=2.4
    t=T(s)
    crackle=(dsp.rng.random(len(t))>.9993)*dsp.rng.normal(size=len(t))
    return bubbles(s,16,90,330)*1.1+bp(crackle,700,6000)*6+band(s,130,700)*np.sin(np.pi*t/s)**2*.25
@spot("sea5")
def _s5(i):
    s=2.8
    t=T(s)
    x=bp(white(s),1200,5200)*np.clip(drift(s,5,1.),0,2)*.4
    return wet(x*np.sin(np.pi*t/s)+mix(s,(I.bell(62,2.6,"ship"),.5+.4*i,.6)),.8,2.6)
@spot("sea6")
def _s6(i):return wet(mix(2.6,*[(I.bell(m,2.,"glass"),.19*j+u(0,.05),u(.4,.9)) for j,m in enumerate([[77,81,84,88],[84,79,76,81]][i])]),.8,2.6,7500)
@spot("sea7")
def _s7(i):
    s=3.
    t=T(s)
    return wet(sum(np.sin(k*phase(curve(s,[(0,140),(1.,235+25*i),(2.,180),(s,120)])))*.5**(k-1) for k in [1,2,3])*np.sin(np.pi*t/s)**1.5,.9,3.,2600)
# --- beds: seamless loops, ogg ---------------------------------------------------------------
def loop_noise(sec,shape,k=0):
    """Noise made in the frequency domain is periodic, so the loop has no join."""
    n=int(sec*SR)
    f=np.fft.rfftfreq(n,1/SR)
    r=np.random.default_rng(90+k)
    s=np.interp(np.log(f+1),np.log(np.array([p[0] for p in shape])+1.),[p[1] for p in shape])
    x=np.fft.irfft(10**(s/20)*np.exp(1j*r.uniform(0,TAU,len(f))),n)
    return x/np.std(x)
def cyc(sec,terms):
    t=np.arange(int(sec*SR))/SR
    return sum(a*np.sin(TAU*k*t/sec+p) for k,a,p in terms)
def beds():
    from dsp import save_ogg
    def stereo(sec,shape,k,env):return np.stack([loop_noise(sec,shape,k+c)*env[c] for c in range(2)],1)
    def out(name,x,level):
        x=x-x.mean(0)
        x=x*db(level-lufs(x))
        x=np.concatenate([x,x,x]);n=len(x)//3
        x=limit(x,db(-4))[n:2*n]
        print("%-8s %4.1f s %d kB %.1f LUFS"%(name,len(x)/SR,save_ogg(name,x,.92,"snd")/1024,lufs(x)))
    s=14.
    swell_=[np.clip(.62+cyc(s,[(2,.26,c*.9),(3,.16,1.+c),(5,.10,2.)]),.1,2) for c in range(2)]
    foam=[np.clip(cyc(s,[(2,.5,-1.1+c*.9),(3,.35,-.1+c),(7,.12,1.)]),0,2)**1.5 for c in range(2)]
    out("sea_open",stereo(s,[(0,-60),(60,-26),(140,-8),(400,-6),(1200,-14),(4000,-28),(12000,-48),(22050,-70)],0,swell_)+.35*stereo(s,[(0,-80),(900,-40),(2500,-8),(6000,-12),(12000,-26),(22050,-60)],5,foam),-24.)
    s=12.
    lap=[np.clip(.35+cyc(s,[(4,.35,c*2.),(6,.22,1.+c),(9,.18,2.)]),.03,2) for c in range(2)]
    x=stereo(s,[(0,-60),(100,-24),(300,-8),(900,-10),(2600,-20),(8000,-38),(22050,-70)],10,lap)
    seed(4)
    b=np.zeros((len(x),2))
    for j in range(60):
        q=bubbles(.3,12,350,1300);a=dsp.rng.integers(len(x));w=u(.2,.8)
        i=(a+np.arange(len(q)))%len(x)
        b[i,0]+=q*w;b[i,1]+=q*(1-w)
    out("sea_port",x+b*.8,-25.)
    s=9.
    gusts=[np.clip(.6+cyc(s,[(1,.3,c),(2,.22,2.+c),(5,.12,c)]),.1,2) for c in range(2)]
    out("wind",stereo(s,[(0,-70),(120,-26),(330,-6),(650,-4),(1000,-12),(2400,-24),(7000,-42),(22050,-70)],20,gusts),-23.)
    s=8.
    rush=[np.clip(.8+cyc(s,[(5,.18,c),(8,.14,2.+c),(13,.10,c)]),.1,2) for c in range(2)]
    x=stereo(s,[(0,-70),(90,-20),(250,-6),(700,-6),(1800,-13),(5000,-26),(12000,-44),(22050,-70)],30,rush)
    seed(6)
    for a,g in [(1.1,.7),(3.9,.5),(6.2,.6)]:
        q=creak(0)*g
        i=(int(a*SR)+np.arange(len(q)))%len(x)
        x[i,0]+=q*2.;x[i,1]+=q*1.4
    out("hull",x,-24.)
    s=10.
    x=stereo(s,[(0,-80),(300,-34),(1500,-12),(4500,-6),(9000,-10),(16000,-24),(22050,-50)],40,[np.ones(int(s*SR))]*2)
    out("rain",x,-25.)
if __name__=="__main__":
    want=sys.argv[1:]
    total=0
    for name,(f,count,how) in OUT.items():
        if want and name not in want:continue
        for i in range(count):
            seed(sum(ord(c)*(j+3) for j,c in enumerate(name))*10+i)
            try:total+=save_wav("%s_%d"%(name,i),f(i),**how)
            except Exception as e:print("BROKEN",name,i,repr(e)[:150],e.__traceback__.tb_next and e.__traceback__.tb_next.tb_lineno)
    if not want or "beds" in want:beds()
    print("effects: %d keys, %.0f s, about %d kB packed as QOA"%(len(OUT),total,total*SR*.4/1024+.5))
