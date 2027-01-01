extends SceneTree
const English=preload("res://fury/english.gd")
# Achievements, the collection and Play Games: what counts, what is paid, what a save keeps, and what is sent.
const Goals=preload("res://fury/goals.gd")
var g
var port
var failed=0
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        failed+=1
        push_error("FAIL "+str(label))

func new_port():
    var p=g.Dock.new()
    p.campaign()
    p.path=""
    return p

func reset():
    g.home()
    port.goals=Goals.new()
    port.goals.load_from(ConfigFile.new(),port)
    g.ui.toasts.clear()

# What a counter gained since the last look.
var was={}
func grown(key):return port.goals.tally.get(key,0)-was.get(key,0)

# One voyage of a kind, ended with these numbers.
func voyage(kind,stop,won,numbers={}):
    g.home()
    if kind=="story":port.coral.selected=stop
    g.sail(false,stop if kind in ["story","elite"] else -1,kind)
    check(g.mode=="play" and g.r.kind==kind,"%s sails"%kind)
    g.r.start=true
    for i in 3:g.fight(.05)
    for k in numbers:g.r[k]=numbers[k]
    g.finish(won)

func tables():
    var ids=[]
    var points=0
    var gems=0
    for d in Goals.DEEDS:
        check(not d[0] in ids,"achievement %s is there once"%d[0])
        ids.append(d[0])
        check(d[5].size()==d[6].size() and d[5].size() in [1,2,3],"%s has a prize for every step"%d[0])
        for i in range(1,d[5].size()):check(d[5][i]>d[5][i-1],"%s climbs"%d[0])
        check(d[7]%5==0 and d[7]>=5 and d[7]<=200 or d[7]==0 and g.league.BADGES.get(d[0],"x")=="","%s points"%d[0])
        # Play Games takes 1000 points in all, and the first 52 use every one. A row without an id is not on the console yet.
        if g.league.BADGES.get(d[0],"")!="":points+=d[7]
        for n in d[6]:gems+=n if n is int else Goals.SAIL_GEMS
        check(g.league.BADGES.has(d[0]),"%s has a place for its Play Games id"%d[0])
        var k=g.league.shrink(d)
        check(g.league.steps(d)<=10000 and d[5].all(func(n):return n%k==0),"%s fits Play Games"%d[0])
        for s in [d[2],d[3]]:check(English.new().LABELS.has(s),"English for '%s'"%s)
        check(d[3].count("%s")==int(d[5].size()>1),"%s says its number"%d[0])
        for s in [d[3],English.new().label(d[3])]:check(s.count("%")==int(d[5].size()>1) and s.count("%s")==s.count("%"),"%s can be filled in: %s"%[d[0],s])
        check(has_art(d[1]),"%s has a picture"%d[0])
    check(ids.size()>=40 and ids.size()<=62+g.Coral.STAGES/10 and g.league.BADGES.size()==ids.size(),"%d achievements"%ids.size())
    check(points<=1000,"%d points"%points)
    check(gems>=400 and gems<=520+3*g.Coral.STAGES,"%d diamonds in all"%gems)
    var Lore=Goals.lore()
    var keys=[]
    for p in Lore.PAGES:
        check(p.size()==6 and not p[1] in keys,"page %s is there once"%p[1])
        keys.append(p[1])
        check(has_art(p[2]),"page %s has a picture: %s"%[p[1],p[2]])
        check(p[3]=="Kraken" or p[3]=="Leviathan" or p[3]=="Atlantis" or English.new().label(p[3])!=p[3],"English for the name '%s'"%p[3])
        for s in [p[4],p[5]]:
            var left=English.new().label(s)
            check(s=="" or left!=s,"English for '%s'"%s)
        check(English.new().LABELS.has(p[5]),"English story for %s"%p[1])
    for pair in [["ship",g.Dock.HULLS.size()],["king",g.Coral.BOOK.BOSSES.size()],["gun",4],["unique",15],["water",g.Coral.BOOK.SEAS.size()],["sea_ev",5]]:
        for i in pair[1]:check(pair[0]+str(i) in keys,"a page for %s%d"%pair)
    for sea in g.tidings.OFFERS:
        for id in sea:check("sea_"+id in keys,"a page for the offer %s"%id)

func has_art(art):
    for name_of in art.split("+"):
        if name_of.begins_with("hull"):continue
        if name_of.begins_with("foe") and name_of.trim_prefix("foe").is_valid_int():
            if int(name_of.trim_prefix("foe"))<g.foes.KINDS.size() and ResourceLoader.exists("res://art/fury_foes_big.png"):continue
            return false
        if not ResourceLoader.exists("res://art/ui/%s.png"%name_of) and not ResourceLoader.exists("res://art/paint/%s.png"%name_of):return false
    return true

func fresh_save():
    var p=new_port()
    p.goals.load_from(ConfigFile.new(),p)
    check(p.goals.done(p)==0 and p.goals.waiting(p)==0,"a new save has nothing done")
    check(p.goals.news(p).is_empty(),"a new save has no news")
    # The sloop, the cannon and the first bay are there from the start.
    check(p.goals.opened(p)==4,"a new save opens four pages, the first bow among them: %d"%p.goals.opened(p))
    check(not p.goals.opens(p,"ship1") and not p.goals.opens(p,"unique0") and not p.goals.opens(p,"water1"),"the rest is shut")
    check(p.goals.claim(p,"wins").gems==0 and p.coral.diamonds==0,"nothing to collect")

# A save written before achievements existed.
func old_save():
    var path="user://goals-test-%d.cfg"%OS.get_process_id()
    var old=ConfigFile.new()
    for pair in [["cleared",46],["selected",46],["diamonds",9],["crowns",3],["medals",[3,1,1,1,0,0,0,0,0]],["feats",[5,20,1]],["daily_wins",8],["daily_day",5],["daily_best",11480]]:old.set_value("coral",pair[0],pair[1])
    for pair in [["gold",5200],["voyages",130],["wins",71],["hull",0]]:old.set_value("dock",pair[0],pair[1])
    old.set_value("fleet","tiers",[3,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1])
    old.save(path)
    var p=new_port()
    p.path=path
    p.restore()
    var book=p.goals
    check(p.coral.cleared==46 and p.coral.diamonds==9,"the old save loads")
    for row in [["sea0",1],["sea3",1],["sea4",0],["wins",2],["trips",2],["tier",2],["daily",1],["day_score",1],["rich",1],["fleet",1]]:
        check(book.reached(p,Goals.row(row[0]))==row[1],"old save: %s stands at %d"%[row[0],book.reached(p,Goals.row(row[0]))])
    check(book.news(p).is_empty(),"what was already done is not announced")
    check(book.waiting(p)>5,"what was already done can be collected")
    for key in ["king0","king3","ship2","unique8","water4","foe_big","foe_ram","sea_ev3","sea_bottle","sea_narwhal"]:check(book.opens(p,key),"old save opens %s"%key)
    for key in ["king4","king9","ship16","unique14","water5","foe_ambush","sea_vent"]:check(not book.opens(p,key),"old save keeps %s shut"%key)
    # Collect one, write, read, and take the way through the cloud: the same text put in another file.
    var gems=p.coral.diamonds
    var got=book.claim(p,"wins").gems
    check(got==6 and p.coral.diamonds==gems+6 and book.claim(p,"wins").gems==0,"two steps are paid once: %d"%got)
    check(p.save()==OK,"the save is written")
    var text=FileAccess.get_file_as_string(path)
    var f=FileAccess.open(path,FileAccess.WRITE)
    f.store_string(text)
    f.close()
    var q=new_port()
    q.path=path
    q.restore()
    check(q.goals.paid==book.paid and q.goals.seen==book.seen and q.goals.tally==book.tally and q.goals.told==book.told,"the save text carries the book whole")
    check(q.goals.claim(q,"wins").gems==0 and q.coral.diamonds==gems+6,"still paid once after a load")
    check(q.goals.news(q).is_empty(),"and not announced again")
    # A row the save has never heard of starts quietly where it stands.
    q.goals.told.erase("trips")
    q.save()
    var s=new_port()
    s.path=path
    s.restore()
    check(s.goals.news(s).is_empty(),"a later achievement is not announced to an old hand")
    # Nonsense in a save does no harm.
    var bad=ConfigFile.new()
    bad.set_value("goals","paid",{"wins":99,"x":"y",3:4})
    bad.set_value("goals","seen",[1,2])
    bad.set_value("goals","tally","no")
    var t=new_port()
    t.goals.load_from(bad,t)
    check(t.goals.paid.wins==3 and t.goals.seen.is_empty() and t.goals.tally.is_empty(),"a damaged section is cleaned")
    DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func counters():
    port.coral.cleared=g.Coral.STAGES
    port.cycle.claims=0
    port.cycle.awarded=-1
    reset()
    var book=port.goals
    was=book.tally.duplicate()
    voyage("story",4,true,{"kills":21,"grazes":17,"loops":4,"salvos":3,"boxes":12,"boarded":2,"rams":5,"calls_done":2,"treasures":1,"chains_won":1,"gold":300,"loop_max":4,"chosen":[1]})
    for row in [["kills",21],["grazes",17],["loops",4],["salvos",3],["boxes",12],["boarded",2],["rams",5],["calls",2],["treasures",1],["chains",1],["trips",1],["wins",1],["rough",1],["intact",1],["kings",0]]:check(grown(row[0])==row[1],"%s counts %d of %d"%[row[0],grown(row[0]),row[1]])
    check(grown("gold")==g.r.paid and g.r.paid>0,"gold counts what was brought home")
    check(book.tally.loop_max==5 or book.tally.loop_max==4,"the best loop is kept")
    check(book.tally.graze_max>=17,"the best dance is kept")
    was=book.tally.duplicate()
    voyage("story",4,false,{"kills":3,"loop_max":1,"grazes":1})
    check(grown("kills")==3 and grown("wins")==0 and grown("trips")==1 and grown("intact")==0,"a lost voyage counts what it did")
    check(grown("loop_max")==0,"a worse loop changes nothing")
    # A king: met, sunk, quickly and in good health.
    book.seen.clear()
    was=book.tally.duplicate()
    voyage("story",9,true,{"boss":true,"boss_at":240.,"time":290.})
    check(grown("kings")==1 and grown("swift")==1 and grown("hale")==1 and book.opens(port,"king0"),"a quick clean kill of a king")
    was=book.tally.duplicate()
    g.home()
    g.sail(false,19)
    g.r.start=true
    g.fight(.05)
    g.r.boss=true
    g.r.boss_at=240.
    g.r.time=340.
    g.player.hp=g.player.max*.3
    g.finish(true)
    check(grown("kings")==1 and grown("swift")==0 and grown("hale")==0,"a slow bloody one counts once")
    voyage("story",29,false,{"boss":true,"boss_at":240.,"time":290.})
    check(book.opens(port,"king2"),"a king is known once met, even if he wins")
    # The other ways to sail.
    was=book.tally.duplicate()
    voyage("day",0,true,{"kills":30,"boxes":10})
    check(book.tally.day_best>=11000,"the day's score is kept")
    port.cycle.claims=0
    voyage("order0",0,true,{"kills":18})
    check(grown("orders")==1,"a bounty counts")
    voyage("order1",0,true,{"grazes":2})
    check(grown("orders")==1,"a missed bounty does not")
    voyage("order3",0,true,{"boss":true,"boss_at":240.,"time":300.})
    check(grown("weekly")==1,"the weekly king counts")
    was=book.tally.duplicate()
    voyage("deep",0,false,{"floor":13})
    check(port.coral.depth==12 and book.value(port,"depth")==12,"the depth is read")
    check(grown("trips")==1,"the endless sea is a voyage")
    # Trials are not voyages.
    was=book.tally.duplicate()
    var pages=book.seen.duplicate()
    g.home()
    g.ui.select_item("shop_fleet")
    g.ui.select_item("shop_test")
    g.r.start=true
    g.fight(.05)
    g.r.kills=9
    var prey=g.spawn(4,g.player.p+Vector2(0,-9))
    g.hit(prey,99999.)
    g.finish(true)
    check(book.tally==was and book.seen==pages,"a trial counts nothing")
    # In port: the gift of the day and a job.
    g.home()
    was=book.tally.duplicate()
    port.duties.gift_day=-1
    port.duties.roll(port.coral.today())
    port.duties.paid=[0,0,0]
    port.duties.done[0]=port.duties.job(0)[1]
    g.ui.select_item("shop_duty")
    g.ui.select_item("shop_gift")
    g.ui.select_item("shop_gift")
    g.ui.select_item("shop_dtab1")
    g.ui.select_item("shop_job0")
    g.ui.select_item("shop_job0")
    check(grown("gifts")==1 and grown("jobs")==1,"gifts and jobs count once each")

func pages_open():
    reset()
    var book=port.goals
    book.seen.clear()
    g.home()
    g.sail(false,64)
    g.r.start=true
    for i in 3:g.fight(.05)
    for row in [[0,{},"foe_gun"],[1,{},"foe_raid"],[2,{},"foe_ram"],[4,{},"foe_big"],[5,{},"foe_mend"],[8,{},"foe_elite"],[0,{"guard_id":7},"foe_guard"],[4,{"merchant":true},"foe_trade"],[1,{"bullion":INF},"foe_gold"],[1,{"magazine":INF},"foe_powder"]]:
        check(not book.opens(port,row[2]),"%s is shut before"%row[2])
        var foe=g.spawn(row[0],g.player.p+Vector2(0,-9))
        foe.merge(row[1],true)
        g.hit(foe,99999.)
        check(foe.hp<=0 and book.opens(port,row[2]),"%s opens when sunk"%row[2])
    for key in ["sea_ev1","sea_ev2","sea_ev4"]:check(book.opens(port,key),"%s opens"%key)
    check(not book.opens(port,"sea_ev0") and not book.opens(port,"sea_gates"),"what was not done stays shut")
    for pair in [["rescue","sea_ev0"],["cache","sea_ev3"]]:
        g.r.loot=[{"id":7,"p":g.player.p,"count":1,"dropped":g.r.time,"gun":0,"plans":4,"elite":false,"hold":0.,pair[0]:true}]
        g.salvage(.05)
        check(book.opens(port,pair[1]),"%s opens when taken"%pair[1])
    var c=g.tidings.launch(g,"gates",g.player.p)
    check(not book.opens(port,"sea_gates"),"an offer is shut when only seen")
    g.tidings.pay(g,c,30,3)
    check(book.opens(port,"sea_gates"),"an offer opens when done")
    g.home()
    # Ships, weapons and seas follow the port.
    port.coral.cleared=11
    check(book.opens(port,"ship1") and not book.opens(port,"ship2") and book.opens(port,"gun2") and not book.opens(port,"gun3") and book.opens(port,"water1") and not book.opens(port,"water2"),"ships, guns and seas open with the stages")
    port.coral.cleared=g.Coral.STAGES

func pay():
    reset()
    var book=port.goals
    book.tally={"kills":1600}
    book.told.kills=0
    book.paid.kills=0
    var gems=port.coral.diamonds
    check("kills" in book.news(port) and not "kills" in book.news(port),"an achievement is announced once")
    var at=range(Goals.DEEDS.size()).filter(func(i):return Goals.DEEDS[i][0]=="kills")[0]
    g.ui.select_item("shop_goals")
    for i in 3:g.ui.select_item("shop_claim%d"%at)
    check(port.coral.diamonds==gems+6,"a tap pays two steps once: %d"%(port.coral.diamonds-gems))
    book.tally.kills=6000
    g.ui.select_item("shop_claim%d"%at)
    check(port.coral.diamonds==gems+14,"the last step is paid later")
    # The black sail, or its worth to whoever has it.
    for p in Goals.lore().PAGES:book.see(p[1])
    port.coral.feats=[5,20,3]
    port.records=[1,1,1,1]
    port.shop.ships=(1<<25)-1
    for had in [false,true]:
        book.paid.album=2
        port.skins=16 if had else 0
        gems=port.coral.diamonds
        var prize=book.claim(port,"album")
        check(port.skins==16 and prize.sail!=had and port.coral.diamonds==gems+(Goals.SAIL_GEMS if had else 0),"the sail prize, owned before: %s"%had)
    g.ui.select_item("shop_allclaim")
    check(book.waiting(port)==0,"all at once leaves nothing waiting")
    gems=port.coral.diamonds
    g.ui.select_item("shop_allclaim")
    check(port.coral.diamonds==gems,"and pays nothing twice")

func ladders():
    reset()
    var net=g.league
    # Absent: nothing is ready, nothing is sent, nothing breaks.
    check(not net.fake and not net.ready() and not net.has_badges() and not net.has_board("daily"),"Play Games is absent")
    net.show_all()
    net.open_badges()
    net.open_board("daily")
    net.score("deep",9)
    net.step("wins",9)
    net.voyage_over()
    check(net.calls.is_empty() and net.queue.is_empty(),"nothing is sent without it")
    net.fake=true
    port.goals.tally={"kills":1600,"gold":123456,"wins":12}
    port.coral.cleared=g.Coral.STAGES
    net.show_all()
    check(net.calls.has(["setAchievementSteps","fake_kills",1600]),"kills are sent")
    check(net.calls.has(["setAchievementSteps","fake_gold",12345]) or net.calls.has(["setAchievementSteps","fake_gold",1234]),"gold is sent in larger coins")
    check(net.calls.has(["setAchievementSteps","fake_sea0",10]),"a sea is sent whole")
    var count=net.calls.size()
    net.show_all()
    check(net.calls.size()==count,"nothing is sent twice")
    for d in Goals.DEEDS:net.step(d[0],d[5].back()*3)
    for d in Goals.DEEDS:
        check(net.calls.any(func(c):return c[1]=="fake_"+d[0] and (c[0]=="unlockAchievement" or c[2]==net.steps(d))),"%s reaches Play Games whole"%d[0])
    g.trial_port.goals.tally.kills=1
    net.calls.clear()
    voyage("day",0,true,{"kills":30,"boxes":10})
    check(net.calls.has(["submitScore","fake_daily",g.r.score]) and g.r.score>=11000,"the day's score is sent")
    voyage("deep",0,false,{"floor":9})
    check(net.calls.has(["submitScore","fake_deep",8]),"the depth is sent")
    net.calls.clear()
    voyage("story",4,true)
    check(not net.calls.any(func(c):return c[0]=="submitScore"),"a campaign voyage sends no score")
    net.calls.clear()
    g.home()
    g.ui.select_item("shop_ladder0")
    g.ui.select_item("shop_ladder1")
    g.ui.select_item("shop_medals")
    check(net.calls==[["showLeaderboard","fake_daily"],["showLeaderboard","fake_deep"],["showAchievements"]],"the native screens open: %s"%[net.calls])
    for on in [true,false]:
        net.fake=on
        for row in [["shop_voyages",["shop_ladder0","shop_ladder1"]],["shop_goals",["shop_medals"]]]:
            g.home()
            g.ui.select_item(row[0])
            g.ui.queue_redraw()
            await process_frame
            await process_frame
            var keys=g.ui.buttons.map(func(b):return str(b[1]))
            check("back" in keys,"%s is drawn"%row[0])
            for k in row[1]:check((k in keys)==on,"%s shows only with Play Games (%s)"%[k,on])

# A finger that drags the list scrolls it and presses nothing. A finger that taps collects.
func finger():
    reset()
    var ui=g.ui
    port.goals.tally={"kills":1600}
    port.goals.paid.kills=0
    ui.select_item("shop_goals")
    ui.enter=1.
    ui.was_view="goalsfalse"
    ui.queue_redraw()
    await process_frame
    await process_frame
    var keys=ui.buttons.filter(func(b):return str(b[1]).begins_with("shop_claim"))
    check(not keys.is_empty(),"something can be claimed")
    if keys.is_empty():return
    var at=keys[0][0].get_center()
    var gems=port.coral.diamonds
    ui.contact(0,at,true)
    for i in 10:ui.motion(0,at-Vector2(0,20*i))
    ui.contact(0,at-Vector2(0,180),false)
    check(ui.roll>150. and port.coral.diamonds==gems,"a drag scrolls by %d and pays nothing"%ui.roll)
    for i in 200:ui.tick(.05)
    check(ui.roll<=ui.slide_to and absf(ui.slide_speed)<9.,"the list comes to rest")
    ui.rest()
    ui.contact(0,at,true)
    ui.contact(0,at,false)
    check(port.coral.diamonds>gems,"a tap pays")

func run():
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    port=g.dock
    port.path=""
    tables()
    fresh_save()
    old_save()
    counters()
    pages_open()
    pay()
    await finger()
    await ladders()
    print("GOALS failed=%d"%failed)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    g.queue_free()
    await process_frame
    quit(int(failed>0))
