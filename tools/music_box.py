"""The calm music of the Sea in a Bottle: a music box somewhere on the shelf, warm strings under it, a little glass.
Our own tune, forty-eight bars of slow waltz: sixteen in D minor, sixteen that open into F major,
and the first sixteen again with a second voice, ending where they began.  python tools/music_box.py -> game/art/score/music_box.ogg"""
import numpy as np,soundfile as sf,json,pathlib
R=44100;BEAT=60/84;BAR=3*BEAT;BARS=48;N=int(BARS*BAR*R);ART=pathlib.Path(__file__).resolve().parents[1]/'game/art/score';rng=np.random.default_rng(11);out=np.zeros((N,2))
hz=lambda m:440*2**((m-69)/12)
def put(x,at,pan=0.,g=1.):
    i=int(at*R)%N;x=np.asarray(x)*g;s=np.stack([x*np.cos((pan+1)*np.pi/4),x*np.sin((pan+1)*np.pi/4)],1)
    while len(s):k=min(len(s),N-i);out[i:i+k]+=s[:k];s=s[k:];i=0          # what rings on at the end is heard at the start
def tine(m,v=1.,long=2.6):
    t=np.arange(int(long*R))/R;f=hz(m);x=sum(a*np.sin(2*np.pi*f*k*t+p)*np.exp(-t*d) for k,a,d,p in((1,1.,2.1,0),(2.0,.22,3.6,.4),(3.01,.10,5.,1.),(6.27,.10,13.,0),(11.3,.04,26.,0)))
    return x*np.minimum(1,t/.0015)*v
def pad(ms,long,v):
    t=np.arange(int(long*R))/R;env=np.minimum(1,t/1.1)*np.minimum(1,(long-t)/1.3);x=0
    for m in ms:
        for d in(-.07,.0,.06):
            f=hz(m+d);x=x+sum(np.sin(2*np.pi*f*k*t+rng.uniform(0,6)+.25*np.sin(2*np.pi*4.7*t))/k**1.9 for k in range(1,7))
    return x*env*v/len(ms)
# chords: bass, then the notes of the accompaniment
D,A7,Bb,F,Gm,C,Em=(38,(62,65,69)),(45,(61,64,67)),(46,(62,65,70)),(41,(60,65,69)),(43,(62,67,70)),(48,(60,64,67)),(40,(61,64,70))
CH=[D,D,Gm,D,Bb,F,Em,A7,D,D,Gm,C,F,Bb,A7,D]
CH=CH+[F,C,D,A7,Bb,F,Gm,C,F,C,Bb,Gm,Em,A7,D,A7]+CH
# tune: (beats, note) bar after bar; 0 rests
T=[(1,81),(1,77),(1,74),(2,76),(1,77),(1,79),(1,77),(1,74),(3,77),(1,82),(1,81),(1,79),(2,81),(1,77),(1,79),(.5,77),(.5,76),(1,74),(3,73),
   (1,81),(1,77),(1,74),(2,76),(1,77),(1,79),(1,82),(1,86),(3,84),(1,81),(.5,82),(.5,84),(1,81),(1,79),(1,77),(1,74),(1,76),(1,73),(1,76),(3,74)]
MID=[(2,84),(1,81),(2,79),(1,76),(1,77),(1,81),(1,86),(3,85),(1,86),(1,82),(1,77),(2,81),(1,77),(1,79),(1,82),(1,86),(3,84),
   (1,84),(1,86),(1,89),(2,88),(1,84),(1,86),(1,82),(1,77),(1,79),(1,82),(1,79),(2,76),(1,79),(1,85),(1,81),(1,76),(3,77),(1,76),(1,73),(1,69)]
b=0.
for j,(n,m) in enumerate(T+MID+T):
    if m and b>=96:put(tine(m-12,.20,3.),b*BEAT+.03,-.45)          # the second voice of the return
    if m:put(tine(m,.50),b*BEAT+rng.uniform(-.008,.012),.15);put(tine(m+12,.12),b*BEAT+.01,-.2)
    b+=n
assert abs(b-3*BARS)<1e-6,b
for i,(bass,c) in enumerate(CH):
    o=i*BAR;put(tine(bass+12,.34,3.2),o,-.35)
    for k in range(6):
        if k:put(tine(c[(k+i)%3]+(12 if k in(3,4) else 0),.15 if k%2 else .19,1.8),o+k*BEAT/2+rng.uniform(0,.01),-.3+.12*k)
    if i%2==0:put(pad((bass+12,c[0]-12,c[1]-12,c[2]-12),2*BAR+1.2,.085),o-.5,-.25);put(pad((c[1],c[2]),2*BAR+1.2,.030),o-.2,.4)
# A finger on the glass now and then, and the works of the box
for at,m in((5.8,98),(14.9,93),(23.6,100),(31.2,95),(44.1,96),(57.3,101),(70.2,98),(83.5,93),(96.4,98)):put(tine(m,.05,3.5),at,.7)
t=np.arange(int(.02*R))/R
for k in range(BARS*6):put(rng.normal(size=len(t))*np.exp(-t*420),k*BEAT/2,.5,.006)
# Room: a soft tail, folded round the loop
ir=int(1.9*R);e=np.exp(-np.arange(ir)/R*3.1);wet=np.stack([np.fft.irfft(np.fft.rfft(out[:,c])*np.fft.rfft(np.pad(np.convolve(rng.normal(size=ir)*e,np.ones(9)/9,'same'),(0,N-ir))),N) for c in(0,1)],1);out+=wet*(.16*out.std()/wet.std()/.5)
ref,_=sf.read(ART/'three_sheets.ogg');out*=np.sqrt((ref**2).mean())/np.sqrt((out**2).mean())*.95;out=np.tanh(out*1.02)*.98;print('peak',abs(out).max().round(2),'len',N/R)
with sf.SoundFile(ART/'music_box.ogg','w',R,2,format='OGG',subtype='VORBIS',compression_level=.86) as f:
    for k in range(0,N,8192):f.write(out[k:k+8192])
p=ART/'beats.json';j=json.loads(p.read_text());j['sea10']=dict(bar=BAR,bars=BARS,beat=BEAT,length=N/R,unit=BEAT/2);p.write_text(json.dumps(j,indent=1))
print((ART/'music_box.ogg').stat().st_size)
