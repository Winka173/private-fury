extends SceneTree
# Guns on deck: four kinds by four qualities close up, then two unique weapons per hull. -> tmp/look/arms.png, uniques.png
var g
func _initialize():call_deferred("run")
func grab():
    g.ui.visible=false
    await process_frame
    await RenderingServer.frame_post_draw
    var shot=root.get_texture().get_image()
    shot.convert(Image.FORMAT_RGB8)
    return shot
func run():
    root.borderless=true
    root.size=Vector2i(1440,2560)
    await process_frame
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=80
    g.dock.hull=5
    g.dock.tiers[5]=4
    g.home()
    var sheet=Image.create(420*4,340*4,false,Image.FORMAT_RGB8)
    g.ui.select_item("slot0")
    for q in 4:
        for k in 4:
            for j in 4:g.dock.grade[j]=q
            g.ui.candidate=k
            g.studio.aim=0
            for i in 26:
                g.clock+=.05
                g.visuals(.05)
            var shot=await grab()
            var at=g.studio.focus*Vector2(root.size)/g.ui.bounds
            shot=shot.get_region(Rect2i(clampi(int(at.x)-420,0,600),clampi(int(at.y)-360,0,1880),840,680))
            shot.resize(420,340,Image.INTERPOLATE_LANCZOS)
            sheet.blit_rect(shot,Rect2i(0,0,420,340),Vector2i(k*420,q*340))
    sheet.save_png(ProjectSettings.globalize_path("res://../tmp/look/arms.png"))
    g.ui.sheet="outfit"
    sheet=Image.create(480*4,400*2,false,Image.FORMAT_RGB8)
    for i in 8:
        var hull=[0,3,5,8,11,14,16,19][i]
        g.dock.hull=hull
        g.dock.tiers[hull]=5
        g.dock.kits[hull][2]=2*i%15
        g.dock.extra[hull][7]=(2*i+1)%15
        g.home()
        g.ui.sheet="outfit"
        for j in 40:
            g.clock+=.05
            g.visuals(.05)
        g.studio.yaw=-.4
        g.cam.size*=.52
        var node=g.views[g.player.id].node
        g.player.dir=-.4
        g.cam.position=node.global_position+Vector3(0,1.2,0)+g.cam.basis.z*48.
        node.rotation.y=.4
        var shot=await grab()
        shot=shot.get_region(Rect2i(240,880,960,800))
        shot.resize(480,400,Image.INTERPOLATE_LANCZOS)
        sheet.blit_rect(shot,Rect2i(0,0,480,400),Vector2i(i%4*480,i/4*400))
    sheet.save_png(ProjectSettings.globalize_path("res://../tmp/look/uniques.png"))
    print("ARMS done")
    quit()
