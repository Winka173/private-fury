extends SceneTree
# The models alone, from the angle of the fight camera and from the side: tmp/look.png. Arguments: kinds (all if none).
# S/godot --resolution 540x960 --path game --script ../tools/foes_look.gd -- croc eel
var CELL=int(OS.get_environment("CELL")) if OS.get_environment("CELL") else 420
func _initialize():call_deferred("run")
func run():
    var g=load("res://fury/main.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    await process_frame
    var stage=SubViewport.new()
    stage.size=Vector2i(CELL,CELL)
    stage.own_world_3d=true
    stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    root.add_child(stage)
    var sky=WorldEnvironment.new()
    sky.environment=Environment.new()
    sky.environment.background_mode=Environment.BG_COLOR
    sky.environment.background_color=Color("2a7fa8")
    stage.add_child(sky)
    var cam=Camera3D.new()
    stage.add_child(cam)
    cam.projection=Camera3D.PROJECTION_ORTHOGONAL
    cam.far=90.
    var kinds=Array(OS.get_cmdline_user_args())
    if kinds.is_empty():kinds=["flyer","croc","volt","breaker","spitter","lantern","siren","eel","angler","comet","owl","chime","foe_mine","foe_floe","foe_orb","deep47_mine"]
    var sheet=Image.create(CELL*mini(7,kinds.size()),CELL*2*ceili(kinds.size()/7.),false,Image.FORMAT_RGBA8)
    for i in kinds.size():
        var kind=kinds[i]
        var node
        if ResourceLoader.exists("res://art/titan_%s.res"%kind):
            node=MeshInstance3D.new()
            stage.add_child(node)
            var body=g.foes.rig(g,node,"beast_"+kind)
            g.foes.pose(g,body,{"beat":.9,"lift":.6,"open":.6,"sway":1.})
        else:
            node=g.models.make(kind if ResourceLoader.exists("res://art/%s.res"%kind) else "tier_%s_1"%kind,1.,true)
            if not "_" in kind or kind.begins_with("tier_"):
                node.material_override.set_shader_parameter("vessel",true)
                node.material_override.set_shader_parameter("livery",Vector4(1.,1.,1.,99.))
            stage.add_child(node)
        for k in 2:
            node.rotation.y=[-.6,.9][k]
            cam.size=(9.5 if kind in ["eel","comet","croc","siren"] else 8.) if not "_" in kind or kind.begins_with("tier_") else float(OS.get_environment("WIDE") if OS.get_environment("WIDE") else "4.6")
            cam.rotation_degrees=Vector3([-48,-18][k],0,0)
            cam.position=Vector3(0.,1.,0.)+cam.basis.z*30.
            for q in 2:await process_frame
            await RenderingServer.frame_post_draw
            var shot=stage.get_texture().get_image()
            shot.convert(Image.FORMAT_RGBA8)
            sheet.blit_rect(shot,Rect2i(0,0,CELL,CELL),Vector2i(CELL*(i%7),CELL*(k+2*int(i/7))))
        node.queue_free()
        await process_frame
    sheet.save_png(ProjectSettings.globalize_path("res://../tmp/look.png"))
    print("LOOK done")
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]+g.ui.voices.values():a.stop()
    quit()
