extends SceneTree
const Game=preload("res://combat.gd")
var failures=0
var g

func verify(ok,label):
    if ok:return
    push_error(label)
    failures+=1

func reset():
    g.begin(6)
    g.enemies.clear()
    g.r.loot.clear()
    g.r.boats.clear()
    g.r.start=true
    g.player.p=Vector2.ZERO
    g.player.dir=0.
    g.islands.clear()
    g.r.lv[7]=3
    g.r.branch[7]=0
    g.r.bow_cd=600.
    g.r.reload[0]=600.
    g.flotilla.outfit(g)

func _initialize():
    g=Game.new()
    g.d=g.book.d
    g.d.clear=80
    g.book.path=""
    g.map_seed=34
    reset()
    for boat in g.r.boats.slice(0,2):
        g.r.boats=[boat]
        boat.p=Vector2(0.,-6.)
        boat.dir=0.
        boat.goal=Vector2(10.,-6.)
        for frame in 60:g.flotilla.pilot(g,boat,1./60.)
        var limit=4.35 if boat.slot==-1 else 3.85
        print("Speed after one second for ",boat.slot," ",boat.v.length())
        verify(boat.v.length()<=limit and boat.v.length()>limit*.87,"reduced cruising pace")
    reset()
    var a=g.spawn(0,Vector2(4.,8.))
    var b=g.spawn(0,Vector2(4.,-8.))
    var bearings=[]
    for i in 60:
        g.r.time+=1./60.
        g.weapons(1./60.)
        if i==0:
            verify(g.r.boats.size()==3,"collector and two escorts")
            verify(g.r.boats[1].target==a.id and g.r.boats[2].target==b.id,"different bearings")
        if bearings.size()<2 and bearings.size()<g.shots.filter(func(s):return not s.has("arrow")).size():
            bearings.append(i)
            var shot=g.shots[-1]
            var escort=g.r.boats[bearings.size()]
            var axis=shot.v.normalized()
            var port=axis.rotated(-escort.dir)/Vector2(2.83,1.24)
            var tip=escort.p+axis*escort.size/port.length()
            verify(shot.start.distance_to(tip)<.001 and shot.start==shot.muzzle and shot.p==shot.start,"own muzzle")
    verify(bearings.size()==2 and bearings[1]-bearings[0]>15,"independent reload")
    var prior=g.r.boats[1].p
    g.player.dir=PI
    g.weapons(1./60.)
    verify(g.r.boats[1].p.distance_to(prior)<.35,"no rigid rotation")
    g.persist()
    g.book.pending=bytes_to_var(var_to_bytes(g.r))
    var old=g.r.boats.duplicate(true)
    g.resume_run()
    verify(g.r.boats==old,"saved courses, positions and shot timers")
    g.book.pending.erase("boats")
    g.resume_run()
    verify(g.r.boats.size()==3,"legacy voyage")
    reset()
    g.r.lv[7]=8
    g.r.lv[12]=1
    g.drop(Vector2(-9.,0.),7)
    for i in 260:
        g.r.time+=.05
        g.weapons(.05)
        g.salvage(.05)
    verify(g.r.loot.is_empty() and g.r.gold>0,"salvage far outside magnet")
    verify(g.r.boats.size()==4,"three escorts and collector")
    reset()
    g.islands=[[0.,0.,4.,"palm"]]
    g.player.p=Vector2(8.,0.)
    g.r.boats[1].p=Vector2(-8.,0.)
    var closest=100.
    var returned=false
    for i in 240:
        g.r.time+=.05
        g.weapons(.05)
        var ship=g.r.boats[1]
        closest=minf(closest,ship.p.length())
        if ship.p.distance_to(g.player.p)<7.:returned=true
    print("Reef clearance ",closest-4.," recall ",returned," shots at 60 Hz ",bearings)
    verify(closest>=4.35 and returned,"recover around island without warping")
    reset()
    g.r.lv[7]=0
    g.r.sites.clear() # Isolate the bow gun from closer fort targets.
    g.r.reload[0]=0.
    g.spawn(3,Vector2(12.,0.))
    g.weapons(.016)
    verify(g.shots.size()==1 and abs(g.shots[0].v.length()-15.5)<.001,"heavy shot")
    verify(g.r.reload[0]>3.38 and g.shots[0].damage>=69.,"reload and damage")
    g.free()
    print("Fleet QA failures ",failures)
    quit(failures)

