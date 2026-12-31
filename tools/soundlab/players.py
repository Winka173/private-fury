"""Instruments. Each returns a mono note; pitch is a MIDI number, time is seconds."""
import numpy as np
from functools import lru_cache
from scipy.signal import lfilter
import dsp
from dsp import *

def _string(f,sec,bright,damp,pick,r):
    """Extended Karplus-Strong: noise burst, pick-position comb, damped loop with linear-interpolated tuning."""
    n=int(sec*SR)
    P=SR/f
    exc=r.normal(size=int(P)+2)
    exc=lfilter([1-bright],[1,-bright],exc)
    x=np.zeros(n)
    x[:len(exc)]=exc
    k=max(1,int(P*pick))
    x[k:]-=.85*x[:-k].copy()
    s=damp
    D=P-s
    N=int(D)
    u=D-N
    g=10**(-3/(f*max(.3,2.9*(110/f)**.45)))
    # y[n]=x[n]+g*LP(y[n-D]); LP=(1-s)+s z^-1
    a=np.zeros(N+3)
    a[0]=1
    a[N]-=g*(1-u)*(1-s)
    a[N+1]-=g*((1-u)*s+u*(1-s))
    a[N+2]-=g*u*s
    y=lfilter([1.],a,x)
    return y/(abs(y).max()+1e-9)
BODY={"guitar":[(102,.9,9),(204,.8,10),(410,.5,9),(780,.35,8)],"oud":[(140,.9,7),(290,.9,8),(620,.7,7),(1500,.4,6)],"harp":[(180,.5,6),(420,.4,6)],"bass":[(70,.8,5),(150,.7,5)],"spinet":[(600,.4,5),(2300,.7,4)]}
@lru_cache(900)
def pluck(m,sec,kind="guitar",take=0):
    r=np.random.default_rng(int(m*10)+take*977)
    f=hz(m)
    b,s,p,course={"guitar":(.35,.32,.21,2.),"oud":(.22,.36,.13,6.),"harp":(.62,.24,.36,0.),"bass":(.72,.42,.25,0.),"spinet":(.02,.12,.09,3.)}[kind]
    y=_string(f,sec,b,s,p,r)
    if course:y=y*.6+.55*_string(f*2**(course/1200),sec,b,s,p*1.1,r)
    body=y*.75+formants(y,BODY[kind])*1.1
    body*=np.clip((sec-T(sec)[:len(body)])/.05,0,1)
    return body/abs(body).max()*.8

def reed(m,sec,vel=1.,wet_reeds=7.,dark=1.):
    """Squeeze-box: three reeds a few cents apart, bellows pressure, a click of the button."""
    n=sec+.09
    t=T(n)
    e=np.clip(t/.028,0,1)**.7*np.clip((n-t)/.075,0,1)*(1+.05*np.sin(TAU*5.3*t))*(1-.12*np.exp(-((t-.12)/.08)**2))
    y=np.zeros(len(t))
    p0=dsp.rng.random()*TAU
    for cents,g in [(-wet_reeds,.8),(0,1.),(wet_reeds*1.1,.8)]:
        f=np.full(len(t),hz(m)*2**(cents/1200))*(1-.006*np.exp(-t/.02))
        ph=phase(f)+p0*g
        for k in range(1,26):
            if k*hz(m)>9500:break
            y+=g*np.sin(k*ph+.9*k)*(1. if k%2 else .72)/k**(.78+.32*dark)*np.exp(-(k*hz(m)/4200)**2)
    y=y*.5+formants(y,[(480,.5,3),(1250,.45,4),(2600,.3,4)])
    y=drive(y*e*.22,1.3)
    return (y+band(n,1500,5000)*.004*e+band(n,900,3500)*np.exp(-t/.006)*.02)*vel

def fiddle(m,sec,vel=1.,slide=0.,trem=0.):
    n=sec+.10
    t=T(n)
    depth=.0052*np.clip((t-.16)/.25,0,1)
    f=hz(m)*(1+depth*np.sin(TAU*5.7*t+dsp.rng.random()*6)+drift(n,9,.0011))
    if slide:f=f*2**(-slide/12*np.exp(-t/.035))
    e=np.clip(t/.05,0,1)**.8*np.clip((n-t)/.10,0,1)*(.82+.18*np.sin(np.pi*np.clip(t/n,0,1)))
    if trem:e=e*(.45+.55*abs(np.sin(np.pi*trem*t)))
    x=saw(f,28,.92)+band(n,900,6000)*.10*(.5+.5*np.exp(-t/.05))
    y=formants(x,[(285,1.,7),(465,1.05,8),(720,.7,8),(1180,.6,7),(2500,1.05,3.2),(3700,.5,4)])+.12*x
    return lp(y,7500)*e*.17*vel

def whistle(m,sec,vel=1.,cut=False):
    n=sec+.05
    t=T(n)
    vib=np.clip((t-.2)/.2,0,1)
    f=hz(m)*(1+.0045*vib*np.sin(TAU*5.1*t))*(1-.02*np.exp(-t/.014))
    if cut:f=f*np.where((t<.045),2**(3/12),1.)
    f=lp(np.concatenate([np.full(400,f[0]),f]),220,1)[400:]
    p=phase(f)
    e=np.clip(t/.022,0,1)*np.clip((n-t)/.05,0,1)*(1+.10*vib*np.sin(TAU*5.1*t+1))
    y=np.sin(p)+.22*np.sin(2*p+.4)+.12*np.sin(3*p)+.03*np.sin(4*p)
    b=bp(white(n),hz(m)*.85,hz(m)*2.4)*.55+hp(white(n),3500)*.018
    return (y*.55+b*(.25+1.1*np.exp(-t/.02)))*e*.42*vel

VOWEL={"ah":[(700,1.,8),(1120,.55,9),(2550,.22,9)],"oh":[(430,1.,8),(820,.55,9),(2450,.12,9)],"oo":[(320,1.,7),(700,.25,8),(2300,.06,9)]}
def choir(m,sec,vel=1.,vowel="ah",men=True,singers=6):
    n=sec+.55
    t=T(n)
    y=np.zeros(len(t))
    for i in range(singers):
        f=hz(m)*2**(dsp.rng.normal(0,.085)/12)*(1+.006*np.sin(TAU*dsp.rng.uniform(4.6,5.8)*t+dsp.rng.random()*6)*np.clip(t/.5,0,1)+drift(n,6,.0016))
        y+=saw(f,30,1.25)
    y+=band(n,500,4000)*.06
    scale=1. if men else 1.16
    y=formants(y,[(f*scale,g,q*.55) for f,g,q in VOWEL[vowel]])+.03*y
    a=min(.28,sec*.35)
    e=np.sin(np.clip(t/a,0,1)*np.pi/2)**2*np.clip((n-t)/.5,0,1)**1.5
    return y*e*.24/np.sqrt(singers)*vel

def horn(m,sec,vel=1.,growl=0.):
    """Low brass. The spectrum opens with the breath."""
    n=sec+.12
    t=T(n)
    e=np.clip(t/.07,0,1)**1.2*np.clip((n-t)/.12,0,1)*(.86+.14*np.exp(-t/.25))
    f=hz(m)*(1-.012*np.exp(-t/.03)+.0022*np.sin(TAU*4.9*t)*np.clip((t-.3)/.3,0,1))
    p=phase(f)
    y=np.zeros(len(t))
    for k in range(1,24):
        if k*hz(m)>7000:break
        y+=np.sin(k*p+.3*k)*np.exp(-.24*(k-1)*(1.55-e*vel*.95))
    if growl:y*=1+growl*np.sin(TAU*31*t)
    return drive(y*e*.32,1.2)*.62*vel

def strings(m,sec,vel=1.,trem=0.):
    """A small low section, for ostinati and tremolo."""
    n=sec+.07
    t=T(n)
    y=np.zeros(len(t))
    for c in [-7,3,8]:
        y+=saw(np.full(len(t),hz(m)*2**(c/1200)),26,1.)
    e=np.clip(t/.018,0,1)*np.clip((n-t)/.07,0,1)
    if trem:e=e*(.35+.65*abs(np.sin(np.pi*trem*t+.4)))
    y=formants(y,[(230,1.,4),(420,.8,5),(900,.6,5),(2300,.45,4)])+.06*y
    return lp(y,5200)*e*.13*vel

@lru_cache(400)
def bell(m,sec,kind="glass"):
    t=T(sec)
    f=hz(m)
    sets={"glass":([1,2.756,5.404,8.933],[1,.42,.2,.08],[1.,.45,.22,.1],1.5),
        "box":([1,2.98,6.1,9.9],[1,.35,.24,.1],[1.,.4,.2,.1],.8),
        "ship":([.5,1,1.19,1.5,2.0,2.52,2.98,4.1],[.4,1,.6,.35,.6,.35,.3,.2],[1.4,1.,.8,.7,.5,.4,.3,.2],1.9),
        "marimba":([1,3.93,9.6],[1,.28,.09],[1.,.28,.12],.36)}[kind]
    y=sum(a*np.sin(TAU*f*r*t+j)*np.exp(-t/(sets[3]*d*(440/f)**.35)) for j,(r,a,d) in enumerate(zip(*sets[:3])) if f*r<17000)
    y=y+hp(np.random.default_rng(int(m)).normal(size=len(t)),2500)*np.exp(-t/.002)*(.22 if kind!="marimba" else .1)
    return y*np.clip((sec-t)/.06,0,1)*np.clip(t/.0006,0,1)*.42

def gurdy(m,sec,vel=1.):
    """Hurdy-gurdy: rosined wheel and a buzzing bridge."""
    n=sec+.06
    t=T(n)
    f=hz(m)*(1+.0025*np.sin(TAU*5.5*t)+drift(n,8,.0008))
    e=np.clip(t/.03,0,1)*np.clip((n-t)/.06,0,1)*(.86+.14*np.sin(TAU*2.7*t))
    x=saw(f,34,.7)+band(n,1500,7000)*.12
    return (formants(x,[(380,.8,5),(950,1.,4),(2100,.9,4),(3300,.5,5)])+.05*x)*e*.13*vel

@lru_cache(200)
def drum(kind,take=0):
    r=np.random.default_rng(hash_of(kind)+take*31)
    def nz(sec,a,b):
        x=bp(r.normal(size=int(sec*SR)),a,b)
        return x/(np.std(x)+1e-9)
    w=1+r.uniform(-.03,.03)
    if kind=="taiko":
        t=T(1.1)
        # Harmonics above the skin tone keep it present on a phone speaker.
        p=phase(w*(94+80*np.exp(-t/.028)))
        y=np.sin(p)*np.exp(-t/.30)+.55*np.sin(1.62*p+1)*np.exp(-t/.17)+.42*np.sin(2.4*p)*np.exp(-t/.11)+.30*np.sin(3.6*p)*np.exp(-t/.07)
        return drive(y*.8+nz(1.1,180,1500)*np.exp(-t/.022)*.45,1.7)*.95
    if kind=="low":
        t=T(.7)
        p=phase(w*(92+60*np.exp(-t/.02)))
        return drive(np.sin(p)*np.exp(-t/.16)+.45*np.sin(1.8*p)*np.exp(-t/.08)+nz(.7,300,2400)*np.exp(-t/.009)*.3,1.4)*.8
    if kind=="tap":
        t=T(.35)
        p=phase(w*(215+50*np.exp(-t/.012)))
        return (np.sin(p)*np.exp(-t/.055)+.5*np.sin(1.7*p)*np.exp(-t/.035)+nz(.35,900,5200)*np.exp(-t/.010)*.33)*.62
    if kind=="slap":
        t=T(.3)
        return (nz(.3,800,6500)*np.exp(-t/.022)*.42+np.sin(TAU*390*w*t)*np.exp(-t/.03)*.5)*.7
    if kind=="snare":
        t=T(.4)
        return (nz(.4,1400,8500)*(np.exp(-t/.05)+.25*np.exp(-t/.13))*.36+np.sin(TAU*205*w*t)*np.exp(-t/.045)*.55)*.8
    if kind=="shake":
        t=T(.16)
        return nz(.16,4200,11000)*np.clip(t/.02,0,1)*np.exp(-t/.032)*.30
    if kind=="stomp":
        t=T(.5)
        return drive((nz(.5,70,420)*np.exp(-t/.05)*.5+np.sin(phase(w*(88+45*np.exp(-t/.02))))*np.exp(-t/.09)+nz(.5,1200,4200)*np.exp(-t/.012)*.2),1.3)*.75
    if kind=="clap":
        t=T(.3)
        e=sum(np.exp(-np.maximum(0,t-d)/.012)*(t>=d) for d in [0,.011,.019])+.35*np.exp(-t/.07)
        return nz(.3,900,4200)*e*.24
    if kind=="anvil":
        t=T(1.1)
        return sum(a*np.sin(TAU*f*w*t+f)*np.exp(-t/d) for f,a,d in [(1240,.5,.25),(2870,.6,.32),(3350,.4,.2),(5130,.35,.16),(7420,.2,.09)])*.42+nz(1.1,2500,9000)*np.exp(-t/.004)*.25
    if kind=="cymbal":
        t=T(2.6)
        y=sum(np.sin(TAU*f*w*t+f) for f in r.uniform(2300,10500,40))/7
        return (y*.5+nz(2.6,3000,13000)*.55)*(np.exp(-t/.55)*.7+.3*np.exp(-t/.05))*.30
    if kind=="gong":
        t=T(3.6)
        p=sum(a*np.sin(TAU*f*w*t*(1+.004*np.exp(-t))+f)*np.exp(-t/d) for f,a,d in [(98,1.,1.7),(151,.8,1.3),(212,.7,1.2),(287,.6,1.),(418,.5,.8),(655,.4,.6),(970,.3,.45),(1530,.25,.35)])
        return p*.42*np.clip(t/.006,0,1)*np.clip((3.6-t)/.4,0,1)
    raise KeyError(kind)
def hash_of(s):return sum(ord(c)*(i*37+1) for i,c in enumerate(s))
def rise(sec):
    """Cymbal roll that swells into a downbeat."""
    t=T(sec)
    e=(t/sec)**2.6*np.clip((sec-t)/.02,0,1)
    return (band(sec,2600,12000)*.26+band(sec,700,2600)*.10)*e*(.8+.2*np.sin(TAU*17*t))
