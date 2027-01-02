extends RefCounted
# The air and the water round the great forts: fog banks the ship sails out of, and the crest a blast drives over the bay.
# Two nodes, each one draw, hidden when there is nothing to show.
var fog
var crest
func build(g,deck):
    fog=MultiMeshInstance3D.new()
    var many=MultiMesh.new()
    many.transform_format=MultiMesh.TRANSFORM_3D
    many.use_custom_data=true
    many.mesh=QuadMesh.new()
    var n=34 if g.d.quality>0 else 16
    many.instance_count=n
    var dice=RandomNumberGenerator.new()
    dice.seed=77
    for i in n:
        # From the far court to the bay in front of the quay, big and low.
        var deep=float(i)/(n-1)
        var side=fposmod(i*.618+.2,1.)
        var size=Vector3(dice.randf_range(13.,19.),dice.randf_range(6.,9.),1.)*(1. if n>20 else 1.3)
        many.set_instance_transform(i,Transform3D(Basis.from_scale(size),Vector3((side-.5)*34.,1.+5.*(1.-deep)*dice.randf(),-12.+21.*deep)))
        many.set_instance_custom_data(i,Color(dice.randf(),side,1.-deep,0.))
    fog.multimesh=many
    fog.custom_aabb=AABB(Vector3(-50,-4,-30),Vector3(100,30,60))
    fog.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    fog.material_override=coat("res://fog_bank.gdshader")
    fog.material_override.render_priority=3
    deck.add_child(fog)
    crest=MeshInstance3D.new()
    var mesh=SurfaceTool.new()
    mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
    var ring=132
    for i in ring:
        for k in 4:
            for q in [[0,0],[1,0],[1,1],[0,0],[1,1],[0,1]]:mesh.add_vertex(Vector3((i+q[0])/float(ring),(k+q[1])*.25,0.))
    crest.mesh=mesh.commit()
    crest.custom_aabb=AABB(Vector3(-60,-2,-60),Vector3(120,8,120))
    crest.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    crest.material_override=coat("res://shock_crest.gdshader")
    crest.visible=false
    deck.add_child(crest)
func coat(path):
    var mat=ShaderMaterial.new()
    mat.shader=load(path)
    mat.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
    return mat
func pose(g,deck,thick):
    if fog==null or not is_instance_valid(fog):return
    fog.visible=thick>.01
    for node in [fog,crest]:
        node.material_override.set_shader_parameter("clock",g.clock)
        node.material_override.set_shader_parameter("night",g.tides.night)
    fog.material_override.set_shader_parameter("amber",g.tides.amber)
    fog.material_override.set_shader_parameter("thick",thick)
    var found=null
    for s in g.r.get("sea",{}).get("rings",[]):
        if s.has("crest") and g.r.time>=s.go:found=s
    crest.visible=found!=null
    if found:
        var reach=.8+(g.r.time-found.go)*found.speed
        crest.position=g.to3(found.p)-deck.position
        var mat=crest.material_override
        mat.set_shader_parameter("reach",reach)
        mat.set_shader_parameter("dir",found.dir)
        mat.set_shader_parameter("open",found.open)
        mat.set_shader_parameter("fade",smoothstep(2.,5.5,reach)*smoothstep(0.,.9,found.until-g.r.time))
