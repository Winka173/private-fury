extends RefCounted

func wave_role(g):
    var r=g.r
    var j=r.wave_index
    if r.zone==0:return g.rng.randi_range(0,1)
    return [[1,2,1,0],[4,1,1,2],[4,0,4,1],[1,4,0,2],[1,2,1,4],[5,0,4,1],[4,5,2,8,1,0],[1,4,0,5],[0,4,1,5],[1,0,4,5],[4,0,1,5]][r.zone-1][(j-1)%(6 if r.zone==7 else 4)]

func assign(g,e):
    var r=g.r
    if r.zone==5:e.ambush_until=r.time+2.25
    if r.zone in [2,7] and e.role==4:
        for i in [-1,1]:
            var escort=g.deploy(1,g.player.p+(e.p-g.player.p).rotated(.17*i))
            escort.guard_id=e.id
            escort.protected=r.time+12.
    if r.zone in [4,7] and e.role not in [2,5]:e.secondary=r.time+3.
    if r.zone==7 and e.role in [8,4]:e.third=r.time+5.

func enemy_tick(g,e,dt):
    var r=g.r
    if e.get("poison",0.)>r.time and r.time>=e.get("tick",0.):
        e.tick=r.time+.65
        g.hit(e,3.+r.zone)
        if e.hp<=0:return false
    if e.get("snare",0.)>r.time:return false
    var distance=e.p.distance_to(g.player.p)
    if e.get("ambush_until",0.)>r.time and distance>8.:
        e.v=e.p.direction_to(g.player.p)*4.
        e.p=g.constrain(e.p+e.v*dt,1.3)
        return false
    if e.get("shock_at",INF)<=r.time:
        e.erase("shock_at")
        if g.station_active(e,2):
            e.rush=e.get("rush_for",1.55)
            e.dir=e.strike_dir
    if e.ice<=0 and distance<16. and not g.buff("freeze"):
        var aim=e.p.direction_to(g.player.p)
        if e.get("secondary",INF)<=r.time:
            e.secondary=r.time+7.5
            for j in [-1,0,1]:g.fire(e.p,aim.rotated(.27*j),false,14,-1,6.)
        if e.get("third",INF)<=r.time:
            e.third=r.time+7.
            g.danger(g.player.p+g.player.v*.5,2.7,1.5,28)
    return true

func launch(g,kind,p,life):
    var r=g.r
    r.allies+=1
    var a=g.boat(p,g.player.dir,"azure" if kind in ["wing","ghost"] else "wood",.39 if kind=="wing" else .31,1,-1)
    a.id=-100-r.allies
    a.slot=r.allies%2
    a.side=1 if a.slot else -1
    a.until=r.time+life
    a.behavior=kind
    a.target=0
    a.next=0.
    r.boats.append(a)
    return a

func helpers(g,dt):
    var r=g.r
    for a in r.boats.duplicate():
        if not a.has("behavior"):continue
        var wing=a.behavior=="wing"
        var decoy=a.behavior=="bait"
        var fireboat=a.behavior=="bee"
        var target=g.near(a.p,18.)
        var aim=a.p
        if wing:
            aim=g.player.p+Vector2(-.9,3.65*a.side).rotated(g.player.dir+sin(r.time*.68+a.id)*.36)
        elif fireboat and target:aim=target.p
        elif a.behavior=="ghost" and target:aim=a.p.move_toward(target.p,maxf(0.,a.p.distance_to(target.p)-6.))
        if aim.distance_to(a.p)>.3:
            g.turn_ship(a,a.p.direction_to(aim).angle(),dt,3.6,11.)
            a.v=a.v.lerp(Vector2.from_angle(a.dir)*minf(8.,aim.distance_to(a.p)*2.),1.-exp(-4.*dt))
        else:a.v*=exp(-6.*dt)
        a.p=g.constrain(a.p+a.v*dt,.64)
        if target and not decoy and not fireboat and r.time>=a.next and (not wing or g.buff("wing_burst")):
            a.next=r.time+.85
            a.target=target.id
            for i in (3 if wing else 1):
                g.fire(a.p,a.p.direction_to(target.p).rotated((i-1)*.055 if wing else 0.),true,6.*g.strength()/.13,-1,18.,a)
        if decoy or wing:
            for shot in g.shots:
                if shot.good or shot.life<=0:continue
                var distance=shot.p.distance_to(a.p)
                if decoy and distance<6.:shot.v=shot.p.direction_to(a.p)*shot.v.length()
                if distance<1.25 and r.time>=a.get("block",0.):
                    shot.life=.001
                    shot.v*=.01
                    shot.erase("end_at")
                    g.effect(a.p,"splash")
                    a.block=r.time+.6
                    if decoy:a.until=0.
        if fireboat and target and a.p.distance_to(target.p)<1.65:a.until=0.
        if r.time>=a.until:
            if fireboat or decoy:g.area(a.p,3.7,(22.+r.zone*5.) if fireboat else 18.,0)
            r.boats.erase(a)

func signature(g):
    var r=g.r
    var p=g.player.p
    var aim=r.barrage[-5][1]
    g.say(g.Dock.SALVO_NAMES[g.pilot])
    g.hold_title()
    g.artillery.pyre.shows.salvo(g,g.pilot)
    match g.pilot:
        0:g.heal(roundi(g.player.max*.15))
        1:
            for key in ["aloft","dodge","dash"]:g.grant(key,2.6)
        2,17:
            for key in ["stampede","dodge","dash"]:g.grant(key,2.2 if g.pilot==2 else 2.5)
        3:
            for i in 6:launch(g,"bee",p+Vector2.from_angle(g.player.dir+i*TAU/6.)*3.2,6.)
        4:g.grant("wing_burst",4.)
        5,12:
            r.cool.fill(0.)
            g.grant("rapid",4. if g.pilot==5 else 6.)
        6:
            # The sea itself answers: two rings of foam run out from the hull and throw what they meet.
            r.surge=[p,r.time]
            g.feel.shake=maxf(g.feel.shake,.34)
            for i in 12:g.effect(p+Vector2.from_angle(i*TAU/12.)*(3.1 if i%2 else 5.6),"spout")
            for e in g.enemies:
                if e.hp<=0 or e.boss or e.p.distance_to(p)>9.:continue
                g.hit(e,54.)
                e.v=p.direction_to(e.p)*15.
                e.swell=p.direction_to(e.p)*1.6
                g.chill(e,2.5)
        7:g.grant("shield",4.)
        8:
            for e in g.enemies.duplicate():
                if e.hp<=0 or e.boss or e.hp>=e.max*.6 or e.p.distance_to(p)>14.:continue
                g.hit(e,e.hp*3)
                if r.loot:r.loot.back().p=p
        9:
            var struck=g.enemies.filter(func(e):return e.hp>0 and e.p.distance_to(p)<19.)
            struck.sort_custom(func(a,b):return a.p.distance_squared_to(p)<b.p.distance_squared_to(p))
            for e in struck.slice(0,6):
                r.links.append([p,e.p,r.time+.42])
                g.hit(e,2.*(38.+r.zone*6),1)
        11:
            g.grant("dodge",2.5)
            g.grant("phantom",2.5)
            for i in 3:launch(g,"ghost",p+Vector2.from_angle(g.player.dir+i*TAU/3.)*2.4,5.)
        13:r.extra_vortex=[aim,r.time+5.,false,r.time]
        14:
            g.grant("shield",3.)
            for shot in g.shots.duplicate():
                if shot.good or shot.life<=0 or shot.p.distance_to(p)>9.:continue
                g.fire(shot.p,-shot.v.normalized(),true,shot.damage,-1,13.)
                shot.life=0.
        15:
            var dir=p.direction_to(aim)
            for j in 9:
                var lane=(j%3)-1
                var land=aim+dir.orthogonal()*lane*2.2+dir*(int(j/3)-1)*1.7+Vector2.from_angle(TAU*g.battery.random_unit(g))*.4
                r.barrage.append([p+dir*1.15+dir.orthogonal()*lane*.61,land,r.time+1.7+int(j/3)*.53+(j%3)*.11])
        16:g.grant("freeze",2.5)
        18:
            for i in 3:launch(g,"bait",p+Vector2.from_angle(g.player.dir+i*TAU/3.)*4.,4.)
        20:
            # A roar runs out over the water. Whatever it meets stands still.
            r.surge=[p,r.time,"ffc27a"]
            g.feel.shake=maxf(g.feel.shake,.34)
            g.powder.emit(g,"horn",p,-9.,.62,.9)
            for e in g.enemies:
                if e.hp>0 and e.p.distance_to(p)<10.:g.chill(e,2.)
        22:r.fan_until=r.time+3.
        23,24:g.craft.salvo(g)
        19:
            for i in 24:g.fire(p,Vector2.from_angle(i*TAU/24.),true,18.)

func hard_turn(g):
    var p=g.player.p
    match g.pilot:
        5:
            g.r.cool.fill(0.)
            for side in [-1,1]:
                for i in 3:g.fire(p,Vector2.from_angle(g.player.dir+side*PI*.5+(i-1)*.25),true,8.*g.strength()/.13)
        6:
            g.signal_wave(p,5.,"8ff8ff")
            for e in g.enemies:
                if e.size<.6 and e.p.distance_to(p)<5.:
                    g.hit(e,27.)
                    e.v=p.direction_to(e.p)*15.
                    g.chill(e,1.6)
        11:
            g.grant("dodge",1.)
            g.grant("phantom",1.)
            launch(g,"ghost",p,1.)
        18:launch(g,"bait",p,4.)

func encircle(g,poly):
    var r=g.r
    var center=Vector2.ZERO
    for pt in poly:center+=pt
    center/=poly.size()
    var before=r.kills
    r.in_loop=true
    for e in g.enemies.duplicate():
        if e.hp<=0 or not Geometry2D.is_point_in_polygon(e.p,poly):continue
        if g.pilot==8 and not e.boss and e.hp<e.max*.6:
            g.hit(e,e.hp*3)
            if r.loot:r.loot.back().p=g.player.p
        else:
            g.hit(e,350*g.strength())
            if g.pilot==9:
                r.links.append([center,e.p,r.time+.42])
                g.hit(e,38.+r.zone*6,1)
            if g.pilot==10 and e.hp<=0:g.area(e.p,5.,36.,0)
    r.loop_max=maxi(r.get("loop_max",0),r.kills-before)
    r.in_loop=false
    match g.pilot:
        3:
            for i in 4:launch(g,"bee",g.player.p+Vector2.from_angle(g.player.dir+(i+.5)*PI*.5)*3.2,6.)
        13:r.extra_vortex=[center,r.time+5.,false,r.time]
        19:
            for i in 16:g.fire(g.player.p,Vector2.from_angle(i*TAU/16.),true,18.)

func environment(g,dt):
    var r=g.r
    if r.contract==1 or r.zone==1:g.player.p=g.navigate(g.player,g.player.p+Vector2.DOWN*dt*.61)
    if r.zone==2:g.storm=maxf(.63,g.storm)
    if r.zone==5:r.fog=true
    if r.zone==6:g.player.p=g.navigate(g.player,g.player.p+Vector2.RIGHT*sin(r.time*.6)*dt*.92)
    if r.zone==7:g.player.p=g.navigate(g.player,g.player.p+Vector2.from_angle(r.wind)*dt*1.13)
    # A king asks his own questions. The sea keeps quiet meanwhile.
    if r.boss and r.kind!="deep":r.sea_at=r.time+4.
    if r.time>=r.get("sea_at",13.):
        r.sea_at=r.time+13.
        if r.get("weather",-1)==1:g.danger(g.player.p,4.,1.8,27)
        if r.zone==3:g.danger(g.player.p+g.player.v*.72,3.,2.,17,true)
        if r.zone==4:g.danger(g.player.p+g.player.v*.5,3.,1.8,23)
        if r.zone==8:
            # Three stars, and one of them comes for the ship. Leave its mark and it only wets the deck.
            var course=g.player.v.angle() if g.player.v.length()>1. else g.player.dir
            for i in 3:
                var aim=g.player.p+g.player.v*.55
                if i:aim+=Vector2.from_angle(course+(1.15 if i==1 else -1.15)+g.rng.randf_range(-.3,.3))*g.rng.randf_range(6.5,8.5)
                g.danger(aim,2.5,2.+.4*i,22)
                g.r.zones[-1].star=true
        if r.zone==9:g.kings.sky.overcast(g)
        if r.zone==10:g.kings.jar.tip(g)
        if r.zone==11:g.kings.map.stroke(g)
    if r.has("beacon") and g.player.p.distance_to(r.beacon)<2.45:
        g.grant("light",9.)
        r.erase("beacon")
        g.say("Đã phá sương")
    wing_fire(g)
    if g.pilot in [2,17,20] or "B" in r.sockets and not r.slots[4]:
        for e in g.enemies:
            var pos=(e.p-g.player.p).rotated(-g.player.dir)
            if e.hp<=0 or e.has("fort") or e.get("ram_at",0.)>r.time:continue
            if pos.length()>8.5 or not (g.pilot==17 or r.straight>1.4 or g.buff("stampede")) or not g.hulls.close_to(g,g.player,e,.62):continue
            var blade=g.pilot==17 and absf(pos.y)>absf(pos.x)*.55
            var rush=(r.straight>(1.4 if g.pilot==2 else 2.) or g.buff("stampede")) and pos.x>g.player.size and absf(pos.y)<pos.x
            if not blade and not rush:continue
            g.grant("dodge",.48)
            e.ram_at=r.time+1.6
            var axis=g.player.p.direction_to(e.p)
            g.feel.crash(g,g.player,e,e.p-axis*e.size,axis,1.1)
            g.hit(e,e.max*2 if rush and g.pilot==2 and not e.boss and e.size<.6 else 165.*g.strength())
    helpers(g,dt)

# Vermilion Bird: for three seconds both sides leave fire on the water, and it burns on astern.
func wing_fire(g):
    var r=g.r
    if r.time<r.get("fan_until",0.) and r.time>=r.get("fan_at",0.):
        r.fan_at=r.time+.38
        if not r.has("blaze"):r.blaze=[]
        for side in [-1,1]:
            var spot=g.player.p+Vector2(-.3,side*g.player.size*2.6).rotated(g.player.dir)
            r.blaze.append([spot,r.time,r.time+4.5,g.battery.random_unit(g)*9.])
            # One flash as the wings open. After that the water itself burns.
            if r.fan_until-r.time>2.9:
                g.effect(spot,"burst")
                g.effects[-1].element=0
    if not r.has("blaze"):return
    r.blaze=r.blaze.filter(func(f):return f[2]>r.time)
    if r.time<r.get("scorch_at",0.):return
    r.scorch_at=r.time+.5
    for e in g.enemies.duplicate():
        if e.hp>0 and r.blaze.any(func(f):return f[0].distance_to(e.p)<2.3):g.hit(e,12.,0)

func abilities(g,dt,target):
    var r=g.r
    var p=g.player.p
    if g.pilot==3 and r.time>=r.get("swarm",8.):
        r.swarm=r.time+8.
        launch(g,"bee",p,6.)
    if "T" in r.sockets and r.time>=r.mine_at:
        r.mine_at=r.time+7.
        var stern=p-Vector2.from_angle(g.player.dir)*2.
        if r.slots[5]:launch(g,"bait",stern,5.)
        else:r.mines.append([stern,r.time+14.,16.*g.strength()/.13])
    if "B" in r.sockets and r.slots[4] and r.time>=r.get("prow_cd",0.):
        for e in g.enemies:
            if e.hp>0 and p.distance_to(e.p)<17. and absf(angle_difference(g.player.dir,p.direction_to(e.p).angle()))<.56:
                g.fire(p,p.direction_to(e.p),true,12.*g.strength()/.13)
                r.prow_cd=r.time+2.9
                break
    for id in r.uniques:
        if id==2:g.anchor_sweep(dt,target)
        if id>14 or id in [-1,2,4,5,8,12,14] or r.time<r.ready.get(id,3.):continue
        if id==3:
            r.ready[id]=r.time+9.
            r.mines.append([p,r.time+3.,22.,true])
            continue
        if not target or p.distance_to(target.p)>10.:continue
        r.ready[id]=r.time+8.
        var at=target.p
        var radius=6. if id in [9,10] else 3.8
        g.signal_wave(at,radius,"9be8ff" if id in [1,10,6,13] else ("94ec72" if id in [7,9] else "ffa054"))
        var arc=at
        var count=0
        for e in g.enemies:
            if e.hp<=0:continue
            if id in [6,13]:
                if e.p.distance_to(arc)>8. or count>=(7 if id==13 else 3):continue
                r.links.append([p if not count else arc,e.p,r.time+.32])
                arc=e.p
                count+=1
                g.hit(e,36. if id==13 else 14.,1)
            elif id==11:
                if e.p.distance_to(p)<11. and absf(angle_difference(g.player.dir,p.direction_to(e.p).angle()))<1.15:
                    g.hit(e,31.,0)
                    e.burn=7.
                    g.effect(e.p,"burst")
                    g.effects[-1].merge({"look":"lick","who":e.id})
            elif e.p.distance_to(at)<=radius:
                if id in [1,10]:g.chill(e,3.4 if id==10 else 1.9)
                if id==0:g.hit(e,2.,0)
                if id in [7,9]:e.poison=r.time+5.
                if id==9:
                    e.snare=r.time+2.3
                    r.zones.append({"p":e.p,"radius":0.,"end":r.time+1.6,"hit":0,"ice":false,"arm47":true,"angle47":e.dir})
        g.effect(at,"splash" if id in [1,10,6,13] else "burst")
        g.effects[-1].look="u%d"%id

func depth_tick(g):
    var r=g.r
    if r.time<r.floor*45.:return
    r.floor+=1
    r.gold+=50
    r.blue[g.Coral.turn(g.dock,r.floor-2)]+=6
    if r.floor%5==1:
        r.curses+=1
        r.rough=true
        if r.curses%3==1:r.stats[3]-=5
        elif r.curses%3==2:r.extra_vortex=[g.offshore(6.),r.time+22.,true,r.time]
        else:g.deploy(8,g.offshore())
    g.say("Tầng %d  ·  %d lời nguyền"%[r.floor,r.curses])

# Each rank handles its ship in its own way. Line ships show their side, raiders
# hang on the stern quarter, escorts and elites cut across the bow.
func captain(g,e,dir,distance,side,wish):
    if e.has("foe"):return g.foes.steer(g,e,dir,distance,side,wish)
    if e.rush>0. or e.model.begins_with("beast"):return wish
    var p=g.player.p
    var course=Vector2.from_angle(g.player.dir)
    var lead=p+g.player.v*.8
    match e.role:
        2:
            if distance>6.:wish=e.p.direction_to(lead+course.orthogonal()*side*3.4)
            else:wish=dir.rotated(side*.9)
        1:
            if distance>4.8 and distance<15. and not e.has("guard_id"):
                wish=wish.normalized().lerp(e.p.direction_to(lead-course*3.6+course.orthogonal()*side*4.6),.72)
        4,8:
            if not e.boss and distance>5.4 and distance<15.:
                wish=wish.normalized().lerp(e.p.direction_to(lead+course*5.6+course.orthogonal()*side*1.4),.6)
    # Guns are ready: bring the nearer side to bear.
    if e.reload<.7 and not e.boss and e.role in [0,1,4,6,8] and distance<11. and not e.has("bullion"):
        var tack=dir.orthogonal()
        if tack.dot(Vector2.from_angle(e.dir))<0.:tack=-tack
        wish=wish.normalized()*.35+tack
    var keep=(e.size+g.player.size)*2.5
    if distance<keep and e.role!=2:wish=wish.normalized()-dir*2.*(1.-distance/keep)*1.6
    for w in g.tides.debris:
        var away=e.p-w.pos
        if w.age<w.span*.4 and away.length_squared()<9.:wish+=away.normalized()*.7
    return wish

# A volley is announced: the lane is fixed when the ports open, the shot follows it.
func cleared_to_fire(g,e,dir,distance):
    var r=g.r
    if e.boss:return true
    # The later seas' own kinds have their own weapons, see fury/foes.gd.
    if e.has("foe"):return false
    if e.role in [2,3,5,7,9]:return distance<(10. if e.role==2 else 17.)
    if e.role==6:return true
    if distance>14.:return false
    var beam=absf(Vector2.from_angle(e.dir).cross(dir))
    if not e.has("ready_at"):e.ready_at=r.time
    if beam<.62 and r.time-e.ready_at<2.4:return false
    e.erase("ready_at")
    var guns=g.battery.complement(g,e).x+int(r.get("stop",0)>9)
    e.aim_for=1.1 if r.get("stop",0)<3 else (.95 if r.get("stop",0)<10 else .8)
    e.aim_at=r.time+e.aim_for
    # Green crews shoot at where you were. From the fourth stage they lay the lane where
    # you will be if you hold your course: leave it, and the volley is wasted.
    var lead=minf(1.7,.4+distance/7.5)*g.rng.randf_range(.25,1.)
    if r.get("stop",0)>2:lead=minf(2.3,e.aim_for*.8+distance/6.8)*g.rng.randf_range(.72,1.02)
    var bend=clampf(g.player.get("yaw",0.),-1.2,1.2)*lead*.38
    e.aim_dir=e.p.direction_to(g.player.p+(g.player.v*lead).rotated(bend if r.get("stop",0)>2 else 0.)).angle()
    e.aim_wide=.105*maxi(0,guns-1)+.075
    return true

func wind_charge(g,e,seconds):
    e.shock_at=g.r.time+.8
    e.rush_for=seconds
    e.strike_dir=e.p.direction_to(g.player.p+g.player.v*.55).angle()
    g.powder.emit(g,"horn",e.p,-15.,1.5,.8)

# The sea never goes quiet for long, and nothing is lost astern for good.
func pulse(g,dt):
    var r=g.r
    var close=false
    for e in g.enemies:
        if e.hp<=0:continue
        var gap=e.p.distance_to(g.player.p)
        if gap<11.5:close=true
        elif gap>19. and not e.boss and not e.has("fort") and not e.has("until") and not e.has("escape_course") and not e.has("yielded"):
            e.p=g.approach_point(g.offshore(12.),.8)
            e.approaching=true
            e.v=e.p.direction_to(g.player.p)*6.
            e.dir=e.v.angle()
            e.erase("shock_at")
            e.erase("aim_at")
    r.calm=0. if close else r.get("calm",0.)+dt
    # After every fourth wave the sea is allowed to lie still for a few seconds.
    if r.calm>(2.2 if r.time<r.get("lull",0.) else .6) and r.time<r.limit:
        r.calm=-1.6
        r.next_wave=minf(r.next_wave,r.time)
        # The screen is tall. A sail over the beam is here in half the time.
        r.abeam=true
    stream(g,dt)
    # The streaks on the water show the wind. One line, once, says what it is worth.
    if not r.has("wind_told") and r.time>22. and r.get("breeze",0.)>.8 and r.get("stop",0)>0 and g.remaining<=0.:
        r.wind_told=true
        g.say("Xuôi gió  ·  Tàu chạy nhanh hơn")

# A fast current with coins in it. Ride it to outrun a hunter or to catch a prize.
func stream(g,dt):
    var r=g.r
    if r.kind=="demo":return
    if not r.has("stream"):
        if r.time<r.get("stream_at",17.) or r.boss or r.fork or r.time>r.limit-12.:return
        var way=g.player.dir+g.rng.randf_range(-.5,.5)
        for k in 9:
            var turn=way+ceilf(k*.5)*.5*(1. if k%2 else -1.)
            var axis=Vector2.from_angle(turn)
            var start=g.player.p+Vector2.from_angle(g.player.dir)*3.4
            var clear=true
            for u in [2.,7.,12.,17.]:
                if g.constrain(start+axis*u,1.8).distance_to(start+axis*u)>.05:clear=false
            if not clear:continue
            r.stream={"p":start,"dir":turn,"span":18.,"wide":1.9,"born":r.time,"until":r.time+12.}
            for i in 5:
                r.loot.append({"id":0,"p":start+axis*(4.+3.2*i)+axis.orthogonal()*.7*sin(i*1.9),"count":1,"dropped":r.time,"gun":0,"plans":0,"elite":false,"hold":0.,"coin":r.time+13.})
            g.say("Dòng chảy xiết  ·  Lướt theo để nhặt vàng")
            break
        if not r.has("stream"):r.stream_at=r.time+4.
        return
    var s=r.stream
    if r.time>s.until:
        r.erase("stream")
        r.stream_at=r.time+15.
        return
    var axis=Vector2.from_angle(s.dir)
    var local=(g.player.p-s.p).rotated(-s.dir)
    if local.x>0. and local.x<s.span and absf(local.y)<s.wide and g.player.v.dot(axis)>1.:
        g.player.p=g.navigate(g.player,g.player.p+axis*3.4*dt)
