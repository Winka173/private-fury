"""Build low poly props. Geometry format = triangle count, XYZ float32 and RGBA8 streams."""
from math import sin, cos, pi, tau, sqrt
import random as R, struct, pathlib
from contextlib import contextmanager
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
from scipy.spatial import ConvexHull
out = pathlib.Path(__file__).resolve().parents[1]/"game/art"
R.seed(42)
rand, pick = R.uniform, R.choice
X,Y,Z = np.eye(3)
v = lambda x,y,z: np.array([x,y,z])
base = np.zeros(3)
rot = np.eye(3)
points, colors = [], []
# Optional part boundaries in the unindexed stream, for the wreck mesh baker.
sections = []
def section(name):
    sections.append((len(points),name))

def rgb(c):
    if isinstance(c,str): return np.array(list(bytes.fromhex(c)),float)
    return np.array(c)

@contextmanager
def at(pos,yaw=0,s=1):
    global base, rot
    old = base, rot
    base = base + rot@pos
    rot = rot @ np.array([[cos(yaw),0,-sin(yaw)],[0,1,0],[sin(yaw),0,cos(yaw)]])*s
    yield
    base,rot = old

def face(c,*verts,wind=0):
    col=bytes(np.clip(rgb(c),0,255).astype('uint8'))+bytes([wind])
    vs=[base+rot@p for p in verts]
    for i in range(2,len(vs)):
        points.extend([vs[0],vs[i],vs[i-1]])
        colors.extend([col]*3)
def save(name):
    print(name,len(colors)//3)
    (out/(name+'.geo')).write_bytes(struct.pack('<I',len(colors))+np.asarray(points,'<f4').tobytes()+b''.join(colors))
    sections.clear()
    points.clear()
    colors.clear()
def box(p,size,c):
    a,b,d=np.array(size)[:,None]*np.eye(3)/2
    for i in range(3):
        for side in [-1,1]:
            q=p+side*a
            face(c,q-b-d*side,q+b-d*side,q+b+d*side,q-b+d*side)
        a,b,d=b,d,a

def rod(a,b,r,c,n=6,end=None,caps=True,wind=0):
    a,b=np.array(a),np.array(b)
    axis=b-a
    axis=axis/np.linalg.norm(axis)
    e=np.cross(axis,Z if abs(axis[2])<.9 else X)
    e/=np.linalg.norm(e)
    f=np.cross(axis,e)
    ring=[cos(i*tau/n)*e+sin(i*tau/n)*f for i in range(n)]
    u=[a+r*p for p in ring]
    w=[b+(r if end==None else end)*p for p in ring]
    for j in range(n):
        face(c,u[j-1],u[j],w[j],w[j-1],wind=wind)
    if caps:
        face(c,*u[::-1],wind=wind)
        face(c,*w,wind=wind)

def lump(p,size,c,n=11):
    pts=[]
    for i in range(n):
        a=i*2.4+rand(-.4,.4)
        h=2*(i+.5)/n-1
        rr=sqrt(1-h*h)*rand(.8,1.2)
        pts.append(p+v(cos(a)*rr,h,sin(a)*rr)*size)
    hull=ConvexHull(pts)
    for i,j,k in hull.simplices:
        a,b,d=pts[i],pts[j],pts[k]
        if (np.cross(b-a,d-a)@(a-p))<0:b,d=d,b
        face(rgb(c)*rand(.88,1.07),a,b,d)

dark='33232a'
rope='4a2c21'
wood='96451f'
gold='ffbd4f'
cream='fff3cd'
steel='223244'

def cord(a,b,r=.012,c='372329'):
    rod(a,b,r,c,4,caps=False)

def curve(pts,r,c,n=5):
    for a,b in zip(pts,pts[1:]):rod(a,b,r,c,n,caps=False)

def cable(a,b,sag=.1,r=.012,c='392228',steps=6):
    curve([np.array(a)*(1-t)+np.array(b)*t-4*sag*t*(1-t)*Y for t in np.linspace(0,1,steps)],r,c,3)

def post(x,z,lo,hi,r,c,n=8,end=None):
    rod((x,lo,z),(x,hi,z),r,c,n,end)

def banner(start,width,height,c,edge):
    def cloth(t,h):
        return start+v(-width*t,.07*sin(8*t)-.11*t-height*h,.11*sin(9*t))
    for j in range(9):
        a,b=j/9,(j+1)/9
        for y,h,color in [(0,.12,edge),(.12,.89,c),(.89,1,edge)]:
            face(color,cloth(a,y),cloth(a,h),cloth(b,h),cloth(b,y),wind=172)
    for t in [0,1]:
        face(c,cloth(1,.5),cloth(1,t),cloth(1.28,t),wind=180)

