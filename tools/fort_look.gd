extends SceneTree
# The fortress by itself, without a fight, for judging the model. FORT=0..2  STATE=whole|ruin  SIZE=width x height
# PITCH and ZOOM (height of the picture in metres) move the camera. Saves tmp/look/fort_<FORT>_<STATE>.png
func _initialize():call_deferred("run")
func env(key,other):return OS.get_environment(key) if OS.get_environment(key)!="" else other
func run():
    var n=int(env("FORT","0"))
    var state=env("STATE","whole")
    var size=env("SIZE","1080x1500").split("x")
    root.borderless=true
    root.size=Vector2i(int(size[0]),int(size[1]))
    var world=Node3D.new()
    root.add_child(world)
    var mat=ShaderMaterial.new()
    mat.shader=load("res://isle.gdshader")
    mat.set_shader_parameter("grain",load("res://art/atlas_noise.png"))
    mat.set_shader_parameter("night",float(env("NIGHT","0")))
    var blank=ImageTexture.create_from_image(Image.create(3,1,false,Image.FORMAT_RGBAF))
    mat.set_shader_parameter("sources",blank)
    var book=JSON.parse_string(FileAccess.get_file_as_string("res://art/fort.json"))[str(n)]
    for key in book.parts:
        var late=key.ends_with("_r") or key=="kp_h"
        if state=="whole" and late:continue
        if state=="ruin" and not late and key not in ["land","west","east","town"]:continue
        if state=="ruin" and key=="kp_h":continue
        put(world,mat,"fort%d_%s"%[n,key],at(book.parts[key]))
    for g in book.guns:
        if state=="ruin":continue
        put(world,mat,{"tw":"fort_mortar","te":"fort_long"}.get(g[0],"fort_gun"),Vector3(g[1],g[2],g[3]))
    for g in book.guards:
        if state=="whole":put(world,mat,"fort_guard",Vector3(g[1],g[2],g[3]))
    var hull=put(world,mat,"tier_corsair_3",Vector3(1.5,0,15),.8)
    hull.rotation.y=.35
    var sea=MeshInstance3D.new()
    sea.mesh=PlaneMesh.new()
    sea.mesh.size=Vector2(200,200)
    var blue=StandardMaterial3D.new()
    blue.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    blue.albedo_color=Color("1d7c9e")
    sea.material_override=blue
    world.add_child(sea)
    var cam=Camera3D.new()
    world.add_child(cam)
    cam.projection=Camera3D.PROJECTION_ORTHOGONAL
    cam.size=float(env("ZOOM","42"))
    cam.rotation_degrees.x=-float(env("PITCH","48"))
    cam.position=Vector3(float(env("X","0")),0,float(env("Z","3")))+cam.basis.z*60.
    cam.far=200.
    cam.make_current()
    for i in 4:await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../tmp/look/fort_%d_%s%s.png"%[n,state,env("TAG","")]))
    print("LOOK done")
    quit()
func at(p):return Vector3(p[0],p[1],p[2])
func put(world,mat,name_of,p,s=1.):
    var node=MeshInstance3D.new()
    node.mesh=load("res://art/"+name_of+".res")
    node.material_override=mat
    node.position=p
    node.scale=Vector3.ONE*s
    world.add_child(node)
    return node
