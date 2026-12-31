extends SceneTree
func _initialize():call_deferred("run")
func run():
    var v=SubViewport.new()
    v.size=Vector2i(700,336)
    v.transparent_bg=true
    v.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    root.add_child(v)
    var emblem=Node2D.new()
    v.add_child(emblem)
    emblem.draw.connect(func():
        var gold=Color("d2b278")
        var muted=Color("967447")
        var center=Vector2(350,114)
        for signum in [-1.,1.]:
            emblem.draw_line(center+Vector2(112*signum,0),center+Vector2(256*signum,0),muted,1.,true)
            emblem.draw_circle(center+Vector2(263*signum,0),2.4,gold)
        for j in 72:
            var axis=Vector2.from_angle(j*TAU/72.)
            emblem.draw_line(center+axis*86.,center+axis*(98 if j%9==0 else 89),gold,1.4,true)
        emblem.draw_arc(center,80.,0.,TAU,160,muted,1.4,true)
        emblem.draw_texture_rect(preload("res://art/admiral.svg"),Rect2(295,59,110,110),false)
        emblem.draw_string(preload("res://art/Lora.ttf"),Vector2(0,266),"HẢI CHIẾN SAN HÔ",HORIZONTAL_ALIGNMENT_CENTER,700,41,Color("fff0cb"))
        emblem.draw_string(preload("res://art/BeVietnamPro.ttf"),Vector2(0,313),"Đang chuẩn bị hải trình…",HORIZONTAL_ALIGNMENT_CENTER,700,18,gold)
    )
    await process_frame
    await RenderingServer.frame_post_draw
    var card=v.get_texture().get_image()
    card.save_png(ProjectSettings.globalize_path("res://art/boarding46.png"))
    v.queue_free()
    await process_frame
    quit()
