"""Original score. Every sea is one piece in three locked layers of equal length:
a = calm (tune), b = fight (drums, bass, drive), c = boss (its own theme over the same harmony).
Tunes are written as scale degrees, "degree:length", 7 = an octave up. Run: python music.py [name ...]"""
import sys,json
import numpy as np
import dsp
from dsp import *
import players as I

MODE={"major":[0,2,4,5,7,9,11],"mixo":[0,2,4,5,7,9,10],"dorian":[0,2,3,5,7,9,10],"minor":[0,2,3,5,7,8,10],"lydian":[0,2,4,6,7,9,11],
    "phrygian":[0,1,3,5,7,8,10],"hijaz":[0,1,4,5,7,8,10],"harmonic":[0,2,3,5,7,8,11]}
class Page:
    """A looping (or open) stereo page. Tails wrap round to the start, so the loop has no seam."""
    def __init__(s,unit,beats,root,mode,loop=True,tail=0.):
        s.u=unit
        s.n=int(round(beats*unit*SR))+int(tail*SR)
        s.root,s.mode,s.loop=root,MODE[mode],loop
        s.dry=np.zeros((s.n,2))
        s.send=np.zeros((s.n,2))
    def pitch(s,d,octave=0):return s.root+12*(octave+d//7)+s.mode[d%7]
    def put(s,x,at,gain=1.,pan=0.,wet=.25,loose=.004):
        a=int((at*s.u+(dsp.rng.normal(0,loose) if loose else 0.))*SR)
        if not s.loop:a=max(0,a)
        lr=np.array([np.cos((pan+1)*np.pi/4),np.sin((pan+1)*np.pi/4)])*gain
        i=np.arange(a,a+len(x))
        if s.loop:i%=s.n
        else:
            x=x[:max(0,s.n-a)]
            i=i[:len(x)]
        y=x[:,None]*lr
        np.add.at(s.dry,i,y) if s.loop and len(x)>s.n else s._add(s.dry,i,y)
        s._add(s.send,i,y*wet)
    def _add(s,bus,i,y):
        cut=np.flatnonzero(np.diff(i)<0)
        for a,b in zip(np.r_[0,cut+1],np.r_[cut+1,len(i)]):
            if b>a:bus[i[a]:i[a]+b-a]+=y[a:b]
    def done(s,sec=1.6,bright=5200):
        ir=room(sec,bright)
        if s.loop:
            wetpart=np.zeros((s.n,2))
            m=np.zeros((s.n,2))
            for k in range(0,len(ir),s.n):
                part=ir[k:k+s.n]
                m[:len(part)]+=part
            for c in range(2):
                mono=s.send[:,c]*.75+s.send[:,1-c]*.25
                wetpart[:,c]=np.fft.irfft(np.fft.rfft(mono)*np.fft.rfft(m[:,c]),s.n)
        else:wetpart=np.stack([fftconvolve(s.send[:,c],ir[:,c])[:s.n] for c in range(2)],1)
        y=s.dry+wetpart
        # Filters run over a doubled loop, the second pass is kept: no start-up transient at the seam.
        z=np.concatenate([y,y]) if s.loop else y
        z=hp(z,48,2)
        z=z[-s.n:]
        return z-z.mean(0)
def tune(text):
    at=0.
    out=[]
    for w in text.replace("|"," ").split():
        d,l=w.split(":")
        l=float(l)
        if d!="-":out.append((at,int(d),l))
        at+=l
    return out,at

def lead(p,who,text,at=0.,gain=.5,octave=1,pan=0.,wet=.3,last=None):
    """Phrased by hand rules: longer notes sing, short ones step lightly, leaps upward slide."""
    notes,total=tune(text)
    for j,(b,d,l) in enumerate(notes):
        m=p.pitch(d,octave)
        sec=l*p.u
        v=.84+.16*(b%p.bar==0)+dsp.rng.uniform(-.05,.05)
        up=j and d-notes[j-1][1]>=3
        k=min(sec*.95,sec-.02)
        if who=="reed":x=I.reed(m,k,v)
        elif who=="reeds":x=I.reed(m,k,v)+.5*I.reed(m-12,k,v,5,1.4)
        elif who=="fiddle":x=I.fiddle(m,k,v,2. if up else 0.)
        elif who=="whistle":x=I.whistle(m,k,v,j%3==0 and l>=1)
        elif who=="gurdy":x=I.gurdy(m,k,v)
        elif who=="horns":x=I.horn(m,k,v)+.7*I.horn(m-12,k,v)
        elif who=="brass":x=I.horn(m,k,v,.12)+.55*I.horn(m-12,k,v,.2)
        elif who.startswith("choir"):x=I.choir(m,k,v,who[5:] or "ah",m<60,5)
        elif who in ["glass","box","marimba","ship"]:x=I.bell(m,min(3.2,max(.9,sec*2.2)),who)*v
        else:x=I.pluck(m,min(2.6,max(.7,sec*1.8)),who,j%3)*v
        p.put(x,at+b,gain,pan,wet)
    return total
def chords(p,plan,bar,who,steps,gain=.2,octave=0,pan=0.,wet=.25,size=3,sec=.9,roll=0.):
    """steps: (unit in bar, chord voice or 'all', velocity)."""
    for i,c in enumerate(plan):
        for b,v,vel in steps:
            for j in (range(size) if v=="all" else [v]):
                d=c+[0,2,4,7,9,11,14][j]
                m=p.pitch(d,octave)
                if who in ["glass","box","marimba"]:x=I.bell(m,sec,who)
                elif who=="strings":x=I.strings(m,sec)
                elif who=="reed":x=I.reed(m,sec,1.,6.,1.3)
                else:x=I.pluck(m,sec,who,(i+j)%3)
                p.put(x,i*bar+b+roll*j,gain*vel,pan+(j-1)*.18,wet)
def pad(p,plan,bar,vowel="oo",gain=.2,octave=0,wet=.5,low=True):
    for i,c in enumerate(plan):
        for j,d in enumerate([0,4,9] if low else [0,2,4]):
            m=p.pitch(c+d,octave)
            p.put(I.choir(m,bar*p.u*.98,1.,vowel,m<60,5),i*bar,gain,[-.5,.5,0.][j],wet)
def bass(p,plan,bar,steps,gain=.4,octave=-1,who="bass"):
    for i,c in enumerate(plan):
        for b,d,l in steps:
            m=p.pitch(c+d,octave)
            while m<41:m+=12
            x=I.pluck(m,max(.35,l*p.u*1.2),"bass",i%3) if who=="bass" else I.strings(m,l*p.u*.9)
            p.put(x,i*bar+b,gain,0.,.08)
def drums(p,bars,bar,lines,gain=1.,every=1,offset=0):
    """lines: kind -> pattern string over the bar; x strong, o soft, . rest."""
    for i in range(offset,bars,every):
        for kind,pattern,g,pan in lines:
            st=bar/len(pattern)
            for j,ch in enumerate(pattern):
                if ch==".":continue
                v={"x":1.,"o":.55,"-":.3}[ch]*dsp.rng.uniform(.88,1.05)
                p.put(I.drum(kind,int(dsp.rng.integers(3))),i*bar+j*st,g*v*gain,pan,.16 if kind!="taiko" else .3,.003)

# key: root MIDI, mode, units a bar, units a minute
SEAS=[
dict(name="coral",root=50,mode="mixo",bar=6,upm=258,room=(1.2,6000),
    # Call and answer, a jig over a flat seventh.
    A="4:2 4:1 7:2 6:1 | 4:2 2:1 0:3 | 1:2 3:1 6:2 5:1 | 4:4 -:2",Ac=[0,0,6,0],
    A2="4:2 4:1 7:2 8:1 | 9:2 7:1 4:3 | 5:2 3:1 1:2 3:1 | 0:4 -:2",A2c=[0,0,6,0],
    B="9:2 9:1 8:2 7:1 | 8:1 7:1 5:1 5:3 | 5:2 5:1 7:2 5:1 | 4:1 2:1 1:1 2:3",Bc=[0,3,3,0],
    form="A A2 B A A2 B2",B2="9:2 11:1 9:2 8:1 | 8:1 7:1 5:1 6:3 | 5:2 6:1 5:1 3:1 1:1 | 0:5 -:1",B2c=[0,6,6,0],
    boss="0:3 4:3 | 3:2 2:1 0:3 | 6:3 5:2 3:1 | 4:6 | 0:3 4:3 | 6:2 5:1 7:3 | 6:3 3:3 | 0:6 | 7:3 6:2 5:1 | 4:6 | 3:3 1:3 | 2:6"),
dict(name="isles",root=57,mode="dorian",bar=8,upm=212,room=(1.0,5600),
    A="0:1.5 2:1.5 4:1 3:2 2:2 | 4:3 3:1 2:1 0:3 | -1:1.5 1:1.5 3:1 5:2 3:2 | 4:5 -:3",Ac=[0,0,6,0],
    A2="0:1.5 2:1.5 4:1 6:2 4:2 | 5:3 4:1 3:1 5:3 | 4:1.5 3:1.5 1:1 3:2 1:2 | 0:5 -:3",A2c=[0,3,6,0],
    B="7:3 6:1 4:2 6:2 | 5:3 3:1 5:4 | 4:1 5:1 4:1 2:1 0:4 | 1:2 3:2 1:4",Bc=[0,3,0,6],
    form="A A2 B A2",
    boss="0:4 2:4 | 4:6 3:2 | 1:4 3:4 | 2:8 | 0:4 4:4 | 5:6 3:2 | 1:3 3:3 1:2 | 0:8"),
dict(name="storm",root=52,mode="minor",bar=6,upm=300,room=(1.9,4600),
    A="4:3 2:3 | 0:4 1:2 | 2:3 1:3 | -1:6",Ac=[0,5,2,6],
    A2="4:3 7:3 | 5:4 4:2 | 3:3 1:3 | 0:6",A2c=[0,5,6,0],
    B="7:2 8:2 9:2 | 8:4 6:2 | 5:2 6:2 7:2 | 6:3 4:3",Bc=[0,6,5,4],
    form="A A2 B A A2 B2",B2="9:2 8:2 7:2 | 6:4 8:2 | 7:2 5:2 3:2 | 4:6",B2c=[0,6,3,4],
    boss="0:6 | 2:4 1:2 | 4:6 | 3:3 1:3 | 0:6 | 5:4 4:2 | 3:3 1:3 | 0:6 | 7:6 | 6:4 4:2 | 5:3 2:3 | 4:6"),
dict(name="ice",root=59,mode="minor",bar=8,upm=168,room=(3.0,7600),
    A="4:3 2:1 7:4 | 5:2 4:2 2:4 | 3:3 5:1 7:4 | 6:6 -:2",Ac=[0,5,3,6],
    A2="4:3 7:1 9:4 | 8:2 7:2 5:4 | 6:3 4:1 3:4 | 4:6 -:2",A2c=[0,5,6,0],
    form="A A2 A",
    boss="0:6 1:2 | 2:8 | 3:4 2:4 | 1:8 | 0:4 4:4 | 5:8 | 3:4 1:4 | 0:8 | 4:6 2:2 | 0:8 | 3:4 5:4 | 6:8"),
dict(name="fire",root=52,mode="hijaz",bar=7,upm=286,room=(1.1,5200),
    A="0:1.5 1:1.5 2:2 3:2 | 4:3 3:1 2:1 1:2 | 2:1.5 3:1.5 4:2 5:2 | 4:5 -:2",Ac=[0,0,1,0],
    A2="4:1.5 5:1.5 6:2 5:2 | 4:3 3:1 2:1 3:2 | 1:1.5 2:1.5 3:1 2:1 1:2 | 0:5 -:2",A2c=[0,0,1,0],
    B="7:3 8:2 7:2 | 6:3 5:1 4:1 6:2 | 5:3 4:2 3:2 | 1:1.5 3:1.5 2:1 1:1 1:2",Bc=[0,3,3,1],
    form="A A2 B A B2 A2",B2="7:1.5 8:1.5 9:2 8:2 | 7:3 6:1 5:1 7:2 | 5:1.5 6:1.5 5:2 3:2 | 4:5 -:2",B2c=[0,3,3,0],
    boss="0:3 1:2 0:2 | 2:7 | 3:3 2:2 1:2 | 0:7 | 0:3 4:4 | 5:3 4:4 | 3:3 1:4 | 0:7 | 7:3 5:4 | 4:7 | 3:3 2:2 3:2 | 1:7"),
dict(name="ghost",root=48,mode="harmonic",bar=6,upm=246,room=(2.6,4200),
    A="0:2 2:2 4:2 | 5:4 4:2 | 3:2 1:2 6:2 | 4:6",Ac=[0,3,4,0],
    A2="7:2 6:2 7:2 | 8:4 5:2 | 6:2 4:2 1:2 | 0:6",A2c=[0,3,4,0],
    B="9:2 7:2 4:2 | 5:2 7:2 5:2 | 3:2 5:2 3:2 | 4:2 6:2 8:2",Bc=[0,5,3,4],
    form="A A2 B A A2 B2",B2="4:2 7:2 9:2 | 10:2 7:2 5:2 | 8:2 5:2 3:2 | 1:2 3:2 6:2",B2c=[0,3,3,4],
    boss="0:6 | 2:6 | 1:4 -1:2 | 0:6 | 4:6 | 5:4 3:2 | 1:4 6:2 | 0:6 | 4:6 | 7:4 5:2 | 3:6 | 4:6"),
dict(name="deepcity",root=53,mode="lydian",bar=6,upm=200,room=(2.6,6800),
    A="4:3 7:2 6:1 | 4:4 2:2 | 3:3 5:2 4:1 | 1:6",Ac=[0,0,1,1],
    A2="4:3 7:2 8:1 | 9:4 7:2 | 8:3 6:2 4:1 | 4:6",A2c=[0,5,4,0],
    form="A A2 B A2",B="9:2 8:1 7:3 | 8:2 6:1 3:3 | 7:2 5:1 2:3 | 4:3 1:3",Bc=[0,1,5,4],
    boss="0:3 4:3 | 3:4 2:2 | 1:3 3:3 | 5:6 | 4:3 7:3 | 5:4 4:2 | 3:3 1:3 | 0:6"
        +" | 7:3 4:3 | 5:4 3:2 | 2:3 0:3 | 1:6 | 0:3 4:3 | 5:4 7:2 | 6:3 1:3 | 0:6"),
dict(name="abyss",root=49,mode="phrygian",bar=8,upm=152,room=(3.4,3600),
    A="0:5 1:3 | 0:8 | 4:5 3:3 | 1:8",Ac=[0,0,3,1],
    A2="4:5 5:3 | 4:8 | 3:4 1:4 | 0:8",A2c=[0,5,1,0],
    form="A A2 A",
    boss="0:3 1:1 0:4 | 2:4 1:4 | 0:3 1:1 3:4 | 1:8 | 0:3 1:1 4:4 | 5:4 4:4 | 3:3 2:1 1:4 | 0:8 | 4:3 5:1 4:4 | 3:4 2:4 | 3:3 5:1 3:4 | 1:8"),
]
def sea(k):
    s=SEAS[k]
    seed(500+k)
    unit=60./s["upm"]
    form=s["form"].split()
    plan=[c for f in form for c in s[f+"c"]]
    bars=len(plan)
    bar=s["bar"]
    page=lambda:Page(unit,bars*bar,s["root"],s["mode"])
    a,b,c=page(),page(),page()
    for p in [a,b,c]:p.bar=bar
    W=bar*4
    # --- a: the tune of this sea ---------------------------------------------
    for i,f in enumerate(form):
        at=i*W
        text=s[f]
        if k==0:
            lead(a,"whistle" if i not in [2,5] else "reed",text,at,.42,2 if i not in [2,5] else 1,.12)
            if i>2:lead(a,"reed",text,at,.18,1,-.35)
        elif k==1:
            lead(a,"marimba",text,at,.55,1,.15,.22)
            if i>=2:lead(a,"whistle",text,at,.22,1,-.3)
        elif k==2:
            lead(a,"fiddle",text,at,.62,1,.1,.32)
            if i in [2,5]:lead(a,"choiroh",text,at,.20,0,-.3,.5)
        elif k==3:
            lead(a,"glass",text,at,.42,1,.2,.6)
            lead(a,"choiroo",text,at,.22,0 if i!=1 else 1,-.2,.6)
        elif k==4:lead(a,"oud",text,at,.62,1,.1,.2)
        elif k==5:
            lead(a,"gurdy" if i%3!=2 else "box",text,at,.42 if i%3!=2 else .5,1,.15,.4)
            if i%3==1:lead(a,"box",text,at,.22,2,-.4,.5)
        elif k==6:
            lead(a,"harp",text,at,.55,1,.1,.45)
            lead(a,"choirah" if i>1 else "whistle",text,at,.20,0 if i>1 else 1,-.25,.5)
        elif k==7:
            lead(a,"horns",text,at,.42,0,.0,.6)
    # accompaniment
    if k==0:chords(a,plan,bar,"guitar",[(0,0,1.),(1,1,.5),(2,2,.6),(3,0,.8),(4,2,.5),(5,3,.6)],.26,0,-.2)
    if k==1:
        chords(a,plan,bar,"guitar",[(0,0,1.),(1.5,2,.6),(3,3,.7),(4,1,.6),(5.5,2,.6),(7,3,.5)],.24,-1,-.3)
        drums(a,bars,bar,[("shake","o.ooo.oo",.45,.4),("low","x.....o.",.32,0.)])
    if k==2:
        chords(a,plan,bar,"guitar",[(i,[0,2,3,4,3,2][i],.9 if i==0 else .5) for i in range(6)],.24,0,-.25)
        pad(a,plan,bar,"oo",.15)
    if k==3:
        pad(a,plan,bar,"oo",.17,0,.7)
        chords(a,plan,bar,"harp",[(0,0,1.),(2,2,.6),(4,3,.7),(6,4,.5)],.30,-1,-.3,.5,3,2.2)
    if k==4:
        chords(a,plan,bar,"oud",[(0,0,1.),(1,2,.4),(2,3,.5),(3,0,.8),(4,2,.4),(5,0,.8),(6,2,.5)],.24,-1,-.3,.15)
        drums(a,bars,bar,[("low","x..o.o.",.34,0.),("tap","..o.o.x",.30,.25)])
    if k==5:
        chords(a,plan,bar,"spinet",[(0,0,1.),(2,"all",.45),(4,"all",.4)],.20,0,-.25,.3,3,.7)
        pad(a,plan,bar,"oo",.13,0,.6)
    if k==6:
        chords(a,plan,bar,"harp",[(i,[0,2,3,5,4,3][i],.8 if i==0 else .5) for i in range(6)],.24,-1,-.25,.45,3,1.8)
        pad(a,plan,bar,"ah",.10,0,.7,False)
    if k==7:
        pad(a,plan,bar,"oh",.22,0,.8)
        for i in range(bars):
            a.put(I.bell(s["root"]+36,3.2,"ship"),i*bar+(4 if i%2 else 6),.07,(-1)**i*.6,.9)
            if i%4==0:a.put(I.drum("gong"),i*bar,.35,0.,.6)
    if k in [0,2,3,5,6]:bass(a,plan,bar,[(0,0,bar*.5),(bar/2,4 if k!=3 else 0,bar*.4)],.30)
    # --- b: the fight ---------------------------------------------------------
    grid={6:("x..x.o","..o..o","o-oo-o"),8:("x..x..x.","....x..o","o-o-o-oo"),7:("x..x.x.","..o.o.o","o-oo-o-")}[bar]
    lows=[("x.....x.o.o.","taiko"),("x..o..x...o.o...","low"),("x.o.x.x.o.x.","taiko"),("x...o...x.......","taiko"),("x..x.x.","low"),("x...o.","taiko"),("x...o.","taiko"),("x.....o.x.o.....","taiko")][k]
    drums(b,bars,bar,[(lows[1],lows[0],.62,0.),
        (["slap","tap","snare","snare","slap","snare","tap","stomp"][k],["...x..","..o.x..o","...x.o","....x..o","..x.x.o","..x..x","..o.oo","....x..."][k],.42,.22),
        (["tap","slap","tap","shake","tap","tap","shake","low"][k],grid[2],.24,-.32)])
    if k==4:drums(b,bars,bar,[("anvil","...x...",.22,.45)],1.,2)
    if k==1:drums(b,bars,bar,[("clap","....x...",.4,-.2)])
    if k==5:drums(b,bars,bar,[("anvil","x.....",.08,.5)],1.,4)
    for i in range(3,bars,4):
        b.put(I.rise(bar*unit*.5),i*bar+bar*.5,.32,.2,.3)
        for j in range(4):b.put(I.drum("tap" if k!=2 else "snare",j%3),i*bar+bar-2+.5*j,.22+.09*j,.3-.2*j,.15)
    # driving low strings, in the metre of the sea
    pulse={6:[(0,0,.9),(1,0,.8),(2,4,.8),(3,0,.9),(4,0,.8),(5,2,.8)],8:[(0,0,.9),(1,0,.7),(2,0,.7),(3,2,.9),(4,0,.7),(5,0,.7),(6,4,.9),(7,2,.7)],7:[(0,0,.9),(1,0,.7),(2,2,.7),(3,0,.9),(4,2,.7),(5,0,.9),(6,1,.7)]}[bar]
    bass(b,plan,bar,pulse,.42,0 if s["root"]<52 else -1,"strings")
    bass(b,plan,bar,[(0,0,2),(bar/2 if bar!=7 else 3,0,1.5)],.34)
    chords(b,plan,bar,"guitar" if k not in [4,5] else ["oud","spinet"][k-4],[(x[0],"all",.8 if j else .5) for j,x in enumerate(pulse) if x[1]],.13,0,.35,.15,3,.35,.03)
    # --- c: the ruler of this sea ------------------------------------------------
    text=s["boss"]
    notes,total=tune(text)
    reps=int(round(bars*bar/total))
    assert abs(reps*total-bars*bar)<1e-6,(s["name"],total,bars*bar)
    voice=["brass","brass","brass","choirah","brass","gurdy","horns","brass"][k]
    for r_ in range(reps):
        at=r_*total
        lead(c,voice,text,at,.50 if k!=5 else .36,1 if k in [2,4,5,0] else 0,.1,.4)
        lead(c,"choirah" if k!=3 else "horns",text,at,.36,0 if s["root"]>51 else 1,-.25,.55)
        if k in [2,5]:lead(c,"fiddle",text,at,.25,2 if k==2 else 1,.4,.4)
        if k in [3,6]:lead(c,"glass",text,at,.15,2,.4,.6)
    for i,ch in enumerate(plan):
        for d in [0,4,7]:
            m=s["root"]+12*(0 if s["root"]>50 else 1)+12*((ch+d)//7)+c.mode[(ch+d)%7]-(12 if d==7 else 0)
            c.put(I.strings(m,bar*unit*.96,1.,round(2/unit)/1.),i*bar,.16,[-.5,.5,0.][d%3],.35)
        c.put(I.drum("taiko",i%3),i*bar,.62,-.15,.35)
        if i%2:
            for j in range(3):c.put(I.drum("taiko",j),i*bar+bar-1.5+.5*j,.26+.1*j,.2-.2*j,.3)
        if i%4==0:c.put(I.drum("cymbal",i%3),i*bar,.26,.3,.4)
        if i%8==0:c.put(I.drum("gong"),i*bar,.30,0.,.5)
    out=[balance(p.done(*s["room"])) for p in [a,b,c]]
    # One gain per layer: calm rests, the fight adds weight, the boss leads.
    goal=[-20.5,-19.,-18.5]
    for j in range(3):
        x=out[j]*db(goal[j]-lufs(out[j]))
        # Limiter over three laps, middle kept, so gain is continuous across the seam.
        x=limit(np.concatenate([x[-SR:],x,x[:SR]]),db(-3.5))[SR:-SR]
        out[j]=x
    size=0
    for j,l in enumerate("abc"):size+=save_ogg("sea%d%s"%(k,l),out[j] if l!="b" else out[j].mean(1),[.90,.88,.92][j])
    print("sea%d %-8s %5.1f s %4d kB  a %.1f b %.1f c %.1f LUFS"%(k,s["name"],len(out[0])/SR,size/1024,*[lufs(x) for x in out]))
    return dict(bar=bar*unit,unit=unit,beat=unit*(3 if bar==6 else 2 if bar==8 else bar),bars=bars,length=len(out[0])/SR)

def port():
    """The harbour: a squeeze-box waltzes home over plucked strings, the fiddle answers."""
    seed(77)
    unit=60./226
    bar=6
    A="2:2 4:1 7:2 6:1 | 4:3 5:2 4:1 | 3:2 5:1 7:2 5:1 | 4:5 -:1"
    A2="2:2 4:1 7:2 8:1 | 9:3 7:2 5:1 | 4:2 5:1 3:2 1:1 | 0:5 -:1"
    B="9:2 9:1 9:2 8:1 | 7:3 5:3 | 8:2 8:1 8:2 7:1 | 6:3 4:3"
    B2="9:2 10:1 11:2 9:1 | 7:3 5:3 | 4:2 3:1 1:2 6:1 | 7:5 -:1"
    plan=[0,0,3,0, 0,0,3,0]
    pa=[0,0,3,0];pa2=[0,5,4,0];pb=[0,5,4,4];pb2=[0,5,4,0]
    form=[(A,pa),(A2,pa2),(B,pb),(B2,pb2),(A,pa),(A2,pa2),(B,pb),(B2,pb2)]
    p=Page(unit,len(form)*4*bar,55,"major")
    p.bar=bar
    whole=[c for _,q in form for c in q]
    for i,(text,q) in enumerate(form):
        at=i*4*bar
        if i<4:lead(p,"reeds" if i<2 else "fiddle",text,at,.40 if i<2 else .50,0 if i<2 else 0,.08,.25)
        else:
            lead(p,"whistle" if i<6 else "reeds",text,at,.36,1 if i<6 else 0,.15,.3)
            lead(p,"fiddle",text,at,.24,0,-.35,.3)
    chords(p,whole,bar,"guitar",[(0,0,1.),(1,2,.45),(2,3,.55),(3,1,.8),(4,2,.45),(5,3,.55)],.27,-1,-.3,.2,3,1.1)
    chords(p,whole[16:],bar,"harp",[(2,4,.5),(5,5,.5)],.20,0,.45,.4,3,1.2)
    half=Page(unit,1,55,"major")
    bass(p,whole,bar,[(0,0,2.6),(3,4,2.)],.36,-1)
    pad(p,whole,bar,"oo",.075,-1,.5)
    for i in range(16,32):drums(p,i+1,bar,[("low","x..o..",.34,0.),("shake","o.oo.o",.30,.4),("tap",".....o",.20,-.3)],1.,99,i)
    for i in range(8,16):drums(p,i+1,bar,[("low","x..o..",.22,0.),("shake","o..o..",.24,.4)],1.,99,i)
    x=balance(p.done(1.3,5600))
    x*=db(-20.-lufs(x))
    x=limit(np.concatenate([x[-SR:],x,x[:SR]]),db(-3.5))[SR:-SR]
    size=save_ogg("port",x,.85)
    print("port %5.1f s %d kB %.1f LUFS"%(len(x)/SR,size/1024,lufs(x)))
    return dict(bar=bar*unit,unit=unit,beat=3*unit,bars=32,length=len(x)/SR)

def sting(name,beats,upm,root,mode,fill,tail=1.8,sec=1.8,level=-17.):
    seed(sum(map(ord,name)))
    p=Page(60./upm,beats,root,mode,False,tail)
    p.bar=4
    fill(p)
    x=balance(p.done(sec),.6)
    x*=db(level-lufs(x))
    x=limit(x,db(-2.5))
    n=int(.5*SR)
    x[-n:]*=np.linspace(1,0,n)[:,None]
    a=int(max(0,np.flatnonzero(abs(x).max(1)>.003)[0]-40))
    size=save_ogg(name,x[a:],.85)
    print("%-7s %4.1f s %d kB %.1f LUFS"%(name,(len(x)-a)/SR,size/1024,lufs(x)))
def stings():
    def win(p):
        p.put(I.rise(.7),0,.35,.2,.3)
        t="4:1 4:.5 4:.5 7:2 | 6:.5 7:.5 8:1 9:2 | 8:1 5:1 8:1 7:.5 8:.5 | 9:1 11:3"
        lead(p,"horns",t,2,.50,0,0.,.35)
        lead(p,"fiddle",t,2,.36,1,.3,.35)
        lead(p,"reeds",t,2,.24,0,-.3,.3)
        chords(p,[0,0,4,0],4,"guitar",[(0,"all",1.),(1,"all",.6),(2,"all",.8),(3,"all",.7)],.22,-1,-.3,.2,4,.7,.04)
        for i,c in enumerate([0,0,4,0]):
            p.put(I.choir(p.pitch(c,0),2.0,1.,"ah",True),2+4*i,.30,-.2,.5)
            p.put(I.choir(p.pitch(c+4,0),2.0,1.,"ah",True),2+4*i,.26,.3,.5)
            p.put(I.drum("taiko",i%3),2+4*i,.7,0,.3)
            for j in [1,2,2.5,3,3.5]:p.put(I.drum("snare",int(j*2)%3),2+4*i+j,.26,.2,.2)
        p.put(I.drum("cymbal"),2,.35,.3,.4);p.put(I.drum("cymbal",1),14,.45,-.2,.4);p.put(I.drum("gong"),14,.35,0,.4)
        for j in range(6):p.put(I.bell(p.pitch([0,2,4,7,9,11][j],2),1.8,"glass"),14.+.17*j,.13,.5-.2*j,.5)
    sting("win",18,176,55,"major",win,2.2)
    def lose(p):
        t="7:1.5 6:.5 5:2 | 4:1.5 3:.5 2:2 | 1:2 0:1 -1:1 | 0:4"
        lead(p,"reeds",t,0,.42,0,.1,.45)
        lead(p,"fiddle",t,0,.26,0,-.3,.45)
        for i,c in enumerate([0,5,3,0]):
            for d in [0,4,9]:p.put(I.choir(p.pitch(c+d,-1),4*p.u*.98,1.,"oh",True),4*i,.24,(d-4)*.1,.6)
        p.put(I.drum("gong"),0,.4,0,.5);p.put(I.drum("taiko"),12,.6,0,.5)
        p.put(I.bell(50,3.2,"ship"),13,.2,.2,.7)
    sting("lose",16,132,55,"harmonic",lose,2.,2.4,-19.)
    def unlock(p):
        for j in range(12):p.put(I.pluck(p.pitch([0,1,2,4,5,7,8,9,11,12,14,16][j],0),1.6,"harp",j%3),j*.17,.40,-.6+.1*j,.4)
        lead(p,"horns","4:.5 7:.5 9:3",2.,.46,0,0.,.4)
        lead(p,"glass","11:.5 14:.5 16:3",2.,.30,1,.3,.6)
        for d in [0,4,9]:p.put(I.choir(p.pitch(d,0),1.9,1.,"ah",True),3,.28,(d-4)*.1,.5)
        p.put(I.drum("taiko"),3,.6,0,.3);p.put(I.drum("cymbal"),3,.4,.3,.4)
        p.put(I.rise(.9),.5,.35,-.2,.3)
    sting("unlock",7,138,55,"major",unlock,1.7)
if __name__=="__main__":
    want=sys.argv[1:] or ["port","stings"]+["sea%d"%i for i in range(8)]
    table=ART/"score"/"beats.json"
    beats=json.loads(table.read_text()) if table.exists() else {}
    for w in want:
        if w=="port":beats["port"]=port()
        elif w=="stings":stings()
        else:beats[w]=sea(int(w[3:]))
    table.parent.mkdir(exist_ok=True)
    table.write_text(json.dumps(beats,indent=1,sort_keys=True))
