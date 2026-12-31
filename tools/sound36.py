"""Short non-musical foley made from the game's recordings and filtered noise."""
from pathlib import Path
import numpy as np
from scipy.io.wavfile import read, write
from scipy.signal import butter,sosfilt
art=Path(__file__).resolve().parents[1]/"game"/"art"
rate=44100
rng=np.random.default_rng(360)
def sample(name):
    hz,x=read(art/(name+".wav"))
    data=x.astype(float)/32768.
    if x.ndim>1:data=data.mean(axis=1)
    return np.interp(t,np.arange(len(data))/hz,data,right=0)
def noise(a,b):
    return sosfilt(butter(3,[a,b],"bandpass",fs=rate,output="sos"),rng.normal(size=len(t)))
def save(name,x):
    x*=np.clip(t*800,0,1)*np.clip((t[-1]-t)*13,0,1)
    x=x[:np.flatnonzero(abs(x)>.0007)[-1]+1]
    write(art/(name+"36.wav"),rate,(x/np.max(abs(x))*26600).astype("<i2"))
def at(sec,span):return np.exp(-np.maximum(0,t-sec)/span)*(t>=sec)
t=np.arange(rate*2)/rate
save("bow",noise(2100,6500)*at(.001,.018)*.42+.24*np.sin(6.283*(247*t-.89*np.exp(-t*68)))*at(.001,.036)+noise(530,1750)*np.exp(-((t-.078)/.057)**2)*.29)
save("stick",noise(970,4400)*at(.002,.011)+noise(130,510)*at(.002,.043)*1.66+sample("timber33")*.12*at(.001,.056))
save("rope",noise(2500,7700)*at(.01,.041)+noise(1200,3500)*at(.083,.085)+sample("timber33")*.39)
save("iron",sum(np.sin(6.283*f*t)*at(.003,.105)/i for i,f in enumerate([522,1284,2137,4120],1))+noise(1800,8200)*at(.003,.022)*3)
save("fly",(.4*noise(620,1350)+.035*np.sin(6.283*(790*t-425*t*t))+noise(140,430))*np.exp(-((t-.19)/.118)**2))
save("ram",(sample("timber33")*.25+noise(100,410)*1.4)*(at(.002,.08)+at(.115,.06)+at(.21,.056))+noise(2000,7200)*at(.25,.033)*.18)
save("sea_hit",(noise(440,2300)*.58+noise(90,360)*2.2)*at(.001,.15)+noise(3400,7200)*np.exp(-((t-.34)/.19)**2)*.11)
save("boom",np.sin(6.283*(46*t-1.4*np.exp(-40*t)))*at(.001,.16)+noise(40,119)*at(.013,.34)*4+noise(4000,11000)*at(.001,.009)*.87)

