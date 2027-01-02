"""The calm music of the Living Chart: a lute and a bass viol in a mapmaker's room, a recorder now and then, the pen on the paper.
Our own tune, thirty-two bars of slow four: eight in G dorian twice, eight that look out of the window in B flat, and the first
eight again with a second voice.  python tools/quill_pavane.py -> game/art/score/quill_pavane.ogg"""
import numpy as np,soundfile as sf,json,pathlib
R=44100;BEAT=60/76;BAR=4*BEAT;BARS=32;N=int(BARS*BAR*R);ART=pathlib.Path(__file__).resolve().parents[1]/'game/art/score';rng=np.random.default_rng(12);out=np.zeros((N,2));hz=lambda m:440*2**((m-69)/12)
def put(x,at,pan=0.,g=1.):
    i=int(at*R)%N;x=np.asarray(x)*g;s=np.stack([x*np.cos((pan+1)*np.pi/4),x*np.sin((pan+1)*np.pi/4)],1)
    while len(s):k=min(len(s),N-i);out[i:i+k]+=s[:k];s=s[k:];i=0
def pluck(m,v=1.,long=2.4):
    """A gut string: bright for a moment, then round."""
    t=np.arange(int(long*R))/R;f=hz(m);x=0
    for k in range(1,13):x=x+np.sin(2*np.pi*f*k*(1+.00018*k*k)*t+.3*k)*np.sin(np.pi*k*.17)/k**1.05*np.exp(-t*(1.3+.62*k))
    return x*np.minimum(1,t/.002)*v
def viol(m,long,v):
    t=np.arange(int(long*R))/R;env=np.minimum(1,t/.35)*np.minimum(1,(long-t)/.5);vib=.0035*np.sin(2*np.pi*5.1*t)*np.minimum(1,t/.9);p=2*np.pi*hz(m)*np.cumsum(1+vib)/R;x=sum(np.sin(p*k+rng.uniform(0,6))/k**1.35 for k in range(1,9));return x*env*v
def flute(m,long,v):
    t=np.arange(int(long*R))/R;env=np.minimum(1,t/.07)*np.minimum(1,(long-t)/.12);p=2*np.pi*hz(m)*np.cumsum(1+.004*np.sin(2*np.pi*4.8*t)*np.minimum(1,t/.5))/R;return (np.sin(p)+.12*np.sin(2*p)+.05*np.sin(3*p)+.012*rng.normal(size=len(t)))*env*v
Gm,F,Eb,D,Bb,Cm,C,Dm=(43,(62,67,70)),(41,(60,65,69)),(39,(63,67,70)),(38,(62,66,69)),(46,(62,65,70)),(36,(63,67,72)),(36,(64,67,72)),(38,(62,65,69))
A_=[Gm,F,Gm,D,Gm,C,D,Gm];B_=[Bb,F,Gm,Dm,Eb,Bb,Cm,D];CH=A_+A_+B_+A_
T=[(2,74),(1,72),(1,70),(1.5,69),(.5,70),(2,72),(1,70),(1,67),(1,69),(1,70),(3,69),(1,0),(1,70),(1,72),(1,74),(1,75),(1.5,76),(.5,74),(1,72),(1,76),(1,74),(1,72),(.5,70),(.5,69),(1,66),(4,67)]
V=[(2,74),(1,77),(1,74),(1.5,72),(.5,69),(2,72),(1,70),(.5,72),(.5,74),(1,70),(1,67),(3,69),(1,74),(1,75),(1,74),(1,72),(1,70),(1.5,74),(.5,72),(1,70),(1,65),(1,67),(1,69),(1,70),(1,72),(3,74),(1,0)]
b=0.
for part,(seq,who) in enumerate(((T,0),(T,1),(V,2),(T,3))):
    for n,m in seq:
        if m:
            at=b*BEAT+rng.uniform(-.01,.012)
            if who in(0,1,3):put(pluck(m,.50),at,-.15)
            if who==1 and n>=1:put(pluck(m-12 if m>69 else m-5,.20),at+.02,-.4)
            if who in(2,3):put(flute(m+(12 if who==3 else 0),n*BEAT*.96,.155 if who==2 else .060),at,.35)
        b+=n
assert abs(b-4*BARS)<1e-6,b
for i,(bass,c) in enumerate(CH):
    o=i*BAR;put(viol(bass,BAR*1.02,.105),o,.25)
    if i>=8:put(viol(c[i%3]-12,BAR*1.0,.040),o+.05,.55)
    for k in range(8):
        m=(c[0],c[1],c[2],c[1],c[0]+12,c[2],c[1],c[2])[k] if i%2 else (c[0],c[2],c[1],c[2],c[1],c[0]+12,c[2],c[1])[k]
        put(pluck(m-(12 if k==0 else 0),.25 if k==0 else .145,1.9),o+k*BEAT/2+rng.uniform(0,.014),-.45+.06*k)
# The pen: a few strokes on dry paper, between the phrases
for at in (6.,18.7,31.2,49.,62.,74.5,90.,97.3):
    for j in range(3):
        n=int((.10+.13*rng.random())*R);x=rng.normal(size=n);x=np.diff(np.convolve(x,np.ones(3)/3,'same'),prepend=0)*np.sin(np.pi*np.arange(n)/n)**1.5;put(x,at+.27*j,.6,.045)
ir=int(1.5*R);e=np.exp(-np.arange(ir)/R*4.);wet=np.stack([np.fft.irfft(np.fft.rfft(out[:,c])*np.fft.rfft(np.pad(np.convolve(rng.normal(size=ir)*e,np.ones(11)/11,'same'),(0,N-ir))),N) for c in(0,1)],1);out+=wet*(.15*out.std()/wet.std()/.5)
ref,_=sf.read(ART/'three_sheets.ogg');out*=np.sqrt((ref**2).mean())/np.sqrt((out**2).mean())*.92;out=np.tanh(out*1.02)*.98;print('peak',abs(out).max().round(2),'len',round(N/R,1))
with sf.SoundFile(ART/'quill_pavane.ogg','w',R,2,format='OGG',subtype='VORBIS',compression_level=.99) as f:
    for k in range(0,N,8192):f.write(out[k:k+8192])
p=ART/'beats.json';j=json.loads(p.read_text());j['sea11']=dict(bar=BAR,bars=BARS,beat=BEAT,length=N/R,unit=BEAT/2);p.write_text(json.dumps(j,indent=1));print((ART/'quill_pavane.ogg').stat().st_size)
