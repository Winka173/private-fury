extends RefCounted
# Depth for the two holes of the Star Eater: the mouth in its chest with its rows of teeth, and the eclipse behind its head.
# Plates that hang from its bones (gullet.gdshader). Called by rigged.gd for every pose, so the book and the cards show them too.
# middle, where it looks, its up, how wide: all as in tools/beast_eater.py
const HOLES=[["Chest",Vector3(1.34,3.06,0.),Vector3(.86,.51,0.),.31,.89],["Halo",Vector3(-1.45,5.75,0.),Vector3(.80,.60,0.),-.03,2.19]]

static func dress(body,t:float,open:float)->void:
    var bones:Skeleton3D=body.rig
    if not bones.has_meta("holes"):
        var made=[]
        for i in 2:
            var h=HOLES[i]
            var look:Vector3=h[2].normalized()
            var side=Vector3(0.,0.,1.)
            var seat=BoneAttachment3D.new()
            bones.add_child(seat)
            seat.bone_name=h[0]
            var plate=MeshInstance3D.new()
            plate.mesh=PlaneMesh.new()
            plate.mesh.size=Vector2(2.,2.)
            plate.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            var skin=ShaderMaterial.new()
            skin.shader=preload("res://gullet.gdshader")
            skin.set_shader_parameter("eclipse",float(i))
            plate.material_override=skin
            var here=Transform3D(Basis(look.cross(side),look,side),h[1]+look*h[3]).scaled_local(Vector3.ONE*h[4])
            plate.transform=bones.get_bone_global_rest(bones.find_bone(h[0])).affine_inverse()*here
            seat.add_child(plate)
            made.append(skin)
        bones.set_meta("holes",made)
    for skin in bones.get_meta("holes"):
        skin.set_shader_parameter("clock",t)
        skin.set_shader_parameter("open",open)
