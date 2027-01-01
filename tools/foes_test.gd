extends SceneTree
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

# Everything red on the water right now: [kind of mark, age].
func marked(e,p):
    for z in g.r.zones:
        if z.p.distance_to(p)<z.radius+.35:return true
    for m in g.r.get("mines_laid",[]):
        if m.p.distance_to(p)<g.foes.MINE_REACH+.3:return true
    if e.get("aim_until",0.)>g.r.time or g.r.get("shafts",[]).size():
        var local=(p-e.get("lane_from",e.p)).rotated(-e.get("lane_dir",0.))
        if absf(local.y)<g.foes.LANE_HALF+.1 and local.x>-1. and local.x<g.foes.LANE+1.5:return true
    return false

# Sails clear of whatever is marked, the way a captain who sees the marks would: picks the heading whose path is not
# where the shells, the harpoon or the mines will be. Only through the helm, and a third of a second late.
func dodge(e,goal):
    var best=goal
    var least=INF
    for turn in [0.,.5,-.5,1.,-1.,1.6,-1.6,2.4,-2.4]:
        var want=goal.angle()+turn
        var p=g.player.p
        var dir=g.player.dir
        var risk=absf(turn)*.1
        for k in 28:
            dir=rotate_toward(dir,want,.1*1.35)
            p+=Vector2.from_angle(dir)*.1*maxf(4.6,g.player.v.length())
            var t=g.r.time+(k+1)*.1
            for z in g.r.zones:
                if absf(z.end-t)<.08:risk+=5.*(1.-smoothstep(z.radius,z.radius+1.3,z.p.distance_to(p)))
            for m in g.r.get("mines_laid",[]):
                if m.p.distance_to(p)<g.foes.MINE_REACH+.7:risk+=4.
            if e.get("aim_until",0.)>g.r.time:
                var local=(p-e.lane_from).rotated(-e.lane_dir)
                if t>e.aim_until-.05 and t<e.aim_until+.65 and absf(local.y)<g.foes.LANE_HALF+.6 and local.x>0. and local.x<14.:risk+=3.
        if risk<least:
            least=risk
            best=Vector2.from_angle(want)
    return best

func trial(stop,kind,at,seconds,dodging):
    var e=arena(stop,kind,at)
    var hits=0
    var blind=0
    var rings=0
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
        if kind=="ray":
            # The ray punishes the circling that every other enemy rewards.
            var gap=e.p-g.player.p
            var side=gap.normalized().orthogonal()
            if side.dot(Vector2.from_angle(g.player.dir))<0.:side=-side
            goal=side+gap.normalized()*clampf((gap.length()-3.2)*.4,-.8,1.2)
        if dodging:goal=dodge(e,goal)
        goal=goal.normalized()
        late.append(goal)
        g.steer=late[maxi(0,late.size()-10)]
        var before=g.player.p
        var was=marked(e,before)
        for z in g.r.zones:
            if not z.has("counted"):
                z.counted=true
                rings+=1
        var rubbed=e.get("hull_at",0.)
        g.fight(DT)
        if g.player.hp<hp:
            # A rub of hulls is not an attack of its own.
            if e.get("hull_at",0.)!=rubbed:continue
            if OS.get_environment("TRACE")!="":print("FOES hit ",kind," marked ",was," dodging ",dodging," t ",snappedf(g.r.time,.1)," gap ",e.p-g.player.p," dir ",g.player.dir," v ",g.player.v.length()," foes ",g.enemies.map(func(q):return q.get("foe",q.role))," shots ",g.shots.size()," sites ",g.r.sites.size()," zones ",g.r.zones.size())
            hits+=1
            if not was:blind+=1
    return [hits,blind,g.r.get("mine_count",0)+g.r.get("shaft_count",0)+rings]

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
    g.dock.coral.cleared=90
    for h in g.dock.tiers.size():
        g.dock.tiers[h]=3
        g.dock.levels[h]=60
    var foes=g.foes
    # --- where
    var first={}
    for stop in 90:
        g.r.zone=int(stop/10)
        g.r.stop=stop
        g.r.kind="story"
        var met={}
        g.enemies.clear()
        for wave in range(1,31):
            g.r.wave_index=wave
            var kind=foes.pick(g)
            if kind!="":met[kind]=met.get(kind,0)+1
        for kind in met:
            if not first.has(kind):first[kind]=stop
            check(kind in g.Coral.FOES[int(stop/10)],[stop,kind])
        check(met.is_empty()==(stop<20),["stage",stop+1,met])
    check(first=={"miner":20,"whaler":30,"mortar":40,"ray":60},first)
    for kind in foes.KINDS:
        check(g.models.make_mesh("titan_ray" if kind=="ray" else "tier_"+foes.KIND[kind].hull)!=null,kind)
        check(g.ui.loc(foes.NAME[kind])==foes.NAME[kind],"vi")
    # --- a real stretch of a stage in each sea
    var census=[]
    for stop in [4,14,20,30,40,50,60,70,80,88]:
        depart(stop)
        g.r.time=12.
        var kinds={}
        var ids={}
        for i in int(75./DT):
            g.steer=Vector2.from_angle(g.r.time*.35)
            g.player.hp=g.player.max
            g.fight(DT)
            g.r.fork=[]
            for e in g.enemies:
                if e.has("foe") and not ids.has(e.id):
                    ids[e.id]=1
                    kinds[e.foe]=kinds.get(e.foe,0)+1
        census.append("%d:%s"%[stop+1,kinds])
        check(kinds.is_empty()==(stop<20),["sail",stop+1,kinds])
        for kind in kinds:check(kind in g.Coral.FOES[int(stop/10)],[stop+1,kind])
    print("FOES met ",census)
    # --- marks and dodging
    var spots=[Vector2(0,-8.),Vector2(5.,-5.),Vector2(-5.,-6.),Vector2(3.,-9.),Vector2(-2.,-7.),Vector2(4.,6.)]
    for kind in foes.KINDS:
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
        print("FOES ",kind," hits on a straight course ",held,", dodging ",dodged,", unmarked ",blind,", attacks ",laid)
        check(held>0,kind+" never hits")
        check(blind==0,kind+" hits without a mark")
        check(dodged*2<=held or kind=="miner" and dodged<held,kind+" cannot be dodged")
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
    for mix in [false,true]:
        arena(65,"miner",Vector2(0,-9.))
        g.enemies.clear()
        for i in 8:
            var at=g.player.p+Vector2.from_angle(i*TAU/8.)*9.
            var e=foes.send(g,foes.KINDS[i%4],at) if mix else g.deploy(0,at)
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
    print("FOES step with 8 gun ships %.0f us, with 8 new ones %.0f us"%cost)
    check(cost[1]<cost[0]*1.5+200.,cost)
    print("FOES failed=",failed)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]+g.ui.voices.values():a.stop()
    quit()
