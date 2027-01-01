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
    port.path="user://market_test.cfg"
    check(port.save()==OK,"save")
    var kept=port.shop.duplicate()
    for key in port.shop:port.shop[key]=false if port.shop[key] is bool else 0
    port.hull=0
    port.restore()
    check(port.shop==kept,"shop state restored")
    check(port.owned(16) and port.owned(10) and port.hull==16,"bought ships and the chosen one survive a restart")
    DirAccess.remove_absolute(ProjectSettings.globalize_path("user://market_test.cfg"))
    port.path=""
    print("MARKET failed=",failed)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit(int(failed>0))
