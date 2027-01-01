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
    g.map_seed=int(env("MAP","902"))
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
    g.ui.signs.learned=int(env("LEARNED",str(0x1fff if env("QUIET","")=="" else 0xfffffff)))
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
    e.p=p+{"miner":Vector2(4.5,-7.),"whaler":Vector2(-3.4,-6.5),"mortar":Vector2(-2.6,-9.),"ray":Vector2(3.2,-3.4),"flyer":Vector2(3.8,-4.6),"croc":Vector2(3.9,-4.2),"volt":Vector2(3.6,-5.5),"breaker":Vector2(4.2,-3.4),"spitter":Vector2(3.9,-4.),"lantern":Vector2(3.8,-4.),"siren":Vector2(4.,-4.4),"eel":Vector2(3.8,-5.),"angler":Vector2(4.,-4.4),"comet":Vector2(3.8,-4.6),"owl":Vector2(3.6,-4.4),"chime":Vector2(3.8,-6.)}[kind]
    e.dir={"miner":3.1,"whaler":.6,"mortar":.3,"ray":2.4,"flyer":2.6,"croc":2.3,"volt":2.6,"breaker":-1.2,"spitter":2.,"lantern":2.6,"siren":2.,"eel":2.7,"angler":2.3,"comet":2.5,"owl":2.4,"chime":2.6}[kind]
    e.next=g.r.time+.35
    if env("AT","")!="":
        e.p=p+Vector2(float(env("AT","").get_slice(",",0)),float(env("AT","").get_slice(",",1)))
    if env("OLD","1")=="1":
        var old=g.deploy(int(env("ROLE","0")),p)
        old.approaching=false
        old.p=p+Vector2(-3.2 if not kind in ["whaler","mortar"] else 3.2,-2.4)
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
    if kind=="angler":
        e.state="show" if pose in ["near","wreck"] else "bait"
        e.since=g.r.time+(9. if pose in ["near","wreck"] else 0.)
    if kind=="breaker":
        e.flank=1.
        e.around=false
    for b in g.sea_detail.cargo:b.node.hide()
    g.sea_detail.cargo.clear()
    quiet=env("FIRE","")==""
    var wait={"near":.5,"attack":1.35,"hit":1.9,"wreck":.3,"cast":.1}[pose]
    if OS.get_environment("WAIT")!="":wait=float(OS.get_environment("WAIT"))
    var n=int(env("STRIP","0"))
    # Everyone is set down where the ship will be by then.
    if env("STILL","")=="":
        for o in g.enemies:o.p+=g.player.v*wait
    for i in int(wait*30.):
        if env("STEER","")!="":g.steer=Vector2.from_angle(float(env("STEER","")))
        if env("STEER","")=="bait":g.steer=g.player.p.direction_to(g.foes.bait(e))
        await frame()
    if pose=="cast":
        # Sail as a player would until the kind is PHASE (0 to 1) into its attack, with everything well in view.
        for i in 900:
            e.hp=e.max
            e.next=minf(e.next,g.r.time+1.2)
            # Nobody else joins in, and a shoal that was lost is replaced.
            g.r.calm=-99.
            g.r.next_wave=INF
            g.r.timer.erase("loop")
            g.r.trail.clear()
            for o in g.enemies.duplicate():
                if o.id!=e.id:g.enemies.erase(o)
            var gap=e.p-g.player.p
            var side=gap.normalized().orthogonal()
            if side.dot(Vector2.from_angle(g.player.dir))<0.:side=-side
            g.steer=Vector2(.05,-1.)
            if kind in ["ray","croc","breaker","spitter","lantern","siren"]:g.steer=(side+gap.normalized()*clampf((gap.length()-4.6)*.4,-.8,1.2)).normalized()
            if kind=="angler" and e.get("state","") in ["bait","snap"]:g.steer=g.player.p.direction_to(g.foes.bait(e))
            await frame()
            if casting(e,kind)>=float(env("PHASE",".6")) and absf(gap.x)<float(env("WIDE","6.5")) and gap.y>-10. and gap.y<3.5:break
        if kind in ["flyer","eel"]:
            for i in int(env("MORE","0")):await frame()
    if env("MINES","")!="":
        # The ship's own mines on the left, the enemy's on the right.
        for k in 2:
            g.r.mines.append([g.player.p+Vector2(-3.-1.8*k,-4.+2.2*k),g.r.time+9.,1.])
            g.foes.lay(g,{"p":g.player.p+Vector2(3.+1.8*k,-4.+2.2*k),"dir":0.,"size":0.})
            g.r.mines_laid[-1].born=g.r.time-3.
        g.enemies.clear()
        await frame()
    if env("SHAFT","")!="":
        # A harpoon at the ship right now, this many frames into its flight.
        e.lane_from=e.p
        e.lane_dir=e.p.direction_to(g.player.p).angle()
        g.r.timer.clear()
        g.foes.loose(g,e)
        for i in int(env("SHAFT","0")):await frame()
    if pose=="wreck":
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
# How far into its attack it is, below 0 if it is not attacking.
func casting(e,kind):
    var now=g.r.time
    var f=g.foes
    match kind:
        "miner":return g.r.get("mines_laid",[]).filter(func(m):return m.p.distance_to(g.player.p)<11.).size()/3.
        "whaler":return 1.-(e.aim_until-now)/f.AIM if e.get("aim_until",0.)>now else -1.
        "mortar":return 1.-(g.r.zones[0].end-now)/1.75 if g.r.zones.size()>2 else -1.
        "ray":return 1.-(e.spark_at-now)/f.CHARGE if e.has("spark_at") else -1.
        "flyer":return (now-e.aim_until+f.LEAP_AIM)/(e.leap_until-e.aim_until+f.LEAP_AIM) if e.get("leap_until",0.)>now else -1.
        "croc":return 1.-(e.bite_at-now)/f.BITE if e.has("bite_at") else -1.
        "volt":return maxf(-1.,(now-g.r.orbs[0].born)/1.5) if g.r.get("orbs",[]).size() else -1.
        "breaker":return g.r.get("floes",[]).filter(func(m):return m.p.distance_to(g.player.p)<9.).size()/5.
        "spitter":return 1.-(e.spit_at-now)/f.SPIT if e.has("spit_at") else -1.
        "lantern":return 1.-(e.sweep_until-now)/(f.WARM+f.SWEEP) if e.get("sweep_until",0.)>now else -1.
        "siren":return 1.-(e.song_at-now)/f.SONG if e.has("song_at") else -1.
        "eel":return 1.-(e.lane_until-now)/(e.lane_until-e.lane_go+f.COIL) if e.get("lane_until",0.)>now else -1.
        "angler":return (now-e.since)/f.SNAP if e.get("state","")=="snap" else (1.01 if e.get("state","")=="show" else -1.)
        "comet":return (now-e.loop.born)/f.LOOP if e.has("loop") else -1.
        "owl":return 1.-(e.stare_at+f.STARE-now)/(f.LIDS+f.STARE) if e.has("stare_at") else -1.
        "chime":return 1.-(e.toll_at-now)/f.TOLL if e.has("toll_at") else (1.+(now-e.tolled) if e.get("tolled",-9.)>now-1.5 else -1.)
    return -1.
func frame():
    if g.mode=="pause":g.phase("play")
    g.player.hp=maxf(g.player.hp,g.player.max*.6)
    if quiet:g.r.cool.fill(9.)
    g._process(1./30.)
    await process_frame
