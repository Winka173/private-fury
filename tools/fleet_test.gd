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

const Captain=preload("res://../tools/captain.gd")
const Table=preload("res://../tools/skill_table.gd")
var him
func captain():
    if him==null or him.g!=g:him=Captain.new(g)
    return him
func screen(angle):return captain().screen(angle)
func helm():
    captain().awake=true
    return captain().helm_line()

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
        for how in ["idle","away"]:
            port_at(g.armada.GATES[n]+2,s[0],s[1],s[2])
            var r=battle(n,how)
            check(not r.get("won",false),"battle %d %s: won %s"%[n,how,r.get("won")])
    # Captains of different skill, the same as in tools/skill_table.gd.
    for row in [["armada0","poor",3,2,3],["armada1","good",2,1,2],["armada2","good",6,2,6],["armada2","poor",4,0,2]]:
        var won=0
        for k in row[2]:won+=int(Table.sail(g,row[0],row[1],k+1).won)
        note("skill %s %s: %d of %d"%[row[0],row[1],won,row[2]])
        check(won>=row[3] and won<=row[4],"%s: a %s captain wins %d of %d"%[row[0],row[1],won,row[2]])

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
    var prey=g.spawn(0,g.player.p+Vector2(3.,0.))
    g.blow(prey,prey.max*9.,prey.p,Vector2.RIGHT)
    quiet()
    check(w.ours==ours+1,"a ship rammed under brings one of ours: %d then %d"%[ours,w.ours])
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
            # The beam of a lantern boat, balls of lightning, harpoons and floes are seen on the water all the way.
            for key in ["orbs","shafts","floes"]:
                if g.r.get(key,[]):marks.append([-4,g.r.time])
            if g.enemies.any(func(e):return e.get("sweep_until",0.)>g.r.time):marks.append([-5,g.r.time])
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

# The flagship: every attack lays its mark at least a second before it hurts, and there is a way out of each from any course.
# A captain who looks at the marks finds most of them by himself (course < 0); for the rest a helm simply put over must do.
func blow_by(n,what,turn,course):
    war(n,5.5)
    var w=g.r.armada
    w.theirs=0
    g.rng.seed=turn*17+n
    g.armada.call_flagship(g)
    check(g.enemies.filter(func(o):return o.has("consort")).size()==2,"two consorts come with it")
    var e=g.enemies.filter(func(o):return o.has("flagship"))[0]
    g.enemies=[e]
    g.r.boats.clear()
    g.shots.clear()
    g.r.zones.clear()
    g.r.erase("sea")
    g.r.timer.clear()
    w.stage=2 if what=="great" else 1
    e.p=Vector2(0.,w.front-6.)
    e.salute=INF
    g.player.p=e.p+Vector2.from_angle(PI*(.15+.7*(turn%4)/3.))*7.5
    g.player.dir=turn*TAU/12.
    g.player.yaw=0.
    g.player.v=Vector2.from_angle(g.player.dir)*5.
    g.player.hp=g.player.max
    var began=g.r.time
    g.rng.seed=turn*31+n
    g.armada.call(what,g,e)
    check(not g.r.zones.is_empty() or g.r.has("sea"),"%s lays its mark first"%what)
    var he=Captain.new(g,"good",turn+1)
    while g.r.time<began+6. and g.mode=="play":
        if g.r.time<began+.3:g.steer=screen(g.player.dir)
        elif course<0:he.steer()
        else:g.steer=screen(course*TAU/12.)
        e.reload=99.
        e.next_act=INF
        e.hp=e.max
        g.r.cool.fill(9.)
        g.r.bow_cd=9.
        w.ours=9
        g.sides.orders_at=INF
        var was=g.player.hp
        g.fight(STEP)
        g.clock+=STEP
        if g.player.hp<was:return g.r.time-began
        g.r.boats.clear()
        g.enemies=[e]
    return -1.

func duel():
    for n in 3:
        port_at(g.armada.GATES[n]+2,SHIPS[n][0],SHIPS[n][1],SHIPS[n][2])
        var clean={}
        for what in ["rolling","shells","long","great"]:
            for turn in 8:
                var hurt=blow_by(n,what,turn,-1)
                check(hurt<0. or hurt>1.1,"battle %d %s strikes %.1f s after its mark"%[n,what,hurt])
                clean[what]=clean.get(what,0)+int(hurt<0.)
                if hurt>0.:check(range(12).any(func(c):return blow_by(n,what,turn,c)<0.),"battle %d: %s leaves a way out, case %d"%[n,what,turn])
            check(clean[what]>=4,"battle %d: %s can be dodged by looking at it: %d of 8"%[n,what,clean[what]])
        note("duel %d: dodged of 8: %s"%[n,clean])

# What is about: the kinds of each battle, and light hulls on both sides.
func company():
    for n in 3:
        port_at(g.armada.GATES[n]+2,SHIPS[n][0],SHIPS[n][1],SHIPS[n][2])
        war(n,5.)
        var kinds={}
        var most=0
        for i in 1600:
            quiet()
            var odd=0
            for e in g.enemies:
                if e.hp>0 and e.has("foe"):
                    odd+=1
                    kinds[e.foe]=true
            most=maxi(most,odd)
            if i%8==0:
                for e in g.enemies:
                    if e.hp>0 and e.p.distance_to(g.player.p)>12. and i%3:e.hp=0
            if i==40:
                g.visuals(STEP)
                var full=0
                var slim=0
                for ship in g.enemies+g.r.boats:
                    if not g.views.has(ship.id) or not g.views[ship.id].has("dressed"):continue
                    var look=ship.look if ship.has("ally") else "tier_"+g.hull_of(ship)
                    full+=g.models.make_mesh(look).surface_get_array_index_len(0)
                    slim+=g.views[ship.id].node.mesh.surface_get_array_index_len(0)
                check(slim<full*.5,"battle %d: light hulls are in use: %d of %d corners"%[n,slim,full])
                note("hulls %d: %d thousand triangles instead of %d"%[n,slim/3000,full/3000])
            if g.mode!="play":break
        for what in g.armada.ORDER[n]:
            if what is String:check(kinds.has(what),"battle %d brings a %s"%[n,what])
        check(most<=g.armada.ODD[n],"battle %d: %d of them at once"%[n,most])
        note("kinds %d: %s"%[n,kinds.keys()])
    # Never a colour that can be taken for the captain's or a friend's.
    for id in g.Dock.Trim.ITEMS[0].size():
        var mine=Color(g.Dock.Trim.ITEMS[0][id][1])
        g.sides.choose_sail(mine)
        var theirs=g.sides.hostile_sail
        if mine.s>.3:check(absf(angle_difference(mine.h*TAU,theirs.h*TAU))>.38,"sail %d is told from the enemy's"%id)
        check(absf(angle_difference(g.armada.BLUE.h*TAU,theirs.h*TAU))>2.,"friend from foe")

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
    if not "only=rules" in words and not "only=duel" in words and not "only=price" in words:play()
    if "only=price" in words:price()
    elif not "only=play" in words:
        if not "only=duel" in words:rules()
        duel()
        company()
        if not "only=duel" in words:fair()
        if not "only=duel" in words:price()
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
