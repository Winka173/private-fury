extends SceneTree
# Contact sheet of meshes: -- out.png name name ...
func _initialize():call_deferred("run")
func run():
    var a=OS.get_cmdline_user_args()
    root.size=Vector2i(300,260)
    var g=load("res://models.gd").new()
    var w=Node3D.new();root.add_child(w)
    var cam=Camera3D.new();w.add_child(cam);cam.fov=30
    var env=WorldEnvironment.new();env.environment=Environment.new();env.environment.background_mode=Environment.BG_COLOR;env.environment.background_color=Color("2c6f86");w.add_child(env)
    var names=a.slice(1);var cols=6
    var sheet=Image.create(300*cols,260*ceili(names.size()/float(cols)),false,Image.FORMAT_RGB8)
    for i in names.size():
        var m=MeshInstance3D.new();m.mesh=load("res://art/"+names[i]+".res")
        var mat=g.paint
        if ResourceLoader.exists("res://atlas_prop.gdshader") and names[i].begins_with("atlas"):
            mat=ShaderMaterial.new();mat.shader=load("res://atlas_prop.gdshader")
        m.material_override=mat;w.add_child(m)
        var b=m.mesh.get_aabb();var r=b.size.length()*.5
        var mid=b.get_center()
        cam.position=mid+Vector3(.35,.8,1.).normalized()*r*4.;cam.look_at(mid)
        cam.far=500
        for k in 3:await process_frame
        await RenderingServer.frame_post_draw
        var im=root.get_texture().get_image();im.convert(Image.FORMAT_RGB8);im.resize(300,260)
        sheet.blit_rect(im,Rect2i(0,0,300,260),Vector2i(i%cols*300,i/cols*260))
        m.free()
    sheet.save_png(a[0]);quit()
