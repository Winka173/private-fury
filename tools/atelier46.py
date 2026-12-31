"""Blender 4.5. Build separate static fittings and moving crew in ship-local coordinates.
Run via blender -b --factory-startup --python tools/atelier46.py and bake.gd -- craft.
"""
import bpy, bmesh, struct
from mathutils import Vector, Matrix
from math import sin, cos, pi, tau
from pathlib import Path
out=Path(__file__).resolve().parents[1]/'game'/'art'
bpy.ops.wm.read_factory_settings(use_empty=True)
bm=bmesh.new()
palette=[]
def finish(result,color):
    if color not in palette:palette.append(color)
    slot=palette.index(color)
    for v in result['verts']:
        for face in v.link_faces:face.material_index=slot
def xyz(p):return Vector((p[0],-p[2],p[1]))
def pin(a,b,r,col,r2=None,n=7):
    a,b=xyz(a),xyz(b)
    axis=b-a
    mat=Matrix.Translation((a+b)*.5)@axis.to_track_quat('Z','Y').to_matrix().to_4x4()
    finish(bmesh.ops.create_cone(bm,cap_ends=True,cap_tris=False,segments=n,radius1=r,radius2=r if r2==None else r2,depth=axis.length,matrix=mat),col)
def line(pts,r,c,n=5):
    for a,b in zip(pts,pts[1:]):pin(a,b,r,c,n=n)
def gem(p,r,c):
    finish(bmesh.ops.create_icosphere(bm,subdivisions=1,radius=r,matrix=Matrix.Translation(xyz(p))),c)
def export(name):
    bmesh.ops.triangulate(bm,faces=list(bm.faces))
    coords,rgba=bytearray(),bytearray()
    for face in bm.faces:
        for v in reversed(list(face.verts)):
            x,y,z=v.co
            coords.extend(struct.pack('<fff',x,z,-y))
            rgba.extend(bytes.fromhex(palette[face.material_index]+'00'))
    (out/('craft_'+name+'.geo')).write_bytes(struct.pack('<I',len(rgba)//4)+coords+rgba)
    print(name,len(bm.faces),'faces')
    bm.clear()
gold,light,oak,tar,linegold='c58736','ffe399','6e3924','30232a','d8a865'
# Helm. Octagonal handles and concentric brass tyres on a turned shaft.
for i in range(8):
    a=tau*i/8
    def rim(r):return (-2.61,2.041+r*sin(a),r*cos(a))
    pin(rim(0),rim(.241),.012,oak)
    pin(rim(.184),rim(.257),.017,gold,.012)
    gem(rim(.253),.021,light)
for radius,col in [(.162,oak),(.183,gold)]:
    line([(-2.61,2.041+radius*sin(i*pi/8),radius*cos(i*pi/8)) for i in range(17)],.013,col)
pin((-2.67,1.78,0),(-2.67,2.07,0),.078,oak,.047)
pin((-2.72,2.04,0),(-2.55,2.04,0),.047,gold)
for s in (-1,1):
    # Engraved side scrolls, carriage lugs and stern light cages.
    for i in range(5):
        a=tau*i/5
        x,z=-3.04+.106*sin(a),s*.754+.106*cos(a)
        pin((x,2.164,z),(x,2.46,z),.012,tar,n=4)
    for j in range(8):
        x=-1.83+j*.486
        z=s*(1.071-.038*x-.047*x*x)
        y=.556+.03*x*x
        for k in [-1,1]:
            gem((x+.152*k,y+.097,z),.028,light)
        pin((x-.127,y+.134,z),(x+.127,y+.134,z),.019,gold,n=4)
    for x,z,y in [(-.63,.65,.846),(1.57,.4,.879)]:
        line([(x+(.038+.103*i/28)*cos(i*.76),y+.014*i/28,s*(z+(.038+.103*i/28)*sin(i*.76))) for i in range(29)],.014,linegold,4)
    for x in (-1.76,1.74):
        z=.842*s
        pin((x,.88,z),(x,1.16,z),.042,oak,.035)
        pin((x-.089,1.134,z),(x+.089,1.134,z),.026,gold)
    line([(2.03+.97*i/16,.593+.49*i/16+.042*sin(i*.66),s*(.835-.624*(i/16)**1.19)) for i in range(17)],.024,gold)
    for i in range(5):
        gem((2.23+i*.133,.773+.078*i,s*(.736-i*.079)),.036,light)
export('trim')
# Small figures, facing +X, sailor cap and bright neckerchief.
for s in [-1,1]:
    pin((.014*s,.026,.043*s),(0,.198,.031*s),.032,'263049',.044)
    pin((-.016,.025,.045*s),(.06,.025,.045*s),.029,tar)
    pin((.0,.289,.079*s),(.061,.211,.103*s),.037,'fff3cd',.029)
    pin((.061,.211,.103*s),(.138,.255,.058*s),.029,'ba7947',.022)
    gem((.138,.255,.058*s),.026,'eaa56a')
pin((0,.153,0),(0,.311,0),.064,'dedab9',.088)
pin((0,.166,0),(0,.202,0),.071,'653721',.074)
pin((0,.293,0),(0,.33,0),.089,'ad2822',.044)
gem((.008,.368,0),.081,'cb8356')
pin((0,.385,0),(0,.406,0),.093,'15253b',.089)
pin((0,.404,0),(0,.444,0),.096,'ffedcc',.069)
export('sailor')
# Sculpted shoreline clusters for the eight chart regions.
for biome in range(8):
    for j in range(7):
        x,z=.55*sin(j*2.4),.55*cos(j*2.4)
        h=.25+(j*7%5)*.16
        if biome in [0,5,7]:
            color=['ed8774','fb9a64','a3eef5','c1f6ee','ff7e34','73cbac','ecaf72','76b0ea'][biome]
            pin((x,-.08,z),(x+.09,h,z),.072,color,.031)
            for k in [-1,1]:
                line([(x,.32*h,z),(x+.19*k,h*.55,z+.1*k),(x+.23*k,h*.84,z+.09*k)],.036,color)
                gem((x+.23*k,h*.84,z+.09*k),.058,'ffe599' if biome==0 else 'c2faff')
        elif biome==6:
            pin((x,-.06,z),(x,h,z),.122,'cdaf81',.098,9)
            pin((x,h,z),(x,h+.092,z),.16,'f1deaf')
        elif biome in [1,2]:
            pin((x,-.02,z),(x+.15,h,z),.097,oak,.067)
            pin((x+.111,h*.74,z),(x+.14,h*.74+.069,z),.094,tar)
            if j%2:line([(x,h*.46,z),(x+.2,h*.26,z+.12),(x+.42,h*.41,z+.24)],.022,linegold)
        else:
            pin((x,-.35,z),(x+.18*sin(j),h,z+.2*cos(j)),.378,'a9e1f9' if biome==3 else '433339',.084,5)
            pin((x+.18*sin(j),h,z+.2*cos(j)),(x+.18*sin(j),h+.042,z+.2*cos(j)),.091,'eaffff' if biome==3 else 'ff7023',.04,5)
    export('reef'+str(biome))
bm.free()
