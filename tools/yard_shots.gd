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
    port.prints=[70,9,31,4]
    port.grade=[1,2,0,1]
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
    port.grade=[0,0,0,0]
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
    ui.select_item("shop_cloth2")
    await snap("z0-depot",30)
    ui.select_item("shop_gold")
    check(port.gold==5320 and port.coral.diamonds==13,"gold purchase")
    await snap("z1-gold",18)
    await snap("z2-gold",9)
    ui.select_item("shop_print0")
    check(port.coral.diamonds==11,"plan purchase")
    await snap("z3-prints",29)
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
    print("YARD errors=",failed)
    g.queue_free()
    await process_frame
    quit(int(failed>0))
