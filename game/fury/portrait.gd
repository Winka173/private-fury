extends "res://hud.gd"

const Kit=preload("res://fury/loadout.gd")
const Coral=preload("res://fury/coral.gd")
const FLEET_ATLAS=preload("res://art/fury_fleet.png")
var english=preload("res://fury/english.gd").new()
var sheet=""
var preview_stop=0
var drag_id=-1
var anchor=Vector2.ZERO
var stamp=-1000
var tapped=Vector2.ZERO
var contact_time=0
var moved=false
var blast_id=-1
var blast_point=Vector2.ZERO
var page=0
var candidate=0
var preview_barrel=0
var preview_priority=0
var orbit_id=-1
var orbit_pos=Vector2.ZERO
var unique_page=0
var detail_gun=0
var shop_page=0
var msg=""
var msg_until=0.
var sea_index=0
var roster_rank=0

func loc(s):
    if g and g.dock.english:return english.label(s)
    return str(s)

func text_at(s,p,sz=18,col=IVORY,align=0,stroke=3):
    super.text_at(loc(s),p,sz,col,align,stroke)

func typeface(s,p,sz=24,col=PAPER,align=0):
    super.typeface(loc(s),p,sz,col,align)

func fit(s,p,w,size=22,color=IVORY,align=0):
    super.fit(loc(s),p,w,size,color,align)

func tracked(s,p,sz=12,col=OCHRE,gap=2.0,align=-1):
    super.tracked(loc(s),p,sz,col,gap,align)

func _ready():
    super._ready()
    cover=false

func reset_touch():
    orbit_id=-1
    drag_id=-1
    blast_id=-1
    stamp=-1000
    g.steer=Vector2.ZERO

func _input(event):
    if not g or not g.player or g.primer.active:return
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode==KEY_ESCAPE:g.action("back")
        if event.keycode==KEY_SPACE and g.mode=="play":g.unleash()
        if event.keycode==KEY_SHIFT:g.sail_skill()
    if event is InputEventScreenTouch:
        if event.canceled:
            if event.index==orbit_id:orbit_id=-1
            if event.index==drag_id:reset_touch()
            elif event.index==blast_id:blast_id=-1
        else:contact(event.index,event.position,event.pressed)
    elif event is InputEventScreenDrag:
        motion(event.index,event.position)
    elif desktop and event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
        contact(999,event.position,event.pressed)
    elif desktop and event is InputEventMouseMotion:
        pointer=event.position
        motion(999,event.position)
        queue_redraw()

func contact(idx,p,pressed):
    var now=Time.get_ticks_msec()
    if not pressed:
        if idx==orbit_id:orbit_id=-1
        if idx==blast_id:
            blast_id=-1
            if p.distance_to(blast_point)<30. and g.can_salvo():g.unleash()
            return
        if idx==drag_id:
            drag_id=-1
            g.steer=Vector2.ZERO
            if not moved and now-contact_time<230:
                if now-stamp<320 and tapped.distance_to(p)<90.:
                    g.sail_skill()
                    stamp=-1000
                else:
                    stamp=now
                    tapped=p
        return
    for item in buttons:
        if item[0].has_point(p):
            if item[1]=="blast":
                if p.distance_to(item[0].get_center())>78.:continue
                if blast_id==-1:
                    blast_id=idx
                    blast_point=p
                return
            select_item(item[1])
            buttons.clear()
            queue_redraw()
            return
    if g.mode=="home" and sheet in ["","fleet","gear"] and p.y<bounds.y-650. and orbit_id==-1:
        orbit_id=idx
        orbit_pos=p
        g.studio.velocity=0.
    if g.mode=="play" and p.y>=bounds.y*.5 and drag_id==-1:
        drag_id=idx
        anchor=p
        contact_time=now
        moved=false

func motion(idx,p):
    if idx==orbit_id:
        var step=(p.x-orbit_pos.x)*.008
        g.studio.yaw+=step
        g.studio.velocity=clampf(step*18.,-3.5,3.5)
        g.studio.hold=1.8
        orbit_pos=p
        return
    if idx==blast_id:
        if p.distance_to(blast_point)<30.:return
        blast_id=-1
        if drag_id!=-1:return
        drag_id=idx
        anchor=blast_point
        moved=true
    if drag_id!=idx:return
    if p.distance_to(anchor)>13.:
        moved=true
        stamp=-1000
    if not moved:return
    g.steer=((p-anchor)/85.).limit_length()
    if p.distance_to(anchor)>85.:anchor=p-g.steer*85.

func select_item(key):
    msg_until=0.
    var port=g.dock
    var n=key.to_int()
    if key.begins_with("shop_"):
        workshop(key.trim_prefix("shop_"),n)
        return
    if key.begins_with("stop"):
        preview_stop=n
    elif key.begins_with("ship"):
        if not port.owned(n):return
        if port.hull!=n:
            port.hull=n
            g.home()
    elif key.begins_with("slot"):
        if not port.slot_open(n):return
        focus_slot=n
        unique_page=0
        g.studio.hold=0.
        g.studio.velocity=0.
        g.studio.aim=n if n<2 else maxi(0,n-1)
        if n in [2,10]:
            var equipped=port.kits[port.hull][2] if n==2 else port.extra[port.hull][7]
            unique_page=maxi(0,int(equipped/5))
        else:
            var idx=g.studio.aim
            candidate=port.gun_at(idx)
            preview_barrel=port.tuning[port.hull][idx*2] if port.coral else 0
            preview_priority=port.tuning[port.hull][idx*2+1] if port.coral else 0
        sheet="gear"
    elif key.begins_with("equip"):
        if not port.slot_open(focus_slot) or not port.available(focus_slot,n):return
        if focus_slot==10:
            if n==port.kits[port.hull][2]:return
            port.extra[port.hull][7]=n
        elif focus_slot>2:port.extra[port.hull][focus_slot-3]=n
        else:
            if focus_slot==2 and port.coral and port.extra[port.hull][7]==n:
                if port.slot_open(10):return
                port.extra[port.hull][7]=-1
            port.kits[port.hull][focus_slot]=n
        g.studio.hold=0.
        g.studio.velocity=0.
        feedback("Đã lắp "+(Kit.UNIQUE[n] if focus_slot in [2,10] else Kit.GUN[n]))
        g.persist()
        sheet=""
    elif key.begins_with("raise"):
        if port.upgrade(n):g.persist()
    else:
        match key:
            "hand":
                port.left_handed=not port.left_handed
                g.persist()
            "language":
                port.english=not port.english
                g.story_port.english=port.english
                g.trial_port.english=port.english
                g.story_port.save()
                g.trial_port.save()
            "audio":
                port.sound=not port.sound
                g.d.sound=port.sound
                g.apply_settings()
                g.persist()
            "short","king":g.sail(key=="king")
            "again":g.sail(g.boss_trip,g.r.stop,g.r.kind)
            "chart":
                preview_stop=port.coral.selected
                sea_index=int(preview_stop/10)
                sheet="chart"
            "feats":
                sea_index=int(port.coral.selected/10)
                sheet="feats"
            "switch":g.switch_port()
            "route":
                if preview_stop<=port.coral.cleared:
                    port.coral.selected=preview_stop
                    g.persist()
                    sheet=""
            "continue":
                port.coral.selected=g.r.stop+1
                g.home()
            "back":g.action("back")
            "home":g.home()
            "journal":
                page=0
                sheet="journal"
            "older":page=mini(page+1,port.journal.entries.size()-1)
            "newer":page=maxi(0,page-1)

func button_box(rect,label,key,hot=false,fs=26):
    plate(rect,hot)
    fit(label,rect.get_center(),rect.size.x-30,fs,INK if hot else PAPER)
    buttons.append([rect,key])

func _draw():
    buttons.clear()
    if not g or not g.player:return
    r=g.r
    d=g.d
    c=bounds*.5
    if g.primer.active:
        draw_rect(Rect2(Vector2.ZERO,bounds),Color("061e2c"))
        seal(1,c-Vector2(0,134),185)
        typeface(Coral.BOOK.SEAS[g.r.zone],c+Vector2(0,23),40)
        divider(c+Vector2(0,76),394)
        text_at(g.primer.caption,c+Vector2(0,133),23,ICE)
        draw_rect(Rect2(c.x-191,c.y+186,382,5),NAVY)
        draw_rect(Rect2(c.x-191,c.y+186,382*g.primer.progress,5),OCHRE)
        var tips=["Xoay mạn trái hoặc phải về phía tàu địch để bắn.","Lái qua kiện đồ để tăng sức mạnh cho một mạn.","Lướt sát đạn hoặc khép vòng để nạp Bão pháo."]
        fit(tips[mini(2,int(3*g.primer.progress))],c+Vector2(0,248),639,23,PAPER)
        return
    if g.mode=="home":
        if sheet in ["","fleet","gear"]:port_ui(g.dock)
        if sheet=="fleet":fleet(g.dock)
        elif sheet=="gear":
            if focus_slot in [2,10]:armory(g.dock)
            else:gunnery(g.dock)
        elif sheet=="roster":roster(g.dock)
        elif sheet=="records":records_book(g.dock)
        elif sheet=="outfit":outfit(g.dock)
        elif sheet=="voyages":voyages(g.dock)
        elif sheet=="depot":depot(g.dock)
        elif sheet=="orders":orders(g.dock)
        elif sheet=="chart":route_map(g.dock.coral)
        elif sheet=="feats":feats_book(g.dock.coral)
        elif sheet=="journal":logbook(g.dock.journal.entries)
        if g.clock<msg_until and sheet not in ["chart","roster"]:
            var at=Vector2(c.x,162)
            bevel(Rect2(at-Vector2(272,28),Vector2(544,56)),12,Color("041924f7"),BRASS)
            fit(msg,at,498,22,PAPER)
    elif g.mode=="play":sea_ui(g.dock)
    elif g.mode in ["pause","result"]:report_panel(g.mode=="result")
    if g.remaining>0 and g.notice and g.mode=="play" and r.start:
        var pos=Vector2(c.x,212)
        bevel(Rect2(pos-Vector2(302,26),Vector2(604,52)),10,Color("031724dc"),BRASS,1.)
        fit(g.notice,pos,570,21,PAPER)

func port_ui(port):
    var x=c.x-316.
    var y=bounds.y-700.
    var h=port.hull
    var inspecting=sheet=="fleet" or sheet=="gear" and focus_slot not in [2,10]
    shade(Rect2(0,0,bounds.x,204),Color("021420fc"),true)
    var head="XƯỞNG TÀU" if sheet=="fleet" else ("XƯỞNG PHÁO" if inspecting else "PIRATE FURY")
    typeface(head,Vector2(c.x,66),37,PAPER)
    tracked("SHIP BATTLE" if not inspecting else ("THÂN TÀU" if sheet=="fleet" else "TRANG BỊ"),Vector2(c.x,108),15,OCHRE,4.,0)
    var p=Vector2(x+30,62)
    badge(9,p,40,OCHRE)
    fit(str(port.gold),p+Vector2(0,40),106,19,PAPER)
    if port.coral:buttons.append([Rect2(x-15,15,100,110),"shop_depot"])
    var a=Vector2(x+601,72)
    draw_circle(a,34,NAVY)
    ring(a,34,BRASS)
    icon("sound",a,1.32)
    buttons.append([Rect2(a-Vector2.ONE*44,Vector2.ONE*88),"audio"])
    if inspecting:return
    var language=Rect2(x+553,123,94,57)
    bevel(language,10,Color("041d2ddc"),BRASS)
    text_at("VI" if port.english else "EN",language.get_center(),21,OCHRE)
    buttons.append([language,"language"])
    if port.coral:
        for i in 3:
            var b=Vector2(x+18,y-246+i*87)
            draw_circle(b,32,Color("061f31e6"))
            ring(b,32,Color("d1ab6c"))
            badge([0,5,9][i],b,43,OCHRE)
            buttons.append([Rect2(b-Vector2.ONE*43,Vector2.ONE*86),["shop_voyages","feats","shop_depot"][i]])
    else:button_box(Rect2(c.x-196,y-91,392,77),"Về chiến dịch  ·  Vịnh San Hô","switch",false,22)
    compass_frame(Rect2(x-31,y,694,672))
    var hname=Kit.HULLS[h]
    if port.coral:
        typeface(hname,Vector2(x+20,y+62),36,PAPER,-1)
        buttons.append([Rect2(x+6,y+18,363,116),"shop_roster"])
        tracked("BẬC  %d    /    %d CUNG THỦ"%[port.tiers[h],Kit.ARCHERS[h]],Vector2(x+21,y+111),16,OCHRE,1.4,-1)
        button_box(Rect2(x+390,y+36,233,88),"Xưởng tàu  ›","shop_fleet",false,23)
        fit(Kit.TRAITS[h],Vector2(c.x,y+161),597,21,ICE)
    else:
        for i in 2:button_box(Rect2(x+i*320,y+39,312,78),Kit.HULLS[i],"ship"+str(i),h==i,28)
        text_at(Kit.TRAITS[h],Vector2(c.x,y+151),23,PAPER)
    divider(Vector2(c.x,y+192),588)
    for i in 3:
        var item=port.kits[h][i]
        var row=Rect2(x+8,y+205+72*i,616,68)
        var mid=row.get_center()
        plate(row)
        gun_mark(mid+Vector2(-265,0),item,i==2)
        text_at(["Mạn trái","Mạn phải","Độc nhất"][i],mid+Vector2(-220,0),21,ICE,-1)
        var title=Kit.UNIQUE[item] if i==2 else Kit.GUN[item]+("  ◆" if port.grade[item] else "")
        if item<0:title="Trống  ·  Qua ải 3"
        fit(title,mid+Vector2(-62,0),299,24,PAPER,-1)
        typeface("›",mid+Vector2(269,-2),39,OCHRE)
        buttons.append([row,"slot"+str(i)])
    if port.coral:
        button_box(Rect2(x+6,y+423,305,70),"Kho trang bị","shop_outfit",false,22)
        button_box(Rect2(x+316,y+423,310,70),"Hải trình","shop_voyages",false,22)
        var stop=port.coral.selected
        var launch=Rect2(x+8,y+498,390,90)
        plate(launch,true)
        text_at("Ra khơi  ·  Ải %02d"%(stop+1),launch.get_center()-Vector2(0,16),25,INK,0,0)
        text_at(Coral.ROUTES[stop][0],launch.get_center()+Vector2(0,17),19,INK,0,0)
        buttons.append([launch,"short"])
        button_box(Rect2(x+405,y+498,219,90),"Hải đồ  ›","chart",false,24)
    else:
        button_box(Rect2(x+8,y+484,346,91),"Ra khơi  ·  3 phút","short",true,26)
        button_box(Rect2(x+360,y+484,264,91),"Săn trùm  ·  5–6′","king",false,23)
    var hand=Rect2(x+12,y+583,348,67)
    text_at("Bão pháo   ·   Tay "+("trái" if port.left_handed else "phải")+"   ›",hand.get_center(),21,OCHRE)
    buttons.append([hand,"hand"])
    var journal=Rect2(x+363,y+583,248,67)
    badge(0,journal.get_center()-Vector2(75,0),39,OCHRE)
    text_at("Nhật ký   ›",journal.get_center()+Vector2(22,0),22,OCHRE)
    buttons.append([journal,"journal"])

func route_map(story):
    buttons.clear()
    draw_rect(Rect2(Vector2.ZERO,bounds),Color("02111bed"))
    var y=c.y-558.
    var x=c.x-291.
    compass_frame(Rect2(x-47,y,676,1116))
    ribbon(Vector2(c.x,y+78),455,Coral.BOOK.SEAS[sea_index],33)
    sea_nav(y)
    var offset=10*sea_index
    fit("HẢI VỰC  %02d   ·   %s"%[sea_index+1,Coral.WATER[sea_index]],Vector2(c.x,y+153),570,20,ICE)
    var base=Vector2(x,y+206)
    var path=[Vector2(64,38),Vector2(211,26),Vector2(373,51),Vector2(516,98),Vector2(447,229),Vector2(276,207),Vector2(101,196),Vector2(64,342),Vector2(230,381),Vector2(437,382)]
    var water=[Color("5bc6b4"),Color("f2bb80"),Color("8b9bdf"),Color("ace9f9"),Color("ed8f5f"),Color("91a6cc"),Color("58d5fb"),Color("b392f1")][sea_index]
    for j in path.size():
        path[j]+=Vector2(16.*sin(j*1.73+sea_index),19.*cos(j*1.32+sea_index*2.))
    for j in 5:
        var center=base+[Vector2(326,127),Vector2(284,297),Vector2(118,110),Vector2(531,311),Vector2(29,242)][j]
        for k in 3:
            var patch=PackedVector2Array()
            for n in 22:
                var a=TAU*n/22.+.52*sea_index
                var p=Vector2.from_angle(a)*(1.+.26*sin(3.*a+j+sea_index)+.17*sin(5.*a+sea_index*.6))
                patch.append(center+p*Vector2(32,18)*(1.+k*.33))
            patch.append(patch[0])
            if not k:draw_colored_polygon(patch,Color(water,.23))
            draw_polyline(patch,Color(water,.36),1.45,true)
    for i in 9:
        var dir=path[i].direction_to(path[i+1])
        draw_dashed_line(base+path[i]+dir*40.,base+path[i+1]-dir*40.,OCHRE if i+offset<story.cleared else Color("527789"),3.,10.)
    for i in 10:
        var pos=base+path[i]
        var col=water if i+offset<story.cleared else (OCHRE if i+offset==story.cleared else Color("75919e"))
        var selected=i+offset==preview_stop
        draw_circle(pos,38,Color("051b27"))
        ring(pos,37,col,2.)
        if selected:
            ring(pos,46+2.*sin(g.clock*3.),OCHRE,2.)
            gem_at(pos-Vector2(0,46),7.,OCHRE)
        if i==9:
            fleet_icon(20+sea_index,pos,110,Color.WHITE)
        else:typeface("%02d"%(i+offset+1),pos,28,col)
        buttons.append([Rect2(pos-Vector2.ONE*51,Vector2.ONE*102),"stop"+str(i+offset)])
    divider(Vector2(c.x,y+664),542)
    var info=Coral.ROUTES[preview_stop]
    typeface("%02d   %s"%[preview_stop+1,info[0]],Vector2(c.x,y+719),34)
    var events=[]
    for id in info[5]:events.append(Coral.EVENTS[id])
    fit("   ›   ".join(events),Vector2(c.x,y+775),568,22,ICE)
    var length="5–6 phút" if preview_stop%10==9 else "3 phút"
    text_at(length+"    /    Bản vẽ chủ đạo · "+Kit.GUN[info[4]],Vector2(c.x,y+817),21)
    fit(("Đã nhận" if preview_stop<story.cleared else "Thắng lần đầu")+"  ·  "+story.gift(preview_stop),Vector2(c.x,y+868),570,23,OCHRE)
    button_box(Rect2(x,y+948,222,89),"Về cảng","back",false,23)
    if preview_stop<=story.cleared:
        button_box(Rect2(x+234,y+948,348,89),"Chọn ải %02d"%(preview_stop+1),"route",true)
    else:
        fit("Cần qua ải %02d"%preview_stop,Vector2(x+408,y+993),322,23,ICE)

func feats_book(story):
    buttons.clear()
    draw_rect(Rect2(Vector2.ZERO,bounds),Color("02111bed"))
    var y=c.y-524.
    var x=c.x-281.
    compass_frame(Rect2(x-55,y,672,1048))
    ribbon(Vector2(c.x,y+78),442,"Sổ chiến tích",38)
    sea_nav(y)
    fit(Coral.BOOK.SEAS[sea_index]+"    /    %d kim cương"%story.diamonds,Vector2(c.x,y+155),560,23,OCHRE)
    for i in 3:
        var pt=Vector2(x,y+206+i*172)
        var ready=story.owns(i+3)
        var col=OCHRE if ready else Color("71919d")
        seal([2,5,1][i],pt+Vector2(62,61),105,col)
        typeface(Coral.FEATS[i],pt+Vector2(139,21),27,PAPER,-1)
        text_at("%d/%d"%[story.feats[i],Coral.GOALS[i]],pt+Vector2(556,21),21,col,1)
        draw_rect(Rect2(pt+Vector2(141,60),Vector2(408,6)),Color("284253"))
        draw_rect(Rect2(pt+Vector2(141,60),Vector2(408.*story.feats[i]/Coral.GOALS[i],6)),MINT)
        text_at(("Đã mở" if ready else "Mở khóa")+"  ·  "+Coral.REWARDS[i],pt+Vector2(139,102),21,col,-1)
    divider(Vector2(c.x,y+715),535)
    fit("Hạ "+Coral.BOOK.BOSSES[sea_index]+" lần đầu với mỗi tàu",Vector2(c.x,y+763),560,22,PAPER)
    text_at("5 kim cương và 8 bản vẽ",Vector2(c.x,y+804),21,ICE)
    var h=g.dock.hull
    var won=story.medals[sea_index] & story.crown(sea_index,h)
    text_at(Kit.HULLS[h]+("  ·  Đã nhận" if won else "  ·  Chưa nhận"),Vector2(c.x,y+851),22,OCHRE if won else ICE)
    button_box(Rect2(x,y+897,265,84),"Về cảng","back")
    button_box(Rect2(x+273,y+897,291,84),"Chiến tích tàu","shop_records",false,22)

func sea_nav(y):
    for i in [-1,1]:
        var pos=Vector2(c.x+273*i,y+78)
        typeface("‹" if i<0 else "›",pos,49,OCHRE)
        buttons.append([Rect2(pos-Vector2(42,44),Vector2(84,88)),"shop_prevsea" if i<0 else "shop_nextsea"])

func armory(port):
    buttons.clear()
    draw_rect(Rect2(Vector2.ZERO,bounds),Color("02111bed"))
    var y=c.y-522.
    var x=c.x-289.
    compass_frame(Rect2(x-46,y,670,1044))
    ribbon(Vector2(c.x,y+78),482,"Vũ khí độc nhất",34)
    var active=port.kits[port.hull][2] if focus_slot==2 else port.extra[port.hull][7]
    for j in (5 if port.coral else 2):
        var i=j+unique_page*5
        var row=Rect2(x,y+152+j*132,578,126)
        plate(row)
        var pt=row.position+Vector2(22,36)
        fit(Kit.UNIQUE[i],pt,352,24,OCHRE if i==active else PAPER,-1)
        var status="Đang lắp" if i==active else "Lắp"
        if not port.available(focus_slot,i):
            status="Qua ải %02d"%Kit.UNLOCK[i] if Kit.UNLOCK[i]>0 else "Sổ chiến tích"
        elif port.coral and i==(port.kits[port.hull][2] if focus_slot==10 else port.extra[port.hull][7]):status="Đã dùng"
        else:buttons.append([row,"equip"+str(i)])
        fit(status,pt+Vector2(526,0),164,19,OCHRE,1)
        fit(Kit.DESC[i],pt+Vector2(0,50),530,20,ICE,-1)
    if port.coral:
        button_box(Rect2(x,y+821,154,72),"‹","shop_prevunique")
        button_box(Rect2(x+424,y+821,154,72),"›","shop_nextunique")
        text_at("%d  /  3"%(unique_page+1),Vector2(c.x,y+858),22)
    button_box(Rect2(x+117,y+909,344,79),"Về cảng","back")

func mark(p,label,col):
    var dir=(p-c).normalized()
    var lim=Vector2(c.x-34,c.y-164)
    var scale_xy=lim/dir.abs().max(Vector2(.001,.001))
    var pt=c+dir*minf(scale_xy.x,scale_xy.y)
    var right=dir.orthogonal()*10.
    draw_colored_polygon(PackedVector2Array([pt+dir*15.,pt-dir*9.+right,pt-dir*9.-right]),col)
    if label:text_at(label,pt-dir*46.,18,col)

func sea_ui(port):
    var screen=Rect2(20,130,bounds.x-40,bounds.y-246)
    var king=null
    if r.has("sweep") and r.sweep.has("tip"):
        var hook=g.project(r.sweep.tip,.5)
        var origin=g.project(g.player.p,.9)
        draw_dashed_line(origin,hook,OCHRE,4.,9.)
        draw_circle(hook,27,NAVY)
        gun_mark(hook,2,true)
    for e in g.enemies:
        var pt=g.project(e.p,5.6*e.size)
        if e.has("yielded"):
            if screen.has_point(pt):text_at("Đầu hàng",pt,18,ICE)
            continue
        var treasure=e.has("bullion")
        var cargo=e.has("merchant") or e.get("magazine",0.)>r.time
        var col=OCHRE if treasure or cargo else RED
        if e.boss:king=e
        if not screen.has_point(pt):
            if e.p.distance_to(g.player.p)<21. or e.boss or treasure:
                mark(pt,"Vàng" if treasure else ("Trùm" if e.boss else ""),col)
        elif not e.boss:
            draw_rect(Rect2(pt-Vector2(31,4),Vector2(62,8)),INK)
            draw_rect(Rect2(pt-Vector2(29,2),Vector2(58.*e.hp/e.max,4)),col)
            if treasure or e.role==8 or cargo:
                var tip="Vàng · %ds"%ceili(e.bullion-r.time) if treasure else Kit.GUN[e.manifest]
                if cargo:tip="Tàu buôn" if e.has("merchant") else "Thuốc súng"
                var name_pt=Vector2(clampf(pt.x,88.,bounds.x-88.),pt.y-22.)
                text_at(tip,name_pt,19,OCHRE)
    for box in r.loot:
        var pt=g.project(box.p,1.3)
        if box.has("rescue") or box.has("cache"):
            var label="Cứu hộ" if box.has("rescue") else "Kho báu"
            if not screen.has_point(pt):
                mark(pt,label,MINT)
                continue
            pt.y-=47. if box.has("rescue") else 0.
            text_at(label,pt-Vector2(0,35),20,MINT)
            if box.has("rescue"):chart_glyph("yard",pt,14.)
            else:gem_at(pt,12,OCHRE)
            continue
        if not screen.has_point(pt):continue
        if box.elite:
            text_at(Kit.GUN[box.gun]+" · 1s",Vector2(clampf(pt.x,110.,bounds.x-110.),pt.y),19,OCHRE)
            draw_arc(pt+Vector2(0,34),24,-PI*.5,-PI*.5+box.hold*TAU,36,OCHRE,5.,true)
        else:gem_at(pt,6.,OCHRE)
    for i in r.fork.size():
        var pt=g.project(r.fork[i])
        var col=RED if i else Color("96ffe9")
        var label="DỮ" if i else "ÊM"
        if not screen.has_point(pt):
            mark(pt,label,col)
            continue
        line(pt,pt-Vector2(0,78),PAPER,4.)
        var corner=pt-Vector2(73 if pt.x>bounds.x-88 else 2,81)
        draw_rect(Rect2(corner,Vector2(74,45)),col)
        text_at(label,corner+Vector2(37,22),21,INK,0,0)
        gem_at(pt,10,col)
    shade(Rect2(0,0,bounds.x,206),Color("02131dfa"),true)
    var hp=Vector2(41,105)
    draw_rect(Rect2(hp,Vector2(188,13)),INK)
    draw_rect(Rect2(hp+Vector2(2,2),Vector2(184.*g.player.hp/g.player.max,9)),MINT)
    text_at("Thân tàu  %d"%maxi(0,g.player.hp),hp-Vector2(0,25),20,PAPER,-1)
    var stage="Tầng %d"%r.floor if r.kind=="deep" else "Chặng %d/%d"%[r.stage,3 if g.boss_trip else 2]
    text_at("Thử lái" if r.kind=="demo" else stage,Vector2(c.x,78),23)
    text_at(time_label(ceilf(maxf(0.,60.-r.time)) if r.kind=="demo" else r.time),Vector2(c.x,111),23,OCHRE)
    text_at("%d kiện"%r.boxes,Vector2(bounds.x-133,95),22,OCHRE,1)
    var pause_pt=Vector2(bounds.x-73,93)
    draw_circle(pause_pt,36,NAVY)
    ring(pause_pt,35,BRASS)
    icon("pause",pause_pt,1.5)
    buttons.append([Rect2(pause_pt-Vector2.ONE*44,Vector2.ONE*88),"back"])
    if king:
        if king.has("parts"):
            for i in 3:
                var v=king.parts[i]
                var at=Vector2(c.x+140*(i-1),149)
                var name_part=Coral.PARTS[r.zone][i]
                text_at(name_part+("  %d"%ceili(v) if v else "  ×"),at,18,(MINT if i==r.get("marked_part",-1) else OCHRE) if v else Color("77929e"))
                if v:
                    var part_pos=king.p+Vector2.from_angle(king.dir)*[-1.85,0.,1.85][i]*king.size
                    gem_at(g.project(part_pos,1.5),6.,OCHRE)
        else:text_at("Vua Hải Tặc",Vector2(c.x,150),23,OCHRE)
        draw_rect(Rect2(c.x-191,168,382,11),INK)
        draw_rect(Rect2(c.x-190,169,380.*king.hp/king.max,9),RED)
    if r.contract>=0 and (not r.start or r.time<10.):
        var info=""
        if r.contract<3:info=port.cycle.GOALS[r.contract]+"   ·   "+port.cycle.LAWS[r.contract]
        if r.contract==3:info="Phá "+Coral.PARTS[r.zone][r.marked_part]+" trước khi hạ trùm"
        if r.contract==4:info=port.cycle.SEA_LAWS[r.weather]
        fit(info,Vector2(c.x,345),568,22,MINT)
    if not r.start:
        if r.kind=="demo":
            bevel(Rect2(c.x-303,198,606,164),14,Color("041b29df"),Color("957b57"))
            typeface(Kit.HULLS[g.pilot],Vector2(c.x,240),34)
            fit(Kit.TRAITS[g.pilot],Vector2(c.x,289),572,21,OCHRE)
            text_at("Thử 60 giây  ·  Không nhận thưởng",Vector2(c.x,332),20,ICE)
        elif port.coral:
            bevel(Rect2(c.x-261,198,522,129),14,Color("041b29df"),Color("957b57"))
            typeface(("Biển Vô Tận" if r.kind=="deep" else ("Thử thách ngày" if r.kind=="day" else "%02d   %s"%[r.stop+1,Coral.ROUTES[r.stop][0]])),Vector2(c.x,240),35)
            text_at(("Mỗi 5 tầng thêm một lời nguyền" if r.kind=="deep" else ("Sống sót 3 phút" if not g.boss_trip else "Hạ "+Coral.BOOK.BOSSES[r.zone])),Vector2(c.x,291),22,OCHRE)
        var here=Vector2(c.x,bounds.y*.68)
        bevel(Rect2(here-Vector2(293,66),Vector2(586,132)),13,Color("041c2bea"),BRASS,1.5)
        typeface("Kéo nửa dưới màn hình để lái",here-Vector2(0,21),30)
        text_at("Xoay mạn về phía địch để pháo tự bắn",here+Vector2(0,25),22,ICE)
    elif r.time<12. or r.fork or (r.loot and not r.boxes and r.time<30.):
        var hint="Bẻ lái gấp để né đòn" if r.time<6. else "Lướt sát đạn hoặc khép vòng để nạp Bão pháo"
        if r.loot and not r.boxes:hint="Lái qua kiện để nâng pháo trên một mạn"
        if r.fork:hint="Chọn cờ trong %ds  ·  Dữ nhận gấp đôi bản vẽ"%ceili(r.stage*r.phase_span-r.time)
        var tip=Vector2(c.x,bounds.y-(341 if r.units.size()>2 else 280))
        var w=font.get_string_size(loc(hint),HORIZONTAL_ALIGNMENT_LEFT,-1,21).x+38.
        bevel(Rect2(tip-Vector2(w*.5,24),Vector2(w,48)),9,Color("041c2bc4"),Color("eec38666"),1.)
        text_at(hint,tip,21)
    if drag_id>=0 and moved:
        draw_circle(anchor,84,Color("02172a4c"))
        ring(anchor,84,Color("f9edbf80"),2.)
        draw_circle(anchor+g.steer*83.,36,Color("f4c975b0"))
    var blast=Vector2(112 if port.left_handed else bounds.x-112,bounds.y-137)
    var diagram=Vector2(bounds.x-blast.x,blast.y)
    draw_circle(blast,78,NAVY)
    ring(blast,76,BRASS,2.)
    draw_arc(blast,69,-PI*.5,-PI*.5+.01+r.charge*.0627,72,OCHRE,7.,true)
    text_at("Bão pháo",blast-Vector2(0,15),21,PAPER)
    text_at("BẮN" if g.can_salvo() else "%d%%"%r.charge,blast+Vector2(0,17),24,OCHRE)
    if g.can_salvo():buttons.append([Rect2(blast-Vector2.ONE*78,Vector2.ONE*156),"blast"])
    diagram.x+=-10. if port.left_handed else 10.
    var rows=int(r.units.size()/2)-1
    var pad=rows*40
    bevel(Rect2(diagram-Vector2(100,62+pad),Vector2(200,124+pad)),18,Color("031c29ed"),BRASS,1.5)
    if rows>0:line(diagram-Vector2(82,58),diagram+Vector2(82,-58),Color("785d3a"),1.)
    icon("boat",diagram,1.05)
    for i in 2:
        var pt=diagram+Vector2(-57 if i==0 else 57,0)
        var hot=g.buff("slot"+str(i))
        var item=r.units[i]
        var reload=clampf(1.-r.cool[i]/maxf(.01,r.period[i]),0.,1.)
        text_at("TRÁI" if i==0 else "PHẢI",pt-Vector2(0,42),16,MINT if hot else PAPER)
        draw_arc(pt,24,-PI*.5,-PI*.5+TAU,36,Color("365464"),3.,true)
        draw_arc(pt,24,-PI*.5,-PI*.5+TAU*reload,36,MINT if hot else OCHRE,3.,true)
        draw_set_transform(pt,0.,Vector2.ONE*.7)
        gun_mark(Vector2.ZERO,item,false)
        draw_set_transform(Vector2.ZERO)
        for j in (4 if 14 in r.uniques else 3):
            var filled=j<r.boost[i]
            gem_at(pt+Vector2(19*(j-1),41),7,(MINT if hot else OCHRE) if filled else Color("3d5864"))
    if r.units.size()>2:
        for j in range(2,r.units.size()):
            var pos=diagram+Vector2(-58 if j%2==0 else 58,-79-39*int((j-2)/2))
            draw_set_transform(pos+Vector2(27 if j%2==0 else -27,0),0.,Vector2.ONE*.45)
            gun_mark(Vector2.ZERO,r.units[j],false)
            draw_set_transform(Vector2.ZERO)
            draw_circle(pos,16,NAVY)
            draw_arc(pos,14,-PI*.5,-PI*.5+TAU*(1.-clampf(r.cool[j]/maxf(.01,r.period[j]),0.,1.)),20,OCHRE,2.)
            text_at(str(r.boost[j]),pos,15,MINT if g.buff("slot"+str(j)) else PAPER)
    if "S" in r.sockets:
        var cd=ceili(r.timer.get("sail_cd",0.)-r.time)
        text_at("Buồm  %ds"%cd if cd>0 else "Chạm kép",diagram-Vector2(0,82+pad),19,OCHRE)

func report_panel(done):
    draw_rect(Rect2(Vector2.ZERO,bounds),Color("031725a4"))
    var x=c.x-274.
    var y=c.y-367.
    compass_frame(Rect2(x-54,y,656,734))
    seal(1 if done else 7,Vector2(c.x,y+96),112)
    var title=("Khải hoàn" if r.won else "Tàu đã chìm") if done else "Tạm dừng"
    ribbon(Vector2(c.x,y+201),430,title,43)
    text_at("%s    /    %d tàu hạ    /    %d kiện"%[time_label(r.time),r.kills,r.boxes],Vector2(c.x,y+294),24)
    text_at("%d lướt sát    ·    %d khép vòng    ·    %d Bão pháo"%[r.grazes,r.loops,r.salvos],Vector2(c.x,y+345),21,ICE)
    if r.kind=="demo":
        typeface(Kit.HULLS[g.pilot],Vector2(c.x,y+426),34,OCHRE)
        fit("Thử 60 giây  ·  Không nhận thưởng",Vector2(c.x,y+485),520,21,ICE)
        button_box(Rect2(x,y+553,260,86),"Thử lại" if done else "Tiếp tục","again" if done else "back",true,23)
        button_box(Rect2(x+274,y+553,274,86),"Về xưởng","home",false,23)
        return
    if done and g.dock.coral:
        campaign_result(x,y)
        return
    var log_entry="Hạ đầu  %s     /     Nhặt đầu  %s"%[time_label(r.first_sink) if r.has("first_sink") else "–",time_label(r.first_pickup) if r.has("first_pickup") else "–"]
    text_at(log_entry,Vector2(c.x,y+379),18,ICE)
    if done:
        typeface("+%d vàng    ·    +%d bản vẽ"%[r.paid,r.blue.reduce(func(a,b):return a+b,0)],Vector2(c.x,y+424),30,OCHRE)
        var next=-1
        for i in 4:
            if g.dock.grade[i]==0 and (next<0 or g.dock.prints[i]>g.dock.prints[next]):next=i
        var status="Đã chuyển về cảng"
        if next>=0:
            var missing=12-g.dock.prints[next]
            status=Kit.GUN[next]+("  ·  Còn thiếu %d bản vẽ để lên Lam"%missing if missing>0 else "  ·  Đủ bản vẽ lên Lam")
        if not r.won:status="Giữ mọi bản vẽ và một nửa vàng"
        fit(status,Vector2(c.x,y+466),560,21,ICE)
    else:
        button_box(Rect2(x,y+396,548,79),"Bão pháo bên "+("trái" if g.dock.left_handed else "phải")+"   ›","hand")
    button_box(Rect2(x,y+507,548,87),"Ra khơi lần nữa" if done else "Tiếp tục","again" if done else "back",true)
    button_box(Rect2(x,y+602,548,78),"Về cảng" if done else "Bỏ chuyến và về cảng","home",false,23)


func campaign_result(x,y):
    var story=g.dock.coral
    fit("Ải %02d   ·   %s"%[r.stop+1,Coral.ROUTES[r.stop][0]],Vector2(c.x,y+384),545,23,OCHRE)
    var reward="+%d vàng    /    +%d bản vẽ"%[r.paid,r.blue.reduce(func(a,b):return a+b,0)]
    text_at(reward,Vector2(c.x,y+429),24)
    var status="Giữ bản vẽ và nửa vàng" if not r.won else "Đã hoàn thành Vực Thẳm"
    if r.won and r.stop<79:status="Ải kế tiếp  ·  "+Coral.ROUTES[r.stop+1][0]
    if r.gifts:status=("Đã nhận   ·   " if r.kind=="story" else "")+"   /   ".join(r.gifts)
    fit(status,Vector2(c.x,y+470),564,21,MINT)
    var help="Xem chiến tích và trang bị mới ở cảng"
    if r.contract>=0:help=["Truy nã","Truy nã","Truy nã","Đại trùm","Mùa biển"][r.contract]
    elif r.kind!="story":help="Thử thách ngày" if r.kind=="day" else "Biển Vô Tận"
    elif not r.won and story.losses>=2:help=story.tip(r.stop)
    else:
        var closest=-1
        for i in 4:
            if not g.dock.available(0,i) or g.dock.grade[i]>=g.dock.grade_cap():continue
            var missing=Kit.COST[g.dock.grade[i]]-g.dock.prints[i]
            if closest<0 or missing<closest:
                closest=maxi(0,missing)
                help=Kit.GUN[i]+"   ·   "+("Cần thêm %d bản vẽ"%missing if missing>0 else "Nâng "+Kit.QUALITY[g.dock.grade[i]+1])
    fit(help,Vector2(c.x,y+511),558,20,ICE)
    var advance=r.won and r.stop<79 and r.kind=="story"
    if r.contract>=0 and not g.dock.cycle.allowed(r.contract):
        text_at("Đã nhận thưởng",Vector2(x+131,y+592),21,OCHRE)
    else:button_box(Rect2(x,y+551,263,86),"Chơi lại","again",not advance,24)
    button_box(Rect2(x+274,y+551,274,86),"Chuẩn bị ải %d"%(r.stop+2) if advance else "Về cảng","continue" if advance else "home",advance,23)
    if advance:
        text_at("Về cảng",Vector2(c.x,y+668),21,OCHRE)
        buttons.append([Rect2(x+130,y+641,288,57),"home"])

func gun_mark(pt,kind,unique):
    if unique:
        if kind<0:
            ring(pt,19,ICE)
            return
        if kind>1:
            if kind==2:
                line(pt-Vector2(0,18),pt+Vector2(0,19),OCHRE,4.)
                ring(pt-Vector2(0,18),5,OCHRE,3.)
                line(pt-Vector2(12,8),pt+Vector2(12,-8),PAPER,3.)
                draw_arc(pt,20,.17,PI-.17,24,OCHRE,4.,true)
            else:badge([3,6,1,5,2,1,4,6,3,7,5,0][kind-3],pt,47,OCHRE)
            return
        if kind:
            for j in 6:
                var ray=Vector2.from_angle(PI*j/3.)
                line(pt,pt+ray*22.,ICE,3.)
                for s in [-1,1]:line(pt+ray*16.,pt+ray.rotated(s*.52)*11.,ICE,2.)
        else:
            draw_colored_polygon(PackedVector2Array([pt+Vector2(-16,4),pt+Vector2(-10,-10),pt+Vector2(-4,-4),pt+Vector2(2,-24),pt+Vector2(16,2),pt+Vector2(12,15),pt+Vector2(0,21),pt+Vector2(-12,15)]),Color("ee8a3a"))
            gem_at(pt+Vector2(0,8),9.,PAPER)
        return
    var axis=Vector2.from_angle(-1.15 if kind==3 else -.53)
    for k in (3 if kind==1 else 1):
        var base=pt+axis.orthogonal()*7.*(k-1 if kind==1 else 0)
        line(base-axis*14.,base+axis*17.,OCHRE,[13,4,15,20][kind])
    var rim=pt+axis*14.
    line(rim-axis.orthogonal()*11.,rim+axis.orthogonal()*11.,PAPER,4.)
    draw_circle(pt+Vector2(-6,9),11,INK)
    ring(pt+Vector2(-6,9),9.,OCHRE,3.)
    if kind==2:
        for j in 3:draw_circle(pt+axis.rotated((j-1)*.34)*26.,3.,PAPER)


func log_time(t):
    return time_label(t) if t>=0 else "–"

func logbook(rows):
    buttons.clear()
    draw_rect(Rect2(Vector2.ZERO,bounds),Color("02111bd9"))
    var y=c.y-529.
    var x=c.x-279.
    compass_frame(Rect2(x-56,y,670,1058))
    ribbon(Vector2(c.x,y+79),454,"Nhật ký hải trình",38)
    if not rows:
        seal(1,c-Vector2(0,112),186)
        typeface("Chưa có chuyến đi",c+Vector2(0,60),35)
        text_at("10 chuyến gần nhất sẽ được lưu trên máy.",c+Vector2(0,128),22,ICE)
    else:
        var entry=rows[rows.size()-1-page]
        var caption=["Thất bại","Khải hoàn","Bỏ chuyến"][entry.result]
        typeface(caption,Vector2(c.x,y+164),36,OCHRE)
        text_at("%s    ·    %s    ·    %s"%[entry.stamp,Kit.HULLS[entry.hull],"Tay trái" if entry.left else "Tay phải"],Vector2(c.x,y+220),22)
        fit(entry.kit,Vector2(c.x,y+261),570,21,ICE)
        divider(Vector2(c.x,y+305),555)
        var names=["Thời gian","Hạ tàu đầu","Nhặt kiện đầu","Tàu hạ","Kiện đồ","Gặp trùm","Lướt sát","Khép vòng","Bão pháo"]
        var values=[time_label(entry.duration),log_time(entry.first),log_time(entry.pickup),entry.kills,entry.boxes,log_time(entry.boss),entry.grazes,entry.loops,entry.salvos]
        for i in 9:
            var pt=Vector2(c.x+(i%3-1)*189,y+349+int(i/3)*81)
            text_at(names[i],pt,19,ICE)
            text_at(str(values[i]),pt+Vector2(0,35),26,PAPER)
        divider(Vector2(c.x,y+584),555)
        fit(entry.path,Vector2(c.x,y+622),565,22,OCHRE)
        fit(entry.reward,Vector2(c.x,y+659),565,21,PAPER)
        var next=["Chưa ghi nhận chuyến tiếp","Bấm ra khơi lần nữa","Ra khơi lại từ cảng"][entry.next]
        if entry.result==2:next="Dừng trước khi kết thúc"
        text_at(next,Vector2(c.x,y+705),22,ICE)
        if entry.fps:
            var stats="%d FPS  ·  P95 %s ms  ·  Chậm nhất %d ms"%[entry.fps,"≥1000" if entry.p95==1000 else str(entry.p95),entry.peak]
            fit(stats,Vector2(c.x,y+753),560,19,ICE)
        if page+1<rows.size():button_box(Rect2(x,y+803,203,81),"‹  Cũ hơn","older",false,22)
        if page>0:button_box(Rect2(x+355,y+803,203,81),"Mới hơn  ›","newer",false,22)
        text_at("%d / %d"%[page+1,rows.size()],Vector2(c.x,y+845),21,ICE)
    button_box(Rect2(x+100,y+904,358,90),"Về cảng","back")


func feedback(label):
    msg=label
    msg_until=g.clock+1.55
    if g.d.sound and g.sfx:g.sfx[3].play()

func workshop(action_id,n):
    var port=g.dock
    var h=port.hull
    var story=port.coral
    var lens=g.studio
    match action_id:
        "fleet":
            roster_rank=0
            sheet="fleet"
            lens.change(g,h)
        "roster":
            roster_rank=0
            sheet="roster"
        "previous","next":
            var rank=lens.preview_tier if lens.preview_tier else roster_rank
            lens.change(g,posmod(lens.display+(-1 if action_id=="previous" else 1),Kit.HULLS.size()))
            lens.preview_tier=rank if rank!=port.tiers[lens.display] else 0
            lens.hold=2.
        "inspect":
            roster_rank=0
            lens.preview_tier=0 if lens.preview_tier else mini(5,port.tiers[lens.display]+1)
            lens.hold=0.
        "upgrade":
            if port.tier_up(lens.display):
                roster_rank=0
                lens.change(g,lens.display)
                lens.level_at=g.clock
                feedback("Đã nâng bậc %d"%port.tiers[lens.display])
        "choose":
            if port.owned(lens.display):
                port.hull=lens.display
                g.home()
        "test":
            g.try_at_sea()
            return
        "sample":lens.fire_sample(g)
        "mount":
            if not port.available(focus_slot,candidate):return
            if story:
                port.tuning[h][lens.aim*2]=preview_barrel
                port.tuning[h][lens.aim*2+1]=preview_priority
            select_item("equip"+str(candidate))
            return
        "barrel","priority":
            if story.cleared<31:
                feedback("Tinh chỉnh mở sau ải 31")
                return
            if action_id=="barrel":preview_barrel=(preview_barrel+1)%3
            else:preview_priority=(preview_priority+1)%3
            return
        "rank":
            if port.upgrade(candidate):
                lens.fire_sample(g)
                feedback("Đã nâng "+Kit.QUALITY[port.grade[candidate]])
        "branch":port.fork[candidate]=1-port.fork[candidate]
        "prevsea","nextsea":
            sea_index=posmod(sea_index+(-1 if action_id=="prevsea" else 1),8)
            preview_stop=clampi(story.cleared,sea_index*10,sea_index*10+9)
        "prevunique","nextunique":unique_page=posmod(unique_page+(-1 if action_id=="prevunique" else 1),3)
        "outfit","voyages","depot","records","orders":
            if story:port.cycle.roll(story.today())
            sheet=action_id
        "awaken":
            var id=port.kits[h][2]
            if port.cycle.enhance(id):feedback("Thức tỉnh  ·  Nhặt kiện thêm khiên")
        "season":
            if port.cycle.sail:port.skin=0 if port.skin==4 else 4
        "arrow":port.arrow=(port.arrow+1)%(3 if story.cleared>=43 else (2 if story.cleared>=16 else 1))
        "arank":
            var cost=Kit.COST[port.arrow_grade]
            if port.arrow_grade<port.grade_cap() and port.prints[1]>=cost:
                port.prints[1]-=cost
                port.arrow_grade+=1
                feedback("Tên "+Kit.QUALITY[port.arrow_grade])
        "store":
            port.preset=[port.kits[h].duplicate(),port.extra[h].duplicate(),port.tuning[h].duplicate()]
            feedback("Đã lưu bộ mẫu")
        "apply":
            if port.preset:
                port.apply_template()
                feedback("Đã áp bộ mẫu")
        "day","deep":g.sail(false,-1,action_id)
        "gold":
            if story.diamonds>=3:
                story.diamonds-=3
                port.gold+=120
                feedback("+120 vàng")
        "skin":
            if not (port.skins & 1):
                if port.gold<750:return
                port.gold-=750
                port.skins|=1
            port.skin=0 if port.skin==2 else 2
        "moon":
            if story.depth>=5:port.skin=0 if port.skin==1 else 1
        "solar":
            if not (port.skins & 2):
                if story.diamonds<10:return
                story.diamonds-=10
                port.skins|=2
            port.skin=0 if port.skin==3 else 3
        _:
            if action_id.begins_with("compare"):
                roster_rank=0 if roster_rank==n else n
                return
            if action_id.begins_with("tier"):
                roster_rank=n
                lens.preview_tier=n if n!=port.tiers[lens.display] else 0
                lens.hold=2.
                lens.velocity=0.
                return
            elif action_id.begins_with("view"):
                var rank=roster_rank if sheet=="roster" else 0
                sheet="fleet"
                lens.change(g,n)
                lens.preview_tier=rank if rank!=port.tiers[n] else 0
            elif action_id.begins_with("order"):g.sail(false,-1,action_id)
            elif action_id.begins_with("gun"):
                candidate=n
                lens.hold=0.
                lens.velocity=0.
            elif action_id.begins_with("tool"):
                if ["B","T","S"][n] in Kit.sockets(h,port.tiers[h]) and story.cleared>=[14,13,17][n]:port.extra[h][4+n]=1-port.extra[h][4+n]
            elif action_id.begins_with("print") and story.diamonds>=2 and port.available(0,n):
                story.diamonds-=2
                port.prints[n]+=5
                feedback("+5 bản vẽ "+Kit.GUN[n])
    g.persist()

func fleet(port):
    var lens=g.studio
    var h=lens.display
    var tier=port.tiers[h]
    var compare=lens.preview_tier
    var next_tier=compare if compare else mini(5,tier+1)
    var x=c.x-306.
    var y=bounds.y-648.
    var own=port.owned(h)
    var cost=port.price(h)
    var ready=own and next_tier==tier+1 and tier<port.tier_cap()
    var col=OCHRE if own else ICE
    for sign_x in [-1,1]:
        var point=Vector2(c.x+sign_x*297,(y+106)*.5)
        draw_circle(point,37,Color("041825e8"))
        ring(point,36,BRASS)
        typeface("‹" if sign_x<0 else "›",point-Vector2(0,3),47,OCHRE)
        buttons.append([Rect2(point-Vector2.ONE*48,Vector2.ONE*96),"shop_previous" if sign_x<0 else "shop_next"])
    shade(Rect2(0,y-112,bounds.x,117),Color("02141fdd"),true,true)
    var count_box=Rect2(c.x+68,y-93,234,72)
    bevel(count_box,10,Color("061b29ef"),BRASS)
    for j in 4:
        draw_rect(Rect2(count_box.position+Vector2(20+14*(j%2),23+14*int(j/2)),Vector2(10,10)),OCHRE)
    text_at("Đội tàu  ·  %02d/20"%(h+1),count_box.get_center()+Vector2(19,0),20,OCHRE)
    buttons.append([count_box,"shop_roster"])
    button_box(Rect2(c.x-302,y-93,216,72),"Thử lái  ·  60s","shop_test",false,21)
    fit("Kéo để xoay",Vector2(c.x-9,y-55),137,18,PAPER)
    compass_frame(Rect2(x-39,y,690,622))
    typeface(Kit.HULLS[h],Vector2(x+15,y+66),37,PAPER,-1)
    for i in 5:
        var center=Vector2(x+332+61*i,y+69)
        var color=MINT if compare==i+1 else (OCHRE if i+1==tier else Color("66818a"))
        var selected=compare==i+1 or (not compare and i+1==tier)
        bevel(Rect2(center-Vector2(27,24),Vector2(54,48)),9,Color("193e47") if selected else NAVY,color,2. if selected else 1.)
        text_at(["I","II","III","IV","V"][i],center,21,color if selected or i>=tier else OCHRE)
        buttons.append([Rect2(center-Vector2(30,36),Vector2(60,72)),"shop_tier"+str(i+1)])
    fit(Kit.TRAITS[h],Vector2(c.x,y+123),590,22,ICE)
    divider(Vector2(c.x,y+161),564)
    var shown=compare if compare else tier
    var stats=["Chiều dài","Thân tàu","Tốc độ","Pháo","Ô lắp"]
    var values=[]
    for rank in [tier,shown if compare else next_tier]:
        values.append(["%.1f m"%Kit.meters(h,rank),str(port.health(h,rank)),"%d%%"%(100+port.speed_bonus(h,rank)),str(2*Kit.pairs(h,rank)),str(Kit.slot_count(h,rank))])
    for i in 5:
        var pt=Vector2(x+61+122*i,y+197)
        fit(stats[i],pt,116,19,ICE)
        var changed=values[0][i]!=values[1][i]
        var accent=MINT if next_tier>tier else OCHRE
        var index=int(compare!=0)
        typeface(values[index][i],pt+Vector2(0,40),27,accent if compare and changed else PAPER)
        if changed:
            text_at(("‹  " if compare else "›  ")+values[1-index][i],pt+Vector2(0,76),18,ICE if compare else accent)
    var slots=["%d cung thủ"%Kit.ARCHERS[h]]
    for i in 4:
        if ["B","T","S","U"][i] in Kit.sockets(h,shown):slots.append(["Mũi","Đuôi","Buồm","Độc nhất II"][i])
    var fitting=["Dáng nguyên bản","Đai giáp đồng","Thêu buồm và cờ đuôi","Đèn lái và giáp mũi","Vương miện và cờ chiến"][shown-1]
    fit("Bậc "+Kit.ROMAN[shown-1]+"    /    "+fitting,Vector2(c.x,y+318),570,22,MINT if compare else OCHRE)
    fit("   ·   ".join(slots),Vector2(c.x,y+352),572,18,ICE)
    if tier<5 or compare:
        button_box(Rect2(x+9,y+381,251,81),"Xem hiện tại" if compare else "Xem bậc %d"%next_tier,"shop_inspect",false,22)
    if ready and port.gold>=cost:
        button_box(Rect2(x+265,y+381,342,81),"Nâng  ·  %d vàng"%cost,"shop_upgrade",false,22)
    else:
        var why=port.requirement(h) if not own else ("Bậc tối đa" if tier==5 else ("Cần %d vàng"%cost if ready else "Mở sau ải %d"%(20*tier)))
        if compare and own and compare!=tier+1:why="Bậc hiện tại  ·  %d"%tier
        var wide=tier==5 and not compare
        fit(why,Vector2(c.x if wide else x+433,y+421),490 if wide else 334,21,col)
    button_box(Rect2(x+9,y+481,251,86),"Về cảng","back",false,23)
    if own:button_box(Rect2(x+265,y+481,342,86),"Đang dùng" if port.hull==h else "Chọn tàu","shop_choose",true)
    else:button_box(Rect2(x+265,y+481,342,86),"Cách mở tàu","shop_records",false,22)

func gunnery(port):
    var lens=g.studio
    var idx=lens.aim
    var gun=candidate
    var rank=port.grade[gun]
    var x=c.x-302.
    var y=bounds.y-678.
    var active=port.gun_at(idx)
    var ready=port.available(focus_slot,gun)
    var pt=lens.focus
    var col=OCHRE if active==gun else MINT
    if pt.y>110 and pt.y<y-80:
        var pulse=.5+.5*sin(g.clock*4.)
        for j in 4:
            draw_arc(pt,36.+pulse*4.,j*PI*.5+.19,(j+1)*PI*.5-.19,14,col,3.,true)
        var tag=Vector2(clampf(pt.x+157,208.,bounds.x-122.),clampf(pt.y-115,149.,y-114))
        line(pt+Vector2(30,-30),tag,col,2.)
        bevel(Rect2(tag-Vector2(105,26),Vector2(210,52)),8,NAVY,col)
        fit("Mạn "+("trái" if idx%2==0 else "phải")+"  ·  %d"%(int(idx/2)+1),tag,193,20,col)
    button_box(Rect2(c.x-112,y-95,224,71),"Bắn thử","shop_sample",false,23)
    compass_frame(Rect2(x-43,y,690,651))
    for i in 4:
        var mid=Vector2(x+77+i*150,y+94)
        var box=Rect2(mid-Vector2(71,59),Vector2(142,118))
        bevel(box,10,Color("163948") if gun==i else Color("041925"),OCHRE if gun==i else Color("355262"),2.)
        gun_mark(mid-Vector2(0,17),i,false)
        fit(Kit.GUN[i],mid+Vector2(0,32),130,19,OCHRE if gun==i else ICE)
        if i==active:gem_at(mid+Vector2(53,-42),7,MINT)
        buttons.append([box,"shop_gun"+str(i)])
    var old_barrel=port.tuning[port.hull][idx*2] if port.coral else 0
    var barrel=preview_barrel
    var priority=preview_priority
    var changed=port.coral and (old_barrel!=barrel or priority!=port.tuning[port.hull][idx*2+1])
    var power=Kit.POWER[gun]*Kit.MULT[rank]*(1.25 if rank==3 and not port.fork[gun] else 1.)
    var reload=Kit.RELOAD[gun]*[1.,1.17,.78][barrel]*(.78 if rank==3 and port.fork[gun] else 1.)
    var reach=Kit.REACH[gun]*[1.,1.22,.8][barrel]
    fit(Kit.QUALITY[rank]+"   ·   "+Kit.DETAILS[gun],Vector2(c.x,y+193),550,23,PAPER)
    var orange=port.grade[active]==3
    var previous=[Kit.POWER[active]*Kit.MULT[port.grade[active]]*(5 if active==2 else 1)*(1.25 if orange and not port.fork[active] else 1.),
        Kit.RELOAD[active]*[1.,1.17,.78][old_barrel]*(.78 if orange and port.fork[active] else 1.),
        Kit.REACH[active]*[1.,1.22,.8][old_barrel]]
    for i in 3:
        var pos=Vector2(x+100+202*i,y+241)
        text_at(["Sát thương","Nạp đạn","Tầm bắn"][i],pos,19,ICE)
        var delta=([power*(5 if gun==2 else 1),reload,reach][i]-previous[i])*(-1 if i==1 else 1)
        var value=["%s%s"%[str(snappedf(power,.1)).trim_suffix(".0")," ×5" if gun==2 else ""],"%.2f s"%reload,"%.1f"%reach][i]
        typeface(value,pos+Vector2(0,43),29,PAPER if absf(delta)<.01 else (MINT if delta>0 else Color("ff9983")))
    if port.coral:
        button_box(Rect2(x+5,y+326,294,72),["Nòng tiêu chuẩn","Nòng dài","Nòng ngắn"][barrel]+"  ›","shop_barrel",false,20)
        button_box(Rect2(x+305,y+326,294,72),["Gần nhất","Yếu nhất","Bộ phận trùm"][priority]+"  ›","shop_priority",false,20)
    if not ready:
        text_at("Mở sau ải %02d"%[0,1,11,21][gun],Vector2(c.x,y+457),23,ICE)
    elif rank==3:
        button_box(Rect2(x+40,y+413,524,79),"Nhánh  ·  "+("Nạp nhanh  ›" if port.fork[gun] else "Tăng sát thương  ›"),"shop_branch",false,22)
    elif rank<port.grade_cap():
        var projected=Kit.POWER[gun]*Kit.MULT[rank+1]*(1.25 if rank==2 else 1.)
        var change="%s  ›  %s%s"%[str(snappedf(power,.1)).trim_suffix(".0"),str(snappedf(projected,.1)).trim_suffix(".0")," ×5" if gun==2 else ""]
        fit("Sát thương  "+change,Vector2(x+145,y+438),277,19,MINT)
        text_at("%d / %d bản vẽ"%[port.prints[gun],Kit.COST[rank]],Vector2(x+145,y+471),20,OCHRE)
        if port.prints[gun]>=Kit.COST[rank]:button_box(Rect2(x+301,y+414,298,78),"Nâng "+Kit.QUALITY[rank+1],"shop_rank",false,22)
        else:text_at("Cần thêm %d"%(Kit.COST[rank]-port.prints[gun]),Vector2(x+445,y+454),21,ICE)
    else:text_at("Đã đạt trần phẩm hiện tại",Vector2(c.x,y+457),22,ICE)
    button_box(Rect2(x+5,y+514,264,86),"Về cảng","back",false,23)
    if not ready and port.coral:button_box(Rect2(x+274,y+514,325,86),"Thử trên biển","shop_test",true,22)
    if ready:button_box(Rect2(x+274,y+514,325,86),"Lưu tinh chỉnh" if active==gun and changed else ("Đang lắp" if active==gun else "Lắp pháo"),"shop_mount",true)

func folio_page(title):
    buttons.clear()
    draw_rect(Rect2(Vector2.ZERO,bounds),Color("02111bed"))
    var y=c.y-522.
    compass_frame(Rect2(c.x-335,y,670,1044))
    ribbon(Vector2(c.x,y+78),488,title,35)
    button_box(Rect2(c.x-158,y+906,316,80),"Về cảng","back",false,23)
    return y

func outfit(port):
    var h=port.hull
    var y=folio_page("Kho trang bị")
    var x=c.x-283.
    for j in 6:
        var i=j if j<2 else j+1
        var pos=Vector2(x+286*(j%2),y+145+int(j/2)*76)
        var need=Kit.gun_tier(h,int(j/2))
        if need>5:continue
        if not port.slot_open(i):
            plate(Rect2(pos,Vector2(280,72)))
            fit(("Trái " if j%2==0 else "Phải ")+str(int(j/2)+1)+"  ·  Bậc "+Kit.ROMAN[need-1],pos+Vector2(140,36),245,19,Color("8b9ea5"))
            continue
        var label=("Trái " if j%2==0 else "Phải ")+str(int(j/2)+1)+"  ·  "+Kit.GUN[port.gun_at(j)]
        button_box(Rect2(pos,Vector2(280,72)),label,"slot"+str(i),false,20)
    var slots=Kit.sockets(h,port.tiers[h])
    var tools=[["Mũi đâm","Pháo mũi"],["Mìn","Phao mồi"],["Lướt né","Căng gió"]]
    for j in 3:
        var need=Kit.tool_tier(h,["B","T","S"][j])
        if need>5:continue
        if need>port.tiers[h]:
            fit(["Mũi","Đuôi","Buồm"][j]+"  ·  "+Kit.ROMAN[need-1],Vector2(x+93+j*189,y+426),177,19,ICE)
            continue
        var label=tools[j][port.extra[h][4+j]]
        var next=[14,13,17][j]
        button_box(Rect2(x+j*189,y+390,187,71),label+("  ›" if port.coral.cleared>=next else ""),"shop_tool"+str(j),false,19)
    button_box(Rect2(x,y+476,279,75),"Độc nhất I","slot2",false,22)
    if "U" in slots:button_box(Rect2(x+286,y+476,279,75),"Độc nhất II","slot10",false,22)
    elif "U" in Kit.SLOTS[h]:fit("Độc nhất II  ·  Bậc V",Vector2(x+426,y+513),270,19,ICE)
    divider(Vector2(c.x,y+581),512)
    button_box(Rect2(x,y+606,277,75),Kit.ARROW[port.arrow]+"  ›","shop_arrow",false,21)
    var rank=port.arrow_grade
    button_box(Rect2(x+286,y+606,279,75),("Nâng "+Kit.QUALITY[rank+1] if rank<port.grade_cap() else Kit.QUALITY[rank]),"shop_arank",false,21)
    fit("Bản vẽ Liên thanh  ·  %d / %d"%[port.prints[1],Kit.COST[rank]] if rank<port.grade_cap() else "Tên dùng chung cho mọi tàu",Vector2(c.x,y+716),550,20,ICE)
    button_box(Rect2(x,y+773,279,78),"Lưu bộ mẫu","shop_store",false,22)
    if port.preset:button_box(Rect2(x+286,y+773,279,78),"Áp bộ mẫu","shop_apply",false,22)

func voyages(port):
    var y=folio_page("Hải trình")
    var story=port.coral
    var day=story.today()
    var x=c.x-278.
    button_box(Rect2(x,y+158,556,84),"Hải đồ   ·   %d/80 ải"%story.cleared,"chart",true)
    button_box(Rect2(x,y+252,556,77),"Sổ chiến tích","feats",false,23)
    divider(Vector2(c.x,y+365),535)
    fit("Thử thách ngày"+("   ·   "+story.title() if story.daily_wins else ""),Vector2(c.x,y+412),554,28,PAPER)
    fit("%s   /   %s và %s"%[Kit.HULLS[day%20],Kit.GUN[day%4],Kit.GUN[(day+1)%4]],Vector2(c.x,y+460),539,20,ICE)
    fit("Kỷ lục hôm nay  %d   ·   %d ngày thắng"%[story.daily_best if story.daily_day==day else 0,story.daily_wins],Vector2(c.x,y+500),540,20,OCHRE)
    button_box(Rect2(x,y+540,556,81),"Ra khơi  ·  Cùng chỉ số","shop_day",false,23)
    if story.cleared>=80:button_box(Rect2(x,y+649,556,81),"Biển Vô Tận  ·  Kỷ lục %d"%story.depth,"shop_deep",false,23)
    else:text_at("Hạ Leviathan để mở Biển Vô Tận",Vector2(c.x,y+691),22,ICE)
    if story.cleared>=80:
        button_box(Rect2(x,y+771,271,78),"Chơi tự do","switch",false,21)
        button_box(Rect2(x+281,y+771,275,78),"Truy nã và mùa","shop_orders",false,21)
    else:button_box(Rect2(x,y+771,556,78),"Chơi thử tự do","switch",false,22)

func depot(port):
    var y=folio_page("Kho báu")
    var x=c.x-275.
    var story=port.coral
    typeface("%d vàng    ·    %d kim cương"%[port.gold,story.diamonds],Vector2(c.x,y+173),27,OCHRE)
    button_box(Rect2(x,y+219,550,78),"3 kim cương   ›   120 vàng","shop_gold",false,22)
    text_at("2 kim cương đổi 5 bản vẽ",Vector2(c.x,y+341),23,ICE)
    for i in 4:
        if port.available(0,i):button_box(Rect2(x+(i%2)*278,y+385+int(i/2)*74,270,71),Kit.GUN[i],"shop_print"+str(i),false,21)
    divider(Vector2(c.x,y+572),532)
    button_box(Rect2(x,y+602,550,75),"Buồm Đỏ   ·   "+("Đổi màu" if port.skins & 1 else "750 vàng"),"shop_skin",false,21)
    button_box(Rect2(x,y+685,550,75),"Buồm Mặt Trời   ·   "+("Đổi màu" if port.skins & 2 else "10 kim cương"),"shop_solar",false,21)
    button_box(Rect2(x,y+768,550,75),"Buồm Ánh Trăng   ·   "+("Đổi màu" if story.depth>=5 else "Vượt tầng 5"),"shop_moon",false,21)

func records_book(port):
    var y=folio_page("Chiến tích tàu")
    for i in 4:
        var h=[6,12,14,18][i]
        var pos=Vector2(c.x,y+201+i*157)
        typeface(Kit.HULLS[h],pos,30,OCHRE if port.owned(h) else PAPER)
        fit("Đã nhận" if port.owned(h) else port.requirement(h),pos+Vector2(0,49),532,21,ICE)
        divider(pos+Vector2(0,98),495)
    text_at("Tàu còn lại mở theo ải trên hải đồ",Vector2(c.x,y+844),21,ICE)

func orders(port):
    var y=folio_page("Truy nã và mùa")
    var x=c.x-280.
    var cycle=port.cycle
    for i in 3:
        var box=Rect2(x,y+140+88*i,560,83)
        plate(box)
        var pt=box.position+Vector2(19,25)
        text_at(cycle.GOALS[i]+"  ·  "+cycle.LAWS[i],pt,20,PAPER,-1)
        text_at("24 bản vẽ "+Kit.GUN[cycle.gun(i)],pt+Vector2(0,33),18,ICE,-1)
        text_at("Săn  ›" if cycle.allowed(i) else "Đã nhận",pt+Vector2(522,16),20,OCHRE,1)
        if cycle.allowed(i):buttons.append([box,"shop_order"+str(i)])
    var zone=cycle.target()
    typeface("Đại trùm tuần",Vector2(c.x,y+454),29)
    var label=Coral.BOOK.BOSSES[zone]+"   ·   Phá "+Coral.PARTS[zone][cycle.part()]
    if cycle.allowed(3):button_box(Rect2(x,y+495,560,76),label,"shop_order3",false,22)
    else:text_at("Đã nhận thưởng tuần",Vector2(c.x,y+533),21,MINT)
    var id=port.kits[port.hull][2]
    var title="Lắp vũ khí độc nhất I" if id<0 else Kit.UNIQUE[id]
    if id>=0 and cycle.awoken & (1<<id):title+="   ·   Đã thức tỉnh"
    else:title+="   ·   %d/3 mảnh"%cycle.shards
    button_box(Rect2(x,y+583,560,74),title,"shop_awaken",false,21)
    typeface("Mùa biển   ·   Tuần %d/6"%(1+cycle.week%6),Vector2(c.x,y+706),28)
    button_box(Rect2(x,y+751,560,72),cycle.SEA_LAWS[cycle.week%4]+"   ·   %d vé   ›"%cycle.tickets,"shop_order4",false,22)
    if cycle.sail:button_box(Rect2(x,y+830,560,68),"Đổi buồm Tinh Vân","shop_season",false,20)
    else:text_at("12 vé mùa mở buồm Tinh Vân",Vector2(c.x,y+861),20,ICE)

func fleet_icon(i,mid,w,tint,rank=1):
    var area=Vector2(w,w*.8125)
    var index=i+80 if i>=20 else i+20*(rank-1)
    var source=Rect2(192*(index%9),156*int(index/9),192,156)
    draw_texture_rect_region(FLEET_ATLAS,Rect2(mid-area*.5,area),source,tint)

func roster(port):
    buttons.clear()
    draw_rect(Rect2(Vector2.ZERO,bounds),Color("02111bf7"))
    var y=c.y-576.
    compass_frame(Rect2(c.x-343,y,686,1152))
    ribbon(Vector2(c.x,y+75),452,"Đội tàu",37)
    for i in 20:
        var pos=Vector2(c.x+(i%4-1.5)*150,y+223+int(i/4)*170)
        var selected=i==port.hull
        var owned=port.owned(i)
        var tint=OCHRE if selected else (ICE if owned else Color("7c929f"))
        var box=Rect2(pos-Vector2(72,81),Vector2(144,162))
        bevel(box,10,Color("17384a") if selected else Color("041a27"),Color(tint,1. if selected else .36),2. if selected else 1.)
        var rank=roster_rank if roster_rank else (port.tiers[i] if owned else 1)
        fleet_icon(i,pos-Vector2(0,23),157,Color.WHITE if owned or roster_rank else Color("b3c2d3"),rank)
        fit(Kit.HULLS[i],pos+Vector2(0,37),136,19,PAPER if owned else ICE)
        var caption="%s  ·  %.1f m"%[Kit.ROMAN[rank-1],Kit.meters(i,rank)]
        if roster_rank:caption="%.1f m  ·  %d ô"%[Kit.meters(i,rank),Kit.slot_count(i,rank)]
        elif not owned:caption="Ải %02d"%Kit.OPEN[i] if Kit.OPEN[i]>0 else "Chiến tích"
        text_at(caption,pos+Vector2(0,62),16,tint)
        buttons.append([box,"shop_view"+str(i)])
    for j in 6:
        var width=114 if j==0 else 62
        var left=-297 if j==0 else -174+(j-1)*67
        var rect=Rect2(c.x+left,y+1017,width,77)
        var active=j==roster_rank
        bevel(rect,9,Color("194256") if active else NAVY,OCHRE if active else Color("476677"),2.)
        text_at("Hiện tại" if j==0 else Kit.ROMAN[j-1],rect.get_center(),19,OCHRE if active else ICE)
        buttons.append([rect,"shop_compare"+str(j)])
    button_box(Rect2(c.x+168,y+1017,133,77),"Về cảng","back",false,19)
