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
def M(name,col,metal=0.,rough=.4,emit=0.,bump=0.,trans=0.,scale=8.,ring=False):
    m=bpy.data.materials.new(name); m.use_nodes=True; b=m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value=(*col,1); b.inputs['Metallic'].default_value=metal; b.inputs['Roughness'].default_value=rough
    if emit:
        b.inputs['Emission Color'].default_value=(*col,1); b.inputs['Emission Strength'].default_value=emit
    if trans:b.inputs['Transmission Weight'].default_value=trans
    n=m.node_tree.nodes;l=m.node_tree.links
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
    o=lathe([(-r*math.cos(math.pi*i/20),r*math.sin(math.pi*i/20)) for i in range(21)],mat,p); o.scale=sc; return o
def tor(p,d,R,r,mat):
    return lathe([(r*math.cos(math.tau*i/18),R+r*math.sin(math.tau*i/18)) for i in range(19)],mat,p,d)
def box(p,s,mat,rot=(0,0,0),bev=.05):
    x,y,z=[q/2 for q in s]
    vs=[(i*x,j*y,k*z) for i in(-1,1) for j in(-1,1) for k in(-1,1)]
    o=obj(vs,[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)],mat,False)
    o.location=p;o.rotation_euler=rot
    m=o.modifiers.new('b','BEVEL');m.width=bev;m.segments=3
    return o
def tube(pts,r,mat,taper=None,cyc=False):
    c=bpy.data.curves.new('c','CURVE');c.dimensions='3D';c.bevel_depth=r;c.bevel_resolution=6;c.resolution_u=10;c.use_fill_caps=True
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
S={'gun0':gun0,'gun1':gun1,'gun2':gun2,'gun3':gun3,'coin':coin,'gem':gem,'scroll':scroll,'shard':shard,'hammer':hammer,'anvil':anvil,'chest0':chest,'chest1':lambda:chest(True),'ram':ram,'mine':mine,'buoy':buoy,'sail0':sail,'sail1':lambda:sail(1),'arrow0':lambda:arrow(0),'arrow1':lambda:arrow(1),'arrow2':lambda:arrow(2),'lock':lock}
for i in range(15):S['unique%d'%i]=globals()['u%d'%i]
for name in (ONLY or S):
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
