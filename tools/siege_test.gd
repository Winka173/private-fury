extends SceneTree
# The two campaigns: the royal hunt (fury/hunt.gd) and the siege (fury/siege.gd).
# "log" prints a line for every fight. "only=hunt" or "only=siege" runs one half.
const STEP=.05
var g
var failed=0
var words=[]
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        failed+=1
        push_error("FAIL "+str(label))
func note(s):
    if "log" in words:print("NOTE ",s)

func port_at(cleared,hull,tier,level):
    g.home()
    var port=g.dock
    port.coral.cleared=cleared
    port.records.fill(1)
    port.hull=hull
    port.tiers[hull]=tier
    port.levels[hull]=mini(port.level_cap(hull),level)
    var rank=clampi(int((cleared+4)/22),0,3)
    port.grade.fill(rank)
    port.kits[hull]=[0,1,mini(4,int(cleared/15))]
    return port

func screen(angle):
    var v=Vector2.from_angle(angle)
    return Vector2(v.x,v.y*sin(deg_to_rad(g.PITCH))).normalized()

# What is known to hurt at a place and a time, read off the marks on the water.
func threat(p,t):
    var r=g.r
    var bad=0.
    for z in r.zones:
        var near=p.distance_to(z.p)<z.radius+.7
        if near and absf(z.end-t)<.16:bad+=10.
        elif near and z.end>t and z.end<t+1.2:bad+=.7
    if r.has("sea"):
        for s in r.sea.lanes:
            var q=(p-s.p).rotated(-s.dir)
            var hit=q.length()<s.span and absf(q.angle())<s.wide+.07 if s.has("wide") else q.x>-.5 and q.x<s.span+.5 and absf(q.y)<s.half+.6
            if hit and absf(s.end-t)<.16:bad+=10.
            elif hit and s.end>t and s.end<t+1.2:bad+=.7
        for s in r.sea.rings:
            if t>=s.go and absf(p.distance_to(s.p)-g.kings.reach_of(s,t))<.9 and not g.kings.in_gap(s,(p-s.p).angle()):bad+=8.
        for s in r.sea.walls:
            var q=(p-g.kings.wall_at(s,t)).rotated(-s.dir)
            if absf(q.y-s.gap)>s.open-.3 and q.x<8. and q.x>-1.:bad+=1.2 if absf(q.x)>.9 or t<s.go else 10.
        for f in r.sea.fields:
            if f.kind in ["fire","floe"] and p.distance_to(f.p)<f.radius+.5:bad+=3.
    if r.has("siege"):
        for k in r.siege.rollers:
            var at=g.siege.here(Vector2(0.,.2))+Vector2.from_angle(k.dir)*(k.far+maxf(0.,t-maxf(k.go,r.time))*g.siege.KEG_SPEED)
            if p.distance_to(at)<2.3:bad+=8.
        var c=r.siege.chain
        if not c.is_empty() and t>c.up and t<c.until:
            var q=(p-c.p).rotated(-c.dir)
            if q.x>0. and q.x<c.span and absf(q.y)<1.3:bad+=5.
    for m in r.get("mines_laid",[]):
        if p.distance_to(m.p)<2.2:bad+=5.
    for e in g.enemies:
        if e.has("fort"):continue
        if e.has("shock_at") or e.rush>0.:
            var q=(p-e.p).rotated(-(e.strike_dir if e.has("strike_dir") else e.dir))
            if q.x>-1. and q.x<13. and absf(q.y)<e.size*2.3+1.4:bad+=5.
        if e.get("aim_at",0.)>r.time and absf(angle_difference(e.aim_dir,(p-e.p).angle()))<e.aim_wide+.12 and p.distance_to(e.p)<12.:bad+=2.
        if e.get("aim_until",0.)>r.time:
            var q=(p-e.p).rotated(-e.lane_dir)
            if q.x>0. and q.x<14. and absf(q.y)<1.8:bad+=3.
        if p.distance_to(e.p)<e.size*2.3+2.:bad+=4.
    for shot in g.shots:
        if not shot.good and p.distance_to(shot.p+shot.v*(t-r.time))<1.5:bad+=5.
    return bad

func helm(side):
    var me=g.player.p
    var want=0.
    if g.r.has("siege"):
        # To and fro along the front, a broadside to the wall.
        var x=me.x-g.siege.AT.x
        var z=me.y-g.siege.AT.y
        var goal=g.siege.PARTS[mini(g.r.siege.at,6)].p.x*.75
        want=(Vector2(side,0.)+Vector2(0.,clampf((8.5-z)*.16,-.7,.7))).angle()
    else:
        var king=null
        for e in g.enemies:
            if e.boss and e.hp>0:king=e
        if king==null:
            want=g.player.dir+.02
            for box in g.r.loot:
                if box.p.distance_to(me)<14.:want=me.direction_to(box.p).angle()
        else:
            var away=me-king.p
            var hold=7. if not king.model.begins_with("beast") else 7.4
            want=(away.orthogonal().normalized()*side+away.normalized()*(1. if away.length()<hold-1. else (-.9 if away.length()>hold+1. else 0.))).angle()
    var best=want
    var low=INF
    for k in 12:
        var goal=want+k*TAU/12.
        var p=me
        var a=g.player.dir
        var cost=absf(angle_difference(goal,want))*.55
        for j in 9:
            a=rotate_toward(a,goal,2.3*.18)
            p+=Vector2.from_angle(a)*5.4*.18
            if g.constrain(p,1.2).distance_to(p)>.1:cost+=1.5
            cost+=threat(p,g.r.time+(j+1)*.18)
        if cost<low:
            low=cost
            best=goal
    return best

var side=1.
var beat=0
func sail_step():
    if g.r.has("siege"):
        var aim=g.siege.PARTS[mini(g.r.siege.at,6)].p.x*.8
        if g.player.p.x>aim+6.5:side=-1.
        elif g.player.p.x<aim-6.5:side=1.
    else:side=1. if int(g.r.time/17.)%2 else -1.
    if beat%4==0:g.steer=screen(helm(side))
    beat+=1
    if g.can_salvo() and g.enemies.any(func(e):return e.hp>0 and e.p.distance_to(g.player.p)<16.):g.unleash()
    g.fight(STEP)
    g.clock+=STEP
    g.age_effects(STEP)

# --- the siege --------------------------------------------------------------------
func storm(n,hull,tier,level):
    port_at([20,50,80][n],hull,tier,level)
    g.sail(false,-1,"fort%d"%n)
    check(g.mode=="play" and g.r.has("siege"),"fort %d starts"%n)
    g.r.start=true
    var falls={}
    var low=1.
    var at=g.r.siege.at
    var marks={}
    var times=[]
    for i in int(270./STEP):
        sail_step()
        if g.mode!="play":break
        low=minf(low,float(g.player.hp)/g.player.max)
        check(g.enemies.filter(func(e):return e.has("fort")).size()<=1,"one part at a time")
        for key in g.r.siege.down:
            if falls.has(key):continue
            falls[key]=g.r.time
            times.append("%s %d"%[key,g.r.time])
        check(g.r.siege.down.size()==falls.size(),"every part falls once")
        for key in g.r.siege.seen:marks[key]=true
        if i%40==0:g.visuals(STEP)
        if "trace" in words and i%40==0 and g.r.siege.at==6:
            var e=g.siege.target_of(g)
            print("NOTE ",int(g.r.time)," at ",(g.player.p-g.siege.AT).snappedf(.1)," dir ",snappedf(g.player.dir,.1)," hp ",e.hp if e else -1," cool ",g.r.cool," foes ",g.enemies.size()," shots ",g.shots.size())
    var r=g.r
    note("fort %d hull %d won %s time %.0f hull left %.2f (low %.2f) kills %d dealt %d parts %s attacks %s"%[n,hull,r.won,r.time,float(g.player.hp)/g.player.max,low,r.kills,r.get("dealt",0),times,marks.keys()])
    return r

# Every attack by itself: does its mark come first, and can a ship that leaves the mark get away untouched?
func attack_case(name_of,at,heading,spot,answer):
    var r=g.r
    r.siege.at=at
    r.siege.next=INF
    r.siege.patrol=INF
    r.siege.wake=INF
    r.siege.todo.clear()
    r.siege.rollers.clear()
    r.siege.chain={}
    r.zones.clear()
    r.erase("sea")
    r.erase("way_out")
    r.timer.clear()
    g.enemies.clear()
    g.shots.clear()
    g.effects.clear()
    g.player.p=g.siege.here(spot)
    g.player.dir=heading
    g.player.yaw=0.
    g.player.v=Vector2.from_angle(heading)*5.
    g.player.hp=g.player.max
    g.rng.seed=int(heading*100.)+at*7
    var began=r.time
    g.siege.perform(g,name_of)
    var marked=false
    while r.time<began+6.5:
        r.siege.next=INF
        var since=r.time-began
        g.steer=screen(heading if since<.35 else (answer[0] if since<answer[2] else answer[1]))
        if answer.size()>3 and since>=.35 and beat%3==0:g.steer=screen(helm_free(heading))
        elif answer.size()>3 and since>=.35:g.steer=last
        last=g.steer
        beat+=1
        g.fight(STEP)
        if since<.5 and (not r.zones.is_empty() or r.has("sea") and not r.sea.lanes.is_empty() or r.has("sea") and not r.sea.rings.is_empty() or not r.siege.rollers.is_empty()):marked=true
        if g.player.hp<g.player.max:return [false,since,marked]
    return [true,0.,marked]
var last=Vector2.ZERO
func helm_free(want):
    var best=want
    var low=INF
    for k in 16:
        var goal=want+k*TAU/16.
        var p=g.player.p
        var a=g.player.dir
        var cost=absf(angle_difference(goal,g.player.dir))*.05
        for j in 12:
            a=rotate_toward(a,goal,2.1*.15)
            p+=Vector2.from_angle(a)*5.2*.15
            if g.constrain(p,1.6).distance_to(p)>.1:cost+=3.
            cost+=threat(p,g.r.time+(j+1)*.15)
        if cost<low:
            low=cost
            best=goal
    return best

func fairness():
    for n in 3:
        port_at([20,50,80][n],5,3,40)
        g.sail(false,-1,"fort%d"%n)
        g.r.start=true
        for i in 100:
            g.steer=screen(0.)
            g.grant("shield",1.)
            g.fight(STEP)
            g.r.siege.next=INF
        var cases={}
        for at in g.siege.SCRIPTS.size():
            for key in g.siege.SCRIPTS[at]:
                if key!="sally":cases[[key,at]]=true
        for pair in cases:
            var bad=[]
            var early=false
            for spot in [Vector2(-5.,8.),Vector2(5.,10.),Vector2(0.,13.)]:
                for h in 6:
                    var heading=h*TAU/6.+.2
                    var won=false
                    var plans=[[heading,heading,9.,true]]
                    for c in 12:plans.append([c*TAU/12.,c*TAU/12.,9.])
                    for c in 12:
                        for turn in [1.57,-1.57]:plans.append([c*TAU/12.,c*TAU/12.+turn,1.7])
                    for plan in plans:
                        var out=attack_case(pair[0],pair[1],heading,spot,plan)
                        check(out[2],"%s lays its mark first"%pair[0])
                        if not out[0] and out[1]<1.1:early=true
                        if out[0]:
                            won=true
                            break
                    if not won:bad.append([spot,snappedf(heading,.1)])
            check(not early,"fort %d %s strikes within 1.1 s of its mark"%[n,pair[0]])
            check(bad.is_empty(),"fort %d %s at part %d cannot be left from %s"%[n,pair[0],pair[1],bad])
            note("fair fort %d part %d %-13s %d/18"%[n,pair[1],pair[0],18-bad.size()])

func sieges():
    # Locked until its stage is won.
    for n in 3:
        port_at(g.siege.GATES[n]-1,5,2,20)
        g.sail(false,-1,"fort%d"%n)
        check(g.mode=="home","fort %d stays shut before stage %d"%[n,g.siege.GATES[n]])
    var story=g.dock.coral
    story.fort_best=[0,0,0]
    for n in 3:
        var gems=story.diamonds
        var shards=g.dock.cycle.shards
        var ship=[[2,2,22],[5,3,50],[10,4,80]][n]
        var r=storm(n,ship[0],ship[1],ship[2])
        check(r.won,"fort %d falls within its time"%n)
        check(r.siege.down==["tw","te","lw","rw","gt","kp","mg"],"fort %d falls in order: %s"%[n,r.siege.down])
        check(r.time<=g.siege.TIME+g.siege.END+1.,"in time")
        check(story.diamonds==gems+g.siege.GEMS[n] and g.dock.cycle.shards==shards+1+n,"the first fall of fort %d pays once"%n)
        check(story.fort_best[n]>0 and r.rank_score>=7000,"its record is written")
        gems=story.diamonds
        var gold=g.dock.gold
        g.sail(false,-1,"fort%d"%n)
        g.r.start=true
        g.r.siege.at=6
        g.r.time=5.
        g.fight(STEP)
        var e=g.siege.target_of(g)
        if e==null:
            g.r.siege.wake=0.
            g.fight(STEP)
            e=g.siege.target_of(g)
        check(e!=null,"the magazine stands")
        for i in 40:
            if e.hp>0:g.hit(e,9999.)
        check(e.hp<=0,"no blow takes more than an eighth, forty are plenty")
        for i in 200:
            if g.mode!="play":break
            g.fight(STEP)
        check(g.mode=="result" and g.r.won,"and won again")
        check(story.diamonds==gems and g.dock.gold>gold,"the second time pays gold only")
    # The sand runs out.
    port_at(20,5,2,20)
    g.sail(false,-1,"fort0")
    g.r.start=true
    for i in int(250./STEP):
        g.grant("shield",1.)
        g.steer=screen(1.57 if g.player.p.y<12. else -1.57)
        g.fight(STEP)
        for e in g.enemies:
            if e.has("fort"):e.hp=e.max
        if g.mode!="play":break
    check(g.mode=="result" and not g.r.won and g.r.get("late",false) and absf(g.r.time-240.)<1.,"time runs out at four minutes")
    # Sunk.
    g.sail(false,-1,"fort0")
    g.r.start=true
    g.r.revived=true
    g.player.hp=0
    g.fight(STEP)
    check(g.mode=="result" and not g.r.won and not g.r.has("late"),"a sunk ship loses the siege")
    # Nobody gets behind the walls.
    g.sail(false,-1,"fort0")
    g.r.start=true
    for i in 2400:
        g.grant("shield",1.)
        g.steer=Vector2.from_angle(-PI*.5+1.4*sin(i*.011))
        g.fight(STEP)
        check(g.player.p.y>g.siege.AT.y-.5 and absf(g.player.p.x)<27.,"the ship stays in the bay: %s"%g.player.p)
    g.siege.peak=0
    g.siege.spent=0
    g.siege.steps=0
    var began=Time.get_ticks_usec()
    for i in 1200:
        g.grant("shield",1.)
        g.steer=Vector2.from_angle(i*.03)
        g.fight(1./60.)
    var whole=Time.get_ticks_usec()-began
    began=Time.get_ticks_usec()
    for i in 300:g.siege.animate(g)
    print("SIEGE step: fortress %.0f us of %.0f us a step, longest %d us; its pictures %.0f us a frame"%[float(g.siege.spent)/g.siege.steps,whole/1200.,g.siege.peak,(Time.get_ticks_usec()-began)/300.])

# --- the hunt -----------------------------------------------------------------------
func chase(many,hull,tier,level,cap):
    g.sail(false,-1,"hunt%d"%many)
    check(g.mode=="play" and g.r.has("rulers"),"hunt %d starts"%many)
    g.r.start=true
    g.r.revived=true
    var order=g.r.rulers.list.duplicate()
    var met=[]
    var low=1.
    var others=0
    for i in int(cap/STEP):
        if g.mode=="breather":
            check(g.r.rulers.patched>=0 and g.player.hp==g.r.rulers.from+g.r.rulers.patched,"the hull carries over and is patched")
            check(g.player.hp<=g.player.max and (g.r.rulers.patched>=int(g.player.max*.34) or g.player.hp==g.player.max),"by a third")
            var boost=g.r.boost.duplicate()
            var hp=g.player.hp
            for k in 200:
                g._process(.05)
                if g.mode=="play":break
            check(g.mode=="play","the rest ends by itself")
            check(g.r.boost==boost and g.player.hp==hp,"guns and hull are carried over")
            check(int(g.r.zone)==int(g.Coral.lair(order[g.r.rulers.at])/10) and g.enemies.is_empty() and g.r.zones.is_empty(),"the next sea is clean")
            continue
        sail_step()
        for e in g.enemies:
            if e.boss:
                if met.is_empty() or met.back()!=int(e.zone):met.append(int(e.zone))
            elif not e.has("guardian47"):others+=1
        low=minf(low,float(g.player.hp)/g.player.max)
        if i%60==0:g.visuals(STEP)
        if g.mode=="result":break
    var r=g.r
    note("hunt %d hull %d won %s beaten %d time %.0f left %.2f low %.2f each %s"%[many,hull,r.won,r.rulers.won,r.time,float(g.player.hp)/g.player.max,low,r.rulers.took.map(func(q):return "%d:%d"%[q[0],q[1]])])
    return [r,met,order]

func hunts():
    for many in [5,10]:
        port_at(g.chase.GATES[many]-1,10,4,60)
        g.sail(false,-1,"hunt%d"%many)
        check(g.mode=="home","hunt %d stays shut"%many)
    var port=port_at(90,10,5,90)
    var story=port.coral
    for cleared in [50,63,80,85,90]:
        story.cleared=cleared
        for week in 30:
            for many in [5,10]:
                if not g.chase.open(story,many):continue
                var list=g.chase.order(story,many,week)
                check(list.size()==many and list.all(func(k):return cleared>story.lair(k)) and range(10).all(func(k):return list.count(k)<=1),"only rulers he has met, each once: %s"%[list])
    story.hunt_best=[0,0,0,0]
    story.hunt_week=[-1,-1]
    var gems=story.diamonds
    var got=chase(10,10,5,90,2600.)
    var r=got[0]
    check(r.won and r.rulers.won==10 and got[1]==got[2],"all ten in order: met %s of %s"%got.slice(1))
    check(story.diamonds==gems+g.chase.GEMS[10] and story.hunt_best[2]==10 and story.hunt_best[3]>0,"paid once, written down")
    check(story.hunt_week[1]==port.cycle.week,"for this week")
    port=port_at(50,10,4,55)
    gems=story.diamonds
    got=chase(5,10,4,55,1300.)
    check(got[0].won and got[0].rulers.won==5,"the short hunt can be won")
    check(story.diamonds==gems+g.chase.GEMS[5],"and pays")
    gems=story.diamonds
    var gold=port.gold
    # Again in the same week, and down after one ruler.
    g.sail(false,-1,"hunt5")
    g.r.start=true
    g.r.revived=true
    for i in int(200./STEP):
        g.grant("shield",1.)
        g.steer=Vector2.from_angle(g.r.time*.6)
        g.fight(STEP)
        for e in g.enemies:
            if e.boss and g.r.time>8.:g.hit(e,200.)
        if g.mode!="play":break
    check(g.mode=="breather" and g.r.rulers.won==1,"one is down")
    g.chase.resume(g)
    g.player.hp=0
    g.r.timer.clear()
    g.fight(STEP)
    check(g.mode=="result" and not g.r.won and g.r.paid==g.r.gold and port.gold>gold,"sunk: what the fallen were worth is kept")
    check(story.diamonds==gems,"no second weekly reward")
    check(story.hunt_best[0]==5,"the record stays")

func run():
    words=Array(OS.get_cmdline_user_args())
    seed(77)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=77
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    if not "only=hunt" in words:
        if not "only=fair" in words:sieges()
        if not "only=storm" in words:fairness()
    if not words.any(func(w):return w in ["only=siege","only=fair","only=storm"]):hunts()
    g.home()
    # The save keeps what was won.
    var file=ConfigFile.new()
    g.dock.coral.store_state(file)
    var copy=load("res://fury/coral.gd").new()
    copy.restore(file)
    check(copy.fort_best==g.dock.coral.fort_best and copy.hunt_best==g.dock.coral.hunt_best and copy.hunt_week==g.dock.coral.hunt_week,"records survive the save")
    print("SIEGE failed=%d"%failed)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit(int(failed>0))
