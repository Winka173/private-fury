extends SceneTree
var game
func _initialize():call_deferred("play")
func play():
    game=load("res://sea.tscn").instantiate()
    game.test=true
    game.map_seed=351
    root.add_child(game)
    game.set_process(false)
    game.d.clear=80
    game.d.hull=5
    game.d.rank[5]=5
    game.d.quality=3
    game.apply_settings()
    for zone in [0,2]:
        game.start(zone*10+9)
        game.r.layout=""
        game.r.turn=0.
        game.r.scale=1.
        game.chart()
        game.render_map()
        game.r.start=true
        game.r.time=game.r.limit+1
        game.r.level=26
        game.r.lv=[5,3,3,0,0,1,0,1,1,0,1,0,1,0,0,0]
        game.r.boss=true
        game.r.next=game.r.time+300
        game.r.ambush=game.r.next
        game.r.spawn=game.r.next
        game.r.mini=true
        game.r.charge=100.
        game.grant("shield",14.)
        game.storm=.81 if zone else .0
        game.next_storm=game.r.time+3.5
        var boss=game.spawn(8,Vector2(10,0),true)
        for j in 3:
            var e=game.spawn(2,Vector2(5,-4+2*j))
            e.hp=52
            if j==1:e.magazine=game.r.time+8.
        game.arrive(boss)
        for frame in 285:
            if not game.reveal:
                game.steer=Vector2.from_angle(-.9+.037*(frame-86))*.48
                if frame==101:game.unleash(Vector2(4.5,-2.))
                if game.mode=="cards":game.choose(0)
                if game.mode=="branch":
                    game.r.branch[game.r.branch_id]=0
                    game.phase("play")
                if game.mode=="pact":game.phase("play")
            game._process(1./30.)
            await process_frame
    for a in game.sfx:a.stop()
    game.queue_free()
    await process_frame
    quit()

