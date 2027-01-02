extends RefCounted
# Everything the sea tells the captain during a fight: markers on the edge, floating
# numbers, the boarding prompt, streaks and one-time lessons. Reads the run, never changes it.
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

func restore(real):
    if not real:return
    var f=ConfigFile.new()
    if f.load(STORE)!=OK:return
    var n=f.get_value("ui","learned",0)
    if n is int:learned=maxi(0,n)
    big=f.get_value("ui","big",false)==true
    numbers=f.get_value("ui","numbers",true)==true
    n=f.get_value("ui","fleet_seen",1)
    if n is int:fleet_seen=n

func save():
    if g and g.test:return
    var f=ConfigFile.new()
    for key in ["learned","big","numbers","fleet_seen"]:f.set_value("ui",key,get(key))
    f.save(STORE)

# "Trái · Đại bác +2  /  1 bản vẽ Liên thanh" becomes pictures beside the guns.
func crate_news(s):
    return s.begins_with("Trái · ") or s.begins_with("Phải · ")

func read_crate(s):
    var part=s.split("  /  ")
    catch={"side":0 if s.begins_with("Trái") else 1,"at":g.clock,"step":part[0].get_slice("+",1).to_int() if "+" in part[0] else 0,"plans":0,"gun":-1}
    if part.size()>1:
        catch.plans=part[1].to_int()
        for k in ui.Kit.GUN.size():
            if part[1].ends_with(ui.Kit.GUN[k]):catch.gun=k

func haul(diagram,under=false):
    if catch.is_empty() or not is_same(run_seen,r):return
    var age=g.clock-catch.at
    if age<0. or age>1.9:return
    var show=smoothstep(0.,.12,age)*(1.-smoothstep(1.6,1.9,age))
    var tile=diagram+Vector2(-52 if catch.side==0 else 52,16)
    if under:
        ui.draw_texture_rect(ui.tex("glow"),Rect2(tile-Vector2.ONE*(92.+20.*age),Vector2.ONE*(184.+40.*age)),false,Color(GOLDEN,1.-smoothstep(.2,.9,age)))
        return
    if catch.step:
        var rise=0. if ui.calm() else 26.*smoothstep(0.,.5,age)
        ui.bold("+%d"%catch.step,tile+Vector2(0,-6.-rise),90,36,Color(1.,.88,.55,show),Color(.02,.06,.09,show))
    if catch.plans and catch.gun>=0:
        var left=g.dock.left_handed
        var at=diagram+Vector2(-172. if left else 172.,16)
        ui.strip_of("tar",Rect2(at-Vector2(66,28),Vector2(132,56)),Color(1,1,1,show))
        ui.paint_art("scroll",at-Vector2(34,0),50,Color(1,1,1,show))
        ui.paint_art("gun"+str(catch.gun),at-Vector2(22,-6),42,Color(1,1,1,show))
        ui.bold("+%d"%catch.plans,at+Vector2(26,-1),60,26,Color(ui.PAPER,show),Color(.02,.06,.09,show))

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
    if g.remaining<=0.:heard=""
    var low=ui.bounds.y-ui.sill
    tagged.clear()
    taken=[Rect2(0,0,ui.bounds.x,ui.roof+(236. if g.enemies.any(func(e):return e.boss) else (256. if r.has("siege") else ((262. if r.armada.flag>0 else 212.) if r.has("armada") else 152.)))),
        Rect2(0,low-250.,232.,250.),Rect2(ui.bounds.x-232.,low-250.,232.,250.)]
    if r.units.size()>2:taken.append(Rect2(0 if not g.dock.left_handed else ui.bounds.x-210.,low-(330. if r.units.size()<5 else 390.),210.,150.))
    if g.remaining>0 and g.notice and not crate_news(g.notice) and r.start:taken.append(Rect2(30,ui.roof+206,ui.bounds.x-60,60))
    if not r.start:taken.append(Rect2(30,ui.roof+150,ui.bounds.x-60,260))
    if r.contract>=0 and r.time<10.:taken.append(Rect2(30,ui.roof+338,ui.bounds.x-60,60))
    if not r.start:taken.append(Rect2(30,ui.bounds.y*.62-80.,ui.bounds.x-60,160))
    if lesson>=0 or g.boss_age<2.6 and r.get("boss",false):taken.append(card())
    if r.has("armada") and g.boss_age<2.6:taken.append(Rect2(0,ui.bounds.y*.60-142.,ui.bounds.x,284))
    if r.has("siege") and ui.act_age()<2.6:taken.append(Rect2(0,ui.act_line().y-74.,ui.bounds.x,148))
    if r.streak>1 or r.chain>1:taken.append(Rect2(ui.bounds.x-150.,ui.roof+282.,150.,110.))

# --- edge of the screen -------------------------------------------------------
# A disc with a picture and a beak that points at the thing. Near things are larger.
var pins=[]
func pin(p,col,art,distance,urgent=0.):
    var area=Rect2(48.,taken[0].end.y+40.,ui.bounds.x-96.,ui.bounds.y-ui.sill-taken[0].end.y-320.)
    if r.streak>1 or r.chain>1:area.size.x-=0.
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
    var radius=30.*size
    var side=dir.orthogonal()*radius*.62
    var tip=at+dir*(radius+15.*size)
    ui.draw_colored_polygon(PackedVector2Array([tip+dir*3.,at+dir*radius*.62+side*1.15,at+dir*radius*.62-side*1.15]),Color(.01,.05,.08,.85))
    ui.draw_colored_polygon(PackedVector2Array([tip,at+dir*radius*.7+side*.9,at+dir*radius*.7-side*.9]),col)
    # A brass porthole whose beak has the colour of what it points at.
    ui.stamp("hole",at,radius*2.35)
    ui.draw_circle(at,radius*.84,col if urgent>0. else Color(col.darkened(.35),.55),true,-1,true)
    if urgent>0.:
        ui.draw_arc(at,radius-5.,-PI*.5,-PI*.5+TAU*clampf(urgent,.02,1.),40,Color.WHITE,5.,true)
        exclaim(at,radius*1.05)
    elif art.begins_with("foe"):ui.fleet_icon(art.to_int(),at,radius*2.7,Color.WHITE,3)
    elif art=="crate":ui.crate_mark(at)
    elif art!="":ui.paint_art(art,at,radius*1.75)
    else:ui.draw_circle(at,radius*.3,col.lightened(.3),true,-1,true)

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
    ui.stamp("hole",p,60.)
    if share>=0.:ui.draw_arc(p,23.,-PI*.5,-PI*.5+TAU*clampf(share,.01,1.),36,ALERT if share<.25 else col,4.5,true)
    if art=="crate":ui.crate_mark(p)
    else:ui.paint_art(art,p,44.)

# Every ship carries its level on a drop of wax: dark on the rank and file, gold-rimmed on the picked ships.
# Red warns that it stands well above yours, green that it stands well below.
func rank_ink(e):
    var gap=int(e.get("level",0))-int(r.get("level_me",e.get("level",0)))
    return ALERT.lightened(.25) if gap>=6 else (GOOD if gap<=-6 else ui.PAPER)

func rank_tag(p,e):
    var lv=int(e.get("level",0))
    if lv<=0 or g.boss_age<2.6 and r.get("boss",false) or not free_spot(Rect2(p-Vector2(28,14),Vector2(56,28))):return false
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

# The ruler of a sea wears a crown over its own face, wherever it sails on screen.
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
    # A hull close to breaking reddens the top and bottom of the screen, in a slow beat.
    var hull=g.player.hp/float(maxi(1,g.player.max))
    if r.start and g.player.hp>0 and hull<.3:
        var tone=Color(.80,.05,.03,.42*(1.-smoothstep(.12,.3,hull))*(.7 if ui.calm() else .55+.45*sin(g.clock*5.5)))
        ui.shade_on(ui,Rect2(0,0,ui.bounds.x,340),tone,false)
        ui.shade_on(ui,Rect2(0,ui.bounds.y-340,ui.bounds.x,340),tone,true)
    var screen=Rect2(20,taken[0].end.y-10.,ui.bounds.x-40,ui.bounds.y-116.-taken[0].end.y-ui.sill)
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
        var art="coin" if prize else ("chest0" if trader else ("mine" if powder else ("gun"+str(e.manifest) if e.role==8 and not e.boss else "")))
        if not screen.has_point(g.project(e.p,1.)):
            if threat(e)>0. and away<=25.:continue
            if e.boss:pin(pt,ALERT,"foe"+str(ui.KING+g.king_id()),6.)
            elif art and (prize or trader or powder or away<26.):pin(pt,GOLDEN,art,away)
            elif away<21.:strays.append([away,pt])
            continue
        if e.boss:
            if screen.has_point(pt):crown(pt,e)
            continue
        if g.can_board(e):
            if away<near:
                near=away
                boardable=e
            continue
        if not screen.has_point(pt):continue
        if e.hp<e.max:
            ui.life_bar(Rect2(pt-Vector2(36,6),Vector2(72,12)),e.hp/float(e.max),GOLDEN if art else ui.RED,str(e.id))
            rank_tag(pt-Vector2(64 if e.role==8 else 58,0),e)
        elif not rank_tag(pt,e) and not art:ui.poly([pt.x-10,pt.y-8,pt.x+10,pt.y-8,pt.x,pt.y+7],ui.RED)
        if art:token(pt-Vector2(0,50 if e.role==8 else 42),art,GOLDEN,(e.bullion-r.time)/30. if prize else -1.)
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
        else:ui.gem_at(pt,6.,ui.OCHRE)
    strays.sort_custom(func(a,b):return a[0]<b[0])
    for row in strays.slice(0,3):pin(row[1],ui.RED,"",row[0]+8.)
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

func board(e):
    var pt=g.project(e.p,4.2*e.size)
    var from=g.project(g.player.p,.9)
    var to=g.project(e.p,.8)
    var t=0. if ui.calm() else g.clock
    for k in 4:
        var u=fposmod(t*1.3+k*.25,1.)
        var at=from.lerp(to,.18+u*.62)
        var dir=(to-from).normalized()
        var side=dir.orthogonal()*9.
        ui.draw_polyline(PackedVector2Array([at-dir*8.+side,at,at-dir*8.-side]),Color(GOLDEN,sin(PI*u)),4.,true)
    var wide=ui.serif.get_string_size(ui.loc("Cướp"),HORIZONTAL_ALIGNMENT_LEFT,-1,26).x+100.
    var box=Rect2(Vector2(clampf(pt.x-wide*.5,12.,ui.bounds.x-wide-12.),pt.y-66.),Vector2(wide,50))
    if not free_spot(box):box.position.y=to.y+34.
    if not free_spot(box):return
    taken.append(box)
    ui.strip_of("gold",box.grow_individual(8,4,8,6))
    ui.bold("Cướp",box.position+Vector2(18,24),200,26,Color("3a1c04"),Color(0,0,0,0),-1)
    ui.paint_art("scroll",Vector2(box.end.x-56,box.get_center().y),44)
    ui.bold("×2",Vector2(box.end.x-24,box.get_center().y),60,20,Color("3a1c04"))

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

# Damage in three sizes. What hurts the player is red, what helps is green.
func floaters(screen):
    var mine=0
    var told=[]
    for i in range(g.effects.size()-1,-1,-1):
        var fx=g.effects[i]
        if fx.kind not in ["hit","heal"] or fx.t<0. or fx.t>.91 or fx.label=="":continue
        var s=str(fx.label)
        var hurt=s.begins_with("−")
        var amount=s.trim_prefix("−").trim_prefix("+").to_int()
        var words=not s.trim_prefix("−").trim_prefix("+").is_valid_int()
        if fx.kind=="hit" and not numbers and not hurt:continue
        if not words and not hurt and fx.kind=="hit":
            if amount<4:continue
            mine+=1
            if mine>10:continue
        var size=20 if amount<25 else (25 if amount<80 else 32)
        var col=Color("fff1d6") if amount<25 else (Color("ffe08a") if amount<80 else Color("ffb04a"))
        if hurt:
            size=28
            col=Color("ff8a72")
        elif fx.kind=="heal" and not words:
            size=26
            col=GOOD
        elif words:
            # One of each at a time. The newest wins.
            if s in told:continue
            told.append(s)
            size=24 if s.length()>4 else 21
            col=GOLDEN
        var p=g.project(fx.p,.7)+Vector2(0,-34.-(0. if ui.calm() else fx.t*(46. if not words else 30.)))
        if words:
            p.y-=26.
            var half=ui.serif.get_string_size(ui.loc(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*.5
            for q in tagged:
                if q.intersects(Rect2(p-Vector2(half,13),Vector2(half*2.,26))):p.y=q.position.y-15.
        if not screen.has_point(p):continue
        if not ui.calm():size=int(size*(1.+.5*maxf(0.,1.-fx.t*9.)))
        col.a=1.-smoothstep(.66,.91,fx.t)
        say_at(s,p,size,col)

# --- fixed corner of the screen --------------------------------------------------
func hull(rect):
    var age=g.clock-hp_at
    var jolt=Vector2.ZERO
    if age<.35 and hp_step<0. and not ui.calm():jolt.x=sin(age*75.)*6.*(1.-age/.35)
    if age<.8 and hp_step>0.:ui.draw_texture_rect(ui.tex("glow"),rect.grow_individual(40,30+10*age,40,30+10*age),false,Color(GOOD,.9*(1.-age/.8)))
    ui.hull_bar(Rect2(rect.position+jolt,rect.size),g.player.hp,g.player.max)
    if r.has("level_me"):ui.text_at("Cấp %d"%r.level_me,Vector2(rect.position.x+6,rect.end.y+20.),18,ui.PAPER,-1,4)
    if age<1.3 and absf(hp_step)>=1.:
        var a=1.-smoothstep(.9,1.3,age)
        ui.bold(("+%d" if hp_step>0. else "−%d")%absi(roundi(hp_step)),Vector2(rect.end.x-50.,rect.end.y+22.),96,22,Color(GOOD if hp_step>0. else Color("ff9a84"),a),Color(.01,.05,.08,a))

# The voyage as one line: how far, where it forks, what waits at the end.
func course(mid):
    # A siege counts its walls and a hunt its rulers: warroom.gd.
    if r.has("siege") or r.has("rulers") or r.has("armada"):return
    if r.kind in ["deep","demo"]:
        ui.text_at("Tầng %d"%r.floor if r.kind=="deep" else "Thử lái",mid,20,ui.QUILL,0,0)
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

func combo():
    var kills=r.streak>1 and r.time-r.last_sink<=2.8
    var close=r.chain>1 and r.time-r.last_graze<=6.
    if not kills and not close:return
    var n=int(r.streak if kills else r.chain)
    var age=r.time-(r.last_sink if kills else r.last_graze)
    var left=1.-age/(2.8 if kills else 6.)
    var hop=1.+(0. if ui.calm() else .45*maxf(0.,1.-age*6.))
    var at=Vector2(ui.bounds.x-76.,ui.roof+320.)
    var col=[Color("fff1d6"),GOLDEN,Color("ff9b4a"),Color("ff6a4a")][clampi(int(n/2)-1,0,3)] if kills else Color("9ff4ff")
    ui.draw_texture_rect(ui.tex("glow"),Rect2(at-Vector2(110,80),Vector2(220,160)),false,Color(.01,.06,.09,.62))
    ui.turn_to(at,0. if ui.calm() else -.06,Vector2.ONE*hop)
    ui.bold("×%d"%n,Vector2.ZERO,130,50,col,Color("06141b"))
    ui.turn_to(Vector2.ZERO)
    ui.text_at("Liên hoàn" if kills else "Lướt sát",at+Vector2(0,40),20,ui.PAPER)
    ui.groove(Rect2(at+Vector2(-48,57),Vector2(96,6)),left,col)

# --- lessons ------------------------------------------------------------------------
func known(id):return learned & (1<<id)!=0

func card():
    # In a siege the ship lies lower: the card goes between the wall and her masts.
    if r.has("siege") and g.project(g.player.p,0.).y/ui.bounds.y>.67:return Rect2(ui.c.x-306.,ui.bounds.y*.56-46.,612.,92.)
    return Rect2(ui.c.x-306.,ui.bounds.y-ui.sill-(430. if r.units.size()>2 else 350.)-(54. if r.units.size()>4 else 0.),612.,92.)

# What the sea offers right now that the player has not been told yet.
func situation():
    var me=g.player.p
    var head=Vector2.from_angle(g.player.dir)
    if not known(1) and r.loot.any(func(x):return not x.elite and x.p.distance_to(me)<11.):return 1
    if not known(0) and r.time>3. and g.enemies.any(func(e):return threat(e)>0. and e.p.distance_to(me)<14.):return 0
    if not known(10) and r.fork:return 10
    if not known(6) and g.can_salvo():return 6
    for e in g.enemies:
        if e.hp>0 and e.has("foe") and e.p.distance_to(me)<12. and not known(13+g.foes.KINDS.find(e.foe)):return 13+g.foes.KINDS.find(e.foe)
    if r.time<14.:return -1
    for e in g.enemies:
        if e.hp<=0 or e.has("yielded"):continue
        var way=e.p-me
        var away=way.length()
        if not known(4) and g.can_board(e) and away<11.:return 4
        if e.boss or away<.1:continue
        if not known(2) and away<8.5 and away>3. and head.dot(way/away)>.93 and absf(head.dot(Vector2.from_angle(e.dir)))<.7:return 2
    if not known(8) and r.has("stream") and r.stream.p.distance_to(me)<16.:return 8
    if not known(9) and "S" in r.sockets and g.buff("sail_cd"):return 9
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
    var box=card()
    box.position.y+=0. if ui.calm() else (1.-show)*26.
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
    ui.strip_of("scroll",box.grow_individual(8,8,8,8),Color(1,1,1,show))
    var pic=box.position+Vector2(56,46)
    var art=LESSON[lesson][1]
    if art=="crate":
        ui.turn_to(pic,0.,Vector2.ONE*1.7)
        ui.crate_mark(Vector2.ZERO)
        ui.turn_to(Vector2.ZERO)
    elif art=="warning":
        ui.draw_circle(pic,30.,Color(ALERT,show),true,-1,true)
        exclaim(pic,34.)
    elif art=="loop":
        ui.draw_arc(pic,26.,-.4,TAU-1.1,40,Color("2f8f46",show),6.,true)
        ui.draw_colored_polygon(PackedVector2Array([pic+Vector2(26,-22),pic+Vector2(36,-4),pic+Vector2(14,-6)]),Color("2f8f46",show))
    elif lesson>12:ui.draw_texture_rect_region(preload("res://art/fury_foes.png"),Rect2(pic-Vector2.ONE*44,Vector2.ONE*88),Rect2((lesson-13)*128,0,128,128),Color(1,1,1,show))
    else:ui.paint_art(art,pic,76,Color(1,1,1,show))
    paragraph(LESSON[lesson][2],Rect2(box.position+Vector2(114,0),Vector2(box.size.x-154,box.size.y)),24,Color(ui.QUILL,show))

# Wraps to two lines at a readable size.
func paragraph(s,box,size,col):
    s=ui.loc(s)
    var f=ui.font
    var lines=[""]
    var cut=Lang.pieces(s)
    var join=cut[1]
    for word in cut[0]:
        var longer=(lines[-1]+join+word).strip_edges() if join else lines[-1]+word
        if f.get_string_size(longer,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>box.size.x and lines[-1]!="":lines.append(word)
        else:lines[-1]=longer
    if lines.size()>2 and size>19:
        paragraph(s,box,size-1,col)
        return
    if lines.size()==2:
        # Two lines of about the same length: a lone last word looks broken.
        var words=cut[0]
        var least=INF
        for k in range(1,words.size()):
            var a=join.join(words.slice(0,k))
            var b=join.join(words.slice(k))
            var longest=maxf(f.get_string_size(a,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x,f.get_string_size(b,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)
            if longest<least:
                least=longest
                lines=[a,b]
    for i in lines.size():ui.text_at(lines[i],Vector2(box.position.x,box.get_center().y+(i-(lines.size()-1)*.5)*size*1.28),size,col,-1,0 if col.v<.5 else 3)
