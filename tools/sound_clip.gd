extends "gameplay.gd"
# One continuous take for judging the mix: port, forge, chart, fight, boss, result.
# Prints when each part starts, so loudness can be read per part.
var frames=0
func mark(what):print("CLIP ",what," ",snappedf(frames*dt,.1))
func frame():
    frames+=1
    await super.frame()
func run():
    seed(902)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    g.ui.desktop=false
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    var port=g.dock
    port.path=""
    port.gold=5200
    port.prints=[70,60,70,60,0,0,0,0]
    port.grade=[0,1,1,1,0,0,0,0]
    port.coral.diamonds=16
    port.coral.cleared=9
    port.coral.selected=9
    port.hull=5
    port.tiers[5]=3
    port.kits[5]=[0,2,0]
    g.home()
    g.test=false
    if OS.get_environment("NOMUSIC"):
        g.story_port.music=0
        g.ui.apply_prefs()
    while g.powder.bank.waiting:await process_frame
    frames=0
    mark("port")
    await roll(150)
    await tap(Vector2(330,470),60)
    await press("slot0",20)
    mark("forge")
    await press("shop_rank",150)
    if g.ui.stage.kind!="gun":print("CLIP failed to forge ",g.ui.sheet,g.ui.candidate,g.ui.buttons.map(func(b):return b[1]))
    g.ui.stage.tap()
    await roll(12)
    g.ui.stage.close()
    g.home()
    await roll(20)
    mark("chart")
    await press("chart",60)
    for k in 3:await swipe(k)
    g.home()
    await roll(20)
    g.sail(true)
    if g.mode!="play":print("CLIP failed to sail")
    await roll(20)
    mark("fight")
    await sail(18.)
    skip_to(100.,3)
    await sail(12.)
    skip_to(239.)
    mark("boss")
    await sail(34.,true)
    mark("result")
    await roll(270)
    mark("end")
    print("PLAY done mode=",g.mode," sounds=",g.powder.bank.count," refused=",g.powder.bank.refused)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    g.powder.bank.hush()
    g.test=true
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit()
