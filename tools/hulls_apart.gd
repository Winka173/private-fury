extends SceneTree
# Drives every hull straight at other ships for minutes and measures, with the
# engine's own polygon clipper, how far any two hulls ever sink into each other.
const TOLERANCE=.06
var g
var failed=0
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        failed+=1
        push_error("FAIL "+str(label))

# Independent of the solver: clip the outlines, then take the thinnest width.
func bite(a,b):
    if a.has("round") and b.has("round"):return a.round+b.round-a.ship.p.distance_to(b.ship.p)
    if a.has("round") or b.has("round"):
        var ball=a if a.has("round") else b
        var hull=b if a.has("round") else a
        if Geometry2D.is_point_in_polygon(ball.ship.p,hull.poly):return ball.round
        var best=INF
        for i in hull.poly.size():
            best=minf(best,ball.ship.p.distance_to(Geometry2D.get_closest_point_to_segment(ball.ship.p,hull.poly[i],hull.poly[(i+1)%hull.poly.size()])))
        return ball.round-best
    var worst=0.
    for patch in Geometry2D.intersect_polygons(a.poly,b.poly):
        var thin=INF
        for i in patch.size():
            var edge=patch[(i+1)%patch.size()]-patch[i]
            if edge.length()<.0005:continue
            var n=edge.normalized().orthogonal()
            var low=INF
            var high=-INF
            for q in patch:
                low=minf(low,n.dot(q))
                high=maxf(high,n.dot(q))
            thin=minf(thin,high-low)
        if thin<INF:worst=maxf(worst,thin)
    return worst

func run():
    seed(77)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=77
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    var port=g.dock
    port.path=""
    port.coral.cleared=g.Coral.STAGES
    var worst=0.
    var where=""
    var frames=0
    var contacts=0
    var micro=0
    var peak=0
    var slow=0
    var longest_stop=0.
    var longest_grip=0.
    var clip=0
    var met=0
    var trader=0.
    # Every hull on two ordinary routes, then the kings at a coarse step.
    var plan=[]
    for h in port.HULLS.size():
        plan.append([h,(h*7+3)%g.Coral.STAGES/10*10+(h%9),1/60.,45.])
        plan.append([h,(h*3+1)%8*10+9 if h%7!=6 else [84,89][int(h/7)%2],.05 if h%2 else 1/30.,45.])
    plan.append([7,94,.05,45.])
    plan.append([12,99,1/30.,45.])
    plan.append([7,104,.05,45.])
    plan.append([12,109,1/30.,45.])
    plan.append([7,114,.05,45.])
    plan.append([12,119,1/30.,45.])
    # Level 1 against the ghost ship: nobody sinks, and in this fight he turns solid on top of four escorts.
    plan.append([4,59,1/30.,45.,1,1117])
    # HULLS_ONLY=hull:stage runs one fight.
    var one=OS.get_environment("HULLS_ONLY").split(":")
    if one.size()==2:plan=plan.filter(func(row):return row[0]==int(one[0]) and row[1]==int(one[1]))
    for item in plan:
        var h=item[0]
        if item.size()>5:
            seed(157)
            g.map_seed=item[5]
        port.hull=h
        port.tiers[h]=1+h%5
        port.levels[h]=mini(port.level_cap(h),item[4] if item.size()>4 else item[1]+1)
        g.home()
        g.sail(false,item[1])
        var boss=g.Coral.is_boss(item[1])
        g.r.start=true
        if boss:
            g.r.time=239.9
            g.r.prize_at=INF
        var dt=item[2]
        var still=0.
        var grips={}
        var mark=g.player.p
        for f in int(item[3]/dt):
            g.grant("shield",9.)
            for e in g.enemies:e.hp=maxf(e.hp,e.max*.6)
            var foe=null
            var gap=1e9
            for e in g.enemies:
                if e.p.distance_to(g.player.p)<gap:
                    gap=e.p.distance_to(g.player.p)
                    foe=e
            g.steer=Vector2.from_angle(g.r.time*.4)
            # Cam points south of a tilted view: undo it so the bow really goes for the foe.
            if foe:
                var way=g.player.p.direction_to(foe.p)
                g.steer=Vector2(way.x,way.y*sin(deg_to_rad(g.PITCH))).normalized()
            if f%int(5./dt)==0:g.grant("dash",1.2)
            g.clock+=dt
            g.fight(dt)
            if g.mode!="play":break
            frames+=1
            micro+=g.hulls.cost
            peak=maxi(peak,g.hulls.cost)
            slow+=int(g.hulls.cost>1000)
            contacts+=g.hulls.touching
            g.hulls.gather(g)
            var list=g.hulls.bodies
            var now={}
            for i in list.size():
                for j in range(i+1,list.size()):
                    var a=list[i]
                    var b=list[j]
                    var space=a.ship.p.distance_to(b.ship.p)
                    if space>a.reach+b.reach:continue
                    var deep=bite(a,b)
                    if deep>TOLERANCE:
                        clip+=1
                        if clip<26 and "log" in OS.get_cmdline_user_args():print("CLIP %.2f h%d s%d t%.2f dt%.3f %s r%s/%s | %s r%s/%s crowd%d isle%s"%[deep,h,item[1]+1,g.r.time,dt,a.ship.model,a.ship.role,a.ship.rush>0,b.ship.model,b.ship.role,b.ship.rush>0,list.size(),g.islands.any(func(q):return Vector2(q[0],q[1]).distance_to(a.ship.p)<q[2]+4.)])
                    if deep>worst:
                        worst=deep
                        where="hull %d stage %d t %.1f ids %d %d ranks %d %d"%[h,item[1]+1,g.r.time,a.ship.id,b.ship.id,a.rank,b.rank]
                    if a.rank==0 and b.rank==1 and deep>-.05 and not a.has("round") and not b.has("round") and g.hulls.overlap(a,b,Vector2.ZERO,.03):
                        var key=b.ship.id
                        now[key]=grips.get(key,0.)+dt
                        longest_grip=maxf(longest_grip,now[key])
            grips=now
            for t in g.sea_detail.cargo:
                var hulk=g.hulls.berth(t)
                for a in list:
                    if a.ship.p.distance_to(hulk.ship.p)>a.reach+hulk.reach:continue
                    met+=1
                    var deep=bite(a,hulk)
                    if a.rank==0 and deep>TOLERANCE and "log" in OS.get_cmdline_user_args():print("TRADER %.2f h%d s%d t%.2f dt%.3f trader land %.2f ship land %.2f crowd %d v%s"%[deep,h,item[1]+1,g.r.time,dt,g.islands.map(func(q):return Vector2(q[0],q[1]).distance_to(hulk.ship.p)-q[2]).min() if g.islands else 0.,g.islands.map(func(q):return Vector2(q[0],q[1]).distance_to(a.ship.p)-q[2]).min(),list.size(),g.player.v])
                    if a.rank==0:trader=maxf(trader,deep)
            still=0. if g.player.p.distance_to(mark)>.6 else still+dt
            if still==0.:mark=g.player.p
            if still>1.5 and still<1.5+dt and "log" in OS.get_cmdline_user_args():print("STILL h%d s%d t%.1f foe %s gap%.1f boss%s v%s steer%s dir%.1f isle%s devour%s"%[h,item[1]+1,g.r.time,foe.model if foe else "-",gap,foe.boss if foe else false,g.player.v,g.steer,g.player.dir,g.islands.any(func(q):return Vector2(q[0],q[1]).distance_to(g.player.p)<q[2]+3.),g.r.extra_vortex!=null])
            # The helmsman is blind to land. Only ships count here, and not a ship he has pinned against a shore.
            if foe and g.islands.any(func(q):return Vector2(q[0],q[1]).distance_to(foe.p)<q[2]+2.5):still=0.
            if g.islands.any(func(q):return Vector2(q[0],q[1]).distance_to(g.player.p)<q[2]+4.):still=0.
            longest_stop=maxf(longest_stop,still)
        g.home()
    check(worst<=TOLERANCE,"hulls overlap by %.3f · %s"%[worst,where])
    check(met>50 and trader<=TOLERANCE,"player inside a trader by %.3f, %d meetings"%[trader,met])
    print("HULLS traders met %d steps · deepest %.3f"%[met,trader])
    check(longest_stop<2.5,"player held still for %.1f s"%longest_stop)
    print("HULLS %d hulls · %d fights · %d steps · %d contacts · deepest %.3f (%s) · over tolerance %d"%[port.HULLS.size(),plan.size(),frames,contacts,worst,where,clip])
    print("HULLS longest stop %.2f s · longest rub on one ship %.2f s · most shape tests %d · solver mean %.0f us · peak %d us · %d steps over 1 ms · failed %d"%[longest_stop,longest_grip,g.hulls.peak_tests,float(micro)/frames,peak,slow,failed])
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit(int(failed>0))
