"""Light hulls for a whole fleet on the screen: which triangles of a ship are worth drawing from far away.
Loose parts too small to see are left out, as in shades.py, only more of them. Nothing but one bit a triangle is kept.
python tools/light_fleet.py  ->  game/art/light.json, read by game/fury/sides.gd"""
import base64,json,pathlib,struct
import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
A=pathlib.Path(__file__).resolve().parents[1]/'game/art'
AREA,WORTH=.13,.0034     # surface of a part, and surface for every triangle spent on it
out={};before=after=0
for f in sorted(A.glob('tier_*_[1-5].geo')):
    d=f.read_bytes();n=struct.unpack('<I',d[:4])[0];t=np.frombuffer(d,'<f4',n*3,4).reshape(-1,3,3)
    if len(t)<2500:continue
    _,ix=np.unique(np.round(t.reshape(-1,3),3),axis=0,return_inverse=True);ix=ix.reshape(-1,3);m=ix.max()+1
    g=coo_matrix((np.ones(len(ix)*2),(np.r_[ix[:,0],ix[:,1]],np.r_[ix[:,1],ix[:,2]])),shape=(m,m))
    lab=connected_components(g,False)[1][ix[:,0]]
    area=np.linalg.norm(np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]),axis=1)*.5;tot=np.bincount(lab,area);cnt=np.bincount(lab)
    keep=(tot[lab]>AREA)&(tot[lab]/cnt[lab]>WORTH)
    before+=len(t);after+=int(keep.sum())
    out[f.stem]=base64.b64encode(np.packbits(keep,bitorder='little').tobytes()).decode()
(A/'light.json').write_text(json.dumps(out,separators=(',',':')),newline='\n')
print(len(out),'hulls, triangles',before//len(out),'->',after//len(out))
