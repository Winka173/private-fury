"""Bake Kraken parts with Blender 4.5 -b --factory-startup --python tools/abyss47.py.
Head is in ship coordinates, arm is straight, y in [0,1] is its distance along the spine.
Alpha is an unsigned part tag (skin, eyes, phosphor, cups)."""
import bpy, struct
from mathutils import Vector as V
from math import pi, tau, sin, cos
from pathlib import Path
out=Path(__file__).resolve().parents[1]/'game/art'
verts=[]; faces=[]; tags=[]
def export(name):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    mesh.validate()
    mesh.update()
    c=bytearray(); rgba=bytearray()
    mesh.calc_loop_triangles()
    for tri in mesh.loop_triangles:
        for j in reversed(tri.vertices):
            c.extend(struct.pack('<fff',*mesh.vertices[j].co))
            rgba.extend(tags[j])
    print(name,len(rgba)//12,'triangles')
    (out/('deep47_'+name+'.geo')).write_bytes(struct.pack('<I',len(rgba)//4)+c+rgba)
    bpy.data.meshes.remove(mesh)
    verts.clear();faces.clear();tags.clear()
def surface(n,m,pt,color,tag=0):
    start=len(verts)
    for j in range(m+1):
        for i in range(n):
            a=tau*i/n;t=j/m
            verts.append(pt(a,t))
            tone=color(a,t) if callable(color) else color
            tags.append(bytes.fromhex(tone)+bytes([tag]))
            if j:
                p=start+j*n+i;q=start+j*n+(i+1)%n
                faces.append((p-n,q-n,q,p))
def ball(p,size,col,tag=0,n=14,m=9,lean=0):
    def point(a,t):
        h=pi*(t-.5)
        z=sin(a)*cos(h)*size[2]
        return (p[0]+cos(a)*cos(h)*size[0],p[1]+sin(h)*size[1]+lean*z,p[2]+z)
    surface(n,m,point,col,tag)
def tube(path,width,color,tag=0,n=9,m=10):
    def pt(a,t):
        d=(path(min(1,t+.005))-path(max(0,t-.005))).normalized()
        side=d.cross(V((0,0,1)) if abs(d.z)<.91 else V((1,0,0))).normalized()
        return path(t)+width(t)*(side*cos(a)+d.cross(side)*sin(a))
    surface(n,m,pt,color,tag)
def horn(start,control,end,r,col,tag=0):
    a,b,c=map(V,(start,control,end))
    tube(lambda t:a*(1-t)**2+b*2*t*(1-t)+c*t*t,lambda t:.006+r*(1-t)**1.25,col,tag)
# Broad fluted mantle, flared cheeks, folded fins and swept spines.
def crown(a,t):
    h=pi*(t-.5)
    r=cos(h)*(1+.052*cos(10*a+.65*t)+.045*cos(5*a))* (1.12-.26*t)
    return (-.04-.81*t*t+1.77*r*cos(a),1.76+2.05*sin(h),1.68*r*sin(a))
surface(48,28,crown,lambda a,t: '383064' if t>.5 else '633363')
ball((.39,1.23,0),(1.52,1.17,1.51),'642859',n=26,m=16)
for side in [-1,1]:
    for k in range(3):
        horn((.15-.58*k,1.68,side*1.07),(-.44-.47*k,2.6,side*2.08),(-1.16-.53*k,2.38+.21*k,side*1.91),.49,'47235c')
    for k in range(4):
        x=.78-.57*k
        horn((x,2.49,side*.96),(x-.26,3.27+.17*k,side*1.51),(x-.74,3.65+.12*k,side*1.55),.33,'803d78')
    # Recessed eye sockets, double amber irises, horizontal pupils and catchlights.
    for x,y,z,sx,sy,sz,c,id in [
        (1.23,1.84,.97,.56,.65,.71,'301737',0),(1.54,1.91,.97,.355,.486,.59,'110e29',0),
        (1.65,1.89,.99,.302,.35,.51,'fb5914',100),(1.71,1.91,.99,.29,.277,.413,'ffba32',100),
        (1.84,1.94,.98,.19,.104,.315,'170c28',110),(1.98,2.04,.91,.049,.063,.067,'fffcbd',100)]:
        ball((x,y,z*side),(sx,sy,sz),c,id,18,10,.32*side)
    horn((1.79,2.07,.37*side),(1.89,2.37,1.4*side),(.46,2.95,1.88*side),.264,'70376e')
    horn((1.81,2.14,.43*side),(1.94,2.49,1.32*side),(.79,2.84,1.74*side),.075,'e59172')
    # Fleshy beard with ivory hooks and cyan photophores.
    for k in range(5):
        z=side*(.22+.25*k)
        x=1.79-.061*k*k
        horn((x,1.39,z),(x+.68,.79,z*1.3),(x+.4,-.12+.13*k,z*1.63),.23,'a34369',50)
        horn((x+.19,1.12,z),(x+.46,.73,z*1.19),(x+.65,.64,z*1.34),.112,'ffbf89',50)
    for k in range(9):
        x=1.2-.35*k
        ball((x,1.67+.099*k,side*(1.61-.028*(k-3)**2)),(.089,.066,.075),'49ffe4',160,8,5)
for k in range(-2,3):
    a=k*.59
    horn((.78-abs(a)*.47,2.32,a),(.71-abs(a)*.74,3.19,a*1.33),(-.81,4.52-abs(a)*.47,a*1.29),.32,'5f417d')
    horn((.79-abs(a)*.47,2.51,a),(.92-abs(a)*.74,3.22,a*1.38),(-.81,4.52-abs(a)*.47,a*1.29),.093,'db897f')
for i in range(4):
    ball((1.42-i*.259,2.56+.216*i,0),(.14,.167-i*.017,.119),'52ffe3',160,10,7)
export("mantle")
# Arms, paired raised suction cups with dark centers and a contrasting outer ridge.
def radius(t):return .035+.608*(1.-t)**.89*(1+.04*sin(37*t))
for low in [False,True]:
    def tube_point(a,t):return (cos(a)*radius(t),t,sin(a)*radius(t)*.91)
    def tone(a,t):return 'eb816a' if cos(a)<-.59 else ('993758' if cos(a)<-.3 else ('573063' if cos(a)<.81 else '72509a'))
    surface(9 if low else 16,24 if low else 48,tube_point,tone)
    for j in range(6 if low else 11):
        for s in [-1,1]:
            t=.175+j*(.131 if low else .071)+s*.009
            r=radius(t)
            def cup(a,v):
                w=[.24,.31,.235,.158,.105][round(v*4)]
                h=[.745,1.015,1.16,1.17,.99][round(v*4)]
                return (-h*r,t+sin(a)*w*r/5.65,r*(.335*s+w*cos(a)))
            surface(6 if low else 9,4,cup,lambda a,v:['ad4964','f2936e','ffd295','ffb77d','501a45'][round(v*4)],200)
            ball((-.976*r,t,.335*s*r),(.035*r,.023*r,.14*r),'4b1945',200,6,3)
        ball((r*.987,t,.065*r),(.08*r,.018*r,.126*r),'4fffe4',160,6,4)
    export("arm_lite" if low else "arm")

# Drifting contact mine used outside Kraken encounters.
ball((0,0,0),(.47,.46,.47),'2d3440')
for j in range(8):
    d=V((cos(j*pi/4),.28,sin(j*pi/4))).normalized()
    horn(d*.33,d*.54,d*.77,.126,'95593a')
    ball(d*.633,(.061,.061,.061),'ff7d28',0,7,4)
ball((0,.418,0),(.234,.118,.234),'b97740')
ball((0,.553,0),(.139,.155,.139),'ff3714')
export("mine")
