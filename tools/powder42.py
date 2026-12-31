"""Pre-integrate four turbulent clouds for the ship's black powder discharge.
R = optical thickness, G = scattered sunlight, B = hot gas filaments.
Each cell is sampled on a separate moving layer in muzzle.gdshader.
"""
from pathlib import Path
import numpy as np
from scipy.ndimage import map_coordinates, gaussian_filter
from PIL import Image

N=160
M=72
rng=np.random.default_rng(4269)
z,y,x=np.mgrid[-1:1:M*1j,-1:1:N*1j,-1:1:N*1j].astype('f')

def noise(freq,coords):
    data=rng.standard_normal((32,32,32),dtype='f')
    return map_coordinates(data,[q*freq+16 for q in coords],order=1,mode='grid-wrap')

def plume():
    field=[z,y,x]
    # Curl the broad contours, then wrinkle the boundary at smaller scales.
    warp=[q+.145*noise(2.8,field)+.054*noise(6.3,field) for q in field]
    macro=noise(3.9,warp)
    wisps=noise(8.7,warp)+.63*noise(18.,warp)+.36*noise(35.,warp)
    d2=sum(q*q for q in warp)
    body=.49-d2+macro*.182+wisps*.111
    rim=np.clip((.94-x*x-y*y)*4.,0.,1.)
    density=np.maximum(body,0.)*rim*.235
    near=np.exp(-np.cumsum(density,axis=0))
    opacity=1.-near[-1]
    weight=near*density
    # Inclined sun, stepping toward the viewer and the upper left.
    shadow=np.zeros_like(density)
    for k in range(1,M):
        shadow[k,2:,1:]=shadow[k-1,:-2,:-1]+density[k-1,:-2,:-1]
    shade=np.exp(-shadow*1.83)
    light=(weight*shade).sum(axis=0)/np.maximum(weight.sum(axis=0),.001)
    heat=np.max((body+.14*wisps)*rim,axis=0)
    planes=[opacity,light,heat*.86]
    return np.stack([gaussian_filter(channel,.64) for channel in planes],axis=-1)

if __name__=='__main__':
    pixels=np.vstack([np.hstack([plume(),plume()]) for _ in range(2)])
    path=Path(__file__).resolve().parents[1]/'game/art/powder42.png'
    Image.fromarray(np.uint8(np.clip(pixels*255.,0.,255.))).save(path)
    print(path, pixels.shape)
