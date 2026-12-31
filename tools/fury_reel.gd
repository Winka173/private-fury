extends SceneTree
# Godot --fixed-fps 30 --write-movie <path>.avi. Preview fixture, local saves disabled.
var g
func _initialize():call_deferred("run")
func run():
    seed(902)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    g.switch_port()
    var port=g.dock
    port.coral.cleared=80
    port.coral.selected=79
    port.records.fill(1)
    port.gold=3560
    port.prints.fill(120)
    port.kits[5]=[2,3,12]
    var actions={30:"shop_roster",68:"shop_compare5",108:"shop_view11",164:"shop_roster",200:"shop_view5",
        248:"shop_inspect",290:"shop_upgrade",369:"shop_choose",418:"slot0",
        475:"shop_sample",512:"shop_gun1",535:"shop_barrel",558:"shop_sample",
        605:"shop_rank",647:"shop_mount",678:"slot1",722:"shop_sample",778:"back",
        815:"shop_fleet",846:"shop_tier1",879:"shop_tier2",912:"shop_tier3",945:"shop_tier4",
        978:"shop_tier5",1025:"shop_test",1313:"back",1343:"home"}
    for i in 1383:
        if actions.has(i):g.ui.select_item(actions[i])
        if g.mode=="play" and i>1074:
            g.steer=Vector2.from_angle(-.8-.47*g.r.time)
            g.fight(1./30.)
        g.clock+=1./30.
        g.age_effects(1./30.)
        g.visuals(1./30.)
        g.ui.queue_redraw()
        await process_frame
    print("REEL frames=1383")
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.35).timeout
    g.queue_free()
    await process_frame
    quit()
