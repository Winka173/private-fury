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
    check(port.levels.size()==20 and port.levels[0]==1 and port.level_cap(0)==20,"a new ship starts at level 1 under a cap of 20")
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
    print("LEVEL failed=%d"%failed)
    quit(1 if failed else 0)
