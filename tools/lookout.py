"""Finds clear standing places on every deck: the lookout at the bow and two spots for unique weapons.
python tools/lookout.py -> game/deck_data.gd"""
import sys,struct,pathlib,numpy as np,re
sys.path.insert(0,'C:/Users/Winka/Projects/ship/build/deps')
from embreex.mesh_construction import TriangleMesh
from embreex.rtcore_scene import EmbreeScene
R=pathlib.Path(__file__).resolve().parents[1];A=R/'game/art'
names=eval(re.search(r'NAME=(\[.*?\])',(R/'game/fury/fleet_data.gd').read_text())[1])
def load(n):d=(A/(n+'.geo')).read_bytes();k=struct.unpack('<I',d[:4])[0];return np.frombuffer(d,'<f4',k*3,4).reshape(-1,3,3).copy()
def floors(sc,x,z):
    y=9.;L=[]
    for _ in range(16):
        d=sc.run(np.array([[x,y,z]],'f'),np.array([[0,-1,0]],'f'),output=1)['tfar'][0]
        if d>20:break
        y-=d+.004;L.append(y)
    return L
def stand(sc,x,z,r,room,lo,hi,flat=.05):
    c=floors(sc,x,z)
    for i,y in enumerate(c):
        if lo<y<hi and (i==0 or c[i-1]-y>room):
            ok=True
            for a in np.arange(8)*np.pi/4:
                L=floors(sc,x+r*np.cos(a),z+r*np.sin(a));ok&=any(abs(q-y)<flat for q in L) and not any(y+flat<q<y+room*.8 for q in L)
                if not ok:break
            if ok:return y
bow,deck=[],[];none=[0,0]
for n in names:
    b,u=[],[]
    for r in range(1,6):
        t=load(f'tier_{n}_{r}');sc=EmbreeScene();TriangleMesh(sc,t.astype('f'));best=None
        for x in np.arange(2.35,1.,-.1):
            for z in(0,.22,-.22,.4,-.4):
                y=stand(sc,x,z,.09,.95,.8,2.)
                if y:best=(x,y,z);break
            if best:break
        none[0]+=best is None;best=best or (1.2,.95,0);b.append(best);got=[]
        for want in(.55,-1.25):
            hit=None;top=-9
            for x in np.arange(-2.05,2.1,.1):
                if any(abs(x-g[0])<.62 for g in got) or abs(x-best[0])<.4:continue
                for z in(0,.15,-.15,.3,-.3):
                    y=stand(sc,x,z,.19,.62,.8,1.2) or stand(sc,x,z,.13,.55,.8,1.3,.09)
                    if not y:continue
                    # Seen from the battle camera at eight headings, sails and roofs in the way count against it.
                    see=0
                    for a in np.arange(8)*np.pi/4:
                        d=np.array([[.67*np.cos(a),.743,.67*np.sin(a)]],'f')
                        see+=sum(sc.run(np.array([[x,y+h,z]],'f'),d)[0]<0 for h in(.2,.45,.6))
                    v=see-1.6*abs(x-want)
                    if v>top:top,hit=v,(x,y,z)
            none[1]+=hit is None;got.append(hit or (0,-9,0))
        u.append(got)
    bow.append(b);deck.append(u)
V=lambda q:'Vector3(%g,%g,%g)'%tuple(round(float(k),2) for k in q)
(R/'game/deck_data.gd').write_text('extends RefCounted\n# Written by tools/lookout.py. Hull, tier 1..5. y=-9 means no room.\nconst LOOKOUT=[\n'+',\n'.join('    ['+','.join(map(V,b))+']' for b in bow)+']\nconst UNIQUE=[\n'+',\n'.join('    ['+','.join('['+','.join(map(V,g))+']' for g in u)+']' for u in deck)+']\n')
print('no room: lookout',none[0],'unique',none[1],'of 200')
