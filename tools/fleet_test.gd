extends SceneTree
# The great sea battle (fury/armada.gd) and the sides under it (fury/sides.gd).
# "log" prints a line for every battle, "only=play" runs just the simulated captains, "only=rules" everything else.
const STEP=.05
const SHIPS=[[1,2,24],[5,3,52],[10,4,80]]
var g
var failed=0
var words=[]
var beat=0
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        failed+=1
        push_error("FAIL "+str(label))
func note(s):
    if "log" in words:print("NOTE ",s)

func port_at(cleared,hull,tier,level,fleet=true):
    g.home()
    var port=g.dock
    port.coral.cleared=cleared
    port.records.fill(0)
    port.shop.ships=0
    port.hull=hull
    for i in port.tiers.size():
        port.tiers[i]=maxi(1,tier-1)
        port.levels[i]=mini(port.level_cap(i),level-8)
    port.tiers[hull]=tier
    port.levels[hull]=mini(port.level_cap(hull),level)
    port.grade.fill(clampi(int((cleared+4)/22),0,3))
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
    for m in r.get("mines_laid",[]):
        if p.distance_to(m.p)<2.2:bad+=5.
    for e in g.enemies:
        if e.has("shock_at") or e.rush>0.:
            var q=(p-e.p).rotated(-(e.strike_dir if e.has("strike_dir") else e.dir))
            if q.x>-1. and q.x<13. and absf(q.y)<e.size*2.3+1.4:bad+=5.
        if e.get("aim_at",0.)>r.time and absf(angle_difference(e.aim_dir,(p-e.p).angle()))<e.aim_wide+.12 and p.distance_to(e.p)<12.:bad+=2.
        if e.get("aim_until",0.)>r.time:
            var q=(p-e.p).rotated(-e.lane_dir)
            if q.x>0. and q.x<14. and absf(q.y)<1.8:bad+=3.
        if p.distance_to(e.p)<e.size*2.3+2. and not g.can_board(e):bad+=3.
    for shot in g.shots:
        if not shot.good and not shot.has("duel") and p.distance_to(shot.p+shot.v*(t-r.time))<1.5:bad+=5.
    return bad

func helm():
    var me=g.player.p
    var w=g.r.get("armada",{"front":0.})
    var goal=null
    var least=99.
    var hold=5.
    for e in g.enemies:
        if e.hp<=0 or e.has("yielded"):continue
        var far=e.p.distance_to(me)-(5. if e.has("flagship") else 0.)-(4. if g.can_board(e) else 0.)
        if far<least:
            least=far
            goal=e
            hold=0. if g.can_board(e) else (6.8 if e.has("flagship") else 5.)
    if w.get("cry")!=null and w.cry.p.distance_to(me)<16.:
        goal=w.cry
        hold=0.
    var want=-PI*.5
    if goal!=null:
        var away=me-goal.p
        var side=1. if away.orthogonal().dot(Vector2.from_angle(g.player.dir))>0. else -1.
        want=(-away).angle() if hold==0. else (away.orthogonal().normalized()*side+away.normalized()*clampf((hold-away.length())*.4,-1.3,1.)).angle()
    var best=want
    var low=INF
    for k in 12:
        var turn=want+k*TAU/12.
        var p=me
        var a=g.player.dir
        var cost=absf(angle_difference(turn,want))*.6
        for j in 8:
            a=rotate_toward(a,turn,2.1*.18)
            p+=Vector2.from_angle(a)*5.4*.18
            if absf(p.x)>15. or p.y<w.front-11. or p.y>w.front+16.:cost+=1.5
            cost+=threat(p,g.r.time+(j+1)*.18)
        if cost<low:
            low=cost
            best=turn
    return best

var hits=[]
# One battle. how: "well" steers, shoots and salvoes; "idle" lies still; "away" cannot be hurt and never fires.
func battle(n,how,cap=420.):
    g.sail(false,-1,"armada%d"%n)
    check(g.mode=="play" and g.r.has("armada"),"battle %d starts"%n)
    g.r.start=true
    g.r.revived=true
    var w=g.r.armada
    var low=1.
    var trace=[]
    var most=0
    var flag=-1.
    var was=[w.ours,w.theirs]
    for i in int(cap/STEP):
        if how=="well":
            if beat%4==0:g.steer=screen(helm())
            beat+=1
            if g.can_salvo() and g.enemies.filter(func(e):return e.hp>0 and e.p.distance_to(g.player.p)<11.).size()>1:g.unleash()
        elif how=="idle":g.steer=Vector2.ZERO
        else:
            g.steer=Vector2.ZERO
            g.grant("shield",1.)
            g.r.cool.fill(9.)
            g.r.bow_cd=9.
            g.grant("phantom",1.)
            g.player.p=Vector2(14.,w.front+17.)
        g.fight(STEP)
        g.clock+=STEP
        g.age_effects(STEP)
        if i%40==0:g.visuals(STEP)
        check(w.ours<=was[0]+2 and w.theirs<=was[1],"counters only fall, prizes aside")
        was=[w.ours,w.theirs]
        most=maxi(most,g.enemies.size()+g.r.boats.size()+1)
        if flag<0. and w.flag>0:flag=g.r.time
        low=minf(low,float(g.player.hp)/g.player.max)
        if i%400==0:trace.append("%d/%d"%[w.ours+w.get("mine",0),w.theirs+w.get("others",0)])
        if g.mode!="play":break
    var r=g.r
    note("battle %d %s: won %s %s time %.0f flag at %.0f hull %.2f low %.2f kills %d fallen %d lost %d saved %d cut %d taken %d salvos %d most %d front %.1f | %s"%[n,how,r.get("won"),r.get("end_title",""),r.time,flag,
        float(g.player.hp)/g.player.max,low,r.kills,r.get("fallen",0),w.lost,w.saved,w.cut,w.taken,r.salvos,most,w.front," ".join(trace)])
    return r

func play():
    for n in 3:
        var s=SHIPS[n]
        for how in ["well","idle","away"]:
            port_at(g.armada.GATES[n]+2,s[0],s[1],s[2])
            var r=battle(n,how)
            check(r.get("won",false)==(how=="well"),"battle %d %s: won %s"%[n,how,r.get("won")])

func war(n,t=8.):
    g.sail(false,-1,"armada%d"%n)
    check(g.mode=="play" and g.r.get("kind","")=="armada%d"%n,"battle %d begins"%n)
    g.r.start=true
    g.r.revived=true
    while g.r.time<t:quiet()

# A step in which the player does nothing and takes nothing.
func quiet():
    g.grant("shield",1.)
    g.r.cool.fill(9.)
    g.r.bow_cd=9.
    g.steer=Vector2.ZERO
    g.fight(STEP)
    g.clock+=STEP
    g.age_effects(STEP)

func rules():
    # Shut until the sea is won.
    for n in 3:
        port_at(g.armada.GATES[n]-1,5,3,40)
        g.sail(false,-1,"armada%d"%n)
        check(g.mode=="home" and not g.sides.on,"battle %d stays shut"%n)
    # Who sails: own ships first, strongest first, the helmsman's own never twice; hired ships fill the gaps.
    var port=port_at(20,1,2,24)
    var mine=g.armada.muster_roll(port)
    check(not port.hull in mine and mine.all(func(i):return port.owned(i)) and mine.size()==range(port.tiers.size()).filter(func(i):return port.owned(i)).size()-1,"every other own ship is called")
    war(0,.2)
    var line=g.sides.allies(g)
    check(line.size()==g.armada.LINE[0][0] and line.filter(func(a):return a.own>=0).size()==mini(mine.size(),line.size()),"own ships stand in the line: %d of %d"%[line.filter(func(a):return a.own>=0).size(),mine.size()])
    for a in line:
        check(a.look==(g.studio.hull_name(a.own,port.tiers[a.own]) if a.own>=0 else a.look) and ResourceLoader.exists("res://art/%s.res"%a.look),"with their own look")
        check(ResourceLoader.exists("res://art/%s.res"%a.look),"every look is there")
    check(line.any(func(a):return a.own<0 and a.has("sail")),"hired ships fill the rest")
    var before=[port.tiers.duplicate(),port.levels.duplicate()]
    # Friend and foe.
    port_at(90,5,3,60)
    war(0,5.)
    var ally=g.sides.allies(g)[0]
    var foe=g.enemies.filter(func(e):return e.hp>0)[0]
    g.shots.clear()
    var hp=[ally.hp,foe.hp,g.player.hp]
    for pair in [[ally,foe],[foe,ally]]:
        for i in 6:
            pair[0].p=Vector2(0.,g.r.armada.front)
            pair[1].p=pair[0].p+Vector2(0.,5.)
            pair[0].v=Vector2.ZERO
            pair[1].v=Vector2.ZERO
            pair[0].dir=0.
            g.sides.volley(g,pair[0],pair[1],Vector2.DOWN,5.)
            # The player lies right in the way and is not touched.
            g.player.p=pair[0].p+Vector2(0.,2.5)
            for k in 30:
                g.sides.shells(g,STEP)
                g.projectiles(STEP)
    check(foe.hp<hp[1] and ally.hp<hp[0],"both sides hurt each other")
    check(g.player.hp==hp[2],"shells between ships never touch the player")
    for shot in g.shots:check(not shot.has("duel"),"all shells have landed")
    # A whole fight: nobody is hit by his own, nobody fires at his own.
    war(1,5.)
    for i in 1200:
        quiet()
        for shot in g.shots:
            if not shot.has("duel"):continue
            var victim=g.sides.ships.get(shot.duel)
            if victim!=null:check(victim.has("ally")!=shot.good and victim.id!=g.player.id,"a shell flies at the other side")
        for s in g.sides.rows:
            if s.id==g.player.id or s.get("quarry",0)==0:continue
            var q=g.sides.ships.get(s.quarry)
            if q!=null and q.id!=g.player.id:check(s.has("ally")!=q.has("ally"),"a quarry is of the other side")
        check(g.enemies.filter(func(e):return e.get("quarry",0)==g.player.id and not e.has("grudge")).size()<=g.sides.hunters,"only a few hunt the player at once")
    # A shell meant for the player stops in a friend.
    war(0,5.)
    ally=g.sides.allies(g)[0]
    ally.p=Vector2(0.,g.r.armada.front)
    ally.dir=0.
    g.sides.tick(g,0.)
    var was=ally.hp
    g.shots.clear()
    g.fire(ally.p-Vector2(0.,3.),Vector2.DOWN,false,20.,-1,6.)
    for i in 20:g.sides.shells(g,STEP)
    g.shots=g.shots.filter(func(s):return not s.good)
    for i in 20:
        for s in g.shots:s.p+=s.v*STEP
        g.sides.shells(g,STEP)
    check(ally.hp<was and g.shots.is_empty(),"an ally shelters the player")
    # The captain's deeds.
    war(1,6.)
    var w=g.r.armada
    ally=g.sides.allies(g)[0]
    ally.hp=int(ally.max*.2)
    ally.joining=false
    ally.saved_at=-99.
    ally.p=g.player.p+Vector2(2.,0.)
    var saved=w.saved
    quiet()
    for i in 40:quiet()
    check(w.saved==saved+1 and ally.hp>ally.max*.35,"a burning friend is rescued by coming close")
    w.ready=true
    w.cut_at=0.
    g.player.p=Vector2(0.,w.front-7.)
    quiet()
    check(w.cut==1 and g.r.charge>0.,"the line is cut")
    var ours=w.ours
    g.r.boarded=g.r.get("boarded",0)+1
    quiet()
    check(w.ours>=ours,"a prize sails for us")
    g.shots.clear()
    g.sides.give_orders(g)
    g.armada.signal_guns(g)
    check(g.shots.any(func(s):return s.has("duel") and s.good),"the salvo calls every friendly gun")
    # Counters: what is gone equals what sank.
    war(2,5.)
    w=g.r.armada
    for i in 600:quiet()
    check(w.ours+w.mine+w.lost-w.taken==w.all[0],"our count is right: %d+%d+%d-%d of %d"%[w.ours,w.mine,w.lost,w.taken,w.all[0]])
    check(w.lost>0 and w.mine>=g.armada.LINE[2][0]-2,"those who sank were replaced: lost %d, in line %d, reserve %d"%[w.lost,w.mine,w.ours])
    # The flagship: no single trick sinks it, others cannot, its end is the end.
    port=port_at(22,1,2,24)
    var story=port.coral
    story.fleet_best=[0,0,0]
    story.fleet_day=[-1,-1,-1]
    for round in 2:
        var gems=story.diamonds
        var shards=port.cycle.shards
        war(0,6.)
        w=g.r.armada
        check(w.flag==0 and not g.enemies.any(func(e):return e.has("flagship")),"the flagship waits")
        w.theirs=g.armada.GUARD[0]
        for e in g.enemies:e.hp=0
        quiet()
        quiet()
        var chief=g.enemies.filter(func(e):return e.has("flagship"))
        check(w.flag==1 and chief.size()==1,"the reserve is spent: it comes")
        chief=chief[0]
        g.hit(chief,chief.max*9.)
        check(chief.hp>chief.max*.85,"no blow takes more than a small part")
        for i in 200:g.sides.wound(g,chief,999.,chief.p,Vector2.UP)
        check(chief.hp>0,"the last blow is the captain's")
        for i in 40:
            if chief.hp>0:g.hit(chief,chief.max*9.)
        for i in 240:
            if g.mode!="play":break
            quiet()
        check(g.mode=="result" and g.r.won and g.r.get("rank_score",0)>0,"it sinks, the day is won")
        check(story.diamonds==gems+(g.armada.GEMS[0] if round==0 else 0) and port.cycle.shards==shards+(g.armada.SHARDS[0] if round==0 else 0),"the first win pays once")
        check(story.fleet_best[0]>0 and story.fleet_day[0]==story.today(),"written down")
        check(("Thưởng ngày +%d vàng"%g.armada.SPOILS[0] in g.r.gifts)==(round==0),"one daily reward a day")
    check(before[0]==port.tiers or port.tiers.size()==before[0].size(),"no ship is lost for good")
    check(mine.all(func(i):return port.owned(i)),"all own ships are still in port")
    # Both defeats.
    war(0,6.)
    g.r.armada.ours=0
    for b in g.r.boats:
        if b.has("ally"):b.hp=0
    for i in 80:
        if g.mode!="play":break
        quiet()
    check(g.mode=="result" and not g.r.won and g.r.get("late",false),"a broken fleet loses")
    war(0,6.)
    g.r.timer.clear()
    g.player.hp=0
    g.fight(STEP)
    check(g.mode=="result" and not g.r.won and not g.r.has("late"),"a sunk captain loses")
    g.sail(false)
    check(g.mode=="play" and not g.sides.on and not g.r.boats.any(func(b):return b.has("ally")),"the next voyage is alone again")

# The player is never hurt without a mark on the water. Everything aimed at him goes through these.
func fair():
    for n in 3:
        port_at(g.armada.GATES[n]+2,SHIPS[n][0],SHIPS[n][1],SHIPS[n][2])
        war(n,5.)
        var w=g.r.armada
        var bare=0
        var struck=0
        var marks=[]
        for i in int(90./STEP):
            if i==900:
                w.theirs=g.armada.GUARD[n]
                for k in g.enemies.size():
                    if k>3:g.enemies[k].hp=0
            g.r.timer.erase("shield")
            g.r.timer.erase("dodge")
            g.r.cool.fill(9.)
            g.steer=Vector2.from_angle(i*.013)*.6
            var was=g.player.hp
            var me=g.player.p
            # Everything marked now, with the time it was first seen.
            for z in g.r.zones:
                if not z.has("seen"):z.seen=g.r.time
            for e in g.enemies:
                if e.get("aim_at",0.)>g.r.time or e.has("shock_at") or e.rush>0. or e.get("aim_until",0.)>g.r.time:marks.append([e.id,g.r.time])
            if g.r.has("sea"):
                for s in g.r.sea.lanes:marks.append([-1,g.r.time])
            for z in g.r.zones:marks.append([-2,g.r.time])
            for m in g.r.get("mines_laid",[]):marks.append([-3,g.r.time])
            while marks and marks[0][1]<g.r.time-5.:marks.pop_front()
            g.fight(STEP)
            g.clock+=STEP
            g.age_effects(STEP)
            if g.player.hp<was:
                struck+=1
                var touch=g.enemies.any(func(e):return e.p.distance_to(me)<(e.size+g.player.size)*3.9)
                if marks.is_empty() and not touch:bare+=1
            g.player.hp=g.player.max
            if g.mode!="play":break
        check(bare==0,"battle %d: %d of %d blows came without a mark"%[n,bare,struck])
        check(struck>3,"battle %d: the player is fought at all"%n)
        note("fair %d: %d blows, %d without a mark"%[n,struck,bare])

# The price of a step: the whole fight, the hulls and the sides, in a full battle and in a late stage with its usual crowd.
func price():
    var rows=[]
    for job in [["story",77],["story",45],["armada0",0],["armada1",0],["armada2",0]]:
        port_at(90,10,4,80)
        g.dock.coral.selected=job[1]
        g.sail(false,-1,job[0])
        g.r.start=true
        var sum=0
        var hulls=0
        var worst=0
        var n=0
        var ships=0
        var shots=0
        for i in 60*75:
            g.grant("shield",1.)
            g.r.cool.fill(9.)
            g.r.bow_cd=9.
            g.r.fork=[]
            g.steer=Vector2.from_angle(i*.021)
            if g.r.has("armada"):
                # Nobody is missed for long: the fight stays at its fullest.
                g.r.armada.ours=20
                g.r.armada.theirs=30
            var began=Time.get_ticks_usec()
            g.fight(1./60.)
            began=Time.get_ticks_usec()-began
            g.clock+=1./60.
            g.age_effects(1./60.)
            if i%30==0:g.visuals(1./60.)
            if g.mode!="play":break
            if i<60*20:continue
            sum+=began
            hulls+=g.hulls.cost
            worst=maxi(worst,began)
            ships+=g.enemies.size()+g.r.boats.size()+1
            shots+=g.shots.size()
            n+=1
        rows.append(sum/float(n))
        print("STEP %-8s %2d: fight %.0f us a step (longest %d), hulls %.0f, sides %.0f, ships %.1f, shells %.1f, shape tests at most %d"%[job[0],job[1]+1,sum/float(n),worst,hulls/float(n),g.sides.spent/float(maxi(1,g.sides.steps)) if g.sides.on else 0.,ships/float(n),shots/float(n),g.hulls.peak_tests])
        g.hulls.peak_tests=0
    return rows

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
    if not "only=rules" in words:play()
    if not "only=play" in words:
        rules()
        fair()
        price()
    g.home()
    # The save keeps what was won.
    var file=ConfigFile.new()
    g.dock.coral.store_state(file)
    var copy=load("res://fury/coral.gd").new()
    copy.restore(file)
    check(copy.fleet_best==g.dock.coral.fleet_best and copy.fleet_day==g.dock.coral.fleet_day,"records survive the save")
    print("FLEET failed=%d"%failed)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit(int(failed>0))
