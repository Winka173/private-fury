extends RefCounted
# Hải Thần. One body, a trident arm, armour and a wave: the three stations of the fight
# are the wave behind him, the armour on his chest and the trident he holds out in front.
const SKIN=preload("res://colossus.gdshader")
const SHOULDER=Vector3(.05,3.07,1.62)
# He is a giant: larger than the Kraken, still inside the circle that shells hit.
const STATURE=1.28
const FIST=Vector3(1.62,-.02,.98)

static func part(g,parent,id,layers):
    var node=g.models.make("deep47_god_"+id)
    parent.add_child(node)
    node.layers=layers
    node.material_override=parent.material_override if id!="wave" else parent.material_override.duplicate()
    node.extra_cull_margin=5.
    return node

static func rig(g,head):
    head.mesh=g.models.make_mesh("deep47_god")
    var mat=ShaderMaterial.new()
    mat.shader=SKIN
    mat.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
    head.material_override=mat
    head.extra_cull_margin=6.
    head.scale*=STATURE
    var body={"node":head,"god":true,"arms":[],"age":0.,"yaw":head.rotation.y,"stage":0,"last":{},"big":true,"parts":[1.,1.,1.]}
    body.plate=part(g,head,"plate",head.layers)
    body.arm=part(g,head,"arm",head.layers)
    body.trident=part(g,body.arm,"trident",head.layers)
    body.wave=part(g,head,"wave",head.layers)
    body.arm.position=SHOULDER
    body.trident.position=FIST
    if head.layers==1:
        var shadow=MeshInstance3D.new()
        var pad=PlaneMesh.new()
        pad.size=Vector2(14.,14.)
        shadow.mesh=pad
        shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        shadow.material_override=ShaderMaterial.new()
        shadow.material_override.shader=preload("res://abyss_shadow47.gdshader")
        shadow.material_override.set_shader_parameter("swell",preload("res://art/swell.png"))
        shadow.material_override.set_shader_parameter("shadows",PackedVector4Array([Vector4(.4,0.,2.6,-1.1)]))
        shadow.material_override.set_shader_parameter("fine",true)
        shadow.material_override.render_priority=-3
        head.add_child(shadow)
        shadow.top_level=true
        body.shadow=shadow
    return body

static func pose(g,body,t:float,cast:float,anger:float,light:float,dying:float,intro:bool):
    var head:MeshInstance3D=body.node
    var pull:float=smoothstep(-.78,-.12,cast)*(1.-smoothstep(.0,.20,cast))
    var thrust:float=smoothstep(.0,.16,cast)*(1.-smoothstep(.34,1.2,cast))
    var rise:float=1.
    if intro:
        # He lifts the trident clear of the water, then brings it down.
        pull=smoothstep(.5,1.5,t)*(1.-smoothstep(2.1,2.4,t))
        thrust=smoothstep(2.1,2.4,t)*(1.-smoothstep(2.7,3.4,t))
        rise=smoothstep(.1,1.6,t)
    var arm:MeshInstance3D=body.arm
    arm.rotation=Vector3(.05*sin(t*1.3),.10*sin(t*.9)-.15*pull,.10*sin(t*1.7)+.52*pull-.42*thrust-.6*dying)
    arm.position=SHOULDER+Vector3(-.35*pull+.75*thrust,.05*sin(t*1.7)+.30*pull,0.)
    body.trident.rotation.z=-.18*pull-.62*thrust+.05*sin(t*1.7+.6)-1.1*dying
    var alive=body.parts
    var wave:MeshInstance3D=body.wave
    var swell:float=.90+.10*sin(t*1.5)+.34*pull+.10*anger
    body.surge=move_toward(body.get("surge",1.),1. if alive[0]>0. else 0.,.02)
    wave.scale=Vector3(1.+.25*thrust,maxf(.02,swell*rise*body.surge*(1.-dying)),1.)
    wave.position.x=-.25*pull+.9*thrust
    wave.visible=body.surge>.03
    body.plate.visible=alive[1]>0.
    body.trident.visible=alive[2]>0.
    for mat in [head.material_override,wave.material_override]:
        mat.set_shader_parameter("clock",t)
        mat.set_shader_parameter("night",.34 if intro else g.tides.night)
        mat.set_shader_parameter("bolt",light)
        mat.set_shader_parameter("charge",pull)
        mat.set_shader_parameter("fadeout",dying)
        mat.set_shader_parameter("flash",body.get("pain",0.))
        mat.set_shader_parameter("frost",body.get("ice",0.))
        mat.set_shader_parameter("rage",clampf(anger/3.,0.,1.))
    if intro:return
    # Where the sea god touches the water in front of him.
    for i in [0,7]:body["elbow"+str(i)]=head.to_global(Vector3(2.7,0.,-1.1 if i==0 else 1.9))
    if body.has("shadow"):
        body.shadow.global_position=Vector3(head.global_position.x,.019,head.global_position.z)
        body.shadow.scale=head.scale
        body.shadow.material_override.set_shader_parameter("clock",g.clock)
        body.shadow.material_override.set_shader_parameter("fade",dying)
