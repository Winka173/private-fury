extends RefCounted

var trail=MeshInstance3D.new()
var dome=MeshInstance3D.new()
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

# Forked bolts with a white heart: fury/pyre.gd draws them.
var lit={}
func lightning(g):
    for link in g.r.links:
        var key=link[2]+link[0].x*.37+link[1].y*.11
        if not lit.has(key):lit[key]=maxf(.05,link[2]-g.r.time)
        var left=link[2]-g.r.time
        var size=1.
        var b=g.to3(link[1],.9)
        if link.size()>3:
            # It runs down the mast first, then over the side into the water.
            size=.9
            var top=g.to3(link[1],4.63*link[3])
            g.artillery.pyre.bolt(top,g.to3(link[1]+Vector2.from_angle(link[4]+PI*.5)*link[3]*1.65,.06),left,lit[key],key+3.,.7)
            b=top
        var far=link[0].distance_to(link[1])
        g.artillery.pyre.bolt(g.to3(link[0],1.3),b,left,lit[key],key,size*clampf(far*.14,.45,1.3))
    if g.r.links.is_empty():lit.clear()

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
    if active:lightning(g)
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

