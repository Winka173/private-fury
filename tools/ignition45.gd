extends SceneTree
var g
var failures=0

func _initialize():call_deferred("run")

func check(ok,label):
    if not ok:
        failures+=1
        push_error(label)

func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    g.map_seed=362
    root.add_child(g)
    g.set_process(false)
    g.d.sound=false
    g.d.intro=true
    g.d.hull=5
    g.start(5)
    g.r.start=true
    g.enemies.clear()
    g.islands=[]
    g.r.sites.clear()
    g.player.p=Vector2.ZERO
    g.player.dir=0.
    g.visuals(0.)
    var a=g.artillery
    var b=g.battery
    # No drifting seed or relaunch of the splinter fan during a secondary blast.
    var point=Vector3(3.,1.1,1.)
    for rate in [30,60]:
        var event={}
        var prev=point
        var seed_value=-1.
        var fragment_seed=-1.
        for frame in rate*4:
            var t=float(frame)/(rate*4)
            a.count=0
            a.detonations=0
            a.detonate(event,point+Vector3(t,.0,-t),1.87,t,1.3+t)
            var cloud=a.clouds.get_instance_transform(0).origin
            var data=a.clouds.get_instance_custom_data(0)
            if frame==0:seed_value=data.r
            check(a.detonations==1 and data.r==seed_value,"stable blast orientation")
            check(cloud.distance_to(prev)<4./rate,"continuous plume motion")
            if t<.84:
                check(a.impacts.get_instance_transform(0).origin.is_equal_approx(point),"fixed debris origin")
                var current=a.impacts.get_instance_custom_data(0).r
                if frame==0:
                    fragment_seed=current
                    print("Packed seed ",seed_value," normalized ",current)
                check(current==fragment_seed,"stable spark trajectories")
            prev=cloud
        a.count=0
        a.detonations=0
        a.detonate(event,point,1.87,1.,0.)
        check(a.count==0 and a.detonations==0,"expired volume")
    for d in [.6,1.,2.,4.,6.,8.,14.,18.]:
        var s={"v":Vector2.RIGHT*g.SHELL_SPEED,"start":Vector2.ZERO}
        b.trajectory(g,s,1.1,.6,d)
        check(absf(b.altitude(s,s.end_at.x))<.001,"sea crossing")
        check(absf(b.altitude(s,d)-.6)<.001,"impact height")
        if d<=6.:
            check(s.lift<.15 and b.salvo_lift(d)<.38,"flat close fire")
            for j in 21:
                var u=j/20.
                check(b.altitude(s,d*u)<=1.11,"no point blank lob")
        if d>=14.:check(s.lift>1.6,"distant arc retained")
        print("Distance ",d," above chord ",s.lift," salvo ",b.salvo_lift(d))
    var target=g.spawn(0,Vector2(0.,7.))
    target.model="scarlet"
    target.dir=0.
    for j in 40:
        g.r.time+=1.
        g.battery.plan(g,target,31.,-1)
        g.r.time+=.9
        g.battery.advance(g)
    check(g.shots.size()>=80 and g.shots.all(func(s):return not s.high_arc),"no close rigging lob")
    print("Close shots ",g.shots.size())
    for player in g.sfx+g.score.tracks+g.powder.voices:player.stop()
    g.artillery.gust.stop()
    g.queue_free()
    await process_frame
    print("Ignition QA failures ",failures)
    quit(int(failures>0))
