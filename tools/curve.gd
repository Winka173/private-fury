extends SceneTree
# Pressure of the first ten stages for a hand that only sails in circles. Six different seas each.
var g
func _initialize():call_deferred("run")
func run():
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    var port=g.dock
    port.path=""
    var total=0
    for i in 10:
        var lows=[]
        var won=0
        for s in 6:
            seed(s*31+7)
            g.map_seed=100+s*57
            g.battery.dispersion.seed=s
            port.coral.cleared=i
            port.coral.selected=i
            port.grade.fill(0)
            port.prints.fill(i*8)
            port.gold=i*330
            for gun in 4:
                while port.upgrade(gun):pass
            g.home()
            g.sail(false)
            var low=1.
            for f in 4000:
                g.steer=Vector2.from_angle((.5+.07*s)*g.r.time*(1. if s%2 else -1.))
                if g.can_salvo():g.unleash()
                g.fight(.1)
                g.age_effects(.1)
                low=minf(low,g.player.hp/float(g.player.max))
                if g.mode!="play":break
            won+=int(g.r.won)
            lows.append(roundi(low*100))
            if g.mode=="play":g.finish(false)
            g.home()
        lows.sort()
        total+=won
        print("CURVE stage %d won %d of 6 · lowest hull %s"%[i+1,won,lows])
    print("CURVE ",total," of 60")
    quit()
