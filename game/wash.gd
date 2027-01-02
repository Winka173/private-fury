extends RefCounted

var dome=MeshInstance3D.new()
var surges=[]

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

