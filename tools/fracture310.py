"""Bake actual hull sections and rigging, then run bake.gd -- wreck_.
Use the shipwright's triangle boundaries before indexing mixes shared vertices.
"""
from collections import defaultdict
import runpy, sys, struct
import numpy as np
import geometry as geo

def clip(poly, k, side):
    out=[]
    a=poly[-1]
    da=side*(a[0]+.18*a[2]+.14*(a[1]-.5)-k)
    for b in poly:
        db=side*(b[0]+.18*b[2]+.14*(b[1]-.5)-k)
        if (da<0)!=(db<0):
            out.append(a+(b-a)*(da/(da-db)))
        if db>=0:out.append(b)
        a,da=b,db
    return out

def cap(dst,k,sign,small):
    # Tarred interior, copper ribs and exposed, staggered ends of deck planks.
    def p(y,z,d,c):
        return np.r_[k-.18*z-.14*(y-.5)+sign*d,y,z,list(bytes.fromhex(c)),0]
    def face(a,b,c,d):
        dst.extend([a,b,c,a,c,d])
    for i in range(12):
        u=i/6-1
        v=u+1/6
        raw=['99552b','73361b','b06834','713c2c'][i%4]
        w=.895 if small else 1.
        top=.81
        l,r=u*w,v*w
        def rib(z):
            return [p(.015,z*.61,-.012,'331e20'),p(.32,z*.914,-.012,'5a3327'),p(top,z,-.012,'331b1c')]
        a,b=rib(l),rib(r)
        for j in range(2):face(a[j],a[j+1],b[j+1],b[j])
        # Irregular scorch and short torn fibres, not a repeated row of identical teeth.
        d=.04+((i*13+int(k*17))%9)*.024
        dl,dr=(d,d*.29) if i%3==1 else (d*.62,d)
        if i in (0,2,7,10):dl,dr=dr*.43,dl*.52
        face(p(top,l,-.025,raw),p(top,r,-.025,raw),p(top,r,dr,'69341f'),p(top,l,dl,'582c20'))
        face(p(top,l,dl,raw),p(top,r,dr,raw),p(.727,r,dr,'39211d'),p(.727,l,dl,'50281c'))
        if i%3==0:
            face(p(.15,l*.78,.0,raw),p(.15,l*.78+.064,.0,raw),p(.793,l+.064,.012,raw),p(.793,l,.012,raw))

def bake(name):
    xyz=np.asarray(geo.points,'<f4')
    rgb=np.frombuffer(b''.join(geo.colors),np.uint8).reshape(-1,4).astype(float)
    original=geo.out/(name+'.geo')
    if original.exists():
        assert np.array_equal(xyz,np.frombuffer(original.read_bytes(),'<f4',count=xyz.size,offset=4).reshape(-1,3)),name
    ao=geo.out/(name+'.occlusion')
    if ao.exists():
        rgb[:,:3]=np.floor(.5+rgb[:,:3]*np.frombuffer(ao.read_bytes(),np.uint8)[:,None]/255.)
    data=np.column_stack((xyz,rgb))
    parts=defaultdict(list)
    spans=[(0,'hull'),*geo.sections,(len(data),None)]
    for (a,key),(b,_) in zip(spans,spans[1:]):
        if key!='hull':
            if key!='stays':parts[key].extend(data[a:b])
            continue
        for tri in data[a:b].reshape(-1,3,7):
            for index,(lo,hi) in enumerate([(-6.,-.89),(-.89,.99),(.99,6.)]):
                poly=clip(tri,lo,1)
                if poly:poly=clip(poly,hi,-1)
                for j in range(2,len(poly)):
                    parts[str(index)].extend([poly[0],poly[j-1],poly[j]])
    for index,k in enumerate([-.89,.99]):
        cap(parts[str(index)],k,1,name=='wood')
        cap(parts[str(index+1)],k,-1,name=='wood')
    for key,rows in parts.items():
        if not rows:continue
        a=np.array(rows)
        f=geo.out/('wreck_'+name+'_'+key+'.geo')
        f.write_bytes(struct.pack('<I',len(rows))+a[:,:3].astype('<f4').tobytes()+a[:,3:].astype('u1').tobytes())
    print(name,len(xyz)//3,sorted(parts))
    geo.sections.clear()
    geo.points.clear()
    geo.colors.clear()

if __name__=='__main__':
    geo.save=bake
    import fleet
    for name,build in [('scarlet',fleet.junk),('galley',fleet.galley),('admiral',lambda:fleet.frigate(True))]:
        geo.R.seed(name)
        build()
    sys.argv.append('--fleet-only')
    runpy.run_path(str(geo.out.parents[1]/'tools/expedition.py'))

