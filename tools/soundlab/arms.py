"""Voices of the guns and uniques of 2027, in the manner of effects.py. Run: python arms.py [key ...]"""
import sys
import numpy as np
from effects import *
import effects as E
E.OUT.clear()
def sweep(sec,f0,f1,tau):return np.sin(phase(f1+(f0-f1)*np.exp(-T(sec)/tau)))
def at(sec,*rows):
    """(sound, start, level) laid over each other."""
    y=np.zeros(int(sec*SR))
    for x,a,k in rows:
        i=int(a*SR);m=min(len(x),len(y)-i)
        if m>0:y[i:i+m]+=x[:m]*k
    return y
@sound(2)
def gun4(i):   # the skipper: a dry crack and a stone that hums away
    t=T(.75);hum=np.sin(phase(430+60*np.sin(TAU*23*t)))*np.exp(-t/.16)*np.clip(t/.02,0,1)
    return at(.9,(blast(.8,150,62,.05,.18,1.3,.10,2.),0,1.),(hum,.02,.16),(knock(.2,[310,520,890],[.05,.03,.02]),.0,.35))
@sound(2)
def gun5(i):   # the fish leaves its tub: a hollow pop, water, a slap of the tail
    return at(1.1,(sweep(.25,210,85,.05)*decay(.25,.07),0,1.),(water(.9,.9,.02,.16,.7),.02,.8),(band(.12,300,3000)*decay(.12,.018),.10,.8),(water(.5,.6,.02,.10,.3),.16,.35))
@sound(2)
def gun6(i):   # a fat bubble blown
    t=T(.5);b=np.sin(phase(120+330*np.clip(t/.22,0,1)**1.6))*np.clip(t/.03,0,1)*np.exp(-np.maximum(0,t-.2)/.05)
    return at(.9,(b,0,1.),(bubbles(.7,26,420,1500),.10,.5),(band(.3,200,900)*decay(.3,.06),0,.35))
@sound(2)
def gun7(i):   # the heaviest: the ground goes first, then the sky
    return wet(at(2.6,(blast(2.3,105,30,.16,.75,.8,.42,3.4),0,1.15),(blast(1.2,190,60,.05,.3,1.5,.10,2.),.004,.55),(sweep(1.2,68,27,.22)*decay(1.2,.40),.0,.9),(knock(.5,[96,163,240],[.20,.14,.09]),.02,.5)),.22,1.5,2600)
@sound(3)
def skip(i):   # a stone kisses the water
    t=T(.16);f=u(760,980);return at(.35,(np.sin(phase(f*(1+.5*t/.16)))*np.exp(-t/.022),0,.7),(band(.12,900,5200)*decay(.12,.012),0,.8),(bubbles(.3,20,700,1700),.03,.4))
@sound(2)
def bubble(i): # a hull is lifted
    t=T(1.);b=np.sin(phase(95+150*np.clip(t/.6,0,1)+14*np.sin(TAU*6*t)))*np.clip(t/.05,0,1)*np.exp(-np.maximum(0,t-.45)/.16)
    return at(1.2,(b,0,.9),(bubbles(1.,34,260,1100),.0,.7),(water(.8,.3,.05,.2,.4),.0,.4))
@sound(2)
def pop(i):
    t=T(.12);return at(.3,(np.sin(phase(1500*np.exp(-t/.03)+260))*np.exp(-t/.018),0,1.),(band(.06,1500,8000)*decay(.06,.006),0,.8),(bubbles(.25,16,600,1800),.02,.35))
@sound(2)
def burst(i):  # the shell opens, and seven answers follow
    rows=[(blast(2.,120,34,.13,.6,1.1,.30,3.),0,1.1),(sweep(1.1,80,30,.2)*decay(1.1,.33),0,.8)]
    for j in range(7):rows.append((blast(.7,170,58,.05,.2,1.2,.10,2.),.42+.045*j+u(0,.03),.42))
    return wet(at(2.4,*rows,(splinters(1.,26,700,2600,.05,.5),.05,.5)),.2,1.3,3200)
@sound(1)
def conch(i):  # the old horn: one long note that finds its pitch, and a whale that answers
    s=1.5;t=T(s);f=hz(50)*(1-.07*np.exp(-t/.10))*(1+.004*np.sin(TAU*5.*t)*np.clip(t-.4,0,1))
    n=saw(f,22,1.25);n=lp(n,900)+.3*bp(n,500,1400);n=n*np.clip(t/.09,0,1)*np.clip((s-t)/.35,0,1)+band(s,300,1800)*.05*np.clip(t/.05,0,1)*np.clip((s-t)/.4,0,1)
    w=T(1.5);call=np.sin(phase(150+210*np.sin(np.pi*np.clip(w/1.3,0,1))**2+8*np.sin(TAU*7*w)))*np.sin(np.pi*np.clip(w/1.5,0,1))**1.3
    return wet(at(2.9,(n,0,1.),(call,1.15,.30)),.34,1.9,3000)
@sound(1)
def rewind(i): # everything drawn back: a cymbal backwards, ticks that quicken, a bell at the end
    s=1.05;t=T(s);back=(band(s,1500,9000)*.4+band(s,300,1400)*.5)*np.exp((t-s)/.26);tone=np.sin(phase(180+620*(t/s)**2))*np.exp((t-s)/.35)*.5
    rows=[(back,0,1.),(tone,0,.9)];a=0.;gap=.15
    while a<.98:rows.append((knock(.06,[1900,3100],[.012,.007],.001,9000),a,.42));a+=gap;gap*=.86
    rows+=[(I.pluck(74,1.2,"harp"),1.03,.8),(I.pluck(81,1.2,"harp"),1.03,.6),(I.pluck(86,1.2,"harp"),1.09,.5),(blast(.6,90,40,.08,.2,.5,.12,1.6),1.03,.35)]
    return wet(at(2.1,*rows),.25,1.4)
@sound(1)
def starfall(i): # it sings on the way down
    s=1.1;t=T(s);f=2300-1500*(t/s)**1.7;n=(np.sin(phase(f))+.5*np.sin(phase(f*1.505))+.25*np.sin(phase(f*2.01)))*np.clip(t/.2,0,1)*np.clip((s-t)/.03,0,1)*(.3+.7*(t/s)**2)
    return wet(at(1.9,(n,0,.5),(band(s,1200,7000)*(t/s)**2,0,.4),(blast(.8,140,48,.08,.3,1.,.16,2.2),1.05,.9),*[(I.pluck(m,.8,"harp"),1.05+.05*j,.4) for j,m in enumerate((86,90,93))]),.25,1.3)
if __name__=="__main__":
    want=sys.argv[1:]
    for name,(f,count,how) in OUT.items():
        if want and name not in want:continue
        for i in range(count):
            seed(sum(ord(c)*(j+3) for j,c in enumerate(name))*10+i);print("%s_%d %.2f"%(name,i,save_wav("%s_%d"%(name,i),f(i),**how)))
