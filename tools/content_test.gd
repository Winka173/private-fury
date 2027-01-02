extends SceneTree
# The things that bring a captain back: the gift of the day, the jobs of the day and of the week.
var g
var failed=0
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        failed+=1
        push_error("FAIL "+str(label))

# The stars of the ninth sea: whoever sails on is never hit, whoever lies on the mark is.
func falling_stars(port):
    var was=port.coral.cleared
    port.coral.cleared=90
    var hurt=[0,0]
    for still in 2:
        for k in 8:
            g.home()
            g.sail(false,80+k%4)
            g.r.start=true
            g.r.time=20.+k
            g.r.call_index=99
            g.r.prize_at=INF
            g.r.next_wave=INF
            g.r.stream_at=INF
            g.enemies.clear()
            g.islands.clear()
            g.steer=Vector2.from_angle(k*TAU/8.)
            for i in 40:g.fight(.05)
            g.r.zones.clear()
            g.r.sea_at=0.
            g.fight(.05)
            check(g.r.zones.filter(func(z):return z.has("star")).size()==3,"three stars are marked")
            g.player.hp=g.player.max
            var at=g.r.zones[0].p
            for i in 70:
                g.enemies.clear()
                if still:g.player.p=at
                g.r.sea_at=INF
                g.fight(.05)
            hurt[still]+=int(g.player.hp<g.player.max)
    check(hurt==[0,8],"stars hit %d that sail on and %d of 8 that stay"%hurt)
    g.home()
    port.coral.cleared=was

# A save from the days of eight seas and eighty stages opens whole, and the end of the eighth sea still opens what it did.
func older_saves(port):
    var path="user://content-test-%d.cfg"%OS.get_process_id()
    var old=ConfigFile.new()
    var flags=[]
    for i in 80:flags.append(int(i%3==0))
    for pair in [["cleared",80],["selected",79],["diamonds",77],["crowns",5],["depth",12],["medals",[5,1,2,3,4,5,6,7]],["elite",flags],["feats",[5,20,3]]]:old.set_value("coral",pair[0],pair[1])
    var story=g.Coral.new()
    story.restore(old)
    check(story.cleared==80 and story.selected==79 and story.diamonds==77 and story.depth==12,"an old save keeps its progress")
    check(story.medals.slice(0,8)==[5,1,2,3,4,5,6,7] and story.medals.size()==g.Coral.STAGES/10 and story.medals.slice(8).max()==0,"an old save keeps its medals: %s"%[story.medals])
    check(story.elite.size()==g.Coral.STAGES and story.elite.slice(0,80)==flags and story.elite.slice(80).max()==0,"an old save keeps its elite wins")
    check(story.owns(14) and story.owns(3),"an old save keeps its weapons")
    # One from the days of nine seas, its last stage won, finds the tenth sea open and nothing of it done.
    var ninety=ConfigFile.new()
    var wins=[]
    for i in 90:wins.append(int(i%2==0))
    for pair in [["cleared",90],["selected",89],["diamonds",31],["crowns",1],["depth",4],["medals",[1,2,3,4,5,6,7,8,9]],["elite",wins],["feats",[1,2,3]],["stars",[range(90).map(func(_i):return 7),wins,wins]],["chests",[[7,7,7,7,7,7,7,7,7],[0,0,0,0,0,0,0,0,0],[0,0,0,0,0,0,0,0,0]]]]:ninety.set_value("coral",pair[0],pair[1])
    var nine=g.Coral.new()
    nine.restore(ninety)
    check(nine.cleared==90 and nine.selected==89 and nine.can_sail(0,90) and not nine.can_sail(0,91),"a save at 90 finds stage 91 open")
    check(nine.medals.slice(0,9)==[1,2,3,4,5,6,7,8,9] and nine.medals.slice(9).max()==0 and nine.chests[0].slice(0,9)==[7,7,7,7,7,7,7,7,7] and nine.chests[0].slice(9).max()==0 and nine.sea_stars(0,8)==30 and nine.sea_stars(0,9)==0,"with every star, chest and medal it had")
    check(nine.grade_open(1,8) and not nine.grade_open(1,9) and nine.elite.slice(0,90)==wins,"and its tiers")
    # One from the days of ten seas: the Star Eater has fallen, and the bottle opens.
    var hundred=ConfigFile.new()
    for i in 10:wins.append(1)
    for pair in [["cleared",100],["selected",99],["diamonds",31],["crowns",1],["depth",4],["medals",[1,2,3,4,5,6,7,8,9,9]],["elite",wins],["feats",[1,2,3]],["stars",[range(100).map(func(_i):return 7),wins,wins]],["chests",[range(10).map(func(_i):return 7),range(10).map(func(_i):return 1),range(10).map(func(_i):return 0)]]]:hundred.set_value("coral",pair[0],pair[1])
    var ten=g.Coral.new()
    ten.restore(hundred)
    check(ten.cleared==100 and ten.can_sail(0,100) and not ten.can_sail(0,101) and ten.sea_stars(0,9)==30 and ten.sea_stars(0,10)==0 and ten.medals[9]==9 and ten.medals[10]==0 and ten.chests[1].slice(0,10).min()==1 and ten.chests[0][10]==0,"a save at 100 keeps everything and finds stage 101 open")
    check(ten.grade_open(1,9) and not ten.grade_open(1,10),"and the tiers of the bottle wait")
    # One from the days of eleven seas: the cork is out, and the chart opens.
    var older=ConfigFile.new()
    var won=range(110).map(func(_i):return 1)
    for pair in [["cleared",110],["selected",109],["diamonds",31],["crowns",1],["depth",4],["medals",range(11).map(func(i):return i+1)],["elite",won],["feats",[1,2,3]],["stars",[range(110).map(func(_i):return 7),won,won]],["chests",[range(11).map(func(_i):return 7),range(11).map(func(_i):return 1),range(11).map(func(_i):return 0)]]]:older.set_value("coral",pair[0],pair[1])
    var eleven=g.Coral.new()
    eleven.restore(older)
    check(eleven.cleared==110 and eleven.can_sail(0,110) and not eleven.can_sail(0,111) and eleven.sea_stars(0,10)==30 and eleven.sea_stars(0,11)==0 and eleven.medals[10]==11 and eleven.medals[11]==0 and eleven.chests[1].slice(0,11).min()==1 and eleven.chests[0][11]==0,"a save at 110 keeps everything and finds stage 111 open")
    check(eleven.grade_open(1,10) and not eleven.grade_open(1,11),"and the tiers of the chart wait")
    # And back again at full length.
    var top:int=g.Coral.STAGES-1
    story.cleared=top+1
    story.selected=top
    story.medals[-1]=9
    story.stars[0][top]=7
    story.elite[top]=1
    var file=ConfigFile.new()
    story.store_state(file)
    file.save(path)
    file=ConfigFile.new()
    file.load(path)
    DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    var again=g.Coral.new()
    again.restore(file)
    check(again.cleared==top+1 and again.selected==top and again.stars==story.stars and again.medals==story.medals and again.elite==story.elite,"a full save comes back the same")
    # Eighty stages open the Endless Sea and the weekly hunt, as they always did. Nobody sails past the next stage.
    var was=[port.coral.cleared,port.coral.selected]
    port.coral.cleared=79
    g.sail(false,-1,"deep")
    check(g.mode=="home","the Endless Sea is shut at 79")
    port.coral.cleared=80
    for kind in ["deep","order3","order4"]:
        g.home()
        g.sail(false,-1,kind)
        check(g.mode=="play" and g.r.kind==kind and g.r.zone<8,"%s opens at 80"%kind)
    g.home()
    g.sail(false,81)
    check(g.mode=="home","stage 82 waits for stage 81")
    g.sail(false,80)
    check(g.mode=="play" and g.r.zone==8 and not g.boss_trip and g.r.level_foe==81,"stage 81 is open to them")
    port.coral.cleared=90
    g.home()
    g.sail(false,91)
    check(g.mode=="home","stage 92 waits for stage 91")
    g.sail(false,90)
    check(g.mode=="play" and g.r.zone==9 and g.r.level_foe==91,"stage 91 opens the tenth sea")
    port.coral.cleared=100
    g.home()
    g.sail(false,101)
    check(g.mode=="home","stage 102 waits for stage 101")
    g.sail(false,100)
    check(g.mode=="play" and g.r.zone==10 and g.r.level_foe==101,"stage 101 opens the eleventh sea")
    port.coral.cleared=g.Coral.STAGES
    for pair in [[84,"beast6",9],[89,"beast7",8],[94,"beast8",10],[99,"beast9",11],[104,"admiral",12],[109,"beast10",13],[114,"beast11",14],[119,"beast12",15]]:
        g.home()
        g.sail(false,pair[0])
        var e=g.spawn(8,g.player.p+Vector2(8,0),true)
        check(g.boss_trip and e.model==pair[1] and e.zone==pair[2] and e.level==pair[0]+1 and is_equal_approx(e.size,1.85 if pair[0]==104 else 1.4),"stage %d has its ruler, got %s"%[pair[0]+1,e.model])
    g.home()
    port.coral.cleared=was[0]
    port.coral.selected=was[1]
    await process_frame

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
    g.ui.select_item("shop_bar1")
    g.ui.select_item("shop_depart")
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
    await older_saves(port)
    falling_stars(port)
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
    g.ui.select_item("shop_wear0")
    g.ui.select_item("shop_try7")
    g.ui.select_item("shop_hoist")
    check(not port.has_trim(0,7) and port.skin!=7,"too poor for the black sail")
    g.ui.select_item("shop_try5")
    g.ui.select_item("shop_hoist")
    check(not port.has_trim(0,5) and port.coral.diamonds==16,"the first tap only asks")
    g.ui.select_item("shop_hoist")
    g.ui.stage.close()
    check(port.has_trim(0,5) and port.skin==5 and port.coral.diamonds==1,"jade sail bought and hoisted")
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
    check(port.captain==4 and port.has_captain(1) and port.skin==5 and port.has_trim(0,5),"captain and sail restored")
    DirAccess.remove_absolute(ProjectSettings.globalize_path("user://content_test.cfg"))
    port.path=""
    print("CONTENT failed=",failed)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit(int(failed>0))
