"""Orthographic views below the waterline for ship reflection atlases."""
from light import *
size=96 if sys.argv[1:] and all(name.startswith(("fury_ship","tier_")) for name in sys.argv[1:]) else 128
K=3;big=size*K
axis=np.arange(big,dtype='f')+.5
z,x=np.meshgrid(axis*10/big-3.5,axis*10/big-5,indexing='ij')
for name in sys.argv[1:] or ['azure','scarlet','galley','admiral','wood']+['ship'+str(i) for i in range(8)]:
    data=(art/(name+'.geo')).read_bytes()
    n=int.from_bytes(data[:4],'little')
    tri=np.frombuffer(data,dtype='<f4',offset=4,count=n*3).reshape((-1,3,3)).copy()
    colors=np.frombuffer(data,dtype=np.uint8,offset=4+12*n).reshape((-1,3,4))[:,0,:3]
    sc=EmbreeScene()
    mesh=TriangleMesh(sc,tri)
    atlas=np.zeros((size*8,size*8,4),dtype=np.uint8)
    for i in range(64):
        a=i*np.pi/32
        co,si=np.cos(a),np.sin(a)
        p=np.stack([x*co+z*si,x*0,z*co-x*si],axis=2).reshape((-1,3)).astype('f')
        d=np.tile(np.array([-si*.9,1,-co*.9],'f'),(len(p),1))
        hit=sc.run(p-d*3,d)
        field=np.zeros((len(p),4),dtype='f')
        field[hit>=0,:3]=colors[hit[hit>=0]]
        field[hit>=0,3]=255
        field=field.reshape(size,K,size,K,4).sum((1,3));cover=np.maximum(field[...,3:]/255,1)
        field=np.concatenate([field[...,:3]/cover,field[...,3:]/K/K],-1).clip(0,255).astype(np.uint8)
        y,x0=(i//8)*size,(i%8)*size
        atlas[y:y+size,x0:x0+size]=field.reshape((size,size,4))
    Image.fromarray(atlas).save(art/('mirror.png' if name=='azure' else 'mirror_'+name+'.png'))

