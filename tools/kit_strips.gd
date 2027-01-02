extends SceneTree
# What the button does and what each ship does by itself, as strips of six frames at 1440x2560.
# -- skill|passive [hull numbers] ; no number draws all. -> OUT (default tmp/kits)
const SKILL={0:[.15,.5,.9,1.4,2.,3.],1:[.2,.9,2.,3.6,4.1,4.4],2:[.2,.6,1.,1.5,2.2,3.],3:[.2,.6,1.2,2.2,4.,6.6],4:[.3,.8,1.1,1.4,1.8,2.4],
	5:[.3,.8,1.2,1.7,2.2,3.],6:[.08,.2,.4,.65,1.,1.6],7:[.2,.5,1.2,3.,5.,7.8],8:[.08,.25,.5,.9,1.4,2.2],9:[.06,.16,.3,.5,.9,1.5],
	10:[.2,.6,1.2,2.,3.,4.2],11:[.2,.7,1.4,2.4,4.,7.],12:[.1,.3,.5,.7,1.,1.5],13:[.3,1.,2.,3.5,5.,6.8],14:[.15,.6,1.4,2.6,4.5,7.2],
	15:[.3,.8,1.4,2.2,3.,3.8],16:[.2,.6,1.2,2.,3.,4.2],17:[.15,.45,.8,1.1,1.5,1.85],18:[.2,.5,1.,2.,4.,6.4],19:[.1,.4,.7,1.,1.4,2.],
	20:[.08,.25,.6,1.3,2.4,3.6],21:[.2,.6,1.2,2.2,4.,6.],22:[.3,.9,1.6,2.4,3.2,4.2],23:[.3,.8,1.4,2.,2.8,3.8],24:[.25,.5,.9,1.8,3.2,6.]}
const OWN={0:[.1,.3,.6,1.,1.5,2.2],1:[.1,.3,.6,1.,1.5,2.2],2:[.1,.25,.45,.7,1.1,1.6],3:[.4,.9,1.5,2.2,3.,4.],4:[.1,.25,.45,.7,1.1,1.6],5:[.05,.15,.3,.5,.8,1.3],
	6:[.3,.7,1.1,1.5,2.,2.6],7:[.1,.3,.5,.7,1.,1.5],8:[.3,.9,1.6,2.4,3.2,4.],9:[.05,.15,.3,.6,1.,1.6],10:[.1,.22,.34,.5,.8,1.3],11:[.2,.5,1.,1.6,2.1,2.6],
	12:[.3,.9,1.6,2.4,3.2,4.],13:[.25,.45,.65,.85,1.1,1.6],14:[.05,.15,.3,.5,.8,1.2],16:[.05,.15,.3,.5,.8,1.3],18:[.4,1.,2.,3.,4.2,5.],19:[.3,.6,.9,1.2,1.6,2.],20:[.15,.3,.4,.5,.65,.9]}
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
	if h==24:foe(Vector2(1.5,10.5),0,3.)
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
		0:for p in [Vector2(3.5,-6.),Vector2(-6.,-2.),Vector2(5.,5.)]:r.loot.append({"id":7,"p":p,"count":1,"dropped":r.time,"gun":0,"plans":1})
		1:
			g.enemies.clear()
			r.cool.fill(.05)
			foe(Vector2(-7.4,-17.),0,1.,0.,false)
			foe(Vector2(7.5,-13.5),0,1.,0.,false)
			g.player.dir=-PI*.5
		2:
			g.enemies.clear()
			g.steer=Vector2.UP
			g.player.hp=g.player.max*.5
			play(1.)
			foe(g.player.v*.0+Vector2(.2,-5.4),0,2.,0.,false)
		4,7,20:r.cool.fill(.05)
		5:
			r.cool.fill(.05)
			r.rounds=3.95
		6:g.steer=Vector2.UP
		8:
			for e in g.enemies:e.reload=1.
		9:r.jolts=5
		10:
			g.enemies[0].hp=1
			for p in [Vector2(-6.6,-4.6),Vector2(-3.6,-5.2)]:foe(p,0,.5)
		12:
			g.player.hp=g.player.max*.2
			r.cool.fill(.1)
		14:r.sided=2
		16:
			g.player.hp=g.player.max*.5
			g.enemies[1].hp=1
		19:g.steer=Vector2.RIGHT
	play(.05)
	if h==10:g.hit(g.enemies[0],50.)
	if h==16:g.hit(g.enemies[1],50.)
	if h==9:g.hit(g.enemies[1],5.,-1,g.enemies[1].p,Vector2.RIGHT)
	if h==7:g.damage(12.)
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
