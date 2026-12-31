extends SceneTree
class Atlas:
    extends "res://hud.gd"
    func _ready():
        g={"sound":true}
    func _draw():
        var i=0
        for id in ["boat","pause","sound","mute","map",0,1,2,3,"knob","particle"]:
            var p=Vector2(48+96*(i%5),48+96*floori(i/5.))
            if id is String and id=="particle":
                draw_circle(p,43.,Color.WHITE,true,-1,true)
            elif id is String and id=="knob":
                knob(p)
            elif id is String and id=="boat":
                disc(p,31)
                icon(id,p,1.24)
            else:
                var r=25
                if id is int:r=33 if id==0 else 31
                disc(p,r,Color("512714ef") if id is int and id==0 else NAVY)
                g.sound=not (id is String and id=="mute")
                icon("sound" if not g.sound else id,p,r/26.)
            i+=1
        base_stick(Vector2(384,288))
func _initialize():call_deferred("run")
func run():
    var viewport=SubViewport.new()
    viewport.size=Vector2i(960,768)
    viewport.transparent_bg=true
    viewport.disable_3d=true
    viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    root.add_child(viewport)
    var sprites=Atlas.new()
    sprites.scale=Vector2.ONE*2.
    viewport.add_child(sprites)
    await process_frame
    await RenderingServer.frame_post_draw
    viewport.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://art/controls.png"))
    quit()

