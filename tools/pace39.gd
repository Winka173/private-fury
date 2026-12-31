extends SceneTree
# Stationary duel with stock gear. Compare damage from automatic guns and arrows only.
func _initialize():
    var g=preload("res://combat.gd").new()
    g.book.path=""
    g.d=g.book.d
    g.d.intro=true
    g.d.clear=80
    for role in [0,1,4,8]:
        var samples=[]
        var hp=0
        for trial in 21:
            g.map_seed=391+trial
            g.begin(0)
            g.player.p=Vector2.ZERO
            g.player.dir=0.
            g.enemies.clear()
            g.r.sites.clear()
            g.r.start=true
            var e=g.spawn(role,Vector2(0,9.))
            hp=e.hp
            for step in 3600:
                g.r.time+=1./60.
                g.weapons(1./60.)
                g.projectiles(1./60.)
                if e.hp<=0:break
            samples.append(g.r.time)
        samples.sort()
        print("role ",role," HP ",hp," player ",g.player.max," median seconds ",snappedf(samples[10],.01)," low ",samples[0]," high ",samples[-1])
    g.free()
    quit()

