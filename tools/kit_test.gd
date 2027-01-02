extends SceneTree
# Is any of the twenty-five ships too strong, or any of the twelve captains? Every ship at the same tier, level and guns sails the
# same four fights under the same plain pilot, who uses the skill when it is ready: one stout ship, five line ships, three quick
# raiders, and a ruler. Measured: damage done a second, hull lost a second, seconds to win. The score is how hard a ship hits times how
# long it lasts, as a square root, against the middle of the fleet. KIT failed=0 when everybody lies within a quarter of the middle.
# -- [part=0..3] [ship numbers | ships] [luck=2] ; each part writes its lines to OUT, "sum" reads them and judges.
const STEP=1./20.
# The sea the fleet is weighed in. -- stage=85 level=80 weighs it again in late waters.
var STAGE=35
var LEVEL=36
const TIER=5
const PARTS=4
const CAP=60.
const FIGHTS=["one","five","fast","ruler"]
const BAND=.25
var g
var failed=0
func _initialize():call_deferred("run")
func check(ok,label):
	if not ok:
		failed+=1
		push_error("FAIL "+str(label))

func foe(role,p,size,hull):
	var e=g.spawn(role,g.player.p+p)
	e.size=size
	e.max=hull
	e.hp=hull
	e.dir=e.p.direction_to(g.player.p).angle()
	return e

func set_out(ship,mate,fight,luck):
	g.home()
	g.dock.hull=ship
	g.dock.captain=mate
	g.dock.tiers[ship]=TIER
	g.dock.levels[ship]=LEVEL
	g.dock.kits[ship]=[0,2,-1]
	g.dock.extra[ship]=[0,2,0,0,0,0,0,-1]
	g.map_seed=4100+luck*17
	g.sail(false,int(STAGE/10)*10+(8 if fight==3 else 5))
	g.rng.seed=luck*131+3
	g.r.start=true
	g.r.revived=true
	g.islands.clear()
	g.enemies.clear()
	g.player.p=Vector2.ZERO
	g.player.dir=-PI*.5
	g.r.time=4.
	for key in ["next_wave","prize_at","sea_at","limit","unique_at"]:g.r[key]=INF
	var base=420.
	match fight:
		0:foe(4,Vector2(1.,-9.),.78,base*4.5)
		1:for i in 5:foe([0,1,0,1,0][i],Vector2(-7.+3.5*i,-9.-2.*(i%2)),.55,base)
		2:for i in 3:foe(1,Vector2(-8.+8.*i,-8.),.45,base*.8).pace=4.4
		3:
			g.r.boss=true
			g.r.boss_at=g.r.time
			var king=g.deploy(8,Vector2(0.,-11.),true)
			king.max=base*9.
			king.hp=king.max

# A plain pilot: a broadside circle round the nearest ship, every ten seconds a run straight through her, out of the red marks when he
# sees them in time, and the skill as soon as it is ready and worth something.
var course=0.
func steer():
	var r=g.r
	var p=g.player.p
	var prey=g.near(p,40.)
	if prey==null:return
	# A ruler calls others: he is the one to go for.
	for e in g.enemies:if e.boss and e.hp>0:prey=e
	var off=prey.p-p
	var want=off.angle()
	var wide=6.8 if prey.boss else 5.2
	if fposmod(r.time,10.)>2.6 or prey.boss:
		var side=1. if off.rotated(-g.player.dir).y>0. else -1.
		want=off.angle()-side*(PI*.5+clampf((wide-off.length())*.22,-1.1,.7))
	for z in r.zones:
		if z.p.distance_to(p)<z.radius+1. and z.end-r.time<1.1:want=z.p.direction_to(p).angle()
	var v=Vector2.from_angle(want)
	g.steer=Vector2(v.x,v.y*sin(deg_to_rad(g.PITCH))).normalized()
	if not g.can_salvo():return
	if g.pilot==0 and g.player.hp>g.player.max*.62:return
	if off.length()<11.:g.unleash()

func sail(ship,mate,fight,luck):
	set_out(ship,mate,fight,luck)
	var from=g.r.time
	var lost=0.
	var done=0.
	var whole=0.
	for e in g.enemies:whole+=e.max
	var was=float(g.player.hp)
	var used=0
	for i in int(CAP/STEP):
		steer()
		var loot=g.enemies.size()
		g.fight(STEP)
		g.clock+=STEP
		g.age_effects(STEP)
		lost+=was-g.player.hp
		# Hull is topped up before it runs out, so every fight is fought to its end.
		if g.player.hp<g.player.max*.45 and not (ship==22 and not g.r.get("reborn",false)):g.player.hp=int(g.player.max*.85)
		was=float(g.player.hp)
		used=g.r.salvos
		if g.mode!="play" or g.r.has("fall") or not g.enemies.any(func(e):return e.hp>0):break
	# Everything that was hurt counts, those a ruler calls as well.
	done=maxf(whole*.05,float(g.r.get("dealt",0)))
	if g.r.has("fall"):done=whole
	return {"done":done,"whole":whole,"lost":lost/g.player.max,"time":maxf(1.,g.r.time-from),"skills":used}

func row(ship,mate,luck):
	var line=[ship,mate]
	for fight in FIGHTS.size():
		var sum=[0.,0.,0.,0.]
		for k in luck:
			var a=sail(ship,mate,fight,k+1)
			sum[0]+=a.done/a.time/luck
			sum[1]+=a.lost/a.time/luck
			# What was not sunk in time is counted on at the same pace.
			sum[2]+=a.time*maxf(1.,a.whole/a.done)/luck
			sum[3]+=float(a.skills)/luck
		line.append_array(sum)
	return line

func middle(list):
	var s=list.duplicate()
	s.sort()
	return (s[s.size()/2]+s[(s.size()-1)/2])*.5

func judge(rows,what,names):
	var hit=[]
	var last=[]
	for f in FIGHTS.size():
		hit.append(middle(rows.map(func(a):return a[2+f*4])))
		last.append(middle(rows.map(func(a):return a[3+f*4])))
	var score=[]
	for a in rows:
		var h=0.
		var l=0.
		var t=0.
		for f in FIGHTS.size():
			h+=a[2+f*4]/hit[f]/FIGHTS.size()
			l+=a[3+f*4]/last[f]/FIGHTS.size()
			t+=a[4+f*4]/FIGHTS.size()
		# A ship that mends more than it loses has no end to its life on paper: counted as losing a quarter of what others do.
		score.append([sqrt(h/maxf(.25,l)),h,l,t,a])
	var mid=middle(score.map(func(s):return s[0]))
	score.sort_custom(func(a,b):return a[0]>b[0])
	print("KIT %-14s %6s %6s %6s %6s   seconds and skills in each fight"%[what,"score","done","lost","time"])
	for s in score:
		var a=s[4]
		var k=s[0]/mid
		print("KIT %-14s %6.2f %6.2f %6.2f %6.1f   %s"%[names[a[0] if what=="ship" else a[1]],k,s[1],s[2],s[3],"  ".join(range(FIGHTS.size()).map(func(f):return "%s %d/%.1f h%.2f l%.2f"%[FIGHTS[f],a[4+f*4],a[5+f*4],a[2+f*4]/hit[f],a[3+f*4]/last[f]]))])
		if names.size()<=rows.size():check(k<=1.+BAND and k>=1.-BAND,"%s lies at %.2f of the middle"%[names[a[0] if what=="ship" else a[1]],k])

func run():
	var words=Array(OS.get_cmdline_user_args())
	var luck=2
	var part=-1
	var picks=[]
	for w in words:
		if w.begins_with("luck="):luck=w.to_int()
		elif w.begins_with("part="):part=w.to_int()
		elif w.begins_with("stage="):STAGE=w.to_int()
		elif w.begins_with("level="):LEVEL=w.to_int()
		elif w.is_valid_int():picks.append(w.to_int())
	var dir=OS.get_environment("OUT") if OS.get_environment("OUT") else ProjectSettings.globalize_path("res://../tmp/kit")
	DirAccess.make_dir_recursive_absolute(dir)
	var ships=[]
	var mates=[]
	if "sum" in words:
		for k in PARTS:
			var file=FileAccess.open(dir+"/part%d.txt"%k,FileAccess.READ)
			check(file!=null,"part %d is missing"%k)
			if file:for a in str_to_var(file.get_as_text()):(ships if a[1]<0 else mates).append(a)
	else:
		g=load("res://fury/main.tscn").instantiate()
		g.test=true
		root.add_child(g)
		g.set_process(false)
		await process_frame
		g.switch_port()
		g.dock.path=""
		g.dock.coral.cleared=100
		g.dock.captains=4095
		var began=Time.get_ticks_msec()
		var jobs=[]
		if not "captains" in words:for i in 25:jobs.append([i,-1])
		if picks.is_empty() and not "ships" in words:for m in 12:jobs.append([15,m])
		for n in jobs.size():
			if part>=0 and n%PARTS!=part or picks and not jobs[n][0] in picks:continue
			var a=row(jobs[n][0],jobs[n][1],luck)
			(ships if a[1]<0 else mates).append(a)
		print("KIT part %d: %d rows, %d s"%[part,ships.size()+mates.size(),(Time.get_ticks_msec()-began)/1000])
		if part>=0:
			FileAccess.open(dir+"/part%d.txt"%part,FileAccess.WRITE).store_string(var_to_str(ships+mates))
			quit()
			return
	if ships:judge(ships,"ship",preload("res://fury/loadout.gd").HULLS)
	if mates:judge(mates,"captain",preload("res://fury/loadout.gd").CAPTAINS.map(func(c):return c[0]))
	check("sum" not in words or ships.size()==25 and mates.size()==12,"everybody was weighed")
	print("KIT failed=%d"%failed)
	quit(int(failed>0))
