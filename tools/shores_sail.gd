extends SceneTree
# Rams every new island from sixteen sides, then turns away. Nothing may enter the land or stay caught.
# godot --headless --path game --script ../tools/shores_sail.gd
var g
func _initialize():call_deferred("run")
func depth(boat):
    var worst=0.
    var axis=Vector2.from_angle(boat.dir)*boat.size*boat.get("keel",1.)
    for i in [0.,-2.36,2.28]:
        for a in g.islands:worst=maxf(worst,a[2]-(boat.p+axis*i).distance_to(Vector2(a[0],a[1])))
    return worst
func run():
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=80
    var deep=0.
    var caught=0
    var total=0
    for z in 8:
        g.ui.select_item("chart")
        g.ui.select_item("stop"+str(z*10+3))
        g.ui.select_item("route")
        g.ui.select_item("short")
        for i in 3:g.fight(.05)
        for form in 6:
            var kind=["port","village","lagoon","arch","palm","palm"][form]
            for k in 16:
                g.r.next_wave=99999.
                g.enemies.clear()
                g.shots.clear()
                if g.mode!="play":g.phase("play")
                var way=Vector2.from_angle(k*TAU/16)
                # The slot in the list picks between the two small forms.
                g.islands.assign([[900.,900.,1.,"arch"],[950.,900.,1.,"arch"],[999.,900.,1.,"arch"]])
                g.islands[2 if form==5 else 0]=[0.,0.,5.,kind]
                g.shores.build(g)
                for a in g.islands:
                    if a[0]>800.:a[2]=.01
                g.player.p=-way*14.
                g.player.dir=way.angle()
                g.player.v=way*3.
                g.r.start=true
                var hold=0.
                for t in 210:
                    g.player.hp=g.player.max
                    g.steer=way if t<120 else -way
                    g.fight(.05)
                    g.enemies.clear()
                    if g.mode!="play":g.phase("play")
                    hold=maxf(hold,depth(g.player))
                    if t==119:g.set_meta("at",g.player.p)
                total+=1
                deep=maxf(deep,hold)
                var gone=g.player.p.distance_to(g.get_meta("at"))
                if hold>.35 or gone<3.:
                    caught+=1
                    if caught<14:print("  %d_%s side %d in %.2f away %.1f"%[z,kind+("ab"[int(form==5)] if form>3 else ""),k,hold,gone])
        g.home()
    print("SAIL runs=%d deepest=%.2f bad=%d"%[total,deep,caught])
    quit()
