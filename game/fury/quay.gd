extends "res://fury/yard.gd"
# Port, voyages, books, settings, pause and results.
# One look everywhere: the sea and the ship on top, one dark shelf below, one raised button.

func _ready():
    super._ready()
    if DisplayServer.has_method("accessibility_should_reduce_animation"):
        system_calm=DisplayServer.call("accessibility_should_reduce_animation")==1

# --- shared pieces -------------------------------------------------------------
func shelf(y):
    deck(y-12.)

func heading(title,note,y,side=""):
    bold(title,Vector2(col_l(),y+22),460 if side else 640,44,PAPER,Color("04141b"),-1)
    if side:text_at(side,Vector2(col_r(),y+26),24,Color("ffd88e"),1,0)
    if note:fit(note,Vector2(col_l(),y+64),648,20,Color("d6c8ab"),-1)

func thread(y):
    # A thin rope instead of a box around each row.
    cord_line(col_l(),col_r(),y,8.,Color(1,1,1,.60))

func tabs(list,keys,active,y):
    var w=(col_r()-col_l())/list.size()
    for i in list.size():
        var box=Rect2(col_l()+w*i,y,w,88)
        var on=i==active
        if on:slip_for(box.grow_individual(-2,-12,-2,-12),list[i])
        bold(list[i],box.get_center(),w-34,22,tab_ink(on))
        buttons.append([box,keys[i]])

# A star of the sea chart: gold when it is earned, an empty socket when not. Pictures: tools/star.py.
func star(p,r,on):paint_art("star" if on else "star_off",p,r*2.2)

func new_dot(p):
    # A drop of red wax.
    stamp("seal",p,27.*(1.+(0. if calm() else .10*sin(g.clock*5.))),Color(1.75,.34,.24))

# A star chest waiting anywhere on the chart.
var gift_at=-9.
var gift_seen=false
func star_gift(story):
    # Looked up once a second: it reads every stage.
    if absf(g.clock-gift_at)>1.:
        gift_at=g.clock
        gift_seen=range(3*Coral.BOOK.SEAS.size()).any(func(i):return story.chests_waiting(i%3,int(i/3))>0)
    return gift_seen

# --- the next thing worth doing --------------------------------------------------
# One answer, always reachable by one tap.
func goal():
    var port=g.dock
    var story=port.coral
    if not story:return {}
    var guns=port.active_guns()
    for i in guns.size():
        if can_raise(guns[i]):
            var k=guns[i]
            return {"art":"gun"+str(k),"text":"Nâng "+Kit.GUN[k]+" lên "+Kit.QUALITY[port.grade[k]+1],"have":port.prints[k],"need":Kit.COST[port.grade[k]],"key":"slot"+str(i if i<2 else i+1),"hot":true}
    if can_refit(port.hull):
        var rank=port.tiers[port.hull]
        return {"hull":port.hull,"rank":rank+1,"text":"Nâng tàu lên bậc "+Kit.ROMAN[rank],"have":port.gold,"need":int(port.price(port.hull)),"key":"shop_fleet","hot":true}
    # A weapon in the hold does nothing. Neither does a new gun nobody has tried.
    if port.kits[port.hull][2]<0 and port.slot_open(2):
        for i in Kit.UNIQUE.size():
            if port.available(2,i):return {"art":"unique"+str(i),"text":"Lắp "+Kit.UNIQUE[i]+" lên tàu","have":1,"need":1,"key":"slot2","hot":true}
    if story.cleared>=Coral.GATE:
        return {"art":"unique14","text":"Phá kỷ lục Biển Vô Tận","have":story.depth,"need":maxi(5,story.depth+1),"key":"shop_voyages","hot":false}
    var last=0
    for i in range(0,Coral.GATE):
        var find=prize_of(i)
        if find.is_empty():continue
        if i<story.cleared:
            last=i+1
            continue
        var left_over=i+1-story.cleared
        find.merge({"text":"Còn %d ải nữa: "%left_over+find.name if left_over>1 else "Qua ải này nhận "+find.name,"have":story.cleared-last,"need":i+1-last,"key":"chart","hot":false})
        return find
    return {}

# What a stage gives for good, as a picture and a name. Plain plans do not count.
func prize_of(stop):
    for h in Kit.OPEN.size():
        if Kit.OPEN[h]==stop+1 and not Kit.GOLDEN.has(h):return {"hull":h,"rank":1,"name":Kit.HULLS[h]}
    var text=Coral.GIFTS[stop].replace(" và Biển Vô Tận","").replace(" và Buồm Sao Mẹ","")
    var art=spoil_art(text)
    if text.begins_with("+") or art[0]=="chest1":return {}
    return {"art":art[0],"name":text}

func goal_bar(aim,box,key,from=-1.):
    if aim.is_empty():return
    var down=press_of(box)
    tile_of("hatch",box)
    var part=clampf(float(from if from>=0. else aim.have)/maxf(1.,aim.need),0.,1.)
    var tone=LEAF if aim.hot else Color("ffd27a")
    if down:board(box,(.12)*6.)
    var line_box=Rect2(box.position+Vector2(100,box.size.y-26),Vector2(box.size.x-190,10))
    groove(line_box,part,tone)
    var pic=box.position+Vector2(50,box.size.y*.5)
    if aim.hot:draw_texture_rect(tex("glow"),Rect2(pic-Vector2.ONE*70,Vector2.ONE*140),false,Color(LEAF,.35+.15*sin(g.clock*4.)))
    if aim.has("hull"):fleet_icon(aim.hull,pic,118,Color.WHITE,aim.rank)
    else:paint_art(aim.art,pic,86)
    fit(aim.text,Vector2(line_box.position.x,box.position.y+33),line_box.size.x,23,Color.WHITE if aim.hot else PAPER,-1)
    var tip=Vector2(box.end.x-42,box.get_center().y)
    if aim.hot:up_mark(tip,1.15)
    elif aim.need>1:text_at("%d/%d"%[mini(aim.have,aim.need),aim.need],tip+Vector2(16,0),20,Color("ffd88e"),1,0)
    buttons.append([box,key])

# --- port ----------------------------------------------------------------------
const Tales=preload("res://fury/tales.gd")
const NAV=["shop_outfit","chart","shop_voyages","shop_depot"]
func nav_open(i):
    # Systems arrive one at a time during the first voyages.
    var story=g.dock.coral
    if not story:return false
    return story.cleared>=[1,1,3,2][i] or i==3 and story.diamonds>0

func nav_icon(i,p):
    match i:
        0:paint_art("anvil",p,62)
        1:draw_texture_rect(painting("ic_chart"),Rect2(p-Vector2(31,31),Vector2(62,62)),false)
        2:draw_texture_rect(painting("ic_voyages"),Rect2(p-Vector2(31,31),Vector2(62,62)),false)
        3:paint_art("chest0",p,64)

# What could be fitted or raised on the ship right now. Shown as one green mark on the door that leads there.
func gear_ready(port):
    if can_raise_arrow() or port.active_guns().any(func(k):return can_raise(k)):return true
    return port.kits[port.hull][2]<0 and port.slot_open(2) and range(Kit.UNIQUE.size()).any(func(i):return port.available(2,i))

# Anything to take in the captain's cabin: a gift, a finished job, a deed to be paid, an empty helm.
func cabin_ready(port):return deeds_ready>0 or port.captain<0 or port.duties.waiting(port.coral.today())>0

# The port: the ship, the purse, one row of doors and one key. The captain keeps the rest in his cabin.
func port_ui(port):
    # A save from before 2027: the plans of the two guns that left come back as gold, and this says so, once.
    if port.refund>0 and not stage.busy():
        stage.play("item",{"art":"coin","name":"+%d vàng"%port.refund,"title":"ĐỔI BẢN VẼ","note":"Hai loại pháo không còn, bản vẽ của chúng đổi thành vàng","col":Color("ffc650")})
        port.refund=0
    if sheet!="":return
    from_cabin=false
    var L=col_l()
    var R=col_r()
    var B=base()
    var h=port.hull
    var story=port.coral
    var first=story and story.cleared==0 and port.voyages==0
    shade(Rect2(0,0,bounds.x,roof+(190 if first else 150)),Color("021420d8" if first else "02142090"),true)
    var a=Vector2(R-20,roof+62)
    round_key(a,38,"settings")
    stamp("wheel",a,60)
    if first:
        # The first screen asks for one thing only.
        cloth(Rect2(c.x-136,roof+36,272,56))
        typeface("PIRATE FURY",Vector2(c.x,roof+62),34,Color("ffe3a8"))
        var y=B-240.
        shelf(y)
        bold("Thuyền Gỗ",Vector2(L,y+14),500,44,PAPER,Color("04141b"),-1)
        fit("Qua ải đầu để nhận Liên thanh",Vector2(L,y+58),648,22,Color("d6c8ab"),-1)
        var go=Rect2(L,y+92,R-L,112)
        var u=fposmod(g.clock*.8,1.) if not calm() else .3
        draw_texture_rect(tex("glow"),go.grow_individual(50+30*u,40+30*u,50+30*u,40+30*u),false,Color(1.,.82,.45,.55*(1.-u)))
        bold("Ra khơi",solid_button(go,"gold","short"),400,46,Color("4a2505"))
        return
    purse(port)
    if not story:
        trial_port(port)
        return
    if story.cleared:
        var b=a-Vector2(96,0)
        round_key(b,38,"shop_cabin")
        draw_texture_rect(painting("cap%d"%maxi(0,port.captain)),Rect2(b-Vector2(27,27),Vector2(54,54)),false)
        if cabin_ready(port):new_dot(b+Vector2(26,-26))
    var y=B-346.
    # On the first voyages the next improvement is spelled out. Later its green mark is enough.
    var aim=goal() if story.cleared<12 else {}
    var told=not aim.is_empty() and aim.hot
    if told:goal_bar(aim,Rect2(L,y-130,R-L,92),"goal")
    shelf(y)
    bold(Kit.HULLS[h],Vector2(L,y+18),420,44,PAPER,Color("04141b"),-1)
    fit("Cấp %d"%port.levels[h]+"  ·  "+"Bậc "+Kit.ROMAN[port.tiers[h]-1],Vector2(L,y+60),430,20,NOTE,-1)
    buttons.append([Rect2(L,y-8,436,90),"shop_roster"])
    if story.cleared:
        var tip=Vector2(L+minf(420.,serif.get_string_size(loc(Kit.HULLS[h]),HORIZONTAL_ALIGNMENT_LEFT,-1,44).x)+24,y+18)
        draw_polyline(PackedVector2Array([tip+Vector2(-5,-10),tip+Vector2(5,0),tip+Vector2(-5,10)]),Color("ffd88e"),4.,true)
        if range(Kit.HULLS.size()).filter(func(i):return port.owned(i)).size()>signs.fleet_seen:new_dot(tip+Vector2(26,0))
    if can_refit(h) and not (told and aim.has("hull")):leaf_button(Rect2(R-196,y-8,196,88),"Nâng tàu","shop_fleet",23)
    var live=range(4).filter(func(i):return nav_open(i))
    var q=(R-L-10.*(live.size()-1))/maxi(1,live.size())
    for k in live.size():
        var i=live[k]
        var box=Rect2(L+k*(q+10),y+92,q,100)
        if press_of(box):board(box,1.)
        nav_icon(i,box.get_center()-Vector2(0,16))
        bold(["Trang bị","Hải đồ","Hải trình","Kho báu"][i],Vector2(box.get_center().x,box.end.y-17),q-12,20,PAPER)
        var mark=Vector2(box.get_center().x+38,box.position.y+16)
        if i==0 and gear_ready(port) and not told:up_mark(mark,.85)
        elif story.cleared<12 and not prefs().seen & (1<<i):new_dot(mark)
        elif i==1 and star_gift(story):new_dot(mark)
        buttons.append([box,NAV[i]])
    var stop=story.selected
    var at=solid_button(Rect2(L,y+206,R-L,108),"gold","short")
    bold("Ra khơi",at-Vector2(0,15),400,38,Color("4a2505"))
    fit("Ải %02d  ·  %s"%[stop+1,Coral.ROUTES[stop][0]],at+Vector2(0,25),560,21,Color("532a06"))

# The free game has no outfit page, so its three slots stay in the port.
func trial_port(port):
    var L=col_l()
    var R=col_r()
    var h=port.hull
    var y=base()-486.
    quiet_button(Rect2(L,y-136,R-L,88),"‹  Về chiến dịch","switch",24)
    shelf(y)
    bold(Kit.HULLS[h],Vector2(L,y+20),420,44,PAPER,Color("04141b"),-1)
    fit(Kit.TRAITS[h],Vector2(L,y+62),430,20,NOTE,-1)
    var w=(R-L-20.)/3.
    for i in 3:slot_card(port,i,Rect2(L+i*(w+10),y+94,w,138))
    for i in 2:
        var box=Rect2(L+i*329,y+242,319,92)
        var on=h==i
        board(box,(.07)*6.,on)
        fleet_icon(i,box.position+Vector2(62,44),116,Color.WHITE)
        bold(Kit.HULLS[i],box.position+Vector2(122,46),186,24,Color("ffd88e") if on else PAPER,Color(0,0,0,0),-1)
        buttons.append([box,"ship"+str(i)])
    quiet_button(Rect2(L,y+346,226,108),"Săn trùm  ·  5–6′","king",23)
    var main=Rect2(L+236,y+346,R-L-236,108)
    var at=solid_button(main,"gold","short")
    bold("Ra khơi",at-Vector2(0,15),380,36,Color("4a2505"))
    fit("Chơi tự do  ·  3 phút",at+Vector2(0,24),380,21,Color("532a06"))

# --- the captain's cabin ----------------------------------------------------------
# Gifts, deeds, the journal and who holds the helm: everything that is not about the next voyage.
var from_cabin=false
const MATES=preload("res://fury/lore.gd").MATES
func cabin_page(port):
    buttons.clear()
    from_cabin=true
    var L=col_l()
    var R=col_r()
    var B=base()
    var y=B-624.
    purse(port)
    shelf(y)
    heading("Thuyền trưởng","",y-6)
    var mate=port.captain
    var rows=[["shop_crew","cap%d"%maxi(0,mate),Kit.CAPTAINS[mate][0] if mate>=0 else "Một người cầm lái cả đội tàu",Kit.CAPTAINS[mate][1] if mate>=0 else "",mate<0],
        ["shop_duty","","Quà và nhiệm vụ","",port.duties.waiting(port.coral.today())>0],
        ["shop_goals","ic_crown","Sổ chiến tích","%d / %d"%[port.goals.done(port),port.goals.DEEDS.size()],deeds_ready>0],
        ["journal","ic_journal","Nhật ký","",false]]
    for i in rows.size():
        var row=rows[i]
        var box=Rect2(L,y+54+i*108,R-L,100)
        if press_of(box):board(box,.6)
        var mid=box.get_center().y
        var pic=Vector2(L+52,mid)
        if row[1]=="":paint_art("chest0",pic,78)
        else:draw_texture_rect(painting(row[1]),Rect2(pic-Vector2.ONE*(42 if i==0 else 35),Vector2.ONE*(84 if i==0 else 70)),false)
        bold(row[2],Vector2(L+118,mid),300 if row[3] else 440,28,PAPER,Color(0,0,0,0),-1)
        if row[3]:fit(row[3],Vector2(R-40,mid),200,20,Color("ffd88e"),1)
        var tip=Vector2(R-14,mid)
        draw_polyline(PackedVector2Array([tip+Vector2(-5,-11),tip+Vector2(6,0),tip+Vector2(-5,11)]),Color("ffd88e"),4.,true)
        if row[4]:new_dot(pic+Vector2(36,-32))
        if i<3:thread(box.end.y+4)
        buttons.append([box,row[0]])
    chevron(Rect2(L,B-122.,92,92))

func slot_card(port,i,box):
    var item=port.kits[port.hull][i]
    var down=press_of(box)
    var rank=port.grade[item] if i<2 else 0
    var col=TIERCOL[rank] if i<2 else Color("5fe0cf")
    board(box,1. if down else .8)
    var mid=box.get_center()+Vector2(0,2 if down else 0)
    draw_texture_rect(tex("glow"),Rect2(mid-Vector2(80,84),Vector2(160,150)),false,Color(col,.30))
    if i<2:paint_art("gun"+str(item),mid+Vector2(0,1),96)
    elif item>=0:paint_art("unique"+str(item),mid-Vector2(0,6),100)
    elif g.dock.available(2,0) or g.dock.coral and range(Kit.UNIQUE.size()).any(func(k):return g.dock.available(2,k)):
        turn_to(mid-Vector2(0,6),0.,Vector2.ONE*1.5)
        gun_mark(Vector2.ZERO,-1,true)
        turn_to(Vector2.ZERO)
    else:paint_art("lock",mid-Vector2(0,6),56,Color(.8,.86,.88))
    text_at(["Mạn trái","Mạn phải","Độc nhất"][i],box.position+Vector2(20,19),18,Color("d6c8ab"),-1,3)
    fit((Kit.UNIQUE[item] if i==2 else Kit.GUN[item]) if item>=0 else ("Trống" if range(Kit.UNIQUE.size()).any(func(k):return g.dock.available(2,k)) else "Qua ải 3"),Vector2(mid.x,box.end.y-19),box.size.x-18,20,PAPER)
    if i<2:
        for k in rank:gem_dot(Vector2(box.end.x-(42 if can_raise(item) else 18)-19*k,box.position.y+18),7.,TIERCOL[rank].lightened(.3))
        if can_raise(item):up_mark(Vector2(box.end.x-16,box.position.y+16),.9)
    buttons.append([box,"slot"+str(i)])



# --- the fleet -------------------------------------------------------------------
func roster(port):
    buttons.clear()
    var L=col_l()
    var B=base()
    var w=162.
    var lines=ceili(Kit.HULLS.size()/4.)
    var tall=minf(138.,(B-roof-300.)/lines)
    var y=B-(lines*tall+188.)
    purse(port)
    shelf(y)
    var count=0
    for i in Kit.HULLS.size():count+=int(port.owned(i))
    heading("Đội tàu","",y-6,"%d / %d tàu"%[count,Kit.HULLS.size()])
    if count!=signs.fleet_seen:
        signs.fleet_seen=count
        signs.save()
    var show_up=clampf(enter*1.6,0.,1.)
    for i in Kit.HULLS.size():
        var box=Rect2(L+(i%4)*w,y+48+int(i/4)*tall,w,tall)
        var mid=box.get_center()
        var own=port.owned(i)
        var here=i==port.hull
        var rank=roster_rank if roster_rank else (port.tiers[i] if own else 1)
        if here or press_of(box):board(box.grow_individual(-3,0,-3,5),.48,here)
        # A pool of water under each hull.
        draw_texture_rect(tex("glow"),Rect2(mid-Vector2(88,30),Vector2(176,60)),false,Color(.25,.82,.88,.50 if own else .16))
        var rise=10.*(1.-smoothstep(0.,1.,clampf(show_up*1.8-i*.04,0.,1.)))
        fleet_icon(i,mid-Vector2(0,(26 if rank<3 else 23)-rise),224 if rank<3 else 154,Color.WHITE if own or roster_rank else Color(.30,.44,.52),rank)
        fit(Kit.HULLS[i],mid+Vector2(0,35),w-10,20,Color("ffd88e") if here else (PAPER if own else Color("b3a283")))
        var note="Bậc "+Kit.ROMAN[rank-1]
        if roster_rank:note="%.0f m  ·  %d ô"%[Kit.meters(i,rank),Kit.slot_count(i,rank)]
        elif not own and Kit.PREMIUM.has(i):note=str(Kit.PREMIUM[i])
        elif not own and port.on_sale(i):note=coins_text(Kit.GOLDEN[i])
        elif not own:note="Ải %d"%Kit.OPEN[i] if Kit.OPEN[i]>0 else "Chiến tích"
        text_at(note,mid+Vector2(0,56),18,Color("ffd88e") if here else Color("b3a283"),0,0)
        # A small gem marks the ships that only diamonds buy.
        if Kit.PREMIUM.has(i):paint_art("gem",box.position+Vector2(26,24) if own or roster_rank else mid+Vector2(-34,55),22)
        # So does a coin the ones that gold buys, once they are for sale.
        elif not own and port.on_sale(i):paint_art("coin",box.position+Vector2(26,24) if roster_rank else mid+Vector2(-40,55),24)
        if own and can_refit(i) and not roster_rank:up_mark(box.position+Vector2(w-24,22),.8)
        buttons.append([box,"shop_view"+str(i)])
    var foot=y+lines*tall+66.
    chevron(Rect2(L,foot,92,92))
    for j in 6:
        var box=Rect2(L+104+(j*88+16 if j else 0),foot+2,88 if j else 104,88)
        var on=j==roster_rank
        if on:slip_for(box.grow_individual(2,-10,2,-10),"Hiện tại" if j==0 else Kit.ROMAN[j-1])
        bold("Hiện tại" if j==0 else Kit.ROMAN[j-1],box.get_center(),84,19 if j==0 else 24,tab_ink(on))
        buttons.append([box,"shop_compare"+str(j)])

# --- book of deeds: feats, prize ships, bosses ---------------------------------
var deeds_ready=0
const BOOK_KEYS=["shop_goals","feats","shop_records","shop_crowns"]
func book(page_id,note):
    buttons.clear()
    purse(g.dock)
    # As tall as the page of achievements, so the leaves stay under the finger.
    var y=base()-900.
    shelf(y)
    heading("Sổ chiến tích",note,y)
    tabs(["Thành tựu","Chiến công","Tàu thưởng","Trùm biển"],BOOK_KEYS,page_id,y+82)
    if deeds_ready and page_id:new_dot(Vector2(col_l()+146,y+96))
    chevron(Rect2(col_l(),base()-122,92,92))
    return y+184.

func feats_book(story):
    var y=book(1,"")
    var L=col_l()
    for i in 3:
        var row=y+i*170.
        var done=story.owns(i+3)
        var art=Vector2(L+58,row+60)
        draw_texture_rect(tex("glow"),Rect2(art-Vector2.ONE*78,Vector2.ONE*156),false,Color("ffc650" if done else "5fe0cf",.42 if done else .20))
        paint_art("unique"+str(i+3),art,112,Color.WHITE if done else Color(.62,.70,.74))
        bold(Coral.FEATS[i],Vector2(L+136,row+26),410,26,PAPER,Color(0,0,0,0),-1)
        text_at("%d/%d"%[story.feats[i],Coral.GOALS[i]],Vector2(col_r(),row+26),22,Color("ffd88e"),1,0)
        var bar=Rect2(L+136,row+52,512,14)
        var part=float(story.feats[i])/Coral.GOALS[i]*smoothstep(0.,1.,enter)
        groove(bar.grow_individual(-6,-3,-6,-3),part,Color("ffd27a") if done else LEAF)
        text_at(("Đã mở" if done else "Phần thưởng")+"  ·  "+Coral.REWARDS[i],Vector2(L+136,row+92),20,Color("ffd88e") if done else Color("d6c8ab"),-1,0)
        if i<2:thread(row+144)

func records_book(port):
    var y=book(2,"")
    var L=col_l()
    for i in 4:
        var h=[6,12,14,18][i]
        var box=Rect2(L,y+i*138,col_r()-L,96)
        var own=port.owned(h)
        if press_of(box):board(box,(.08)*6.)
        fleet_icon(h,box.position+Vector2(72,42),164,Color.WHITE if own else Color(.62,.72,.78),3)
        bold(Kit.HULLS[h],box.position+Vector2(158,30),340,26,Color("ffd88e") if own else PAPER,Color(0,0,0,0),-1)
        fit("Đã có trong đội tàu" if own else port.requirement(h),box.position+Vector2(158,64),390,20,Color("d6c8ab"),-1)
        if own:tick_mark(Vector2(box.end.x-30,box.get_center().y))
        else:text_at("Xem  ›",Vector2(box.end.x-4,box.get_center().y),20,Color("ffd88e"),1,0)
        if i<3:thread(box.end.y+21)
        buttons.append([box,"shop_view"+str(h)])

func crowns_book(port):
    var story=port.coral
    var y=book(3,"Mỗi tàu hạ trùm lần đầu: 5 kim cương, 8 bản vẽ")
    # Five in a row; six once there are more than fifteen of them.
    var cols=5 if Coral.MEETING.size()<=15 else 6
    var w=648./cols
    # In the order they are met. Who waits half way through a sea carries no prize of his own.
    var order=Coral.MEETING
    for k in order.size():
        var i=order[k]
        var box=Rect2(col_l()+(k%cols)*w,y+int(k/cols)*(197 if order.size()>10 else 230),w,190)
        var mid=box.get_center()
        var met=story.cleared>=Coral.lair(i)
        var down=story.cleared>Coral.lair(i)
        var prize=Coral.medal_of(i)>=0
        var mine=bool(story.medals[Coral.medal_of(i)] & story.crown(i,port.hull)) if prize else down
        if press_of(box):board(box,(.08)*6.)
        draw_texture_rect(tex("glow"),Rect2(mid-Vector2(78,100),Vector2(156,156)),false,Color("ffc650" if mine else "3b8fa0",.35 if met else .12))
        var portrait=painting("boss%d"%i)
        if portrait:
            var frame=Rect2(mid-Vector2(minf(56.,w*.5-6.),94),Vector2(minf(112.,w-12.),118))
            draw_rect(frame.grow(3),Color("ffd27a") if mine else Color("5b4026"))
            fill_with(self,portrait,frame,Color.WHITE if met else Color(.10,.18,.23),.35)
        else:fleet_icon(KING+i,mid-Vector2(0,26),160,Color.WHITE if met else Color(.10,.20,.26))
        var title=loc(Coral.BOOK.BOSSES[i])
        # A long compound name may break after its hyphen.
        if title.length()>12:title=title.replace("-","- ")
        fit(title if met else "Ải %d"%(Coral.lair(i)+1),mid+Vector2(0,50),w-8,19,PAPER if met else Color("b3a283"))
        if mine:text_at("Đã hạ",mid+Vector2(0,84),18,Color("ffd88e"),0,0)
        elif met and prize:
            paint_art("gem",mid+Vector2(-18,84),26)
            text_at("+5",mid+Vector2(2,84),20,PAPER,-1,0)
        buttons.append([box,"shop_boss"+str(i)])
    fit("Đang tính cho "+Kit.HULLS[port.hull],Vector2(col_l()+112,base()-76),520,21,Color("d6c8ab"),-1)

func tick_mark(p):
    stamp("seal",p,44,Color("3f9a3c"))
    draw_polyline(PackedVector2Array([p+Vector2(-8,0),p+Vector2(-2,6),p+Vector2(8,-6)]),Color.WHITE,4.,true)

# --- voyages ---------------------------------------------------------------------
# Each voyage is a window onto its own sea.
func vista(box,zone,open=true,view=""):
    var sky=SKIES[zone].map(func(q):return Color(q))
    var dim=1. if open else .42
    var top=(sky[0] as Color).darkened(.12)*Color(dim,dim,dim,1)
    var low=(sky[1] as Color)*Color(dim,dim,dim,1)
    var sea=(sky[3] as Color)*Color(dim,dim,dim,1)
    var line_y=box.size.y*.60
    var scene=painting(view if view!="" else "sea%d"%zone)
    if scene:
        # The painted sea, cut around its horizon.
        var full=scene.get_size()
        var share=box.size.y/box.size.x*full.x/full.y
        var pts=PackedVector2Array()
        var uvs=PackedVector2Array()
        # Corners cut like a board's, a brass edge and a nail in each.
        var mid=[box.position+Vector2(14,14),Vector2(box.end.x-14,box.position.y+14),box.end-Vector2(14,14),Vector2(box.position.x+14,box.end.y-14)]
        for k in 4:
            for i in 2:
                var p=mid[k]+Vector2.from_angle(PI+PI*.5*k+PI*.5*i)*14.
                pts.append(p)
                uvs.append(Vector2((p.x-box.position.x)/box.size.x,(.60 if view=="" else .46)+((p.y-box.position.y)/box.size.y-.55)*share))
        draw_colored_polygon(pts,Color(dim,dim,dim),uvs,scene)
        draw_polygon(PackedVector2Array([box.position+Vector2(130,0),Vector2(box.end.x-14,box.position.y),box.position+Vector2(box.size.x,14),box.end-Vector2(0,14),box.end-Vector2(14,0),Vector2(box.position.x+130,box.end.y)]),
            PackedColorArray([Color(.0,.08,.13,0.),Color(.0,.08,.13,.80),Color(.0,.08,.13,.80),Color(.0,.08,.13,.80),Color(.0,.08,.13,.80),Color(.0,.08,.13,0.)]))
        pts.append(pts[0])
        draw_polyline(pts,Color("c9924a") if open else Color("6b4a2a"),3.,true)
        for q in mid:stamp("nail",q,13,Color.WHITE if open else Color(.6,.6,.62))
        if press_of(box):board(box,(.14)*6.)
        return
    soft_box(box,22,top,low)
    draw_circle(box.position+Vector2(94,line_y-22),40,Color(sky[2],.9*dim),true,-1,true)
    var t=0. if calm() else g.clock
    for k in 2:
        var pts=PackedVector2Array()
        var floor_y=box.end.y
        for i in 25:
            var x=box.size.x*i/24.
            var inset=0.
            pts.append(box.position+Vector2(x,line_y+k*20.+3.5*sin(x*.03+t*(1.1-k*.5)+k*2.)+inset))
        # Round the lower corners like the frame.
        for i in 7:pts.append(Vector2(box.end.x-22,floor_y-22)+Vector2.from_angle(PI*.5*i/6.)*22.)
        for i in 7:pts.append(Vector2(box.position.x+22,floor_y-22)+Vector2.from_angle(PI*.5+PI*.5*i/6.)*22.)
        draw_colored_polygon(pts,sea.lerp(low,.22-.22*k))
    if press_of(box):board(box,(.14)*6.)

# What a strip gives up at its right end to another key.
func side_key(_key):return 0.
# A ship of -2 leaves the picture to speak for itself.
func strip(box,zone,title,note,tail,key,open=true,ship=-1,rank=1,view=""):
    vista(box,zone,open,view)
    if view!="":
        # Walls are busy: dark water under the words.
        draw_rect(box.grow_individual(-130,-6,-250,-6),Color(.01,.05,.09,.46))
        shade(Rect2(box.end.x-250,box.position.y,170,box.size.y),Color(.01,.05,.09,.46))
    var mid=box.get_center().y
    if ship>=0:
        var t=0. if calm() else g.clock
        turn_to(Vector2(box.position.x+94,mid+2+2.5*sin(t*1.3+zone)),.035*sin(t*1.1+zone))
        fleet_icon(ship,Vector2.ZERO,206,Color.WHITE if open else Color(.16,.24,.30),rank)
        turn_to(Vector2.ZERO)
    elif ship!=-2:paint_art("lock",Vector2(box.position.x+92,mid),64)
    # Words need dark water behind them, also on ice and lava.
    var dusk=Color(.01,.05,.09,.58)
    var a=box.position.x+130
    var b=box.position.x+230
    draw_polygon(PackedVector2Array([Vector2(a,box.position.y),Vector2(b,box.position.y),Vector2(b,box.end.y),Vector2(a,box.end.y)]),PackedColorArray([Color(dusk,0.),dusk,dusk,Color(dusk,0.)]))
    draw_polygon(PackedVector2Array([Vector2(b,box.position.y),Vector2(box.end.x-40,box.position.y),Vector2(box.end.x-40,box.end.y),Vector2(b,box.end.y)]),PackedColorArray([dusk,Color(dusk,0.),Color(dusk,0.),dusk]))
    # One line for what it is, one for where the captain stands.
    var up=14. if tail=="" else 0.
    bold(title,Vector2(box.position.x+188,mid-26+up*.5),box.size.x-206,29,PAPER,Color(.02,.07,.10,.9),-1)
    text_at(note,Vector2(box.position.x+188,mid+8+up),20,PAPER,-1,4) if font.get_string_size(loc(note),HORIZONTAL_ALIGNMENT_LEFT,-1,20).x<box.size.x-206-side_key(key) else fit(note,Vector2(box.position.x+188,mid+8+up),box.size.x-206-side_key(key),20,PAPER,-1)
    if tail:text_at(tail,Vector2(box.position.x+188,mid+36),20,Color("ffe08a"),-1,4)
    if open:
        var tip=Vector2(box.end.x-30,mid)
        draw_polyline(PackedVector2Array([tip+Vector2(-6,-13),tip+Vector2(6,0),tip+Vector2(-6,13)]),PAPER,5.,true)
        buttons.append([box,key])

# Drawn by warroom.gd: the royal hunt and the fortresses.
func campaigns(_port,_box,_step):pass

func voyages(port):
    buttons.clear()
    var story=port.coral
    var late=story.cleared>=Coral.GATE
    var L=col_l()
    var B=base()
    var tall=108.
    var y=B-(6*(tall+12)+196.)
    purse(port)
    shelf(y)
    heading("Hải trình","",y-6)
    var w=col_r()-L
    var day=story.today()
    var row=y+46.
    strip(Rect2(L,row,w,tall),int(day)%8,"Thử thách ngày","%s  ·  %s và %s"%[Kit.HULLS[day%20],Kit.GUN[day%4],Kit.GUN[(day+1)%4]],"","shop_day",true,int(day)%20,3)
    row+=tall+12
    strip(Rect2(L,row,w,tall),7,"Biển Vô Tận","Kỷ lục %d tầng"%story.depth if late else "Hạ Leviathan để mở","","shop_deep",late,27 if late else -1)
    row+=tall+12
    strip(Rect2(L,row,w,tall),4,"Truy nã","Còn %d trong 3 lệnh hôm nay"%range(3).filter(func(i):return port.cycle.allowed(i)).size() if late else "Hạ Leviathan để mở","","shop_orders",late,8 if late else -1,5)
    row+=tall+12
    campaigns(port,Rect2(L,row,w,tall),tall+12)
    var foot=B-122.
    chevron(Rect2(L,foot,92,92))
    quiet_button(Rect2(L+104,foot,w-104,92),"Chơi tự do, không cần mở khóa","switch",22)

# --- wanted board ------------------------------------------------------------------
func orders(port):
    buttons.clear()
    var cycle=port.cycle
    var L=col_l()
    var R=col_r()
    var B=base()
    var y=B-580.
    purse(port)
    shelf(y)
    heading("Truy nã","",y-6)
    for i in 3:
        var box=Rect2(L+i*220,y+48,208,232)
        var open=cycle.allowed(i)
        var gun=cycle.gun(i)
        var lean=[-.018,.010,.022][i]
        turn_to(box.get_center(),lean,Vector2.ONE*(.97 if press_of(box) else 1.))
        var sheet_box=Rect2(-box.size*.5,box.size)
        draw_style_box(flat(Color(0,0,0,.35),8),Rect2(sheet_box.position+Vector2(4,6),sheet_box.size))
        draw_texture_rect(painting("parchment") if painting("parchment") else tex("parchment"),sheet_box,false,Color.WHITE if open else Color(.52,.50,.46))
        var rim=PackedVector2Array([sheet_box.position,Vector2(sheet_box.end.x,sheet_box.position.y),sheet_box.end,Vector2(sheet_box.position.x,sheet_box.end.y),sheet_box.position])
        draw_polyline(rim,Color("a07c46") if open else Color("5c4a2e"),2.,true)
        draw_circle(Vector2(0,sheet_box.position.y+10),6,Color("5b2a12"),true,-1,true)
        draw_circle(Vector2(-1,sheet_box.position.y+8),4,Color("e08a4a"),true,-1,true)
        var ink=Color("3a1f0c")
        bold(cycle.GOALS[i],Vector2(0,-78),190,25,ink)
        fit(cycle.LAWS[i],Vector2(0,-46),190,18,Color("7a2a14"))
        paint_art("gun"+str(gun),Vector2(-34,18),104,Color.WHITE if open else Color(.6,.6,.6))
        paint_art("scroll",Vector2(48,4),62)
        bold("+24",Vector2(48,42),80,24,ink)
        if open:bold("Đi săn",Vector2(0,90),180,23,Color("8a2a12"))
        else:
            turn_to(box.get_center()+Vector2(0,84),-.13)
            strip_of("ribbon",Rect2(-90,-20,180,40),Color(3.2,.62,.42))
            bold("Đã nhận",Vector2.ZERO,140,22,Color("ffe9d2"))
        turn_to(Vector2.ZERO)
        if open:buttons.append([box,"shop_order"+str(i)])
    # Shards wake the fitted unique weapon.
    var id=port.kits[port.hull][2]
    var awake=id>=0 and cycle.awoken & (1<<id)
    var row=y+304.
    if id>=0:paint_art("unique"+str(id),Vector2(L+50,row+44),92)
    else:paint_art("lock",Vector2(L+50,row+44),56)
    fit(Kit.UNIQUE[id] if id>=0 else "Lắp vũ khí độc nhất I",Vector2(L+110,row+26),300,23,PAPER,-1)
    fit("Đã thức tỉnh" if awake else "Thức tỉnh: nhặt kiện thêm khiên",Vector2(L+110,row+58),320,19,Color("ffd88e") if awake else Color("d6c8ab"),-1)
    if id>=0 and not awake:
        for k in 3:
            var at=Vector2(L+452+k*34,row+44)
            paint_art("shard",at,42,Color.WHITE if k<cycle.shards else Color(.16,.25,.30))
        var act=Rect2(R-100,row,100,88)
        if cycle.shards>=3:leaf_button(act,"Mở","shop_awaken",24)
        else:text_at("%d/3"%cycle.shards,act.get_center(),22,Color("d6c8ab"),0,0)
    elif awake:tick_mark(Vector2(R-30,row+44))
    fit("Mảnh thức tỉnh  ·  Săn vua, pháo đài và đại hải chiến",Vector2(L,row+118),R-L,20,Color("d6c8ab"),-1)
    var foot=B-122.
    chevron(Rect2(L,foot,92,92))

# --- journal -------------------------------------------------------------------------
func logbook(rows):
    buttons.clear()
    var L=col_l()
    var R=col_r()
    var B=base()
    if g.dock.coral:purse(g.dock)
    var foot=B-122.
    if not rows:
        var y=B-330.
        shelf(y)
        heading("Nhật ký","",y)
        fit("Chuyến đi đầu tiên sẽ được ghi lại ở đây.",Vector2(L,y+76),640,22,Color("d6c8ab"),-1)
        chevron(Rect2(L,foot,92,92))
        bold("Ra khơi",solid_button(Rect2(L+104,foot,R-L-104,92),"gold","short"),500,32,Color("4a2505"))
        return
    page=clampi(page,0,rows.size()-1)
    var entry=rows[rows.size()-1-page]
    var y=B-566.
    shelf(y)
    var col=[Color("ff9b86"),Color("ffe08a"),Color("d6c8ab")][entry.result]
    bold(["Tàu đã chìm","Khải hoàn","Bỏ chuyến"][entry.result],Vector2(L,y+18),480,44,col,Color("04141b"),-1)
    fit(entry.stamp+"  ·  "+Kit.HULLS[entry.hull],Vector2(L,y+62),480,21,Color("d6c8ab"),-1)
    fleet_icon(entry.hull,Vector2(R-84,y+30),210,Color.WHITE,3)
    fit(entry.kit.replace("  /  ","  ·  "),Vector2(L,y+96),640,20,PAPER,-1)
    thread(y+124)
    var names=["Thời gian","Tàu hạ","Kiện đồ","Cú húc","Hạ một hơi","Kỹ năng"]
    var values=[time_label(entry.duration),entry.kills,entry.boxes,entry.get("rams",0),entry.get("streak",0),entry.salvos]
    for i in 6:
        var at=Vector2(c.x+(i%3-1)*216,y+162+int(i/3)*88)
        bold(str(values[i]),at,200,32,PAPER)
        text_at(names[i],at+Vector2(0,34),18,Color("b3a283"),0,0)
    thread(y+322)
    fit("Mang về  ·  "+entry.reward,Vector2(L,y+352),640,21,Color("ffd88e"),-1)
    # Ten knots on a rope, newest on the right.
    var n=rows.size()
    var span=(n-1)*26.
    for i in n:
        var at=Vector2(L+236-span*.5+(span*i/maxi(1,n-1) if n>1 else 0.),foot+46)
        var row=rows[i]
        var on=i==n-1-page
        if i:cord_line(at.x-22.,at.x-4.,at.y,6.)
        stamp("seal",at,34. if on else 21.,[Color("d8301c"),Color("3f9a4a"),Color("9a8a68")][row.result])
    chevron(Rect2(L,foot,92,92))
    if page+1<n:quiet_button(Rect2(R-268,foot,130,92),"Cũ hơn","older",21)
    if page>0:quiet_button(Rect2(R-130,foot,130,92),"Mới hơn","newer",21)

# --- settings ------------------------------------------------------------------------
var sliding=-1
var slide_key=""
const DETAILS=["Tự động","Cao","Vừa","Thấp"]
func slider(y,label,value,key):
    var L=col_l()
    var track=Rect2(L+196,y+39,372,10)
    text_at(label,Vector2(L,y+44),23,PAPER,-1,0)
    var x=track.position.x+track.size.x*value/100.
    groove(track,value/100.,Color("ffd27a"))
    var hold=sliding>=0 and slide_key==key
    stamp("wheel",Vector2(x,y+44),64 if hold else 54)
    text_at(str(value) if value else "Tắt",Vector2(col_r(),y+44),22,Color("ffd88e"),1,0)
    buttons.append([Rect2(track.position.x-26,y,track.size.x+52,88),key])

func toggle(box,label,on,key):
    fit(label,Vector2(box.position.x,box.get_center().y),box.size.x-96,23,PAPER,-1)
    var pill=Rect2(box.end.x-78,box.get_center().y-21,78,42)
    draw_style_box(flat(Color("7a5230"),21),pill)
    draw_style_box(flat(Color("5fb545") if on else Color("1a110b"),18),pill.grow(-3))
    stamp("knob",Vector2(pill.end.x-20 if on else pill.position.x+20,pill.get_center().y),44)
    buttons.append([box,key])

func picker(y,label,list,active,key):
    var L=col_l()
    text_at(label,Vector2(L,y+44),23,PAPER,-1,0)
    var w=(col_r()-L-170.)/list.size()
    board(Rect2(L+170,y+12,w*list.size(),64),(.07)*6.)
    for i in list.size():
        var box=Rect2(L+170+w*i,y,w,88)
        var on=i==active
        if on:slip_for(box.grow_individual(-1,-12,-1,-12),list[i])
        bold(list[i],box.get_center(),w-34,21,tab_ink(on))
        buttons.append([box,key+str(i)])

# Who made the music and the recordings. The licences ask for it to be readable in the game.
var credits_open=false
var credits_frame=0
func credits_page():
    var L=col_l()
    var R=col_r()
    var B=base()
    var y=B-900.
    shelf(y)
    heading("Ghi công","",y-6)
    y+=92.
    for row in [["NHẠC",""],["Three Sheets to the Wind  ·  The Great Sea","Scott Buckley  ·  CC BY 4.0  ·  scottbuckley.com.au"],
            ["Lost Frontier  ·  Devastation and Revenge  ·  Five Armies",""],["Volatile Reaction  ·  Black Vortex","Kevin MacLeod  ·  CC BY 4.0  ·  incompetech.com"],
            ["Blackmoor Tides  ·  Blackmoor Colossus","Matthew Pablo  ·  CC BY 3.0  ·  matthewpablo.com"],
            ["Merchants and Sea Salt","NBJDLukasAbsolute  ·  CC0  ·  opengameart.org"],["Victory Fanfare Short","cynicmusic  ·  CC0  ·  opengameart.org"],
            ["Medieval: Defeat Theme","RandomMind  ·  CC0  ·  opengameart.org"],
            ["ÂM THANH",""],["Bản thu từ freesound.org","Giấy phép CC0, danh sách trong tệp SOUND-CREDITS"],
            ["Nhạc và âm thanh đã được cắt và chỉnh âm lượng cho game.",""]]:
        if row[0]==row[0].to_upper():
            text_at(row[0],Vector2(L,y+6),19,Color("ffd88e"),-1,0)
            y+=40.
            continue
        fit(row[0],Vector2(L,y),R-L,21,PAPER,-1)
        if row[1]:fit(row[1],Vector2(L,y+26),R-L,18,Color("b3a283"),-1)
        y+=72. if row[1] else 30.
    chevron(Rect2(L,B-122.,92,92),"set_credits")

# Real money, and the free gems of the day. Every row is one thing with its price on the right.
# Words in lines no wider than w. Returns how many lines it took.
func story_lines(s,p,w,size,col,gap):
    if signs.big:size=roundi(size*1.1)
    var line=""
    var n=0
    var cut=Lang.pieces(loc(s))
    for word in cut[0]:
        var longer=line+cut[1]+word if line else word
        if line and font.get_string_size(longer,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>w:
            text_at(line,p+Vector2(0,gap*n),size,col,-1,0)
            n+=1
            longer=word
        line=longer
    text_at(line,p+Vector2(0,gap*n),size,col,-1,0)
    return n+1

# The captain's table: twelve faces, the one at the helm in the light. Below them the one you are looking at speaks for himself.
var face_on=-1
func crew_page(port):
    var L=col_l()
    var R=col_r()
    var B=base()
    purse(port)
    var y=B-900.
    shelf(y)
    heading("Thuyền trưởng","",y-6,"%d / %d"%[port.goals.value(port,"crew"),Kit.CAPTAINS.size()])
    var on=face_on if face_on>=0 else maxi(0,port.captain)
    y+=56.
    var w=(R-L)/6.
    for i in Kit.CAPTAINS.size():
        var box=Rect2(L+w*(i%6),y+132.*int(i/6),w,128)
        var have=port.has_captain(i)
        if i==on or press_of(box):board(box.grow(-2),.6,i==on)
        var mid=box.position+Vector2(w*.5,43)
        draw_texture_rect(painting("cap%d"%i),Rect2(mid-Vector2.ONE*40,Vector2.ONE*80),false,Color.WHITE if have else Color(.52,.56,.60))
        if i==port.captain:draw_texture_rect(painting("ic_check"),Rect2(mid+Vector2(16,14),Vector2(30,30)),false)
        elif not have:paint_art("gem",mid+Vector2(30,30),28)
        fit(Kit.CAPTAINS[i][0],box.position+Vector2(w*.5,106),w-8,18,PAPER if i==on else Color("d6c8ab"))
        buttons.append([box,"shop_face%d"%i])
    y+=276.
    board(Rect2(L,y,R-L,366),.5)
    draw_texture_rect(painting("cap%d"%on),Rect2(L+14,y+14,190,190),false)
    bold(Kit.CAPTAINS[on][0],Vector2(L+222,y+38),R-L-240,36,PAPER,Color("04141b"),-1)
    story_lines(Kit.CAPTAINS[on][1],Vector2(L+222,y+84),R-L-240,23,Color("ffd88e"),31)
    thread(y+218)
    story_lines(MATES[on],Vector2(L+18,y+246),R-L-36,21,Color("eadfc6"),30)
    var act=Rect2(L+104,B-122,R-L-104,92)
    if on==port.captain:text_at("Đang cầm lái",act.get_center(),24,Color("ffd88e"),0,0)
    elif port.has_captain(on):quiet_button(act,"Cầm lái","shop_mate%d"%on,28)
    else:
        var fee=Kit.CAPTAIN_FEE[on]
        var mid=solid_button(act,"gold","shop_mate%d"%on)
        if hire_for==100+on and g.clock-hire_at<3.:bold("Chạm lần nữa",mid,360,30,Color("4a2505"))
        else:
            paint_art("gem",mid-Vector2(34,0),46)
            bold(str(fee),mid+Vector2(-2,0),160,34,Color("4a2505") if port.coral.diamonds>=fee else Color("a3200f"),Color(0,0,0,0),-1)
    chevron(Rect2(L,B-122.,92,92))

# The wardrobe: sails, flags, wakes and prow ornaments. A tap tries one on the ship outside, one raised key buys or wears it.
func wear_page(port):
    var story=port.coral
    var L=col_l()
    var R=col_r()
    var y=base()-624.
    var kind=wear_tab
    var pick=picks[kind]
    var own=port.has_trim(kind,pick)
    var rule=Trim.rule(kind,pick)
    header("NGOẠI TRANG","",port)
    shelf(y)
    bold(Trim.name_of(kind,pick),Vector2(L,y+14),R-L,42,PAPER,Color("04141b"),-1)
    tabs(Trim.KINDS,["shop_wear0","shop_wear1","shop_wear2","shop_wear3"],kind,y+50)
    var many=6 if Trim.SHELF[kind].size()>10 else 5
    var w=648./many
    for k in Trim.SHELF[kind].size():
        var id=Trim.SHELF[kind][k]
        var box=Rect2(L+w*(k%many),y+150+168*int(k/many),w,164)
        var mid=box.get_center()-Vector2(0,4)
        var on=id==pick
        var mine=port.has_trim(kind,id)
        if on or press_of(box):board(box.grow(-3),(.10)*6.,on)
        turn_to(mid-Vector2(0,30),0.,Vector2.ONE*popped("s"+str(id)))
        trim_art(kind,id,Vector2.ZERO,(104 if on else 94)*(1. if many<6 else .9))
        turn_to(Vector2.ZERO)
        # The shelf already says what kind it is.
        fit(short_name(kind,id),mid+Vector2(0,34),w-8,20,PAPER)
        if id==port.get(Kit.WORN[kind]):text_at("Đang dùng",mid+Vector2(0,62),18,Color("ffd88e"),0,0)
        elif mine:text_at("Đã có",mid+Vector2(0,62),18,LEAF.lightened(.2),0,0)
        elif Trim.rule(kind,id):paint_art("lock",mid+Vector2(0,61),34)
        else:
            var art=Trim.currency(kind,id)
            price_tag(mid+Vector2(-6 if art=="coin" else 4,62),art,Trim.price(kind,id),port.trim_short(kind,id)==0)
        buttons.append([box,"shop_try%d"%id])
    var foot=base()-122.
    chevron(Rect2(L,foot,92,92))
    var act=Rect2(L+104,foot,544,92)
    if pick==port.get(Kit.WORN[kind]):fit("Đang dùng trên tàu",act.get_center(),500,23,Color("d3e2e2"))
    elif own:bold("Dùng món này",solid_button(act,"gold","shop_hoist"),500,30,Color("4a2505"))
    elif rule:
        var have=mini(port.trim_count(kind,pick),rule[2])
        fit(rule[0],act.get_center()-Vector2(0,16 if rule[2]>1 else 0),520,23,Color("ffd88e"))
        if rule[2]>1:text_at("%d / %d"%[have,rule[2]],act.get_center()+Vector2(0,20),21,Color("d6c8ab"),0,0)
    elif hire_for==wear_ask() and g.clock-hire_at<3.:bold("Chạm lần nữa để mua",solid_button(act,"green","shop_hoist"),500,30,Color.WHITE,Color("173c12"))
    else:
        var art=Trim.currency(kind,pick)
        buy_button(act,art,Trim.price(kind,pick),port.gold if art=="coin" else story.diamonds,"shop_hoist")

# The kind is on the tab above, so the tile keeps the rest of the name.
func short_name(kind,id):
    if id==0:return "Gốc"
    var word=loc(Trim.name_of(kind,id))
    for extra in ["Buồm ","Cờ ","Sóng "," sails"," sail"," Sail"," Flag"," Wake"]:word=word.trim_prefix(extra) if extra.ends_with(" ") else word.trim_suffix(extra)
    return word

var duty_tab=0
# Gifts and jobs: one page, three leaves.
func duty_page(port):
    var L=col_l()
    var R=col_r()
    var B=base()
    var book=port.duties
    var now=port.coral.today()
    book.roll(now)
    purse(port)
    var y=B-900.
    shelf(y)
    heading("Quà và nhiệm vụ","",y-6)
    tabs(["Điểm danh","Hằng ngày","Hằng tuần"],["shop_dtab0","shop_dtab1","shop_dtab2"],duty_tab,y+82)
    y+=184.
    if duty_tab==0:
        var w=(R-L-30.)/4.
        var open=book.gift_ready(now)
        for i in 7:
            var box=Rect2(L+(i%4)*(w+10),y+int(i/4)*176,w if i<6 else 2*w+10,166)
            var took=i<book.step or (not open and book.step==0)
            var here=open and i==book.step
            board(box,(.06)*6.,here)
            var mid=box.get_center()
            fit("Ngày %d"%(i+1),mid-Vector2(0,58),w-16,20,Color("ffd88e") if here else Color("d6c8ab"))
            paint_art("gem" if book.GIFTS[i][0] else "coin",mid-Vector2(0,6),58 if i<6 else 72,Color(1,1,1,.45) if took else Color.WHITE)
            bold("+"+coins_text(book.GIFTS[i][1]),mid+Vector2(0,52),w-16,24,Color(PAPER,.5) if took else PAPER)
            if took:draw_texture_rect(painting("ic_check"),Rect2(box.end-Vector2(46,46),Vector2(38,38)),false)
        var act=Rect2(L,y+368,R-L,104)
        if open:bold("Nhận quà ngày %d"%(book.step+1),solid_button(act,"gold","shop_gift"),560,36,Color("4a2505"))
        else:fit("Quà kế tiếp vào ngày mai",act.get_center(),560,22,Color("d6c8ab"))
    else:
        var weekly=duty_tab==2
        for i in 3:
            var job=book.job(i,weekly)
            var have=book.have(i,weekly)
            market_row(y,"gem",job[2],"Thưởng %d kim cương"%(book.WEEK_GEMS if weekly else book.DAY_GEMS))
            var track=Rect2(L+104,y+90,330,6)
            groove(track,float(have)/job[1],Color("7fd4ff"))
            var act=Rect2(R-196,y+8,196,88)
            if book.taken(i,weekly):text_at("Đã nhận",act.get_center(),22,LEAF.lightened(.2),0,0)
            elif book.ready(i,weekly):bold("Nhận",solid_button(act,"green","shop_job%d"%i),160,30,Color.WHITE,Color("173c12"))
            else:bold("%s / %s"%[coins_text(have),coins_text(job[1])],act.get_center(),180,24,Color("d6c8ab"))
            y+=112.
    chevron(Rect2(L,B-122.,92,92))

var market_tab=0
func market_page(port):
    var L=col_l()
    var R=col_r()
    var B=base()
    var shop=g.market
    var y=B-900.
    shelf(y)
    heading("Cửa hàng","",y-6)
    tabs(["Miễn phí","Gói ưu đãi","Kim cương"],["shop_mtab0","shop_mtab1","shop_mtab2"],market_tab,y+82)
    y+=184.
    var act
    if market_tab==0:
        var free_now=shop.shop().no_ads
        for row in [["gem","Kim cương miễn phí",shop.free_left(),"+%d"%shop.FREE_GEMS,"shop_free"],["coin","Vàng miễn phí",shop.gold_left(),"+"+coins_text(shop.free_gold()),"shop_coins"]]:
            var left=row[2]
            market_row(y,row[0],row[1],("Lượt hôm nay: %d" if free_now else "Xem quảng cáo  ·  Lượt hôm nay: %d")%left if left>0 else "Hết lượt hôm nay  ·  Mai có lại")
            act=Rect2(R-196,y+8,196,88)
            if left>0 and shop.can_watch():bold(row[3],solid_button(act,"green",row[4]),160,30,Color.WHITE,Color("173c12"))
            elif left>0:fit("Đang tải",act.get_center(),180,20,Color("d6c8ab"))
            y+=112.
    else:
        for i in shop.PAGES[market_tab-1]:
            var id=shop.ORDER[i]
            var goods=shop.GOODS[id]
            market_row(y,goods.art,goods.name,goods.note)
            act=Rect2(R-196,y+8,196,88)
            if shop.has(id):text_at("Đã có",act.get_center(),22,LEAF.lightened(.2),0,0)
            elif goods.has("ship") and port.owned(goods.ship):fit("Đã có tàu",act.get_center(),180,20,Color("d6c8ab"))
            elif shop.price(id):bold(shop.price(id),solid_button(act,"gold","shop_buy%d"%i),176,26,Color("4a2505"))
            else:fit("Chưa có giá",act.get_center(),180,20,Color("d6c8ab"))
            y+=112.
        if not shop.open():fit("Cửa hàng mở khi có mạng và Google Play",Vector2(L,y+8),R-L,20,Color("ffd88e"),-1)
    chevron(Rect2(L,B-122.,92,92))
    if shop.privacy_choice():quiet_button(Rect2(L+104,B-122.,330,92),"Quyền riêng tư quảng cáo","shop_privacy",21)

# The hull is gone but the voyage need not be: one rescue, then the sea decides.
func rescue_ui():
    buttons.clear()
    var L=col_l()
    var R=col_r()
    var B=base()
    draw_rect(Rect2(Vector2.ZERO,bounds),Color(.0,.06,.10,.55))
    var y=B-404.
    shelf(y)
    bold("Tàu sắp chìm",Vector2(L,y+14),600,48,PAPER,Color("04141b"),-1)
    fit("Hồi nửa máu và đánh tiếp  ·  Một lần mỗi chuyến",Vector2(L,y+60),R-L,21,Color("d6c8ab"),-1)
    var foot=B-200.
    if g.market.can_watch():
        var at=solid_button(Rect2(L,foot,R-L,104),"gold","shop_rescue")
        bold("Hồi sinh" if g.market.shop().no_ads else "Xem quảng cáo  ·  Hồi sinh",at,560,34,Color("4a2505"))
    else:fit("Đang tải quảng cáo",Vector2(c.x,foot+52),500,22,Color("d6c8ab"))
    var box=Rect2(L,foot+110,R-L,88)
    if press_of(box):board(box,(.08)*6.)
    fit("Bỏ cuộc",box.get_center(),600,22,Color("d6c8ab"))
    buttons.append([box,"shop_sink"])

func market_row(y,art,title,note):
    var L=col_l()
    board(Rect2(L,y,col_r()-L,104),(.06)*6.)
    var picture=painting(art) if art.begins_with("ic_") else tex(art)
    if picture:draw_texture_rect(picture,Rect2(L+16,y+16,72,72),false)
    bold(title,Vector2(L+104,y+34),330,27,PAPER,Color("04141b"),-1)
    fit(note,Vector2(L+104,y+70),336,19,Color("d6c8ab"),-1)

func settings():
    buttons.clear()
    # The page closes with the sheet: a gap of frames means the sheet was shut meanwhile.
    if credits_open and Engine.get_frames_drawn()-credits_frame>4:credits_open=false
    if account_open and Engine.get_frames_drawn()-credits_frame>4:account_open=false
    if tongues_open and Engine.get_frames_drawn()-credits_frame>4:tongues_open=false
    credits_frame=Engine.get_frames_drawn()
    if tongues_open:
        tongues_page()
        return
    if account_open:
        account_page()
        return
    if credits_open:
        credits_page()
        return
    var own=prefs()
    var L=col_l()
    var R=col_r()
    var B=base()
    var y=B-900.
    shelf(y)
    heading("Cài đặt","",y-6,"v"+str(ProjectSettings.get_setting("application/config/version")))
    y+=44.
    slider(y,"Âm lượng",own.volume if own.sound else 0,"set_volume")
    slider(y+90,"Nhạc",own.music,"set_music")
    toggle(Rect2(L,y+180,308,88),"Rung",own.haptics,"set_haptics")
    toggle(Rect2(L+340,y+180,308,88),"Giảm chuyển động",calm(),"set_calm")
    toggle(Rect2(L,y+270,308,88),"Chữ lớn",signs.big,"set_big")
    toggle(Rect2(L+340,y+270,308,88),"Số sát thương",signs.numbers,"set_numbers")
    y+=90.
    thread(y+274)
    picker(y+280,"Nút kỹ năng",["Tay trái","Tay phải"],0 if g.dock.left_handed else 1,"set_hand")
    text_at("Ngôn ngữ",Vector2(L,y+416),23,PAPER,-1,0)
    raw=true
    quiet_button(Rect2(L+170,y+372,R-L-170,88),Lang.NAMES[maxi(0,Lang.CODES.find(own.lang))]+"   ›","set_tongues",23,Color("ffd88e"))
    raw=false
    picker(y+464,"Đồ họa",DETAILS,own.detail,"set_detail")
    var tail=["Tự cân theo sức máy","Nước, bóng và khói đầy đủ","Đẹp và mát máy","Ưu tiên mượt và tiết kiệm pin"][own.detail]
    fit(tail,Vector2(L+170,y+570),R-L-170,19,Color("b3a283"),-1)
    var foot=B-122.
    chevron(Rect2(L,foot,92,92))
    var account=g.mode=="home" and g.cloud.enabled() and g.dock==g.story_port
    if g.mode=="home":quiet_button(Rect2(L+104,foot,206 if account else 256,92),"Xem lại chỉ dẫn","set_lessons",20 if account else 21)
    quiet_button(Rect2(L+((320 if account else 370) if g.mode=="home" else 104),foot,146 if account else 166,92),"Ghi công","set_credits",21)
    if account:
        var box=Rect2(L+476,foot,172,92)
        quiet_button(box,"Tài khoản","set_account",21,Color("ffd76a"))
        if not g.cloud.choice.is_empty():new_dot(box.end-Vector2(16,76))

# The languages are a leaf of the settings page, each named in its own script.
var tongues_open=false
func tongues_page():
    var L=col_l()
    var R=col_r()
    var B=base()
    var y=B-900.
    var own=prefs()
    shelf(y)
    heading("Ngôn ngữ","",y-6)
    var w=(R-L-16.)*.5
    raw=true
    for i in Lang.CODES.size():
        var box=Rect2(L+(w+16.)*(i%2),y+92+int(i/2)*112,w,96)
        if own.lang==Lang.CODES[i]:bold(Lang.NAMES[i],solid_button(box,"gold","set_language%d"%i),w-40,30,Color("4a2505"))
        else:quiet_button(box,Lang.NAMES[i],"set_language%d"%i,26)
    raw=false
    chevron(Rect2(L,B-122.,92,92),"set_tongues")

# The account is a leaf of the settings page, like the credits.
var account_open=false
var erase_at=-9.
func account_page():
    var L=col_l()
    var R=col_r()
    var B=base()
    var cloud=g.cloud
    var y=B-900.
    shelf(y)
    heading("Tài khoản","",y-6)
    y+=100.
    if not cloud.choice.is_empty():
        fit("Bản lưu trên mây khác với máy này. Chọn bản muốn giữ.",Vector2(L,y),R-L,21,Color("ffd88e"),-1)
        var sides=[cloud.mine(),cloud.score(cloud.choice)]
        for i in 2:
            var box=Rect2(L,y+44+i*150,R-L,136)
            board(box,(.06)*6.)
            bold(["Trên máy này","Trên mây"][i],Vector2(L+24,box.position.y+46),380,28,PAPER,Color("04141b"),-1)
            fit("Đã qua %d ải  ·  %d chuyến  ·  Sao: %d"%[sides[i].cleared,sides[i].voyages,sides[i].stars],Vector2(L+24,box.position.y+92),410,21,Color("d6c8ab"),-1)
            quiet_button(Rect2(R-212,box.position.y+24,196,88),"Giữ bản này",["set_keephere","set_keepcloud"][i],21,Color("ffd76a"))
    elif not cloud.signed():
        fit("Đăng nhập để lưu tiến trình lên mây và chơi tiếp trên máy khác.",Vector2(L,y),R-L,21,Color("d6c8ab"),-1)
        fit("Không bắt buộc: không đăng nhập vẫn chơi đủ mọi thứ.",Vector2(L,y+34),R-L,21,Color("d6c8ab"),-1)
        var act=Rect2(L,y+90,R-L,104)
        if cloud.waiting:
            fit("Đang chờ đăng nhập trong trình duyệt",act.get_center()-Vector2(0,20),R-L,22,Color("ffd88e"))
            quiet_button(Rect2(c.x-110,y+160,220,88),"Hủy","set_nologin",22)
        elif cloud.busy:fit("Đang kết nối",act.get_center(),R-L,22,Color("ffd88e"))
        else:bold("Đăng nhập bằng Google",solid_button(act,"gold","set_login"),560,34,Color("4a2505"))
        if cloud.note:fit(cloud.note,Vector2(L,y+280),R-L,21,Color("ffb3a3"),-1)
    else:
        bold(str(cloud.session.get("email","")),Vector2(L,y+14),R-L,30,PAPER,Color("04141b"),-1)
        var state=cloud.note if cloud.note else ("Đang lưu" if cloud.busy else ("Đã lưu lên mây" if cloud.saved_at>0 and not cloud.dirty else "Sẽ lưu khi về cảng"))
        fit(state,Vector2(L,y+54),R-L,21,Color("ffb3a3") if cloud.note else Color("d6c8ab"),-1)
        bold("Lưu ngay",solid_button(Rect2(L,y+100,R-L,104),"gold","set_savecloud"),560,34,Color("4a2505"))
        quiet_button(Rect2(L,y+224,318,92),"Đăng xuất","set_logout",22)
        var armed=g.clock-erase_at<4.
        quiet_button(Rect2(L+330,y+224,318,92),"Chạm lần nữa để xoá" if armed else "Xoá tài khoản","set_erase",21,Color("ff9b86"))
        fit("Xoá tài khoản sẽ xoá bản lưu trên mây. Bản trên máy này vẫn còn.",Vector2(L,y+344),R-L,20,Color("b3a283"),-1)
    chevron(Rect2(L,B-122.,92,92),"set_account")

func set_level(key,x):
    var own=prefs()
    var from=col_l()+196.
    var v=clampi(roundi((x-from)/372.*20.)*5,0,100)
    if key=="set_volume":
        if v!=own.volume or not own.sound:
            own.volume=v if v else own.volume
            own.sound=v>0
            apply_prefs()
    elif v!=own.music:
        own.music=v
        apply_prefs()

func set_option(key):
    var own=prefs()
    match key.trim_prefix("set_").rstrip("0123456789"):
        "volume":
            own.volume=20+posmod(own.volume,100)
            own.sound=true
        "music":own.music=posmod(own.music+20,120)
        "haptics":
            own.haptics=not own.haptics
            buzz(40)
        "calm":own.calm=0 if calm() else 1
        "hand":
            for port in [g.story_port,g.trial_port]:port.left_handed=key.ends_with("0")
        "language":
            for port in [g.story_port,g.trial_port]:port.lang=Lang.CODES[key.to_int()]
        "detail":own.detail=key.to_int()
        "big":signs.big=not signs.big
        "numbers":signs.numbers=not signs.numbers
        "credits":credits_open=not credits_open
        "account":account_open=not account_open
        "tongues":tongues_open=not tongues_open
        "login":g.cloud.begin()
        "nologin":g.cloud.cancel()
        "savecloud":g.cloud.push()
        "logout":g.cloud.sign_out()
        "keephere":g.cloud.keep_here()
        "keepcloud":g.cloud.keep_cloud()
        "erase":
            if g.clock-erase_at<4.:
                erase_at=-9.
                g.cloud.erase()
            else:erase_at=g.clock
        "lessons":
            signs.learned=0
            signs.told.clear()
            signs.recall=true
            feedback("Chỉ dẫn sẽ hiện lại ở chuyến sau")
    signs.save()
    apply_prefs()
    save_prefs()
    sound("switch")

func save_prefs():
    g.story_port.save()
    if g.dock!=g.story_port:g.dock.save()

# --- pause ---------------------------------------------------------------------------
var leave_at=-10.
func pause_ui():
    buttons.clear()
    var L=col_l()
    var R=col_r()
    var B=base()
    draw_rect(Rect2(Vector2.ZERO,bounds),Color(.0,.06,.10,.42))
    if sheet=="settings":
        settings()
        return
    var y=B-314.
    shelf(y)
    bold("Tạm dừng",Vector2(L,y+14),440,48,PAPER,Color("04141b"),-1)
    var place="Thử lái  ·  "+Kit.HULLS[g.pilot] if r.kind=="demo" else (voyage_name() if g.dock.coral else "Chơi tự do")
    fit(place,Vector2(L,y+60),440,21,Color("d6c8ab"),-1)
    quiet_button(Rect2(R-190,y-10,190,88),"Cài đặt","settings",22)
    var foot=B-214.
    var at=solid_button(Rect2(L,foot,R-L,104),"gold","back")
    bold("Tiếp tục",at,500,38,Color("4a2505"))
    var armed=Time.get_ticks_msec()*.001-leave_at<3.
    var box=Rect2(L,foot+110,R-L,88)
    if press_of(box):board(box,(.08)*6.)
    var words="Về xưởng" if r.kind=="demo" else ("Chạm lần nữa để bỏ chuyến. Phần thưởng sẽ mất." if armed else "Bỏ chuyến và về cảng")
    fit(words,box.get_center(),600,22,RUST if armed else Color("d6c8ab"))
    buttons.append([box,"home" if armed or r.kind=="demo" else "leave"])

# Each reward lands with a sound. A tap on the sea shows everything at once.
var rung=0
func _process(dt):
    super._process(dt)
    if not g or g.mode!="result" or g.test or g.primer.active:
        rung=0
        return
    var beats=[[.30,"stamp",1.,30]]
    if r and r.has("blue") and r.get("kind","")!="demo":
        beats.append([.75,"purse",1.,20])
        for k in r.blue.filter(func(n):return n>0).size():beats.append([.98+.16*k,"paper",1.+.06*k,14])
        if r.has("star_now"):
            for k in 3:
                if r.star_now>>k&1==1:beats.append([star_time(k),"gem",.9+.12*k,26])
        for k in mini(5,r.gifts.size()):beats.append([1.45+.18*k,"gem",1.+.06*k,34])
        beats.append([2.4,"seat",1.,24])
        beats.sort_custom(func(a,b):return a[0]<b[0])
    while rung<beats.size() and g.ending>=beats[rung][0]:
        sound(beats[rung][1],beats[rung][2],-6.)
        buzz(beats[rung][3])
        rung+=1

func voyage_name():
    if r.kind=="day":return "Thử thách ngày"
    if r.kind=="deep":return "Biển Vô Tận  ·  Tầng %d"%r.get("floor",1)
    if r.contract>=0:return "Truy nã  ·  "+Coral.BOOK.SEAS[r.zone]
    if r.stop<0:return "Chơi tự do"
    var at="Ải %02d  ·  %s"%[r.stop+1,Coral.ROUTES[r.stop][0]]
    return Coral.GRADES[Coral.grade_of(r.kind)]+"  ·  "+at if r.kind in ["elite","night"] else at

func stat_line(y,t=9.):
    var numbers=[time_label(r.time),str(r.kills),str(r.boxes)]
    var names=["Thời gian","Tàu hạ","Kiện đồ"]
    for i in 3:
        var u=clampf((t-.25-.09*i)/.25,0.,1.)
        if u<=0.:continue
        var at=Vector2(c.x+(i-1)*180.,y)
        bold(numbers[i],at+Vector2(0,18*(1.-u)),124,32,Color(PAPER,u))
        text_at(names[i],at+Vector2(0,34),18,Color(NOTE,u),0,0)

# --- results -------------------------------------------------------------------------
# The gun this voyage helped most. The bar grows from where it stood before.
func gun_goal():
    var best={}
    var port=g.dock
    for k in Kit.GUN.size():
        if not port.available(0,k) or port.grade[k]>=port.grade_cap():continue
        var need=Kit.COST[port.grade[k]]
        var have=port.prints[k]
        var share=float(have)/need+.35*float(r.blue[k]>0)
        if have>=need:share=3.+float(k in port.active_guns())
        if best and best.share>=share:continue
        var up=Kit.QUALITY[port.grade[k]+1]
        best={"art":"gun"+str(k),"gun":k,"share":share,"have":have,"was":maxi(0,have-r.blue[k]),"need":need,"hot":have>=need,"text":"%s đủ bản vẽ lên %s"%[Kit.GUN[k],up] if have>=need else "%s còn thiếu %d bản vẽ để lên %s"%[Kit.GUN[k],need-have,up]}
    return best

# Lasting gifts that deserve their own reveal at the port.
func finds():
    var list=[]
    if r.kind=="demo" or not g.dock.coral:return list
    for gift in r.gifts:
        for part in str(gift).split("  ·  "):
            var text=part.replace(" và Biển Vô Tận","").replace(" và Buồm Sao Mẹ","")
            var id=Kit.HULLS.find(text)
            if id>=0:list.append({"type":"hull","id":id})
            id=Kit.UNIQUE.find(text)
            if id>=0:list.append({"type":"unique","id":id})
            id=Kit.GUN.find(text)
            if id>=0:list.append({"type":"gun","id":id})
    if r.kind=="story" and r.won and Coral.GIFTS[r.stop] in r.gifts:
        # The stages that close a story tell it, and only then show their gift.
        for i in Tales.ENDINGS.size():
            if Tales.ENDINGS[i].stop==r.stop:list=[{"type":"ending","id":i},{"type":"trim","kind":Tales.ENDINGS[i].gift[0],"id":Tales.ENDINGS[i].gift[1]}]
        if r.stop==99:list.append({"type":"unique","id":17})
        if r.stop%10==9 and r.stop<Coral.STAGES-1:list.append({"type":"sea","id":int(r.stop/10)+1})
    return list

func star_time(k):return .55+.28*k

# The three stars of the stage under its name. Those of earlier voyages are already lit; new ones land.
func star_line(t,y):
    var kept=r.star_was
    for k in 3:
        var p=Vector2(c.x+(k-1)*204.,y+(-10. if k==1 else 0.))
        var mine=r.star_now>>k&1==1
        var u=clampf((t-star_time(k))/.3,0.,1.)
        var on=kept>>k&1==1 or mine and u>0.
        if mine and u>0.:draw_texture_rect(tex("glow"),Rect2(p-Vector2.ONE*74,Vector2.ONE*148),false,Color(1.,.78,.35,.6*u))
        star(p,31.,false)
        if on:star(p,31.*(1. if not mine else stage.bounce(u)),true)
        for i in 2:draw_texture_rect(tex("glow"),Rect2(p.x-130,y+20,260,68),false,Color(.01,.05,.10,.75))
        text_at(Coral.STAR[k],Vector2(p.x,y+54),19,Color("fff1cf") if on else Color("c9bb9e"),0,5)

func report_panel(done):
    if not done:
        pause_ui()
        return
    var t=g.ending if not g.test else maxf(g.ending,3.)
    if calm():t=maxf(t,1.8)
    var story=g.dock.coral
    var demo=r.kind=="demo"
    var L=col_l()
    var R=col_r()
    var B=base()
    if r.won:
        draw_texture_rect(tex("glow"),Rect2(c.x-560,-420,1120,1120),false,Color(1.,.72,.28,.42*smoothstep(0.,1.,t)))
        if not calm():fireworks(t)
    else:shade_on(self,Rect2(0,0,bounds.x,bounds.y*.6),Color(.01,.05,.09,.80*smoothstep(0.,1.5,t)),false)
    var head=Vector2(c.x,roof+132)
    var drop=1.+1.4*pow(1.-clampf(t/.34,0.,1.),2.)
    if r.won:
        turn_to(head,0. if calm() else t*.12,Vector2.ONE*drop)
        draw_texture_rect(tex("rays"),Rect2(-330,-330,660,660),false,Color(1.,.82,.42,.34))
    turn_to(head,0.,Vector2.ONE*drop)
    var title=("Khải hoàn" if r.won else ("Tàu đã chìm" if not r.has("late") else r.get("end_title","Hết giờ"))) if not demo else "Hết giờ thử"
    bold(title,Vector2.ZERO,640,84 if r.won else 70,Color("ffe08a") if r.won else Color("d5e4e6"),Color("3a1a06") if r.won else Color("06171f"))
    turn_to(Vector2.ZERO)
    var place=voyage_name()
    if demo:place=Kit.HULLS[g.pilot]+"  ·  Không nhận thưởng"
    var tag=font.get_string_size(loc(place),HORIZONTAL_ALIGNMENT_LEFT,-1,24).x+48.
    cloth(Rect2(c.x-tag*.5,head.y+53,tag,46))
    fit(place,Vector2(c.x,head.y+76),600,24,PAPER)
    if r.has("star_now"):star_line(t,head.y+154)
    var gifts=[]
    var news=[]
    var tier=Coral.grade_of(r.kind)
    # The win that finished this sea on its tier.
    if r.has("star_now") and r.won and tier<2 and r.star_was&1==0 and story.grade_open(tier+1,int(r.stop/10)):news.append(["Đã mở Tinh anh ở vùng biển này","Đã mở Ác mộng ở vùng biển này"][tier])
    for gift in r.gifts:
        for part in str(gift).split("  ·  "):
            for piece in (part.split(" và ") if "kim cương" in part else [part.replace(" và Biển Vô Tận","").replace(" và Buồm Sao Mẹ","")]):
                var text=piece.strip_edges()
                # A score or a miss is news, not a gift.
                if ["Điểm","Kỷ lục","Vượt","Chưa","Phá ","Tàu địch còn lại","Máu kỳ hạm địch"].any(func(w):return text.begins_with(w)):news.append(text)
                elif text and text not in gifts:gifts.append(text)
    # A gun is named only when it can be raised now.
    var aim={} if demo else gun_goal()
    if aim and not aim.hot:aim={}
    var twice=not demo and r.paid>0 and not r.get("doubled",false) and g.market.can_watch() and t>1.1
    var hint=""
    if not r.won and story and r.kind=="story":hint=story.tip(r.stop) if story.losses>=2 else ""
    if demo:hint=Kit.TRAITS[g.pilot]
    if news:hint="  ·  ".join(news)
    var tall=(310. if hint else 276.)+(0. if demo else 74.)+(134. if gifts else 0.)+(104. if aim else 0.)+(100. if twice else 0.)
    var y=B-tall
    shelf(y+30)
    if hint:
        fit(hint,Vector2(c.x,y+26),640,21,Color("ffd88e"))
        y+=34.
    stat_line(y+38.,t)
    var row=y+94.
    if not demo:
        # Gold rolls, plans land one gun at a time.
        var items=[["coin",r.paid]]
        for k in r.blue.size():
            if r.blue[k]:items.append(["gun"+str(k),r.blue[k]])
        var w=minf(150.,(R-L)/items.size())
        for k in items.size():
            var u=clampf((t-.7-.16*k)/.3,0.,1.)
            if u<=0.:continue
            var at=Vector2(c.x+(k-(items.size()-1)*.5)*w,row+30)
            var hop=1.+.25*sin(u*PI)
            if items.size()>5:
                # Plans for many guns at once: each picture with its number below.
                paint_art(items[k][0],at-Vector2(0,16),(46. if k==0 else 56.)*hop,Color(1,1,1,u))
                bold("+"+coins_text(roundi(items[k][1]*(1. if g.test else smoothstep(0.,.8,t-.7-.16*k)))),at+Vector2(0,22),w-4,22,Color("ffd76a") if k==0 else PAPER,Color(0,0,0,0))
                continue
            if k:paint_art("scroll",at-Vector2(34,-2),44,Color(1,1,1,u))
            paint_art(items[k][0],at-Vector2(30 if k==0 else 26,2 if k else 0),(50. if k==0 else 58.)*hop,Color(1,1,1,u))
            var amount=roundi(items[k][1]*(1. if g.test else smoothstep(0.,.8,t-.7-.16*k)))
            bold("+"+coins_text(amount),at+Vector2(4,0),w*.5+10,26,Color("ffd76a") if k==0 else PAPER,Color(0,0,0,0),-1)
        row+=74.
    if twice:
        quiet_button(Rect2(c.x-210,row,420,88),"Nhận ×2 vàng" if g.market.shop().no_ads else "Xem quảng cáo  ·  ×2 vàng","shop_double",22,Color("ffd76a"))
        row+=100.
    if gifts:
        var n=mini(5,gifts.size())
        var w=minf(216.,(R-L)/n)
        for i in n:
            var u=clampf((t-1.3-.18*i)/.32,0.,1.)
            if u<=0.:continue
            var at=Vector2(c.x+(i-(n-1)*.5)*w,row+44)
            var art=spoil_art(gifts[i])
            var hop=stage.bounce(u)
            draw_texture_rect(tex("glow"),Rect2(at-Vector2.ONE*76,Vector2.ONE*152),false,Color(1.,.78,.35,.55*u))
            if art[0]=="hull":fleet_icon(art[1],at,164*hop,Color.WHITE,3)
            elif art[0]=="level":level_seal(at,40*hop,g.pilot)
            else:paint_art(art[0],at,92*hop)
            fit(gifts[i],at+Vector2(0,64),w-8,19,PAPER)
        row+=134.
    if aim:
        var v=smoothstep(0.,1.,(t-1.5)/.9)
        goal_bar(aim,Rect2(L,row,R-L,92),"fix",lerpf(aim.was,aim.have,v))
        row+=104.
    row=B-134.
    var found=finds()
    var advance=r.won and r.kind=="story" and r.stop<Coral.STAGES-1 and r.stop>=0 and story
    # On the higher tiers the next stage of the same sea is open as well.
    if r.won and tier and r.stop%10<9 and story.can_sail(tier,r.stop+1):advance=true
    var again=r.contract<0 or g.dock.cycle.allowed(r.contract)
    var side=170.
    var home_box=Rect2(L,row,side,96)
    var closing=not found.is_empty() and found[0].type=="ending"
    if not closing:quiet_button(home_box,"Về xưởng" if demo else "Về cảng","home",22)
    var main=Rect2(L+side+10,row,R-L-side-10,96)
    if closing:
        bold("Xem đoạn kết",solid_button(Rect2(L,row,R-L,96),"gold","continue"),R-L-40,34,Color("4a2505"))
    elif advance or found:
        if found:
            var what=found[0]
            var word="Xem "+({"hull":Kit.HULLS,"unique":Kit.UNIQUE,"gun":Kit.GUN,"sea":Coral.BOOK.SEAS}[what.type][what.id])
            bold(word,solid_button(main,"gold","continue" if advance else "home"),main.size.x-30,30,Color("4a2505"))
        else:
            var at=solid_button(main,"gold","onward")
            bold("Đi tiếp",at-Vector2(0,14),main.size.x-30,32,Color("4a2505"))
            fit("Ải %02d  ·  %s"%[r.stop+2,Coral.ROUTES[r.stop+1][0]],at+Vector2(0,22),main.size.x-24,19,Color("532a06"))
    elif again:bold("Thử lại" if not r.won or demo else ("Vượt kỷ lục" if r.kind=="deep" else "Ra khơi lần nữa"),solid_button(main,"gold","again"),main.size.x-30,34,Color("4a2505"))
    else:bold("Bảng truy nã",solid_button(main,"gold","board"),main.size.x-30,32,Color("4a2505"))

# --- routing ---------------------------------------------------------------------------
func _draw():
    if ledger!=null:ledger.clear()
    super._draw()
    if g and g.player and g.mode=="home" and not g.primer.active:
        if sheet=="settings":settings()
        elif sheet=="crowns":crowns_book(g.dock)
        elif sheet=="cabin":cabin_page(g.dock)
        flights_draw()

func contact(idx,p,pressed):
    if pressed and sheet=="settings" and not stage.busy() and sliding<0:
        for item in buttons:
            if item[1] in ["set_volume","set_music"] and item[0].has_point(p):
                sliding=idx
                slide_key=item[1]
                set_level(slide_key,p.x)
                queue_redraw()
                return
    if pressed and g.mode=="result" and g.ending<2.6 and not buttons.any(func(b):return b[0].has_point(p)):
        g.ending=2.6
        return
    if idx==sliding:
        if not pressed:
            sliding=-1
            save_prefs()
            sound("coin")
            queue_redraw()
        return
    super.contact(idx,p,pressed)

func motion(idx,p):
    if idx==sliding:
        set_level(slide_key,p.x)
        queue_redraw()
        return
    super.motion(idx,p)

# Android back: every sheet closes first. In port it asks once before leaving.
var quit_at=-10.
func _notification(what):
    if what!=NOTIFICATION_WM_GO_BACK_REQUEST or not g or g.mode!="home" or g.primer.active:return
    if was_view not in ["false","true"]:return
    var now=Time.get_ticks_msec()*.001
    if now-quit_at<2.5:
        g.persist()
        get_tree().quit()
        return
    quit_at=now
    feedback("Bấm lần nữa để thoát")

func reset_touch():
    super.reset_touch()
    sliding=-1

var reveals=[]
func select_item(key):
    r=g.r
    if not reveals.is_empty():reveals.clear()
    if key in NAV and g.dock.coral:
        var bit=1<<NAV.find(key)
        if not prefs().seen & bit:prefs().seen|=bit
    if key.begins_with("set_"):
        set_option(key)
        return
    if key in ["short","king"] and grade==0 and g.dock.coral and prelude(g.dock.coral.selected):return
    if key.begins_with("stop"):
        # A stage at the edge of the picture may belong to the next sea: its name and tiers come along.
        star_page=false
        sea_index=int(key.to_int()/10)
    match key:
        "settings":
            if stage.busy():stage.close()
            sheet="settings"
            leave_at=-10.
        "leave":
            leave_at=Time.get_ticks_msec()*.001
            sound("denied",.9)
        "goal":
            var aim=goal()
            if aim:
                select_item(aim.key)
                # What is next is always on the first tier.
                if aim.key=="chart":show_plain(g.dock.coral.selected)
        "chart":
            star_page=false
            super.select_item(key)
            # Back from a voyage on a higher tier, the chart opens where it was sailed.
            if grade and grade_stop>=0:
                preview_stop=grade_stop
                sea_index=int(grade_stop/10)
        "onward" when g.r.kind in ["elite","night"]:
            g.market.between()
            g.sail(Coral.is_boss(g.r.stop+1),g.r.stop+1,g.r.kind)
        "onward":
            select_item("continue")
            select_item("short")
        "board":
            g.home()
            select_item("shop_orders")
        "fix":
            var aim=gun_goal()
            g.home()
            if aim:
                select_item("slot0")
                candidate=aim.gun
        "continue","home":
            var list=finds() if g.mode=="result" else []
            super.select_item(key)
            reveals=list
            next_reveal()
        _:super.select_item(key)

# Show the new ship, weapon or sea, then leave the player where it can be used.
func next_reveal():
    if reveals.is_empty():return
    var what=reveals.pop_front()
    var rest=reveals.duplicate()
    reveals.clear()
    match what.type:
        "hull":
            super.select_item("shop_view"+str(what.id))
            stage.play("sail",{"name":Kit.HULLS[what.id],"col":Color(Kit.COLORS[what.id]),"title":"TÀU MỚI","note":Kit.TRAITS[what.id],"stay":true})
        "unique":
            super.select_item("slot2")
            unique_pick=what.id
            stage.play("item",{"art":"unique"+str(what.id),"name":Kit.UNIQUE[what.id],"title":"VŨ KHÍ ĐỘC NHẤT","note":Kit.DESC[what.id],"col":Color("5fe0cf")})
        "gun":
            super.select_item("slot0")
            candidate=what.id
            stage.play("item",{"art":"gun"+str(what.id),"name":Kit.GUN[what.id],"title":"PHÁO MỚI","note":ROLE[what.id],"col":Color("ffc650")})
        "sea":
            super.select_item("chart")
            grade=0
            star_page=false
            stage.play("sea",{"zone":what.id,"name":Coral.BOOK.SEAS[what.id],"title":"VÙNG BIỂN MỚI","note":Coral.WATER[what.id],"col":Color(SKIES[what.id][2])})
        "ending":
            # It ends on the chart, where the next tier of that sea now stands open.
            super.select_item("chart")
            star_page=false
            sea_index=int(Tales.ENDINGS[what.id].stop/10)
            preview_stop=sea_index*10
            grade=1
            ending(what.id)
        "trim":
            stage.play("item",{"art":Trim.picture(what.kind,what.id),"dye":Trim.color_of(what.kind,what.id),"name":Trim.name_of(what.kind,what.id),"title":{Trim.SAIL:"BUỒM MỚI",Trim.WAKE:"VỆT NƯỚC MỚI"}.get(what.kind,"MŨI TÀU MỚI"),"note":"Treo nó ở trang Ngoại trang trên bến","col":Color("ffe6a0")})
    reveals=rest

# The pages that close a story (fury/tales.gd). Played once after the last stage, and again from the collection.
func ending(n=0):stage.play("ending",{"cards":Tales.ENDINGS[n].cards})

# The pages before the first stage of a sea. Told once a session until that stage is won, then the ship sails.
var preluded=-1
func prelude(stop):
    var sea=int(stop/10)
    if g.test or stop%10 or not Tales.PRELUDES.has(sea) or preluded==sea or g.dock.coral.cleared!=stop or stage.busy():return false
    preluded=sea
    sailing_after=true
    stage.play("ending",{"cards":Tales.PRELUDES[sea]})
    return true
var sailing_after=false

func moment_over():
    if sailing_after:
        sailing_after=false
        g.sail(false)
        return
    if g.mode=="home" and not reveals.is_empty():next_reveal()

# The tier the chart shows, the stage last sailed on it, and whether the star chests lie open.
var grade=0
var grade_stop=-1
var star_page=false
func show_plain(stop):
    grade=0
    grade_stop=-1
    star_page=false
    preview_stop=stop
    sea_index=int(stop/10)

func parent_sheet():
    if sheet=="chart" and star_page:
        star_page=false
        return "chart"
    if from_cabin and sheet in ["crew","duty","goals","feats","records","crowns","journal"]:return "cabin"
    return super.parent_sheet()

func workshop(action_id,n):
    if action_id=="cabin":
        sheet="cabin"
        return
    if action_id.begins_with("bar") and not action_id.begins_with("barrel"):
        grade=clampi(n,0,2)
        grade_stop=-1
        return
    if action_id=="stars":
        star_page=not star_page
        return
    if action_id=="unlock":
        var fresh=not g.dock.coral.owns(15)
        var got=g.dock.coral.open_chests(g.dock,grade,sea_index)
        if got==[0,0]:return
        if not (fresh and g.dock.coral.owns(15)):stage.play("hoard",{"coins":got[0],"gems":got[1]})
        else:stage.play("item",{"art":"unique15","name":Kit.UNIQUE[15],"title":"VŨ KHÍ ĐỘC NHẤT","note":Kit.DESC[15],"col":Color("5fe0cf")})
        g.persist()
        sound("gem" if got[1] else "coin")
        if got[0] and got[1]:feedback("+%d vàng  ·  +%d kim cương"%got)
        else:feedback("+%d kim cương"%got[1] if got[1] else "+%d vàng"%got[0])
        return
    if action_id in ["prevsea","nextsea"]:
        super.workshop(action_id,n)
        # On a higher tier the first stage not yet won stands for the sea.
        if grade:
            preview_stop=sea_index*10
            for i in range(sea_index*10,sea_index*10+10):
                if not g.dock.coral.won_at(grade,i):
                    preview_stop=i
                    break
        return
    if action_id=="crowns":
        sheet="crowns"
        return
    if action_id=="market":
        sheet="market"
        market_tab=0
        return
    if action_id=="crew":
        sheet="crew"
        face_on=-1
        return
    if action_id.begins_with("face"):
        face_on=clampi(n,0,Kit.CAPTAINS.size()-1)
        hire_for=-1
        return
    if action_id.begins_with("mate"):
        var port=g.dock
        if n<0 or n>=Kit.CAPTAINS.size() or port.captain==n:return
        if not port.has_captain(n):
            var fee=Kit.CAPTAIN_FEE[n]
            if port.coral.diamonds<fee:
                poor("Thiếu %d kim cương"%(fee-port.coral.diamonds))
                return
            if hire_for!=100+n or g.clock-hire_at>3.:
                hire_for=100+n
                hire_at=g.clock
                return
            hire_for=-1
            port.hire_captain(n)
            sound("gem")
        port.captain=n
        g.persist()
        face_on=n
        feedback(Kit.CAPTAINS[n][0]+"  ·  "+Kit.CAPTAINS[n][1])
        return
    if action_id=="depart":
        var stop=preview_stop
        if not grade or not g.dock.coral.can_sail(grade,stop):return
        sheet=""
        g.sail(Coral.is_boss(stop),stop,Coral.GRADE_RUN[grade])
        return
    if action_id=="duty":
        sheet="duty"
        duty_tab=0 if g.dock.duties.gift_ready(g.dock.coral.today()) else 1
        return
    if action_id.begins_with("dtab"):
        duty_tab=clampi(n,0,2)
        return
    if action_id=="gift":
        var gift=g.dock.duties.claim_gift(g.dock.coral.today())
        if gift.is_empty():return
        if gift[0]:g.dock.coral.diamonds+=gift[1]
        else:g.dock.gold+=gift[1]
        g.dock.goals.add("gifts")
        g.persist()
        sound("gem" if gift[0] else "coin")
        feedback("+%s %s"%[coins_text(gift[1]),"kim cương" if gift[0] else "vàng"])
        return
    if action_id.begins_with("job"):
        var gems=g.dock.duties.claim(n,duty_tab==2)
        if gems<=0:return
        g.dock.coral.diamonds+=gems
        g.dock.goals.add("jobs")
        g.persist()
        sound("gem")
        feedback("+%d kim cương"%gems)
        return
    if action_id.begins_with("mtab"):
        market_tab=clampi(n,0,2)
        return
    if action_id=="coins":
        g.market.claim_gold()
        return
    if action_id in ["rescue","sink"]:
        g.rescue(action_id=="rescue")
        return
    if action_id.begins_with("buy"):
        g.market.buy(g.market.ORDER[clampi(n,0,g.market.ORDER.size()-1)])
        return
    if action_id=="free":
        g.market.claim_free()
        return
    if action_id=="privacy":
        g.market.open_privacy()
        return
    if action_id=="double":
        # The same gold again for the voyage just ended, once.
        if g.mode=="result" and not g.r.get("doubled",false) and g.r.paid>0:
            g.market.watch(func():
                if g.mode!="result" or g.r.get("doubled",false):return
                g.r.doubled=true
                g.dock.gold+=g.r.paid
                g.r.paid*=2
                g.persist()
                sound("coin"))
        return
    if action_id=="awaken":
        var id=g.dock.kits[g.dock.hull][2]
        if g.dock.cycle.enhance(id):
            g.persist()
            stage.play("item",{"art":"unique"+str(id),"name":Kit.UNIQUE[id],"title":"THỨC TỈNH","note":"Từ nay mỗi kiện đồ cho thêm khiên","col":Color("5fe0cf")})
        return
    if action_id.begins_with("boss"):
        super.select_item("chart")
        grade=0
        star_page=false
        sea_index=int(Coral.lair(n)/10)
        super.select_item("stop"+str(Coral.lair(n)))
        return
    super.workshop(action_id,n)
    if action_id.begins_with("hunt"):show_plain(n)
