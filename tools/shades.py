"""Light stand-ins that cast the ships' shadows on the sea: only faces big enough to matter.
python tools/shades.py  ->  shade_tier_*.geo, then bake.gd -- shade_"""
import pathlib,struct,sys
import numpy as np
A=pathlib.Path(__file__).resolve().parents[1]/'game/art'
total=0
for f in sorted(A.glob('tier_*_?.geo')):
    d=f.read_bytes();n=struct.unpack('<I',d[:4])[0];t=np.frombuffer(d,'<f4',n*3,4).reshape(-1,3,3);c=np.frombuffer(d,'u1',n*4,4+12*n).reshape(-1,3,4)
    # Area seen by the sun decides. Rails, ropes and nails drop out, masts and sails stay.
    sun=np.array([-.74,1.,.34]);sun/=np.linalg.norm(sun);cr=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0])*.5;area=np.linalg.norm(cr,axis=1);edge=np.linalg.norm(np.roll(t,-1,1)-t,axis=-1).max(1)
    order=np.argsort(-area);cum=np.cumsum(area[order]);keep=order[:max(300,min(1500,int(np.searchsorted(cum,.93*cum[-1]))))];keep=np.union1d(keep,np.where((edge>.9)&(area>.012))[0])
    q=t[keep];k=len(q)*3;col=np.zeros((k,4),'u1');(A/('shade_'+f.name)).write_bytes(struct.pack('<I',k)+q.astype('<f4').tobytes()+col.tobytes());total+=len(q)
print('average',total//100,'triangles')
# Enemy hulls for the Low and Medium tiers: loose parts too small to see at 1080 wide are left out.
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
NAMES='corsair_1 wood_2 corsair_3 decoy_2 saw_2 rhino_3 thunder_2 storm_2 thunder_4 eagle_2 tide_2 iron_3 fire_2 demon_1 fire_4 ghost_1 ghost_2 ghost_4 fish_3 twins_2 tide_4 demon_3 hive_2 emperor_4 wood_3 emperor_2'.split()
import subprocess
a=b=0
for name in NAMES:
    d=(A/('tier_%s.geo'%name)).read_bytes();n=struct.unpack('<I',d[:4])[0];t=np.frombuffer(d,'<f4',n*3,4).reshape(-1,3,3);c=np.frombuffer(d,'u1',n*4,4+12*n).reshape(-1,3,4)
    occ=A/('tier_%s.occlusion'%name)
    if occ.exists():
        k=np.frombuffer(occ.read_bytes(),'u1').reshape(-1,3);c=c.copy();c[...,:3]=np.round(c[...,:3]*(k[...,None]/255.))
    _,ix=np.unique(np.round(t.reshape(-1,3),3),axis=0,return_inverse=True);ix=ix.reshape(-1,3);m=ix.max()+1
    g=coo_matrix((np.ones(len(ix)*2),(np.r_[ix[:,0],ix[:,1]],np.r_[ix[:,1],ix[:,2]])),shape=(m,m));_,lab=connected_components(g,False);lab=lab[ix[:,0]]
    area=np.linalg.norm(np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]),axis=1)*.5;tot=np.bincount(lab,area);cnt=np.bincount(lab)
    # Surface a pixel can catch per triangle spent
    keep=(tot[lab]>.045)&(tot[lab]/cnt[lab]>.0009);q=t[keep];e=c[keep];a+=len(t);b+=len(q);k=len(q)*3
    (A/('lod_tier_%s.geo'%name)).write_bytes(struct.pack('<I',k)+q.astype('<f4').tobytes()+e.tobytes())
print('enemy triangles',a//len(NAMES),'->',b//len(NAMES))
