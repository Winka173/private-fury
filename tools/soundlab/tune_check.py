"""Pitch of every instrument against equal temperament, in cents, from the strongest partials."""
import numpy as np
import players as I
from dsp import *
def cents(x,m,harm=(1,2,3)):
    n=2**18
    s=abs(np.fft.rfft(x*np.hanning(len(x)),n))
    f=np.fft.rfftfreq(n,1/SR)
    out=[]
    for k in harm:
        a=(f>hz(m)*k*.96)&(f<hz(m)*k*1.04)
        i=np.flatnonzero(a)[np.argmax(s[a])]
        out.append((s[i],1200*np.log2(f[i]/hz(m)/k)))
    return max(out)[1]
bad=0
for name,f,notes in [(k,lambda m,k=k:I.pluck(m,1.5,k),[45,57,69,81]) for k in ["guitar","oud","harp","bass","spinet"]]+[("reed",lambda m:I.reed(m,1.),[55,67,79]),("fiddle",lambda m:I.fiddle(m,1.),[55,67,79]),
        ("whistle",lambda m:I.whistle(m,1.),[74,86]),("choir",lambda m:I.choir(m,1.),[45,57]),("horn",lambda m:I.horn(m,1.),[41,53]),("gurdy",lambda m:I.gurdy(m,1.),[60,72]),("strings",lambda m:I.strings(m,1.),[41,53]),("glass",lambda m:I.bell(m,2.,"glass"),[71,83]),("marimba",lambda m:I.bell(m,1.,"marimba"),[69,81]),("ship",lambda m:I.bell(m,2.,"ship"),[62])]:
    c=[cents(f(m),m) for m in notes]
    # A second course or a chorus sits a few cents wide by design.
    wrong=max(map(abs,c))>14
    bad+=wrong
    print("%-8s"%name," ".join("%+6.1f"%v for v in c),"BAD" if wrong else "")
print("TUNE bad=",bad)
