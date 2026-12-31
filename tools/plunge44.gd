extends SceneTree
var g
var failures=0
func check(ok,label):
    if not ok:
        push_error(label)
        failures+=1
func _initialize():call_deferred("run")
func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    g.map_seed=362
    seed(362)
    g.d.sound=false
    g.d.quality=3
    g.d.clear=12
    g.d.hull=5
    g.d.intro=true
    g.apply_settings()
    g.start(5)
    g.r.start=true
    g.player.p=Vector2(-3.5,1.)
    g.player.dir=0.
    g.enemies.clear()
    g.r.loot.clear()
    g.r.sites.clear()
    g.r.boats.clear()
    g.zoom=1.61
    g.visuals(.0)
    if "probe" in OS.get_cmdline_user_args():
        for j in 281:
            g.clock+=1./60.
            g.r.time+=1./60.
            g.age_effects(1./60.)
            if j==0 or j==118:
                for x in [-5.,0.,5.]:
                    g.effect(g.player.p+Vector2(x,-4.5),"spout")
                    g.effects[-1].axis=Vector2.RIGHT
                    g.effects[-1].steep=.14 if x<0. else (.72 if x==0. else 1.41)
            if j==118:g.wildlife.rain=.95
            if j>=224 and j<=248 and j%4==0:
                g.effect(g.player.p+Vector2(3.+sin(j)*1.5,cos(j)*1.5),"spout")
                g.effects[-1].axis=Vector2.RIGHT
            g.visuals(1./60.)
            g.ui.queue_redraw()
            await process_frame
            if j in [3,7,13,20,26,34,45,55,65,85,96,144,168,244,258,269]:
                await RenderingServer.frame_post_draw
                root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../build/view44-8-%d.png"%j))
    if "only" in OS.get_cmdline_user_args():
        g.queue_free()
        await process_frame
        quit()
        return
    g.islands=[]
    g.player.p=Vector2.ZERO
    for rate in [30,60]:
        for distance in [4.,12.,18.]:
            g.shots.clear()
            g.effects.clear()
            g.fire(Vector2.ZERO,Vector2.DOWN,true,10.,-1,g.SHELL_SPEED,null,Vector2(0.,1.))
            var s=g.shots[0]
            g.battery.trajectory(g,s,1.1,.5,distance)
            check(absf(g.battery.altitude(s,distance)-.5)<.001,"chosen height")
            check(g.battery.altitude(s,s.start.distance_to(s.end_at))<.001,"ocean crossing")
            while g.shots:g.projectiles(1./rate)
            check(g.effects.size()==2 and g.effects[-1].kind=="spout" and g.effects[-1].p.distance_to(s.end_at)<.001,"one splash, no skim")
    g.islands=[[0.,4.,1.5,"village"]]
    g.fire(Vector2.ZERO,Vector2.DOWN,true,10.,-1,g.SHELL_SPEED,null,Vector2(0.,1.))
    g.battery.trajectory(g,g.shots[0],1.,.4,6.)
    g.projectiles(1.)
    check(g.effects[-1].get("surface",-1)==3,"cliff struck first")
    g.islands=[]
    var e=g.spawn(0,Vector2(0.,14.))
    e.model="scarlet"
    e.size=.94
    e.max=10000000
    e.hp=e.max
    e.dir=0.
    g.visuals(.01)
    var tall=0
    for dodge in [false,true]:
        for distance in [4.,8.,14.,17.5]:
            var count=0
            var shots=0
            for j in 30:
                e.p=Vector2(0.,distance)
                e.v=Vector2.ZERO
                g.effects.clear()
                g.battery.plan(g,e,35.,-1)
                shots+=1+g.r.battery.size()
                for k in 190:
                    g.r.time+=1./60.
                    g.battery.advance(g)
                    if dodge and k>=24:e.p.x+=4./60.
                    g.projectiles(1./60.)
                    if not g.shots and not g.r.battery:break
                for fx in g.effects:
                    if fx.kind=="spout":count+=1
                    if fx.get("surface",0) in [5,9]:tall+=1
            print("Range ",distance," dodge ",dodge," misses ",count," / ",shots)
            if distance==4.:check(count<shots*.08,"point blank")
            if distance>17.:check(count>0 and count<shots,"long range")
    print("Rigging contacts ",tall)
    check(tall>0,"real high shots")
    for a in g.sfx+g.score.tracks+g.powder.voices:a.stop()
    g.artillery.gust.stop()
    g.queue_free()
    await process_frame
    print("Plunge failures ",failures)
    quit(int(failures>0))

