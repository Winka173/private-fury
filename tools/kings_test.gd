extends SceneTree
# Every king: reaches each act, can be beaten, and no attack is unavoidable.
# "fair" runs the dodge proof only, "fight" the duels only. ZONE=n for one king.
const STEP=.05
const REACT=.35
var g
var failed=0
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        failed+=1
        push_error("FAIL "+str(label))

func set_out(zone):
    g.home()
    g.dock.hull=[0,1,2,3,4,10,7,15,17,16,18,15,15,15,15,15][zone]
    g.dock.tiers[g.dock.hull]=mini(5,1+int(zone/1.7))
    # The ship meets the ruler at the level of his stage, or at the cap its tier allows.
    g.dock.levels[g.dock.hull]=mini(g.dock.level_cap(g.dock.hull),g.Coral.lair(zone)+1)
    g.sail(true,g.Coral.lair(zone))
    g.r.start=true
    g.r.time=239.
    g.r.prize_at=INF
    g.r.next_wave=INF
    g.enemies.clear()

# One attack from a standing table: king at a distance, ship on some heading.
func stage(e,act,name_of,heading,gap):
    g.shots.clear()
    g.effects.clear()
    g.r.zones.clear()
    g.r.erase("sea")
    g.r.erase("beacon")
    g.r.erase("way_out")
    g.r.timer.clear()
    g.r.extra_vortex=null
    g.enemies.assign([e])
    e.merge({"p":g.player.p+Vector2(gap,0),"dir":PI,"v":Vector2.ZERO,"yaw":0.,"rush":0.,"ice":0.,"sunk":0.,"fade":0.,"hp":e.max,"parts":e.full.duplicate(),"stage":0},true)
    for key in ["shock_at","aim_at","open_until","drag_until","still_until","hull_at","fend","king"]:e.erase(key)
    g.kings.enter(g,e)
    e.king.act=act
    g.player.hp=g.player.max
    g.player.dir=heading
    g.player.yaw=0.
    g.player.v=Vector2.from_angle(heading)*5.
    g.steer=screen(heading)
    g.rng.seed=int(heading*1000.)+act*77+int(gap)
    if name_of!="":g.kings.perform(g,e,name_of,Vector2.LEFT)
    # Judge this attack alone, not the one after it.
    e.king.next=INF

func screen(angle):
    var v=Vector2.from_angle(angle)
    return Vector2(v.x,v.y*sin(deg_to_rad(g.PITCH))).normalized()

func survives(e,act,name_of,heading,gap,choice):
    g.player.p=Vector2(500,500)
    stage(e,act,name_of,heading,gap)
    var began=g.r.time
    var span=6.4 if name_of in ["twin_tides","abyss","breach","swoop","vanish"] else 5.4
    var i=0
    while g.r.time<began+span:
        var since=g.r.time-began
        # A plain human plan: hold the course, answer once, answer once more later.
        g.steer=screen(heading if since<REACT else (choice[0] if since<choice[2] else choice[1]))
        if choice.size()>3 and since>choice[2]:g.steer=screen(choice[1]+(since-choice[2])*choice[3])
        g.fight(STEP)
        i+=1
        e.king.next=INF
        if e.king.has("left"):pass
        if g.player.hp<g.player.max:
            return false
        if g.mode!="play":return false
    return true

func fairness(zones):
    for z in zones:
        set_out(z)
        g.islands.clear()
        var e=g.spawn(8,g.player.p+Vector2(8,0),true)
        e.full=e.parts.duplicate()
        g.r.boss=true
        g.met_boss=e.id
        var list={}
        for act in g.kings.SCRIPT_OF[z].size():
            for a in g.kings.SCRIPT_OF[z][act]:list[[a[0],act+1]]=true
        list[["volley",3]]=true
        # The Kraken is ten metres across and fills the water ahead: bow on, only the far start is his attack.
        var wide=z==2
        var starts={}
        for key in list:
            var bad=[]
            var tries=0
            for near_gap in [6.5,11.]:
                for h in 6:
                    var heading=h*TAU/6.+.2
                    # Bow on and close you ram him, whatever he does. That is not his attack.
                    # A ship needs about two seconds to come about, so bow on starts further out.
                    var gap=(9. if near_gap<9. and not wide else near_gap+3.5+(4.5 if near_gap<9. else 0.)) if absf(angle_difference(heading,0.))<.6 else near_gap
                    # The near marks were set for a ruler of size 1.08. A longer hull pushes them out by its extra length.
                    if gap<10.:gap+=3.1*(e.size-1.08)
                    var won=false
                    # Constant turns first, then two-part answers.
                    var plans=[]
                    # Since turning hard no longer makes a ship untouchable, a start from which she runs into him although he does
                    # nothing at all says nothing about his attack: such a start moves out until a quiet king can be sailed clear of.
                    for c in 12:plans.append([c*TAU/12.,c*TAU/12.,9.])
                    for c in 12:
                        for d in [1.6,2.6]:
                            for t in [1.57,-1.57,PI]:plans.append([c*TAU/12.,c*TAU/12.+t,d])
                    var spot=[near_gap,h]
                    if not starts.has(spot):
                        while gap<20. and not plans.any(func(plan):return survives(e,1,"",heading,gap,plan)):gap+=.5
                        # Bow on she covers ten metres while she comes about, and nothing shields her on the way any more.
                        starts[spot]=gap+(2.5 if absf(angle_difference(heading,0.))<.6 else 0.)
                    gap=starts[spot]
                    for plan in plans:
                        tries+=1
                        if survives(e,key[1],key[0],heading,gap,plan):
                            won=true
                            break
                    if not won:bad.append([gap,snappedf(heading,.1)])
            check(bad.is_empty(),"king %d %s act %d cannot be dodged from %s"%[z,key[0],key[1],bad])
            if "log" in OS.get_cmdline_user_args() or not bad.is_empty():print("FAIR starts ",starts.values()," king %d act %d %-13s dodged %d/12 · %.1f answers tried each"%[z,key[1],key[0],12-bad.size(),tries/12.])

# A helmsman who looks 1.6 s ahead and leaves whatever is drawn on the water.
func threat(p,t,e):
    var bad=0.
    var r=g.r
    for z in r.zones:
        if absf(z.end-t)<.14 and p.distance_to(z.p)<z.radius+.5:bad+=10.
        elif z.end>t and z.end<t+1.2 and p.distance_to(z.p)<z.radius+.5:bad+=.7
    if r.has("sea"):
        for s in r.sea.lanes:
            var q=(p-s.p).rotated(-s.dir)
            var hit=q.length()<s.span and absf(q.angle())<s.wide+.08 if s.has("wide") else q.x>-.5 and q.x<s.span+.5 and absf(q.y)<s.half+.5
            if hit and absf(s.end-t)<.14:bad+=10.
            elif hit and s.end>t and s.end<t+1.2:bad+=.7
        for s in r.sea.rings:
            if t<s.go:continue
            if absf(p.distance_to(s.p)-g.kings.reach_of(s,t))<.8 and not g.kings.in_gap(s,(p-s.p).angle()):bad+=8.
        for s in r.sea.walls:
            var q=(p-g.kings.wall_at(s,t)).rotated(-s.dir)
            if absf(q.y-s.gap)>s.open-.3 and q.x<8. and q.x>-1.:bad+=1.2 if absf(q.x)>.9 or t<s.go else 10.
        for f in r.sea.fields:
            if f.kind in ["fire","floe"] and p.distance_to(f.p)<f.radius+.4:bad+=3.
    if r.has("beam") and t<r.beam.until and p.distance_to(r.beam.p)<4.:bad+=3.
    bad+=preload("res://../tools/chart_eye.gd").peril(g,p,t)
    for e2 in g.enemies:
        if e2.has("shock_at") or e2.rush>0.:
            var axis=Vector2.from_angle(e2.strike_dir if e2.has("strike_dir") else e2.dir)
            var q=(p-e2.p).rotated(-axis.angle())
            if q.x>-1. and q.x<13. and absf(q.y)<e2.size*2.3+1.4:bad+=5.
        if e2.get("aim_at",0.)>r.time and absf(angle_difference(e2.aim_dir,(p-e2.p).angle()))<e2.aim_wide+.12 and p.distance_to(e2.p)<12.:bad+=2.
        if p.distance_to(e2.p)<e2.size*2.3+2.:bad+=4.
    for shot in g.shots:
        if not shot.good and p.distance_to(shot.p+shot.v*(t-r.time))<1.5:bad+=5.
    return bad

func helm(e,side):
    var best=g.player.dir
    var low=INF
    var away=(g.player.p-e.p)
    var ring_way=away.orthogonal().normalized()*side
    var want=(ring_way+away.normalized()*(1. if away.length()<6.4 else (-.9 if away.length()>8.4 else 0.))).angle()
    for k in 12:
        var goal=want+k*TAU/12.
        var p=g.player.p
        var a=g.player.dir
        var cost=absf(angle_difference(goal,want))*.55
        # A bottle that tips: the bow belongs to the coming crest.
        if g.r.has("tilt") and not g.r.tilt.seen.has(0) and g.r.tilt.hit-g.r.time<1.9:cost+=maxf(0.,absf(angle_difference(goal,g.r.tilt.dir+PI))-.7)*9.
        for j in 9:
            a=rotate_toward(a,goal,2.3*.18)
            p+=Vector2.from_angle(a)*5.4*.18
            cost+=threat(p,g.r.time+(j+1)*.18,e)
        if cost<low:
            low=cost
            best=goal
    return best

func duel(z):
    set_out(z)
    for i in 100:
        if g.r.boss:break
        g.steer=Vector2.UP
        g.fight(STEP)
    var acts={}
    var seen={}
    var opened=0
    var began=g.r.time
    var low=1.
    var beat=0
    for i in int(260./STEP):
        var king=null
        for e in g.enemies:
            if e.boss and e.hp>0:king=e
        if king and king.has("king"):
            acts[king.king.act]=true
            for key in king.king.get("seen",{}):seen[key]=true
            opened=g.r.get("openings",0)
            if beat%4==0:g.steer=screen(helm(king,1. if int(g.r.time/17.)%2 else -1.))
        beat+=1
        if g.can_salvo():g.unleash()
        g.clock+=STEP
        g.fight(STEP)
        g.age_effects(STEP)
        low=minf(low,g.player.hp/float(g.player.max))
        if g.mode!="play":break
    check(g.mode=="result" and g.r.won,"king %d not beaten, hp %d"%[z,g.player.hp])
    check(acts.has(2) and acts.has(3) and acts.has(1),"king %d acts %s"%[z,acts.keys()])
    var all={}
    for act in g.kings.SCRIPT_OF[z]:
        for a in act:all[a[0]]=true
    print("DUEL king %d %s in %3.0f s · acts %s · attacks %d of %d · openings %d · lowest hull %d%%"%[z,"won " if g.r.won else "LOST",g.r.time-began,acts.keys(),seen.size(),all.size(),opened,roundi(low*100)])

func run():
    seed(5)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=77
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=g.Coral.STAGES
    g.dock.grade.fill(2)
    var args=OS.get_cmdline_user_args()
    var zones=range(g.Coral.KINGS) if OS.get_environment("ZONE")=="" else [int(OS.get_environment("ZONE"))]
    if not "fight" in args:fairness(zones)
    if "log" in args:print("FAILED so far ",failed)
    if not "fair" in args:
        for z in zones:duel(z)
    print("KINGS failed ",failed)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit(int(failed>0))
