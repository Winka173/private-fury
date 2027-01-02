extends RefCounted
# Long-term goals: the achievements, what is counted for them, and which pages of the collection stand open.
# One row an achievement: id, picture, name, words (%s is the number), what is counted, the steps, diamonds a step (or a sail), Play Games points.
# A new row needs only its line here, its English in english.gd and its Play Games id in league.gd.
const Tales=preload("res://fury/tales.gd")
const DEEDS=[
	["sea0","medal0","Gió đầu mùa","Qua đủ mười ải Vịnh San Hô","sea0",[10],[3],10],
	["sea1","medal1","Qua hàm cá mập","Qua đủ mười ải Quần Đảo Hoang","sea1",[10],[3],10],
	["sea2","medal2","Giữa tâm bão","Qua đủ mười ải Mắt Bão","sea2",[10],[4],15],
	["sea3","medal3","Râu đóng băng","Qua đủ mười ải Biển Băng","sea3",[10],[4],15],
	["sea4","medal4","Chân trần trên tro","Qua đủ mười ải Hỏa Ngục","sea4",[10],[5],20],
	["sea5","medal5","Không sợ ma","Qua đủ mười ải Biển Ma","sea5",[10],[5],20],
	["sea6","medal6","Khách của Atlantis","Qua đủ mười ải Atlantis","sea6",[10],[6],20],
	["sea7","medal7","Nhìn xuống vực","Qua đủ mười ải Vực Thẳm","sea7",[10],[6],25],
	["sea8","medal8","Nơi sao rơi","Qua đủ mười ải Biển Sao Rơi","sea8",[10],[8],30],
	["sea9","medal11","Ngồi lại chỗ cũ","Qua đủ mười ải Biển Trời","sea9",[10],[10],0],
	["sea10","medal13","Ra khỏi nút chai","Qua đủ mười ải Biển Trong Chai","sea10",[10],[10],0],
	["sea11","medal15","Người giữ cây bút","Qua đủ mười ải Hải Đồ Sống","sea11",[10],[10],0],
	["elite","ic_rough","Ngược dòng","Thắng %s ải tinh anh","elite",[5, 25, 60],[2, 4, 8],25],
	["trips","ic_free","Ăn sóng nói gió","Ra khơi %s chuyến","trips",[20, 100, 400],[2, 3, 5],15],
	["wins","ic_crown","Cờ thắng trận","Thắng %s chuyến","wins",[10, 50, 200],[2, 4, 6],20],
	["kills","ic_sunk","Nghĩa địa dưới đáy","Hạ %s tàu địch","kills",[200, 1500, 6000],[2, 4, 8],25],
	["gold","coin","Mùi vàng","Mang về tổng cộng %s vàng","gold",[5000, 50000, 250000],[2, 4, 6],20],
	["rich","chest1","Hầm vàng","Có %s vàng trong kho cùng lúc","rich",[3000, 15000],[2, 4],10],
	["kings","unique5","Kẻ săn vua","Hạ trùm biển %s lần","kings",[5, 25, 80],[3, 5, 8],25],
	["crowns","ic_wanted","Cả đội lập công","Ghi %s dấu hạ trùm, mỗi tàu một dấu cho mỗi trùm","crowns",[10, 30, 80],[3, 5, 8],25],
	["swift","ic_time","Đánh nhanh thắng gọn","Hạ trùm trong 60 giây, %s lần","swift",[2, 10],[4, 6],20],
	["hale","ic_hull","Không một giọt mồ hôi","Hạ trùm khi thân tàu còn quá nửa, %s lần","hale",[2, 10, 30],[2, 4, 6],20],
	["fleet","hull7","Chủ bến cảng","Có %s con tàu trong đội","fleet",[5, 12, 20],[3, 5, 10],25],
	["prize","hull12","Chuyện kể ở quán rượu","Lập %s kỳ tích của tàu thưởng","prize",[2, 4],[3, 6],20],
	["tier","anvil","Long cốt mới","Nâng một con tàu lên bậc %s","tier",[2, 3, 5],[2, 4, 8],20],
	["heavy","ic_yard","Hạm đội gỗ lim","Có %s con tàu từ bậc III trở lên","heavy",[3, 10],[4, 8],20],
	["level","ic_up","Thuyền trưởng lão luyện","Đưa một con tàu lên cấp %s","level",[20, 50, 80],[2, 4, 8],20],
	["grades","gun0","Lò đúc đỏ lửa","Nâng phẩm súng %s lần","grades",[2, 6, 12],[2, 4, 8],20],
	["arrows","arrow1","Mắt cung thủ","Nâng phẩm tên %s lần","arrows",[2, 3],[2, 4],10],
	["uniques","unique2","Kho đồ lạ","Có %s vũ khí độc nhất","uniques",[5, 10, 15],[3, 5, 10],25],
	["awake","shard","Sao thức giấc","Thức tỉnh %s vũ khí độc nhất","awake",[1, 4, 10],[3, 5, 8],20],
	["crew","cap1","Một bàn rượu, năm ghế","Có %s thuyền trưởng trong cảng","crew",[2, 5],[3, 6],15],
	["sails","sail1","Tủ buồm","Có %s cánh buồm","sails",[3, 6, 10],[2, 4, 8],15],
	["graze","ic_dodge","Sượt tóc gáy","Lướt sát %s viên đạn","grazes",[50, 500, 3000],[2, 4, 8],20],
	["graze_run","unique4","Múa giữa làn đạn","Lướt sát %s viên đạn trong một chuyến","graze_max",[15, 40],[3, 6],15],
	["loops","ic_loop","Thòng lọng","Khép %s vòng","loops",[20, 150, 600],[2, 4, 8],20],
	["loop_run","unique3","Một mẻ lưới","Hạ %s tàu trong một vòng","loop_max",[3, 5],[3, 6],15],
	["salvos","ic_storm","Trời sập","Tung Bão pháo %s lần","salvos",[20, 150, 600],[2, 4, 6],20],
	["boards","scroll","Lên boong","Cướp %s tàu kiệt sức","boarded",[10, 100, 400],[2, 4, 6],20],
	["rams","ram","Mũi sắt","Húc %s lần bằng mũi tàu","rams",[20, 200, 1000],[2, 4, 6],20],
	["boxes","ic_crate","Vớt của trời","Nhặt %s kiện đồ","boxes",[50, 500, 2500],[2, 4, 6],20],
	["calls","buoy","Nghe tiếng biển gọi","Làm xong %s lời mời trên biển","calls",[10, 60, 200],[2, 4, 6],20],
	["treasures","chest0","Đuổi theo ánh vàng","Hạ %s tàu kho báu","treasures",[3, 20, 80],[2, 4, 6],20],
	["chains","mine","Pháo hoa cướp biển","Cho nổ dây chuyền cả kho thuốc súng, %s lần","chains",[2, 10],[3, 5],10],
	["intact","unique14","Sơn còn mới","Về đích với thân tàu gần như nguyên vẹn, %s lần","intact",[3, 15, 60],[2, 3, 5],15],
	["rough","unique6","Thích sóng lớn","Chọn luồng dữ %s lần","rough",[10, 50, 150],[2, 4, 6],15],
	["daily","ic_daily","Hoa tiêu chăm chỉ","Thắng Thử thách ngày trong %s ngày","daywins",[3, 10, 30],[3, 5, 10],25],
	["day_score","ic_voyages","Số đẹp trên bảng","Đạt %s điểm trong một Thử thách ngày","day_best",[11000, 12000],[3, 6],15],
	["rush","ic_wanted","Một hơi năm vua","Hạ %s trùm trong Săn vua liên tiếp","rush",[5, 30, 120],[2, 4, 6],5],
	["rush_full","medal9","Không ai còn ngai","Hạ trọn mười trùm trong một chặng săn vua, %s lần","rush_full",[1, 5],[5, 8],5],
	["forts","chest1","Chìa khóa ba thành","Phá %s pháo đài khác nhau","forts",[1, 2, 3],[3, 5, 8],5],
	["siege","mine","Thợ phá tường","Thắng %s trận công phá pháo đài","siege",[3, 15, 50],[2, 3, 5],5],
	["siege_fast","ic_time","Chưa kịp kéo cờ trắng","Phá pháo đài khi còn hơn một phút, %s lần","siege_fast",[1, 10],[3, 6],5],
	["armada","hull15","Đô đốc của muôn cánh buồm","Thắng %s trận đại hải chiến","armada",[1, 10, 40],[2, 4, 6],5],
	["rescues","buoy","Không bỏ ai lại","Cứu %s tàu bạn đang cháy","rescues",[10, 100],[2, 4],5],
	["deep","ic_deep","Không thấy đáy","Vượt %s tầng Biển Vô Tận","depth",[5, 10, 20],[3, 5, 10],30],
	["orders","ic_cross","Thợ săn tiền thưởng","Hoàn thành %s lệnh truy nã","orders",[3, 20, 60],[2, 4, 8],20],
	["weekly","ic_settings","Hẹn nhau thứ Hai","Hạ đại trùm tuần %s lần","weekly",[2, 5, 12],[3, 5, 8],20],
	["tickets","ic_ticket","Vé mùa đầy túi","Kiếm %s vé mùa","tickets",[12, 60],[3, 6],15],
	["gifts","gem","Khách quen của bến","Nhận quà điểm danh %s ngày","gifts",[7, 30, 100],[3, 5, 8],15],
	["jobs","ic_journal","Việc gì cũng nhận","Xong và nhận thưởng %s nhiệm vụ","jobs",[5, 40, 150],[2, 4, 8],20],
	["album","ic_chart","Người chép chuyện","Mở %s trang trong Sổ sưu tầm","album",[30, 60, 90],[3, 5, "sail7"],30],
	# Play Games allows 1000 points in all and the rows above use every one. These, and the seas after the ninth, stay in the game: no points, no id.
	["stars","star","Trời đầy sao","Gom %s sao trên hải đồ","stars",[30, 150, 400],[2, 5, 8],0],
	["perfect","medal8+star","Không chê vào đâu được","Lấy đủ ba sao ở %s ải, tính mọi độ khó","perfect",[10, 50, 150],[2, 5, 8],0],
	["night","boss7","Ngủ không cần đèn","Thắng %s ải Ác mộng","night",[5, 25, 60],[3, 5, 10],0],
	["chimes","hull23","Đúng từng giây","Để tàu Đồng Hồ điểm chuông %s lần","chimes",[20, 150, 600],[1, 2, 3],0],
	["wares","hull24","Khách không mời","Cho %s tàu địch vướng hàng của Chợ Nổi","wares",[20, 150, 600],[1, 2, 3],0],
	["skips","gun4","Thia lia","Cho đạn Pháo nảy trúng thêm một tàu, %s lần","skips",[20, 200, 1000],[2, 4, 6],0],
	["fished","gun5","Cá cắn câu","Hạ %s tàu bằng cá kiếm","fished",[10, 100, 400],[2, 4, 6],0],
	["lifted","gun6","Ngày giặt giũ","Nhốt %s tàu vào bong bóng","lifted",[20, 200, 800],[2, 4, 6],0],
	["burst3","gun7","Xin lỗi hàng xóm","Hạ ba tàu bằng một viên tạc đạn, %s lần","burst3",[1, 10, 50],[2, 4, 6],0],
	["rewinds","unique15","Cho tôi làm lại","Thoát chìm nhờ La Bàn Ngược %s lần","rewinds",[1, 10],[3, 6],0]
]
# What the black sail is worth to a captain who already bought it.
const SAIL_GEMS=20
const SWIFT=60.
var tally={}          # lifetime counters
var paid={}           # id -> steps already collected
var told={}           # id -> steps already announced
var seen={}           # pages of the collection opened at sea

# The collection names every ship and sea, so it is read late: the port itself is read before it.
static func lore():return load("res://fury/lore.gd")

static func row(id):
	for d in DEEDS:
		if d[0]==id:return d
	return []

func bits(n):
	var k=0
	while n>0:
		k+=n&1
		n>>=1
	return k

# Where one counter stands now. Most of it is already in the save; the rest is counted below.
func value(port,key):
	var story=port.coral
	if key.begins_with("sea"):return clampi(story.cleared-10*key.to_int(),0,10)
	match key:
		"elite":return story.elite.count(1)
		"stars":return story.all_stars()
		"perfect":return story.full_stars()
		"night":return story.stars[2].filter(func(bits):return bits&1==1).size()
		"crowns":return story.medals.reduce(func(a,b):return a+bits(b),0)
		"prize":return port.records.count(1)
		"fleet":return range(port.tiers.size()).filter(func(i):return port.owned(i)).size()
		"tier","heavy":
			var mine=range(port.tiers.size()).filter(func(i):return port.owned(i)).map(func(i):return port.tiers[i])
			return mine.max() if key=="tier" else mine.filter(func(t):return t>=3).size()
		"level":
			var best=1
			for i in port.levels.size():
				if port.owned(i):best=maxi(best,port.levels[i])
			return best
		"grades":return port.grade.reduce(func(a,b):return a+b,0)
		"arrows":return port.arrow_grade
		"uniques":return range(18).filter(func(i):return story.owns(i)).size()
		"awake":return bits(port.cycle.awoken)
		"crew":return bits(port.captains)
		"sails":return 1+int(story.depth>=5)+int(port.cycle.sail)+bits(port.skins)
		"daywins":return story.daily_wins
		"depth":return story.depth
		"forts":return story.fort_best.filter(func(t):return t>0).size()
		"tickets":return port.cycle.lifetime
		"album":return opened(port)
	return tally.get(key,0)

func reached(port,d):
	var have=value(port,d[4])
	return d[5].filter(func(n):return have>=n).size()

func ready(port,d):return reached(port,d)>paid.get(d[0],0)
func done(port):return DEEDS.filter(func(d):return reached(port,d)==d[5].size()).size()
func waiting(port):return DEEDS.filter(func(d):return ready(port,d)).size()

func add(key,n=1):
	if n>0:tally[key]=tally.get(key,0)+n

func best(key,n):
	if n>tally.get(key,0):tally[key]=n

# Steps reached since the last look, each told only once.
func news(port):
	var list=[]
	for d in DEEDS:
		var n=reached(port,d)
		if n>told.get(d[0],0):list.append(d[0])
		told[d[0]]=maxi(n,told.get(d[0],0))
	return list

# Cosmetics that are earned, not bought. "told" keeps how far each has come: 0 not earned, 1 announced, 2 looked at.
func earned_trims(port):
	var list=[]
	for kind in port.Trim.ITEMS.size():
		for n in port.Trim.ITEMS[kind].size():
			if port.Trim.rule(kind,n):list.append([kind,n,"trim%d_%d"%[kind,n]])
	return list

func new_trims(port):
	var list=[]
	if not port.coral:return list
	for row in earned_trims(port):
		if told.get(row[2],0)==0 and port.has_trim(row[0],row[1]):
			told[row[2]]=1
			list.append(row[2])
	return list

func unseen_trims(port):
	return earned_trims(port).filter(func(row):return told.get(row[2],0)==1) if port.coral else []

# Pays every step of one achievement that is reached and not yet collected.
func claim(port,id):
	var d=row(id)
	var prize={"gems":0,"sail":false}
	if d.is_empty():return prize
	var from=paid.get(id,0)
	var to=reached(port,d)
	for i in range(from,to):
		if d[6][i] is int:prize.gems+=d[6][i]
		else:
			var bit=1<<(d[6][i].to_int()-3)
			if port.skins&bit:prize.gems+=SAIL_GEMS
			else:
				port.skins|=bit
				prize.sail=true
	if to>from:paid[id]=to
	port.coral.diamonds+=prize.gems
	return prize

# A voyage has ended. Trials and free play never come here.
func count_voyage(g,won):
	var r=g.r
	for pair in [["kills",r.kills],["grazes",r.grazes],["loops",r.loops],["salvos",r.salvos],["boxes",r.boxes],["boarded",r.get("boarded",0)],["rams",r.rams],
			["calls",r.get("calls_done",0)],["treasures",r.treasures],["chains",r.chains_won],["gold",r.paid],["trips",1],["wins",int(won)],["rough",r.chosen.count(1)]]:add(pair[0],pair[1])
	if r.has("arms"):
		for key in r.arms.tally:add(key,r.arms.tally[key])
	best("loop_max",r.get("loop_max",0))
	best("graze_max",r.grazes)
	best("rich",g.dock.gold)
	best("day_best",r.get("score",0))
	var hull=float(g.player.hp)/g.player.max
	if won and hull>.9:add("intact")
	if r.has("rulers"):
		see("sea_rush")
		add("kings",r.rulers.won)
		add("rush",r.rulers.won)
		if won and r.rulers.list.size()==10:add("rush_full")
	if r.has("siege"):
		see("sea_siege")
		if won:
			add("siege")
			if r.siege.get("left",0.)>=60.:add("siege_fast")
	if r.has("armada"):
		see("sea_armada")
		add("rescues",r.armada.saved)
		if won:add("armada")
	if r.boss and g.boss_trip:
		see("king%d"%g.king_id())
		if won:
			add("kings")
			if hull>.5:add("hale")
			if r.time-r.boss_at-(r.fall.until-r.fall.born if r.has("fall") else 0.)<=SWIFT:add("swift")
	if r.get("order_done",false):add("weekly" if r.contract==3 else "orders")

# ---- the collection

func see(key):seen[key]=1

func opens(port,key):
	var n=key.to_int()
	if key.begins_with("ship"):return port.owned(n)
	if key.begins_with("gun"):return port.available(0,n)
	if key.begins_with("bow"):return port.has_bow(n)
	if key.begins_with("unique"):return port.available(2,n)
	if key.begins_with("water"):return port.coral.cleared>=10*n
	if key.begins_with("end"):return port.coral.cleared>Tales.ENDINGS[n].stop
	return seen.has(key)

func opened(port,section=-1):
	return lore().PAGES.filter(func(p):return (section<0 or p[0]==section) and opens(port,p[1])).size()

# What went down tells its kind. One wreck can open two pages.
func sunk(g,foe):
	var r=g.r
	if foe.boss:return
	var powder=foe.get("magazine",0.)>r.time
	var treasure=foe.get("bullion",0.)>r.time
	var role={0:"gun",1:"raid",2:"ram",4:"big",5:"mend",8:"elite"}.get(foe.role,"gun")
	if powder:role="powder"
	elif treasure:role="gold"
	elif foe.has("merchant"):role="trade"
	elif foe.has("guard_id"):role="guard"
	if foe.has("foe"):role=str(foe.foe)
	see("foe_"+role)
	if foe.has("ambush_until"):see("foe_ambush")
	if r.zone==4 and foe.has("secondary"):see("foe_twin")
	if powder:see("sea_ev4")
	if foe.has("merchant"):see("sea_ev2")
	if treasure:see("sea_rival" if r.get("calls",[]).any(func(c):return c.get("foe",-1)==foe.id) else "sea_ev1")

# ---- the save

# A captain from before this book: whatever his save can prove counts, and nothing is announced.
func credit(port):
	var story=port.coral
	best("trips",port.voyages)
	best("wins",port.wins)
	best("rich",port.gold)
	best("loops",story.feats[0])
	best("grazes",story.feats[1])
	best("treasures",story.feats[2])
	best("kings",value(port,"crowns")+story.LAIRS.values().filter(func(stop):return stop%10!=9 and story.cleared>stop).size())
	best("weekly",int((bits(port.cycle.awoken)*3+port.cycle.shards)/3))
	if story.daily_day>=0:best("day_best",story.daily_best)
	if port.records[3]:best("loop_max",5)
	if port.records[1]:best("graze_max",30)
	for king in story.KINGS:
		if story.cleared>story.lair(king):see("king%d"%king)
	for pair in [[1,"gun"],[1,"raid"],[4,"elite"],[11,"ram"],[21,"big"],[21,"guard"],[41,"twin"],[51,"ambush"],[61,"mend"]]:
		if story.cleared>=pair[0]:see("foe_"+pair[1])
	for stop in story.cleared:
		for event in story.ROUTES[stop][5]:
			see("sea_ev%d"%event)
			if event in [1,2,4]:see("foe_"+{1:"gold",2:"trade",4:"powder"}[event])
	# A whole sea won took some twenty offers. Both of its kinds were met.
	for sea in int(story.cleared/10):
		for id in load("res://fury/tidings.gd").OFFERS[sea]:see("sea_"+id)

func save_to(f):
	for k in ["tally","paid","told","seen"]:f.set_value("goals",k,get(k))

func load_from(f,port):
	for k in ["tally","paid","told","seen"]:
		var kept=f.get_value("goals",k,{})
		if kept is Dictionary:
			for key in kept:
				if key is String and kept[key] is int and kept[key]>=0:get(k)[key]=kept[key]
	if not f.has_section("goals"):credit(port)
	# An achievement this save has never heard of starts where it stands, quietly.
	for d in DEEDS:
		paid[d[0]]=mini(paid.get(d[0],0),d[5].size())
		if not told.has(d[0]):told[d[0]]=reached(port,d)
	# So does a cosmetic that was earned before there was news of it.
	for row in earned_trims(port):
		if not told.has(row[2]):told[row[2]]=2*int(port.has_trim(row[0],row[1]))
