extends RefCounted
# Air of the seas. One draw call, moved entirely by the shader.
#      kind, near tone, far tone, (drift, fall, sway, size), share of the pool
const AIR={1:["8fcf4a","d9a93c",Vector4(.9,.55,.7,.13),.22],3:["ffffff","dff2ff",Vector4(.8,.85,.5,.075),1.],
    4:["ff7a1c","ffc04a",Vector4(.7,-.75,.6,.19),.9],5:["b9d8c6","8fb5a6",Vector4(.35,.04,.5,1.9),.32],
    6:["ffe9a6","aef7ff",Vector4(.25,-.16,.5,.15),.45],7:["b56bff","62e4ff",Vector4(.2,-.42,.6,.18),.7],
    8:["ffd977","6ffbe6",Vector4(.3,-.20,.7,.14),.75],
    9:["fff0c8","ffc0d0",Vector4(.35,-.26,.6,.13),.8],
    10:["ffe2a0","c8fff0",Vector4(.22,-.10,.7,.12),.7],
    11:["3a4a80","ffe2a8",Vector4(.42,.10,.9,.15),.5]}
const POOL=130
var cloud
var zone=-2
func build(g):
    cloud=MultiMeshInstance3D.new()
    var mm=MultiMesh.new()
    mm.transform_format=MultiMesh.TRANSFORM_3D
    mm.use_custom_data=true
    var quad=QuadMesh.new()
    quad.size=Vector2(2.,2.)
    mm.mesh=quad
    mm.instance_count=POOL
    var dice=RandomNumberGenerator.new()
    dice.seed=77
    for i in POOL:
        mm.set_instance_transform(i,Transform3D.IDENTITY)
        mm.set_instance_custom_data(i,Color(dice.randf(),dice.randf(),dice.randf(),dice.randf()))
    cloud.multimesh=mm
    cloud.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    cloud.custom_aabb=AABB(Vector3(-9999,-10,-9999),Vector3(19998,40,19998))
    cloud.material_override=ShaderMaterial.new()
    cloud.material_override.shader=preload("res://motes.gdshader")
    cloud.material_override.render_priority=3
    g.add_child(cloud)

func update(g,home):
    if not is_instance_valid(cloud):build(g)
    var now=-1 if home else int(g.r.zone)
    cloud.visible=AIR.has(now)
    if not cloud.visible:return
    var mat=cloud.material_override
    if now!=zone:
        zone=now
        mat.set_shader_parameter("kind",now)
        mat.set_shader_parameter("tone_a",Color(AIR[now][0]))
        mat.set_shader_parameter("tone_b",Color(AIR[now][1]))
        mat.set_shader_parameter("motion",AIR[now][2])
    cloud.multimesh.visible_instance_count=int(POOL*AIR[now][3]*[.4,.7,1.,1.][g.d.quality])
    mat.set_shader_parameter("clock",g.clock)
    mat.set_shader_parameter("focus",g.player.p)
    mat.set_shader_parameter("air",Vector2.from_angle(g.wildlife.wind)*(.6+g.wildlife.gust))
    mat.set_shader_parameter("night",g.tides.night)
