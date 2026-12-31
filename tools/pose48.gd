extends SceneTree
func _initialize():call_deferred("run")
func run():
    var g=load("res://sea.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    var head=MeshInstance3D.new()
    g.add_child(head)
    var rig=g.abyss.rig(g,head,false,true)
    var a=[]
    for k in 10:
        var t=Time.get_ticks_usec()
        for j in 200:
            g.abyss.pose(g,rig,j/60.,j/60.-1.,2.,0.,0.,true)
        a.append((Time.get_ticks_usec()-t)/200.)
    a.sort()
    print("pose median us ",(a[4]+a[5])*.5," trials ",a)
    for sound in g.sfx+g.score.tracks:sound.stop()
    g.queue_free()
    await create_timer(.28).timeout
    quit()
