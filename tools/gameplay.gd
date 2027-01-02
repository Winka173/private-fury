extends SceneTree
# Real game loop with a simple helmsman, for a recorded preview. Saves stay off.
var g
var dt=1./30.
func _initialize():call_deferred("run")
func run():
    seed(902)
    # Windows clamps a window to the monitor unless a larger maximum is set.
    var film=Vector2i(int(OS.get_environment("W")),int(OS.get_environment("H")))
    if film.x>0:
        root.max_size=film
        root.size=film
        await process_frame
        await process_frame
    print("PLAY window ",root.size)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    g.ui.desktop=false
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    var port=g.dock
    port.path=""
    port.gold=5200
    port.prints=[70,60,70,60,0,0]
    port.grade=[2,1,2,1,0,0]
    port.coral.diamonds=16
    if OS.get_environment("SEG")=="V":
        # A short fight for judging gunfire frame by frame.
        port.coral.selected=int(OS.get_environment("STAGE")) if OS.get_environment("STAGE")!="" else 5
        if OS.get_environment("EN")!="":port.english=true
        port.coral.cleared=maxi(30,port.coral.selected+1)
        port.hull=int(OS.get_environment("HULL")) if OS.get_environment("HULL")!="" else 5
        port.tiers[port.hull]=3
        port.levels[port.hull]=mini(60,port.coral.selected+1)
        port.kits[port.hull]=[0,2,0]
        # FLAG, WAKE, PROW and SKIN: what the ship wears, by number. See fury/trim.gd.
        for row in [["FLAG","flag"],["WAKE","wake"],["PROW","prow"],["SKIN","skin"]]:
            if OS.get_environment(row[0])!="":port.set(row[1],int(OS.get_environment(row[0])))
        g.home()
        g.test=false
        await roll(10)
        await cast_off()
        for wait in 900:
            if not g.primer.active:break
            await process_frame
        skip_to(float(OS.get_environment("AT")) if OS.get_environment("AT")!="" else 40.,int(OS.get_environment("CROWD")) if OS.get_environment("CROWD")!="" else 3)
        await sail(7. if OS.get_environment("PROBE")!="" else 8.)
        if OS.get_environment("LOW")!="":
            g.player.hp=g.player.max*.13
            await sail(.4)
        if OS.get_environment("SUNK")!="":
            # The hull gives way. Chu Tước comes back up.
            g.player.hp=0
            await sail(.25)
        if OS.get_environment("SALVO")!="":
            # The hull's own salvo, caught a moment after the button.
            for wait in 80:
                if g.near(g.player.p,15.):break
                await sail(.2)
            # WEAK=1: everything near is one shell from sinking.
            if OS.get_environment("WEAK")!="":
                for e in g.enemies:
                    if not e.boss:e.hp=1
            g.r.charge=100.
            g.unleash()
            await sail(float(OS.get_environment("EARLY")) if OS.get_environment("EARLY")!="" else .35)
            await RenderingServer.frame_post_draw
            root.get_texture().get_image().save_png("res://../tmp/probe_%s_a.png"%OS.get_environment("PROBE"))
            await sail(float(OS.get_environment("SALVO")))
        if OS.get_environment("PROBE")!="":
            var m=g.models.ocean
            print("PROBE zone ",g.r.zone," time ",g.r.time," limit ",g.r.limit," storm ",g.storm," night ",g.tides.night," amber ",g.tides.amber)
            await RenderingServer.frame_post_draw
            root.get_texture().get_image().save_png("res://../tmp/probe_%s.png"%OS.get_environment("PROBE"))
            # STRIP=n: that many more pictures of the ship, a tenth of a second apart.
            for k in int(OS.get_environment("STRIP")):
                await sail(.1)
                await RenderingServer.frame_post_draw
                var shot=root.get_texture().get_image()
                var at=g.cam.unproject_position(g.to3(g.player.p,.5))*Vector2(shot.get_size())/g.ui.bounds
                shot.get_region(Rect2i(Vector2i(at)-Vector2i(300,300),Vector2i(600,600)).intersection(Rect2i(Vector2i.ZERO,shot.get_size()))).save_png("res://../tmp/probe_%s_s%d.png"%[OS.get_environment("PROBE"),k])
            for k in ["night","amber","storm","tint","calm","sea_state","region","engagement","aurora"]:print("PROBE ",k," = ",m.get_shader_parameter(k))
    elif OS.get_environment("SEG")=="W":
        # W: the great sea battle, WAR=0..2, AT=seconds fought off camera first, FLAG=1 brings the flagship in, FOR=seconds sailed.
        var war=int(OS.get_environment("WAR"))
        port.coral.cleared=90
        for i in port.tiers.size():
            port.tiers[i]=2+war
            port.levels[i]=mini(port.level_cap(i),[18,46,70][war])
        port.hull=int(OS.get_environment("HULL")) if OS.get_environment("HULL")!="" else [5,10,16][war]
        port.tiers[port.hull]=[2,3,5][war]
        port.levels[port.hull]=[24,52,80][war]
        port.kits[port.hull]=[0,1,3]
        g.home()
        g.test=false
        await roll(6)
        g.sail(false,-1,"armada%d"%war)
        for wait in 900:
            if not g.primer.active:break
            await process_frame
        g.r.start=true
        skip_to(float(OS.get_environment("AT")))
        if OS.get_environment("FLAG")!="":
            g.r.armada.theirs=mini(g.r.armada.theirs,g.armada.GUARD[war])
            for k in g.enemies.size():
                if k>3:g.enemies[k].hp=0
        await sail(float(OS.get_environment("FOR")) if OS.get_environment("FOR")!="" else 40.)
    elif OS.get_environment("SEG") in ["F","H"]:
        # F: a siege, FORT=0..2, ACT=0..6 jumps to that part of the wall. H: the royal hunt, RULER=n jumps to that ruler, LONG=1 for all ten.
        # FOR=seconds sailed.
        port.coral.cleared=90
        port.hull=int(OS.get_environment("HULL")) if OS.get_environment("HULL")!="" else 5
        port.tiers[port.hull]=4
        port.levels[port.hull]=60
        port.kits[port.hull]=[0,1,2]
        g.home()
        g.test=false
        await roll(6)
        var siege=OS.get_environment("SEG")=="F"
        g.sail(false,-1,"fort%d"%int(OS.get_environment("FORT")) if siege else ("hunt10" if OS.get_environment("LONG")!="" else "hunt5"))
        for wait in 900:
            if not g.primer.active:break
            await process_frame
        g.r.start=true
        if siege:
            for i in int(OS.get_environment("ACT")):
                for wait in 200:
                    g.r.siege.wake=minf(g.r.siege.wake,g.r.time)
                    g.fight(.05)
                    if g.siege.target_of(g)!=null:break
                g.siege.target_of(g).hp=1
                g.hit(g.siege.target_of(g),20.)
        else:
            for i in int(OS.get_environment("RULER")):
                g.r.boss_at=g.r.time
                g.chase.beaten(g)
                g.chase.resume(g)
        await sail(float(OS.get_environment("FOR")) if OS.get_environment("FOR")!="" else 40.)
    elif OS.get_environment("SEG")=="A":
        port.coral.cleared=9
        port.coral.selected=9
        port.hull=5
        port.tiers[5]=3
        port.levels[5]=10
        port.kits[5]=[0,2,0]
        g.home()
        g.test=false
        await roll(75)
        await press("shop_fleet",110)
        await press("shop_roster",70)
        g.home()
        await roll(20)
        await cast_off()
        await sail(24.)
        skip_to(100.,3)
        await sail(15.)
        skip_to(239.)
        await sail(40.,true)
        await roll(165)
    elif OS.get_environment("SEG")=="K":
        # A whole voyage from its first second. STOP=stage index from 0, HULL, RANK=tier, FOR=seconds filmed. The hull never falls under a third.
        var stop=int(OS.get_environment("STOP"))
        var ship=int(OS.get_environment("HULL"))
        port.coral.cleared=stop
        port.coral.selected=stop
        port.hull=ship
        port.tiers[ship]=int(OS.get_environment("RANK"))
        port.levels[ship]=mini(port.level_cap(ship),stop+1)
        port.kits[ship]=[0 if stop<20 else 3,1 if stop<20 else 2,1]
        port.grade.fill(clampi(int(stop/25),0,3))
        g.home()
        g.test=false
        await roll(4)
        g.sail(false)
        for wait in 900:
            if not g.primer.active:break
            await process_frame
        for k in int(OS.get_environment("FOR"))/10:
            var sunk=g.r.kills
            var pressed=g.r.salvos
            await sail(10.)
            print("PLAY at ",roundi(g.r.time)," sunk ",g.r.kills-sunk," skill ",g.r.salvos-pressed," near ",g.enemies.filter(func(e):return e.p.distance_to(g.player.p)<14.).size()," hull ",roundi(100.*g.player.hp/g.player.max))
            if g.mode!="play":break
        await roll(60)
    elif OS.get_environment("SEG")=="J":
        # A late sea on film. STOP=stage index from 0, FOR=seconds filmed, BOSS=1 goes straight to the ruler and ends him.
        var stop=int(OS.get_environment("STOP"))
        port.coral.cleared=stop
        port.coral.selected=stop
        port.hull=16
        port.tiers[16]=5
        port.levels[16]=80
        port.kits[16]=[4,5,10]
        port.grade=[3,3,3,3,2,2]
        g.home()
        g.test=false
        await roll(50)
        if OS.get_environment("BOSS")=="":
            # The pages before the sea, turned by hand.
            await press("short",60)
            for page in 4:
                if g.mode=="play" or not g.ui.stage.busy():break
                await tap(Vector2(360,520),110)
        await cast_off()
        for wait in 900:
            if not g.primer.active:break
            await process_frame
        var long=float(OS.get_environment("FOR")) if OS.get_environment("FOR")!="" else 30.
        if OS.get_environment("BOSS")=="":
            skip_to(14.,2)
            await sail(long*.5)
            # The bottle is tipped: wait for the warning, then ride it out on film.
            var guard=0
            while not (g.r.has("tilt") and g.r.tilt.hit-g.r.time<3.2 and g.r.tilt.hit>g.r.time) and g.mode=="play" and guard<4000:
                guard+=1
                g.steer=helm()
                g.fight(.05)
                g.clock+=.05
                g.player.hp=maxf(g.player.hp,g.player.max*.8)
            await sail(long*.5)
            g.finish(false)
            g.home()
            await roll(20)
        else:
            var guard=0
            while not g.enemies.any(func(e):return e.boss and e.hp>0) and g.mode=="play" and guard<14000:
                guard+=1
                g.steer=helm()
                g.fight(.05)
                g.clock+=.05
                g.player.hp=maxf(g.player.hp,g.player.max*.9)
            print("PLAY ruler at ",g.r.time," after ",guard)
            # His health falls in steps, so every part of the fight is seen.
            for part in 4:
                await sail(long*.25)
                for e in g.enemies:
                    if e.boss:e.hp=minf(e.hp,e.max*[.72,.46,.2,.01][part])
            for wait in int(40./dt):
                if g.mode=="result":break
                g.steer=helm()
                await frame()
            await roll(100)
            # The last stage of a story has pages to read; the others only the result.
            if g.ui.buttons.any(func(b):return b[1]=="continue"):
                await press("continue",120)
                for page in 6:await tap(Vector2(360,520),120)
            await roll(60)
    elif OS.get_environment("SEG")=="C":
        # The salvo button on ten hulls, one short fight each.
        port.coral.cleared=75
        for pick in [[6,12],[9,22],[3,4],[13,32],[19,42],[11,52],[14,27],[10,45],[15,62],[18,72]]:
            port.hull=pick[0]
            port.tiers[pick[0]]=3
            port.levels[pick[0]]=mini(60,pick[1]+1)
            port.coral.selected=pick[1]
            g.home()
            g.test=false
            await roll(14)
            await cast_off()
            for wait in 900:
                if not g.primer.active:break
                await process_frame
            skip_to(30.,3)
            g.r.charge=30.
            await sail(2.2)
            for wait in 60:
                if g.near(g.player.p,12.) and not g.r.barrage:break
                await sail(.2)
            g.r.charge=100.
            g.unleash()
            g.r.charge=0.
            await sail(6.)
            g.finish(false)
        g.home()
        await roll(20)
    else:
        port.coral.cleared=58
        port.hull=16
        port.tiers[16]=4
        port.levels[16]=58
        port.kits[16]=[2,1,10]
        port.coral.selected=4
        g.home()
        g.test=false
        await roll(30)
        await press("chart",45)
        for k in 8:await swipe(k)
        for i in range(43,48):
            if port.coral.selected==4 and g.ui.preview_stop==4:await press("stop"+str(i),45)
        await press("route",40)
        await cast_off()
        for wait in 900:
            if not g.primer.active:break
            await process_frame
        skip_to(30.,3)
        await sail(20.)
        g.finish(false)
        g.home()
        port.coral.selected=53
        port.hull=8
        port.tiers[8]=2
        port.levels[8]=40
        await roll(30)
        await cast_off()
        for wait in 900:
            if not g.primer.active:break
            await process_frame
        skip_to(30.,3)
        await sail(12.)
        g.player.hp=g.player.max*.2
        await sail(5.)
        g.player.hp=0
        g.finish(false)
        await roll(150)
    print("PLAY done mode=",g.mode)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]+g.ui.voices.values():a.stop()
    g.test=true
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit()

func frame():
    if g.mode=="pause":g.phase("play")
    g._process(dt)
    await process_frame
func roll(n):
    for i in n:await frame()
func tap(p,n):
    g.ui.contact(3,p,true)
    await roll(3)
    g.ui.contact(3,p,false)
    await roll(n)
func press(key,n):
    for b in g.ui.buttons:
        if b[1]==key:
            g.ui.contact(3,b[0].get_center(),true)
            await roll(5)
            g.ui.contact(3,b[0].get_center(),false)
            break
    await roll(n)

# Never film a menu by accident: say so and start the voyage directly.
func cast_off():
    if g.mode!="play":await press("short",20)
    if g.mode!="play":
        print("PLAY stuck in ",g.mode)
        g.home()
        g.sail(false)
        await roll(20)

func swipe(k):
    var p=Vector2(330,330)
    g.ui.contact(5,p,true)
    for i in 16:
        p.y+=30.*sin(PI*(i+.5)/16.)*1.3
        g.ui.motion(5,p)
        await frame()
    g.ui.contact(5,p,false)
    await roll(26)

func helm():
    var p=g.player.p
    var foe=null
    var best=1e9
    for e in g.enemies:
        var score=e.p.distance_to(p)*(.35 if e.boss else 1.)
        if e.hp>0 and score<best:
            best=score
            foe=e
    var way=Vector2.from_angle(g.player.dir)
    if foe:
        var gap=foe.p-p
        var side=gap.normalized().rotated(PI*.5)
        if side.dot(Vector2.from_angle(g.player.dir))<0:side=-side
        var hold=6.8 if foe.boss else 5.
        way=side+gap.normalized()*clampf((gap.length()-hold)*.30,-.8,1.4)
    for x in g.r.loot:
        var d=x.p-p
        if d.length()<6.5:way+=d.normalized()*.8
    for a in g.islands:
        var d=p-Vector2(a[0],a[1])
        var reach=float(a[2])+3.2
        if d.length()<reach+2.:way+=d.normalized()*3.2*clampf((reach+2.-d.length())/3.,0.,1.)
    way+=Vector2(.12,-.16)
    # A bottle that tips: the bow belongs to the coming crest.
    if g.r.has("tilt") and g.r.tilt.hit>g.r.time and g.r.tilt.hit-g.r.time<1.9:return Vector2.from_angle(g.r.tilt.dir+PI)
    return way.normalized()

func sail(seconds,till_end=false):
    var stick=g.steer
    for i in int(seconds/dt):
        if g.mode=="result":break
        if OS.get_environment("SEG")=="K":g.player.hp=maxf(g.player.hp,g.player.max*.33)
        if OS.get_environment("SEG")=="J":g.player.hp=maxf(g.player.hp,g.player.max*.45)
        stick=stick.lerp(helm(),.14)
        g.steer=stick.limit_length(1.)
        g.ui.drag_id=77
        g.ui.moved=true
        g.ui.anchor=Vector2(360,1010)
        if g.can_salvo() and g.enemies.any(func(e):return e.p.distance_to(g.player.p)<9.):g.unleash()
        if till_end:
            for e in g.enemies:
                if e.boss and i>int(27./dt):e.hp=minf(e.hp,e.max*.02)
        await frame()
    g.ui.drag_id=-1
    g.ui.moved=false

# Time passes off camera between cuts.
func skip_to(t,crowd=0):
    var guard=0
    while (g.r.time<t or g.enemies.filter(func(e):return e.p.distance_to(g.player.p)<10.).size()<crowd and g.r.time<t+60.) and g.mode=="play" and guard<9000:
        guard+=1
        g.steer=helm()
        g.fight(.05)
        g.clock+=.05
        g.player.hp=maxf(g.player.hp,g.player.max*.82)
