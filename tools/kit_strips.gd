extends SceneTree
# What the button does and what each ship does by itself, as strips of six frames at 1440x2560.
# -- skill|passive [hull numbers] ; no number draws all. -> OUT (default tmp/kits)
const SKILL={0:[.15,.5,.9,1.4,2.,3.],1:[.2,.7,1.4,2.3,3.4,4.4],2:[.2,.6,1.,1.5,2.2,3.],3:[.15,.6,1.2,1.9,2.7,3.6],4:[.2,.8,1.6,2.6,4.,5.6],
	5:[.08,.25,.5,.9,1.6,3.],6:[.08,.2,.4,.65,1.,1.6],7:[.3,1.,2.,3.,4.5,6.2],8:[.08,.25,.5,.9,1.4,2.2],9:[.06,.16,.3,.5,.9,1.5],
	10:[.3,.8,1.2,1.6,2.1,3.],11:[.2,.7,1.4,2.4,3.4,5.],12:[.3,.8,1.4,2.2,3.,4.],13:[.3,1.,2.,3.5,5.,6.8],14:[.15,.5,1.,1.8,2.8,4.],
	15:[.3,.8,1.4,2.2,3.,3.8],16:[.2,.6,1.2,2.,3.,4.2],17:[.2,.6,1.,1.6,2.4,3.4],18:[.2,.8,1.8,3.,4.05,4.5],19:[.1,.4,.7,1.,1.4,2.],
	20:[.08,.2,.4,.7,1.2,2.],21:[.3,.8,1.2,1.6,2.1,3.],22:[.3,.9,1.6,2.4,3.2,4.2],23:[.3,.8,1.4,2.,2.8,3.8],24:[.2,.6,1.,1.6,2.4,3.4]}
const OWN={0:[.1,.3,.6,1.,1.5,2.2],1:[.3,.6,1.,1.5,2.,2.6],3:[.4,.9,1.5,2.2,3.,4.],4:[.1,.25,.45,.7,1.1,1.6],5:[.05,.15,.3,.5,.8,1.3],
	6:[.3,.7,1.1,1.5,2.,2.6],8:[.3,.7,1.1,1.5,2.,2.6],9:[.05,.12,.22,.34,.5,.9],10:[.1,.22,.34,.5,.8,1.3],11:[.3,.7,1.1,1.6,2.2,3.],
	12:[.3,.9,1.6,2.4,3.2,4.],13:[.4,1.,1.8,2.8,3.8,4.6],14:[.05,.15,.3,.5,.8,1.2],18:[.4,1.,2.,3.,4.2,5.],19:[.35,.55,.75,1.,1.3,1.8]}
var g
var out
func _initialize():call_deferred("run")
func grab():
	await process_frame
	await RenderingServer.frame_post_draw
	var shot=root.get_texture().get_image()
	shot.convert(Image.FORMAT_RGB8)
	return shot

func stage(hull,stop):
	g.home()
	g.dock.hull=hull
	g.dock.tiers[hull]=3
	g.dock.levels[hull]=stop+1
	g.dock.grade.fill(2)
	g.dock.kits[hull]=[0,2,-1]
	g.map_seed=4100+hull
	g.sail(false,stop)
	g.r.start=true
	if g.ui.get("cover"):g.ui.cover=null
	g.islands.clear()
	g.render_map()
	g.enemies.clear()
	g.player.p=Vector2.ZERO
	g.player.dir=-PI*.5
	g.player.v=Vector2(0.,-4.)
	g.r.time=12.
	for key in ["next_wave","prize_at","sea_at","mine_at","unique_at"]:g.r[key]=INF
	g.r.seed_ready=true

func foe(p,role=0,hp=1.,dir=PI*.5,shoots=true):
	var e=g.spawn(role,g.player.p+p,false)
	e.dir=dir
	e.reload=.5 if shoots else 99.
	e.hp*=hp
	return e

func play(seconds,dt=1./30.):
	for i in int(ceil(seconds/dt)):
		g.fight(dt)
		g.clock+=dt
		g.age_effects(dt)
		g.visuals(dt)
		g.ui.queue_redraw()

func strip(name_of,times):
	var cells=[]
	var now=0.
	for t in times:
		play(t-now)
		now=t
		var shot=await grab()
		if cells.size()==2:shot.save_png(out+name_of+"_full.png")
		shot.resize(480,853,Image.INTERPOLATE_LANCZOS)
		cells.append(shot)
	var sheet=Image.create(480*6+6*5,853,false,Image.FORMAT_RGB8)
	for i in cells.size():sheet.blit_rect(cells[i],Rect2i(0,0,480,853),Vector2i(i*486,0))
	sheet.save_png(out+name_of+".png")
	print("STRIP ",name_of)

func skill(h):
	stage(h,4+(h*7)%90)
	var hurt=.35 if h==0 else .8
	for p in [Vector2(-5.,-3.),Vector2(4.6,-5.2),Vector2(5.6,1.5),Vector2(-6.2,3.4),Vector2(.6,-9.),Vector2(-2.,7.4)]:foe(p,0,hurt)
	if h in [2,17]:foe(Vector2(0,-4.5),0,.5)
	play(.5)
	g.player.hp=g.player.max*(.35 if h==0 else (.6 if h==12 else .8))
	g.r.charge=100.
	if not g.unleash():print("FAIL no skill ",h)
	await strip("skill%02d"%h,SKILL[h])

func own(h):
	stage(h,4+(h*7)%90)
	for p in [Vector2(-5.,-3.),Vector2(4.6,-5.2),Vector2(5.6,1.5),Vector2(-6.2,3.4)]:foe(p,0,1.,PI*.5,h in [1,11,12,14])
	var r=g.r
	r.clock_at=INF
	r.cool.fill(99.)
	match h:
		0:
			g.player.hp=g.player.max*.5
			r.loot.append({"id":7,"p":Vector2(0,-2.2),"count":1,"dropped":r.time,"gun":0,"plans":1})
		4:r.cool.fill(.05)
		5:
			r.cool.fill(.05)
			r.rounds=3.95
		6:
			g.enemies.clear()
			g.steer=Vector2.UP
			play(2.4)
			for p in [Vector2(1.9,-6.),Vector2(-2.,-9.),Vector2(2.2,-12.)]:foe(p,0,.5,-PI*.5,false).size=.45
		8:
			g.enemies.clear()
			g.steer=Vector2.UP
			play(2.4)
			foe(Vector2(.8,-5.),0,.02,0.,false)
		9:
			r.kills=2
			g.enemies[0].hp=1
		10:
			g.enemies[0].hp=1
			for p in [Vector2(-6.6,-4.6),Vector2(-3.6,-5.2)]:foe(p,0,.5)
		12:
			g.player.hp=g.player.max*.2
			r.cool.fill(.1)
		14:r.sided=2
	play(.05)
	if h in [9,10]:g.hit(g.enemies[0],50.)
	if h==14:
		g.shots.clear()
		g.fire(g.player.p+Vector2(3.4,0.),Vector2.LEFT,false,4.)
	if g.skills.CLOCKS.has(h):r.clock_at=r.time+.1
	await strip("own%02d"%h,OWN[h])
	g.steer=Vector2.ZERO

func run():
	out=OS.get_environment("OUT") if OS.get_environment("OUT") else ProjectSettings.globalize_path("res://../tmp/kits")
	out+="/"
	DirAccess.make_dir_recursive_absolute(out)
	root.borderless=true
	root.size=Vector2i(1440,2560)
	await process_frame
	await process_frame
	g=load("res://fury/main.tscn").instantiate()
	g.test=true
	g.ui.desktop=false
	root.add_child(g)
	g.set_process(false)
	await process_frame
	g.switch_port()
	g.dock.path=""
	g.dock.coral.cleared=100
	var want=Array(OS.get_cmdline_user_args())
	var picks=want.filter(func(w):return w.is_valid_int()).map(func(w):return int(w))
	if not "passive" in want:
		for h in SKILL:
			if picks.is_empty() or h in picks:await skill(h)
	if not "skill" in want:
		for h in OWN:
			if picks.is_empty() or h in picks:await own(h)
	g.queue_free()
	await process_frame
	quit()
