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
    seed(902)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    var port=g.dock
    port.path=""
    var ui=g.ui
    ui.select_item("shop_outfit")
    await snap("y0-new",24)
    port.coral.cleared=46
    port.coral.selected=45
    port.gold=5200
    port.prints=[70,9,31,4,0,0,0,0]
    port.grade=[1,2,0,1,0,0,0,0]
    port.tiers[5]=3
    port.hull=5
    port.kits[5]=[0,3,10]
    port.extra[5][0]=2
    port.extra[5][1]=1
    g.home()
    await snap("y1-port",20)
    ui.select_item("shop_outfit")
    await snap("y2-yard",30)
    ui.select_item("shop_pick3")
    await snap("y3-arrow",3)
    ui.select_item("slot0")
    await snap("y4-gun",30)
    ui.select_item("shop_gun2")
    ui.select_item("shop_setbarrel2")
    await snap("y5-compare",12)
    ui.select_item("shop_gun0")
    ui.select_item("shop_setbarrel0")
    await snap("t",4)
    ui.select_item("shop_rank")
    check(port.grade[0]==2,"rank commits")
    for i in 5:await snap("y6-forge%d"%i,[14,9,9,10,18][i])
    ui.stage.tap()
    ui.select_item("shop_gun3")
    ui.select_item("shop_pair")
    check(port.kits[5]==[3,3,10] and ui.sheet=="outfit","pair and return")
    await snap("y7-after",30)
    # Touch path: tap a real chip, then skip the ceremony with one tap.
    ui.enter=1.
    var hit=null
    for b in ui.buttons:
        if b[1]=="slot1":hit=b[0].get_center()
    ui.contact(1,hit,true)
    ui.contact(1,hit,false)
    check(ui.sheet=="gear" and g.studio.aim==1,"tap chip opens gun")
    ui.select_item("shop_gun2")
    ui.select_item("shop_rank")
    check(port.grade[2]==1 and ui.forging(),"ceremony runs")
    ui.contact(1,Vector2(360,400),true)
    for i in 60:ui.tick(.05)
    ui.contact(1,Vector2(360,400),true)
    check(not ui.forging() and ui.sheet=="gear","tap skips ceremony")
    g.action("back")
    check(ui.sheet=="outfit","back returns to armory")
    port.english=true
    port.grade[0]=3
    port.coral.cleared=66
    ui.select_item("slot0")
    ui.select_item("shop_gun0")
    await snap("y8-en",30)
    port.english=false
    g.action("back")
    g.action("back")
    check(ui.sheet=="","back returns to port")
    port.coral.cleared=5
    port.grade=[0,0,0,0,0,0,0,0]
    port.hull=0
    g.home()
    ui.select_item("slot0")
    ui.select_item("shop_gun2")
    await snap("y9-locked",30)
    g.action("back")
    port.coral.cleared=46
    port.coral.diamonds=16
    port.gold=5200
    port.hull=5
    port.tiers[5]=2
    g.home()
    ui.select_item("shop_depot")
    await snap("z0-depot",30)
    ui.select_item("shop_gold")
    check(port.gold==5320 and port.coral.diamonds==13,"gold purchase")
    await snap("z1-gold",18)
    await snap("z2-gold",9)
    ui.select_item("shop_print0")
    check(port.coral.diamonds==11,"plan purchase")
    await snap("z3-prints",29)
    ui.select_item("shop_wear0")
    ui.select_item("shop_try2")
    ui.select_item("shop_hoist")
    check(port.gold==4570 and port.skin==2 and port.skins==1,"sail purchase")
    await snap("z4-sail",20)
    ui.select_item("shop_fleet")
    await snap("z5-fleet",30)
    ui.select_item("shop_upgrade")
    check(port.tiers[5]==3,"refit commits")
    await snap("z6-ship",17)
    await snap("z7-ship",22)
    await snap("z8-ship",52)
    ui.stage.tap()
    ui.select_item("back")
    ui.select_item("shop_outfit")
    ui.select_item("slot2")
    await snap("z9-unique",24)
    await quay_checks(port,ui)
    print("YARD errors=",failed)
    g.queue_free()
    await process_frame
    quit(int(failed>0))

# Every key of the port, the books, settings, pause and results.
var ui_ref
func rect_of(key):
    for b in ui_ref.buttons:
        if b[1]==key:return b[0]
    return null

func tap(ui,key):
    ui.enter=1.
    ui.queue_redraw()
    await process_frame
    var box=rect_of(key)
    check(box!=null,"button "+key)
    if box==null:return
    ui.contact(1,box.get_center(),true)
    ui.contact(1,box.get_center(),false)

func quay_checks(port,ui):
    ui_ref=ui
    var story=port.coral
    # Nothing is offered before the first voyage except sailing and settings.
    var kept=[story.cleared,port.voyages]
    story.cleared=0
    port.voyages=0
    port.hull=0
    g.home()
    ui.queue_redraw()
    await process_frame
    check(ui.buttons.map(func(b):return b[1])==["settings","short"],"first launch asks for one thing")
    story.cleared=kept[0]
    port.voyages=kept[1]
    port.hull=5
    port.tiers[5]=3
    port.kits[5]=[0,3,10]
    g.home()
    port.prints=[70,0,0,0,0,0,0,0]
    port.grade=[1,2,0,1,0,0,0,0]
    check(ui.goal().key=="slot0" and ui.goal().hot,"goal points at the ready gun")
    # The strip that spells it out belongs to the first voyages. After them only a mark is left on the door.
    await process_frame
    check(rect_of("goal")==null,"no strip for an old hand")
    var far=story.cleared
    story.cleared=5
    port.grade[0]=0
    await tap(ui,"goal")
    check(ui.sheet=="gear" and g.studio.aim==0,"goal opens that gun")
    story.cleared=far
    port.grade[0]=1
    ui.select_item("back")
    port.prints=[0,0,0,0,0,0,0,0]
    port.gold=0
    check(ui.goal().key=="chart" and "Cá Đao" in ui.goal().text,"goal names the next ship")
    # The captain's cabin leads to everything that is not about the next voyage, and back leads to it again.
    for row in [["shop_cabin","cabin"],["shop_crew","crew"],["back","cabin"],["shop_duty","duty"],["back","cabin"],["journal","journal"],["back","cabin"],["shop_goals","goals"],["shop_album","album"],["shop_tale0","tale"],["back","album"],["back","goals"],["feats","feats"],["shop_records","records"],["shop_crowns","crowns"]]:
        await tap(ui,row[0])
        check(ui.sheet==row[1],"book page "+row[1])
    await tap(ui,"shop_boss1")
    check(ui.sheet=="chart" and ui.preview_stop==19,"boss page opens the chart")
    g.action("back")
    await tap(ui,"settings")
    check(ui.sheet=="settings","settings open")
    await tap(ui,"set_tongues")
    await tap(ui,"set_language1")
    check(port.english and g.trial_port.english,"english everywhere")
    await tap(ui,"set_language0")
    await tap(ui,"set_tongues")
    await tap(ui,"set_hand0")
    check(port.left_handed,"left hand")
    await tap(ui,"set_hand1")
    await tap(ui,"set_calm")
    check(ui.calm(),"reduced motion")
    await tap(ui,"set_calm")
    await tap(ui,"set_haptics")
    check(not port.haptics,"vibration off")
    await tap(ui,"set_detail2")
    check(port.detail==2,"graphics level")
    ui.queue_redraw()
    await process_frame
    var bar=rect_of("set_music")
    ui.contact(1,bar.get_center(),true)
    ui.motion(1,bar.position+Vector2(30,40))
    ui.contact(1,bar.position+Vector2(30,40),false)
    check(port.music<=5 and g.d.music==port.music,"music slider drags to silence")
    bar=rect_of("set_volume")
    ui.contact(1,Vector2(bar.position.x+4,bar.get_center().y),true)
    ui.contact(1,Vector2(bar.position.x+4,bar.get_center().y),false)
    check(not port.sound and port.volume>0,"zero volume is mute and keeps the level")
    ui.select_item("set_volume")
    # The save keeps the settings, and an older save without them still loads.
    port.path="user://ui-test-%s.cfg"%OS.get_process_id()
    port.save()
    var twin=g.Dock.new()
    twin.campaign()
    twin.path=port.path
    twin.restore()
    check(not twin.haptics and twin.detail==2 and twin.music==port.music and twin.calm==0,"settings survive a restart")
    var file=ConfigFile.new()
    file.load(port.path)
    file.erase_section("settings")
    file.save(port.path)
    twin=g.Dock.new()
    twin.campaign()
    twin.path=port.path
    twin.restore()
    check(twin.haptics and twin.detail==0 and twin.volume==80 and twin.calm==-1 and twin.hull==port.hull,"older saves keep defaults")
    DirAccess.remove_absolute(ProjectSettings.globalize_path(port.path))
    port.path=""
    g.home()
    # Pause: settings return to the pause, leaving takes two taps.
    ui.select_item("short")
    for i in 4:g.fight(.05)
    g.phase("pause")
    await tap(ui,"settings")
    check(ui.sheet=="settings" and g.mode=="pause","settings inside pause")
    await tap(ui,"back")
    check(ui.sheet=="" and g.mode=="pause","back to pause")
    await tap(ui,"leave")
    check(g.mode=="pause","first tap only arms")
    await tap(ui,"home")
    check(g.mode=="home","second tap leaves")
    # A win with nothing new sails straight on. A new ship gets its reveal first.
    story.cleared=46
    story.selected=45
    ui.select_item("short")
    for i in 4:g.fight(.05)
    g.finish(true)
    await tap(ui,"onward")
    check(g.mode=="play" and g.r.stop==46,"one tap to the next stage")
    g.home()
    story.cleared=47
    story.selected=47
    ui.select_item("short")
    for i in 4:g.fight(.05)
    g.finish(true)
    ui.r=g.r
    check(ui.finds().size()==1 and ui.finds()[0].type=="hull","new ship found")
    await tap(ui,"continue")
    check(ui.stage.kind=="sail" and g.studio.display==17 and ui.sheet=="fleet","new ship is shown at the yard")
    for i in 40:ui.stage.tick(.05)
    ui.stage.tap()
    check(not ui.stage.busy() and ui.sheet=="fleet","tap closes the reveal")
    await tap(ui,"shop_choose")
    check(port.hull==17,"the new ship can be taken at once")
    story.cleared=80
    ui.select_item("shop_orders")
    port.cycle.shards=3
    port.cycle.awoken=0
    port.kits[17][2]=0
    await tap(ui,"shop_awaken")
    check(ui.stage.kind=="item" and port.cycle.awoken==1,"awakening moment")
    ui.stage.close()
    g.home()
