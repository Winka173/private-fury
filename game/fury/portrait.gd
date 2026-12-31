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
# Space the system keeps at the top and bottom of a phone.
var roof=0.
var sill=0.

func loc(s):
    if g and g.dock.english:return english.label(s)
    return str(s)

# The layout audit in tools/ui_tour.gd reads what was written on the frame.
var ledger=null
var afloat=false
var draw_at=Transform2D.IDENTITY
func jot(f,s,p,sz,align):
    var wide=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
    var box=draw_at*Rect2(p-Vector2((align+1)*wide*.5,sz*.40),Vector2(wide,sz*.76))
    ledger.append({"text":s,"size":roundi(sz*draw_at.get_scale().x+.35),"rect":box,"world":afloat})

func turn_to(p,rot=0.,s=Vector2.ONE):
    draw_at=Transform2D(rot,s,0.,p)
    draw_set_transform(p,rot,s)

func text_at(s,p,sz=18,col=IVORY,align=0,stroke=3):
    s=loc(s)
    if ledger!=null:jot(font,s,p,sz,align)
    super.text_at(s,p,sz,col,align,stroke)

func typeface(s,p,sz=24,col=PAPER,align=0):
    s=loc(s)
    if ledger!=null:jot(serif,s,p,sz,align)
    super.typeface(s,p,sz,col,align)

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
    if g.mode=="home" and sheet in ["","fleet","gear"] and p.y<bounds.y-(490. if sheet=="" and g.dock.coral else 650.) and orbit_id==-1:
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
        voyage_card(g.primer.progress,g.primer.caption)
        return
    if g.mode=="home":
        if sheet in ["","fleet"] or sheet=="gear" and focus_slot in [2,10]:port_ui(g.dock)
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
            var at=Vector2(c.x,roof+(182 if sheet in ["","outfit"] else 190))
            var span=minf(640.,font.get_string_size(loc(msg),HORIZONTAL_ALIGNMENT_LEFT,-1,23).x+56.)
            bevel(Rect2(at-Vector2(span*.5,31),Vector2(span,62)),12,Color("041924f2"),Color.TRANSPARENT)
            fit(msg,at,span-40,23,PAPER)
    elif g.mode=="play":sea_ui(g.dock)
    elif g.mode in ["pause","result"]:report_panel(g.mode=="result")
    if g.remaining>0 and g.notice and g.mode=="play" and r.start:
        var pos=Vector2(c.x,roof+236)
        var span=minf(648.,font.get_string_size(loc(g.notice),HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+52.)
        bevel(Rect2(pos-Vector2(span*.5,27),Vector2(span,54)),10,Color("031724c8"),Color.TRANSPARENT)
        fit(g.notice,pos,span-36,22,PAPER)

func purse(_port):
    pass

func mark(p,label,col):
    var dir=(p-c).normalized()
    var lim=Vector2(c.x-34,c.y-164)
    var scale_xy=lim/dir.abs().max(Vector2(.001,.001))
    var pt=c+dir*minf(scale_xy.x,scale_xy.y)
    var right=dir.orthogonal()*10.
    draw_colored_polygon(PackedVector2Array([pt+dir*15.,pt-dir*9.+right,pt-dir*9.-right]),col)
    if label:text_at(label,pt-dir*46.,18,col)

func crate_mark(p):
    draw_style_box(flat(Color("6b3d1b"),4),Rect2(p-Vector2(15,14),Vector2(30,28)))
    draw_style_box(flat(Color("c98a4a"),3),Rect2(p-Vector2(12,11),Vector2(24,22)))
    line(p+Vector2(-11,9),p+Vector2(11,-9),Color("7a4520"),4.)
    for k in [-1,1]:line(p+Vector2(-12,10*k),p+Vector2(12,10*k),Color("7a4520"),3.)

# A finger drawing the first turn, until the player does it.
func steer_ghost(p):
    var t=fposmod(g.clock*.42,1.)
    var pull=smoothstep(.12,.45,t)
    var a=-PI*.5+1.2*sin(smoothstep(.45,.95,t)*PI)
    var at=p+Vector2.from_angle(a)*62.*pull
    var fade=smoothstep(0.,.12,t)*(1.-smoothstep(.9,1.,t))
    draw_arc(p,74,0,TAU,56,Color(1,1,1,.42*fade),3.,true)
    draw_line(p,at,Color(1.,.85,.5,.6*fade),5.,true)
    draw_circle(at,27,Color(1.,.85,.5,.32*fade),true,-1,true)
    draw_circle(at,17,Color(1.,.95,.84,.95*fade),true,-1,true)

# Drawn by yard.gd and quay.gd.
func flat(_col,_radius=16):return null
func port_ui(_port):pass
func fleet(_port):pass
func armory(_port):pass
func gunnery(_port):pass
func roster(_port):pass
func records_book(_port):pass
func outfit(_port):pass
func voyages(_port):pass
func depot(_port):pass
func orders(_port):pass
func route_map(_story):pass
func feats_book(_story):pass
func logbook(_rows):pass
func report_panel(_done):pass
func moment_over():pass
func life_bar(_rect,_share,_col,_key=""):pass
func hull_bar(_rect,_hp,_top):pass
func blast_orb(_p,_charge,_ready):pass
func gun_tile(_p,_side,_item,_rank,_share,_hot,_boost,_slots):pass
func soft_card(_rect):pass
func voyage_card(_progress,_caption):pass

func sea_ui(port):
    var screen=Rect2(20,roof+130,bounds.x-40,bounds.y-246-roof-sill)
    afloat=true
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
            if e.hp<e.max or treasure or cargo:life_bar(Rect2(pt-Vector2(33,5),Vector2(66,10)),e.hp/float(e.max),col,str(e.id))
            else:poly([pt.x-9,pt.y-7,pt.x+9,pt.y-7,pt.x,pt.y+6],col)
            if g.can_board(e):text_at("Cướp",pt-Vector2(0,25),21,OCHRE)
            elif treasure or e.role==8 or cargo:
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
    afloat=false
    shade(Rect2(0,0,bounds.x,roof+206),Color("02131dfa"),true)
    hull_bar(Rect2(30,roof+76,214,34),g.player.hp,g.player.max)
    var stage="Tầng %d"%r.floor if r.kind=="deep" else "Chặng %d/%d"%[r.stage,3 if g.boss_trip else 2]
    typeface(time_label(ceilf(maxf(0.,60.-r.time)) if r.kind=="demo" else r.time),Vector2(c.x,roof+84),36,PAPER)
    text_at("Thử lái" if r.kind=="demo" else stage,Vector2(c.x,roof+118),19,ICE)
    crate_mark(Vector2(bounds.x-196,roof+92))
    text_at("%d"%r.boxes,Vector2(bounds.x-172,roof+92),24,PAPER,-1)
    var pause_pt=Vector2(bounds.x-73,roof+93)
    draw_circle(pause_pt,36,Color(.01,.09,.13,.78),true,-1,true)
    icon("pause",pause_pt,1.5)
    buttons.append([Rect2(pause_pt-Vector2.ONE*44,Vector2.ONE*88),"back"])
    if king:
        if king.has("parts"):
            for i in 3:
                var v=king.parts[i]
                var at=Vector2(c.x+184*(i-1),roof+208)
                draw_style_box(flat(Color(.01,.07,.10,.62),14),Rect2(at-Vector2(86,18),Vector2(172,36)))
                var name_part=Coral.PARTS[r.zone][i]
                text_at(name_part+("  %d"%ceili(v) if v else "  ×"),at,19,(MINT if i==r.get("marked_part",-1) else OCHRE) if v else Color("77929e"))
                if v:
                    var part_pos=king.p+Vector2.from_angle(king.dir)*[-1.85,0.,1.85][i]*king.size
                    gem_at(g.project(part_pos,1.5),6.,OCHRE)
        else:typeface("Vua Hải Tặc",Vector2(c.x,roof+152),25,OCHRE)
        life_bar(Rect2(c.x-270,roof+164,540,24),king.hp/float(king.max),RED,"king")
    if r.contract>=0 and (not r.start or r.time<10.):
        var info=""
        if r.contract<3:info=port.cycle.GOALS[r.contract]+"   ·   "+port.cycle.LAWS[r.contract]
        if r.contract==3:info="Phá "+Coral.PARTS[r.zone][r.marked_part]+" trước khi hạ trùm"
        if r.contract==4:info=port.cycle.SEA_LAWS[r.weather]
        draw_style_box(flat(Color(.01,.07,.10,.66),18),Rect2(c.x-300,roof+342,600,52))
        fit(info,Vector2(c.x,roof+368),568,22,Color("c9f5a4"))
    if not r.start:
        if r.kind=="demo":
            soft_card(Rect2(c.x-303,roof+168,606,164))
            typeface(Kit.HULLS[g.pilot],Vector2(c.x,roof+210),34)
            fit(Kit.TRAITS[g.pilot],Vector2(c.x,roof+259),572,21,OCHRE)
            text_at("Thử 60 giây  ·  Không nhận thưởng",Vector2(c.x,roof+302),20,ICE)
        elif port.coral:
            soft_card(Rect2(c.x-261,roof+168,522,129))
            typeface(("Biển Vô Tận" if r.kind=="deep" else ("Thử thách ngày" if r.kind=="day" else "%02d   %s"%[r.stop+1,Coral.ROUTES[r.stop][0]])),Vector2(c.x,roof+210),35)
            text_at(("Mỗi 5 tầng thêm một lời nguyền" if r.kind=="deep" else ("Sống sót 3 phút" if not g.boss_trip else "Hạ "+Coral.BOOK.BOSSES[r.zone])),Vector2(c.x,roof+261),22,OCHRE)
        var here=Vector2(c.x,bounds.y*.62)
        soft_card(Rect2(here-Vector2(293,66),Vector2(586,132)))
        steer_ghost(here+Vector2(0,176))
        typeface("Kéo nửa dưới màn hình để lái",here-Vector2(0,21),30)
        text_at("Xoay mạn về phía địch để pháo tự bắn",here+Vector2(0,25),22,ICE)
    elif r.time<12. or r.fork or (r.loot and not r.boxes and r.time<30.):
        var hint="Bẻ lái gấp để né đòn" if r.time<6. else "Lướt sát đạn hoặc khép vòng để nạp Bão pháo"
        if r.loot and not r.boxes:hint="Lái qua kiện để nâng pháo trên một mạn"
        if r.fork:hint="Chọn cờ trong %ds  ·  Dữ nhận gấp đôi bản vẽ"%ceili(r.stage*r.phase_span-r.time)
        var tip=Vector2(c.x,bounds.y-sill-(400 if r.units.size()>2 else 300))
        var w=font.get_string_size(loc(hint),HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+44.
        bevel(Rect2(tip-Vector2(w*.5,26),Vector2(w,52)),9,Color("041c2bd0"),Color.TRANSPARENT,1.)
        text_at(hint,tip,22)
    if drag_id>=0 and moved:
        draw_circle(anchor,84,Color("02172a4c"))
        ring(anchor,84,Color("f9edbf80"),2.)
        draw_circle(anchor+g.steer*83.,36,Color("f4c975b0"))
    var blast=Vector2(112 if port.left_handed else bounds.x-112,bounds.y-sill-137)
    var diagram=Vector2(bounds.x-blast.x+(-14. if port.left_handed else 14.),blast.y)
    blast_orb(blast,r.charge,g.can_salvo())
    if g.can_salvo():buttons.append([Rect2(blast-Vector2.ONE*78,Vector2.ONE*156),"blast"])
    var rows=int(r.units.size()/2)-1
    var pad=rows*54
    for j in r.units.size():
        var small=j>1
        var pos=diagram+Vector2(-52 if j%2==0 else 52,16 if not small else -66-54*int((j-2)/2))
        var reload=clampf(1.-r.cool[j]/maxf(.01,r.period[j]),0.,1.)
        gun_tile(pos,94. if not small else 58.,r.units[j],r.grades[r.units[j]],reload,g.buff("slot"+str(j)),r.boost[j],4 if 14 in r.uniques else 3)
    if "S" in r.sockets:
        var cd=ceili(r.timer.get("sail_cd",0.)-r.time)
        var at=diagram-Vector2(0,60+pad)
        draw_style_box(flat(Color(.01,.07,.10,.62),14),Rect2(at-Vector2(74,18),Vector2(148,36)))
        text_at("Buồm  %ds"%cd if cd>0 else "Chạm kép",at,19,Color("b9d0d0") if cd>0 else Color("ffd88e"),0,0)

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

func fleet_icon(i,mid,w,tint,rank=1):
    stamp_icon(self,i,mid,w,tint,rank)

func stamp_icon(node,i,mid,w,tint,rank=1):
    var area=Vector2(w,w*.8125)
    if i>=20 and w>200.:
        # Large boss portraits have their own sheet.
        node.draw_texture_rect_region(preload("res://art/fury_bosses.png"),Rect2(mid-area*.5,area),Rect2(768*((i-20)%4),624*int((i-20)/4),768,624),tint)
        return
    var index=i+80 if i>=20 else i+20*(rank-1)
    # Works for any atlas resolution with nine columns and twelve rows.
    var cell=Vector2(FLEET_ATLAS.get_width()/9.,FLEET_ATLAS.get_height()/12.)
    var source=Rect2(cell*Vector2(index%9,int(index/9)),cell)
    node.draw_texture_rect_region(FLEET_ATLAS,Rect2(mid-area*.5,area),source,tint)
