"""Orthographic lineup in the battle camera, plus a distinctness score at thumbnail size."""
import sys,struct,pathlib,numpy as np
sys.path.insert(0,'C:/Users/Winka/Projects/ship/build/deps')
from embreex.mesh_construction import TriangleMesh
from embreex.rtcore_scene import EmbreeScene
from PIL import Image,ImageDraw
from fleet20 import SHIPS
A=pathlib.Path(sys.argv[1]);OUT=sys.argv[2];MODE=sys.argv[3]
def load(n):
    d=(A/(n+'.geo')).read_bytes();k=struct.unpack('<I',d[:4])[0];return np.frombuffer(d,'<f4',k*3,4).reshape(-1,3,3).copy(),np.frombuffer(d,np.uint8,k*4,4+12*k).reshape(-1,3,4)[:,0,:3].astype(float)
N=len(SHIPS);SC=[.74,.80,.87,.935,1.];LEN=[22,28,29,27,31,36,23,32,31,29,32,29,28,34,32,37,38,25,26,30,30,31,32,31,30]
def view(tri,col,px,yaw,span=9.6,pitch=48,cy=1.6):
    c,s=np.cos(yaw),np.sin(yaw);R=np.array([[c,0,s],[0,1,0],[-s,0,c]]);t=(tri@R.T).astype('f');sc=EmbreeScene();TriangleMesh(sc,t)
    p=np.radians(pitch);f=np.array([0,-np.sin(p),-np.cos(p)]);u=np.array([0,np.cos(p),-np.sin(p)]);r=np.array([1,0,0.]);g=(np.arange(px)+.5)/px-.5;gx,gy=np.meshgrid(g*span,-g*span)
    o=(np.array([0,cy,0])+gx[...,None]*r+gy[...,None]*u-f*30).reshape(-1,3).astype('f');h=sc.run(o,np.tile(f.astype('f'),(len(o),1)));im=np.zeros((px*px,4));m=h>=0
    n=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]);n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9);L=np.array([-.5,.75,.42]);L/=np.linalg.norm(L);lam=.55+.5*np.abs(n@L)
    im[m,:3]=np.clip(col[h[m]]*lam[h[m],None],0,255);im[m,3]=255;return im.reshape(px,px,4)
def mesh(i,t):
    if MODE=='old':
        T=[load('fury_ship%d'%i)]+[load('fury_ship%d_%d'%(i,k)) for k in range(2,t+1)];return np.concatenate([q[0] for q in T]),np.concatenate([q[1] for q in T])
    return load('tier_%s_%d'%(SHIPS[i][0],t))
def scaled(i,t):
    a,c=mesh(i,t);x=a[...,0][a[...,1]<1.0];return a*(LEN[i]*SC[t-1]/5/(x.max()-x.min())),c
if len(sys.argv)>4 and sys.argv[4]=='sheet':
    for tier in(1,3,5):
        W=Image.new('RGB',(10*200,-(-N//10)*230),(22,96,112));d=ImageDraw.Draw(W)
        for i in range(N):
            a,c=scaled(i,tier);im=view(a,c,400,-.55,span=10.5);p=Image.fromarray(im.astype('uint8'),'RGBA').resize((200,200),Image.LANCZOS);W.paste(p,(i%10*200,i//10*230+4),p);d.text((i%10*200+8,i//10*230+208),'%02d %s'%(i+1,SHIPS[i][0]),fill='white')
        W.save(OUT+'_t%d.png'%tier)
res=[]
for tier in(1,5):
    V=[]
    for i in range(N):
        a,c=scaled(i,tier);V.append([view(a,c,40,y) for y in np.arange(8)*np.pi/4])
    M=np.zeros((N,N))
    for i in range(N):
        for j in range(N):
            q=0
            for k in range(8):
                A1,B1=V[i][k],V[j][k];m,n=A1[...,3]>0,B1[...,3]>0;iou=(m&n).sum()/(m|n).sum();dc=np.linalg.norm(A1[m][:,:3].mean(0)-B1[n][:,:3].mean(0))/255
                q+=((1-iou)+min(1.,dc*1.6))/2
            M[i,j]=q/8
    np.fill_diagonal(M,9);near=M.min(1);w=np.dstack(np.unravel_index(np.argsort(M,axis=None),M.shape))[0][::2][:4]
    print(MODE,'tier',tier,'nearest avg %.3f worst %.3f'%(near.mean(),near.min()),[(SHIPS[a][0],SHIPS[b][0],round(M[a,b],2)) for a,b in w])
