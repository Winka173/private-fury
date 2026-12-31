extends SceneTree
var g
var failed=0
var shots=false
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        failed+=1
        push_error("FAIL "+str(label))

func snap(label,frames=2):
    for i in frames:
        g.clock+=.05
        g.age_effects(.05)
        g.visuals(.05)
        g.ui.queue_redraw()
        await process_frame
    if not shots:return
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../tmp/"+OS.get_environment("OUT")+"/"+label+".png"))

func run():
    shots=true
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    var port=g.dock
    port.path=""
    port.coral.cleared=80
    for id in [0,5]:
        port.tiers[id]=1
        g.ui.select_item("shop_fleet")
        g.studio.change(g,id)
        for k in range(1,6):
            g.ui.select_item("shop_tier"+str(k))
            g.studio.hold=99.
            g.studio.yaw=-.5
            await snap("h%d_%d"%[id,k],12)
    print("YARD errors=",failed)
    quit()
