extends RefCounted

var cache = {}
var paint = ShaderMaterial.new()
var ocean = ShaderMaterial.new()
var daylight = {}
# Keep the GLES3 uniform block small. One shared strip for the brightest explosions
# and a seven-pixel damage strip uploaded only when a ship takes a new hit.
var lights=Image.create(3,1,false,Image.FORMAT_RGBAF)
var sources
var clean=Image.create(7,1,false,Image.FORMAT_RGBAF)

func damage_strip(g,view,ship):
    if not ship.has("scars"):return
    var signature=hash([ship.scars,ship.get("ignition"),ship.get("lost_port")])
    if view.get("strip_hash")==signature:return
    view.strip_hash=signature
    var data=clean.duplicate()
    for i in ship.scars.size():
        var v=ship.scars[i]
        data.set_pixel(i,0,Color(v.x,v.y,v.z,1.))
    if ship.has("lost_port"):
        var slot=ship.lost_port
        var gun=g.battery.port(int(slot.x),slot.y)
        data.set_pixel(5,0,Color(gun.x,gun.y,0.,1.))
    var p=ship.ignition
    data.set_pixel(6,0,Color(p.x,p.y,p.z,1.))
    if not view.has("marks"):
        view.marks=ImageTexture.create_from_image(data)
        view.node.material_override.set_shader_parameter("marks",view.marks)
    else:view.marks.update(data)

func _init():
    paint.shader = preload("res://paint.gdshader")
    lights.fill(Color(0.,0.,0.,0.))
    sources=ImageTexture.create_from_image(lights)
    paint.set_shader_parameter("sources",sources)
    clean.fill(Color(20.,20.,20.,1.))
    clean.set_pixel(6,0,Color(-1.23,1.16,.72,1.))
    paint.set_shader_parameter("marks",ImageTexture.create_from_image(clean))
    ocean.shader = preload("res://water.gdshader")
    ocean.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
    ocean.set_shader_parameter("shelf",preload("res://art/shelf.png"))

func make_mesh(id):
    if not cache.has(id):
        cache[id]=load("res://art/"+id+".res")
    return cache[id]

func make(id:String, scale_factor=1.0, unique=false):
    var model=MeshInstance3D.new()
    model.mesh=make_mesh(id)
    model.material_override=paint.duplicate() if unique else paint
    if id.begins_with("isle"):
        if not daylight.has("isle"):
            var baked=ShaderMaterial.new()
            baked.shader=preload("res://isle.gdshader")
            baked.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
            baked.set_shader_parameter("sources",sources)
            daylight.isle=baked
        model.material_override=daylight.isle
    model.scale=Vector3.ONE*scale_factor
    model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
    return model

# The shadow a ship throws on the water. A few big faces stand in for the whole rig.
func throw_shade(node,id):
    if not ResourceLoader.exists("res://art/shade_"+id+".res"):return
    var cast=node.get_node_or_null("shade")
    if not cast:
        if not daylight.has("shade"):
            daylight.shade=ShaderMaterial.new()
            daylight.shade.shader=preload("res://shade.gdshader")
            daylight.shade.render_priority=-3
        cast=MeshInstance3D.new()
        cast.name="shade"
        cast.material_override=daylight.shade
        cast.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        cast.extra_cull_margin=4.
        cast.layers=node.layers
        node.add_child(cast)
    cast.mesh=make_mesh("shade_"+id)

func sea():
    var node=MeshInstance3D.new()
    node.mesh=PlaneMesh.new()
    node.mesh.size=Vector2(272,272)
    node.material_override=ocean
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return node

