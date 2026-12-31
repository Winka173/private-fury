extends SceneTree
var g
func _initialize():call_deferred("run")
func shot(label):
    if not g.reveal:g.visuals(.017)
    g.ui.queue_redraw()
    for i in 3:await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../build/"+label+".png"))
func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    g.map_seed=351
    root.add_child(g)
    g.set_process(false)
    g.ui.cover=true
    await shot("title3")
    g.ui.cover=false
    await shot("tutorial2")
    g.r.level=2
    g.rng.seed=401
    g.draw_cards()
    await shot("cards2")
    g.home()
    await shot("first2")
    g.d.clear=30
    g.d.rank=[2,3,2,2,2,5,3,4,1]
    g.d.hull=5
    g.d.gold=4270
    g.d.gem=85
    g.d.build.fill(3)
    g.d.build[0]=5
    g.d.crew={0:3,6:2,1:1,5:2}
    g.d.team=[0,6,1,5]
    g.book.forge(5)
    g.home()
    await shot("port2")
    g.tides.pier_time=44.
    await shot("dusk31")
    g.tides.pier_time=77.
    await shot("pier31")
    g.tides.pier_time=0.
    for i in 8:
        g.port_action("tab",i)
        await shot("menu"+str(i))
    g.port_action("tab",2)
    g.index=2
    g.port_action("place",0)
    g.port_action("ward",1)
    g.port_action("move",g.home_center)
    g.port_action("decorate",4)
    g.port_action("move",g.home_center+Vector2(2.7,.3))
    await shot("outpost")
    g.port_action("tab",6)
    g.port_action("sub",2)
    g.port_action("chapter_page",1)
    await shot("recipes")
    g.start(29)
    g.r.layout=""
    g.r.turn=0.
    g.r.scale=1.
    g.chart()
    g.render_map()
    g.r.lv=[4,3,4,3,3,4,4,5,1,0,1,0,1,1,0,0]
    g.r.start=true
    g.r.time=601
    g.r.level=29
    g.r.kills=317
    g.r.gold=984
    g.r.bank=3
    g.r.boss=true
    g.storm=.75
    var boss=g.spawn(8,Vector2(10,1),true)
    g.r.spawn=700
    g.r.reload.fill(1.4)
    g.r.next=800
    g.r.mini=true
    for i in 9:g._process(.05)
    g.danger(Vector2(-5,4),2.5,1.,38)
    g.fire(Vector2(2,1),Vector2.RIGHT,true,25)
    g.boss_telegraph(boss,Vector2.LEFT)
    g.remaining=0
    g.signal_wave(g.player.p,7.,"9efafa")
    g.r.signals[-1][3]-=.28
    g.arrive(boss)
    g.animate_arrival(.96)
    await shot("arrival3")
    g.animate_arrival(.55)
    await shot("arrival4")
    g.close_arrival()
    await shot("kraken2")
    g.r.trail=[]
    for j in 29:
        g.r.trail.append([g.player.p+Vector2((j-29)*.31,3.*sin(j*.113)),g.r.time+j*.16])
    g.player.v=Vector2(5.,-2.)
    await shot("foam31")
    g.r.charge=100.
    g.unleash(boss.p)
    g.r.time+=.56
    g.bombard(0.)
    g.effect(boss.p+Vector2(1,-.7),"wreck")
    g.effects[-1].t=.21
    await shot("barrage3")
    g.phase("pause")
    await shot("pause21")
    g.r.branch_id=1
    g.phase("branch")
    await shot("branch")
    g.finish(true)
    g.finale=0.
    await shot("victory2")
    g.d.clear=80
    g.start(12)
    g.r.time=68.
    g.r.start=true
    g.r.ambush=64.
    g.schedule()
    var cargo=null
    for e in g.enemies:
        if e.has("bullion"):cargo=e
    cargo.p=g.player.p+Vector2(6.,-2.)
    await shot("gold31")
    g.hit(cargo,999999)
    g.enemies.erase(cargo)
    g.effects.clear()
    g.remaining=0.
    g.visuals(.91)
    await shot("wreck31")
    for j in 80:
        g.r.time+=1.5
        g.player.p=g.constrain(Vector2(16.*sin(.117*j),18.*sin(.159*j)),1.)
        g.sample_track()
        if j%4==2:
            var enemy=g.spawn(2,g.player.p+Vector2(1.,2.))
            g.hit(enemy,999999)
            g.enemies.erase(enemy)
    g.finish(false)
    g.home()
    g.port_action("tab",6)
    g.port_action("sub",1)
    await shot("map31")
    for zone in 8:
        g.start(zone*10+9)
        var rival=g.spawn(8,Vector2(9,-1),true)
        g.arrive(rival)
        g.animate_arrival(1.18)
        await shot("intro"+str(zone))
        g.close_arrival()
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.35).timeout
    g.queue_free()
    await process_frame
    quit()

