"""Offline orthographic relief atlas for the in-game nautical chart."""
from light import art, sun, unit, EmbreeScene, TriangleMesh
import numpy as np
from scipy.ndimage import gaussian_filter, distance_transform_edt
from PIL import Image

def read(name):
    buf=(art/(name+'.geo')).read_bytes()
    n=int.from_bytes(buf[:4],'little')
    mesh=np.frombuffer(buf,'<f4',n*3,offset=4).copy().reshape(-1,3,3)
    rgb=np.frombuffer(buf,'u1',n*4,offset=4+12*n).reshape(-1,3,4)[:,0,:3]
    return mesh,rgb

def terrain(parts,radius):
    meshes,colors=zip(*(read(name) for name in parts))
    scene=EmbreeScene()
    triangles=TriangleMesh(scene,np.concatenate(meshes))
    size=384
    y,x=(np.mgrid[:size,:size]+.5)/size-.5
    view=unit(np.array([0,1,.31],'f'))
    start=np.stack([x,x*0,y],2).astype('f').reshape(-1,3)*radius*3.25+view*18
    ray=np.tile(-view,(size*size,1))
    hit=scene.run(start,ray,output=1)
    coords=start+ray*hit['tfar'][:,None]
    mask=(hit['primID']>=0)&(coords[:,1]>.018)
    pos=coords[mask]
    normal=unit(hit['Ng'][mask])
    normal[(normal@view)<0]*=-1
    shade=scene.run(pos+.019*normal,np.tile(sun,(len(pos),1)))>=0
    weight=.71+.51*np.maximum(0,normal@unit(sun))-.27*shade
    col=np.concatenate(colors)[hit['primID'][mask]].astype(float)
    col=col*weight[:,None]*[1.14,1.13,1.03]+[19,13,6]
    water=~mask.reshape(size,size)
    dist=distance_transform_edt(water)
    sand=distance_transform_edt(~water)
    d=dist+1.48*np.sin(35*x+4*np.sin(14*y))+2.27*np.cos(37*y+5*np.sin(23*x))
    out=np.zeros((size,size,4))
    out[:,:,:3]=[35,144,151]
    out[:,:,3]=210*np.exp(-dist/27)
    for level in [6,24,45]:
        near=abs(d-level)<(2.25 if level==6 else 1.44)
        out[near]=[161,221,202,220-level*3]
    out[~water,:3]=col
    out[~water,3]=255
    out[(sand>0)&(sand<5),:3]=[244,208,129]
    out[:,:,3]*=np.clip((.492-np.maximum(abs(x),abs(y)))*23,0,1)
    return Image.fromarray(np.uint8(np.clip(out,0,255))).resize((128,128),Image.Resampling.LANCZOS)

atlas=Image.new("RGBA",(512,384))
tiles=[([name],r) for name,r in [('port',6.35),('village',5.9),('lagoon',5.1),('palm',2.45),('arch',3.25)]]
for part in ['wall','yard','lava','shrine','ruins']:
    models=['coast34_base0','coast34_'+part]
    if part=='wall':models.append('coast34_gun')
    tiles.append((models,2.45))
for i,(parts,r) in enumerate(tiles):
    atlas.paste(terrain(parts,r),(128*(i%4),128*(i//4)))
atlas.resize((256,192),Image.Resampling.LANCZOS).save(art/'nautical34.png')
atlas.resize((96,72),Image.Resampling.LANCZOS).save(art/'pilot34.png')

# Sea hatching, printed latitude lines and fine-grained parchment.
n=512
y,x=np.mgrid[:n,:n]/n
rng=np.random.default_rng(346)
ink=rng.normal(size=(n,n))
f=gaussian_filter(ink,20)
f/=f.std()
v=gaussian_filter(ink,5)
v/=v.std()
a=np.arctan2(y-.5,x-.5)
engraving=(abs(np.sin(16*a))<.023)
coast=np.sin(222*x+44*y+f*3.1+v*.47)
grain=ink*3+f*3+v*1.9+coast*1.82+engraving*11
tint=1.-1.15*((y-.5)**2+(x-.5)**2)
rgb=np.array([15,57,69])*tint[:,:,None]+np.array([3,11,14])+grain[:,:,None]*[.72,1.,.93]
Image.fromarray(np.uint8(np.clip(rgb,0,255))).save(art/'vellum34.png')

