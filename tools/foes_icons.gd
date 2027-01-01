extends SceneTree
# The four kinds of fury/foes.gd as small pictures on clear ground, 128 wide each: game/art/fury_foes.png.
# Also tmp/foe_portraits.png at 512. S/godot --resolution 540x960 --path game --script ../tools/foes_icons.gd
func _initialize():call_deferred("run")
func run():
    var g=load("res://fury/main.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    await process_frame
    var stage=SubViewport.new()
    stage.size=Vector2i(1024,1024)
    stage.transparent_bg=true
    stage.own_world_3d=true
    stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    root.add_child(stage)
    var cam=Camera3D.new()
    stage.add_child(cam)
    cam.projection=Camera3D.PROJECTION_ORTHOGONAL
    cam.far=90.
    var small=Image.create(512,128,false,Image.FORMAT_RGBA8)
    var large=Image.create(2048,512,false,Image.FORMAT_RGBA8)
    for i in 4:
        var kind=g.foes.KINDS[i]
        var node
        if kind=="ray":
            node=MeshInstance3D.new()
            node.layers=2
            stage.add_child(node)
            var body=g.foes.rig(g,node)
            body.beat=.9
            body.lift=.35
            g.foes.paint(g,body,0.,0.,0.,0.)
            node.position.y=1.
        else:
            node=g.models.make("tier_"+g.foes.KIND[kind].hull,1.,true)
            node.material_override.set_shader_parameter("vessel",true)
            node.material_override.set_shader_parameter("livery",Vector4(1.,1.,1.,99.))
            stage.add_child(node)
        node.rotation.y={"miner":.55,"whaler":-.5,"mortar":-.5,"ray":-.95}[kind]
        cam.size={"miner":6.6,"whaler":7.6,"mortar":6.0,"ray":7.4}[kind]
        cam.rotation_degrees=Vector3(-38,0,0)
        cam.position=Vector3(-.3 if kind=="ray" else 0.,1.25,0.)+cam.basis.z*30.
        for k in 3:await process_frame
        await RenderingServer.frame_post_draw
        var shot=stage.get_texture().get_image()
        shot.convert(Image.FORMAT_RGBA8)
        var half=shot.duplicate()
        half.resize(512,512,Image.INTERPOLATE_LANCZOS)
        large.blit_rect(half,Rect2i(0,0,512,512),Vector2i(512*i,0))
        half.resize(128,128,Image.INTERPOLATE_LANCZOS)
        small.blit_rect(half,Rect2i(0,0,128,128),Vector2i(128*i,0))
        node.queue_free()
        await process_frame
    small.save_png(ProjectSettings.globalize_path("res://art/fury_foes.png"))
    large.save_png(ProjectSettings.globalize_path("res://../tmp/foe_portraits.png"))
    print("ICONS done")
    quit()
