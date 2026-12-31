extends RefCounted
# A closed asymmetric core, four lighter tongues and a pair of open crowns.
# One mesh per quality tier shared across all shell, mast and surge contacts.
var mesh
var mist
var shader
var drops
var used=0
var tier=-1
var fine
var coarse
var centers=[]

func volume(sides,levels):
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for plume in 7:
        var n=sides if plume==0 or plume>=5 else sides/2
        var m=levels if plume<5 else 4
        var base=0
        for y in m+1:
            for i in n:
                var a=TAU*i/n
                st.set_uv(Vector2(float(i)/n,float(y)/m))
                st.set_uv2(Vector2(plume,0.))
                st.add_vertex(Vector3(cos(a),float(y)/m,sin(a)))
        for j in range(plume):
            base+=(sides if j==0 or j>=5 else sides/2)*((levels if j<5 else 4)+1)
        for y in m:
            for i in n:
                var a=base+y*n+i
                var b=base+y*n+(i+1)%n
                for k in [a,b,a+n,b,b+n,a+n]:st.add_index(k)
    return st.commit()

func setup(g):
    shader=ShaderMaterial.new()
    shader.shader=preload("res://plunge.gdshader")
    shader.set_shader_parameter("noise_map",preload("res://art/squall.png"))
    shader.render_priority=2
    fine=volume(24,10)
    coarse=volume(12,5)
    mesh=g.artillery.batch(g,fine,shader,48,true)
    drops=ShaderMaterial.new()
    drops.shader=preload("res://droplets.gdshader")
    drops.set_shader_parameter("cloud",preload("res://art/powder42.png"))
    drops.render_priority=3
    mist=g.artillery.batch(g,g.artillery.burst_mesh([34,0,0,86,0]),drops,48,true)

func begin(g):
    used=0
    centers.clear()
    if tier!=g.d.quality:
        tier=g.d.quality
        mesh.mesh=coarse if tier<2 else fine
        drops.set_shader_parameter("detail",[.25,.45,.72,1.][tier])
    var dark=g.tides.night*.48+g.wildlife.rain*.19
    shader.set_shader_parameter("dark",dark)
    drops.set_shader_parameter("dark",dark)
    drops.set_shader_parameter("air",Vector2.from_angle(g.wildlife.wind)*g.wildlife.gust)

func jet(g,p,axis,age,seed,power,steep,stretch=1.):
    if age<0. or age>=1.48 or used>=[14,24,36,48][tier]:return
    var density=1.
    for center in centers:
        if center.distance_squared_to(p)<2.4:density*=.8
    centers.append(p)
    var forward=Vector2.from_angle(axis)
    var xf=Transform3D(Basis(g.to3(forward)*power,Vector3.UP*power,g.to3(-forward.orthogonal())*power*stretch),g.to3(p,.025))
    var data=Color(age,seed,clampf(steep,.0,1.5),maxf(.28,density))
    for batch in [mesh,mist]:
        batch.set_instance_transform(used,xf)
        batch.set_instance_custom_data(used,data)
    used+=1

func splash(g,fx):
    var t=fx.t
    var tiny=fx.kind=="skim"
    var surge=fx.kind=="splash" or fx.get("surge",false)
    var size=fx.get("caliber",1.)
    var slope=fx.get("steep",.69)
    var axis=fx.get("axis",Vector2.from_angle(fx.seed)).angle()
    var duration=.94+.1*sin(fx.seed*10.)
    if tiny:
        size=.135 if fx.has("feather") else .32
        duration*=.43
        slope=.04
    if surge:
        size=1.26
        slope=.19
        duration*=1.23
    if not fx.has("heard"):
        fx.heard=true
        if not tiny:
            g.powder.emit(g,"wash",fx.p,-8.6,.98/size,.082)
            g.wildlife.disturb(g,fx.p,6.8*size)
        if fx.get("lash",false):
            for s in [-1,1]:
                var flank=Vector2.from_angle(axis+s*.93)
                g.surface.stamp(fx.p+flank*.45,flank,2.74*size,1.67*size,2.,.97)
        else:g.surface.stamp(fx.p,Vector2.from_angle(axis),3.1*size,2.15*size,6.,.95)
    if not tiny and not fx.has("collapse") and t>=.67*duration:
        fx.collapse=true
        g.powder.emit(g,"wash",fx.p,-13.2,.68/size,.19)
        if fx.get("lash",false):
            g.surface.stamp(fx.p,Vector2.from_angle(axis),4.42*size,2.2*size,0.,.81)
        else:g.surface.stamp(fx.p+Vector2.from_angle(axis)*.26*size,Vector2.from_angle(axis),4.14*size,3.8*size,7.,.91)
    if surge:
        for j in 5:
            var a=axis+j*TAU/5.
            jet(g,fx.p+Vector2.from_angle(a)*(.74+.48*t),a,(t-.03*(j%3))/duration,fx.seed+j,.74,.11,1.65)
    else:jet(g,fx.p,axis,t/duration,fx.seed,size,slope)

func finish():
    mesh.visible_instance_count=used
    mist.visible_instance_count=used

