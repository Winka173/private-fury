"""Painted clouds: heaps of round heads in four flat tones, lit from the top of the picture, with a clean scalloped edge.
art/billow.png      a tile of 1024: R tone (0 foot, 1 lit crown), G how deep inside the cloud, B own seed of each heap, A cover. Sky Sea, water.gdshader
art/atlas_puff.png  four single clouds (veil of the chart, smoke, mist): R tone, A cover. atlas_puff.gdshader
Run: python tools/clouds.py   then import."""
import numpy as np
from PIL import Image
from pathlib import Path
ART=Path(__file__).parent.parent/'game'/'art'
def heap(rng,n,wide,flat):
    """Heads of one cloud: big ones in the middle, small ones on the rim; the foot is straighter than the crown."""
    L=[]
    for i in range(n):
        u=rng.uniform(-1,1);r=wide*(.37-.18*abs(u))*rng.uniform(.80,1.15)
        L.append((u*wide*.80,-abs(rng.normal(0,.5))*wide*flat*(1-abs(u)**1.5)+rng.uniform(-.05,.05)*wide,r,rng.uniform(0,1)))
    for i in range(2*n):
        x,y,r,_=L[rng.integers(0,len(L))];a=rng.uniform(np.pi,2*np.pi) if rng.random()<.75 else rng.uniform(0,np.pi)
        L.append((x+np.cos(a)*r*.86,y+np.sin(a)*r*.80,r*rng.uniform(.34,.60),rng.uniform(0,1)))
    return L
def draw(size,heaps,tile,ss=3):
    N=size*ss;y,x=np.mgrid[0:N,0:N].astype('f')/ss
    top=np.full((N,N),-1e9,'f');tone=np.zeros((N,N),'f');cover=np.zeros((N,N),'f');own=np.zeros((N,N),'f');deep=np.zeros((N,N),'f')
    sun=np.array([-.34,-.74,.58]);sun/=np.linalg.norm(sun)
    for k,(cx,cy,w,L) in enumerate(heaps):
        lo=min(b-r for _,b,r,_ in L);hi=max(b+r for _,b,r,_ in L)
        for (a,b,r,h) in L:
            for ox in((-size,0,size) if tile else (0,)):
                for oy in((-size,0,size) if tile else (0,)):
                    X,Y=cx+a+ox,cy+b+oy
                    if X+r<0 or Y+r<0 or X-r>size or Y-r>size:continue
                    i0,i1,j0,j1=[int(np.clip(v*ss,0,N)) for v in(Y-r-1,Y+r+2,X-r-1,X+r+2)]
                    dx,dy=(x[i0:i1,j0:j1]-X)/r,(y[i0:i1,j0:j1]-Y)/r;q=dx*dx+dy*dy;m=q<1
                    z=np.sqrt(np.maximum(0,1-q));hgt=z*r*.8+k*4000+r*.25*h+(-(b))*.35
                    s=(dx*sun[0]+dy*sun[1]+z*sun[2])
                    # Heads near the foot of the heap stand in its shade.
                    t=.58*s+.52*(1-(b+dy*r-lo)/(hi-lo))+.06*(h-.5)
                    st=lambda e:np.clip((t-e)/.035+.5,0,1);t=.14+.28*st(.20)+.30*st(.45)+.28*st(.72)
                    win=m&(hgt>top[i0:i1,j0:j1])
                    for A,V in((top,hgt),(tone,t),(own,np.full_like(t,(k*.618)%1)),(cover,np.ones_like(t)),(deep,np.clip(1-np.sqrt(q),0,1))):A[i0:i1,j0:j1][win]=V[win]
    o=np.stack([tone*cover,deep*cover,own*cover,cover],-1).reshape(size,ss,size,ss,4).mean((1,3))
    o[...,:3]/=np.maximum(o[...,3:],1e-3)
    return o
def bleed(o):
    """Colour runs out under the clear part, so a mipmap never mixes in black."""
    from scipy.ndimage import distance_transform_edt as edt
    i=edt(o[...,3]<.02,return_distances=False,return_indices=True);o[...,:3]=o[...,:3][i[0],i[1]];return o
def save(o,name):Image.fromarray((np.clip(bleed(o),0,1)*255+.5).astype('u1')).save(ART/name);print(name,o.shape)
if __name__=='__main__':
    rng=np.random.default_rng(12);S=1024;H=[]
    for cx,cy,w in((260,270,240),(800,640,215),(330,760,130),(760,190,92),(620,960,70),(520,470,52),(60,540,46)):H.append((cx,cy,w,heap(rng,11 if w>90 else 5,w,.42)))
    save(draw(S,H,True),'billow.png')
    sheet=np.zeros((1024,1024,4))
    for i in range(4):
        g=np.random.default_rng(40+i);c=draw(512,[(256,310,[218,205,214,200][i],heap(g,12,[218,205,214,200][i],.62))],False);r,q=divmod(i,2);sheet[r*512:r*512+512,q*512:q*512+512]=c
    save(sheet,'atlas_puff.png')
