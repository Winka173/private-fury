extends SceneTree
# Every special mode sailed by a bot with a shield: no errors, no stuck state, always a result.
var g
var failed=0

class Almanac extends "res://fury/coral.gd":
    var shift=0
    func today():return super.today()+shift

func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        failed+=1
        push_error("FAIL "+str(label))

func run():
    seed(61)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=61
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    var port=g.dock
    port.path=""
    port.coral=Almanac.new()
    port.coral.cleared=80
    port.records.fill(1)
    port.tiers.fill(5)
    port.levels.fill(80)
    # Kind, then the day for the daily voyage or the hull for a trial.
    var plan=[]
    for i in 8:plan.append(["day",i])
    for i in 5:plan.append(["order%d"%i,0])
    for i in g.Dock.HULLS.size():plan.append(["demo",i])
    plan.append(["deep",0])
    for row in plan:
        var kind=row[0]
        g.home()
        port.hull=(row[1]*3+7)%g.Dock.HULLS.size()
        port.coral.shift=row[1] if kind=="day" else 0
        if kind=="demo":g.sea_test={"hull":row[1],"tier":0,"sheet":"fleet","slot":0,"index":0,"gun":0,"barrel":0,"priority":0}
        g.sail(false,-1,kind)
        if g.mode!="play":
            check(kind.begins_with("order"),kind+" did not start")
            print("MODE %s closed"%kind)
            continue
        var spot=g.player.p
        var still=0.
        var worst=0.
        for f in 7000:
            g.steer=Vector2.from_angle(.69*g.r.time)
            g.grant("shield",1.)
            if kind=="deep" and g.r.time>680.:break
            if g.can_salvo():g.unleash()
            g.fight(.1)
            g.clock+=.1
            g.age_effects(.1)
            if f%20==0:g.visuals(.1)
            still=0. if g.player.p.distance_to(spot)>.6 else still+.1
            if still==0.:spot=g.player.p
            worst=maxf(worst,still)
            check(is_finite(g.player.p.x+g.player.p.y+g.player.v.x+g.player.v.y),kind+" lost the ship")
            for e in g.enemies:
                if e.boss and g.r.time>300. and kind!="deep":g.hit(e,200.)
            if g.mode!="play":break
        if kind=="deep":
            check(g.mode=="play" and g.r.floor>=15,"the endless sea climbs: floor %d"%g.r.floor)
            check(g.level_foe()==mini(150,80+2*(g.r.floor-1)),"its level follows the floor")
            g.finish(false)
        check(g.mode=="result","%s %d ends, mode %s"%[kind,row[1],g.mode])
        print("MODE %-6s %2d hull %2d stage %2d time %3d sunk %3d still %.1f foes %d"%[kind,row[1],g.pilot,g.stop_index+1,g.r.time,g.r.kills,worst,g.enemies.size()])
    g.home()
    print("MODES failed=%d"%failed)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit(int(failed>0))
