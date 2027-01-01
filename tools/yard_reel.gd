extends SceneTree
# Preview fixture: no profile is read or written.
var g
func _initialize():call_deferred("run")
func run():
    seed(902)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_meta("loud",true)
    g.set_process(false)
    await process_frame
    g.switch_port()
    var port=g.dock
    port.path=""
    port.coral.cleared=66
    port.coral.selected=65
    port.coral.diamonds=16
    port.gold=5200
    port.prints=[140,9,31,4,0,0,0,0]
    port.grade=[1,2,0,1,0,0,0,0]
    port.hull=5
    port.tiers[5]=3
    port.kits[5]=[0,3,10]
    port.extra[5][0]=2
    port.extra[5][1]=1
    g.home()
    var act={35:"shop_outfit",90:"slot0",125:"shop_gun2",155:"shop_sample",190:"shop_gun0",215:"shop_drawer",235:"shop_setbarrel1",260:"shop_setbarrel2",285:"shop_setbarrel0",305:"shop_drawer",325:"shop_rank",
        478:"tap",500:"shop_gun3",525:"shop_pair",585:"shop_pick3",605:"shop_option1",640:"slot2",690:"shop_unique9",715:"equip9",
        765:"shop_fleet",810:"shop_upgrade",978:"tap",1000:"back",1030:"shop_depot",1060:"shop_gold",1140:"shop_print3",1200:"shop_wear0",1225:"shop_try2",1255:"shop_hoist",1335:"back"}
    for i in 1385:
        if act.has(i):
            if act[i]=="tap":g.ui.stage.tap()
            else:
                for b in g.ui.buttons:
                    if b[1]==act[i]:
                        g.ui.held_id=1
                        g.ui.held_rect=b[0]
        if act.has(i-4) and act[i-4]!="tap":
            g.ui.held_id=-1
            g.ui.select_item(act[i-4])
        var dt=1./30.
        g.clock+=dt
        g.age_effects(dt)
        g.visuals(dt)
        g.ui.queue_redraw()
        await process_frame
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]+g.ui.voices.values():a.stop()
    await create_timer(.35).timeout
    g.queue_free()
    await process_frame
    print("REEL done")
    quit()
