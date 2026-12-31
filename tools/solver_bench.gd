extends SceneTree
# The same pile-up solved again and again: the lowest time is the work, the rest is the PC.
var g
func _initialize():call_deferred("run")
func run():
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=77
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=80
    g.sail(false,63)
    g.r.start=true
    for heap in [6,10,14,18]:
        g.enemies.clear()
        for i in heap:
            var e=g.spawn([0,1,4,8,2][i%5],g.player.p+Vector2.from_angle(i*2.4)*(1.6+.42*i))
            e.dir=i*1.7
        var home=g.enemies.map(func(e):return [e.p,e.dir])
        var at=g.player.p
        var best=1<<30
        var list=[]
        for k in 300:
            for i in heap:
                g.enemies[i].p=home[i][0]
                g.enemies[i].dir=home[i][1]
                g.enemies[i].v=Vector2.ZERO
                g.enemies[i].hp=999.
                g.enemies[i].hull_at=1e9
            g.player.p=at
            g.player.hp=g.player.max
            g.hulls.mark(g)
            g.hulls.solve(g,.016)
            list.append(g.hulls.cost)
        list.sort()
        print("BENCH %d ships in a heap · %d tests · best %d us · median %d us · 95%% %d us"%[heap,g.hulls.tests,list[0],list[150],list[285]])
    quit()
