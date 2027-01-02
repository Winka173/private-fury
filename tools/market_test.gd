extends SceneTree
# The shop and the adverts, with every answer faked: goods are granted once, the day's free gems run out,
# gold is doubled once, and what was bought survives a save.
var g
var failed=0
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        failed+=1
        push_error("FAIL "+str(label))

func run():
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    var port=g.dock
    var m=g.market
    check(m.fake and m.open(),"shop is open in a test")
    check(port.coral!=null,"story port")
    var gems=port.coral.diamonds
    var gold=port.gold
    m.buy("piratefury_gems_s")
    check(port.coral.diamonds==gems+30,"small bag gives 30")
    m.buy("piratefury_gems_s")
    check(port.coral.diamonds==gems+60,"a bag can be bought again")
    m.buy("piratefury_starter")
    check(port.coral.diamonds==gems+120 and port.gold==gold+2000 and m.has("piratefury_starter"),"starter pack gives 60 and 2000")
    m.buy("piratefury_starter")
    check(port.coral.diamonds==gems+120 and port.gold==gold+2000,"starter pack only once")
    check(not m.has("piratefury_noads"),"adverts not bought yet")
    gems=port.coral.diamonds
    for i in m.FREE_A_DAY+3:m.claim_free()
    check(port.coral.diamonds==gems+m.FREE_A_DAY*m.FREE_GEMS and m.free_left()==0,"free gems stop at the day's count")
    gold=port.gold
    for i in m.GOLD_A_DAY+3:m.claim_gold()
    check(port.gold==gold+m.GOLD_A_DAY*m.free_gold() and m.gold_left()==0,"free gold stops at the day's count")
    port.shop.day-=1
    check(m.free_left()==m.FREE_A_DAY and m.gold_left()==m.GOLD_A_DAY,"a new day brings them back")
    # The packs.
    gems=port.coral.diamonds
    gold=port.gold
    check(not port.owned(10),"fire drake not owned at the start")
    m.buy("piratefury_ship_pack")
    m.buy("piratefury_ship_pack")
    check(port.owned(10) and port.coral.diamonds==gems+100 and m.has("piratefury_ship_pack"),"ship pack gives the ship and 100, once")
    m.buy("piratefury_captain_pack")
    m.buy("piratefury_captain_pack")
    check(port.coral.diamonds==gems+400 and port.gold==gold+10000,"captain pack gives 300 and 10000, once")
    m.buy("piratefury_gems_xl")
    check(port.coral.diamonds==gems+1300,"mountain gives 900")
    # A ship for diamonds: too poor, then two taps.
    var fee=port.gem_price(16)
    check(fee==200 and port.gem_price(6)==150 and port.gem_price(1)==50,"ship prices: %d %d %d"%[fee,port.gem_price(6),port.gem_price(1)])
    port.coral.diamonds=fee-1
    check(not port.buy_ship(16) and not port.owned(16),"too poor for a ship")
    port.coral.diamonds=fee+7
    g.ui.select_item("shop_view16")
    g.ui.select_item("shop_hire")
    check(not port.owned(16) and port.coral.diamonds==fee+7,"first tap only asks")
    g.ui.select_item("shop_hire")
    check(port.owned(16) and port.coral.diamonds==7,"second tap buys the ship")
    g.ui.select_item("shop_hire")
    g.ui.select_item("shop_hire")
    check(port.coral.diamonds==7,"an owned ship is not sold again")
    g.ui.sheet=""
    m.buy("piratefury_noads")
    check(m.has("piratefury_noads") and port.shop.no_ads,"adverts bought off")
    # Play sends the same purchases again at every start: nothing is granted twice.
    gems=port.coral.diamonds
    m.on_purchases({"response_code":0,"purchases":[{"purchase_state":1,"product_ids":["piratefury_noads","piratefury_starter"],"is_acknowledged":true,"purchase_token":"t"}]})
    check(port.coral.diamonds==gems,"owned goods are not granted twice")
    # Double gold after a voyage, once.
    g.ui.select_item("short")
    for i in 6:g.fight(.05)
    g.r.gold=214
    g.finish(true)
    g.ui.stage.close()
    var paid=g.r.paid
    gold=port.gold
    g.ui.select_item("shop_double")
    g.ui.select_item("shop_double")
    check(paid>0 and port.gold==gold+paid and g.r.paid==paid*2,"gold doubled once: paid %d, got %d"%[paid,port.gold-gold])
    var rounds=port.shop.rounds
    g.ui.select_item("home")
    check(port.shop.rounds==rounds+1,"a return to port is counted")
    # A sinking ship is offered one rescue a voyage.
    m.drill=true
    g.ui.select_item("short")
    for i in 6:g.fight(.05)
    g.r.start=true
    g.player.hp=0
    g.fight(.05)
    check(g.mode=="rescue","rescue offered, mode "+g.mode)
    g.ui.select_item("shop_rescue")
    check(g.mode=="play" and g.player.hp==roundi(g.player.max*.5),"rescued at half hull")
    g.player.hp=0
    g.r.timer.erase("shield")
    g.fight(.05)
    check(g.mode=="result" and not g.r.won,"second sinking ends the voyage, mode "+g.mode)
    g.ui.stage.close()
    g.ui.select_item("home")
    g.ui.select_item("short")
    for i in 6:g.fight(.05)
    g.r.start=true
    g.player.hp=0
    g.fight(.05)
    g.ui.select_item("shop_sink")
    check(g.mode=="result" and not g.r.won,"giving up ends the voyage")
    g.ui.stage.close()
    g.ui.select_item("home")
    m.drill=false
    # The save keeps it.
    port.hull=16
    port.path="user://market_test-%d.cfg"%OS.get_process_id()
    check(port.save()==OK,"save")
    var kept=port.shop.duplicate()
    for key in port.shop:port.shop[key]=false if port.shop[key] is bool else 0
    port.hull=0
    port.restore()
    check(port.shop==kept,"shop state restored")
    check(port.owned(16) and port.owned(10) and port.hull==16,"bought ships and the chosen one survive a restart")
    DirAccess.remove_absolute(ProjectSettings.globalize_path("user://market_test-%d.cfg"%OS.get_process_id()))
    port.path=""
    await premium(port)
    print("MARKET failed=",failed)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit(int(failed>0))

# The three ships that only diamonds buy.
func premium(port):
    var Kit=port.get_script()
    var three=Kit.PREMIUM.keys()
    check(three==[20,21,22] and three.all(func(i):return not Kit.HULLS[i].is_empty()),"three ships for diamonds")
    var fresh=Kit.new()
    fresh.campaign()
    fresh.path=""
    check(three.all(func(i):return not fresh.owned(i)),"a new save owns none of the three")
    fresh.coral.cleared=90
    fresh.records.fill(1)
    fresh.coral.feats=fresh.coral.GOALS.duplicate()
    check(range(20).all(func(i):return fresh.owned(i)),"all stages and feats give the twenty free ships")
    check(three.all(func(i):return not fresh.owned(i)),"all stages and feats give none of the three")
    for i in three:
        var fee=Kit.PREMIUM[i]
        check(fresh.gem_price(i)==fee and fresh.requirement(i)=="Chỉ mua bằng kim cương","price and words on the card %d"%i)
        fresh.coral.diamonds=fee-1
        check(not fresh.buy_ship(i) and not fresh.owned(i) and fresh.coral.diamonds==fee-1,"too poor changes nothing %d"%i)
        fresh.gold=100000
        check(not fresh.tier_up(i) and not fresh.train(i),"no refit before it is yours %d"%i)
        fresh.coral.diamonds=fee+3
        check(fresh.buy_ship(i) and fresh.owned(i) and fresh.coral.diamonds==3,"bought for its price %d"%i)
        check(not fresh.buy_ship(i) and fresh.coral.diamonds==3,"bought once %d"%i)
        check(fresh.tier_up(i) and fresh.tiers[i]==2,"refits for gold like any ship %d"%i)
    check([fresh.gem_price(6),fresh.gem_price(16),fresh.gem_price(1)]==[150,200,50],"the old prices stand")
    # A save written by the version with twenty ships.
    var place="user://premium_test-%d.cfg"%OS.get_process_id()
    fresh.path=place
    fresh.shop.ships=(1<<10)|(1<<16)
    fresh.coral.cleared=30
    fresh.levels.fill(1)
    fresh.levels[16]=33
    fresh.tiers.fill(1)
    fresh.tiers[16]=2
    fresh.hull=16
    fresh.save()
    var f=ConfigFile.new()
    f.load(place)
    for key in ["kits","extra","tiers","levels","xp"]:f.set_value("fleet",key,f.get_value("fleet",key).slice(0,20))
    f.save(place)
    var old=Kit.new()
    old.campaign()
    old.path=place
    old.restore()
    check(old.hull==16 and old.owned(16) and old.owned(10) and old.levels[16]==33 and old.tiers[16]==2 and old.coral.cleared==30,"an old save keeps its ships")
    check(three.all(func(i):return not old.owned(i) and old.levels[i]==1 and old.tiers[i]==1),"an old save gets none of the three")
    f.erase_section_key("dock","shop")
    f.save(place)
    old=Kit.new()
    old.campaign()
    old.path=place
    old.restore()
    check(three.all(func(i):return not old.owned(i)) and not old.owned(16) and old.hull==0,"a save from before the shop loads")
    DirAccess.remove_absolute(ProjectSettings.globalize_path(place))
    # At sea. The bird rises once, before the advert is offered, and the offer still stands afterwards.
    port.coral.cleared=90
    port.coral.diamonds=Kit.PREMIUM[20]+Kit.PREMIUM[21]+Kit.PREMIUM[22]
    for i in three:port.buy_ship(i)
    port.captain=-1
    g.market.drill=true
    for round in 2:
        port.hull=22
        g.home()
        g.sail(false,12)
        for i in 6:g.fight(.05)
        g.r.start=true
        g.player.hp=0
        g.fight(.05)
        check(g.mode=="play" and g.player.hp==roundi(g.player.max*.35) and not g.r.get("revived",false),"rises with 35% hull, voyage %d"%round)
        g.r.timer.erase("shield")
        g.player.hp=0
        g.fight(.05)
        check(g.mode=="rescue","the second sinking gets the advert, mode "+g.mode)
        g.rescue(true)
        g.r.timer.erase("shield")
        g.player.hp=0
        g.fight(.05)
        check(g.mode=="result" and not g.r.won,"the third sinking is the last")
    g.market.drill=false
    # The qilin is paid a quarter more, on top of the captain's fifth.
    for row in [[0,-1,400],[21,-1,500],[21,1,600],[0,1,480]]:
        port.hull=row[0]
        port.captains=31
        port.captain=row[1]
        g.home()
        g.sail(false,12)
        for i in 6:g.fight(.05)
        g.r.gold=400
        g.r.stop=5
        var purse=port.gold
        g.finish(true)
        check(g.r.paid==row[2] and port.gold==purse+row[2],"voyage pay %s: %d"%[row,g.r.paid])
    # Ramming: the same blow from the tiger and from a plain hull of the same strength.
    var blows=[]
    for h in [19,20]:
        port.hull=h
        port.levels[h]=20
        g.home()
        g.sail(false,12)
        g.r.start=true
        g.r.sockets=""
        g.enemies.clear()
        var foe=g.spawn(0,g.player.p+Vector2(0,-3))
        foe.hp=100000
        foe.max=100000
        foe.dir=0.
        foe.erase("hull_at")
        g.player.dir=-PI*.5
        seed(3)
        g.rng.seed=3
        g.meet(foe,Vector2.UP,g.player.p+Vector2(0,-g.player.size*1.5),5.4,0.)
        blows.append(100000-foe.hp)
    check(blows[1]>blows[0]*1.6,"the tiger rams harder: %s"%[blows])
    g.home()
    await process_frame
