"""Bake island shelf distance and seamless wave slope + caustic data."""
import json
from pathlib import Path
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
from scipy.spatial import cKDTree

out=Path(__file__).resolve().parents[1]/'game/art'
isles=[[-15.54,2.13,6.35,'port'],[8.31,13.15,5.1,'lagoon'],[10,-11.4,3.25,'arch'],
       [-13,19,5.9,'village'],[23,-5,2.45,'palm'],[-3,-23,2.45,'palm'],
       [23,-23,5.9,'village'],[-25,-21,5.1,'lagoon'],[1,26,2.45,'palm'],
       [28,19,6.35,'port'],[-29,10,3.25,'arch']]
(out/'isles.json').write_text(json.dumps(isles))
rng=np.random.default_rng(1756)
def field(size,sigma):
    a=gaussian_filter(rng.normal(size=(size,size)),sigma,mode='wrap')
    return a/a.std()
def render(isles,suffix):
    (out/('isles'+suffix+'.json')).write_text(json.dumps(isles))
    n=1024 if suffix else 1536
    y,x=np.mgrid[:n,:n]*96/n-48
    d=np.minimum.reduce([np.hypot(x-u,y-v)-r for u,v,r,_ in isles])
    depth=(d+.05*field(n,1)+.11*field(n,4)+np.clip(d*.175,0,1)*(.8*field(n,30)+.44*field(n,9)))
    # Store shallow-water shadows alongside the depth field. The sun matches the
    # island light bake and the texture is sampled in world coordinates.
    from light import EmbreeScene,TriangleMesh,sun
    shadow=np.zeros_like(x)
    for u,v,r,name in isles:
        buf=(out/(name+'.geo')).read_bytes()
        tri=np.frombuffer(buf,offset=4,count=int.from_bytes(buf[:4],'little')*3,dtype='<f4').reshape((-1,3,3)).copy()
        sc=EmbreeScene()
        mesh=TriangleMesh(sc,tri)
        near=((x-u)**2+(y-v)**2)<(r+5)**2
        pos=np.stack([x[near]-u,np.zeros_like(x[near]),y[near]-v],-1).astype('f')
        hits=sc.run(pos,np.tile(sun,(len(pos),1)))
        shadow[near]=np.maximum(shadow[near],(hits>=0)*1.)
    shadow=gaussian_filter(shadow,1.33)
    Image.fromarray(np.clip(np.stack([(depth+2)*16,shadow*255,x*0],-1),0,255).astype('uint8')).save(out/('shelf'+suffix+'.png'))
    
render(isles,'')
for j in range(1,7):
    layout=[]
    for _,_,rad,name in isles:
        for _ in range(150):
            u,v=rng.uniform(-27,27,2)
            if np.hypot(u,v)<rad+8:continue
            if all(np.hypot(a-u,b-v)>r+rad+5 for a,b,r,_ in layout):
                layout.append([u,v,rad,name])
                break
    render(layout,str(j))
n=512
y,x=np.mgrid[:n,:n]
h=sum(field(n,(s*.69,s))*s**.73 for s in (1,2,4,8,16,32))
dx,dy=np.gradient(h)
points=rng.random((220,2))*n
u=(x+field(n,15)*3+field(n,5)*1.1)%n
v=(y+field(n,18)*4+field(n,6)*1.3)%n
ds,_=cKDTree(points,boxsize=n).query(np.stack([u,v],axis=-1),k=2)
caus=np.exp(-(ds[:,:,1]-ds[:,:,0])*.34)
pixels=np.stack([.5+.17*dx/dx.std(),.5+.17*dy/dy.std(),caus],axis=-1)
Image.fromarray(np.clip(pixels*255,0,255).astype('uint8')).save(out/'swell.png')



