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
    for i in 5:m.claim_free()
    check(port.coral.diamonds==gems+m.FREE_A_DAY*m.FREE_GEMS and m.free_left()==0,"free gems stop at the day's count")
    port.shop.day-=1
    check(m.free_left()==m.FREE_A_DAY,"a new day brings them back")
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
    # The save keeps it.
    port.path="user://market_test.cfg"
    check(port.save()==OK,"save")
    var kept=port.shop.duplicate()
    port.shop={"no_ads":false,"starter":false,"day":0,"free":0,"rounds":0}
    port.restore()
    check(port.shop.no_ads==kept.no_ads and port.shop.starter==kept.starter and port.shop.rounds==kept.rounds,"shop state restored")
    DirAccess.remove_absolute(ProjectSettings.globalize_path("user://market_test.cfg"))
    port.path=""
    print("MARKET failed=",failed)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit(int(failed>0))
