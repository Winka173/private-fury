extends RefCounted
# Everything the sea tells the captain during a fight. The rule: what can be acted on now, or what is
# changing now. One line of words at a time, under the clock. Reads the run, never changes it.
const LESSON=[
    ["dodge","warning","Vùng đỏ là nơi đạn sắp rơi. Bẻ lái ra ngoài!"],
    ["loot","crate","Lái qua kiện đồ để nâng pháo ở mạn đó"],
    ["ram","ram","Địch ngay trước mũi: lao thẳng vào hông để húc vỡ"],
    ["rake","gun0","Bắn dọc từ mũi hoặc đuôi địch: sát thương ×1,6"],
    ["board","scroll","Tàu địch kiệt sức: áp sát để cướp, nhận gấp đôi bản vẽ"],
    ["loop","loop","Lái một vòng kín quanh cụm địch để nhấn chìm cả cụm"],
    ["salvo","gun2","Bão pháo đã đầy: chạm nút để bắn cả hai mạn"],
    ["graze","sail1","Lướt sát đạn mà không trúng sẽ nạp Bão pháo"],
    ["stream","buoy","Dòng chảy xiết: lái vào để lao nhanh và nhặt vàng"],
    ["sail","sail0","Buồm tự bung khi cần, không phải bấm gì"],
    ["fork","scroll","Lái qua cờ để chọn luồng: Dữ khó hơn, gấp đôi bản vẽ"],
    # Bits 11 and 12 belong to the two fans of first_fire. They have no card.
    ["",""," "],["",""," "],
    ["miner","foe0","Tàu rải mìn: đừng lao vào hàng mìn, hãy vòng qua hoặc lách khe hở"],
    ["whaler","foe1","Tàu săn cá voi: bẻ lái ngang vệt đỏ, kẻo bị móc và chạy chậm"],
    ["mortar","foe2","Tàu súng cối: rẽ khỏi hướng đang đi, hoặc áp sát để nó không bắn được"],
    ["ray","foe3","Cá đuối sét: thấy vòng đỏ thì chạy thẳng ra xa, rồi quay lại bắn"],
    ["flyer","foe4","Đàn cá chuồn: thấy vệt đỏ thì rẽ đi hoặc nhả tay, chờ cả đàn nhảy qua"],
    ["croc","foe5","Cá sấu: nó quay rất chậm, hãy vòng ra sau đuôi mà bắn"],
    ["volt","foe6","Tàu cầu sét: quả cầu đuổi theo bạn, chờ nó tới gần rồi bẻ lái gấp"],
    ["breaker","foe7","Tàu phá băng: đừng cắt qua đuôi nó, hãy rẽ sang phía không có băng"],
    ["spitter","foe8","Cua núi lửa: áp sát vào vòng xanh, hoặc chạy hẳn ra ngoài vòng đỏ"],
    ["lantern","foe9","Thuyền đèn ma: chạy theo chiều quét của tia sáng, đừng quay ngược lại"],
    ["siren","foe10","Tiên cá hát: quay mũi ra xa và giữ nguyên hướng cho tới khi hết bài"],
    ["eel","foe11","Lươn vực thẳm: lách qua mũi tên xanh giữa hai vòng đỏ"],
    ["angler","foe12","Kiện đồ màu xanh phát sáng là mồi của cá mồi câu. Đừng lại gần!"],
    ["comet","foe13","Sao chổi con: thoát khỏi vòng tròn trước khi nó vẽ kín"],
    ["owl","foe14","Cú trời: khi nó mở mắt, buông tay cho tàu nằm yên, hoặc ra khỏi vòng đỏ"],
    ["chime","foe15","Tàu chuông mây: lái vào khe xanh để tiếng chuông lướt qua"],
    ["paper","foe16","Thuyền giấy: khi que diêm bùng cháy, rời khỏi vệt đỏ. Bắn trúng là nó cháy"],
    ["tin","foe17","Pháo hạm lên dây: rẽ khỏi hàng đạn, rồi bắn lúc nó đứng lên dây cót"],
    ["squid","foe18","Mực Tàu: tránh vòng đỏ, vũng mực nó để lại sẽ níu tàu"],
    ["kite","foe19","Thuyền diều vẽ gió đẩy tàu đi: bẻ lái ra khỏi vệt đỏ trước khi phi tiêu giấy tới"]]
const STORE="user://fury-ui.cfg"
const Lang=preload("res://fury/lang.gd")
const GOOD=Color("9dffb0")
const ALERT=Color("ff5a3c")
const GOLDEN=Color("ffd27a")
var ui
var g
var r
var taken=[]
# Level tags and hull bars of ships. Words and other tags keep clear of them, prompts do not.
var tagged=[]
# Lessons already given, as bits, and the two reading options.
var learned=0
var big=false
var numbers=true
# Ships the player has already looked through in the fleet.
var fleet_seen=1
var lesson=-1
var lesson_at=-10.
var last_lesson=-10.
var run_seen=null
var hp_seen=-1.
var hp_at=-10.
var hp_step=0.
var charge_seen=0.
var charge_at=-10.
var heard=""
var catch={}
var boost_seen=0
# How often each passing chance was named. Twice is enough: after that its mark on the water speaks.
var told={}
# The player asked for the lessons again, so they come back at any stage.
var recall=false

func restore(real):
    if not real:return
    var f=ConfigFile.new()
    if f.load(STORE)!=OK:return
    var n=f.get_value("ui","learned",0)
    if n is int:learned=maxi(0,n)
    big=f.get_value("ui","big",false)==true
    numbers=f.get_value("ui","numbers",true)==true
    recall=f.get_value("ui","recall",false)==true
    n=f.get_value("ui","told",{})
    if n is Dictionary:told=n
    n=f.get_value("ui","fleet_seen",1)
    if n is int:fleet_seen=n

func save():
    if g and g.test:return
    var f=ConfigFile.new()
    for key in ["learned","big","numbers","fleet_seen","told","recall"]:f.set_value("ui",key,get(key))
    f.save(STORE)

# "Trái · Đại bác +2  /  1 bản vẽ Liên thanh" becomes one picture beside the ship.
func crate_news(s):
    return s.begins_with("Trái · ") or s.begins_with("Phải · ")

func read_crate(s):
    var part=s.split("  /  ")
    # A gun at its limit gains nothing: then the crate was worth its plans.
    var now=r.boost.reduce(func(a,b):return a+b,0)
    catch={"side":0 if s.begins_with("Trái") else 1,"at":g.clock,"step":maxi(now-boost_seen,catch.step if not catch.is_empty() and g.clock-catch.at<.12 else 0),"plans":0,"gun":-1}
    boost_seen=now
    if part.size()>1:
        catch.plans=part[1].to_int()
        for k in ui.Kit.GUN.size():
            if part[1].ends_with(ui.Kit.GUN[k]):catch.gun=k

# A crate: the gun it raised, on the side of the ship where that gun stands.
func haul():
    if catch.is_empty() or not is_same(run_seen,r):return
    var age=g.clock-catch.at
    if age<0. or age>1.5:return
    var show=smoothstep(0.,.12,age)*(1.-smoothstep(1.2,1.5,age))
    var way=Vector2.from_angle(g.player.dir+(-PI*.5 if catch.side==0 else PI*.5))
    var at=g.project(g.player.p+way*3.4,.6)-Vector2(0,0. if ui.calm() else 22.*smoothstep(0.,.6,age))
    at.x=clampf(at.x,64.,ui.bounds.x-64.)
    var box=Rect2(at-Vector2(50,26),Vector2(100,52))
    if not free_spot(box):return
    taken.append(box)
    var gun=r.units[catch.side] if catch.step else catch.gun
    if gun<0:return
    ui.paint_art("gun"+str(gun) if catch.step else "scroll",at-Vector2(20,0),54,Color(1,1,1,show))
    ui.bold("+%d"%(catch.step if catch.step else catch.plans),at+Vector2(26,0),60,26,Color(GOLDEN,show),Color(.02,.06,.09,show))

# --- the one line of words -------------------------------------------------------------
const ORDERS=["Quay lại","Chưa có mục tiêu","Sóng lớn","Chai bị nghiêng","Bóng tối trôi tới","Trùm sơ hở","Lộ mặt rồi","Kính nứt rồi","Chạm ánh đèn"]
# Echoes of what the picture already shows.
const HUSH=["Trùm nổi giận","Vua Hải Tặc gọi","Long hống","Lướt gió","Căng gió","Lướt né","Lái qua cờ","Đã chọn luồng","Chặng ","Tầng ","Cờ Đầu Lâu","Đã phá sương",
    "Hai hạm đội giáp trận","Hàng ngũ rối tung","Cắt đôi hàng","Xuôi gió","La Bàn Ngược","Khép vòng","Tái sinh","Nổ liên hoàn"]
# These stay as a small word beside the ship.
const WORD=["Khép vòng","Tái sinh","Nổ liên hoàn"]
var line=""
var line_at=-9.
func voice(s):
    if s in g.kings.HINT.values() or s in g.siege.HINTS.values() or ORDERS.any(func(w):return s.begins_with(w)):return "order"
    if crate_news(s) or HUSH.any(func(w):return s.begins_with(w)) or "đang tới" in s or "Đã sụp đổ" in s:return ""
    if s in g.foes.NAME.values() or s in g.Dock.SALVO_NAMES or s in ui.Coral.BOOK.BOSSES:return ""
    return "chance"

# Heard once when it is said. What stays is what the line under the clock shows.
func hear(s):
    # An echo or a crate does not wipe an order that is still being read.
    var kind=voice(s)
    if kind=="":return
    if kind=="chance":
        if talking() and voice(line)=="order":return
        var key=s.rstrip("0123456789")
        if told.get(key,0)>1:return
        told[key]=told.get(key,0)+1
        save()
    line=s
    line_at=g.clock

# Under the clock, and under the bar of whatever has one.
func line_y():
    if r.has("siege"):return ui.roof+246.
    if r.has("armada"):return ui.roof+(266. if r.armada.flag>0 else 232.)
    return ui.roof+(238. if g.enemies.any(func(e):return e.boss and e.hp>0) else 172.)

func talking():return r.start and line!="" and g.clock>=line_at and g.clock-line_at<2.4
func fork_left():return r.stage*r.phase_span-r.time if r.fork else -1.

func speak():
    var y=line_y()
    if talking():slip(line,y)
    elif r.fork and lesson<0:slip("Chọn cờ trong %ds"%ceili(fork_left()),y)
    if r.start and g.remaining>0. and WORD.any(func(w):return g.notice.begins_with(w)):
        var show=clampf(g.remaining*3.,0.,1.)
        say_at(g.notice.get_slice("  ·  ",0),g.project(g.player.p,.4)+Vector2(0,112),22,Color(GOLDEN,show))

func slip(s,y):
    var wide=minf(ui.bounds.x-60.,ui.font.get_string_size(ui.loc(s),HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+48.)
    ui.cloth(Rect2(ui.c.x-wide*.5,y-23.,wide,46))
    ui.fit(s,Vector2(ui.c.x,y),wide-36.,22,ui.PAPER)

func free_spot(box):
    if box.position.x<8. or box.end.x>ui.bounds.x-8.:return false
    for other in taken:
        if other.intersects(box):return false
    return true

# A label over the water. It is dropped when something is already written there.
func say_at(s,p,size,col,align=0):
    var wide=ui.serif.get_string_size(ui.loc(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
    p.x=clampf(p.x,wide*.5+12.,ui.bounds.x-wide*.5-12.)
    var box=Rect2(p-Vector2(wide*.5+4.,size*.52),Vector2(wide+8.,size*1.04))
    if not free_spot(box):return false
    taken.append(box)
    ui.bold(s,p,900.,size,col,Color(.01,.05,.08,col.a),align)
    return true

func begin(node):
    ui=node
    g=ui.g
    r=g.r
    if not is_same(run_seen,r):
        run_seen=r
        lesson=-1
        last_lesson=-10.
        hp_seen=-1.
        charge_seen=r.charge
        boost_seen=r.boost.reduce(func(a,b):return a+b,0)
        tally.clear()
        catch={}
        wounds.clear()
        line=""
    var hp=float(g.player.hp)
    if hp_seen>=0. and absf(hp-hp_seen)>.5:
        hp_step=hp-hp_seen if g.clock-hp_at>.7 or signf(hp-hp_seen)!=signf(hp_step) else hp_step+hp-hp_seen
        hp_at=g.clock
    hp_seen=hp
    if r.charge>charge_seen+3.:charge_at=g.clock
    charge_seen=r.charge
    if g.remaining>1.5 and g.notice!=heard or g.remaining>1.6 and crate_news(g.notice):
        heard=g.notice
        if crate_news(heard):read_crate(heard)
        else:hear(heard)
    if g.remaining<=0.:heard=""
    var low=ui.bounds.y-ui.sill
    tagged.clear()
    var words=talking() or r.fork or lesson>=0
    taken=[Rect2(0,0,ui.bounds.x,line_y()+(30. if words else -24.))]
    var orb=Rect2(0. if g.dock.left_handed else ui.bounds.x-220.,low-240.,220.,240.)
    taken.append(orb)
    if not r.start:taken.append_array([Rect2(30,ui.roof+150,ui.bounds.x-60,260),Rect2(30,ui.bounds.y*.62-80.,ui.bounds.x-60,160)])
    if r.contract>=0 and not r.start:taken.append(Rect2(30,ui.roof+338,ui.bounds.x-60,60))
    if g.boss_age<2.6 and (r.get("boss",false) or r.has("armada")):taken.append(Rect2(0,ui.bounds.y*.60-142.,ui.bounds.x,284))
    if r.has("siege") and ui.act_age()<2.6:taken.append(Rect2(0,ui.act_line().y-74.,ui.bounds.x,148))
    if r.streak>1:taken.append(Rect2(ui.bounds.x-110.,taken[0].end.y+10.,110.,70.))

# --- edge of the screen -------------------------------------------------------
# Danger: a red disc that fills. A prize or the ruler: a small dark disc with its picture. A plain ship: only the beak.
var pins=[]
func pin(p,col,art,distance,urgent=0.):
    var area=Rect2(48.,taken[0].end.y+40.,ui.bounds.x-96.,ui.bounds.y-ui.sill-taken[0].end.y-320.)
    var from=area.get_center()
    var dir=(p-from).normalized()
    if dir==Vector2.ZERO:return
    var u=INF
    if absf(dir.x)>.001:u=minf(u,area.size.x*.5/absf(dir.x))
    if absf(dir.y)>.001:u=minf(u,area.size.y*.5/absf(dir.y))
    var at=from+dir*u
    # Neighbours slide along the edge instead of piling up.
    var along=Vector2.DOWN if absf(absf(at.x-from.x)-area.size.x*.5)<2. else Vector2.RIGHT
    var turn=1. if (at-from).dot(along)<=0. else -1.
    for i in 5:
        if pins.all(func(q):return q.distance_to(at)>66.) and free_spot(Rect2(at-Vector2.ONE*30,Vector2.ONE*60)):break
        at+=along*turn*68.
    if not area.grow(3.).has_point(at) or pins.any(func(q):return q.distance_to(at)<60.):return
    pins.append(at)
    taken.append(Rect2(at-Vector2.ONE*36,Vector2.ONE*72))
    var size=lerpf(1.,.72,smoothstep(9.,30.,distance))
    if urgent>0. and not ui.calm():size*=1.+.10*sin(g.clock*14.)
    dir=(p-at).normalized()
    var radius=(30. if urgent>0. else 25.)*size
    var side=dir.orthogonal()*radius*.62
    var tip=at+dir*(radius+13.*size)
    if urgent<=0. and art=="":
        ui.draw_colored_polygon(PackedVector2Array([at+dir*17.,at-dir*9.+dir.orthogonal()*15.,at-dir*9.-dir.orthogonal()*15.]),Color(.01,.05,.08,.7))
        ui.draw_colored_polygon(PackedVector2Array([at+dir*12.,at-dir*6.+dir.orthogonal()*10.,at-dir*6.-dir.orthogonal()*10.]),col)
        return
    ui.draw_colored_polygon(PackedVector2Array([tip,at+dir*radius*.7+side*.9,at+dir*radius*.7-side*.9]),col)
    ui.draw_circle(at,radius,col if urgent>0. else Color(.02,.07,.11,.72),true,-1,true)
    if urgent>0.:
        ui.draw_arc(at,radius-5.,-PI*.5,-PI*.5+TAU*clampf(urgent,.02,1.),40,Color.WHITE,5.,true)
        exclaim(at,radius*1.05)
    elif art.begins_with("foe"):ui.fleet_icon(art.to_int(),at,radius*2.5,Color.WHITE,3)
    elif art=="crate":ui.crate_mark(at)
    elif art!="":ui.paint_art(art,at,radius*1.7)

func exclaim(p,s):
    ui.draw_colored_polygon(PackedVector2Array([p+Vector2(-.15,-.55)*s,p+Vector2(.15,-.55)*s,p+Vector2(.08,.14)*s,p+Vector2(-.08,.14)*s]),Color.WHITE)
    ui.draw_circle(p+Vector2(0,.38)*s,.12*s,Color.WHITE,true,-1,true)

# Share of the wind-up already gone, or zero when nothing is coming.
func threat(e):
    if e.hp<=0:return 0.
    if e.get("aim_at",0.)>r.time:return clampf(1.-(e.aim_at-r.time)/maxf(.1,e.get("aim_for",1.)),.02,1.)
    if e.get("shock_at",INF)<INF:return clampf(1.-(e.shock_at-r.time)/.8,.02,1.)
    if e.get("wind_up",0.)>r.time:return clampf(1.-(e.wind_up-r.time)/.8,.02,1.)
    return 0.

func token(p,art,col,share=-1.):
    # A prize over a ship: picture, dark disc and a ring that runs out.
    var box=Rect2(p-Vector2.ONE*27,Vector2.ONE*54)
    if not free_spot(box):return
    taken.append(box)
    ui.draw_circle(p,24.,Color(.02,.07,.11,.66),true,-1,true)
    if share>=0.:ui.draw_arc(p,23.,-PI*.5,-PI*.5+TAU*clampf(share,.01,1.),36,ALERT if share<.25 else col,4.5,true)
    if art=="crate":ui.crate_mark(p)
    else:ui.paint_art(art,p,44.)

# A level on a drop of wax, only where it tells something: on the picked ships, and on one that stands apart from its stage.
func rank_ink(e):
    var gap=int(e.get("level",0))-int(r.get("level_me",e.get("level",0)))
    return ALERT.lightened(.25) if gap>=6 else (GOOD if gap<=-6 else ui.PAPER)

func rank_tag(p,e):
    var lv=int(e.get("level",0))
    if lv<=0 or e.role!=8 and absi(lv-g.level_foe())<3 or g.boss_age<2.6 and r.get("boss",false) or not free_spot(Rect2(p-Vector2(28,14),Vector2(56,28))):return false
    var spot=Rect2(p-Vector2(20,12),Vector2(40,24))
    if tagged.any(func(q):return q.intersects(spot)):return false
    tagged.append(spot)
    wax(p,lv,rank_ink(e),e.role==8)
    return true

# The seal takes the colour of the warning; the figure stays pale on it.
func wax(p,lv,ink,picked=false):
    var wide=42. if lv<100 else 50.
    if picked:ui.stamp("seal",p,wide+10.,Color("ffc24a"))
    ui.stamp("seal",p,wide,Color("3a4652") if ink==ui.PAPER else (Color("2f8f46") if ink==GOOD else Color("d8301c")))
    ui.text_at(str(lv),p,18,ui.PAPER,0,4)

# With two rulers on screen each wears a crown over its own face. One alone is known by its bar.
func crown(p,e):
    var at=p-Vector2(0,54.+(0. if ui.calm() else 3.*sin(g.clock*2.6)))
    # While the ruler is being announced the badge waits. A card or a lesson on that spot has the word.
    if g.boss_age<2.6 and r.get("boss",false):return
    # A ruler under the water or gone into mist shows no badge: the badge would point at it.
    if e.get("sunk",0.)!=0. or e.get("fade",0.)>.5:return
    if not free_spot(Rect2(at-Vector2(34,54),Vector2(68,112))):return
    taken.append(Rect2(at-Vector2(34,54),Vector2(68,112)))
    if int(e.get("level",0))<=0:ui.draw_colored_polygon(PackedVector2Array([at+Vector2(-10,27),at+Vector2(10,27),at+Vector2(0,42)]),GOLDEN)
    ui.stamp("hole",at,78.)
    ui.draw_circle(at,27.,ALERT.darkened(.58),true,-1,true)
    ui.fleet_icon(ui.KING+int(e.get("zone",r.zone)),at,72.,Color.WHITE,3)
    if int(e.get("level",0))>0:wax(at+Vector2(0,38),int(e.level),rank_ink(e),true)
    var c=at-Vector2(0,33)
    ui.draw_colored_polygon(PackedVector2Array([c+Vector2(-18,3),c+Vector2(-21,-15),c+Vector2(-10,-6),c+Vector2(0,-20),c+Vector2(10,-6),c+Vector2(21,-15),c+Vector2(18,3)]),Color(.01,.05,.08,.9))
    ui.draw_colored_polygon(PackedVector2Array([c+Vector2(-15,1),c+Vector2(-17,-11),c+Vector2(-9,-3),c+Vector2(0,-15),c+Vector2(9,-3),c+Vector2(17,-11),c+Vector2(15,1)]),GOLDEN)

# --- the water ------------------------------------------------------------------
func sea():
    pins.clear()
    var me=g.player.p
    var screen=Rect2(20,taken[0].end.y-10.,ui.bounds.x-40,ui.bounds.y-116.-taken[0].end.y-ui.sill)
    haul()
    var kings=g.enemies.filter(func(e):return e.boss and e.hp>0).size()
    var in_view=false
    var boardable=null
    var near=14.
    var strays=[]
    # Threats claim the edge first, then the king, then prizes.
    for e in g.enemies:
        var danger=threat(e)
        if danger<=0. or e.p.distance_to(me)>25.:continue
        var pt=g.project(e.p,1.)
        if not screen.has_point(pt):pin(pt,ALERT,"",e.p.distance_to(me)*.6,danger)
    # Two whole fleets: who is who and who needs help matters more than every level and name.
    if g.sides.on:boardable=ui.line_signs(screen)
    for e in g.enemies:
        if e.hp<=0 or g.sides.on:continue
        if e.has("fort"):
            ui.wall_mark(e,screen)
            continue
        var away=e.p.distance_to(me)
        var pt=g.project(e.p,5.6*e.size)
        if e.has("foe") and g.foes.hidden(e):continue
        if e.has("yielded"):
            if screen.has_point(pt):say_at("Đầu hàng",pt,20,ui.ICE)
            continue
        var prize=e.has("bullion")
        var trader=e.has("merchant")
        var powder=e.get("magazine",0.)>r.time
        var art="coin" if prize else ("chest0" if trader else ("mine" if powder else ""))
        if not screen.has_point(g.project(e.p,1.)):
            if threat(e)>0. and away<=25.:continue
            if e.boss:pin(pt,ALERT,"foe"+str(ui.KING+g.king_id()),6.)
            elif art:pin(pt,GOLDEN,art,away)
            elif away<21.:strays.append([away,pt])
            continue
        in_view=true
        if e.boss:
            if kings>1 and screen.has_point(pt):crown(pt,e)
            continue
        if g.can_board(e):
            if away<near:
                near=away
                boardable=e
            continue
        if not screen.has_point(pt):continue
        var fresh=wound_age(e)
        if fresh<3.:ui.life_bar(Rect2(pt-Vector2(32,5),Vector2(64,10)),e.hp/float(e.max),GOLDEN if art else ui.RED,str(e.id),1.-smoothstep(2.4,3.,fresh))
        rank_tag(pt-Vector2(58 if fresh<3. else 0,0),e)
        if art:token(pt-Vector2(0,40),art,GOLDEN,(e.bullion-r.time)/30. if prize else -1.)
    # Flags first: the loot tag then steps aside for them.
    for i in r.fork.size():
        var pt=g.project(r.fork[i])
        if screen.has_point(pt):gate(pt,i)
        else:pin(pt,ALERT if i else GOOD,"scroll" if i else "sail0",r.fork[i].distance_to(me))
    if boardable:board(boardable)
    for box in r.loot:
        var pt=g.project(box.p,1.3)
        var special=box.has("rescue") or box.has("cache")
        if not screen.has_point(pt):
            if special:pin(pt,GOOD,"buoy" if box.has("rescue") else "chest1",box.p.distance_to(me))
            continue
        if special:token(pt-Vector2(0,62. if box.has("rescue") else 40.),"buoy" if box.has("rescue") else "chest1",GOOD)
        elif box.elite:token(pt-Vector2(0,30),"gun"+str(box.gun),GOLDEN,box.hold)
    # Where the next fight lies matters only when none is in sight.
    strays.sort_custom(func(a,b):return a[0]<b[0])
    if not in_view:for row in strays.slice(0,2):pin(row[1],ui.RED,"",row[0]+8.)
    first_fire()
    floaters(screen)

# The first shot from each side paints the water that side can reach.
var fan_at=[-10.,-10.]
func first_fire():
    for side in 2:
        if not known(11+side) and r.start and side<r.cool.size() and r.cool[side]>r.period[side]-.2 and r.period[side]>.4:
            fan_at[side]=g.clock
            learn(11+side)
        var age=g.clock-fan_at[side]
        if age<0. or age>1.8:continue
        # Not under the king's card: half-hidden words look like a fault.
        if g.boss_age<2.6 and (r.get("boss",false) or r.has("armada")):continue
        var show=smoothstep(0.,.18,age)*(1.-smoothstep(1.3,1.8,age))
        var way=g.player.dir+(-PI*.5 if side==0 else PI*.5)
        var span=minf(11.,ui.Kit.REACH[r.units[side]])
        var reach=span*smoothstep(0.,.35,age) if not ui.calm() else span
        var pts=PackedVector2Array([g.project(g.player.p,.1)])
        for i in 21:pts.append(g.project(g.player.p+Vector2.from_angle(way+lerpf(-.72,.72,i/20.))*maxf(1.,reach),.1))
        ui.draw_colored_polygon(pts,Color(GOLDEN,.26*show))
        ui.draw_polyline(pts.slice(1),Color(1.,.95,.8,.9*show),5.,true)
        say_at("Mạn trái" if side==0 else "Mạn phải",g.project(g.player.p+Vector2.from_angle(way)*5.2,.1),26,Color(ui.PAPER,show))

# A ship that can be taken: the ring on the water says where, this says what for.
func board(e):
    var pt=g.project(e.p,4.2*e.size)-Vector2(0,30)
    pt.x=clampf(pt.x,52.,ui.bounds.x-52.)
    var box=Rect2(pt-Vector2(42,26),Vector2(84,52))
    if not free_spot(box):box.position.y=g.project(e.p,.8).y+34.
    if not free_spot(box):return
    taken.append(box)
    pt=box.get_center()
    ui.draw_circle(pt-Vector2(14,0),25.,Color(.02,.07,.11,.66),true,-1,true)
    ui.paint_art("scroll",pt-Vector2(14,0),44)
    ui.bold("×2",pt+Vector2(25,1),50,24,GOLDEN,Color(.01,.05,.08))

func gate(pt,i):
    var col=ALERT if i else GOOD
    var sway=0. if ui.calm() else 3.*sin(g.clock*2.+i)
    ui.draw_line(pt,pt-Vector2(0,104),Color("2a1608"),8.,true)
    ui.draw_line(pt,pt-Vector2(0,104),Color("d9a860"),4.,true)
    var word="DỮ" if i else "ÊM"
    var wide=ui.serif.get_string_size(ui.loc(word),HORIZONTAL_ALIGNMENT_LEFT,-1,24).x
    var w=wide+(108. if i else 40.)
    var left=pt.x>ui.bounds.x-w-20.
    var x0=pt.x-w if left else pt.x
    var top=pt.y-108.
    var cloth=PackedVector2Array([Vector2(x0,top),Vector2(x0+w,top+sway),Vector2(x0+w-(0. if left else 14.),top+26.+sway),Vector2(x0+w,top+52.+sway),Vector2(x0,top+52.)])
    if left:cloth=PackedVector2Array([Vector2(x0,top+sway),Vector2(x0+w,top),Vector2(x0+w,top+52.),Vector2(x0,top+52.+sway),Vector2(x0+14.,top+26.+sway)])
    taken.append(Rect2(x0,top-4.,w,62.))
    ui.draw_colored_polygon(cloth,col.darkened(.12))
    var ink=Color("2a0802") if i else Color("06301c")
    var from=x0+(24. if left else 12.)
    ui.bold(word,Vector2(from,top+27.+sway*.5),wide+2.,24,ink,Color(0,0,0,0),-1)
    if i:
        ui.paint_art("scroll",Vector2(from+wide+24.,top+26.+sway*.6),38)
        ui.bold("×2",Vector2(from+wide+44.,top+27.+sway*.7),40,18,ink,Color(0,0,0,0),-1)
    ui.stamp("knob",pt-Vector2(0,108),17)
    ui.stamp("nail",pt,24)
    ui.gem_at(pt,6,col)

# When a ship last lost health. Its bar shows for three seconds after that.
var wounds={}
func wound_age(e):
    var w=wounds.get(e.id)
    if w==null or w[0]!=e.hp:
        w=[e.hp,g.clock]
        wounds[e.id]=w
    return g.clock-w[1] if e.hp<e.max else INF

# Hits on one ship within a moment are one number, and only a number worth reading is shown.
var tally=[]
const QUIET=["Né!","Lướt đạn","Mưa vàng"]
func floaters(screen):
    for fx in g.effects:
        if fx.kind!="hit" or fx.label=="" or fx.t<0. or fx.has("told"):continue
        var s=str(fx.label)
        var mine=s.begins_with("−")
        s=s.trim_prefix("−")
        if not s.is_valid_int():continue
        fx.told=true
        var open=tally.filter(func(q):return q.mine==mine and g.clock-q.at<.55 and q.p.distance_to(fx.p)<3.2)
        if open:
            open[0].sum+=s.to_int()
            open[0].at=g.clock
        else:
            var top=float(s.to_int())
            for e in g.enemies:if not mine and e.p.distance_to(fx.p)<3.2*e.size:top=maxf(top,e.max)
            if not mine and r.has("siege"):
                var wall=g.siege.target_of(g)
                if wall:top=maxf(top,wall.max)
            tally.append({"sum":s.to_int(),"at":g.clock,"born":g.clock,"p":fx.p,"top":top,"mine":mine})
    tally=tally.filter(func(q):return g.clock-q.at<.9 and g.clock>=q.at)
    var seen=0
    for k in range(tally.size()-1,-1,-1):
        var q=tally[k]
        var share=q.sum/maxf(1.,q.top)
        if not q.mine and (not numbers or share<.16 or seen>2):continue
        if not q.mine:seen+=1
        var age=g.clock-q.at
        var col=Color("ff8a72") if q.mine else (Color("fff1d6") if share<.4 else Color("ffb04a"))
        col.a=1.-smoothstep(.6,.9,age)
        var size=26 if q.mine or share<.4 else 31
        if not ui.calm():size=int(size*(1.+.4*maxf(0.,1.-(g.clock-q.born)*9.)))
        var p=g.project(g.player.p if q.mine else q.p,.7)-Vector2(0,40.+(0. if ui.calm() else age*34.))
        if screen.has_point(p):say_at(("−%d" if q.mine else "%d")%q.sum,p,size,col)
    # Words: one of each at a time, the newest wins.
    var said=QUIET.duplicate()
    for i in range(g.effects.size()-1,-1,-1):
        var fx=g.effects[i]
        if fx.kind!="heal" or fx.label=="" or fx.t<0. or fx.t>.91:continue
        var s=str(fx.label)
        var gain=s.begins_with("+")
        # A handful of coins and a little patching pass without a word.
        if gain and s.to_int()<(25 if "vàng" in s else maxi(4,int(g.player.max*.04))) and not "bản vẽ" in s and not "tàu" in s:continue
        if s in said:continue
        said.append(s)
        var p=g.project(fx.p,.7)-Vector2(0,60.+(0. if ui.calm() else fx.t*30.))
        if screen.has_point(p):say_at(s,p,22,Color(GOOD if gain and s.trim_prefix("+").is_valid_int() else GOLDEN,1.-smoothstep(.66,.91,fx.t)))

# --- fixed corner of the screen --------------------------------------------------
func hull(rect):
    var age=g.clock-hp_at
    var jolt=Vector2.ZERO
    if age<.35 and hp_step<0. and not ui.calm():jolt.x=sin(age*75.)*6.*(1.-age/.35)
    ui.hull_bar(Rect2(rect.position+jolt,rect.size),g.player.hp,g.player.max)

# The voyage as one line: how far, where it forks, what waits at the end.
func course(mid):
    # A siege counts its walls and a hunt its rulers: warroom.gd.
    if r.has("siege") or r.has("rulers") or r.has("armada") or r.kind=="demo":return
    if r.kind=="deep":
        ui.text_at("Tầng %d"%r.floor,mid,24,ui.QUILL,0,0)
        return
    var span=r.limit if r.limit<INF else r.phase_span*(3. if g.boss_trip else 2.)
    var a=mid-Vector2(84,0)
    var b=mid+Vector2(80,0)
    var u=clampf(r.time/span,0.,1.)
    # A dotted course in ink, sailed part in red, a knot for every leg, a cross or a ruler at the end.
    var n=14
    for k in n:
        var p=a.lerp(b,(k+.5)/n)
        ui.draw_line(p-Vector2(4.5,0),p+Vector2(4.5,0),Color(ui.QUILL,.42),3.5,false)
    if u>.01:ui.draw_line(a,a.lerp(b,u),Color("c0341a"),5.,true)
    var stops=roundi(span/r.phase_span)
    for k in range(1,stops):
        var at=a.lerp(b,float(k)/stops)
        ui.draw_circle(at,7.,ui.QUILL,true,-1,true)
        ui.draw_circle(at,4.,Color("ffb43a") if r.stage>k else Color("e9d3a2"),true,-1,true)
    if g.boss_trip:ui.fleet_icon(ui.KING+g.king_id(),b+Vector2(4,-4),54,Color.WHITE)
    else:for d in [-1,1]:ui.draw_line(b+Vector2(-7,-7*d),b+Vector2(7,7*d),Color("c0341a"),5.,true)
    ui.turn_to(a.lerp(b,u)-Vector2(0,5))
    ui.poly([-10,3,10,3,6,10,-6,10],ui.QUILL)
    ui.poly([-1,1,-1,-11,9,1],Color("c0341a"))
    ui.turn_to(Vector2.ZERO)

# Ships sunk in one breath, and the breath that is left.
func combo():
    if r.streak<2 or r.time-r.last_sink>2.8:return
    var age=r.time-r.last_sink
    var hop=1.+(0. if ui.calm() else .35*maxf(0.,1.-age*6.))
    var at=Vector2(ui.bounds.x-58.,taken[0].end.y+36.)
    var col=[Color("fff1d6"),GOLDEN,Color("ff9b4a"),Color("ff6a4a")][clampi(int(r.streak/2)-1,0,3)]
    ui.turn_to(at,0.,Vector2.ONE*hop)
    ui.bold("×%d"%r.streak,Vector2.ZERO,90,36,col,Color("06141b"))
    ui.turn_to(Vector2.ZERO)
    var half=30.*(1.-age/2.8)
    ui.draw_line(at+Vector2(-half,26),at+Vector2(half,26),Color(col,.85),4.,true)

# --- lessons ------------------------------------------------------------------------
func known(id):return learned & (1<<id)!=0

# What the sea offers right now that the player has not been told yet.
# The handling of the ship is taught on the first stages only. A new kind of foe is named when it first appears, at any stage.
func schooling():return recall or not g.dock.coral or g.dock.coral.cleared<12
func situation():
    var me=g.player.p
    var head=Vector2.from_angle(g.player.dir)
    for e in g.enemies:
        if e.hp>0 and e.has("foe") and e.p.distance_to(me)<12. and not known(13+g.foes.KINDS.find(e.foe)):return 13+g.foes.KINDS.find(e.foe)
    if not schooling():return -1
    if not known(1) and r.loot.any(func(x):return not x.elite and x.p.distance_to(me)<11.):return 1
    if not known(0) and r.time>3. and g.enemies.any(func(e):return threat(e)>0. and e.p.distance_to(me)<14.):return 0
    if not known(10) and r.fork:return 10
    if not known(6) and g.can_salvo():return 6
    if r.time<14.:return -1
    for e in g.enemies:
        if e.hp<=0 or e.has("yielded"):continue
        var way=e.p-me
        var away=way.length()
        if not known(4) and g.can_board(e) and away<11.:return 4
        if e.boss or away<.1:continue
        if not known(2) and away<8.5 and away>3. and head.dot(way/away)>.93 and absf(head.dot(Vector2.from_angle(e.dir)))<.7:return 2
    if not known(5) and r.time>35. and not r.loops and cluster()!=null:return 5
    if not known(7) and r.grazes>0:return 7
    return -1

func cluster():
    for e in g.enemies:
        if e.hp<=0 or e.boss or e.p.distance_to(g.player.p)>11.:continue
        var sum=Vector2.ZERO
        var n=0
        for o in g.enemies:
            if o.hp>0 and o.p.distance_to(e.p)<4.6:
                sum+=o.p
                n+=1
        if n>1:return sum/n
    return null

func learn(id):
    if known(id):return
    learned|=1<<id
    save()

func lessons():
    if (r.get("boss",false) or r.has("armada")) and g.boss_age<3.:return
    # Doing it once is the same as having read it.
    for row in [[1,int(r.boxes>1)],[2,r.rams],[3,r.get("rakes",0)],[4,r.get("boarded",0)],[5,r.loops],[6,r.salvos]]:
        if row[1] and lesson!=row[0]:learn(row[0])
    # A warning outranks a lesson. The lesson waits and then has its full time.
    if talking():
        lesson_at=g.clock
        return
    if lesson<0:
        if not r.start or g.clock-last_lesson<3.:return
        lesson=situation()
        if lesson<0:return
        lesson_at=g.clock
        learn(lesson)
        ui.sound("stick36",1.4,-8.)
    var age=g.clock-lesson_at
    if age>5.2 or age<0.:
        lesson=-1
        last_lesson=g.clock
        return
    var show=smoothstep(0.,.22,age)*(1.-smoothstep(4.8,5.2,age))
    if lesson==5:
        var at=cluster()
        if at!=null:
            var pts=PackedVector2Array()
            for i in 41:pts.append(g.project(at+Vector2.from_angle(TAU*i/40.+(0. if ui.calm() else g.clock*.6))*5.,.1))
            for i in range(0,40,2):ui.draw_line(pts[i],pts[i+1],Color(GOOD,.9*show),6.,true)
    if lesson==6:
        var orb=Vector2(112 if g.dock.left_handed else ui.bounds.x-112,ui.bounds.y-ui.sill-137)
        var u=fposmod(age*1.1,1.)
        ui.draw_arc(orb,84.+46.*u,0.,TAU,64,Color(GOLDEN,(1.-u)*show),6.,true)
    lesson_line(LESSON[lesson][2],LESSON[lesson][1],show)

# A slip of parchment under the clock: a small picture and one line. A foe is shown, so its name is left out.
func lesson_line(s,art,show):
    s=ui.loc(s)
    if lesson>12:
        for mark in [": ","：",":"]:
            if mark in s:
                s=s.substr(s.find(mark)+mark.length())
                s=s.left(1).to_upper()+s.substr(1)
                break
    var wide=ui.font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x
    var room=minf(ui.bounds.x-150.,wide)
    # Words that do not fit one line at a readable size take two.
    var tall=50. if wide*18./21.<=ui.bounds.x-150. else 64.
    var y=line_y()+(tall-46.)*.5
    var box=Rect2(ui.c.x-room*.5-50.,y-tall*.5,room+92.,tall)
    ui.strip_of("chart",box,Color(1,1,1,show))
    var pic=Vector2(box.position.x+34.,y)
    if art=="crate":ui.crate_mark(pic)
    elif art=="warning":
        ui.draw_circle(pic,16.,Color(ALERT,show),true,-1,true)
        exclaim(pic,18.)
    elif art=="loop":
        ui.draw_arc(pic,14.,-.4,TAU-1.1,30,Color("2f8f46",show),4.,true)
        ui.draw_colored_polygon(PackedVector2Array([pic+Vector2(14,-12),pic+Vector2(20,-2),pic+Vector2(7,-3)]),Color("2f8f46",show))
    elif lesson>12:ui.draw_texture_rect_region(preload("res://art/fury_foes.png"),Rect2(pic-Vector2.ONE*26,Vector2.ONE*52),Rect2((lesson-13)*128,0,128,128),Color(1,1,1,show))
    else:ui.paint_art(art,pic,44,Color(1,1,1,show))
    ui.fit(s,Vector2(box.position.x+64.,y),room+4.,21,Color(ui.QUILL,show),-1)
