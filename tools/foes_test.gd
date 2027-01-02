extends SceneTree
const English=preload("res://fury/english.gd")
# The kinds of fury/foes.gd: where they appear, that every attack is marked first and can be dodged, that they sink
# like anyone else and pay the same, and what a step costs with many of them. One line: FOES failed=N.
const DT=1./30.
var g
var failed=0
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        failed+=1
        push_error("FAIL "+str(label))

func depart(stop,hull=5):
    g.home()
    g.dock.hull=hull
    g.dock.coral.selected=stop
    g.sail(false)
    g.steer=Vector2(0.,-1.)
    for i in 20:g.fight(DT)

# Open water, one enemy, nothing else to come.
func arena(stop,kind,at):
    depart(stop)
    g.enemies.clear()
    for key in ["zones","loot","sites"]:
        if g.r.has(key):g.r[key].clear()
    g.shots.clear()
    g.islands.clear()
    g.r.next_wave=INF
    g.r.prize_at=INF
    g.r.sea_at=INF
    g.r.stream_at=INF
    g.r.limit=INF
    g.r.calm=-1e9
    g.r.calls=[]
    g.r.calls_done=0
    g.r.call_index=99
    g.r.time=40.
    g.r.timer.clear()
    g.player.hp=g.player.max
    var e=g.foes.send(g,kind,g.player.p+at)
    e.approaching=false
    e.erase("ambush_until")
    e.p=g.player.p+at
    e.dir=(-at).angle()
    e.v=Vector2.ZERO
    e.next=g.r.time+.2
    return e

# Is this place inside something drawn on the water right now?
func marked(e,p):
    var f=g.foes
    var now=g.r.time
    for z in g.r.zones:
        if z.p.distance_to(p)<z.radius+.35:return true
    for row in [["mines_laid",f.MINE_REACH],["orbs",f.ORB_REACH],["floes",f.FLOE_REACH]]:
        for m in g.r.get(row[0],[]):
            if m.p.distance_to(p)<row[1]+.4:return true
    if maxf(e.get("aim_until",0.),e.get("leap_until",0.))>now or g.r.get("shafts",[]).size():
        var local=(p-e.get("lane_from",e.p)).rotated(-e.get("lane_dir",0.))
        if absf(local.y)<e.get("lane_half",f.LANE_HALF)+.35 and local.x>-1. and local.x<e.get("lane_span",f.LANE)+1.5:return true
    if e.has("gale_at"):
        var local=(p-e.lane_from).rotated(-e.lane_dir)
        if absf(local.y)<f.GALE_HALF+.35 and local.x>-1. and local.x<e.lane_span+1.5:return true
    if e.has("bite_at") and p.distance_to(e.bite_from)<f.BITE_REACH+.3:return true
    if e.has("spit_at") and p.distance_to(e.spot)>f.SPIT_IN-.3 and p.distance_to(e.spot)<f.SPIT_OUT+.3:return true
    if e.get("sweep_until",0.)>now:
        var local=(p-e.p).rotated(-f.beam(g.r,e))
        if local.x>-.5 and local.x<f.BEAM+.4 and absf(local.y)<f.BEAM_HALF+.5:return true
    if e.has("song_at") and p.distance_to(e.p)<f.TEETH+.3:return true
    if e.get("state","")=="snap" and p.distance_to(e.spot)<f.MAW+.3:return true
    if e.has("stare_at") and p.distance_to(e.spot)<f.SIGHT+.2:return true
    for s in g.r.get("sea",{}).get("rings",[]):
        if absf(p.distance_to(s.p)-g.kings.reach_of(s,now))<1.6 and not g.kings.in_gap(s,(p-s.p).angle()):return true
    return e.has("loop") and p.distance_to(e.loop.p)<f.HALO+.4

# Sails clear of whatever is marked, the way a captain who sees the marks would: picks the heading whose path is not
# where the marks say it will hurt. Only through the helm, and a third of a second late.
func dodge(e,goal):
    var f=g.foes
    var now=g.r.time
    var best=goal
    # Under the eyes of the owl the answer is an open hand.
    if e.has("stare_at") and e.spot.distance_to(g.player.p)<f.SIGHT+.8:return Vector2.ZERO
    var least=INF
    for turn in [0.,.5,-.5,1.,-1.,1.6,-1.6,2.4,-2.4,3.1]:
        var want=goal.angle()+turn
        var p=g.player.p
        var dir=g.player.dir
        var risk=absf(turn)*.1
        var balls=g.r.get("orbs",[]).map(func(o):return [o.p,o.dir,o.has("set")])
        for k in 30:
            dir=rotate_toward(dir,want,.1*1.35)
            p+=Vector2.from_angle(dir)*.1*maxf(4.6,g.player.v.length())
            var t=now+(k+1)*.1
            for z in g.r.zones:
                if absf(z.end-t)<.08:risk+=5.*(1.-smoothstep(z.radius,z.radius+1.3,z.p.distance_to(p)))
            for m in g.r.get("mines_laid",[]):
                if m.p.distance_to(p)<f.MINE_REACH+.7:risk+=4.
            for m in g.r.get("floes",[]):
                if m.p.distance_to(p)<f.FLOE_REACH+.7:risk+=4.
            for o in balls:
                if not o[2]:o[1]=rotate_toward(o[1],o[0].direction_to(p+Vector2.from_angle(dir)*1.9).angle(),f.ORB_TURN*.1)
                o[0]+=Vector2.from_angle(o[1])*f.ORB_PACE*.1
                if o[0].distance_to(p)<f.ORB_REACH+.6:risk+=2.
            if e.has("gale_at"):
                var local=(p-e.lane_from).rotated(-e.lane_dir)
                if t>e.gale_at-.1 and t<e.gale_at+f.GALE and absf(local.y)<f.GALE_HALF+.3 and local.x>-1. and local.x<e.lane_span+1.:risk+=.8
            elif e.get("aim_until",0.)>now or e.get("leap_until",0.)>now:
                var local=(p-e.lane_from).rotated(-e.lane_dir)
                if e.foe=="flyer":
                    if absf(local.y)<f.LEAP_HALF+.6 and absf(local.x-(t-e.aim_until)*f.LEAP_PACE)<3.2 and t>e.aim_until-.1:risk+=3.
                elif t>e.aim_until-.05 and t<e.aim_until+.7 and absf(local.y)<f.LANE_HALF+.6 and local.x>0. and local.x<f.LANE+1.:risk+=3.
            for s in g.r.get("sea",{}).get("rings",[]):
                if t>s.go and absf(p.distance_to(s.p)-g.kings.reach_of(s,t))<1.1 and not g.kings.in_gap(s,(p-s.p).angle()):risk+=3.
            if e.has("bite_at") and absf(e.bite_at-t)<.16:
                var local=(p-e.bite_from).rotated(-e.bite_dir)
                if local.length()<f.BITE_REACH+.6 and absf(local.angle())<f.BITE_WIDE+.2:risk+=3.
            if e.has("spit_at") and absf(e.spit_at-t)<.11:
                var away=p.distance_to(e.spot)
                if away>f.SPIT_IN-.4 and away<f.SPIT_OUT+.5:risk+=3.
            if e.get("sweep_until",0.)>t and t>e.sweep_go and not e.swept:
                var local=(p-e.p).rotated(-e.sweep_from-e.spin*f.BEAM_TURN*(t-e.sweep_go))
                if local.x>0. and local.x<f.BEAM+.4 and absf(local.y)<f.BEAM_HALF+.6:risk+=2.
            if e.has("song_at") and t<e.song_at+.1:
                p=p.move_toward(e.p,f.PULL*.1)
                if t>e.song_at-.1 and p.distance_to(e.p)<f.TEETH+.6:risk+=3.
                if k==29:risk+=maxf(0.,8.-p.distance_to(e.p))*.3
            if e.get("state","")=="bait" and f.bait(e).distance_to(p)<6.:risk+=.6
            if e.get("state","")=="snap" and absf(e.since+f.SNAP-t)<.11 and p.distance_to(e.spot)<f.MAW+.6:risk+=3.
            if e.has("loop"):
                var end=e.loop.born+f.LOOP
                if absf(end-t)<.11 or k==29 and end>t:
                    risk+=3.*(1.-smoothstep(f.HALO,f.HALO+2.,p.distance_to(e.loop.from+e.loop.v*(t-e.loop.born))))
        if risk<least:
            least=risk
            best=Vector2.from_angle(want)
    return best

# What a player does who does not look at the marks: holds the course against what comes from ahead, lies alongside and
# circles whatever wants to be shot at close range, as all other enemies reward, and picks up every crate.
const CIRCLED=["ray","croc","breaker","spitter","lantern","siren","owl","chime"]
func trial(stop,kind,at,seconds,dodging):
    var e=arena(stop,kind,at)
    var hits=0
    var blind=0
    var casts=0
    var warned=0.
    var late=[]
    var hp=g.player.hp
    for i in int(seconds/DT):
        e.hp=e.max
        g.r.cool.fill(9.)
        g.r.timer.erase("dodge")
        g.r.calm=-1e9
        g.r.next_wave=INF
        g.player.hp=g.player.max
        hp=g.player.hp
        var goal=Vector2.from_angle(-PI*.5)
        if kind in CIRCLED:
            var gap=e.p-g.player.p
            var side=gap.normalized().orthogonal()
            if side.dot(Vector2.from_angle(g.player.dir))<0.:side=-side
            goal=side+gap.normalized()*clampf((gap.length()-(3.2 if kind=="ray" else 4.6))*.4,-.8,1.2)
        elif kind=="angler" and not dodging and e.get("state","") in ["bait","snap"] and g.foes.bait(e).distance_to(g.player.p)<9.:goal=g.player.p.direction_to(g.foes.bait(e))
        if dodging:goal=dodge(e,goal)
        goal=goal.normalized()
        late.append(goal)
        g.steer=late[maxi(0,late.size()-10)]
        var before=g.player.p
        var was=marked(e,before)
        if e.get("wind_up",0.)>warned+.2:casts+=1
        warned=maxf(warned,e.get("wind_up",0.))
        var rubbed=e.get("hull_at",0.)
        g.fight(DT)
        if g.player.hp<hp:
            # A rub of hulls is not an attack of its own.
            if e.get("hull_at",0.)!=rubbed:continue
            if OS.get_environment("TRACE")!="":print("FOES hit ",kind," marked ",was," dodging ",dodging," t ",snappedf(g.r.time,.1)," gap ",e.p-g.player.p," dir ",g.player.dir," v ",g.player.v.length()," foes ",g.enemies.map(func(q):return q.get("foe",q.role))," shots ",g.shots.size()," zones ",g.r.zones.size()," lane ",[e.get("leap_until",0.)-g.r.time,e.get("leaping"),(before-e.get("lane_from",before)).rotated(-e.get("lane_dir",0.)),e.get("lane_span"),e.get("hull_at",0.)-g.r.time])
            hits+=1
            if not was:blind+=1
    return [hits,blind,casts+g.r.get("mine_count",0)+g.r.get("floe_count",0)]

func run():
    seed(41)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=41
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=g.Coral.STAGES
    for h in g.dock.tiers.size():
        g.dock.tiers[h]=3
        g.dock.levels[h]=60
    var foes=g.foes
    # --- where
    var first={}
    var shown=[]
    for stop in g.Coral.STAGES:
        g.r.zone=int(stop/10)
        g.r.stop=stop
        g.r.kind="story"
        var met={}
        g.enemies.clear()
        for wave in range(1,31):
            g.r.wave_index=wave
            var kind=foes.pick(g)
            if kind=="":continue
            if met.is_empty() and not first.has(kind):shown.append(kind)
            met[kind]=met.get(kind,0)+1
        for kind in met:
            if not first.has(kind):first[kind]=stop
            check(kind in g.Coral.FOES[int(stop/10)],[stop,kind])
        check(met.is_empty()==(stop<3),["stage",stop+1,met])
        if stop<10:check(met.values().reduce(func(a,b):return a+b,0)<=6,["first sea",stop+1,met])
    check(first=={"flyer":3,"croc":10,"miner":20,"volt":23,"whaler":30,"breaker":33,"mortar":40,"spitter":43,"lantern":50,"ray":60,"siren":63,"eel":70,"angler":74,"comet":80,"owl":90,"chime":92,"paper":100,"tin":102,"squid":110,"kite":112},first)
    check(shown.size()==foes.KINDS.size(),["a kind opens the stage that shows it first",shown])
    for zone in g.Coral.STAGES/10:check(first.values().any(func(s):return int(s/10)==zone),["a debut in sea",zone+1])
    for kind in foes.KINDS:
        check(g.models.make_mesh("titan_"+kind if foes.KIND[kind].hull=="" else "tier_"+foes.KIND[kind].hull)!=null,kind)
        check(g.ui.loc(foes.NAME[kind])==foes.NAME[kind],"vi")
        check(English.new().label(foes.NAME[kind])!=foes.NAME[kind],["English",kind])
        var lesson=g.ui.signs.LESSON[13+foes.KINDS.find(kind)]
        check(lesson[0]==kind and English.new().label(lesson[2])!=lesson[2],["lesson",kind])
    # --- a real stretch of a stage in each sea
    var census=[]
    var most=0
    var only=OS.get_environment("KIND").split(",",false)
    for stop in [1,4,10,14,20,24,30,35,40,45,50,60,66,70,76,80,88,90,93,98,100,103,108,110,113,118] if only.is_empty() else []:
        depart(stop)
        g.r.time=12.
        var kinds={}
        var ids={}
        for i in int(75./DT):
            g.steer=Vector2.from_angle(g.r.time*.35)
            g.player.hp=g.player.max
            g.fight(DT)
            g.r.fork=[]
            var big=0
            var mine=0
            for e in g.enemies:
                if not e.has("foe"):continue
                mine+=1
                big+=int(foes.KIND[e.foe].has("wide"))
                if not ids.has(e.id):
                    ids[e.id]=1
                    kinds[e.foe]=kinds.get(e.foe,0)+1
            most=maxi(most,mine)
            check(big<=1,["two wide attacks at once",stop+1])
        census.append("%d:%s"%[stop+1,kinds])
        check(kinds.is_empty()==(stop<3),["sail",stop+1,kinds])
        for kind in kinds:check(kind in g.Coral.FOES[int(stop/10)],[stop+1,kind])
    print("FOES met ",census," most at once ",most)
    check(most<=3,["crowd",most])
    # --- marks and dodging
    var spots=[Vector2(0,-8.),Vector2(5.,-5.),Vector2(-5.,-6.),Vector2(3.,-9.),Vector2(-2.,-7.),Vector2(4.,6.)]
    for kind in foes.KINDS:
        if only.size() and not kind in only:continue
        var held=0
        var laid=0
        var dodged=0
        var blind=0
        for at in spots+spots.map(func(q):return q.rotated(.5)*.9):
            if kind=="ray":at*=.7
            var a=trial(65,kind,at,22.,false)
            var b=trial(65,kind,at,22.,true)
            held+=a[0]
            laid+=a[2]
            dodged+=b[0]
            blind+=a[1]+b[1]
        print("FOES ",kind," hits when ignored ",held,", dodging ",dodged,", unmarked ",blind,", attacks ",laid)
        check(held>=10,kind+" is hardly a threat")
        check(blind==0,kind+" hits without a mark")
        check(dodged*3<=held,kind+" cannot be dodged")
    if only.size():
        g.free()
        quit()
        return
    # A mark always stands long enough, and a dead ray takes its ring along.
    var ray=arena(65,"ray",Vector2(0.,-3.))
    for i in 30:
        g.r.cool.fill(9.)
        g.fight(DT)
    check(g.r.zones.size()==1 and g.r.zones[0].get("owner")==ray.id,"ring")
    g.hit(ray,1e6)
    g.fight(DT)
    check(g.r.zones.is_empty(),"ring of a dead ray")
    # --- sinking
    for kind in foes.KINDS:
        var e=arena(65,kind,Vector2(4.5,0.))
        var gun=g.deploy(0,g.player.p+Vector2(30.,0.))
        check(e.max>=gun.max*.7 and e.max<=gun.max*1.6,[kind,e.max,gun.max])
        check(e.level==gun.level,"level")
        g.enemies.erase(gun)
        var gold=g.r.gold
        var kills=g.r.kills
        var t=0.
        while e.hp>0 and t<90.:
            t+=DT
            var gap=e.p-g.player.p
            var side=gap.normalized().orthogonal()
            if side.dot(Vector2.from_angle(g.player.dir))<0.:side=-side
            g.steer=(side+gap.normalized()*clampf((gap.length()-4.5)*.3,-.8,1.2)).normalized()
            g.player.hp=g.player.max
            g.fight(DT)
        check(e.hp<=0,kind+" does not sink")
        check(g.r.kills==kills+1,kind+" not counted")
        check(g.r.loot.any(func(x):return x.id==7 and x.plans>=1) or g.r.boxes>0,kind+" leaves no crate")
        print("FOES ",kind," hull ",e.max," (gun ship ",gun.max,") sunk in %.1f s"%t)
    # --- cost
    var cost=[]
    for batch in [-1,0,1]:
        var mix=batch>=0
        arena(65,"miner",Vector2(0,-9.))
        g.enemies.clear()
        for i in 8:
            var at=g.player.p+Vector2.from_angle(i*TAU/8.)*9.
            var e=foes.send(g,foes.KINDS[(i+batch*6)%14],at) if mix else g.deploy(0,at)
            e.approaching=false
            e.p=at
        # The middle step, so a busy computer does not decide the test.
        var spent=[]
        for i in 400:
            g.steer=Vector2.from_angle(i*.02)
            g.player.hp=g.player.max
            g.r.cool.fill(9.)
            var began=Time.get_ticks_usec()
            g.fight(DT)
            foes.draw(g)
            spent.append(Time.get_ticks_usec()-began)
            for e in g.enemies:e.hp=e.max
        spent.sort()
        cost.append(float(spent[spent.size()/2]))
    print("FOES step with 8 gun ships %.0f us, with 8 of these %.0f and %.0f us"%cost)
    check(maxf(cost[1],cost[2])<cost[0]*1.5+200.,cost)
    print("FOES failed=",failed)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]+g.ui.voices.values():a.stop()
    quit()
