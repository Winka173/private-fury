extends SceneTree
# One new enemy beside the player's ship and an old enemy, from the fight camera, at a chosen moment of its attack.
# KIND=ray STAGE=62 HULL=3 POSE=near|attack|hit|wreck TAG=name [EN=1] S/godot --resolution 720x1280 --path game --script ../tools/foes_sheet.gd
# writes tmp/foe_<tag>.png.  STRIP=12 writes that many frames of the kind alone to tmp/strip_<tag>_<i>.png.
var g
var quiet=false
func env(k,v):return OS.get_environment(k) if OS.get_environment(k)!="" else v
func _initialize():call_deferred("run")
func run():
    seed(int(env("SEED","5")))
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
    port.english=env("EN","")!=""
    var stop=int(env("STAGE","22"))-1
    port.coral.cleared=stop+1
    port.coral.selected=stop
    port.hull=int(env("HULL","3"))
    port.tiers[port.hull]=3
    port.levels[port.hull]=mini(60,stop+1)
    g.home()
    g.test=false
    g.sail(false)
    for i in 900:
        if not g.primer.active:break
        await process_frame
    g.ui.signs.learned=int(env("LEARNED",str(0x1fff)))
    g.steer=Vector2(.2,-1.)
    for i in 90:await frame()
    # Clear water: only the three ships of the picture.
    g.enemies.clear()
    g.r.zones.clear()
    g.r.loot.clear()
    g.r.next_wave=INF
    g.r.stream_at=INF
    g.r.sea_at=INF
    g.r.prize_at=INF
    g.r.calm=-99.
    g.r.time=maxf(g.r.time,20.)
    var kind=env("KIND","miner")
    var p=g.player.p
    var e=g.foes.send(g,kind,p)
    e.approaching=false
    e.erase("surfaced_at")
    e.erase("ambush_until")
    e.p=p+{"miner":Vector2(4.5,-7.),"whaler":Vector2(-3.4,-6.5),"mortar":Vector2(-2.6,-9.),"ray":Vector2(3.2,-3.4)}[kind]
    e.dir={"miner":3.1,"whaler":.6,"mortar":.3,"ray":2.4}[kind]
    e.next=g.r.time+.35
    if env("AT","")!="":
        e.p=p+Vector2(float(env("AT","").get_slice(",",0)),float(env("AT","").get_slice(",",1)))
    if env("OLD","1")=="1":
        var old=g.deploy(int(env("ROLE","0")),p)
        old.approaching=false
        old.p=p+Vector2(-3.2 if kind in ["miner","ray"] else 3.2,-2.4)
        old.dir=-1.1
        old.reload=99.
    var pose=env("POSE","near")
    if env("PAIR","")!="":
        var two=g.foes.send(g,env("PAIR",""),p)
        two.approaching=false
        two.erase("surfaced_at")
        two.p=p+Vector2(3.2,5.)
        two.dir=.2
        two.next=INF
    if pose=="near":e.next=INF
    for b in g.sea_detail.cargo:b.node.hide()
    g.sea_detail.cargo.clear()
    quiet=env("FIRE","")==""
    var wait={"near":.5,"attack":1.35,"hit":1.9,"wreck":.3}[pose]
    if OS.get_environment("WAIT")!="":wait=float(OS.get_environment("WAIT"))
    var n=int(env("STRIP","0"))
    # Everyone is set down where the ship will be by then.
    for o in g.enemies:o.p+=g.player.v*wait
    for i in int(wait*30.):await frame()
    if env("SHAFT","")!="":
        # A harpoon at the ship right now, this many frames into its flight.
        e.lane_from=e.p
        e.lane_dir=e.p.direction_to(g.player.p).angle()
        g.r.timer.clear()
        g.foes.loose(g,e)
        for i in int(env("SHAFT","0")):await frame()
    if pose=="wreck":
        var at=e.p
        g.hit(e,9999.)
        for i in int(float(env("AFTER",".8"))*30.):await frame()
    for i in maxi(1,n):
        await RenderingServer.frame_post_draw
        var shot=root.get_texture().get_image()
        if n:
            var at=g.project(e.p,.4)*(float(shot.get_width())/g.ui.bounds.x)
            shot=shot.get_region(Rect2i(Vector2i(at)-Vector2i(150,130),Vector2i(300,260)))
        shot.save_png(ProjectSettings.globalize_path("res://../tmp/"+("strip_%s_%02d.png"%[env("TAG","x"),i] if n else "foe_%s.png"%env("TAG","x"))))
        for k in int(env("STEP","2")):await frame()
    print("FOE ",kind," ",pose," hp ",e.hp,"/",e.max," level ",e.level," zones ",g.r.zones.size()," mines ",g.r.get("mines_laid",[]).size()," shafts ",g.r.get("shafts",[]).size()," at ",e.p-g.player.p)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]+g.ui.voices.values():a.stop()
    quit()
func frame():
    if g.mode=="pause":g.phase("play")
    g.player.hp=maxf(g.player.hp,g.player.max*.6)
    if quiet:g.r.cool.fill(9.)
    g._process(1./30.)
    await process_frame
