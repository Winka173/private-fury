extends SceneTree

var g
var shots=false
var failed=false

func _initialize():
    call_deferred("run")

func check(condition,label):
    if not condition:
        failed=true
        push_error("FAIL "+label)
    else:print("OK ",label)

func snap(label):
    if not shots:return
    g.visuals(.016)
    g.ui.queue_redraw()
    await process_frame
    await process_frame
    await RenderingServer.frame_post_draw
    var path=ProjectSettings.globalize_path("res://../tmp/fury/"+label+".png")
    check(root.get_texture().get_image().save_png(path)==OK,label)

func run():
    shots="shots" in OS.get_cmdline_user_args()
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=351
    root.add_child(g)
    g.set_process(false)
    await process_frame
    await snap("port")
    g.ui.select_item("slot0")
    await snap("gear")
    g.ui.select_item("equip2")
    g.ui.select_item("ship1")
    var hull_view=g.views[g.player.id].node
    check(hull_view.has_node("Archer5") and not hull_view.has_node("Archer6") and hull_view.has_node("port_3_1") and not hull_view.has_node("port_4_1"),"one cannon per side, six archers")
    check(g.dock.kits[0][0]==2 and g.player.armament.y==6,"independent kits")
    g.ui.select_item("ship0")
    g.ui.select_item("slot0")
    g.ui.select_item("equip0")
    g.sail(false)
    await snap("play")
    if shots:
        g.ui.desktop=false
        await g.prime_mobile()
        check(g.primer.completed and not g.primer.active and g.r.time==0. and not g.shots and not g.effects,"preparation leaves gameplay untouched")
        g.ui.desktop=true
    g.ui.contact(1,Vector2(200,800),true)
    g.ui.motion(1,Vector2(205,803))
    check(g.steer==Vector2.ZERO,"tap jitter filtered")
    g.ui.motion(1,Vector2(200,710))
    g.fight(.04)
    check(g.r.start,"start on drag")
    g.ui.contact(1,Vector2(200,710),false)
    check(g.steer==Vector2.ZERO,"release")
    g.gain_charge(100.)
    check(g.r.charge==0,"normal damage does not charge")
    g.gain_charge(9.,"graze")
    g.gain_charge(25.,"loop")
    check(g.r.charge==34.,"maneuver charge")
    var e=g.enemies.front()
    g.hit(e,999.)
    g.player.p=e.p
    g.salvage(.1)
    check(g.r.boxes==1 and g.r.boost.max()==2,"first pickup Wood")
    var elite=g.spawn(8,g.player.p)
    g.hit(elite,999.)
    g.salvage(.6)
    check(g.r.boxes==1,"elite hold")
    g.salvage(.45)
    check(g.r.boxes==2 and elite.manifest in g.r.kit.slice(0,2),"elite swap")
    var journal=g.dock.journal
    journal.sample(1000)
    journal.sample(31000)
    journal.sample(181000)
    g.finish(false)
    g.finish(true)
    var last=journal.entries.back()
    check(journal.entries.size()==1 and last.result==0 and last.peak==150 and last.p95==150 and last.slow==1,"journal captures wall frames and one loss")
    check(g.dock.gold==6 and g.dock.voyages==1 and g.dock.prints.reduce(func(a,b):return a+b)==2,"loss banks prints once")
    g.home()
    for challenge in [false,true]:
        g.dock.hull=int(challenge)
        g.sail(challenge)
        g.grant("shield",400.)
        var saw_king=false
        for k in 3750:
            g.steer=Vector2.from_angle(.7*g.r.time)
            g.clock+=.1
            g.age_effects(.1)
            if g.r.fork:g.player.p=g.r.fork[1]
            g.fight(.1)
            if g.mode!="play":break
            if k==139 and not challenge:await snap("sea")
            if g.r.fork and not challenge:await snap("fork")
            if g.r.boss:
                if not saw_king:
                    saw_king=true
                    await snap("boss")
                for enemy in g.enemies:
                    if enemy.boss:g.hit(enemy,4.)
        print("trial ",challenge," ",g.mode," ",g.r.time," hp ",g.player.hp," kills ",g.r.kills," boxes ",g.r.boxes)
        check(g.mode=="result" and g.r.get("won",false) and g.r.stage==2+int(challenge) and g.r.rough and saw_king==challenge,"voyage "+str(challenge))
        if not challenge:await snap("results")
        g.home()
    check(journal.entries[0].next==2 and journal.entries.back().next==0,"via port and no replay yet")
    check(journal.entries.back().boss==240 and "Dữ" in journal.entries.back().path,"king and fork history")
    g.ui.select_item("journal")
    await snap("journal")
    g.ui.select_item("older")
    check(g.ui.page==1,"journal navigation")
    g.action("back")
    var shared=g.Dock.new()
    shared.journal.entries=journal.entries.duplicate(true)
    shared.path="user://fury-test-%s.cfg"%OS.get_process_id()
    shared.hull=1
    shared.kits[1][0]=0
    shared.prints[0]=12
    check(shared.upgrade(0) and not shared.upgrade(0),"shared quality")
    var snapshot=journal.entries.duplicate(true)
    shared.journal.pending=true
    check(shared.save()==OK,"save")
    check(shared.journal.entries.size()==3 and shared.journal.pending and shared.journal.entries==snapshot,"saving preserves history and replay attribution")
    var loaded=g.Dock.new()
    loaded.path=shared.path
    loaded.restore()
    check(loaded.grade[0]==1 and loaded.hull==1 and loaded.kits[1][0]==0 and loaded.prints[0]==0,"reload")
    check(loaded.journal.entries.size()==3 and loaded.journal.entries==snapshot and not loaded.journal.pending,"reload history without attributing a new session")
    check(loaded.journal.entries.size()==3 and loaded.journal.entries.back().boss==240 and loaded.journal.entries.front().peak==150,"saved timings survive from first to last voyage")
    DirAccess.remove_absolute(ProjectSettings.globalize_path(shared.path))
    g.sail(true)
    for i in 3:g.gain_charge(9.,"graze")
    g.visuals(.02)
    check(g.buff("aloft"),"Eagle flight")
    g.r.start=true
    for i in 2:
        g.ui.contact(1,Vector2(307,885),true)
        g.ui.contact(1,Vector2(307,885),false)
    check(not g.buff("sail_cd"),"double tap no longer works the sails")
    for key in ["dodge","hurt","shield"]:g.r.timer.erase(key)
    var before=g.player.hp
    g.damage(5.)
    check(g.buff("sail_cd") and g.buff("dodge") and g.player.hp<before,"sails slip away after a hit")
    g.gain_charge(100.,"loop")
    var center=Vector2(g.ui.bounds.x-112,g.ui.bounds.y-137)
    g.ui.buttons=[[Rect2(center-Vector2.ONE*78,Vector2.ONE*156),"blast"]]
    g.ui.contact(1,center,true)
    g.ui.motion(1,center-Vector2(60,55))
    check(g.steer.length()>.6 and not g.r.barrage,"drag through charged button")
    g.ui.contact(2,center,true)
    g.ui.contact(2,center,false)
    check(g.r.barrage.size()==9 and g.r.charge==0 and g.ui.drag_id==1,"second finger fires without interrupting steer")
    g.ui.contact(1,center,false)
    g.action("back")
    check(g.mode=="pause","pause")
    g.action("back")
    check(g.mode=="play","resume")
    g.action("back")
    g.ui.select_item("home")
    check(journal.entries.back().result==2 and g.dock.voyages==3,"abandon with no reward")
    g.sail(false)
    g.r.time=90.
    g.choose_passage()
    g.finish(true)
    check(journal.entries.back().path=="Tự vào luồng êm","timeout distinct from deliberate choice")
    g.ui.select_item("again")
    check(journal.entries.back().next==1,"direct replay")
    for i in 11:journal.record(g,2)
    check(journal.entries.size()==10,"bounded local history")
    g.home()
    for hull in 2:
        g.dock.hull=hull
        g.home()
        g.sail(true)
        for k in 4200:
            g.steer=Vector2.from_angle(.69*g.r.time)
            g.clock+=.1
            g.age_effects(.1)
            if g.can_salvo():g.unleash()
            g.fight(.1)
            if g.mode!="play":break
        print("unassisted hull=",hull," time=",g.r.time," won=",g.r.won," hp=",g.player.hp," kills=",g.r.kills," boxes=",g.r.boxes," loops=",g.r.loops," grazes=",g.r.grazes)
        g.home()
    await coral_tests()
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.35).timeout
    g.queue_free()
    await process_frame
    quit(int(failed))


func coral_tests():
    var trial=g.dock
    var snapshot=trial.kits.duplicate(true)
    g.ui.select_item("switch")
    var port=g.dock
    var story=port.coral
    var ui=g.ui
    seed(351)
    check(port!=trial and port.hull==0 and port.kits[0]==[0,0,-1],"campaign starts with a separate inventory")
    await snap("campaign")
    ui.select_item("chart")
    await snap("chart")
    ui.select_item("stop9")
    ui.select_item("route")
    check(ui.sheet=="chart" and story.selected==0,"locked stop preview only")
    ui.select_item("back")
    ui.select_item("ship1")
    ui.select_item("slot0")
    ui.select_item("equip1")
    check(port.hull==0 and port.kits[0][0]==0,"locked hull and gun")
    ui.select_item("back")
    ui.select_item("slot2")
    await snap("uniques")
    ui.select_item("back")
    for i in 2:
        ui.select_item("short")
        g.r.blue[0]=1
        g.finish(false)
        if i==1:await snap("hint")
        g.home()
    check(story.losses==2 and story.cleared==0 and port.prints[0]==2,"consecutive losses bank plans only")
    var seen={}
    for i in 10:
        if i==1:
            ui.select_item("slot1")
            ui.select_item("equip1")
        if i==2:ui.select_item("ship1")
        if i==6:
            ui.select_item("slot2")
            ui.select_item("equip1")
        if i==9:
            ui.select_item("chart")
            await snap("chart-king")
            ui.select_item("route")
        check(story.selected==i and story.cleared==i,"next route "+str(i+1))
        ui.select_item("short")
        if i==0:await snap("sail")
        var phases=0
        for frame in 4800:
            g.steer=Vector2.from_angle(.69*g.r.time)
            g.clock+=.1
            g.age_effects(.1)
            if g.can_salvo():g.unleash()
            g.fight(.1)
            if g.r.prize_at==INF and phases<g.r.stage:
                phases+=1
                var event_id=g.Coral.ROUTES[i][5][phases-1]
                if not seen.has(event_id):
                    seen[event_id]=1
                    if event_id==0:await snap("rescue")
            if g.mode!="play":break
            if i==4 and frame==275:await snap("vortex")
            if i==9 and frame==2480:await snap("king")
        print("campaign ",i+1," t=",g.r.time," won=",g.r.won," hp=",g.player.hp," kills=",g.r.kills," events=",phases," broken=",g.r.broken)
        check(phases==(3 if i==9 else 2),"all events "+str(i+1))
        if not g.r.won:
            print("retry with shield ",i+1)
            if g.mode=="play":g.finish(false)
            ui.select_item("again")
            g.grant("shield",500.)
            g.r.time=g.r.limit
            g.steer=Vector2.RIGHT
            g.fight(.1)
            for e in g.enemies:
                if e.boss:g.hit(e,9999.)
            # The king takes a few seconds to go down.
            for k in 60:
                if g.mode=="play":g.fight(.1)
        check(g.mode=="result" and g.r.won and story.cleared==i+1,"route cleared "+str(i+1))
        if i==2:await snap("unlock")
        if i==9:await snap("victory")
        if i<9:ui.select_item("continue")
        else:g.home()
        check(story.owns(0)==(i>=2) and story.owns(1)==(i>=5) and story.owns(2)==(i==9),"unique unlocks "+str(i+1))
    check(seen.size()==5 and story.diamonds==5,"five encounters and first crown")
    ui.select_item("feats")
    await snap("feats")
    ui.select_item("back")
    g.sail(true,9)
    var king=g.spawn(8,g.player.p+Vector2(4,0),true)
    king.dir=.5
    var bow=king.p+Vector2.from_angle(king.dir)*1.98
    g.hit(king,50.,-1,bow,Vector2.RIGHT)
    g.hit(king,10.,-1,bow,Vector2.RIGHT)
    check(king.parts==[48.,64.,0.] and g.r.loot.size()==1,"bow can break first exactly once")
    # A king asks one question at a time. A wrecked station takes its attacks with it.
    g.boss_move(king,Vector2.RIGHT)
    var script=func():return g.kings.script_for(g,king).map(func(a):return a[1])
    check(king.rush<=0 and not 2 in script.call() and 0 in script.call() and 1 in script.call(),"lost ram retains both guns")
    g.hit(king,72.,-1,king.p,Vector2.RIGHT)
    g.shots.clear()
    g.boss_move(king,Vector2.RIGHT)
    check(g.r.broken==2 and not 1 in script.call() and 0 in script.call(),"center disables fan")
    g.hit(king,60.,-1,king.p-Vector2.from_angle(king.dir)*2.,Vector2.RIGHT)
    g.shots.clear()
    g.boss_move(king,Vector2.RIGHT)
    check(g.r.loot.size()==3 and script.call().all(func(i):return i==-1),"stern disables kegs")
    g.r.loops=5
    g.r.treasures=3
    g.r.grazes=20
    g.finish(true)
    check(story.diamonds==5 and story.cleared==10 and story.owns(3) and story.owns(4) and story.owns(5),"feat unlocks and no duplicate first clear")
    g.home()
    ui.select_item("slot2")
    ui.select_item("equip5")
    port.path="user://fury-story-test-%s.cfg"%OS.get_process_id()
    check(port.save()==OK,"story save")
    var restored=g.Dock.new()
    restored.campaign()
    restored.path=port.path
    restored.restore()
    check(restored.kits==port.kits and restored.coral.feats==story.feats and restored.coral.cleared==10 and restored.coral.diamonds==5 and restored.coral.crowns==2,"load campaign after restart")
    DirAccess.remove_absolute(ProjectSettings.globalize_path(port.path))
    port.path=""
    for item in [2,3,4,5]:
        ui.select_item("slot2")
        ui.select_item("equip"+str(item))
        g.sail(false,0)
        g.enemies.clear()
        g.r.time=4.
        g.r.start=true
        var target=g.spawn(0,g.player.p+Vector2(3,0))
        target.max=100
        target.hp=100
        match item:
            2:
                g.guns(.05)
                g.guns(.05)
                check(g.r.has("sweep") and target.hp<100 and g.r.sweep.hit.size()==1,"anchor sweep hits once")
                await snap("anchor")
            3:
                g.guns(.05)
                g.r.time=7.1
                g.guns(.05)
                check(g.r.mines.size()==5,"mother mine scatters five charges")
            4:
                g.fire(g.player.p+Vector2(-.8,1.54),Vector2.RIGHT,false,17.,-1,6.)
                g.projectiles(.1)
                check(g.shots.size()==1 and g.shots[0].good and g.shots[0].v.x<0 and g.r.grazes==1,"mirror converts incoming shell")
            5:
                target.hp=20
                g.hostile(target,.05)
                g.hostile(target,.05)
                check(g.r.loot.size()==1 and target.has("yielded") and not g.r.kills,"surrender without detonation or duplicate loot")
        g.home()
    g.sail(false,0)
    g.enemies.clear()
    for i in 5:
        var e=g.spawn(1,g.player.p+Vector2(i,5))
        e.magazine=40.
    g.hit(g.enemies.front(),100)
    check(g.r.kills==5 and g.r.gold==180 and g.r.chains_won==1 and g.chain_slow>0.,"five powder ships reward once")
    g.home()
    ui.select_item("switch")
    check(g.dock==trial and trial.kits==snapshot,"trial equipment remains independent")
