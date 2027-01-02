extends SceneTree
# Ship levels: caps by tier, learning, training, the fleet rule, and parity with the old numbers at the enemy's level.
var g
var failed=0
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        failed+=1
        push_error("FAIL "+str(label))

func run():
    seed(5)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=5
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    var port=g.dock
    port.path=""
    port.coral.cleared=0
    check(port.levels.size()==port.HULLS.size() and port.levels[0]==1 and port.level_cap(0)==20,"a new ship starts at level 1 under a cap of 20")
    check(port.life_at(0,80)==roundi((300+60*port.LIFE[0])*3.6),"level 80 gives the hull the fifth tier used to give")
    # learning: one stage win at the ship's own level is one level
    var rose=port.gain_xp(0,40+12*1)
    check(rose==1 and port.levels[0]==2 and port.xp[0]==0,"a win at level 1 is worth one level")
    port.gain_xp(0,1000000)
    check(port.levels[0]==20 and port.xp[0]==0,"learning stops at the cap of the tier")
    port.coral.cleared=40
    port.gold=100000
    check(port.tier_up(0) and port.level_cap(0)==40,"the second tier opens level 40")
    var fee=port.train_price(0)
    var purse=port.gold
    check(fee==port.level_need(20) and port.train(0) and port.levels[0]==21 and port.gold==purse-fee,"training buys the rest of a level")
    # the fleet sails together
    port.levels[0]=40
    port.muster()
    check(port.levels[1]==20,"an owned ship trails the best by ten at most, up to its own cap")
    check(port.train_price(1)==0 or port.levels[1]==port.level_cap(1),"a capped ship has nothing to train")
    # parity: at the enemy's level both sides use the old sea's numbers in the middle of that sea
    for stop in [4,24,44,74]:
        port.coral.cleared=80
        port.tiers[0]=5
        port.levels[0]=stop+1
        port.hull=0
        g.sail(false,stop)
        var zone=int(stop/10)
        check(g.r.level_foe==stop+1 and g.r.level_me==stop+1,"levels of stage %d"%(stop+1))
        check(absf(g.rank_me()-zone)<.001 and absf(g.rank_foe()-zone)<.001,"stage %d fights with the numbers of sea %d"%[stop+1,zone])
        check(absf(g.strength()-.13*pow(1.23,zone))<.0001,"gunnery at stage %d"%(stop+1))
        var e=g.spawn(0,g.player.p+Vector2(9,0))
        check(e.level==stop+1,"an enemy carries the level of its stage")
        var before=port.levels[0]
        g.finish(true)
        check(port.levels[0]>=before and g.r.gifts.any(func(x):return "kinh nghiệm" in str(x) or "Lên cấp" in str(x)),"the voyage teaches the ship")
        g.home()
    # under and over the enemy
    port.levels[0]=10
    g.sail(false,29)
    check(g.rank_me()<g.rank_foe() and g.player.max==port.life_at(0,10),"a low ship meets stage 30 with its own hull and guns")
    g.finish(false)
    g.home()
    # the endless sea climbs to 150
    g.sail(false,-1,"deep")
    if g.mode=="play":
        check(g.level_foe()==80,"the endless sea starts at 80")
        g.r.floor=40
        check(g.level_foe()==150,"and stops at 150")
        g.finish(false)
        g.home()
    else:check(false,"endless sea did not start")
    # a save and its return
    var Kit=port.get_script()
    var place="user://level-test-%d.cfg"%OS.get_process_id()
    port.path=place
    port.coral.cleared=45
    for i in port.HULLS.size():
        port.tiers[i]=1+i%3
        port.levels[i]=1
        port.xp[i]=0
    port.levels[2]=47
    port.xp[2]=333
    port.hull=2
    check(port.save()==OK,"the port can be saved")
    var back=Kit.new()
    back.campaign()
    back.path=place
    back.restore()
    check(back.levels[2]==47 and back.xp[2]==333 and back.tiers[2]==3 and back.hull==2,"level and learning come back from a save")
    check(back.levels[1]==37 and back.levels[0]==20 and not back.owned(13) and back.levels[13]==1,"only owned ships follow the best after loading")
    # a save from before levels
    var f=ConfigFile.new()
    f.load(place)
    f.erase_section_key("fleet","levels")
    f.erase_section_key("fleet","xp")
    f.save(place)
    back=Kit.new()
    back.campaign()
    back.path=place
    back.restore()
    check(back.levels[2]==46 and back.levels[1]==40 and back.levels[0]==20 and back.xp.max()==0,"an old save meets the next stage at its level, up to each cap")
    # nonsense in the file stays inside the rules
    f.set_value("fleet","levels",[999,-4,"x"])
    f.set_value("fleet","xp",[999999,-5])
    f.save(place)
    back=Kit.new()
    back.campaign()
    back.path=place
    back.restore()
    check(back.levels[0]==20 and back.xp[0]==0 and back.levels[2]==46 and back.xp.min()==0,"a damaged save is held to the caps")
    DirAccess.remove_absolute(ProjectSettings.globalize_path(place))
    port.path=""
    # a late ship: unlocked behind the fleet, then held by its tier until the breakthrough
    port.coral.cleared=69
    port.tiers.fill(1)
    port.levels.fill(1)
    port.xp.fill(0)
    port.tiers[0]=4
    port.levels[0]=70
    port.hull=0
    check(not port.owned(13),"the sea ship is not yours before stage 70")
    g.home()
    g.sail(false,69)
    g.finish(true)
    g.home()
    check(port.owned(13) and port.levels[13]==20,"a new ship joins at the cap of its first tier")
    port.gold=1000000
    for cap in [40,60,60,60]:
        check(port.tier_up(13) and port.levels[13]==cap,"a breakthrough lets a late ship catch up to %d at once"%cap)
    check(not port.tier_up(13) and port.tiers[13]==5,"there is no sixth tier")
    # training: half price behind the best, whole gold, nothing at the cap
    port.xp[13]=1
    check(port.train_price(13)==ceili((port.level_need(60)-1)*.5),"half price rounds up")
    port.gold=port.train_price(13)-1
    check(not port.train(13),"one gold short buys nothing")
    port.gold+=1
    check(port.train(13) and port.gold==0 and port.levels[13]==61 and port.xp[13]==0,"the last coin buys the level")
    port.gold=1000000
    port.levels[13]=80
    check(not port.train(13) and port.gold==1000000,"nothing to train at level 80")
    port.levels[0]=70
    port.xp[0]=0
    check(port.gain_xp(0,5000)==0 and port.xp[0]==0,"a ship at its cap stores nothing")
    port.tiers[0]=5
    check(port.gain_xp(0,port.level_need(70)+port.level_need(71)+7)==2 and port.levels[0]==72 and port.xp[0]==7,"two levels at once keep the rest")
    # a capped ship hears of no learning
    port.coral.cleared=80
    port.levels[0]=80
    port.hull=0
    g.sail(false,79)
    g.finish(true)
    check(not g.r.gifts.any(func(x):return "kinh nghiệm" in str(x) or "Lên cấp" in str(x)),"no learning is announced at the cap")
    g.home()
    # borrowed ships sail at the level of the stage and teach nobody
    port.coral.cleared=80
    port.levels.fill(20)
    port.xp.fill(0)
    for kind in ["day","demo"]:
        if kind=="demo":g.sea_test={"hull":5,"tier":0,"sheet":"","index":0}
        g.sail(false,-1,kind)
        check(g.mode=="play" and g.r.level_me==g.r.level_foe and g.player.max==port.life_at(g.pilot,g.r.level_foe),"%s sails level with the enemy"%kind)
        var known=port.xp.duplicate()
        g.finish(true)
        check(port.levels.max()==20 and port.xp==known,"%s teaches nobody"%kind)
        g.home()
    g.sea_test={}
    # orders sail fifteen levels up
    g.sail(false,-1,"order0")
    if g.run_type=="order0" and g.mode=="play":
        check(g.r.level_foe==g.stop_index+16 and g.r.level_me==20,"an order is fifteen levels harder")
        g.finish(false)
        g.home()
    else:print("LEVEL order0 closed today")
    print("LEVEL failed=%d"%failed)
    quit(1 if failed else 0)
