"""Loudness of a recorded take over time. python clip.py take.wav log.txt"""
import sys,re
import soundfile as sf
from dsp import *
from look import octaves
x,r=sf.read(sys.argv[1])
if r!=SR:x=resample_poly(x,147,160,axis=0) if r==48000 else x
marks=[(a,float(b)) for a,b in re.findall(r"CLIP (\w+) ([\d.]+)",open(sys.argv[2],errors="ignore").read())]
lag=float(sys.argv[3]) if len(sys.argv)>3 else max(0,len(x)/SR-marks[-1][1]-.4)
print("whole take %.1f s: %.1f LUFS integrated, true peak %.1f dB, plain mean %.1f dB"%(len(x)/SR,lufs(x),truepeak(x),10*np.log10(np.mean(x**2)+1e-12)))
for (a,s),(b,e) in zip(marks,marks[1:]):
    y=x[int((s+lag)*SR):int((e+lag)*SR)]
    if len(y)<SR:continue
    st=[-.691+10*np.log10(v+1e-12) for v in blocks(y,SR,3.,1.)] if len(y)>3*SR else [0]
    print("%-7s %5.1f s  %6.1f LUFS  peak %5.1f  short-term %5.1f to %5.1f  octaves %s"%(a,e-s,lufs(y),truepeak(y),min(st),max(st)," ".join("%.0f"%v for v in octaves(y))))
print("every 5 s:"," ".join("%.0f"%lufs(x[i:i+5*SR]) for i in range(0,len(x)-5*SR,5*SR)))
