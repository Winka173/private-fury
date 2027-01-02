extends SceneTree
# All kinds of fury/foes.gd as small pictures on clear ground, 128 wide each: game/art/fury_foes.png, and 256 wide for the
# collection book: game/art/fury_foes_big.png. One row, in the order of KINDS. S/godot --resolution 540x960 --path game --script ../tools/foes_icons.gd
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
    var n=g.foes.KINDS.size()
    var small=Image.create(128*n,128,false,Image.FORMAT_RGBA8)
    var large=Image.create(256*n,256,false,Image.FORMAT_RGBA8)
    for i in n:
        var kind=g.foes.KINDS[i]
        var node
        if g.foes.KIND[kind].hull=="":
            node=MeshInstance3D.new()
            node.layers=2
            stage.add_child(node)
            var body=g.foes.rig(g,node,"beast_"+kind)
            g.foes.pose(g,body,{"ray":{"beat":.9,"lift":.35},"flyer":{"beat":1.2,"lift":.45},"croc":{"beat":1.,"open":.8,"sway":.9},"spitter":{"open":.6},"siren":{},"eel":{"beat":2.4,"lift":.7,"sway":.5,"open":.7},"angler":{"beat":1.,"open":.75},"comet":{"beat":.6,"sway":.8},"owl":{"beat":.9,"lift":.5,"open":1.},"squid":{"beat":.6,"open":.45,"sway":.5}}[kind])
            node.position.y=1.
        else:
            node=g.models.make("tier_"+g.foes.KIND[kind].hull,1.,true)
            node.material_override.set_shader_parameter("vessel",true)
            node.material_override.set_shader_parameter("livery",Vector4(1.,1.,1.,99.))
            stage.add_child(node)
            if kind=="kite":
                var kite=MeshInstance3D.new()
                kite.mesh=g.models.make_mesh("chart_kite")
                kite.material_override=g.models.make("chart_kite",1.,true).material_override
                kite.position=Vector3(2.3,4.1,0.)
                kite.rotation=Vector3(.1,0.,.42)
                kite.scale=Vector3.ONE*1.15
                node.add_child(kite)
        # Turn, width of the picture, and where its middle lies.
        var view={"miner":[.55,6.6,0.,1.25],"whaler":[-.5,7.6,0.,1.25],"mortar":[-.5,6.,0.,1.25],"ray":[-.95,7.4,-.3,1.25],"flyer":[-.5,6.4,0.,1.5],"croc":[-.75,7.4,-.3,1.2],
            "volt":[-.5,7.2,0.,1.9],"breaker":[-.5,6.6,.1,1.2],"spitter":[-1.,6.2,.3,1.7],"lantern":[-.55,7.2,0.,1.9],"siren":[-.7,6.9,-.1,1.9],"eel":[-.55,10.4,-.9,1.3],"angler":[-.8,7.2,.3,2.],"comet":[-.7,7.6,-1.3,1.6],"owl":[-.6,6.4,0.,1.6],"chime":[-.5,7.2,0.,1.9],"paper":[-.5,6.2,0.,1.6],"tin":[-.5,6.8,0.,1.7],"squid":[-.75,7.6,-.1,2.1],"kite":[-.5,8.2,.9,2.6]}[kind]
        node.rotation.y=view[0]
        cam.size=view[1]
        cam.rotation_degrees=Vector3(-38,0,0)
        cam.position=Vector3(view[2],view[3],0.)+cam.basis.z*30.
        for k in 3:await process_frame
        await RenderingServer.frame_post_draw
        var shot=stage.get_texture().get_image()
        shot.convert(Image.FORMAT_RGBA8)
        var half=shot.duplicate()
        half.resize(256,256,Image.INTERPOLATE_LANCZOS)
        large.blit_rect(half,Rect2i(0,0,256,256),Vector2i(256*i,0))
        half.resize(128,128,Image.INTERPOLATE_LANCZOS)
        small.blit_rect(half,Rect2i(0,0,128,128),Vector2i(128*i,0))
        node.queue_free()
        await process_frame
    small.save_png(ProjectSettings.globalize_path("res://art/fury_foes.png"))
    large.save_png(ProjectSettings.globalize_path("res://art/fury_foes_big.png"))
    print("ICONS done")
    quit()
