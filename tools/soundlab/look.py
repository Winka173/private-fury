"""Judging by measurement: octave balance, seam, crest, and a spectrogram sheet. python look.py out.png files..."""
import sys
import numpy as np
import soundfile as sf
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from dsp import *
def octaves(x):
    m=x.reshape(len(x),-1)
    s=(abs(np.fft.rfft(m,axis=0))**2).sum(1)
    f=np.fft.rfftfreq(len(m),1/SR)
    v=np.array([s[(f>=c/2**.5)&(f<c*2**.5)].sum() for c in [63,125,250,500,1000,2000,4000,8000]])
    return 10*np.log10(v/v.sum()+1e-9)
def seam(x):
    """Largest step across the join against the usual largest steps of the piece."""
    m=x.reshape(len(x),-1).mean(1)
    d=abs(np.diff(m))
    z=np.r_[m[-1200:],m[:1200]]
    e=abs(np.diff(z,2))[1190:1210].max()
    return e/(np.percentile(abs(np.diff(m,2)),99.9)+1e-9),20*np.log10((np.std(m[-2000:])+1e-6)/(np.std(m[:2000])+1e-6))
if __name__=="__main__":
    names=sys.argv[2:]
    fig,ax=plt.subplots(-(-len(names)//4),4,figsize=(20,2.6*-(-len(names)//4)),squeeze=False)
    for a in ax.flat:a.axis("off")
    print("name             LUFS  peak  crest | 63 125 250 500 1k 2k 4k 8k | seam")
    for n,a in zip(names,ax.flat):
        x,r=sf.read(n)
        m=x.reshape(len(x),-1).mean(1)
        o=octaves(x)
        j=seam(x)
        k=n.replace("\\","/").split("/")[-1]
        print("%-16s %5.1f %5.1f %5.1f | %s | %.2f"%(k,lufs(x),truepeak(x),20*np.log10(abs(m).max()/np.std(m))," ".join("%3.0f"%v for v in o),j[0]))
        a.specgram(m+1e-7*np.random.normal(size=len(m)),NFFT=2048,noverlap=1024,Fs=SR,vmin=-140,vmax=-40,cmap="magma")
        a.set_ylim(40,12000);a.set_yscale("log");a.set_title(k,fontsize=9)
    plt.tight_layout();plt.savefig(sys.argv[1],dpi=60)
