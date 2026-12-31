"""Shared building blocks: filters, noise, rooms, loudness (ITU-R BS.1770), file output. Everything is synthesised."""
from pathlib import Path
import numpy as np
import soundfile as sf
from scipy.signal import butter,sosfilt,lfilter,resample_poly,fftconvolve
SR=44100
ART=Path(__file__).resolve().parents[2]/"game"/"art"
TAU=2*np.pi
rng=np.random.default_rng(1701)
def seed(n):
    global rng
    rng=np.random.default_rng(n)
def T(sec):return np.arange(int(sec*SR))/SR
def hz(m):return 440.*2**((m-69)/12)
def db(x):return 10**(x/20)
def white(sec):return rng.normal(size=int(sec*SR))
def lp(x,f,o=2):return sosfilt(butter(o,min(f,SR*.47),"low",fs=SR,output="sos"),x,axis=0)
def hp(x,f,o=2):return sosfilt(butter(o,f,"high",fs=SR,output="sos"),x,axis=0)
def bp(x,a,b,o=2):return sosfilt(butter(o,[a,min(b,SR*.47)],"band",fs=SR,output="sos"),x,axis=0)
def band(sec,a,b,o=2):
    m=int(sec*SR)
    x=bp(rng.normal(size=m+2205),a,b,o)[-m:]
    return x/(np.std(x)+1e-9)
def ring(x,f,q):
    """Resonator with unit peak gain."""
    w=TAU*f/SR
    r=np.exp(-w/(2*q))
    return lfilter([1-r],[1,-2*r*np.cos(w),r*r],x)*2*np.sin(w)
def decay(sec,tau,start=0.):
    t=T(sec)-start
    return np.where(t>=0,np.exp(-np.maximum(t,0)/tau),0.)
def swell(sec,attack,hold,release):
    t=T(sec)
    a=np.clip(t/max(attack,1e-4),0,1)
    r=np.clip((attack+hold+release-t)/max(release,1e-4),0,1)
    return np.sin(a*np.pi/2)**2*np.sin(r*np.pi/2)**2
def curve(sec,points):
    """Straight lines between (time,value) points."""
    t=T(sec)
    return np.interp(t,[p[0] for p in points],[p[1] for p in points])
def phase(f):return TAU*np.cumsum(f)/SR
def drift(sec,rate,amount):
    """Slow random motion, for anything alive."""
    n=int(sec*SR)
    k=max(4,int(sec*rate)+4)
    y=rng.normal(size=k)
    from scipy.interpolate import CubicSpline
    return amount*CubicSpline(np.linspace(0,n,k),y)(np.arange(n))
def saw(f,partials=40,tilt=1.):
    """Band limited saw along a frequency curve."""
    p=phase(f)
    top=float(np.max(f))
    y=np.zeros(len(f))
    for k in range(1,partials+1):
        if k*top>SR*.45:break
        y+=np.sin(k*p+k*k*.7)/k**tilt
    return y
def formants(x,list_of):
    """Parallel resonances (Hz, gain, q)."""
    return sum(g*ring(x,f,q) for f,g,q in list_of)
def drive(x,k):return np.tanh(x*k)/np.tanh(k)
def mix(sec,*parts):
    """Sum of (signal, start seconds, gain)."""
    y=np.zeros(int(sec*SR))
    for x,at,g in parts:
        a=int(at*SR)
        if a>=len(y):continue
        m=min(len(x),len(y)-a)
        y[a:a+m]+=x[:m]*g
    return y
_rooms={}
def room(sec=1.4,bright=5200,early=8,width=True,seed_no=9):
    key=(sec,bright,early,width,seed_no)
    if key not in _rooms:
        r=np.random.default_rng(seed_no)
        n=int(sec*1.15*SR)
        t=np.arange(n)/SR
        out=[]
        for c in range(2 if width else 1):
            x=r.normal(size=n)
            tail=sum(sosfilt(butter(1,[a,b],"band",fs=SR,output="sos"),x)*np.exp(-6.9*t/(sec*k)) for a,b,k in [(110,500,1.),(500,min(2200,bright*.6),.85),(min(2200,bright*.6),bright,.5)])
            tail*=np.clip(t/.018,0,1)
            tail/=np.sqrt(np.sum(tail**2))
            for j in range(early):
                tail[int((.006+.0065*j+.004*r.random())*SR)]+=(.42*.8**j)*r.choice([-1,1])
            out.append(tail)
        _rooms[key]=np.array(out).T
    return _rooms[key]
def wet(x,amount=.25,sec=1.2,bright=5200):
    """Mono effect in a mono space, tail kept."""
    ir=room(sec,bright,8,False)[:,0]
    y=np.concatenate([x,np.zeros(int(sec*.8*SR))])
    return y+amount*fftconvolve(y,ir)[:len(y)]

AIM=np.array([-15,-8.5,-6,-6,-8,-11,-15,-20.])
def balance(x,amount=.75,most=8.):
    """Octave-wide zero-phase equaliser towards one house curve that survives a phone speaker. Circular, so loops stay loops."""
    c=np.array([63,125,250,500,1000,2000,4000,8000.])
    X=np.fft.rfft(x,axis=0)
    f=np.fft.rfftfreq(len(x),1/SR)
    e=(abs(X)**2).reshape(len(f),-1).sum(1)
    v=np.array([e[(f>=k/2**.5)&(f<k*2**.5)].sum() for k in c])
    now=10*np.log10(v/v.sum()+1e-9)
    g=np.clip((AIM-now)*amount,-most,most)
    curve=10**(np.interp(np.log(f+1),np.log(c),g)/20)
    curve*=1/np.sqrt(1+(45/np.maximum(f,1))**6)
    return np.fft.irfft(X*(curve if x.ndim==1 else curve[:,None]),len(x),axis=0)

# --- loudness --------------------------------------------------------------
_K=None
def kweight(x,rate=SR):
    from scipy.signal import bilinear
    def shelf(f0,g,q):
        k=np.tan(np.pi*f0/rate);vh=10**(g/20);vb=vh**.4996667741545416
        a0=1+k/q+k*k
        return [(vh+vb*k/q+k*k)/a0,2*(k*k-vh)/a0,(vh-vb*k/q+k*k)/a0],[1,2*(k*k-1)/a0,(1-k/q+k*k)/a0]
    b,a=shelf(1681.974450955533,3.999843853973347,.7071752369554196)
    y=lfilter(b,a,x,axis=0)
    k=np.tan(np.pi*38.13547087602444/rate);q=.5003270373238773
    a0=1+k/q+k*k
    return lfilter([1,-2,1],[1,2*(k*k-1)/a0,(1-k/q+k*k)/a0],y,axis=0)
def blocks(x,rate=SR,win=.4,hop=.1):
    x=x.reshape(len(x),-1)
    y=kweight(np.concatenate([x,np.zeros((max(0,int(win*rate)-len(x)),x.shape[1]))]),rate)**2
    c=np.vstack([np.zeros((1,x.shape[1])),np.cumsum(y,0)])
    n=int(win*rate)
    i=np.arange(0,len(y)-n+1,int(hop*rate))
    return ((c[i+n]-c[i])/n).sum(1)
def lufs(x,rate=SR):
    e=blocks(x,rate)
    l=-.691+10*np.log10(e+1e-12)
    g=e[l>-70]
    if not len(g):return -99.
    rel=-.691+10*np.log10(g.mean())-10
    g=e[(l>-70)&(l>rel)]
    return -.691+10*np.log10(g.mean())
def loudest(x,win=.1,rate=SR):
    return -.691+10*np.log10(blocks(x,rate,win,win/4).max()+1e-12)
def truepeak(x):
    y=resample_poly(x,4,1,axis=0)
    return 20*np.log10(max(abs(y).max(),1e-9))

# --- output -----------------------------------------------------------------
def limit(x,ceiling):
    """Look-ahead gain reduction, 1.5 ms in and 60 ms out, linked channels."""
    from scipy.ndimage import maximum_filter1d,uniform_filter1d
    m=abs(x).reshape(len(x),-1).max(1)
    need=np.maximum(1.,maximum_filter1d(m,2*66+1)/ceiling)
    a=np.exp(-1/(.06*SR))
    # Release without a Python loop: maximum of decaying peaks in the log domain.
    L=np.log(need)
    k=np.arange(len(L))
    rel=np.maximum.accumulate(L+k*(-np.log(a))*.12)-k*(-np.log(a))*.12
    L=np.maximum(L,np.maximum(rel,0))
    g=np.exp(-uniform_filter1d(L,66))
    y=x*(g if x.ndim==1 else g[:,None])
    return np.clip(y,-ceiling,ceiling)
def finish(x,target=-14.,ceiling=-2.,fade=.03,low=55):
    """Trim, remove DC and rumble, bring to a common short loudness, keep peaks under the ceiling."""
    x=hp(x,low,2)
    top=abs(x).max()
    live=np.flatnonzero(abs(x)>top*.0022)
    first=np.flatnonzero(abs(x)>top*.009)[0]
    x=x[max(0,first-int(.0015*SR)):live[-1]+1].copy()
    # Low sounds get overtones until enough of them is left above 200 Hz for a phone.
    for _ in range(6):
        s=abs(np.fft.rfft(x))**2
        if s[np.fft.rfftfreq(len(x),1/SR)>200].sum()>s.sum()*.30:break
        a=x/abs(x).max()
        x=lp(a,240,1)*.72+hp(a,240,1)+.35*hp(np.tanh(5*a)-.3*np.tanh(5*a)**2,230,2)*abs(lp(abs(a),30,1))**.3
    n=int(min(fade,len(x)/SR*.3)*SR)
    x[-n:]*=np.cos(np.linspace(0,np.pi/2,n))**2
    m=int(.0012*SR)
    x[:m]*=np.linspace(0,1,m)
    for _ in range(3):
        x=x*db(target-loudest(x))
        x=limit(x,db(ceiling))
    over=truepeak(x)
    if over>ceiling+.3:x*=db(ceiling-over)
    return x-np.mean(x)
def save_wav(name,x,**k):
    folder=ART/"snd"
    folder.mkdir(exist_ok=True)
    x=finish(x,**k)
    for old in folder.glob(name+".*"):old.unlink()
    # Short sounds stay as samples (cheap to start in crowds), long ones become Vorbis.
    if len(x)>1.6*SR:save_ogg(name,x,.93,"snd")
    else:sf.write(folder/(name+".wav"),x.astype(np.float32),SR,subtype="PCM_16")
    return len(x)/SR
def save_ogg(name,x,level=.55,folder="score"):
    """level is libsndfile's compression level: 0 best quality, 1 smallest."""
    place=ART/folder
    place.mkdir(exist_ok=True)
    x=np.asarray(x,dtype=np.float32)
    with sf.SoundFile(place/(name+".ogg"),"w",SR,1 if x.ndim==1 else x.shape[1],format="OGG",subtype="VORBIS",compression_level=level) as f:
        for i in range(0,len(x),8192):f.write(x[i:i+8192])
    return (place/(name+".ogg")).stat().st_size
