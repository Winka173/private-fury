extends RefCounted
# Open fires of a place, all in one draw: torches, fire baskets, hearths. The cones that stood for flames are gone.
# list: [[x,y,z,size,tone],...] in the space of the parent. tone 0 wood, .5 witch green, 1 cold blue.
static func coat(g):
    if not g.models.daylight.has("torch"):
        var mat=ShaderMaterial.new()
        mat.shader=preload("res://hearth_fire.gdshader")
        mat.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
        mat.render_priority=1
        g.models.daylight.torch=mat
    return g.models.daylight.torch
static func light(g,parent,list):
    if list.is_empty():return null
    var node=MultiMeshInstance3D.new()
    var many=MultiMesh.new()
    many.transform_format=MultiMesh.TRANSFORM_3D
    many.use_custom_data=true
    many.mesh=QuadMesh.new()
    many.instance_count=list.size()
    var box=AABB(Vector3(list[0][0],list[0][1],list[0][2]),Vector3.ZERO)
    for j in list.size():
        var q=list[j]
        var p=Vector3(q[0],q[1],q[2])
        many.set_instance_transform(j,Transform3D(Basis.from_scale(Vector3.ONE*q[3]),p))
        many.set_instance_custom_data(j,Color(fposmod(j*.381+p.x*.13,1.),q[4] if q.size()>4 else 0.,1.,0.))
        box=box.expand(p)
    node.multimesh=many
    node.custom_aabb=box.grow(2.)
    node.material_override=coat(g)
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(node)
    return node
