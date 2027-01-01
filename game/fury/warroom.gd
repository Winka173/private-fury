extends "res://fury/annals.gd"
# Everything the two campaigns draw: their cards and pages in the port, the wall's bar and mark in a siege,
# the rest between two rulers. The rules are in hunt.gd and siege.gd.
const War=preload("res://fury/siege.gd")
const Hunt=preload("res://fury/hunt.gd")
func storming():return r!=null and r.has("siege")
func hunting():return r!=null and r.has("rulers")

# --- the port: two cards under Hải trình --------------------------------------------
func best_hunt(story,many):
    var k=int(many==10)*2
    return "Kỷ lục %d trùm  ·  %s"%[story.hunt_best[k],time_label(story.hunt_best[k+1])] if story.hunt_best[k] else "Chưa có kỷ lục"

func campaigns(port,box,step):
    var story=port.coral
    var ready=Hunt.open(story,5)
    strip(box,8,"Săn vua liên tiếp","Trùm nối trùm, thân tàu giữ nguyên" if ready else "Thắng ải 50 để mở",best_hunt(story,10 if story.hunt_best[2]>story.hunt_best[0] else 5) if ready else "","shop_hunts",ready,KING+Hunt.order(story,5,port.cycle.week)[0] if ready else -1)
    box.position.y+=step
    var won=story.fort_best.filter(func(t):return t>0)
    var first=War.open(story,0)
    var show=clampi(won.size(),0,2)
    if not War.open(story,show):show=maxi(0,show-1)
    strip(box,War.SEAS[show],"Công phá pháo đài","Phá tường, phá cổng, nổ kho thuốc súng" if first else "Thắng ải 20 để mở",
        ("Đã phá %d trên 3 pháo đài"%won.size()+("  ·  Nhanh nhất %s"%time_label(won.min()) if won else "")) if first else "","shop_forts",first,-2 if first else -1,1,"fort%d"%show)

# The two hunts of the week: who comes, in which order, and what is paid.
func hunts_page(port):
    buttons.clear()
    var L=col_l()
    var R=col_r()
    var B=base()
    var story=port.coral
    var week=port.cycle.week
    purse(port)
    var y=B-904.
    shelf(y)
    heading("Săn vua liên tiếp","Mỗi tuần một thứ tự mới",y-6)
    y+=88.
    fit("Không có tàu thường xen giữa. Sau mỗi trùm, tàu được vá 35%.",Vector2(L,y+6),R-L,21,Color("dbe7e4"),-1)
    fit("Chìm là hết chuyến, nhưng vàng và bản vẽ vẫn được giữ.",Vector2(L,y+36),R-L,21,Color("dbe7e4"),-1)
    y+=66.
    for many in [5,10]:
        var open=Hunt.open(story,many)
        var box=Rect2(L,y,R-L,304)
        draw_style_box(flat(Color(1,1,1,.07),20),box)
        bold("Chặng ngắn  ·  5 trùm" if many==5 else "Chặng dài  ·  10 trùm",Vector2(L+20,y+34),R-L-40,30,PAPER if open else Color("8fabad"),Color("04141b"),-1)
        if not open:
            paint_art("lock",Vector2(c.x,y+136),84)
            fit("Thắng ải %d để mở"%Hunt.GATES[many],Vector2(c.x,y+212),R-L-60,24,Color("b9d0d0"))
            y+=314.
            continue
        var list=Hunt.order(story,many,week)
        var span=(R-L-30.)/list.size()
        var size=minf(126.,span*1.28)
        for i in list.size():
            var at=Vector2(L+15+span*(i+.5),y+112)
            draw_circle(at,size*.37,Color(.01,.06,.09,.55),true,-1,true)
            fleet_icon(KING+list[i],at,size,Color.WHITE)
            text_at(str(i+1),at+Vector2(0,size*.37+15),19,Color("ffd88e"),0,0)
        fit(best_hunt(story,many),Vector2(L+20,y+238),380,22,Color("ffe08a"),-1)
        var full=Hunt.fresh(story,many,week)
        fit("Thưởng tuần: %d kim cương, %d mảnh thức tỉnh"%[Hunt.GEMS[many],Hunt.SHARDS[many]] if full else "Đã nhận thưởng tuần  ·  Luyện tập vẫn có vàng",Vector2(L+20,y+200),R-L-40,20,Color("dbe7e4"),-1)
        fit("Địch cấp %d đến %d"%[g.chase.level(many,0),g.chase.level(many,many-1)],Vector2(L+20,y+272),380,19,Color("8fabad"),-1)
        bold("Đi săn",solid_button(Rect2(R-204,y+212,188,88),"gold","shop_chase%d"%many),170,32,Color("4a2505"))
        y+=314.
    chevron(Rect2(L,B-122.,92,92))

func forts_page(port):
    buttons.clear()
    var L=col_l()
    var R=col_r()
    var B=base()
    var story=port.coral
    purse(port)
    var y=B-904.
    shelf(y)
    heading("Công phá pháo đài","Bốn hồi, bốn phút",y-6)
    y+=88.
    fit("Phá từng phần của thành. Phần sáng vàng là phần đang phá được.",Vector2(L,y+6),R-L,21,Color("dbe7e4"),-1)
    y+=34.
    for n in 3:
        var open=War.open(story,n)
        var box=Rect2(L,y,R-L,206)
        framed("fort%d"%n,box,Color.WHITE if open else Color(.20,.28,.33),.42,Color("d1ab6c") if open else Color("3b5a63"))
        draw_rect(Rect2(L,y,250,206),Color(.01,.06,.10,.80))
        shade(Rect2(L+250,y,330,206),Color(.01,.06,.10,.80))
        bold(War.NAMES[n],Vector2(L+20,y+40),400,34,PAPER if open else Color("8fabad"),Color("04141b"),-1)
        fit(War.STORY[n],Vector2(L+20,y+80),400,20,Color("dbe7e4") if open else Color("8fabad"),-1)
        if not open:
            paint_art("lock",Vector2(R-90,y+96),84)
            fit("Thắng ải %d để mở"%War.GATES[n],Vector2(L+20,y+146),380,23,Color("ffd88e"),-1)
            y+=216.
            continue
        var done=story.fort_best[n]>0
        fit("Địch cấp %d"%War.LEVELS[n],Vector2(L+20,y+112),380,20,Color("b9d0d0"),-1)
        fit("Kỷ lục %s"%time_label(story.fort_best[n]) if done else "Chưa ai phá được",Vector2(L+20,y+144),400,22,Color("ffe08a"),-1)
        fit("%d vàng mỗi lần thắng"%War.SPOILS[n] if done else "Lần đầu: %d kim cương, %d mảnh thức tỉnh"%[War.GEMS[n],1+n],Vector2(L+20,y+176),400,20,PAPER,-1)
        bold("Công phá",solid_button(Rect2(R-212,y+106,196,88),"gold","shop_siege%d"%n),180,30,Color("4a2505"))
        y+=216.
    chevron(Rect2(L,B-122.,92,92))

# --- at sea ------------------------------------------------------------------------
func sand():
    if storming():return ceilf(r.siege.left if r.siege.has("left") else maxf(0.,r.limit-r.time))
    return super.sand()
func sand_ink():
    if not storming() or r.siege.has("left") or r.limit-r.time>30.:return super.sand_ink()
    return RED if fposmod(g.clock,1.)<.6 else Color("ffd0c0")
func bar_up():return super.bar_up() or storming() and r.start
func brief():
    if storming():return [War.NAMES[g.siege.id],"Phá thành trong 4 phút"]
    if hunting():return ["Săn vua liên tiếp","%d trùm, không nghỉ dọc đường"%r.rulers.list.size()]
    return super.brief()
func card_place():
    if storming():return "Công phá pháo đài  ·  "+War.NAMES[g.siege.id]
    return "Săn vua liên tiếp" if hunting() else super.card_place()
func card_face():return "fort%d"%g.siege.id if storming() else super.card_face()
func card_name():return War.NAMES[g.siege.id] if storming() else super.card_name()
func card_line():
    if storming():return "PHÁO ĐÀI %d"%(g.siege.id+1)
    return "TRÙM %d TRÊN %d"%[r.rulers.at+1,r.rulers.list.size()] if hunting() else super.card_line()
func card_note():return War.STORY[g.siege.id] if storming() else super.card_note()

func sea_ui(port):
    if storming() and r.has("fall"):
        # Nothing to steer and nothing to aim: the picture belongs to the keep.
        var show=smoothstep(0.,.6,r.time-r.fall.born)
        shade_on(self,Rect2(0,0,bounds.x,150),Color(0,0,0,.7*show),false)
        shade_on(self,Rect2(0,bounds.y-190,bounds.x,190),Color(0,0,0,.7*show),true)
        return
    super.sea_ui(port)
    if hunting():text_at("Trùm %d trên %d"%[r.rulers.at+1,r.rulers.list.size()],Vector2(c.x,roof+124),21,Color("ffd88e"),0,5)
    if not storming() or not r.start or r.time<War.ENTER and g.boss_age<2.6:return
    var s=r.siege
    var wall=g.siege.target_of(g)
    var share=wall.hp/float(wall.max) if wall else 0.
    if s.at<War.PARTS.size():
        life_bar(Rect2(c.x-270,roof+164,540,24),share,RED,"king")
        # The name stands on its own dark plate: pale stone lies behind it.
        var plate_w=font.get_string_size(loc(War.PARTS[s.at].name),HORIZONTAL_ALIGNMENT_LEFT,-1,22).x
        draw_style_box(flat(Color(.01,.05,.08,.74),16),Rect2(c.x-maxf(118.,plate_w*.5+20.),roof+191,maxf(236.,plate_w+40.),60))
        text_at(War.PARTS[s.at].name,Vector2(c.x,roof+207),22,Color("ffd88e"),0,0)
    # Seven stones, one for every part: broken, under fire, still to come.
    for i in War.PARTS.size():
        var at=Vector2(c.x+(i-3)*30.,roof+236)
        var gone=i<s.at
        draw_style_box(flat(Color(.01,.05,.08,.8),5),Rect2(at-Vector2(11,8),Vector2(22,16)))
        draw_style_box(flat(Color("5fc46a") if gone else (Color("ffd27a") if i==s.at else Color(1,1,1,.22)),4),Rect2(at-Vector2(8,5),Vector2(16,10)))
    var since=r.time-s.get("act_at",-9.)
    if since>=0. and since<2.6 and s.at<War.PARTS.size():
        var show=smoothstep(0.,.25,since)*(1.-smoothstep(2.1,2.6,since))
        var at=Vector2(c.x,bounds.y*(.735 if signs.lesson<0 else .48))
        shade_on(self,Rect2(0,at.y-70,bounds.x,70),Color(.01,.03,.06,.80*show),true)
        shade_on(self,Rect2(0,at.y,bounds.x,70),Color(.01,.03,.06,.80*show),false)
        text_at("HỒI %d"%(War.PARTS[s.at].act+1),at-Vector2(0,26),21,Color(OCHRE,show),0,5)
        bold(War.ACTS[War.PARTS[s.at].act],at+Vector2(0,12),640,42,Color(PAPER,show),Color(.2,.05,0.,show))

# Over the wall that can be hit now: a gold arrow that beats. Out of sight, a mark at the edge.
func wall_mark(e,screen):
    var spec=War.PARTS[e.fort]
    var pt=g.project(e.p,spec.h*1.35+1.2) if spec.act<3 else g.project(g.siege.here(Vector2(0.,-8.)),9.5)
    if not screen.grow(-10.).has_point(pt):
        if screen.has_point(g.project(e.p,1.)):return
        signs.pin(pt,signs.GOLDEN,"mine",4.,.5)
        return
    var hop=0. if calm() else 6.*sin(g.clock*5.)
    var p=pt-Vector2(0,18.+hop)
    for k in 2:
        var s=1. if k else 1.28
        draw_colored_polygon(PackedVector2Array([p+Vector2(-24,-16)*s,p+Vector2(0,-6)*s,p+Vector2(24,-16)*s,p+Vector2(0,20)*s]),Color("ffcf5a") if k else Color(.02,.06,.09,.85))

# --- between two rulers ---------------------------------------------------------------
func breather_ui():
    buttons.clear()
    var h=r.rulers
    var king=h.list[h.at]
    var zone=int(Coral.lair(king)/10)
    var t=h.waited
    var L=col_l()
    var R=col_r()
    var B=base()
    fill_with(self,painting("sea%d"%zone),Rect2(Vector2.ZERO,bounds),Color(.62,.66,.72))
    shade_on(self,Rect2(0,0,bounds.x,420),Color(.0,.05,.09,.85),false)
    shade_on(self,Rect2(0,bounds.y-560,bounds.x,560),Color(.0,.05,.09,.95),true)
    text_at("ĐÃ HẠ %d TRÊN %d"%[h.won,h.list.size()],Vector2(c.x,roof+76),24,Color("ffd88e"),0,5)
    # The whole hunt on one rope.
    var n=h.list.size()
    var span=minf(118.,(R-L)/n)
    for i in n:
        var at=Vector2(c.x+(i-(n-1)*.5)*span,roof+146)
        var side=minf(104.,span*1.25)
        if i:draw_line(at-Vector2(span-side*.36,0),at-Vector2(side*.36,0),Color("7d5528"),4.,true)
        draw_circle(at,side*.38,Color(.01,.06,.09,.8),true,-1,true)
        fleet_icon(KING+h.list[i],at,side,Color(.35,.42,.46) if i<h.won else Color.WHITE)
        draw_arc(at,side*.38,0,TAU,40,Color("ffcf5a") if i==h.at else Color(1,1,1,.25),3.5 if i==h.at else 2.,true)
        if i<h.won:draw_texture_rect(painting("ic_check"),Rect2(at+Vector2(side*.10,side*.06),Vector2.ONE*side*.34),false)
    var slide=(1.-ease(clampf(t/.45,0.,1.),.3))*bounds.x*.5
    if calm():slide=0.
    var face_box=Rect2(c.x-250+slide,roof+262,500,minf(420.,bounds.y-roof-sill-880.))
    draw_texture_rect(tex("glow"),Rect2(face_box.get_center()-Vector2(420,380),Vector2(840,760)),false,Color(RED,.45))
    framed("boss%d"%king,face_box,Color.WHITE,.30,Color("d1ab6c"))
    var under=face_box.end.y+44.
    shade_on(self,Rect2(0,under-60,bounds.x,90),Color(.0,.05,.09,.80),true)
    draw_rect(Rect2(0,under+30,bounds.x,100),Color(.0,.05,.09,.80))
    shade_on(self,Rect2(0,under+130,bounds.x,60),Color(.0,.05,.09,.80),false)
    text_at("TRÙM KẾ TIẾP",Vector2(c.x,under),21,OCHRE,0,5)
    bold(Coral.BOOK.BOSSES[king],Vector2(c.x,under+46),620,52,PAPER,Color(.2,0,0,1))
    fit("Cấp %d"%g.chase.level(n,h.at)+"  ·  "+Coral.BOOK.SEAS[zone],Vector2(c.x,under+92),600,22,ICE)
    # The hull before and after the carpenters.
    var y=B-330.
    var was=h.from/float(g.player.max)
    var now=g.player.hp/float(g.player.max)
    var u=smoothstep(.5,1.7,t)
    text_at("Thân tàu",Vector2(L,y),22,PAPER,-1,4)
    text_at("+%d"%roundi(h.patched*u),Vector2(R,y),24,Color("9dffb0"),1,4)
    draw_style_box(flat(Color(0,0,0,.55),12),Rect2(L,y+20,R-L,24))
    draw_style_box(flat(Color("7bd88a"),10),Rect2(L+3,y+23,maxf(18.,(R-L-6)*lerpf(was,now,u)),18))
    draw_style_box(flat(Color("3f9a55"),10),Rect2(L+3,y+23,maxf(18.,(R-L-6)*was),18))
    fit("Súng đã mạnh lên vẫn được giữ",Vector2(c.x,y+72),600,21,Color("dbe7e4"))
    var at=solid_button(Rect2(L,B-206.,R-L,104),"gold","shop_resume")
    bold("Vào trận",at-Vector2(0,12),500,36,Color("4a2505"))
    fit("Tự đi sau %d giây"%ceili(maxf(0.,Hunt.REST-t)),at+Vector2(0,26),500,20,Color("532a06"))

func voyage_name():
    if storming():return "Công phá pháo đài  ·  "+War.NAMES[g.siege.id]
    if hunting():return "Săn vua liên tiếp  ·  Hạ %d trên %d trùm"%[r.rulers.won,r.rulers.list.size()]
    return super.voyage_name()

# --- routing ----------------------------------------------------------------------------
func _draw():
    super._draw()
    if not g or not g.player or g.primer.active:return
    if g.mode=="breather":breather_ui()
    elif g.mode=="home":
        match sheet:
            "hunts":hunts_page(g.dock)
            "forts":forts_page(g.dock)

func parent_sheet():return "voyages" if sheet in ["hunts","forts"] else super.parent_sheet()

func workshop(action_id,n):
    if action_id in ["hunts","forts"]:
        g.dock.cycle.roll(g.dock.coral.today())
        sheet=action_id
    elif action_id=="resume":g.chase.resume(g)
    elif action_id.begins_with("chase"):g.sail(false,-1,"hunt%d"%n)
    elif action_id.begins_with("siege"):g.sail(false,-1,"fort%d"%clampi(n,0,2))
    else:super.workshop(action_id,n)
