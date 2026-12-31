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
    root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../tmp/fury/"+label+".png"))

func run():
    shots="shots" in OS.get_cmdline_user_args()
    seed(902)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    var port=g.dock
    var world=port.coral
    var ui=g.ui
    await snap("port",12)
    ui.select_item("shop_roster")
    await snap("collection-locked")
    ui.select_item("back")
    world.cleared=80
    world.selected=79
    port.gold=3560
    port.records.fill(1)
    port.prints.fill(120)
    port.kits[0]=[1,3,9]
    port.kits[5]=[2,3,12]
    ui.select_item("shop_roster")
    await snap("collection")
    ui.select_item("shop_compare5")
    await snap("collection-max")
    ui.select_item("shop_view16")
    check(g.studio.rank_shown(g)==5 and port.tiers[16]==1,"fleet comparison preview")
    ui.select_item("shop_roster")
    ui.select_item("shop_view0")
    for i in 5:ui.select_item("shop_next")
    await snap("fleet",20)
    ui.select_item("shop_inspect")
    await snap("inspect",10)
    ui.select_item("shop_upgrade")
    await snap("upgrade",15)
    check(port.tiers[5]==2 and port.gold==3140,"tier cost")
    ui.select_item("shop_choose")
    check(port.hull==5,"confirm preview")
    await snap("port-world",14)
    ui.select_item("slot0")
    await snap("port-gun",23)
    ui.select_item("shop_gun1")
    ui.select_item("shop_barrel")
    ui.select_item("shop_priority")
    check(port.tuning[5][0]==0 and port.kits[5][0]==2,"preview does not equip")
    ui.select_item("shop_sample")
    check(g.shots.size()==3,"three demo rounds queued")
    await snap("sample",2)
    await snap("salute",9)
    check(g.shots.size()<3,"repeater salvo")
    ui.select_item("shop_rank")
    ui.select_item("shop_mount")
    check(port.kits[5][0]==1 and port.tuning[5][0]==1 and port.grade[1]==1,"fit")
    ui.select_item("slot1")
    ui.select_item("shop_barrel")
    ui.select_item("back")
    check(port.tuning[5][2]==0,"cancel tuning")
    ui.select_item("slot1")
    await snap("starboard",23)
    ui.select_item("back")
    ui.select_item("shop_outfit")
    await snap("locked-outfit",8)
    ui.select_item("slot6")
    ui.select_item("slot10")
    check(ui.sheet=="outfit" and port.slot_open(4) and not port.slot_open(6) and not port.slot_open(10),"locked batteries")
    port.tiers[5]=5
    g.home()
    ui.select_item("shop_outfit")
    await snap("outfit",14)
    ui.select_item("slot6")
    ui.select_item("shop_gun2")
    ui.select_item("shop_mount")
    check(port.extra[5][3]==2,"last gun")
    ui.select_item("slot10")
    ui.select_item("shop_nextunique")
    await snap("unique",14)
    ui.select_item("equip9")
    check(port.extra[5][7]==9,"second unique")
    ui.select_item("shop_voyages")
    await snap("voyages",20)
    ui.select_item("chart")
    await snap("map")
    port.english=true
    ui.select_item("shop_prevsea")
    await snap("map7")
    ui.select_item("back")
    ui.select_item("shop_fleet")
    await snap("shipyard-en",16)
    port.english=false
    for i in 20:
        g.studio.change(g,i)
        await snap("hull"+str(i),8)
        var node=g.views[g.player.id].node
        var body=node.mesh
        check(body==g.models.make_mesh(g.studio.hull_name(i,port.tiers[i])),"dedicated shape "+str(i))
        var shapes=[]
        for step in range(1,6):
            ui.select_item("shop_tier"+str(step))
            g.visuals(.01)
            check(is_equal_approx(g.player.size*port.DECK[i]*5.,port.meters(i,step)),"measured hull")
            check(port.slot_count(i,step)>=4 and (step==1 or port.slot_count(i,step)>=port.slot_count(i,step-1)),"slot progression")
            check(port.slot_count(i,1)==4 and port.slot_count(i,5)>=7,"tier capacities")
            var guns=0
            for child in node.get_children():
                if str(child.name).begins_with("port_") and child.visible:guns+=1
            check(guns==2*port.pairs(i,step),"visible guns "+str(i)+" tier "+str(step))
            # Every tier is its own hull now, never a scaled copy of another.
            check(node.mesh==g.models.make_mesh(g.studio.hull_name(i,step)),"tier hull %d-%d"%[i,step])
            check(not shapes.has(node.mesh),"tier shares a hull %d-%d"%[i,step])
            shapes.append(node.mesh)
            if i in [1,5,16] and step in [1,5]:await snap("tier-%d-%d"%[i,step],4)
        check(port.tiers[i]==(5 if i==5 else 1),"trial changed tier")
    ui.select_item("back")
    await snap("exit-preview",12)
    check(g.studio.display==5 and port.hull==5,"cancel")
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.35).timeout
    g.queue_free()
    await process_frame
    print("STUDIO errors=",failed)
    quit(int(failed>0))
