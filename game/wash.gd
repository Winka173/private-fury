extends RefCounted

var trail=MeshInstance3D.new()
var dome=MeshInstance3D.new()
var arcs=MeshInstance3D.new()
var surges=[]
var last_stamp=-1.
var count=0
var dye=0
const COLORS=["86fb9b","abfaff","74acff","ff9656","b762cc"]

func register(g,node,type):
    g.add_child(node)
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    node.material_override=ShaderMaterial.new()
    var mat=node.material_override
    mat.shader=preload("res://foam.gdshader")
    mat.set_shader_parameter("turbulence",preload("res://art/squall.png"))
    mat.set_shader_parameter("kind",type)
    mat.render_priority=-2 if type!=1 else 1
    node.hide()

func setup(g):
    register(g,trail,0)
    trail.mesh=ImmediateMesh.new()
    register(g,dome,1)
    dome.mesh=SphereMesh.new()
    dome.mesh.radius=1.
    dome.mesh.height=2.
    dome.mesh.radial_segments=40
    dome.mesh.rings=15
    for i in 4:
        var node=MeshInstance3D.new()
        register(g,node,2)
        node.mesh=PlaneMesh.new()
        surges.append(node)
    arcs.mesh=ImmediateMesh.new()
    arcs.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var mat=StandardMaterial3D.new()
    mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.vertex_color_use_as_albedo=true
    mat.cull_mode=BaseMaterial3D.CULL_DISABLED
    mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
    mat.render_priority=4
    arcs.material_override=mat
    g.add_child(arcs)

func rebuild(g,points):
    # Only the sampling of a new point or expiry changes the ribbon.
    var mesh=trail.mesh
    mesh.clear_surfaces()
    mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
    for i in points.size():
        var fraction=float(i)/float(points.size()-1)
        var direction=points[maxi(0,i-1)][0].direction_to(points[mini(i+1,points.size()-1)][0])
        var speed=points[i][2] if points[i].size()>2 else 5.5
        var breadth=lerpf(.93,.42,fraction)*clampf(speed/5.6,.53,1.7)
        for s in [-1.,1.]:
            mesh.surface_set_uv(Vector2(s*.5+.5,fraction))
            mesh.surface_add_vertex(g.to3(points[i][0]+direction.orthogonal()*s*breadth,.025))
    mesh.surface_end()

func ray(from,to,wide,color):
    var offset=(to-from).cross(Vector3(0,.743,.669)).normalized()*wide
    arcs.mesh.surface_set_color(color)
    for v in [from-offset,from+offset,to-offset,from+offset,to+offset,to-offset]:
        arcs.mesh.surface_add_vertex(v)

func lightning(g):
    var mesh=arcs.mesh
    mesh.clear_surfaces()
    mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
    for link in g.r.links:
        var a=g.to3(link[0],1.67)
        var b=g.to3(link[1],1.24)
        var seed=link[2]*28.+floor(g.clock*19.)
        var last=a
        var power=clampf((link[2]-g.r.time)*7.,.12,1.)*(1. if g.d.flashes else .52)
        if link.size()>3:
            var top=g.to3(link[1],4.63*link[3])
            var line=g.to3(link[1]+Vector2.from_angle(link[4]+PI*.5)*link[3]*1.65,.06)
            var blue=Color(.46,.9,1.,power)
            ray(a,top,.038,blue)
            ray(top,b,.073,blue)
            ray(b,line,.049,blue)
        for i in range(1,12):
            var t=i/11.
            var point=a.lerp(b,t)+Vector3(sin(seed+i*8.),1.13+.55*cos(seed*3.+i*5.),.8*cos(seed+3.*i))*.68*sin(PI*t)
            ray(last,point,.161,Color(.01,.52,1.,power*.43))
            ray(last,point,.041,Color(.73,.91,1.,power))
            if i%4==1:ray(point,point+Vector3(sin(i),-.7,cos(seed)),.017,Color(.2,.73,1.,power))
            last=point
    mesh.surface_end()

func update(g,active):
    trail.visible=active and g.r.trail.size()>=2
    if trail.visible:
        var points=g.r.trail
        if points[-1][1]!=last_stamp or count!=points.size():
            last_stamp=points[-1][1]
            count=points.size()
            rebuild(g,points)
        var mat=trail.material_override
        mat.set_shader_parameter("clock",g.clock)
        mat.set_shader_parameter("night",g.tides.night)
        mat.set_shader_parameter("tone",Color(COLORS[g.r.path]))
        mat.set_shader_parameter("dye",dye)
    else:last_stamp=-1.
    dome.visible=active and g.buff("shield")
    if dome.visible:
        dome.position=g.to3(g.player.p,.52)
        dome.rotation.y=-g.player.dir
        dome.scale=Vector3(4.03,3.27,1.95)*g.player.size
        dome.material_override.set_shader_parameter("clock",g.clock)
        dome.material_override.set_shader_parameter("strength",smoothstep(.0,.48,g.r.timer.shield-g.r.time))
    arcs.visible=active and not g.r.links.is_empty()
    if arcs.visible:lightning(g)
    for j in surges.size():
        var wave=surges[j]
        wave.visible=active and g.r.signals.size()>j
        if not wave.visible:continue
        var pulse=g.r.signals[-1-j]
        var t=clampf((pulse[3]-g.r.time)/.62,0.,1.)
        wave.position=g.to3(pulse[0],.038)
        wave.scale=Vector3.ONE*max(.01,pulse[1]*(1.-t)*1.15)
        wave.material_override.set_shader_parameter("strength",sqrt(t))
        wave.material_override.set_shader_parameter("tone",Color(pulse[2]))
        wave.material_override.set_shader_parameter("clock",g.clock)

