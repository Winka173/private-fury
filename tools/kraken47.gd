extends SceneTree
var g
var failures=0
func check(ok,why):
    if not ok:
        failures+=1
        push_error(why)
func _initialize():call_deferred("run")
func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    g.map_seed=475
    root.add_child(g)
    g.set_process(false)
    g.d.clear=80
    g.d.intro=true
    g.d.hull=2
    var music={}
    for zone in 8:
        g.start(zone*10+9)
        g.r.boss=true
        g.score.update(g,.1)
        check(g.score.theme==zone,"boss cue")
        music[g.score.tracks[2].stream]=true
    check(music.size()==8,"eight distinct scores")
    for q in [0,3]:
        g.d.quality=q
        g.apply_settings()
        g.start(29)
        g.r.start=true
        g.r.time=38.
        g.r.boss=true
        g.enemies.clear()
        var k=g.spawn(8,g.player.p+Vector2(8,0),true)
        g.arrive(k)
        var time=g.r.time
        g._process(.08)
        check(g.r.time==time and g.abyss.entry.arms.size()==8,"entry")
        g.close_arrival()
        var view=g.views[k.id]
        var body=view.deep
        check(body.arms.size()==8 and body.shadow.visible,"live rig")
        var last=[]
        var activity=[]
        for i in 8:
            last.append(Vector3.ZERO)
            activity.append(0.)
        var worst=.0
        for j in 90:
            g.abyss.pose(g,body,j/30.,j/30.-1.,2,0.)
            for i in 8:
                var points=body.arms[i].material_override.get_shader_parameter("spine")
                for t in 24:
                    worst=maxf(worst,absf(points[t].distance_to(points[t+1])-g.abyss.LENGTH[i]/24.))
                if j:activity[i]+=last[i].distance_to(points[24])
                last[i]=points[24]
        print("Arm travel ",activity," segment error ",worst)
        check(worst<.0001 and activity.min()>1.,"flexible constant length")
        k.stage=3
        g.boss_move(k,Vector2.LEFT)
        g.visuals(.016)
        g.r.time+=1.04
        g.visuals(.016)
        check(g.abyss.strikes.size()==6,"six strikes at phase four")
        var s=g.abyss.strikes[0]
        var chain=s.arm.material_override.get_shader_parameter("spine")
        check(chain[23].y>2.,"raised before strike")
        g.r.time=s.end
        g.visuals(.016)
        chain=s.arm.material_override.get_shader_parameter("spine")
        var pt=s.arm.to_global(chain[18])
        check(Vector2(pt.x,pt.z).distance_to(s.p)<.4 and absf(pt.y)<.38,"impact timing")
        g.player["port_3_1"]=g.r.time
        g.visuals(.016)
        check(g.views[g.player.id].crew_jobs[1].job=="load","assigned loader")
        g.player.impact_at=g.r.time
        g.visuals(.016)
        check(g.views[g.player.id].crew_jobs[1].job=="brace","brace overrides load")
        await process_frame
        g.r.time+=4.
        g.projectiles(.016)
        g.visuals(.016)
        check(g.abyss.strikes.is_empty(),"withdrawal")
        k.budget_time=g.r.time+2.
        k.budget=k.max*3.
        g.hit(k,k.max+1)
        g.enemies=g.enemies.filter(func(e):return e.hp>0)
        check(g.abyss.lost.size()>=1 and not g.views.has(k.id),"sink")
        g.clock+=4.15
        g.visuals(.01)
        check(g.abyss.lost.is_empty(),"release all sunk arms")
        g.home()
        await process_frame
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.33).timeout
    g.queue_free()
    await process_frame
    print("Kraken QA failures ",failures)
    quit(failures)
