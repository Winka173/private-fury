extends SceneTree
const Game=preload("res://sea.gd")
var g
var errors=0
func _initialize():call_deferred("run")

func verify(ok,label):
    if not ok:
        errors+=1
        push_error(label)

func press(id):
    g.cooldown_ui=0
    g.action(id)

func fight_to_end(seconds):
    var count=0
    var first=-1.
    while count<seconds*20:
        if g.mode=="cards":
            var option=0
            var best=-1
            for j in 3:
                var id=g.r.cards[j][0]
                var value=([10,8,8,2,5,6,4,6,7,1,4,2,1,1,1,3,2,2,2][id])
                if value>best:
                    best=value
                    option=j
            press(["cards",option])
        if g.mode=="branch":press(["branch",1])
        if g.mode=="pact":press(["pact",2])
        if g.mode=="shop":press(["shop",0])
        if g.mode!="play":break
        var goal=g.player.p+Vector2.from_angle(count*.016)*4.
        if g.r.loot:goal=g.r.loot[0].p
        if g.r.event:goal=g.r.event.p
        for e in g.enemies:
            if e.boss:
                if first<0:first=g.r.time
                goal=e.p+Vector2.from_angle(count*.022)*6.
        if g.r.has("beacon"):goal=g.r.beacon
        g.steer=g.player.p.direction_to(goal)
        if g.steer.length()<.1:g.steer=Vector2.RIGHT
        g.fight(.05)
        count+=1
    print("n=",g.r.n," ",g.mode," t=",int(g.r.time)," boss=",int(g.r.time-first) if first>=0 else -1," HP=",g.player.hp," kills=",g.r.kills," lv=",g.r.level," gold=",g.r.gold)

func run():
    seed(183)
    g=Game.new()
    g.test=true
    g.map_seed=351
    root.add_child(g)
    g.set_process(false)
    fight_to_end(27)
    verify(g.d.intro and g.mode=="result","intro")
    press("home")
    press("start")
    g.rng.seed=88
    fight_to_end(330)
    verify(g.d.clear==1 and g.d.hull==0,"first win")
    press("home")
    g.d.clear=10
    g.d.gold=8000
    for i in 3:press("forge")
    g.index=1
    press("wear")
    press("lock")
    var x=g.item()
    press("scrap")
    verify(x in g.d.bag and x.id in g.d.wear,"lock")
    press("buy")
    press("crew")
    verify(g.d.team==[1],"crew")
    press("build")
    press("rank")
    verify(g.d.build[1]==1,"build")
    g.route=9
    press("start")
    g.r.start=true
    g.r.gold=150
    g.r.safe=50
    g.d.relic=0
    g.damage(100000)
    g.fight(.05)
    verify(g.mode=="revive","revive prompt")
    press("revive")
    verify(g.r.revived and g.player.hp>0,"revive")
    var gold=g.d.gold
    g.player.hp=0
    g.fight(.05)
    verify(g.d.gold==gold+100 and g.mode=="result","protected checkpoint")
    press("home")
    g.book.path="user://test_ship_"+str(Time.get_ticks_usec())
    g.start(9)
    g.r.gold=31
    g.r.time=5.
    g.player.p=Vector2(4.,2.)
    g.sample_track()
    g.phase("pause")
    var check=g.Book.new()
    check.path=g.book.path
    check.restore()
    verify(check.pending.get("gold")==31 and check.pending.mode=="pause","save")
    g.book.pending=check.pending
    g.resume_run()
    press("pause")
    verify(g.mode=="play","resume")
    verify(g.r.track.points[-1]==Vector2(4.,2.),"route save and restore")
    g.finish(true)
    verify(g.mode=="victory","endless prompt")
    var safe=g.d.gold
    press("endless")
    verify(g.r.track.endless and not g.d.charts[0].endless,"separate endless route")
    for i in 10:
        g.r.time+=301
        g.schedule()
    verify(g.r.block==10 and g.enemies[-1].model==g.player.model,"clone")
    g.r.gold=137
    g.player.hp=0
    g.phase("revive")
    press("leave")
    verify(g.d.gold==safe+68 and g.d.record>=3000 and not g.r.won,"protected campaign and half endless gold")
    g.begin(9)
    g.finish(true)
    press("endless")
    var before_leave=g.d.gold
    g.r.gold=137
    press("pause")
    press("leave")
    verify(g.d.gold==before_leave+137 and g.r.won,"voluntary endless departure")
    check.restore()
    verify(check.pending.is_empty() and check.d.gold==g.d.gold,"persist settlement")
    for ext in ["",".bak"]:DirAccess.remove_absolute(g.book.path+ext)
    g.book.path=""
    g.home()
    for n in [9,19,29,39,49,59,69,79]:
        g.d.clear=n
        g.begin(n)
        g.rng.seed=100+n
        g.r.limit=8
        g.grant("shield",400)
        fight_to_end(360)
        verify(g.mode=="victory" and g.d.clear==n+1,"boss "+str(n))
        g.home()
    g.d.hull=0
    g.d.rank[0]=3
    g.d.clear=10
    g.d.relic=0
    g.begin(9)
    fight_to_end(800)
    if g.mode=="revive":
        press("revive")
        fight_to_end(300)
    verify(g.mode=="victory","full chapter finale")
    g.d.clear=80
    for n in 80:
        for level in 3:
            g.begin(n,false,level)
            verify(g.r.n==n and g.r.diff==level and g.r.zone==int(n/10.),"route")
    g.begin(79,true,2)
    verify(g.r.hunt and g.r.limit<=300,"hunt")
    for j in 3:
        g.player.p=g.r.tracks[0]
        g.schedule()
    verify(g.r.clues==3 and not g.r.tracks,"hunt clues")
    g.r.time=g.r.limit
    g.schedule()
    var hunter=g.enemies.filter(func(e):return e.boss)
    verify(hunter.size()==1 and hunter[0].zone==7,"hunt boss")
    g.home()
    g.d.clear=30
    press(["tab",2])
    press(["index",1])
    press("place")
    press(["ward",1])
    var before=g.book.stats()[0]
    press(["move",g.home_center])
    verify(g.d.isles.get(1)==1 and g.book.stats()[0]>before,"transfer bonus")
    press(["decorate",4])
    press(["move",g.home_center+Vector2(2.7,0)])
    verify(g.d.decor.size()==1 and not g.placement,"decorate")
    press("undo")
    verify(not g.d.decor,"remove decoration")
    press(["tab",1])
    var hull=g.d.hull
    press(["index",4])
    verify(g.preview_ship()==4 and g.d.hull==hull,"preview separate from selected ship")
    g.home()
    g.start(9)
    for path in 3:
        g.r.lv=[8,8,8,8,8,8,8,8,8,8,8,8,8,8,0,0]
        g.r.reload.fill(0.)
        for j in 8:g.r.branch[j]=path
        g.spawn(8,g.player.p+Vector2(4,0),true)
        g.weapons(.1)
        g.projectiles(.1)
    g.register_cards()
    verify(g.r.evo.size()>=7 and g.r.badges.size()>=6,"combinations")
    for id in [0,2,3,4,5,6,7,9,10]:
        g.event_at(id,g.player.p)
        var old=g.r.done
        for k in 140:
            if g.r.event.is_empty():break
            g.player.p=g.r.event.p
            for e in g.enemies:
                if e.id in g.r.event.defenders:g.hit(e,999999)
            g.encounter(.1)
            if g.mode=="shop":press(["shop",1])
        verify(g.r.done==old+1,"event "+str(id))
    verify(g.book.missions().size()==21,"quests")
    g.home()
    for a in g.sfx:a.stop()
    g.queue_free()
    await create_timer(.35).timeout
    print("QA failures ",errors)
    quit(errors)

