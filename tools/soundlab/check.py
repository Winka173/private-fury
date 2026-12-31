"""Every file: length, short loudness, true peak, DC, silent start, seam of loops, share of energy a phone cannot play."""
import sys
from pathlib import Path
import numpy as np
import soundfile as sf
from dsp import *
from look import seam
BEDS={"sea_open","sea_port","wind","hull","rain"}
bad=0;rows=[]
def fail(n,why):
    global bad
    bad+=1;print("BAD",n,why)
for p in sorted((ART/"snd").iterdir())+sorted((ART/"score").iterdir()):
    if p.suffix not in [".wav",".ogg"]:continue
    x,r=sf.read(p)
    m=x.reshape(len(x),-1)
    loop=p.stem in BEDS or p.stem.startswith(("sea","port")) and p.parent.name=="score"
    tp=truepeak(x)
    if r!=SR:fail(p.name,"rate")
    if tp>-.8:fail(p.name,"true peak %.1f"%tp)
    dc=abs(m.mean(0)).max()
    if dc>.0015:fail(p.name,"dc %.4f"%dc)
    top=abs(m).max()
    lead=np.flatnonzero(abs(m).max(1)>.01*top)[0]/SR
    if lead>.06 and not loop:fail(p.name,"late start %.0f ms"%(lead*1000))
    l=lufs(x) if loop or p.parent.name=="score" else loudest(x)
    if not (-27<l<-10):fail(p.name,"loudness %.1f"%l)
    j=seam(x)
    if loop and j[0]>2.5:fail(p.name,"seam step %.2f"%j[0])
    if not loop and abs(m[-30:]).max()>.01:fail(p.name,"clicks at the end")
    s=abs(np.fft.rfft(m.mean(1)))**2
    f=np.fft.rfftfreq(len(m),1/SR)
    phone=10*np.log10(s[f>200].sum()/s.sum())
    if phone<-6.5:fail(p.name,"thin on a phone: %.1f dB left above 200 Hz"%phone)
    rows.append((p.stem,len(x)/SR,l,tp,phone))
if "-v" in sys.argv:
    for q in rows:print("%-14s %5.2f s %6.1f %5.1f %5.1f"%q)
for a in ["a","b","c"]:
    n=[len(sf.read(ART/"score"/("sea%d%s.ogg"%(k,a)))[0]) for k in range(8)]
    if a=="a":first=n
    elif n!=first:fail("layers","unequal length "+str((first,n)))
print("CHECK %d files, %d bad"%(len(rows),bad))
