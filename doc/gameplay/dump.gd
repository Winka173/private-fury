extends SceneTree
# In các bảng số của game ra F:/ship-work/gameplay_doc/facts.json. Chạy ẩn, thay <proto> cho đúng:
#   godot --headless --path <proto>/game -s C:/Users/Winka/Projects/ship/doc/gameplay/dump.gd
func _init():
	var D=load("res://fury/loadout.gd")
	var C=load("res://fury/coral.gd")
	var B=load("res://logbook.gd")
	var L=D.new()
	L.campaign()
	L.path=""
	var ships=[]
	for i in 20:
		var tiers=[]
		for t in range(1,6):tiers.append({"guns":2*D.pairs(i,t),"tools":D.sockets(i,t),"slots":D.slot_count(i,t),"m":D.meters(i,t)})
		ships.append({"name":D.HULLS[i],"trait":D.NAMES[i],"skill":D.SKILLS[i],"salvo":D.SALVO_NAMES[i],"salvo_does":D.SALVOS[i].replace("Bão pháo  ·  ",""),
			"open":D.OPEN[i],"req":L.requirement(i),"gems":L.gem_price(i),"speed":D.SPEED[i],"archers":D.ARCHERS[i],"life":D.LIFE[i],
			"hp1":D.life_at(i,1),"hp80":D.life_at(i,80),"tiers":tiers})
	var stages=[]
	for i in C.STAGES:
		var R=C.ROUTES[i]
		stages.append({"name":R[0],"gun":D.GUN[R[4]],"events":R[5].map(func(e):return C.EVENTS[e]),"gift":C.new().gift(i),"boss":C.is_boss(i)})
	var sum40=0
	var total=0
	for l in range(1,80):total+=L.level_need(l)
	var out={"ships":ships,"stages":stages,"seas":B.SEAS,"water":C.WATER,"bosses":B.BOSSES,"lairs":range(10).map(func(k):return C.lair(k)+1),
		"uniques":range(15).map(func(k):return [D.UNIQUE[k],D.DESC[k],D.UNLOCK[k]]),"feats":C.FEATS,"rewards":C.REWARDS,"gun":D.GUN,"power":D.POWER,"reload":D.RELOAD,"reach":D.REACH,
		"details":D.DETAILS,"quality":D.QUALITY,"mult":D.MULT,"cost":D.COST,"captains":D.CAPTAINS,"fee":D.CAPTAIN_FEE,"caps":D.CAPS,"xp_total":total,"need1":L.level_need(1),"need79":L.level_need(79)}
	var f=FileAccess.open("F:/ship-work/gameplay_doc/facts.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(out,"",false))
	f.close()
	print("DUMP OK")
	quit()
