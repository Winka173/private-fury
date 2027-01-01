extends "res://hud.gd"

const Kit=preload("res://fury/loadout.gd")
const Lang=preload("res://fury/lang.gd")
const Coral=preload("res://fury/coral.gd")
const FLEET_ATLAS=preload("res://art/fury_fleet.png")
# The ships sold for diamonds have their own small sheet: a ship a column, a tier a row.
const PRIZE_ATLAS=preload("res://art/fury_prize.png")
# And so do the ones sold for gold.
const TRADE_ATLAS=preload("res://art/fury_trade.png")
# fleet_icon draws a ship by its number and a king by KING + his.
const KING=100
var sheet=""
var preview_stop=0
var drag_id=-1
var anchor=Vector2.ZERO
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

# Set while drawing words that must stay as written: the names of the languages.
var raw=false
func loc(s):
    if raw or not g:return str(s)
    return Lang.say(g.dock.lang,s)

# The layout audit in tools/ui_tour.gd reads what was written on the frame.
var ledger=null
var afloat=false
var signs=preload("res://fury/callouts.gd").new()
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
    if signs.big and sz<22:sz+=2
    if ledger!=null:jot(font,s,p,sz,align)
    super.text_at(s,p,sz,col,align,stroke)

func typeface(s,p,sz=24,col=PAPER,align=0):
    s=loc(s)
    if ledger!=null:jot(serif,s,p,sz,align)
    super.typeface(s,p,sz,col,align)

func fit(s,p,w,size=22,color=IVORY,align=0):
    super.fit(loc(s),p,w,size,color,align)

func tracked(s,p,sz=12,col=OCHRE,gap=2.0,align=-1):
    s=loc(s)
    # Thai marks sit on their letters, so Thai cannot be spaced out letter by letter.
    if Array(s.split("")).any(Lang.thai):text_at(s,p,sz,col,align,0)
    else:super.tracked(s,p,sz,col,gap,align)

func _ready():
    Lang.arm()
    super._ready()
    cover=false

func reset_touch():
    orbit_id=-1
    drag_id=-1
    blast_id=-1
    g.steer=Vector2.ZERO

func _input(event):
    if not g or not g.player or g.primer.active:return
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode==KEY_ESCAPE:g.action("back")
        if event.keycode==KEY_SPACE and g.mode=="play":g.unleash()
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
    if not pressed:
        if idx==orbit_id:orbit_id=-1
        if idx==blast_id:
            blast_id=-1
            if p.distance_to(blast_point)<30. and g.can_salvo():g.unleash()
            return
        if idx==drag_id:
            drag_id=-1
            g.steer=Vector2.ZERO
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
    if not moved:return
    g.steer=((p-anchor)/85.).limit_length()
    if p.distance_to(anchor)>85.:anchor=p-g.steer*85.

func select_item(key):
    msg_until=0.
    var port=g.dock
    var n=key.to_int()
    if g.mode=="result" and key in ["home","again","continue","board"]:g.market.between()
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
                port.lang="en" if port.lang=="vi" else "vi"
                g.story_port.lang=port.lang
                g.trial_port.lang=port.lang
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
    key_rect=Rect2()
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
        elif sheet=="wear":wear_page(g.dock)
        elif sheet=="market":market_page(g.dock)
        elif sheet=="duty":duty_page(g.dock)
        elif sheet=="crew":crew_page(g.dock)
        elif sheet=="orders":orders(g.dock)
        elif sheet=="chart":route_map(g.dock.coral)
        elif sheet=="feats":feats_book(g.dock.coral)
        elif sheet=="journal":logbook(g.dock.journal.entries)
        if g.clock<msg_until and sheet not in ["chart","roster"]:
            var at=Vector2(c.x,roof+(182 if sheet in ["","outfit"] else 190))
            var span=minf(640.,font.get_string_size(loc(msg),HORIZONTAL_ALIGNMENT_LEFT,-1,23).x+56.)
            cloth(Rect2(at-Vector2(span*.5,30),Vector2(span,60)))
            fit(msg,at,span-40,23,PAPER)
    elif g.mode=="play":sea_ui(g.dock)
    elif g.mode in ["pause","result"]:report_panel(g.mode=="result")
    elif g.mode=="rescue":rescue_ui()
    if g.remaining>0 and g.notice and not signs.crate_news(g.notice) and g.mode=="play" and r.start:
        # Below the part chips while a king is in the water.
        var pos=Vector2(c.x,roof+(300 if bar_up() else 236))
        var span=minf(648.,font.get_string_size(loc(g.notice),HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+52.)
        cloth(Rect2(pos-Vector2(span*.5,26),Vector2(span,52)))
        fit(g.notice,pos,span-36,22,PAPER)

func purse(_port):
    pass

func crate_mark(p):
    draw_texture_rect(painting("ic_crate"),Rect2(p-Vector2(21,22),Vector2(42,42)),false)

# A finger drawing the first turn, until the player does it.
func steer_ghost(p):
    var t=fposmod(g.clock*.42,1.)
    var pull=smoothstep(.12,.45,t)
    var a=-PI*.5+1.2*sin(smoothstep(.45,.95,t)*PI)
    var at=p+Vector2.from_angle(a)*62.*pull
    var fade=smoothstep(0.,.12,t)*(1.-smoothstep(.9,1.,t))
    stamp("wheel",p,180,Color(1,1,1,.62*fade))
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
func wear_page(_port):pass
func market_page(_port):pass
func rescue_ui():pass
func duty_page(_port):pass
func crew_page(_port):pass
func orders(_port):pass
func route_map(_story):pass
func feats_book(_story):pass
func logbook(_rows):pass
func report_panel(_done):pass
func moment_over():pass
func life_bar(_rect,_share,_col,_key=""):pass
func king_bar(_rect,_share,_zone):pass
func hull_bar(_rect,_hp,_top):pass
func blast_orb(_p,_charge,_ready):pass
func gun_tile(_p,_side,_item,_rank,_share,_hot,_boost,_slots):pass
func soft_card(_rect):pass
func shelf(_y):pass
func thread(_y):pass
func bold(_s,_p,_w,_sz,_col=PAPER,_edge=Color.TRANSPARENT,_align=0):pass
func paint_art(_name_of,_p,_side,_col=Color.WHITE):pass
func tex(_name_of):return null
func calm():return false
func painting(_name_of):return null
var key_rect=Rect2()
func stamp(_name_of,_p,_wide,_col=Color.WHITE):pass
func strip_of(_name_of,_rect,_col=Color.WHITE):pass
func cloth(_rect,_show=1.):pass
const QUILL=Color("3a1f0c")
func voyage_card(_progress,_caption):pass

# What the clock at the top shows, and what the card says before the first touch.
func sand():return ceilf(maxf(0.,60.-r.time)) if r.kind=="demo" else r.time
func sand_ink():return PAPER
func bar_up():return g.r.get("boss",false) and g.enemies.any(func(e):return e.boss and e.hp>0)
func brief():
    return [("Biển Vô Tận" if r.kind=="deep" else ("Thử thách ngày" if r.kind=="day" else "%02d   %s"%[r.stop+1,Coral.ROUTES[r.stop][0]])),
        ("Mỗi 5 tầng thêm một lời nguyền" if r.kind=="deep" else ("Sống sót 3 phút" if not g.boss_trip else "Hạ "+Coral.BOOK.BOSSES[g.king_id()]))]

func sea_ui(port):
    signs.begin(self)
    afloat=true
    var king=null
    for e in g.enemies:
        if e.boss:king=e
    if r.has("sweep") and r.sweep.has("tip"):
        var hook=g.project(r.sweep.tip,.5)
        var origin=g.project(g.player.p,.9)
        draw_dashed_line(origin,hook,OCHRE,4.,9.)
        draw_circle(hook,27,NAVY)
        gun_mark(hook,2,true)
    signs.sea()
    afloat=false
    shade(Rect2(0,0,bounds.x,roof+190),Color("02131dc8"),true)
    signs.hull(Rect2(20,roof+72,222,40))
    # The hour and the course are written on a slip of the chart.
    strip_of("chart",Rect2(c.x-112,roof+50,224,94))
    var ink=sand_ink()
    typeface(time_label(sand()),Vector2(c.x,roof+80),40,QUILL if ink==PAPER else (Color("c8230f") if ink==RED else Color("8a3a2a")))
    signs.course(Vector2(c.x,roof+122))
    crate_mark(Vector2(bounds.x-200,roof+92))
    bold("%d"%r.boxes,Vector2(bounds.x-175,roof+91),56,26,PAPER,Color("06141b"),-1)
    var pause_pt=Vector2(bounds.x-68,roof+93)
    stamp("hole",pause_pt,84)
    icon("pause",pause_pt,1.4)
    buttons.append([Rect2(pause_pt-Vector2.ONE*44,Vector2.ONE*88),"back"])
    if king:
        # One bar and a name: a ruler has nothing else to read.
        var who=Coral.BOOK.BOSSES[clampi(int(king.get("zone",r.zone)),0,Coral.BOOK.BOSSES.size()-1)] if port.coral else "Vua Hải Tặc"
        var span=font.get_string_size(loc(who),HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+44.
        cloth(Rect2(c.x-span*.5,roof+190,span,34))
        text_at(who,Vector2(c.x,roof+206),21,Color("ffe3a8"),0,0)
        king_bar(Rect2(c.x-270,roof+160,540,30),king.hp/float(king.max),clampi(int(king.get("zone",r.zone)),0,Coral.BOOK.BOSSES.size()-1))
    if r.contract>=0 and (not r.start or r.time<10.):
        var info=""
        if r.contract<3:info=port.cycle.GOALS[r.contract]+"   ·   "+port.cycle.LAWS[r.contract]
        if r.contract==3:info="Hạ trùm tuần để nhận 3 mảnh thức tỉnh"
        if r.contract==4:info=port.cycle.SEA_LAWS[r.weather]
        cloth(Rect2(c.x-290,roof+342,580,52))
        fit(info,Vector2(c.x,roof+368),568,22,Color("c9f5a4"))
    if not r.start:
        if r.kind=="demo":
            soft_card(Rect2(c.x-303,roof+168,606,164))
            typeface(Kit.HULLS[g.pilot],Vector2(c.x,roof+210),34,QUILL)
            fit(Kit.TRAITS[g.pilot],Vector2(c.x,roof+259),530,21,Color("7a3a10"))
            text_at("Thử 60 giây  ·  Không nhận thưởng",Vector2(c.x,roof+302),20,Color("6b4520"),0,0)
        elif port.coral:
            var tier=Coral.grade_of(r.kind)
            soft_card(Rect2(c.x-261,roof+168,522,129+(64 if tier==2 else 0)))
            if tier==2:
                for k in 2:fit(Coral.NIGHT_RULE[k],Vector2(c.x,roof+296+k*28),450,20,Color("6a2a9a"))
            var card=brief()
            typeface(card[0],Vector2(c.x,roof+210),35,QUILL)
            fit((Coral.GRADES[tier] if tier else card[1])+(("  ·  "+"Địch cấp %d"%g.level_foe()) if r.has("level_foe") else ""),Vector2(c.x,roof+261),450,22,Color("7a3a10"))
        var here=Vector2(c.x,bounds.y*.62)
        if port.coral and port.coral.cleared>0:
            # An old hand only needs to be told that the ship waits.
            text_at("Kéo để ra khơi",here+Vector2(0,60),26,PAPER,0,6)
            steer_ghost(here+Vector2(0,166))
            return
        soft_card(Rect2(here-Vector2(293,66),Vector2(586,132)))
        steer_ghost(here+Vector2(0,176))
        bold("Kéo nửa dưới màn hình để lái",here-Vector2(0,21),530,26,QUILL)
        fit("Xoay mạn về phía địch để pháo tự bắn",here+Vector2(0,25),530,22,Color("7a3a10"))
    signs.combo()
    signs.lessons()
    if r.fork and signs.lesson<0:
        var hint="Chọn cờ trong %ds"%ceili(r.stage*r.phase_span-r.time)
        var tip=Vector2(c.x,bounds.y-sill-(400 if r.units.size()>2 else 300))
        var w=font.get_string_size(loc(hint),HORIZONTAL_ALIGNMENT_LEFT,-1,24).x+48.
        cloth(Rect2(tip-Vector2(w*.5,27),Vector2(w,54)))
        text_at(hint,tip,24)
    if drag_id>=0 and moved:
        # The helm lies under the thumb.
        stamp("wheel",anchor,196,Color(1,1,1,.50))
        stamp("knob",anchor+g.steer*83.,68,Color(1,1,1,.80))
    var blast=Vector2(112 if port.left_handed else bounds.x-112,bounds.y-sill-137)
    var diagram=Vector2(bounds.x-blast.x+(-14. if port.left_handed else 14.),blast.y)
    blast_orb(blast,r.charge,g.can_salvo())
    if g.can_salvo():buttons.append([Rect2(blast-Vector2.ONE*78,Vector2.ONE*156),"blast"])
    signs.haul(diagram,true)
    for j in r.units.size():
        var small=j>1
        var pos=diagram+Vector2(-52 if j%2==0 else 52,16 if not small else -66-54*int((j-2)/2))
        var reload=clampf(1.-r.cool[j]/maxf(.01,r.period[j]),0.,1.)
        gun_tile(pos,94. if not small else 58.,r.units[j],r.grades[r.units[j]],reload,g.buff("slot"+str(j)),r.boost[j],4 if 14 in r.uniques else 3)
    signs.haul(diagram)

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
    g.powder.bank.play("switch",-2.)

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
            sea_index=posmod(sea_index+(-1 if action_id=="prevsea" else 1),Coral.BOOK.SEAS.size())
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
    if i>=KING and w>200.:
        # Large boss portraits have their own sheet.
        node.draw_texture_rect_region(preload("res://art/fury_bosses.png"),Rect2(mid-area*.5,area),Rect2(768*((i-KING)%4),624*int((i-KING)/4),768,624),tint)
        return
    if i>=23 and i<KING:
        var part=TRADE_ATLAS.get_size()/Vector2(2.,5.)
        node.draw_texture_rect_region(TRADE_ATLAS,Rect2(mid-area*.5,area),Rect2(part*Vector2(i-23,rank-1),part),tint)
        return
    if i>=20 and i<KING:
        var part=PRIZE_ATLAS.get_size()/Vector2(3.,5.)
        node.draw_texture_rect_region(PRIZE_ATLAS,Rect2(mid-area*.5,area),Rect2(part*Vector2(i-20,rank-1),part),tint)
        return
    var index=i-KING+100 if i>=KING else i+20*(rank-1)
    # Works for any atlas resolution with nine columns and thirteen rows.
    var cell=Vector2(FLEET_ATLAS.get_width()/9.,FLEET_ATLAS.get_height()/13.)
    var source=Rect2(cell*Vector2(index%9,int(index/9)),cell)
    node.draw_texture_rect_region(FLEET_ATLAS,Rect2(mid-area*.5,area),source,tint)
