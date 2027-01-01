extends SceneTree
# The eight guns at the same quality, level and barrel against one mid-size ship, five close together, and a small fast one. Then what each
# new gun, unique and bow promises. Prints the table and ARMS failed=0. "table" prints only the table.
# The band: on one ship a new gun lies between the weakest and the strongest of the first four. The heavy gun stays within a quarter
# of the mortar on five ships and under three quarters of the weakest old gun on the fast one.
const SPAN=180.
var g
var failed=0
func _initialize():call_deferred("run")
func check(ok,label):
	if not ok:
		failed+=1
		push_error("FAIL "+str(label))

func setup(gun,unique=-1,stop=35,rank=1,slots=1):
	g.home()
	g.dock.hull=0
	g.dock.tiers[0]=1
	g.map_seed=4100
	g.sail(false,stop)
	g.r.start=true
	g.r.units=[gun,gun].slice(0,slots)
	g.r.cool=[0.,0.].slice(0,slots)
	g.r.period=g.r.cool.duplicate()
	g.r.boost=[0,0].slice(0,slots)
	g.r.uniques=[unique]
	g.r.grades.fill(rank)
	g.r.sockets=""
	g.r.arrow=0
	g.player.armament=Vector2i(1,0)
	g.enemies.clear()
	g.islands.clear()
	g.rng.seed=77
	for key in ["next_wave","prize_at","sea_at","call_index","limit","stream_at","unique_at","mine_at"]:g.r[key]=INF
	g.r.call_index=99

func foe(p,size=.72,role=0):
	var e=g.spawn(role,p)
	e.size=size
	e.max=9999999.
	e.hp=e.max
	e.v=Vector2.ZERO
	return e

# Only the guns and what flies: nobody sails on its own and nobody shoots back.
func step(dt):
	g.r.time+=dt
	for e in g.enemies:e.flash=0.
	g.guns(dt)
	g.projectiles(dt)
	g.arms.tick(g,dt)
	g.effects.clear()
	if g.enemies.any(func(e):return e.hp<=0):g.enemies=g.enemies.filter(func(e):return e.hp>0)

func dealt():
	var n=0.
	for e in g.enemies:n+=e.max-e.hp
	return n

# One gun on the port side. The targets keep their own course, whatever hits them.
func measure(gun,scene,seconds=SPAN):
	setup(gun)
	g.player.p=Vector2.ZERO
	g.player.dir=-PI*.5
	g.player.v=Vector2.ZERO
	var far=8.
	match scene:
		0:foe(Vector2(-far,0.))
		1:
			foe(Vector2(-far,0.))
			for i in 4:foe(Vector2(-far,0.)+Vector2.from_angle(i*TAU/4.+.5)*2.9)
		2:foe(Vector2(-far,0.),.5,1)
	var spots=g.enemies.map(func(e):return e.p)
	var dt=1./30.
	for i in int(seconds/dt):
		var t=i*dt
		for k in g.enemies.size():
			var e=g.enemies[k]
			var q=e.p
			if scene<2:
				# Under easy sail, to and fro.
				var way=Vector2(.5*sin(t*.31+k*.1),1.9*sin(t*.42))
				e.p=spots[k]+way
			else:
				# A cutter that jinks: quick, and never long on one course.
				e.p=spots[k]+Vector2(1.7*sin(t*1.25),5.2*sin(t*.93)+1.3*sin(t*2.1))
			e.v=(e.p-q)/dt
			if e.v.length()>1.:e.dir=e.v.angle()
			e.erase("snare")
			if e.has("bubble"):e.v=Vector2.ZERO
		step(dt)
	return dealt()/seconds

func table():
	var rows=[]
	for gun in 8:
		var row=[]
		for scene in 3:row.append(measure(gun,scene))
		rows.append(row)
	print("TABLE damage a second, one gun, quality Lam, three minutes")
	print("TABLE %-16s %8s %8s %8s"%["gun","one","five","fast"])
	for gun in 8:print("TABLE %-16s %8.2f %8.2f %8.2f"%[g.Dock.GUN[gun],rows[gun][0],rows[gun][1],rows[gun][2]])
	return rows

func run():
	g=load("res://fury/main.tscn").instantiate()
	g.test=true
	root.add_child(g)
	g.set_process(false)
	await process_frame
	g.switch_port()
	g.dock.path=""
	g.dock.coral.cleared=80
	var rows=table()
	if not "table" in OS.get_cmdline_user_args():
		band(rows)
		gun_rules()
		unique_rules()
		bow_rules()
		earned()
		same_voyage()
	print("ARMS failed=%d"%failed)
	quit(int(failed>0))

func band(rows):
	for scene in 3:
		var old=range(4).map(func(i):return rows[i][scene])
		for gun in range(4,8):
			var now=rows[gun][scene]
			if scene==0:check(now>=old.min()*.97 and now<=old.max()*1.03,"%s on one ship: %.2f is outside %.2f to %.2f"%[g.Dock.GUN[gun],now,old.min(),old.max()])
			elif scene==1:check(now<=old.max()*1.25,"%s on five ships: %.2f against %.2f"%[g.Dock.GUN[gun],now,old.max()])
			elif gun!=5:check(now<=old.max()*1.03,"%s on the fast ship: %.2f against %.2f"%[g.Dock.GUN[gun],now,old.max()])
	check(rows[7][1]<=rows[3][1]*1.25,"the heavy gun beats the mortar on five by %.2f"%(rows[7][1]/rows[3][1]))
	check(rows[7][1]>=rows[3][1]*.8,"the heavy gun is worth its powder on five")
	check(rows[7][2]<=rows[0][2]*.75,"the heavy gun loses on the fast ship: %.2f against %.2f"%[rows[7][2],rows[0][2]])
	check(rows[5][2]>rows[0][2],"the swordfish finds the fast ship")
	check(g.Dock.RELOAD[7]==g.Dock.RELOAD.max() and g.Dock.NEAR[7]>0.,"the heavy gun is the slowest and has a least range")

func wait(seconds,dt=1./30.):
	for i in int(seconds/dt):step(dt)

func gun_rules():
	# The stone: two ships in a row at the lower qualities, three at violet, each blow weaker.
	for rank in 4:
		setup(4,-1,35,rank)
		for i in 4:foe(Vector2(-6.-3.4*i,0.))
		g.guns(.01)
		g.r.units=[]
		wait(4.)
		var hurt=g.enemies.map(func(e):return e.max-e.hp).filter(func(n):return n>0.)
		check(hurt.size()==[2,2,3,3][rank],"stone of quality %d struck %d ships"%[rank,hurt.size()])
		for i in range(1,hurt.size()):check(hurt[i]<hurt[i-1],"each skip is weaker: %s"%[hurt])
	# The fish turns after a ship that is no longer where it was.
	setup(5)
	var e=foe(Vector2(-9.,0.),.5,1)
	g.guns(.01)
	g.r.units=[]
	wait(.7)
	e.p=Vector2(-4.,-9.)
	wait(4.5)
	check(e.hp<e.max and g.r.arms.fly.is_empty(),"the swordfish follows")
	# The bubble lifts a small ship, holds helm and guns, drops it, and does not take it again at once.
	setup(6)
	e=foe(Vector2(-6.,0.),.5,1)
	e.v=Vector2(3.,0.)
	g.guns(.01)
	g.r.units=[]
	wait(1.6)
	check(e.has("bubble") and e.snare>g.r.time and not g.hulls.solid(g,e),"a small ship is lifted")
	var at=e.p
	var early=e.max-e.hp
	for i in 20:g.hostile(e,.05)
	check(e.p.distance_to(at)<.01 and g.shots.is_empty(),"it cannot steer or fire")
	g.r.time+=2.
	wait(.1)
	check(not e.has("bubble") and e.max-e.hp>early*2.,"it falls and is hurt: %d then %d"%[early,e.max-e.hp])
	g.arms.enfold(g,e,10.,e.p,Vector2.RIGHT)
	check(not e.has("bubble"),"not twice in a row")
	# Nothing big is ever lifted.
	for kind in ["elite","boss","flagship","fort"]:
		setup(6)
		e=g.spawn(8,Vector2(-7.,0.),kind=="boss")
		if kind=="flagship":e.flagship=true
		if kind=="fort":check(not g.arms.hit_small({"size":.5,"boss":false,"role":0,"fort":0,"model":"x"}),"no wall is lifted")
		var was=e.hp
		g.arms.enfold(g,e,10.,e.p,Vector2.RIGHT)
		check(not e.has("bubble") and e.hp<was and e.get("mired",0.)>g.r.time,kind+" is only hurt and slowed")
	# The heavy shell: least range, and one blow for each ship however many fragments reach it.
	setup(7)
	e=foe(Vector2(-3.5,0.))
	g.guns(.01)
	check(g.r.get("arms",{"fly":[]}).fly.is_empty(),"too near for the heavy gun")
	setup(7,-1,35,0)
	e=foe(Vector2(-9.,0.))
	var side=foe(Vector2(-9.,5.1))
	g.rng.seed=5
	g.guns(.01)
	g.r.units=[]
	wait(4.)
	check(e.max-e.hp>0. and e.max-e.hp<=g.Dock.POWER[7]*1.85+1. and side.hp<side.max and side.max-side.hp<e.max-e.hp,"core %d, fragments %d"%[e.max-e.hp,side.max-side.hp])
	check(g.r.arms.fly.is_empty(),"nothing is left in the air")

func unique_rules():
	# The compass: back where the ship was, with the hull it had, never under a quarter, once, and before the Vermilion Bird.
	for low in 2:
		g.home()
		g.dock.hull=22
		g.pilot=22
		setup(0,15)
		g.pilot=22
		foe(Vector2(-12.,0.))
		g.enemies[0].v=Vector2.ZERO
		g.r.uniques=[15]
		g.player.hp=int(g.player.max*(.8 if low==0 else .1))
		var had=g.player.hp
		g.player.p=Vector2.ZERO
		for i in 60:
			g.player.p=Vector2(0.,-i*.1)
			g.r.time+=.05
			g.arms.tick(g,.05)
		g.fire(g.player.p+Vector2(3.,0.),Vector2.LEFT,false,50.)
		g.player.hp=0
		check(g.arms.rewind(g),"the compass turns")
		check(g.player.hp==(had if low==0 else ceili(g.player.max*.25)) and not g.r.get("reborn",false),"hull %d of %d"%[g.player.hp,g.player.max])
		for i in 40:
			if not g.r.has("rewind"):break
			g.fight(.05)
		check(not g.r.has("rewind") and g.player.p.distance_to(Vector2.ZERO)<.9,"three seconds back: %s"%[g.player.p])
		check(g.shots.filter(func(s):return not s.good and s.damage==50.).is_empty() and g.buff("shield"),"shells near it are gone")
		g.player.hp=0
		check(not g.arms.rewind(g),"only once a voyage")
		g.fight(.02)
		check(g.r.get("reborn",false) and g.player.hp>0 and g.mode=="play","then the Vermilion Bird rises")
	# The whale: under the strongest, small ones thrown aside, a ruler only hurt.
	setup(0,16)
	g.r.units=[]
	var big=foe(Vector2(8.,0.),.8)
	big.hp*=.9
	var small=foe(Vector2(9.5,1.6),.5,1)
	small.hp*=.5
	wait(5.6)
	check(small.v.length()>3. and big.hp<big.max*.9 and small.hp<small.max*.5,"the whale throws the small one")
	setup(0,16)
	g.r.units=[]
	var king=g.spawn(8,Vector2(8.,0.),true)
	var at=king.p
	var was=king.hp
	wait(5.6)
	check(king.hp<was and king.p==at and king.v.length()<.1,"a ruler only takes the blow")
	# The star: on the strongest, every eight seconds, marked first.
	setup(0,17)
	g.r.units=[]
	big=foe(Vector2(8.,0.),.8)
	small=foe(Vector2(-8.,0.),.5,1)
	small.hp*=.5
	wait(4.3)
	check(g.r.arms.stars.size()==1 and big.hp==big.max,"the star is marked first")
	wait(1.2)
	check(big.hp<big.max and small.hp==small.max*.5,"and falls on the strongest")
	check(is_equal_approx(g.r.ready[17],snappedf(g.r.ready[17],.0001)) and g.r.ready[17]-g.r.time>6.,"every eight seconds")
	# Both uniques slots take them like the old ones.
	for i in range(15,18):check(g.dock.available(2,i)==g.dock.available(10,i),"slots")

func bow_rules():
	var rate=[]
	for bow in 3:
		setup(0)
		g.r.units=[]
		g.r.bow=bow
		g.player.armament=Vector2i(1,4)
		var reach=g.archery.REACH[bow]
		var e=foe(Vector2(-reach*.8,0.))
		for i in 1800:
			g.r.time+=1./30.
			g.archery.volley(g,g.player,g.near(g.player.p,reach),1./30.)
			g.projectiles(1./30.)
			g.effects.clear()
		rate.append((e.max-e.hp)/60.)
		e.hp=e.max
		e.p=Vector2(-reach-2.,0.)
		g.shots.clear()
		for i in 200:
			g.archery.volley(g,g.player,g.near(g.player.p,reach),.05)
			g.projectiles(.05)
		check(e.hp==e.max,"bow %d does not reach past %d"%[bow,reach])
	print("TABLE bows at their own distance: %s %.2f, %s %.2f, %s %.2f a second"%[g.Dock.BOW[0],rate[0],g.Dock.BOW[1],rate[1],g.Dock.BOW[2],rate[2]])
	for i in [1,2]:check(absf(rate[i]/rate[0]-1.)<.1,"bow %d does the same work: %.2f against %.2f"%[i,rate[i],rate[0]])
	check(g.archery.RHYTHM[1]<1. and g.archery.RHYTHM[2]>1.,"short is quick, long is slow")

func earned():
	var story=g.dock.coral
	var was=story.cleared
	for gun in range(4,8):
		story.cleared=g.Dock.GUN_AT[gun]-1
		check(not g.dock.available(0,gun),"gun %d is shut"%gun)
		check(story.GIFTS[story.cleared]==g.Dock.GUN[gun],"the gift of stage %d is gun %d"%[story.cleared+1,gun])
		story.cleared+=1
		check(g.dock.available(0,gun),"gun %d opens"%gun)
	# What the chart promises is what the crates pay.
	for i in story.STAGES:
		var text=story.GIFTS[i]
		if text.begins_with("+"):check(text.ends_with(g.Dock.GUN[story.focus(i)]),"stage %d promises %s"%[i+1,text])
	for gun in 8:
		check(range(90,100).any(func(i):return story.focus(i)==gun),"gun %d still has a stage in the last sea"%gun)
		for i in story.STAGES:check(story.focus(i)!=gun or i>=g.Dock.GUN_AT[gun]-1,"stage %d pays gun %d too early"%[i+1,gun])
	story.cleared=99
	check(not story.owns(17),"the star waits for stage 100")
	story.cleared=100
	check(story.owns(17),"and comes with it")
	check(not story.owns(15) and not story.owns(16),"the two others are not for stages")
	story.chests[2][3]=1
	story.fleet_best[1]=90
	check(story.owns(15) and story.owns(16),"a Nightmare chest and a sea battle bring them")
	story.chests[2][3]=0
	story.fleet_best[1]=0
	# A save from the days of four guns.
	var path="user://arms-test-%d.cfg"%OS.get_process_id()
	var old=ConfigFile.new()
	for row in [["dock","prints",[7,8,9,10]],["dock","grade",[1,2,0,1]],["coral","cleared",50],["fleet","arrow",1],["fleet","fork",[0,1,0,0]]]:old.set_value(row[0],row[1],row[2])
	old.save(path)
	var port=g.Dock.new()
	port.campaign()
	port.path=path
	port.restore()
	check(port.prints==[7,8,9,10,0,0,0,0] and port.grade==[1,2,0,1,0,0,0,0] and port.fork.size()==8 and port.bow==0 and port.arrow==1,"an old save keeps its guns: %s %s"%[port.prints,port.grade])
	port.prints[6]=33
	port.grade[7]=2
	port.bow=2
	port.kits[0]=[5,7,-1]
	port.save()
	var again=g.Dock.new()
	again.campaign()
	again.path=path
	again.restore()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	check(again.prints[6]==33 and again.grade[7]==2 and again.bow==2 and again.kits[0][0]==5,"a new save comes back the same")
	check(again.kits[0][1]==0,"a gun not yet earned is not fitted")
	story.cleared=was

# Nothing of this may move a voyage that carries none of it: same seed, no arms record, same first minute twice.
func same_voyage():
	var marks=[]
	for k in 2:
		g.home()
		g.dock.hull=1
		g.dock.kits[1]=[0,3,0]
		g.map_seed=5150
		seed(3)
		g.sail(false,40)
		g.r.start=true
		for i in 900:
			g.steer=Vector2.from_angle(i*.011)
			g.fight(1./30.)
			if g.mode!="play":break
		marks.append([g.player.p,g.player.hp,g.r.kills,g.rng.state])
		check(not g.r.has("arms"),"no arms in an old loadout")
	check(marks[0]==marks[1],"the same voyage twice: %s"%[marks])
	print("VOYAGE %s"%[marks[0]])
