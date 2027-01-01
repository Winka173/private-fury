"""Break the new hulls into the pieces wreckage.gd throws about. Then: bake.gd -- wreck_tier_"""
import struct,sys
from collections import defaultdict
import numpy as np
from fracture310 import clip,cap
from fleet20 import SHIPS
import geometry as geo
FACTIONS=sorted(set('corsair_1 wood_2 corsair_3 decoy_2 saw_2 rhino_3 thunder_2 storm_2 thunder_4 eagle_2 tide_2 iron_3 fire_2 demon_1 fire_4 ghost_1 ghost_2 ghost_4 fish_3 twins_2 tide_4 demon_3 hive_2 emperor_4 emperor_2 wood_3 corsair_5 ghost_5 tiger_3 qilin_3 phoenix_3 clock_3 market_3'.split()))
BEAM={s[0]:s[8] for s in SHIPS}
if __name__=='__main__':
    for name in FACTIONS:
        d=(geo.out/f'tier_{name}.geo').read_bytes();n=struct.unpack('<I',d[:4])[0]
        xyz=np.frombuffer(d,'<f4',n*3,4).reshape(-1,3);rgb=np.frombuffer(d,np.uint8,n*4,4+12*n).reshape(-1,4).astype(float)
        ao=geo.out/f'tier_{name}.occlusion'
        if ao.exists():rgb[:,:3]=np.floor(.5+rgb[:,:3]*np.frombuffer(ao.read_bytes(),np.uint8)[:,None]/255.)
        parts=defaultdict(list);tier=int(name[-1]);kind=name[:-2]
        for tri in np.column_stack((xyz,rgb)).reshape(-1,3,7):
            y=tri[:,1];x=tri[:,0].mean()
            if y.mean()>1.35 and abs(x)<2.6:
                parts['main' if tier<3 else ('aft' if x<-.75 else ('fore' if x>.65 else 'main'))].extend(tri);continue
            for i,(lo,hi) in enumerate([(-9.,-.89),(-.89,.99),(.99,9.)]):
                q=clip(tri,lo,1)
                if q:q=clip(q,hi,-1)
                for j in range(2,len(q)):parts[str(i)].extend([q[0],q[j-1],q[j]])
        if kind!='twins':
            for i,k in enumerate([-.89,.99]):
                for a,s in((i,1),(i+1,-1)):
                    c=[];cap(c,k,s,False);c=np.array(c);c[:,2]*=BEAM[kind]*.98;parts[str(a)].extend(c)
        for key,rows in parts.items():
            a=np.array(rows);(geo.out/f'wreck_tier_{name}_{key}.geo').write_bytes(struct.pack('<I',len(rows))+a[:,:3].astype('<f4').tobytes()+a[:,3:].astype('u1').tobytes())
    print('wrecks',len(FACTIONS))
