extends SceneTree
# Frame strips of the new guns and uniques at 1440x2560, and the screens that sell them.
# -- skip|fish|bubble|burst|compass|whale|star|bows|screens ... ; no word draws all. -> OUT (default tmp/arms)
# TIER=0 draws on low graphics. EN=1 in English.
var g
var out
func _initialize():call_deferred("run")
func grab():
	await process_frame
	await RenderingServer.frame_post_draw
	var shot=root.get_texture().get_image()
	shot.convert(Image.FORMAT_RGB8)
	return shot

func stage(gun,unique,stop,hull=1):
	g.home()
	g.dock.hull=hull
	g.dock.tiers[hull]=3
	g.map_seed=4100
	g.sail(false,stop)
	g.r.start=true
	if g.ui.get("cover"):g.ui.cover=null
	g.islands.clear()
	g.render_map()
	g.r.units=[gun,gun] if gun>=0 else []
	g.r.cool=[0.,0.]
	g.r.period=[1.,1.]
	g.r.boost=[0,0]
	g.r.uniques=[unique]
	g.r.grades.fill(2)
	g.player.armament=Vector2i(1,4)
	g.enemies.clear()
	g.player.p=Vector2.ZERO
	g.player.dir=-PI*.5
	g.player.v=Vector2(0.,-4.)
	g.r.time=12.
	for key in ["next_wave","prize_at","sea_at","stream_at","mine_at","call_index","unique_at"]:g.r[key]=INF
	g.r.call_index=99
	g.r.seed_ready=true

func foe(p,role=0,boss=false,dir=-1.5):
	var e=g.spawn(role,g.player.p+p,boss)
	e.dir=dir
	e.reload=99.
	return e

func play(seconds,dt=1./30.):
	for i in int(ceil(seconds/dt)):
		g.fight(dt)
		g.clock+=dt
		g.age_effects(dt)
		g.visuals(dt)
		g.ui.queue_redraw()

# times: seconds after now. Each frame is cut round the fight, and the set laid side by side.
func strip(name_of,times,cut=Rect2(0.,.22,1.,.56)):
	var cells=[]
	var now=0.
	for t in times:
		play(t-now)
		now=t
		var shot=await grab()
		if cells.size()==int(times.size()/2):shot.save_png(out+name_of+"_full.png")
		var size=Vector2(shot.get_size())
		var part=shot.get_region(Rect2i(cut.position*size,cut.size*size))
		part.resize(int(part.get_width()*.5),int(part.get_height()*.5),Image.INTERPOLATE_LANCZOS)
		cells.append(part)
	var w=cells[0].get_width()
	var h=cells[0].get_height()
	var per=int(ceil(cells.size()/2.))
	var sheet=Image.create(w*per+6*(per-1),h*2+6,false,Image.FORMAT_RGB8)
	for i in cells.size():sheet.blit_rect(cells[i],Rect2i(0,0,w,h),Vector2i((i%per)*(w+6),int(i/per)*(h+6)))
	sheet.save_png(out+name_of+".png")
	print("STRIP ",name_of)

func run():
	out=OS.get_environment("OUT") if OS.get_environment("OUT") else ProjectSettings.globalize_path("res://../tmp/arms")
	out+="/"
	DirAccess.make_dir_recursive_absolute(out)
	root.borderless=true
	root.size=Vector2i(1440,2560)
	await process_frame
	g=load("res://fury/main.tscn").instantiate()
	g.test=true
	g.ui.desktop=false
	root.add_child(g)
	g.set_process(false)
	await process_frame
	g.switch_port()
	g.dock.path=""
	g.dock.coral.cleared=90
	g.dock.english=OS.get_environment("EN")!=""
	if OS.get_environment("TIER"):g.set_tier(int(OS.get_environment("TIER")))
	var want=OS.get_cmdline_user_args()
	var all=want.is_empty()
	if all or "skip" in want:
		stage(4,-1,3)
		foe(Vector2(-4.4,-1.6)).hp=900
		foe(Vector2(-5.9,-5.)).hp=900
		foe(Vector2(-1.5,-7.2),1).hp=900
		for e in g.enemies:e.max=900
		play(.02)
		g.r.units=[]
		await strip("skip",[.10,.28,.44,.6,.74,.9,1.06,1.3])
	if all or "fish" in want:
		stage(5,-1,3)
		var e=foe(Vector2(-5.5,-7.),1,false,1.2)
		play(.02)
		g.r.units=[]
		play(.3)
		# It has slipped away to the other side: the fish turns after it.
		e.p=Vector2(4.5,-9.5)
		await strip("fish",[.02,.2,.42,.62,.82,1.02,1.22,1.5])
	if all or "bubble" in want:
		stage(6,-1,13)
		foe(Vector2(-5.5,-1.5),1)
		play(.02)
		g.r.units=[]
		await strip("bubble",[.35,.75,1.05,1.3,1.8,2.5,2.95,3.15])
	if all or "burst" in want:
		stage(7,-1,23)
		for p in [Vector2(-5.3,-.6),Vector2(-6.6,-5.),Vector2(-2.6,-4.4),Vector2(-6.4,4.2),Vector2(-2.9,4.4)]:
			var e=foe(p)
			if p.y<-3.:e.hp=20
		play(.02)
		g.r.units=[]
		await strip("burst",[.12,.6,1.1,1.42,1.6,1.84,2.0,2.5])
	if all or "compass" in want:
		stage(-1,15,33)
		foe(Vector2(-6.,-9.),0)
		foe(Vector2(6.,-14.),1)
		g.steer=Vector2(.5,-1.)
		play(1.6)
		g.steer=Vector2(-.9,-.6)
		play(1.7)
		for i in 5:g.fire(g.player.p+Vector2.from_angle(i*TAU/5.)*4.,-Vector2.from_angle(i*TAU/5.),false,1.,-1,5.)
		g.player.hp=0
		g.fight(.01)
		await strip("compass",[.06,.22,.38,.54,.7,.9,1.08,1.25],Rect2(0.,.2,1.,.6))
	if all or "whale" in want:
		stage(-1,16,13)
		var e=foe(Vector2(-4.6,-5.5),4)
		foe(Vector2(-2.6,-4.5),1)
		foe(Vector2(-6.4,-4.),1)
		play(.02)
		await strip("whale",[.5,1.0,1.25,1.5,1.8,2.15,2.5,2.8])
	if all or "star" in want:
		stage(-1,17,83)
		foe(Vector2(-3.5,-5.),8)
		foe(Vector2(5.,-7.),1)
		play(.02)
		await strip("star",[.3,.6,.75,.9,1.0,1.1,1.3,1.7])
	if all or "bows" in want:
		for bow in 3:
			g.dock.bow=bow
			stage(-1,-1,3,1)
			g.r.bow=bow
			foe(Vector2(-7.,-1.5))
			play(1.1)
			var shot=await grab()
			shot.get_region(Rect2i(360,1000,720,560)).save_png(out+"bow%d.png"%bow)
		print("STRIP bows")
	if all or "screens" in want:await screens()
	if all or "result" in want:
		stage(4,-1,40)
		g.r.blue=[12,6,3,9,14,7,16,8]
		g.r.gold=1220
		g.r.kind="elite"
		g.finish(true)
		g.finale=0.
		for i in 120:
			g.clock+=.05
			g.ui.results_age+=.05
			g.visuals(.05)
			g.ui.queue_redraw()
		(await grab()).save_png(out+"ui_result.png")
	if "perf" in want:
		for gun in [3,7,4,5,6]:
			stage(gun,-1,3,5)
			g.r.units=[gun,gun,gun,gun,gun,gun]
			for key in ["cool","period","boost"]:g.r[key]=[0,0,0,0,0,0]
			for i in 8:foe(Vector2.from_angle(i*TAU/8.)*(5.5+i%3)).merge({"hp":99999,"max":99999},true)
			var most=[0,0,0]
			for i in 200:
				play(1./30.)
				await process_frame
				most[0]=maxi(most[0],RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
				most[1]=maxi(most[1],RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
				most[2]=maxi(most[2],g.effects.size())
			print("STRIP perf %s calls %d triangles %d effects %d"%[g.Dock.GUN[gun],most[0],most[1],most[2]])
	print("STRIPS done")
	quit()

func settle(name_of,frames=50):
	for i in frames:
		g.clock+=.03
		g.ui.tick(.03)
		g.visuals(.03)
		g.ui.queue_redraw()
	(await grab()).save_png(out+"ui_"+name_of+".png")
	print("STRIP ui_",name_of)

func screens():
	var port=g.dock
	g.home()
	port.hull=5
	port.tiers[5]=4
	port.prints=[70,9,31,4,60,20,8,130]
	port.grade=[1,2,1,0,1,2,0,2]
	port.kits[5]=[4,5,1]
	port.extra[5][0]=6
	port.extra[5][1]=7
	port.coral.chests[2][0]=1
	port.bow=2
	g.ui.select_item("shop_outfit")
	await settle("outfit")
	g.ui.select_item("shop_pick3")
	await settle("cung")
	g.ui.select_item("shop_pick3")
	for k in range(4,8):
		g.ui.sheet="outfit"
		g.ui.select_item("slot0")
		g.ui.select_item("shop_gun%d"%k)
		await settle("gun%d"%k)
	g.ui.sheet="outfit"
	g.ui.select_item("slot2")
	for k in [15,16,17]:
		g.ui.select_item("shop_unique%d"%k)
		await settle("unique%d"%k)
	g.ui.sheet=""
	g.ui.select_item("shop_depot")
	g.ui.select_item("shop_ware8")
	await settle("shop")
