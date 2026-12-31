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
    if not shots:return
    for i in frames:
        g.clock+=.05
        g.visuals(.05)
        g.ui.queue_redraw()
        await process_frame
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
    var path="user://test-fleet-%s.cfg"%OS.get_process_id()
    var file=ConfigFile.new()
    file.set_value("dock","hull",1)
    file.set_value("dock","eagle",[1,0,1])
    file.set_value("coral","cleared",10)
    file.set_value("coral","selected",9)
    file.save(path)
    var old=g.Dock.new()
    old.campaign()
    old.path=path
    old.restore()
    check(old.coral.cleared==10 and old.hull==1 and old.kits[1]==[1,0,1],"migration")
    g.sail(false,-1,"order1")
    check(g.mode=="home","contract lock")
    for h in 20:
        ui.select_item("shop_view"+str(h))
        ui.select_item("shop_tier5")
        ui.select_item("shop_test")
        check(g.r.tier==5 and port.tiers[h]==1,"trial tier")
        check(g.mode=="play" and g.pilot==h and g.r.kind=="demo" and g.r.units.size()==2*port.pairs(h,5),"sea test "+str(h))
        g.visuals(.04)
        var craft=g.views[g.player.id].node
        check(is_equal_approx(craft.scale.x,port.hull_scale(h,5)),"in-battle scale "+str(h))
        check(g.r.sockets==port.sockets(h,5) and (port.owned(h) or g.r.units==[0,1,0,1,0,1].slice(0,g.r.units.size())),"tier loadout")
        if h==16:await snap("sea-trial")
        g.steer=Vector2.UP
        g.grant("shield",120.)
        for frame in 620:
            g.fight(.1)
            g.age_effects(.1)
            if g.mode!="play":break
        check(g.mode=="result" and g.r.boss,"timed sea test")
        if h==16:
            ui.select_item("again")
            check(g.mode=="play" and g.pilot==16,"repeat trial")
            g.phase("pause")
        ui.select_item("home")
        check(g.mode=="home" and ui.sheet=="fleet" and g.studio.display==h and port.hull==0,"trial return")
        ui.select_item("back")
    ui.select_item("slot1")
    ui.select_item("shop_gun3")
    ui.select_item("shop_test")
    check(g.r.units==[0,3] and port.kits[0][1]==0,"preview mortar")
    g.finish(false)
    ui.select_item("home")
    check(ui.sheet=="gear" and ui.candidate==3 and ui.focus_slot==1,"return to gun")
    check(world.cleared==0 and port.wins==0 and port.gold==0 and port.prints==[0,0,0,0] and port.journal.entries.is_empty() and port.voyages==0 and not port.owned(16),"sandbox does not pay")
    ui.select_item("back")
    world.cleared=80
    port.kits[0][2]=0
    var cycle=port.cycle
    ui.sheet="orders"
    await snap("orders")
    for i in 5:
        g.sail(false,-1,"order%d"%i)
        check(g.r.contract==i and g.r.stop==cycle.level(i),"assignment")
        if i!=4:
            g.finish(true)
            check(cycle.allowed(i),"missed objective")
            g.home()
            g.sail(false,-1,"order%d"%i)
        var before=port.prints[cycle.gun(i)]
        g.r.kills=18
        g.r.grazes=10
        g.r.boxes=12
        if i==3:
            var e=g.spawn(8,g.player.p+Vector2(4,0),true)
            e.dir=0.
            g.hit(e,5000.,-1,e.p+Vector2((g.r.marked_part-1)*1.9*e.size,0),Vector2.RIGHT)
            check(g.r.claimed_part,"part credit")
        g.finish(true)
        if i<3:check(port.prints[cycle.gun(i)]==before+24,"blueprints")
        g.home()
        if i<4:
            g.sail(false,-1,"order%d"%i)
            check(g.mode=="home" and not cycle.allowed(i),"double claim")
    check(cycle.claims==7 and cycle.shards==3,"raid rewards")
    check(cycle.enhance(0) and not cycle.enhance(0) and cycle.shards==0,"awaken")
    for i in 3:
        g.sail(false,-1,"order4")
        check(g.r.awake==1,"awake in fight")
        g.r.grazes=10
        g.r.boxes=12
        g.finish(true)
        g.home()
    check(cycle.sail and cycle.tickets==12,"season")
    world.daily_wins=6
    g.sail(false,-1,"day")
    check(g.r.awake==0,"daily neutral")
    g.finish(true)
    check(world.title()=="Chinh Phục Bảy Biển","daily title")
    g.home()
    port.path=path
    port.save()
    port.path=""
    old.restore()
    check(old.cycle.sail and old.cycle.claims==7 and old.cycle.tickets==12 and old.cycle.awoken==1 and not old.cycle.allowed(3),"saved calendar")
    DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    cycle.roll(cycle.day+1)
    check(cycle.claims==0,"new day")
    cycle.roll(cycle.day+42)
    check(cycle.tickets==0 and cycle.sail and cycle.allowed(3),"new season")
    print("EXTRAS failed ",failed)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.35).timeout
    g.queue_free()
    await process_frame
    quit(int(failed>0))
