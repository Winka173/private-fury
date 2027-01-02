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

const Captain=preload("res://../tools/captain.gd")
const Table=preload("res://../tools/skill_table.gd")
var him
func captain():
    if him==null or him.g!=g:him=Captain.new(g)
    return him
func screen(angle):return captain().screen(angle)
func threat(p,t):return captain().threat(p,t)
func helm(way):
    captain().awake=true
    return captain().helm_front(way)

# The same simulated captains as tools/skill_table.gd, a few voyages each. How many of them are won.
func wins(job,skill,many):
    var won=0
    for k in many:won+=int(Table.sail(g,job,skill,k+1).won)
    note("skill %s %s: %d of %d"%[job,skill,won,many])
    return won

func skills():
    check(wins("fort0","poor",3)>=2,"a poor captain can take the first fortress")
    check(wins("fort2","good",4)>=2,"a good one can take the third")
    check(wins("fort2","poor",4)<=2,"and a poor one seldom does")
    check(wins("hunt5","fair",3)>=2,"the short hunt is for anybody with some skill")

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
        # How hard it is, is asked in skills(). Here only the course of the siege counts.
        g.player.hp=maxi(g.player.hp,int(g.player.max*.5))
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
                    # A finer search for the last few: the same turns, sooner and later.
                    for c in 12:
                        for turn in [1.57,-1.57]:for at in [1.,2.5]:plans.append([c*TAU/12.,c*TAU/12.+turn,at])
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

# The tip of the keep under the bars, the ship above the thumb, on every shape of phone.
func framing():
    var was=root.size
    for n in 6:
        root.size=Vector2i(720,1280 if n<3 else 1600)
        g.ui.bounds=Vector2(root.size)
        port_at([20,50,80][n%3],5,3,40)
        g.sail(false,-1,"fort%d"%(n%3))
        g.r.start=true
        g.r.time=12.
        for x in [-11.,0.,11.]:
            for z in [4.,8.5,12.]:
                g.player.p=g.siege.here(Vector2(x,z))
                g.visuals(0.)
                var tip=g.project(g.siege.here(Vector2(0.,g.siege.TIP.x)),g.siege.TIP.y)
                var ship=g.project(g.player.p,0.)
                check(ship.y<g.ui.bounds.y*.79 and ship.y>g.ui.bounds.y*.4,"the ship stays in the lower middle: %.2f"%(ship.y/g.ui.bounds.y))
                if z<9.:check(tip.y>g.ui.roof+190.,"fort %d: the keep is seen whole from %s: %.0f"%[n%3,Vector2(x,z),tip.y])
    root.size=was

func sieges():
    framing()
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

class Later:
    var cleared=100
    const KINGS=12
    var BOOK={"BOSSES":range(12)}
    func lair(k):return [9,19,29,39,49,59,69,79,89,84,94,99][k]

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
            check(g.player.hp<=g.player.max and (g.r.rulers.patched>=int(g.player.max*.24) or g.player.hp==g.player.max),"by a quarter")
            var units=g.r.units.duplicate()
            var hp=g.player.hp
            for k in 200:
                g._process(.05)
                if g.mode=="play":break
            check(g.mode=="play","the rest ends by itself")
            check(g.r.units==units and g.player.hp==hp,"guns and hull are carried over")
            check(int(g.r.zone)==int(g.Coral.lair(order[g.r.rulers.at])/10) and g.enemies.is_empty() and g.r.zones.is_empty(),"the next sea is clean")
            continue
        sail_step()
        for e in g.enemies:
            if e.boss:
                if met.is_empty() or met.back()!=int(e.zone):met.append(int(e.zone))
            elif not e.has("guardian47"):others+=1
        low=minf(low,float(g.player.hp)/g.player.max)
        g.player.hp=maxi(g.player.hp,int(g.player.max*.5))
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
    # Two more rulers in a tenth sea: the hunt finds them by itself, and the last of them comes last.
    var later=Later.new()
    var seen={}
    for week in 60:
        var list=g.chase.order(later,10,week)
        check(list.size()==10 and list.back()==11 and range(12).all(func(k):return list.count(k)<=1),"twelve rulers, ten places: %s"%[list])
        for k in list:seen[k]=true
    check(seen.size()==12,"every ruler is met sooner or later: %s"%[seen.keys()])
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
        if not words.any(func(w):return w in ["only=siege","only=fair","only=storm"]):skills()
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
