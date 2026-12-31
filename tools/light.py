"""Bake indirect light, sun visibility and ambient occlusion from the 3D meshes.
Islands have a fixed orthographic view, so their lighting UVs can share the same
local projection. Moving hulls use per-vertex occlusion instead.
"""
import sys, pathlib
from math import sin,cos,radians
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
root=pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'build/deps'))
from embreex.mesh_construction import TriangleMesh
from embreex.rtcore_scene import EmbreeScene
art=root/'game/art'
up=np.array([0,1,0],dtype='f')
view=np.array([0,sin(radians(48)),cos(radians(48))],dtype='f')
sun=np.array([-.655,1.,-.386],dtype='f')
def unit(x):return x/np.maximum(np.linalg.norm(x,axis=-1,keepdims=True),1.e-8)
def visibility(sc,p,n,static=False):
    # stratified directions with a small rotation for each surface sample
    occlusion=np.zeros(len(p),'f')
    wn=np.zeros_like(occlusion)
    origin=p+n*.014
    N=18 if static else 24
    for i in range(N):
        t=(i+.5)/N
        d=np.array([cos(i*2.4)*np.sqrt(1-t*t),t,sin(i*2.4)*np.sqrt(1-t*t)],'f')
        rays=np.tile(d,(len(p),1))
        dist=sc.run(origin,rays,output=1)['tfar']
        weight=np.clip(np.sum(n*rays,axis=1)+.45,.05,1.)
        occlusion+=np.exp(-dist/(1.24 if static else .692))*weight
        wn+=weight
    return occlusion/wn
def trim(sc,name,tri,seen):
    # Orthographic camera has fixed pitch and azimuth. Keep every triangle
    # observed during baking plus exposed edges and anything under moving leaves.
    visible=np.zeros(len(tri),bool)
    visible[seen]=True
    data=(art/(name+'.geo')).read_bytes()
    rgba=np.frombuffer(data,dtype='u1',offset=4+tri.size*4).reshape((-1,3,4))
    for t in [.055,.433,.921]:
        q=tri*(1.-t)+tri.mean(axis=1,keepdims=True)*t
        origin=q.reshape(-1,3)+view*.004
        rays=np.tile(view,(len(origin),1))
        hits=sc.run(origin,rays,output=1)
        visible|=np.any((hits['primID']<0).reshape(-1,3),axis=1)
        visible|=np.any((rgba[hits['primID'],0,3]>0).reshape(-1,3),axis=1)
    visible|=np.any(rgba[:,:,3]>0,axis=1)
    visible&=np.max(tri[:,:,1],axis=1)>-.1
    path=art/(name+'.trim')
    path.write_bytes((int(visible.sum())*3).to_bytes(4,'little')+tri[visible].tobytes()+rgba[visible].tobytes())
    print(name,len(visible),'->',int(visible.sum()),flush=True)

def island(sc,name,tri):
    size=1280 if name in ('port','village','lagoon') else 640
    y,x=(np.mgrid[:size,:size]+.5)/size*16-8
    look=np.array([0,-view[2],view[1]])
    pos=np.zeros((size,size,3),'f')+x[...,None]*[1,0,0]+y[...,None]*look+view*17
    pos=pos.astype('f').reshape((-1,3))
    ray=-np.tile(view,(len(pos),1))
    impact=sc.run(pos,ray,output=1)
    hit=impact['primID']>=0
    trim(sc,name,tri,impact['primID'][hit])
    p=pos[hit]+ray[hit]*impact['tfar'][hit,None]
    n=unit(impact['Ng'][hit])
    n[(n@view)<0]*=-1
    light=np.zeros((size*size,3),dtype='f')
    ambient=visibility(sc,p,n,True)
    shade=0.
    for i in range(7):
        normal=sun+np.array([cos(i*2.4),0,sin(i*2.4)],dtype='f')*.065*np.sqrt(i/7.)
        test=sc.run(p+n*.015,np.tile(normal.astype('f'),(len(p),1)))
        shade=shade+(test>=0)/7.
    light[hit,0]=ambient
    light[hit,1]=shade
    light[hit,2]=1.
    light=light.reshape((size,size,3))
    blurred=gaussian_filter(light,(1.21,1.21,0))
    blurred[:,:,:2]/=np.maximum(blurred[:,:,2:],.001)
    fine=gaussian_filter(light,(.56,.56,0))
    fine[:,:,:2]/=np.maximum(fine[:,:,2:],.001)
    light=blurred*.29+fine*.71
    light[:,:,2]=0
    Image.fromarray(np.clip(light*255,0,255).astype('uint8')).save(art/(name+'_light.png'))
def vessel(sc,name,tri):
    p=(tri*.851+tri.mean(axis=1,keepdims=True)*.149).reshape(-1,3)
    n=unit(np.cross(tri[:,2]-tri[:,0],tri[:,1]-tri[:,0]))
    n[n[:,1]<-.05]*=-1
    occlusion=visibility(sc,p,np.repeat(n,3,axis=0))
    # Avoid baking dark marks into backlit cloth or rigging.
    value=np.interp(p[:,1],[0.,1.39,1.74,2.5,3.],[.43,.49,.34,.20,.13])
    strength=occlusion*value
    (art/(name+'.occlusion')).write_bytes(np.clip(255.*(1-strength),0,255).astype('uint8').tobytes())

if __name__=='__main__':
    for name in sys.argv[1:] or ['port','lagoon','village','palm','arch','cargo','azure','admiral','galley','scarlet']:
        f=(art/(name+'.geo')).read_bytes()
        tri=np.frombuffer(f,offset=4,count=int.from_bytes(f[:4],'little')*3,dtype='<f4').reshape((-1,3,3)).copy()
        sc=EmbreeScene()
        mesh=TriangleMesh(sc,tri)
        if name in ('port','lagoon','village','palm','arch'):island(sc,name,tri)
        else:vessel(sc,name,tri)
        print('Baked',name,flush=True)

