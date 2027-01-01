import bpy,math,sys,random
from mathutils import Vector,Matrix,Euler
OUT=sys.argv[sys.argv.index('--')+1]; ONLY=sys.argv[sys.argv.index('--')+2:] 
V=Vector
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s=bpy.context.scene; s.render.engine='CYCLES'
    p=bpy.context.preferences.addons['cycles'].preferences
    p.compute_device_type='OPTIX'; p.get_devices()
    for d in p.devices:d.use=d.type=='OPTIX'
    s.cycles.device='GPU'; s.cycles.samples=72; s.cycles.use_denoising=True
    s.render.film_transparent=True; s.render.resolution_x=s.render.resolution_y=1024
    s.view_settings.view_transform='Standard'; s.view_settings.look='None'
    w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True
    n=w.node_tree.nodes; l=w.node_tree.links
    tc=n.new('ShaderNodeTexCoord'); g=n.new('ShaderNodeSeparateXYZ'); r=n.new('ShaderNodeValToRGB')
    l.new(tc.outputs['Generated'],g.inputs[0]); l.new(g.outputs['Z'],r.inputs[0]); l.new(r.outputs[0],n['Background'].inputs[0])
    e=r.color_ramp.elements; e[0].position=.30; e[0].color=(.16,.13,.12,1); e[1].position=.72; e[1].color=(.80,.84,.92,1)
    e=r.color_ramp.elements.new(.5); e.color=(.30,.24,.18,1)
    n['Background'].inputs[1].default_value=.75
    def light(loc,power,size,col):
        d=bpy.data.lights.new('l','AREA'); d.energy=power; d.size=size; d.color=col
        o=bpy.data.objects.new('l',d); s.collection.objects.link(o); o.location=loc
        o.rotation_euler=(-V(loc)).to_track_quat('-Z','Y').to_euler()
    light((-6,-7,9),1500,4,(1,.93,.80)); light((8,3,4),1100,3,(1,.62,.30)); light((-2,-9,-3),160,6,(.45,.7,1))
mats={}
# The small pieces (uniques, arrows, bows) are cut in flat faces like the ships; the guns stay turned and polished.
LOW=False
def M(name,col,metal=0.,rough=.4,emit=0.,bump=0.,trans=0.,scale=8.,ring=False):
    m=bpy.data.materials.new(name); m.use_nodes=True; b=m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value=(*col,1); b.inputs['Metallic'].default_value=metal; b.inputs['Roughness'].default_value=rough
    if emit:
        b.inputs['Emission Color'].default_value=(*col,1); b.inputs['Emission Strength'].default_value=emit
    if trans:b.inputs['Transmission Weight'].default_value=trans
    n=m.node_tree.nodes;l=m.node_tree.links
    if LOW:bump=0.
    if bump:
        t=n.new('ShaderNodeTexNoise'); t.inputs['Scale'].default_value=scale; t.inputs['Detail'].default_value=6
        c=n.new('ShaderNodeTexCoord'); mp=n.new('ShaderNodeMapping')
        if ring:mp.inputs['Scale'].default_value=(.5,5,5)
        l.new(c.outputs['Object'],mp.inputs[0]); l.new(mp.outputs[0],t.inputs['Vector'])
        bp=n.new('ShaderNodeBump'); bp.inputs['Strength'].default_value=bump; bp.inputs['Distance'].default_value=.08
        l.new(t.outputs['Fac'],bp.inputs['Height']); l.new(bp.outputs[0],b.inputs['Normal'])
        r=n.new('ShaderNodeValToRGB'); r.color_ramp.elements[0].position=.32; r.color_ramp.elements[1].position=.68
        r.color_ramp.elements[0].color=(*[x*.48 for x in col],1); r.color_ramp.elements[1].color=(*[min(1,x*1.3) for x in col],1)
        l.new(t.outputs['Fac'],r.inputs[0]); l.new(r.outputs[0],b.inputs['Base Color'])
    return m
def pal():
    global IRON,BRASS,GOLD,WOOD,DARK,RED,CLOTH,PAPER,ROPE,BLACK,STEEL
    IRON=M('iron',(.13,.15,.18),.92,.34,bump=.22,scale=5); BRASS=M('brass',(.86,.52,.16),1,.24); GOLD=M('gold',(1.,.70,.20),.82,.33,emit=.0); GOLD.node_tree.nodes['Principled BSDF'].inputs['Emission Color'].default_value=(1,.45,.05,1); GOLD.node_tree.nodes['Principled BSDF'].inputs['Emission Strength'].default_value=.16
    WOOD=M('wood',(.40,.17,.065),0,.5,bump=.45,scale=4,ring=True); DARK=M('dk',(.15,.065,.03),0,.6,bump=.4,scale=4,ring=True)
    RED=M('red',(.62,.03,.02),0,.45,bump=.1); CLOTH=M('cloth',(.86,.76,.56),0,.8,bump=.2,scale=10); PAPER=M('paper',(.88,.70,.42),0,.75,bump=.15,scale=3)
    ROPE=M('rope',(.62,.40,.17),0,.8,bump=.5,scale=22); BLACK=M('blk',(.008,.008,.01),0,.7); STEEL=M('steel',(.62,.68,.74),1,.26)
def obj(verts,faces,mat,smooth=True,name='o'):
    smooth=smooth and not LOW
    me=bpy.data.meshes.new(name); me.from_pydata(verts,[],faces); me.update()
    o=bpy.data.objects.new(name,me); bpy.context.scene.collection.objects.link(o); me.materials.append(mat)
    if smooth:
        for p in me.polygons:p.use_smooth=True
        me.set_sharp_from_angle(angle=math.radians(38))
    return o
def aim(o,loc,d):
    o.matrix_world=Matrix.Translation(V(loc))@V((1,0,0)).rotation_difference(V(d).normalized()).to_matrix().to_4x4()
    return o
def lathe(prof,mat,loc=(0,0,0),d=(1,0,0),n=56):
    if LOW:n=min(n,12)
    vs=[];fs=[]
    for x,r in prof:
        for k in range(n):
            a=math.tau*k/n; vs.append((x,max(r,1e-4)*math.cos(a),max(r,1e-4)*math.sin(a)))
    for i in range(len(prof)-1):
        for k in range(n):
            fs.append((i*n+k,i*n+(k+1)%n,(i+1)*n+(k+1)%n,(i+1)*n+k))
    return aim(obj(vs,fs,mat),loc,d)
def cyl(a,b,r,mat,r2=None):
    a=V(a);b=V(b);L=(b-a).length;r2=r if r2 is None else r2;e=min(r,.03)
    return lathe([(0,0),(0,r-e),(e,r),(L-e,r2),(L,max(0,r2-e)),(L,0)],mat,a,b-a)
def ball(p,r,mat,sc=(1,1,1)):
    k=7 if LOW else 20
    o=lathe([(-r*math.cos(math.pi*i/k),r*math.sin(math.pi*i/k)) for i in range(k+1)],mat,p); o.scale=sc; return o
def tor(p,d,R,r,mat):
    k=6 if LOW else 18
    return lathe([(r*math.cos(math.tau*i/k),R+r*math.sin(math.tau*i/k)) for i in range(k+1)],mat,p,d)
def box(p,s,mat,rot=(0,0,0),bev=.05):
    x,y,z=[q/2 for q in s]
    vs=[(i*x,j*y,k*z) for i in(-1,1) for j in(-1,1) for k in(-1,1)]
    o=obj(vs,[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)],mat,False)
    o.location=p;o.rotation_euler=rot
    m=o.modifiers.new('b','BEVEL');m.width=bev;m.segments=3
    return o
def tube(pts,r,mat,taper=None,cyc=False):
    c=bpy.data.curves.new('c','CURVE');c.dimensions='3D';c.bevel_depth=r;c.bevel_resolution=0 if LOW else 6;c.resolution_u=3 if LOW else 10;c.use_fill_caps=True
    s=c.splines.new('NURBS');s.points.add(len(pts)-1);s.use_endpoint_u=True;s.order_u=3;s.use_cyclic_u=cyc
    for i,p in enumerate(pts):
        s.points[i].co=(*p,1);s.points[i].radius=1 if not taper else 1+(taper-1)*i/(len(pts)-1)
    o=bpy.data.objects.new('t',c);bpy.context.scene.collection.objects.link(o);c.materials.append(mat);return o
def slab(pts,t,mat,bev=.04,y=0):
    n=len(pts);vs=[(x,y-t/2,z) for x,z in pts]+[(x,y+t/2,z) for x,z in pts]
    fs=[tuple(range(n)),tuple(range(2*n-1,n-1,-1))]+[(i,n+i,n+(i+1)%n,(i+1)%n) for i in range(n)]
    o=obj(vs,fs,mat,False)
    m=o.modifiers.new('b','BEVEL');m.width=bev;m.segments=3;m.limit_method='ANGLE'
    return o
def sheet(f,nu,nv,mat,t=.03):
    vs=[f(i/nu,j/nv) for j in range(nv+1) for i in range(nu+1)]
    fs=[(j*(nu+1)+i,j*(nu+1)+i+1,(j+1)*(nu+1)+i+1,(j+1)*(nu+1)+i) for j in range(nv) for i in range(nu)]
    o=obj(vs,fs,mat);m=o.modifiers.new('s','SOLIDIFY');m.thickness=t;return o
def barrel(L,r,mz,mat=None,p=(0,0,0),d=(1,0,0),rings=BRASS if 'BRASS' in globals() else None,bell=0):
    mat=mat or IRON
    pr=[(-L*.62,0),(-L*.62,.04),(-L*.60,r*.25),(-L*.54,r*.28),(-L*.50,r*.6),(-L*.46,r*1.0),(-L*.1,r*.92),(L*.34,mz*.9+bell*.1),(L*.44,mz+bell*.55),(L*.5,mz*1.22+bell),(L*.55,mz*1.2+bell),(L*.55,mz*.78+bell*.9),(L*.3,mz*.62),(L*.05,mz*.5),(L*.05,0)]
    b=lathe(pr,mat,p,d)
    dd=V(d).normalized();P=V(p)
    lathe([(L*.551,mz*.72+bell*.8),(L*.2,mz*.55),(L*.2,0)],BLACK,p,d)
    for x,q in((-L*.44,r*1.02),(-L*.12,r*.95),(L*.2,(r+mz)*.49)):tor(P+dd*x,d,q,.05,BRASS)
    tor(P+dd*L*.53,d,mz*1.16+bell*.98,.07,BRASS)
    ball(P-dd*L*.64,r*.27,BRASS)
def wheel(p,R):
    cyl((p[0],p[1]-.11,p[2]),(p[0],p[1]+.11,p[2]),R,WOOD);tor(p,(0,1,0),R,.07,IRON)
    cyl((p[0],p[1]-.2,p[2]),(p[0],p[1]+.2,p[2]),R*.28,BRASS)
def carriage(h=0):
    for y in(-.42,.42):
        slab([(-1.25,-.62),(.95,-.62),(.95,-.18),(.35,-.0),(-.1,-.0),(-.35,-.22),(-1.25,-.35)],.2,WOOD,y=y)
        for x in(-.8,.6):wheel((x,y*1.55,-.66),.3)
    box((-.2,0,-.5),(1.9,.8,.18),DARK)
def flame(p,s,seed=0,cols=((1,.16,.01),(1,.5,.03),(1,.86,.3))):
    for k,c in enumerate(cols):
        q=s*(1-.27*k);m=M('f%d'%k,c,0,.6,emit=1.1+.5*k)
        lathe([(0,0),(.1*q,.3*q),(.35*q,.46*q),(.75*q,.33*q),(1.15*q,.13*q),(1.55*q,0)],m,(p[0],p[1]-.16*k*s,p[2]),(.08*math.sin(seed),0,1))
def bolt(a,b,seed,r=.035,col=(.35,.75,1)):
    random.seed(seed);a=V(a);b=V(b);pts=[]
    for i in range(8):
        q=a.lerp(b,i/7);j=0 if i in(0,7) else .16
        pts.append(q+V((random.uniform(-j,j),random.uniform(-j,j),random.uniform(-j,j))))
    m=M('bolt',col,0,.5,emit=5)
    for i in range(7):cyl(pts[i],pts[i+1],r,m)
def spikes(c,R,n=14,mat=None):
    for i in range(n):
        z=1-2*(i+.5)/n;a=i*2.39996;q=math.sqrt(1-z*z);d=V((q*math.cos(a),q*math.sin(a),z))
        lathe([(0,.0),(0,.13*R),(.1*R,.11*R),(.38*R,.045*R),(.42*R,0)],mat or BRASS,V(c)+d*R*.95,d)
def skull(p,s,m):
    ball((p[0],p[1],p[2]+.1*s),.5*s,m,(1,.8,.95));box((p[0],p[1]-.05*s,p[2]-.38*s),(.5*s,.5*s,.36*s),m,bev=.08*s)
    for x in(-.2,.2):ball((p[0]+x*s,p[1]-.36*s,p[2]+.06*s),.145*s,BLACK)
    ball((p[0],p[1]-.41*s,p[2]-.14*s),.06*s,BLACK)
    for x in(-.12,0,.12):box((p[0]+x*s,p[1]-.31*s,p[2]-.43*s),(.02*s,.02*s,.2*s),BLACK,bev=.001)
R3=(0,math.radians(-13),math.radians(-33))
def gun0():
    barrel(2.9,.42,.29,p=(.15,0,.22));carriage();return R3
def gun1():
    for y,z in((-.24,.0),(.24,.0),(-.24,.46),(.24,.46)):barrel(2.6,.19,.13,p=(.2,y,z+.12))
    for x in(-.75,.05,.95):box((x,0,.35),(.16,.98,.98),BRASS,bev=.07)
    carriage();cyl((-1.3,0,.35),(-1.7,0,.35),.09,BRASS);cyl((-1.65,0,.35),(-1.65,-.5,.62),.07,IRON);cyl((-1.65,-.5,.62),(-1.95,-.5,.62),.1,WOOD);return R3
def gun2():
    barrel(2.0,.5,.36,p=(-.1,0,.28),bell=.44);carriage()
    for i,(y,z) in enumerate(((0,0),(.28,.1),(-.26,.14),(.1,.34),(-.12,-.27),(.2,-.22))):ball((.98,y,z+.28),.16,STEEL)
    return (0,math.radians(-10),math.radians(-46))
def gun3():
    d=V((.62,0,.78))
    lathe([(-.95,0),(-.93,.35),(-.75,.66),(-.45,.80),(.35,.80),(.62,.92),(.78,.92),(.80,.62),(.2,.56),(.2,0)],IRON,(0,0,.32),d)
    lathe([(.79,.6),(.15,.5),(.15,0)],BLACK,(0,0,.32),d)
    for x,q in((-.42,.82),(.1,.82),(.72,.95)):tor(V((0,0,.32))+d.normalized()*x,d,q,.08,BRASS)
    box((-.05,0,-.72),(2.1,1.7,.34),WOOD,bev=.08);box((-.05,0,-.96),(2.3,1.9,.16),IRON,bev=.05)
    for y in(-.86,.86):slab([(-.75,-.6),(.6,-.6),(.36,.38),(-.36,.38)],.18,WOOD,y=y);cyl((0,y*1.0-.12,.12),(0,y+.12,.12),.24,BRASS)
    return (0,math.radians(8),math.radians(-38))
def coin():
    d=(0,1,0)
    lathe([(-.17,0),(-.17,1.02),(-.24,1.08),(-.24,1.26),(-.17,1.34),(.17,1.34),(.24,1.26),(.24,0)],GOLD,(0,0,0),d,96)
    for k in range(28):
        a=math.tau*k/28;ball((1.17*math.cos(a),-.24,1.17*math.sin(a)),.045,GOLD)
    skull((0,-.12,.13),1.16,GOLD)
    for s in(-1,1):cyl((-.62,-.17,-.2-.42*s),(.62,-.17,-.2+.42*s),.075,GOLD)
    return (math.radians(-6),0,math.radians(24))
def gem():
    m=M('gem',(.02,.42,.95),.15,.04,emit=.12);n=8;vs=[];fs=[]
    for r,z,o in((.62,.62,.5),(1.12,.2,0),(1.12,.08,0)):
        for k in range(n):a=math.tau*(k+o)/n;vs.append((r*math.cos(a),r*math.sin(a),z))
    vs.append((0,0,-1.25));fs.append(tuple(range(n)))
    for k in range(n):
        j=(k+1)%n;fs+=[(k,n+j,j),(k,n+k,n+j),(n+k,2*n+k,2*n+j,n+j),(2*n+k,24,2*n+j)]
    o=obj(vs,fs,m,False)
    for i,c in enumerate(((.35,.85,1),(.01,.22,.75),(.05,.55,1),(.0,.13,.5),(.12,.68,1))):
        q=M('g%d'%i,c,.1,.06,emit=.3);o.data.materials.append(q)
    for p in o.data.polygons:p.material_index=1+(p.index*7+p.index//5)%5
    return (math.radians(18),math.radians(-9),math.radians(14))
def scroll():
    blue=M('bl',(.03,.17,.36),0,.8)
    sheet(lambda u,v:(-1.05+2.1*u,-.1+.10*math.sin(v*3.1),-1.0+2.0*v),8,20,PAPER,.04)
    for z in(-1.05,1.05):
        cyl((-1.12,-.02,z),(1.12,-.02,z),.21,PAPER)
        for s in(-1,1):cyl((1.12*s,-.02,z),(1.3*s,-.02,z),.12,WOOD);ball((1.35*s,-.02,z),.14,BRASS)
    def L(a,b,r=.022):cyl((a[0],-.17,a[1]),(b[0],-.17,b[1]),r,blue)
    L((-.72,-.2),(.7,.35),.075);L((-.8,-.05),(.55,.52));L((-.62,-.42),(.8,.16));L((.55,.52),(.8,.16));L((-.8,-.05),(-.62,-.42))
    tor((-.32,-.17,-.38),(0,1,0),.24,.03,blue);L((-.8,.7),(.8,.7));L((-.8,-.75),(.8,-.75))
    return (math.radians(-8),math.radians(-12),math.radians(16))
def shard():
    m=M('sh',(.01,.55,.50),.1,.1,emit=.5)
    slab([(-.5,-1.2),(.25,-.95),(.75,-.1),(.35,1.25),(-.15,.75),(-.7,.35)],.5,m,.12);tube([(-.55,-.28,-1.2),(-.75,-.28,.35),(-.18,-.28,.8),(.35,-.28,1.3)],.09,BRASS);return (0,math.radians(8),math.radians(22))
def hammer():
    cyl((0,0,-1.9),(0,0,.75),.13,WOOD);tor((0,0,-1.6),(0,0,1),.14,.05,BRASS)
    box((0,0,.75),(1.55,.68,.68),STEEL,bev=.1);box((-.82,0,.75),(.18,.8,.8),STEEL,bev=.06);box((0,0,.75),(.42,.76,.76),BRASS,bev=.05);return (0,0,math.radians(-26))
def anvil():
    slab([(-1.9,.62),(-1.0,.72),(1.25,.72),(1.25,.32),(.45,.12),(.38,-.35),(.95,-.72),(-.75,-.72),(-.2,-.35),(-.3,.12),(-1.0,.3)],.95,IRON,.07)
    box((.08,0,-.98),(2.1,1.35,.5),WOOD,bev=.08);box((.1,0,.735),(2.2,.9,.05),STEEL,bev=.02);return (0,0,math.radians(-14))
def chest(op=False):
    box((0,0,-.45),(2.3,1.4,1.1),WOOD,bev=.05)
    for x in(-.92,0,.92):box((x,0,-.45),(.2,1.5,1.18),BRASS,bev=.04)
    box((0,0,.08),(2.4,1.5,.14),BRASS,bev=.04)
    lid=[]
    n0=set(bpy.data.objects)
    lathe([(-1.15,0),(-1.15,.7),(1.15,.7),(1.15,0)],WOOD)
    for x in(-.92,0,.92):lathe([(-.1,0),(-.1,.755),(.1,.755),(.1,0)],BRASS,(x,0,0))
    piv=Matrix.Translation((0,.7,.12))@Matrix.Rotation(math.radians(-72 if op else 0),4,'X')@Matrix.Translation((0,-.7,0))
    for o in set(bpy.data.objects)-n0:o.matrix_world=piv@o.matrix_world
    if op:
        random.seed(4)
        for i in range(90):
            a=random.uniform(-1,1);b=random.uniform(-.55,.55);z=.14+.42*(1-a*a)*(1-b*b)+random.uniform(0,.08)
            o=cyl((a,b,z),(a+.02,b+.02,z+.06),.2,GOLD);o.rotation_euler=(random.uniform(-.6,.6),random.uniform(-.6,.6)+math.pi/2,0)
    else:box((0,-.8,.05),(.42,.14,.52),GOLD,bev=.05);cyl((0,-.9,.08),(0,-.8,.08),.08,BLACK)
    return (0,0,math.radians(-24))
def ram():
    lathe([(-1.2,0),(-1.2,.62),(-.7,.66),(.2,.5),(1.5,.06),(1.62,0)],IRON,n=6)
    for x,r in((-1.0,.72),(-.45,.68),(.15,.58)):tor((x,0,0),(1,0,0),r,.085,BRASS)
    cyl((-2.1,0,0),(-1.15,0,0),.42,WOOD);return (0,math.radians(-14),math.radians(-36))
def mine():
    ball((0,0,0),.95,IRON);tor((0,0,0),(0,0,1),.95,.06,BRASS);spikes((0,0,0),.95,16);tor((0,0,1.32),(0,1,0),.19,.05,BRASS);return (.2,.2,.3)
def buoy():
    wt=M('wt',(.86,.84,.78),0,.5)
    for i,m in enumerate((RED,wt,RED)):
        z=-1.0+.48*i;r=(.95,.88,.72,.5)
        cyl((0,0,z),(0,0,z+.48),r[i],m,r[i+1])
    cyl((0,0,.42),(0,0,1.7),.06,WOOD);slab([(.03,1.62),(1.0,1.36),(.03,1.02)],.05,RED,.01);ball((0,0,1.74),.1,BRASS);tor((0,0,-1.0),(0,0,1),.97,.1,ROPE);return (0,math.radians(8),0)
def sail(w=0):
    cyl((-.95,0,-1.5),(-.95,0,1.6),.09,WOOD);cyl((-1.05,0,1.25),(1.25 if w else .95,0,1.25),.075,WOOD)
    b=1.0 if w else .5
    sheet(lambda u,v:(-.9+(2.1 if w else 1.6)*u*(1-.10*(1-v)),-b*math.sin(math.pi*v)*math.sin(math.pi*min(1,u*.9+.1)),-1.05+2.25*v),18,18,CLOTH,.04)
    if w:sheet(lambda u,v:(-.9+2.1*u*(1-.1*(1-(.4+.16*v))),-b*math.sin(math.pi*(.4+.16*v))*math.sin(math.pi*min(1,u*.9+.1))-.05,-1.05+2.25*(.4+.16*v)),18,4,RED,.03)
    for z in((-.9,-.3,.3) if w else(-.5,.3)):tube([(1.35,-.3,z),(1.8,-.35,z+.12),(2.2,-.3,z+.04)],.05,M('wind',(.45,.9,1),0,.4,emit=.8),.1)
    return (0,0,math.radians(20))
def arrow(k):
    d=V((1,0,0))
    def one(y,z):
        cyl((-1.7,y,z),(1.3,y,z),.12,WOOD)
        for a in range(3):
            t=math.tau*a/3+.5;c,s=math.cos(t),math.sin(t)
            obj([(-1.75,y,z),(-1.0,y,z),(-1.2,y+.3*c,z+.3*s),(-1.95,y+.3*c,z+.3*s)],[(0,1,2,3),(3,2,1,0)],RED,False)
        cyl((1.12,y,z),(1.34,y,z),.19,BRASS)
        if k==2:lathe([(0,0),(0,.24),(.6,.17),(1.05,0)],STEEL,(1.3,y,z),n=4)
        else:lathe([(0,0),(-.14,.52),(.06,.46),(.95,0)],STEEL,(1.35,y,z),n=4).scale=(1,.35,1)
        if k==1:
            for s in(-1,1):tube([(1.75,y,z),(1.95,y,z+.45*s),(1.4,y,z+.72*s),(1.0,y,z+.5*s)],.13,STEEL,.25)
    one(0,0)
    if k==2:one(-.1,.66)
    return (0,math.radians(-33),math.radians(-16))
def lock():
    box((0,0,-.35),(1.5,.55,1.25),BRASS,bev=.14);tube([(-.48,0,.2),(-.48,0,.85),(-.25,0,1.3),(.25,0,1.3),(.48,0,.85),(.48,0,.2)],.13,STEEL)
    cyl((0,-.32,-.25),(0,-.2,-.25),.17,BLACK);box((0,-.28,-.5),(.12,.08,.38),BLACK,bev=.01);return (0,0,math.radians(16))
def u0():
    lathe([(-1.3,0),(-1.3,.55),(-.3,.55),(0,.28),(.7,.2),(.75,.34),(.95,.34),(.95,.2),(.5,.12),(.5,0)],BRASS,(-.4,0,-.1));tor((-1.2,0,-.1),(1,0,0),.57,.08,IRON);tor((-.8,0,-.1),(1,0,0),.57,.06,IRON)
    for i in range(3):flame((.75+.36*i,0,-.35+.1*i),.55+.22*i,i)
    return (0,math.radians(-10),math.radians(-24))
def u1():
    ice=M('ice',(.45,.85,1),.05,.12,emit=.18);lathe([(-1.0,0),(-1.0,.6),(-.8,.85),(-.3,.9),(.2,.6),(.45,.26),(1.0,.24),(1.05,.32),(1.15,.32),(1.15,0)],ice,(0,0,0),(0,0,1));cyl((0,0,1.1),(0,0,1.45),.21,WOOD)
    tor((0,0,.42),(0,0,1),.3,.07,BRASS)
    for i in range(6):
        a=i*1.05;lathe([(0,.16),(.6,.1),(.95,0)],M('i2',(.8,.97,1),.1,.08,emit=.25),(.75*math.cos(a),.75*math.sin(a),-.75),(math.cos(a),math.sin(a),.75),n=6)
    return (0,.15,0)
def u2():
    cyl((0,0,-1.3),(0,0,1.15),.15,GOLD);tor((0,0,1.4),(0,1,0),.28,.085,GOLD);cyl((-.75,0,.8),(.75,0,.8),.11,GOLD);[ball((s*.8,0,.8),.17,GOLD) for s in(-1,1)]
    tube([(-1.25,0,-.35),(-1.0,0,-1.1),(0,0,-1.45),(1.0,0,-1.1),(1.25,0,-.35)],.17,GOLD)
    for s in(-1,1):slab([(s*1.6,-.42),(s*1.25,.2),(s*.92,-.5)],.24,GOLD,.05)
    skull((0,-.18,-.15),.72,GOLD);tube([(0,0,1.65),(.5,-.2,1.5),(1.0,-.3,.9),(1.3,-.2,.35)],.09,ROPE);return (0,math.radians(10),math.radians(18))
def u3():
    ball((-.1,0,.1),.85,IRON);spikes((-.1,0,.1),.85,14);tor((-.1,0,.1),(0,0,1),.86,.07,RED)
    for p in((1.15,-.4,-.75),(.35,-.7,-1.2),(1.1,-.4,.95)):ball(p,.32,IRON);spikes(p,.32,9)
    return (0,0,0)
def u4():
    g=M('mir',(.55,.85,.95),1,.03);lathe([(-.05,0),(-.05,.85),(.05,.85),(.05,0)],g,(0,0,.4),(0,1,0)).scale=(1,1,1)
    tor((0,0,.4),(0,1,0),.92,.14,BRASS);cyl((0,0,-.5),(0,0,-1.6),.13,BRASS,.09);ball((0,0,-1.65),.17,BRASS)
    for s in(-1,1):tube([(s*.1,0,-.75),(s*.6,-.1,-.8),(s*.95,0,-.35),(s*1.3,0,-.2)],.1,M('tail',(.02,.55,.45),.5,.25),.25)
    ball((0,-.1,1.42),.15,RED);return (0,math.radians(14),math.radians(20))
def u5():
    k=M('kf',(.022,.024,.03),0,.75,bump=.2);cyl((-1.1,0,-1.7),(-1.1,0,1.6),.09,WOOD);ball((-1.1,0,1.65),.14,BRASS)
    sheet(lambda u,v:(-1.05+2.4*u,-.16*math.sin(u*6.5),-.35+1.75*v-.12*u+(.10*math.sin(u*25)*(v<.05))),36,12,k,.04)
    skull((.1,-.22,.52),.95,M('bone',(.82,.76,.62),0,.6));return (0,0,math.radians(14))
def u6():
    cu=M('cu',(.85,.32,.12),1,.25);cyl((0,0,-1.4),(0,0,-1.05),.8,WOOD);cyl((0,0,-1.05),(0,0,.9),.2,IRON)
    for i in range(8):tor((0,0,-.9+.2*i),(0,0,1),.52-.035*i,.085,cu)
    ball((0,0,1.15),.38,STEEL)
    bolt((.2,-.3,1.3),(1.35,-.4,.2),1);bolt((-.2,-.3,1.25),(-1.3,-.4,.5),2);bolt((0,-.3,1.4),(.75,-.2,1.95),5);return (.05,0,0)
def cask(m):
    lathe([(-1,0),(-1,.68),(-.5,.86),(0,.92),(.5,.86),(1,.68),(1,0)],m,(0,0,0),(0,0,1),18)
    for z,r in((-.8,.77),(-.35,.91),(.35,.91),(.8,.77)):tor((0,0,z),(0,0,1),r,.06,IRON)
def u7():
    cask(M('mw',(.12,.16,.05),0,.6,bump=.4,scale=4));p=M('poi',(.22,.95,.05),0,.12,emit=.7)
    lathe([(0,0),(0,.66),(.07,.66),(.1,0)],p,(0,0,1),(0,0,1));tube([(.3,-.62,1.03),(.35,-.95,.7),(.35,-1.0,-.2)],.15,p,.6);tube([(-.3,-.6,1.03),(-.33,-.93,.75),(-.33,-.98,.3)],.12,p,.6)
    for q in((.1,-.3,1.45,.17),(-.35,-.2,1.75,.12),(.4,-.1,1.85,.09)):ball(q[:3],q[3],p)
    skull((0,-.95,-.05),.6,M('bn',(.75,.7,.5),0,.6));return (.08,.12,.1)
def u8():
    b=M('jaw',(.80,.73,.58),0,.5,bump=.2);t=M('tooth',(.98,.96,.9),0,.2)
    for s in(-1,1):
        pts=[(1.3*math.cos(a),-.25-.3*math.sin(a),s*(.12+1.05*math.sin(a))) for a in [math.pi*i/10 for i in range(11)]]
        tube(pts,.2,b)
        for i in range(9):
            a=math.pi*(i+1)/10;P=V((1.18*math.cos(a),-.35-.3*math.sin(a),s*(.05+.93*math.sin(a))))
            lathe([(0,0),(0,.16),(.52,0)],t,P,(-math.cos(a)*.6,-.1,-s*math.sin(a)-.15*s),n=4)
    return (0,0,math.radians(18))
def u9():
    barrel(2.6,.4,.3,p=(0,0,0));k=M('kr',(.42,.05,.30),0,.25,bump=.25,scale=6);s2=M('su',(.95,.55,.65),0,.3)
    pts=[(-1.4+.27*i,.62*math.cos(i*1.05),.62*math.sin(i*1.05)) for i in range(9)]+[(1.35,-.6,.8),(1.7,-.7,1.15),(1.5,-.7,1.5)];tube(pts,.24,k,.3)
    for i in range(1,9):ball((pts[i][0],pts[i][1]*1.32,pts[i][2]*1.32),.1,s2)
    return R3
def u10():
    ice=M('id',(.30,.72,1),.15,.14,emit=.12);barrel(2.7,.42,.32,ice)
    for s in(-1,1):tube([(.7,.3*s,.35),(.3,.5*s,.85),(-.35,.55*s,1.05)],.13,STEEL,.1)
    for i in range(5):lathe([(0,.16),(.55,0)],ice,(-1.0+.36*i,0,.4),(-.5,0,1),n=5)
    for s in(-1,1):ball((.72,-.28 if s<0 else .28,.28),.1,M('ey',(1,.7,.1),0,.3,emit=2))
    for i in range(5):lathe([(0,.1),(.5+.12*(i%2),0)],M('br',(.85,.98,1),0,.1,emit=.6),(1.5,0,0),(1,.5*math.sin(i*1.3),.5*math.cos(i*1.3)),n=5)
    return R3
def u11():
    barrel(2.2,.36,.28,GOLD,p=(-.3,0,-.1));cols=[M('p%d'%i,c,0,.4,emit=e) for i,(c,e) in enumerate((((.85,.05,.01),.4),((1,.28,.02),.7),((1,.68,.1),1.0)))]
    for s in(-1,1):
        for i in range(5):
            a=.35+.3*i;L=1.65-.14*i
            tube([(-.3-.1*i,.25*s,.15),(-.55-.2*i,s*(.35+.25*math.cos(a)),.2+L*.5),(-1.0-.2*i,s*(.5+.6*math.cos(a)),.2+L*math.sin(a)+.1)],.16,cols[i%3],.1)
    flame((1.15,0,-.42),.62,1);return R3
def u12():
    g=M('gh',(.10,1,.45),0,.4,emit=2.2);cyl((0,0,-1.2),(0,0,-.95),.72,IRON);cyl((0,0,.75),(0,0,1.0),.72,IRON,.45);lathe([(0,.45),(.4,.1),(.45,0)],IRON,(0,0,1.0),(0,0,1))
    for i in range(6):a=math.tau*i/6+.26;cyl((.6*math.cos(a),.6*math.sin(a),-1),(.6*math.cos(a),.6*math.sin(a),.8),.055,BRASS)
    lathe([(0,0),(.12,.3),(.4,.42),(.85,.25),(1.45,0)],g,(0,0,-.92),(0,0,1));tor((0,0,1.6),(0,1,0),.2,.05,BRASS)
    for x in(-.12,.12):ball((x,-.4,-.45),.075,BLACK)
    return (0,.1,.2)
def u13():
    cyl((0,0,-1.9),(0,0,.5),.1,GOLD);ball((0,0,.45),.2,BRASS);tube([(-.62,0,1.0),(-.62,0,.6),(0,0,.35),(.62,0,.6),(.62,0,1.0)],.11,GOLD)
    for x,h in((-.62,.95),(0,.5),(.62,.95)):
        if not x:cyl((0,0,.5),(0,0,1.2),.1,GOLD);h=1.15
        lathe([(0,0),(-.1,.24),(.6,0)],GOLD,(x,0,h),(0,0,1),n=4)
    bolt((-.65,-.2,1.5),(.65,-.2,1.5),7,.03);bolt((0,-.2,1.6),(1.05,-.2,.4),3,.03);bolt((0,-.2,1.5),(-1.0,-.2,.1),9,.03);return (0,math.radians(20),0)
def u14():
    k=M('lv',(.10,.045,.20),.55,.25,bump=.35,scale=5);v=M('vg',(.55,.12,1),0,.4,emit=2.6)
    slab([(0,-1.5),(.75,-.7),(1.05,.25),(.65,1.05),(0,1.35),(-.65,1.05),(-1.05,.25),(-.75,-.7)],.5,k,.2)
    for a in range(3):
        z=.72-.62*a
        for q in range(-1,2):
            w=(.27 if a else .24)
            if a==2 and q:continue
            tube([(q*.58-w,-.3,z+.12),(q*.58-w*.7,-.36,z-.2),(q*.58,-.38,z-.36),(q*.58+w*.7,-.36,z-.2),(q*.58+w,-.3,z+.12)],.045,v)
    return (0,math.radians(9),math.radians(22))
# ---- the four guns, three uniques and three bows of 2027
def stone(p,r,mat,t=0.):
    o=lathe([(-.34*r,0),(-.30*r,.45*r),(-.12*r,.90*r),(.0,r),(.12*r,.90*r),(.30*r,.45*r),(.34*r,0)],mat,p,(0,t,1));return o
def gun4():
    n0=set(bpy.data.objects);barrel(2.7,.44,.38,p=(0,0,0),bell=.10);bpy.context.view_layer.update()
    Q=Matrix.Translation((.15,0,.16))@Matrix.Diagonal((1,1.34,.74,1))
    for o in set(bpy.data.objects)-n0:o.matrix_world=Q@o.matrix_world
    st=M('stone',(.66,.74,.80),.1,.42,bump=.25,scale=3);s2=M('stone2',(.42,.52,.62),.1,.42,bump=.25,scale=3);carriage()
    stone((-.55,0,.60),.40,st,.05);stone((-.52,.03,.79),.35,s2,-.06);stone((-.56,0,.96),.29,st,.08)
    wa=M('wave',(.25,.80,1),0,.3,emit=1.2)
    tube([(-.95+.27*i,-.585+.012*i,.16+.085*(-1)**i) for i in range(8)],.045,wa)
    stone((2.45,-.25,.35),.40,st,.25)
    for i,(x,z,r) in enumerate(((1.95,.12,.10),(2.95,.02,.07))):ball((x,-.2,z-.25),r,wa)
    return (0,math.radians(-10),math.radians(-40))
def fish(p,s,cols,bend=.5):
    back,belly,fin=cols
    def skin(u,w):
        x=1.55-3.2*u;h=.50*math.sin(math.pi*min(1,u*1.02+.03))**.8*(1-.42*u)+.03;a=math.tau*w
        return (p[0]+s*x,p[1]+s*(h*.66*math.sin(a)+bend*max(0,u-.5)**2*2.2),p[2]+s*h*math.cos(a))
    for lo,hi,m in((-.27,.27,back),(.27,.73,belly)):sheet(lambda u,v:skin(u,lo+(hi-lo)*v),26,14,m,.02)
    q=lambda x,y,z:(p[0]+s*x,p[1]+s*y,p[2]+s*z)
    cyl(q(1.45,0,.02),q(3.1,-.05,.12),.075*s,STEEL,.012*s)
    def blade(pts,y=0,dy=0):
        v=[q(a,y+dy*i/len(pts),b) for i,(a,b) in enumerate(pts)];o=obj(v,[tuple(range(len(v)))],fin,False);m=o.modifiers.new('s','SOLIDIFY');m.thickness=.07*s
    blade([(.75,.36),(.05,1.35),(-.15,1.05),(-.45,.30)]);e=bend*.55;blade([(-1.5,.05),(-2.35,.95),(-1.95,.0),(-2.35,-.9),(-1.5,-.05)],e);blade([(.65,-.18),(-.15,-.85),(.1,-.2)],-.28,-.6)
    ball(q(1.08,-.30,.10),.085*s,M('eye',(.95,.95,.9),0,.2));ball(q(1.10,-.36,.10),.05*s,BLACK)
def gun5():
    carriage();n=12
    sheet(lambda u,v:(-1.35+2.6*u,.62*math.cos(math.pi*v)*1.05,.30-.62*math.sin(math.pi*v)),10,16,WOOD,.10)
    for x in(-1.3,-.05,1.2):tube([(x,.70*math.cos(a),.30-.70*math.sin(a)) for a in [math.pi*i/10 for i in range(11)]],.07,BRASS)
    for x in(-1.38,1.28):
        o=obj([(x,.62*math.cos(math.pi*i/14),.30-.62*math.sin(math.pi*i/14)) for i in range(15)],[tuple(range(15))],WOOD,False);m=o.modifiers.new('s','SOLIDIFY');m.thickness=.1
    w=M('wtr',(.20,.68,.90),.0,.08,emit=.25);box((-.05,0,.22),(2.5,1.14,.05),w,bev=.01)
    fish((.0,0,.52),1.0,(M('bk',(.03,.16,.48),.35,.22),M('by',(.80,.88,.93),.3,.25),M('fn',(.02,.10,.34),.2,.35)),.45)
    for i,(x,y,z,r) in enumerate(((1.35,-.55,.62,.10),(1.6,-.4,.85,.07),(-1.2,-.6,.72,.09),(.3,-.7,.55,.08))):ball((x,y,z),r,w)
    return (0,math.radians(-9),math.radians(-30))
def gun6():
    carriage();ball((-.45,0,.38),.74,IRON);
    for x,r in((-.85,.63),(-.1,.66)):tor((x,0,.38),(1,0,0),r,.065,BRASS)
    cyl((-.45,0,1.02),(-.45,0,1.32),.24,BRASS,.17);ball((-.45,0,1.42),.15,RED)
    lathe([(.1,.26),(.6,.25),(1.1,.36),(1.45,.60),(1.62,.86),(1.70,.90),(1.66,.80),(1.35,.50),(1.0,.28),(.6,.18)],BRASS,(0,0,.38));tor((1.68,0,.38),(1,0,0),.88,.06,BRASS)
    def bub(p,r):
        m=M('bub',(.62,.93,1.),.0,.02,trans=.0);b=m.node_tree.nodes['Principled BSDF'];n=m.node_tree.nodes;l=m.node_tree.links
        f=n.new('ShaderNodeLayerWeight');f.inputs[0].default_value=.35;r_=n.new('ShaderNodeValToRGB');e=r_.color_ramp.elements;e[0].position=.05;e[0].color=(.30,.30,.30,1);e[1].position=.8;e[1].color=(.95,.95,.95,1)
        l.new(f.outputs['Facing'],r_.inputs[0]);l.new(r_.outputs[0],b.inputs['Alpha']);b.inputs['Emission Color'].default_value=(.35,.85,1,1);b.inputs['Emission Strength'].default_value=.35
        ball(p,r,m);w=M('gl',(1,1,1),0,.2,emit=3);o=ball((p[0]-r*.35,p[1]-r*.78,p[2]+r*.48),r*.13,w);ball((p[0]-r*.08,p[1]-r*.80,p[2]+r*.60),r*.06,w)
    bub((1.95,-.1,.38),.70);bub((.75,-.35,1.55),.36);bub((1.55,-.2,1.75),.22);bub((2.35,-.3,1.45),.17)
    tube([(-1.1,0,.4),(-1.6,0,.45),(-1.65,0,.95),(-1.25,0,1.1)],.085,BRASS);ball((-1.25,0,1.1),.12,WOOD);return (0,math.radians(-9),math.radians(-38))
def gun7():
    d=V((.93,0,.36)).normalized();o=V((-.15,0,.30));K=IRON
    lathe([(-1.35,0),(-1.33,.45),(-1.15,.78),(-.8,.90),(1.0,.96),(1.18,1.08),(1.42,1.10),(1.46,.84),(.9,.76),(.9,0)],K,o,d);lathe([(1.44,.82),(.85,.74),(.85,0)],BLACK,o,d)
    for x in(-.95,-.45,.05,.55):lathe([(x-.13,.93),(x-.11,1.02),(x+.11,1.02),(x+.13,.93)],BRASS if x in(-.95,.55) else STEEL,o,d)
    tor(o+d*1.44,d,.97,.10,BRASS);ball(o-d*1.42,.2,BRASS)
    c=o+d*1.42;sh=M('sh7',(.05,.055,.075),.7,.3);ball(c,.70,sh);ho=M('hot',(1,.34,.04),0,.4,emit=2.4);random.seed(3)
    for i in range(16):
        z=1-2*(i+.5)/16;a=i*2.39996;q=math.sqrt(1-z*z);e=V((q*math.cos(a),q*math.sin(a),z))
        if e.dot(d)>-.1:lathe([(0,.0),(0,.12),(.16,.10),(.20,0)],BRASS,c+e*.66,e)
    for i in range(5):a=1.2*i;tube([c+V((.35*math.cos(a+k*.35)*.9+.28,-.52-.10*k,.38*math.sin(a+k*.35))) for k in range(3)],.035,ho)
    tube([c+V((.1,-.1,.62)),c+V((.22,-.2,.95)),c+V((.5,-.25,1.1))],.055,ROPE);flame((c.x+.52,-.3,c.z+1.0),.36,2)
    for y in(-.86,.86):
        box((-.1,y,-.74),(3.0,.30,.40),WOOD,bev=.06);slab([(-1.2,-.6),(1.0,-.6),(.75,.32),(.35,.45),(-.35,.45),(-1.0,-.15)],.24,WOOD,y=y);cyl((0,y*1.0-.16,.30),(0,y+.16,.30),.26,BRASS)
    for x in(-1.2,.0,1.15):box((x,0,-.90),(.30,2.25,.16),IRON,bev=.04)
    return (0,math.radians(-3),math.radians(-40))
def u15():
    g2=M('face',(.93,.86,.68),0,.5);ink=M('ink',(.10,.07,.05),0,.6);cy=M('cy',(.20,.95,1),0,.4,emit=1.7);d=(0,1,0)
    lathe([(.24,0),(.24,.85),(-.02,1.22),(-.20,1.24),(-.20,1.04),(-.10,1.02),(-.10,0)],BRASS,(0,0,0),d,20);lathe([(-.12,0),(-.12,1.02),(-.08,1.02)],g2,(0,0,0),d,20)
    for k in range(12):
        a=math.tau*k/12;r=.80 if k%3 else .70;cyl((r*math.cos(a),-.14,r*math.sin(a)),(.95*math.cos(a),-.14,.95*math.sin(a)),.022 if k%3 else .04,ink)
    for s,m in((1,RED),(-1,ink)):
        a=2.1;u=V((math.cos(a),0,math.sin(a)))*s;w=V((-u.z,0,u.x));o=V((0,-.20,0));obj([tuple(o+u*.78),tuple(o+w*.17),tuple(o+V((0,-.10,0))),tuple(o-w*.17)],[(0,1,2),(0,2,3)],m,False)
    ball((0,-.28,0),.10,BRASS);tor((0,0,1.42),(0,1,0),.20,.06,BRASS)
    P=[(1.48*math.cos(a),-.15,1.48*math.sin(a)) for a in [.35+.30*i for i in range(14)]];tube(P,.075,cy)
    t=V(P[0])-V(P[1]);lathe([(0,0),(0,.24),(.46,0)],cy,V(P[0])-t.normalized()*.05,t);return (math.radians(-4),math.radians(6),math.radians(20))
def u16():
    cs=[M('c%d'%i,c,0,.35) for i,c in enumerate(((.95,.72,.44),(.86,.40,.24),(1,.93,.78)))];li=M('lip',(1,.42,.34),0,.3);n=10;P=[]
    for k in range(20):
        q=k/19;a=q*math.tau*2.1;r=.05+.86*q**1.3;c=V((-1.9+2.7*q**.9,.26*q*math.sin(a),.26*q*math.cos(a)));P.append([c+V((0,r*(1+.16*(i%3==0))*math.cos(math.tau*i/n),r*(1+.16*(i%3==0))*math.sin(math.tau*i/n))) for i in range(n)])
    for k in range(19):
        for i in range(n):obj([tuple(x) for x in(P[k][i-1],P[k+1][i-1],P[k+1][i],P[k][i])],[(0,1,2,3)],cs[(k//2+i)%3],False)
    L=[V((1.0+.50*abs(math.sin(math.tau*i/n)),1.05*math.cos(math.tau*i/n),1.22*math.sin(math.tau*i/n))) for i in range(n)]
    for i in range(n):obj([tuple(x) for x in(P[-1][i-1],L[i-1],L[i],P[-1][i])],[(0,1,2,3)],li,False).modifiers.new('s','SOLIDIFY').thickness=.07
    cyl((-2.35,0,0),(-1.8,0,0),.20,BRASS,.12);tor((-2.35,0,0),(1,0,0),.19,.05,BRASS);tube([(-1.9,-.1,-.1),(-1.1,-.3,-1.25),(.1,-.3,-1.45),(.9,-.2,-.9)],.07,RED)
    cy=M('snd',(.45,.95,1),0,.4,emit=1.6)
    for k in range(3):R_=.5+.36*k;tube([(1.55+R_*math.cos(a),-.1,R_*math.sin(a)*1.25) for a in(-.7,-.35,0,.35,.7)],.055,cy)
    return (0,math.radians(-16),math.radians(-16))
def u17():
    a1=M('s1',(1,.80,.24),.1,.3,emit=.55);a2=M('s2',(1,.95,.62),.1,.3,emit=.8);a3=M('s3',(.95,.50,.08),.1,.3,emit=.35);ho=M('tr',(1,.62,.12),0,.4,emit=1.4)
    for i in range(5):
        a=math.pi/2+math.tau*i/5;L=(1.35,1.15,1.28,1.05,1.3)[i];p=(L*math.cos(a),0,L*math.sin(a));l=(.50*math.cos(a+.63),0,.50*math.sin(a+.63));r=(.50*math.cos(a-.63),0,.50*math.sin(a-.63));f=(0,-.46,0);b=(0,.46,0)
        obj([p,l,f],[(0,1,2)],a2 if i%2 else a1,False);obj([p,f,r],[(0,1,2)],a3 if i in(2,3) else a1,False);obj([p,b,l,r],[(0,1,2),(0,3,1)],a3,False)
    for k,(y,w) in enumerate(((0,.17),(.42,.11),(-.38,.10))):lathe([(0,w),(1.3-.2*k,w*.5),(1.9-.3*k,0)],ho,(.72+.25*abs(y),.2,.72-y*.6+.25*y),(1,0,1))
    for q in((-1.2,-.3,-.9,.12),(-1.5,-.2,.1,.08),(.9,-.3,-1.1,.09)):lathe([(-q[3]*1.6,0),(0,q[3]),(q[3]*1.6,0)],a2,q[:3],(0,0,1),n=4)
    return (0,math.radians(-8),math.radians(12))
def bow(k):
    st=M('str',(.95,.92,.84),0,.5)
    if k==0:P=[(.95*(1-(j/5)**2)-.2,0,1.65*j/5) for j in range(-5,6)];tube(P,.095,WOOD,1);g=(P[4],P[6])
    elif k==1:
        P=[(.95*(1-(j/4)**2)-.15+.55*max(0,abs(j)-2.6),0,1.08*j/4) for j in range(-4,5)];tube(P,.15,M('hn',(.34,.10,.05),0,.45));g=(P[3],P[5])
        bo=M('bo',(.93,.88,.74),0,.4)
        for s in(0,8):e=V(P[s])-V(P[s+(1 if s==0 else -1)]);lathe([(0,.15),(.42,.0)],bo,P[s],e)
    else:
        P=[(.72*(1-(j/6)**2)-.2,0,2.35*j/6+.35) for j in range(-6,7)];tube(P,.085,M('yw',(.80,.52,.18),0,.45));g=(P[3],P[5])
        for j in(1,3,6,8,10,11):cyl(V(P[j])-V((0,0,.09)),V(P[j])+V((0,0,.09)),.14,RED)
    cyl(g[0],g[1],.17,DARK if k!=1 else BRASS);tor(g[0],V(g[1])-V(g[0]),.17,.04,BRASS);tor(g[1],V(g[1])-V(g[0]),.17,.04,BRASS)
    h=V(((-.95,-.75,-.85)[k],0,(V(g[0])+V(g[1])).z/2));cyl(P[0],h,.025,st);cyl(h,P[-1],.025,st);tip=(1.75,1.35,2.15)[k]
    cyl(h,(tip,0,h.z),.055,WOOD);lathe([(0,0),(-.08,.20),(.50,0)],STEEL,(tip,0,h.z),(1,0,0),n=4)
    for a in range(3):
        t=math.tau*a/3+.5;c,s=math.cos(t)*.2,math.sin(t)*.2;obj([(h.x+.05,0,h.z),(h.x+.50,0,h.z),(h.x+.38,c,h.z+s),(h.x-.05,c,h.z+s)],[(0,1,2,3)],RED,False)
    return (0,math.radians(-22),math.radians(-16))
S={'gun0':gun0,'gun1':gun1,'gun2':gun2,'gun3':gun3,'coin':coin,'gem':gem,'scroll':scroll,'shard':shard,'hammer':hammer,'anvil':anvil,'chest0':chest,'chest1':lambda:chest(True),'ram':ram,'mine':mine,'buoy':buoy,'sail0':sail,'sail1':lambda:sail(1),'arrow0':lambda:arrow(0),'arrow1':lambda:arrow(1),'arrow2':lambda:arrow(2),'lock':lock}
for i in range(18):S['unique%d'%i]=globals()['u%d'%i]
for i in range(4,8):S['gun%d'%i]=globals()['gun%d'%i]
for i in range(3):S['bow%d'%i]=lambda i=i:bow(i)
for name in (ONLY or S):
    LOW=name[:3] in('uni','arr','bow')
    reset();pal();rot=S[name]()
    bpy.context.view_layer.update()
    R=Euler(rot).to_matrix().to_4x4()
    for o in bpy.data.objects:
        if o.type in('MESH','CURVE'):o.matrix_world=R@o.matrix_world
    cam=bpy.data.objects.new('c',bpy.data.cameras.new('c'));sc=bpy.context.scene;sc.collection.objects.link(cam);sc.camera=cam
    cam.data.type='ORTHO';dv=V((0,-10,3.6 if name[:3] in('gun','che','anv') else 2.2));cam.rotation_euler=(-dv).to_track_quat('-Z','Y').to_euler();cam.location=dv
    bpy.context.view_layer.update();inv=cam.matrix_world.inverted();dg=bpy.context.evaluated_depsgraph_get();xs=[];ys=[]
    for o in bpy.data.objects:
        if o.type not in('MESH','CURVE'):continue
        e=o.evaluated_get(dg);me=e.to_mesh()
        for v in me.vertices:
            q=inv@(o.matrix_world@v.co);xs.append(q.x);ys.append(q.y)
    cam.data.ortho_scale=max(max(xs)-min(xs),max(ys)-min(ys))*1.14
    cam.location+=cam.matrix_world.to_3x3()@V(((max(xs)+min(xs))/2,(max(ys)+min(ys))/2,0))
    sc.render.filepath=OUT+'/'+name+'.png';bpy.ops.render.render(write_still=True);print('DONE',name,flush=True)
