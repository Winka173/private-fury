extends SceneTree
# The things that bring a captain back: the gift of the day, the jobs of the day and of the week.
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
    var book=port.duties
    var now=port.coral.today()
    # Seven gifts, one a day, then round again.
    var gold=port.gold
    var gems=port.coral.diamonds
    check(book.gift_ready(now) and book.waiting(now)==1,"a gift waits on the first day")
    g.ui.select_item("shop_duty")
    g.ui.select_item("shop_gift")
    g.ui.select_item("shop_gift")
    check(port.gold==gold+300 and book.step==1 and not book.gift_ready(now),"one gift a day: gold %d"%(port.gold-gold))
    for i in 6:
        book.gift_day=-1
        g.ui.select_item("shop_gift")
    check(port.gold==gold+1900 and port.coral.diamonds==gems+65 and book.step==0,"seven gifts: %d gold %d diamonds"%[port.gold-gold,port.coral.diamonds-gems])
    g.ui.sheet=""
    # Jobs count what a voyage brings.
    book.roll(now)
    var jobs=[book.job(0),book.job(1),book.job(2)]
    check(jobs[0][0]!=jobs[1][0] and jobs[1][0]!=jobs[2][0] and jobs[0][0]!=jobs[2][0],"three different jobs")
    var week=[book.job(0,true),book.job(1,true),book.job(2,true)]
    check(week[0][0]!=week[1][0] and week[1][0]!=week[2][0] and week[0][0]!=week[2][0],"three different weekly jobs")
    g.ui.select_item("short")
    for i in 6:g.fight(.05)
    g.r.kills=7
    g.r.grazes=4
    g.r.boxes=3
    g.r.gold=210
    g.finish(true)
    g.ui.stage.close()
    var seen={"kills":7,"grazes":4,"boxes":3,"gold":g.r.paid,"trips":1,"wins":1,"kings":0}
    for i in 3:
        check(book.have(i)==mini(jobs[i][1],seen[jobs[i][0]]),"daily %s counted %d"%[jobs[i][0],book.have(i)])
        check(book.have(i,true)==mini(week[i][1],seen[week[i][0]]),"weekly %s counted %d"%[week[i][0],book.have(i,true)])
    g.ui.select_item("home")
    # A finished job pays once.
    gems=port.coral.diamonds
    book.done[0]=jobs[0][1]
    book.week_done[1]=week[1][1]
    check(book.waiting(now)==2,"two jobs wait, counted %d"%book.waiting(now))
    g.ui.select_item("shop_duty")
    g.ui.select_item("shop_dtab1")
    g.ui.select_item("shop_job0")
    g.ui.select_item("shop_job0")
    g.ui.select_item("shop_job1")
    check(port.coral.diamonds==gems+book.DAY_GEMS,"daily job pays once, unfinished pays nothing")
    g.ui.select_item("shop_dtab2")
    g.ui.select_item("shop_job1")
    check(port.coral.diamonds==gems+book.DAY_GEMS+book.WEEK_GEMS and book.waiting(now)==0,"weekly job pays")
    g.ui.sheet=""
    # A new day clears the day, a new week clears the week, the gift comes back.
    book.roll(now+1)
    check(book.have(0)==0 and not book.taken(0) and book.gift_ready(now+1),"new day")
    check(book.taken(1,true),"the week is kept across days")
    book.roll(now+8)
    check(not book.taken(1,true) and book.have(1,true)==0,"new week")
    # Elite: a stage already won, fifteen levels harder, diamonds once.
    port.coral.cleared=12
    port.coral.selected=12
    g.sail(false,12,"elite")
    check(g.mode=="home","an unwon stage has no elite run")
    gems=port.coral.diamonds
    g.ui.preview_stop=4
    g.ui.sheet="chart"
    g.ui.select_item("shop_elite")
    check(g.mode=="play" and g.r.kind=="elite" and g.r.level_foe==20,"elite stage 5 meets level 20, got %s %d"%[g.r.kind,g.r.get("level_foe",-1)])
    for i in 6:g.fight(.05)
    g.finish(true)
    g.ui.stage.close()
    check(port.coral.elite[4]==1 and port.coral.diamonds==gems+2 and port.coral.cleared==12,"elite win pays 2 and moves no progress")
    g.ui.select_item("again")
    for i in 6:g.fight(.05)
    g.finish(true)
    g.ui.stage.close()
    check(port.coral.diamonds==gems+2,"elite pays once")
    g.ui.select_item("home")
    g.sail(true,9,"elite")
    for i in 6:g.fight(.05)
    g.finish(true)
    g.ui.stage.close()
    check(port.coral.diamonds==gems+8,"an elite king pays 6")
    g.ui.select_item("home")
    # Captains: the first is free, the rest cost diamonds, one has the helm.
    check(port.captain==-1 and port.has_captain(0) and not port.has_captain(3),"nobody at the helm at first")
    g.ui.select_item("short")
    var plain=g.player.max
    var pace=g.r.stats[3]
    g.home()
    g.ui.select_item("shop_crew")
    g.ui.select_item("shop_mate0")
    check(port.captain==0,"the free captain takes the helm")
    g.ui.sheet=""
    g.ui.select_item("short")
    check(g.player.max==roundi(plain*1.1),"hull captain: %d against %d"%[g.player.max,plain])
    g.home()
    port.coral.diamonds=45
    g.ui.select_item("shop_mate3")
    check(not port.has_captain(3) and port.coral.diamonds==45,"too poor for a captain")
    g.ui.select_item("shop_mate1")
    check(not port.has_captain(1),"first tap only asks")
    g.ui.select_item("shop_mate1")
    check(port.has_captain(1) and port.captain==1 and port.coral.diamonds==5,"second tap hires")
    g.ui.select_item("short")
    for i in 6:g.fight(.05)
    g.r.gold=200
    g.finish(true)
    g.ui.stage.close()
    check(g.r.paid==240 and g.player.max==plain,"gold captain pays a fifth more: %d"%g.r.paid)
    g.ui.select_item("home")
    port.captains|=16
    port.captain=4
    g.ui.select_item("short")
    check(g.r.stats[3]==pace+6,"speed captain adds 6")
    g.home()
    g.sail(false,-1,"day")
    check(g.r.mate==-1,"no captain on a borrowed ship")
    g.home()
    # Sails: five more, for diamonds.
    port.coral.diamonds=16
    g.ui.select_item("shop_depot")
    g.ui.select_item("shop_sailpage")
    g.ui.select_item("shop_cloth7")
    g.ui.select_item("shop_hoist")
    check(not g.ui.sail_owned(7) and port.skin!=7,"too poor for the black sail")
    g.ui.select_item("shop_cloth5")
    g.ui.select_item("shop_hoist")
    g.ui.stage.close()
    check(g.ui.sail_owned(5) and port.skin==5 and port.coral.diamonds==1,"jade sail bought and hoisted")
    g.ui.sheet=""
    # The save keeps it.
    book.roll(now)
    book.done=[3,1,2]
    book.paid=[1,0,0]
    book.step=4
    book.gift_day=now
    port.path="user://content_test.cfg"
    check(port.save()==OK,"save")
    book.done=[0,0,0]
    book.paid=[0,0,0]
    book.step=0
    book.gift_day=-1
    port.coral.elite[4]=0
    port.captain=-1
    port.captains=1
    port.skin=0
    port.skins=0
    port.restore()
    check(port.duties.done==[3,1,2] and port.duties.paid==[1,0,0] and port.duties.step==4 and port.duties.gift_day==now,"gifts and jobs restored")
    check(port.coral.elite[4]==1 and port.coral.elite[9]==1 and port.coral.elite[5]==0,"elite marks restored")
    check(port.captain==4 and port.has_captain(1) and port.skin==5 and g.ui.sail_owned(5),"captain and sail restored")
    DirAccess.remove_absolute(ProjectSettings.globalize_path("user://content_test.cfg"))
    port.path=""
    print("CONTENT failed=",failed)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit(int(failed>0))
