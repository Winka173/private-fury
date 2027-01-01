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
    var w=g.r.armada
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
        print("STEP %-8s %2d: fight %.0f us a step (longest %d), hulls %.0f, sides %.0f, ships %.1f, shells %.1f, shape tests at most %d"%[job[0],job[1]+1,sum/float(n),worst,hulls/float(n),g.sides.spent/float(maxi(1,g.sides.steps)),ships/float(n),shots/float(n),g.hulls.peak_tests])
        g.hulls.peak_tests=0
        var q=[]
        for k in g.pr:q.append([int(g.pr[k]/4500.),k])
        q.sort_custom(func(a,b):return a[0]>b[0])
        print('STEP   ',q.slice(0,12))
        g.pr.clear()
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
    if not "only=play" in words:price()
    g.home()
    print("FLEET failed=%d"%failed)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit(int(failed>0))
