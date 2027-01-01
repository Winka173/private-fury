extends "res://fury/warroom.gd"
# What the great sea battle draws: its card and page in the port, the two fleets' strength over the fight,
# and the signs that tell friend from foe. The rules are in armada.gd.
const Fleet=preload("res://fury/armada.gd")
const OURS=Color("58b4ff")
const THEIRS=Color("f0503c")
func sea_battle():return r!=null and r.has("armada")

# --- the port -----------------------------------------------------------------------
func campaigns(port,box,step):
    super.campaigns(port,box,step)
    box.position.y+=2.*step
    var story=port.coral
    var first=Fleet.open(story,0)
    var won=story.fleet_best.filter(func(t):return t>0)
    var show=clampi(won.size(),0,2)
    if not Fleet.open(story,show):show=maxi(0,show-1)
    strip(box,Fleet.SEAS[show],"Đại hải chiến","Cả hạm đội của bạn đấu hạm đội địch" if first else "Thắng ải 20 để mở",
        ("Trận đã thắng: %d/3"%won.size()+("  ·  Nhanh nhất %s"%time_label(won.min()) if won else "")) if first else "","shop_fleets",first,-2 if first else -1,1,"fleet%d"%show)

func fleets_page(port):
    buttons.clear()
    var L=col_l()
    var R=col_r()
    var B=base()
    var story=port.coral
    purse(port)
    var y=B-1004.
    shelf(y)
    heading("Đại hải chiến","Hạ hết quân dự bị để lôi kỳ hạm địch ra",y-6)
    y+=88.
    # Who sails with the captain.
    var mine=Fleet.muster_roll(port)
    fit("Tàu của bạn vào trận" if mine else "Chưa có tàu khác  ·  Tàu thuê sẽ lấp hàng",Vector2(L,y+6),420,21,Color("dbe7e4"),-1)
    text_at("Số tàu: %d"%mine.size(),Vector2(R,y+6),22,Color("8fd0ff"),1,0)
    for i in 8:
        var at=Vector2(L+42+i*80.6,y+62)
        draw_circle(at,33,Color(.01,.06,.09,.55),true,-1,true)
        if i<mine.size():
            fleet_icon(mine[i],at,176,Color.WHITE,port.tiers[mine[i]])
            draw_arc(at,33,0,TAU,36,OURS,2.5,true)
        else:draw_arc(at,33,0,TAU,36,Color(1,1,1,.16),2.,true)
    fit("Nâng cấp tàu nào, tàu đó đánh khỏe hơn. Tàu chìm chỉ về cảng sửa.",Vector2(L,y+114),R-L,20,Color("b9d0d0"),-1)
    y+=138.
    for n in 3:
        var open=Fleet.open(story,n)
        var box=Rect2(L,y,R-L,206)
        framed("fleet%d"%n,box,Color.WHITE if open else Color(.20,.28,.33),.42,Color("d1ab6c") if open else Color("3b5a63"))
        draw_rect(Rect2(L,y,250,206),Color(.01,.06,.10,.80))
        shade(Rect2(L+250,y,330,206),Color(.01,.06,.10,.80))
        bold(Fleet.NAMES[n],Vector2(L+20,y+40),400,34,PAPER if open else Color("8fabad"),Color("04141b"),-1)
        fit(Fleet.STORY[n],Vector2(L+20,y+80),420,20,Color("dbe7e4") if open else Color("8fabad"),-1)
        if not open:
            paint_art("lock",Vector2(R-90,y+96),84)
            fit("Thắng ải %d để mở"%Fleet.GATES[n],Vector2(L+20,y+146),380,23,Color("ffd88e"),-1)
            y+=216.
            continue
        var done=story.fleet_best[n]>0
        var today=Fleet.fresh(story,n)
        fit("Tàu ta: %d  ·  Tàu địch: %d  ·  Cấp %d"%[Fleet.LINE[n][0]+Fleet.RESERVE[n][0]+1,Fleet.LINE[n][1]+Fleet.RESERVE[n][1]+1,Fleet.LEVELS[n]],Vector2(L+20,y+112),410,20,Color("b9d0d0"),-1)
        fit("Kỷ lục %s"%time_label(story.fleet_best[n]) if done else "Chưa thắng trận này",Vector2(L+20,y+144),400,22,Color("ffe08a"),-1)
        fit(("Thắng hôm nay: %d vàng, %d bản vẽ"%[Fleet.SPOILS[n],int(Fleet.PLANS[n]/2.)*4] if today else "Đã nhận thưởng hôm nay") if done else "Lần đầu: %d kim cương, %d mảnh thức tỉnh"%[Fleet.GEMS[n],Fleet.SHARDS[n]],Vector2(L+20,y+176),410,20,PAPER,-1)
        bold("Xuất trận",solid_button(Rect2(R-212,y+106,196,88),"gold","shop_armada%d"%n),180,30,Color("4a2505"))
        y+=216.
    chevron(Rect2(L,B-122.,92,92))

# --- words that change with the mode ---------------------------------------------------
func chief_up():return sea_battle() and r.armada.flag>0
func bar_up():return super.bar_up() or sea_battle() and r.start
func brief():return [Fleet.NAMES[g.armada.id],"Cả hạm đội cùng ra khơi"] if sea_battle() else super.brief()
func card_place():return "Đại hải chiến  ·  "+Fleet.NAMES[g.armada.id] if sea_battle() else super.card_place()
func card_face():return ("chief%d" if chief_up() else "fleet%d")%g.armada.id if sea_battle() else super.card_face()
func card_name():return (Fleet.CHIEFS if chief_up() else Fleet.NAMES)[g.armada.id] if sea_battle() else super.card_name()
func card_line():return ("KỲ HẠM ĐỊCH" if chief_up() else "ĐẠI HẢI CHIẾN") if sea_battle() else super.card_line()
func card_note():return ("Đánh chìm nó là toàn thắng" if chief_up() else Fleet.STORY[g.armada.id]) if sea_battle() else super.card_note()
func voyage_name():return "Đại hải chiến  ·  "+Fleet.NAMES[g.armada.id] if sea_battle() else super.voyage_name()

# --- at sea -------------------------------------------------------------------------------
func sea_ui(port):
    if sea_battle() and r.armada.has("over"):
        var show=smoothstep(0.,.6,r.time-r.armada.over)
        shade_on(self,Rect2(0,0,bounds.x,150),Color(0,0,0,.6*show),false)
        shade_on(self,Rect2(0,bounds.y-190,bounds.x,190),Color(0,0,0,.6*show),true)
        bold("Kỳ hạm đã chìm  ·  Toàn thắng!",Vector2(c.x,bounds.y*.78),660,38,Color(1.,.88,.54,show),Color(.2,.05,0.,show))
        return
    super.sea_ui(port)
    if sea_battle() and r.start:strength_bar()

# A tug of war: blue pushes from the left, red from the right, and where they meet is how the day stands.
func strength_bar():
    var w=r.armada
    var ours=w.ours+w.get("mine",0)
    var theirs=w.theirs+w.get("others",0)+int(w.flag<2)
    var box=Rect2(c.x-226,roof+158,452,26)
    var share=clampf(ours/float(maxi(1,ours+theirs)),.04,.96)
    var old=ghosts.get("tug",share)
    share=move_toward(old,share,.004)
    ghosts.tug=share
    draw_style_box(flat(Color(.01,.05,.08,.86),13),box.grow(3))
    var meet=box.position.x+box.size.x*share
    draw_style_box(flat(g.sides.hostile_tone(),11),box)
    draw_style_box(flat(OURS,11),Rect2(box.position,Vector2(maxf(22.,box.size.x*share),box.size.y)))
    draw_style_box(flat(Color(1,1,1,.22),5),Rect2(box.position+Vector2(8,3),Vector2(box.size.x-16,8)))
    draw_line(Vector2(meet,box.position.y-7),Vector2(meet,box.end.y+7),Color("06202c"),9.,true)
    draw_line(Vector2(meet,box.position.y-5),Vector2(meet,box.end.y+5),PAPER,4.,true)
    for side in 2:
        var at=Vector2(box.position.x-34 if side==0 else box.end.x+34,box.get_center().y)
        var tone=OURS if side==0 else g.sides.hostile_tone()
        draw_style_box(flat(Color(.01,.05,.08,.9),16),Rect2(at-Vector2(33,24),Vector2(66,48)))
        draw_style_box(flat(tone.darkened(.45),14),Rect2(at-Vector2(30,21),Vector2(60,42)))
        bold(str(ours if side==0 else theirs),at,58,30,PAPER,Color("06141b"))
    if w.flag==1 and g.boss_age>=2.:
        text_at(Fleet.CHIEFS[g.armada.id],Vector2(c.x,roof+236),21,Color("ffd88e"),0,5)
        life_bar(Rect2(c.x-226,roof+198,452,20),w.get("flag_hp",1.),RED,"chief")
        # Where it changes its way of fighting.
        for share_at in [.33,.66]:draw_line(Vector2(c.x-224+448*share_at,roof+200),Vector2(c.x-224+448*share_at,roof+216),Color(.01,.05,.08,.85),3.)

# Signs over the ships. Friends: a thin blue bar. Foes: red, and only those the captain can reach say more.
# Returns the crippled ship that can be taken now.
func line_signs(screen):
    var me=g.player.p
    var w=r.get("armada",{})
    var take=null
    var near=9.
    for e in g.enemies:
        if e.hp<=0 or e.has("yielded"):continue
        var away=e.p.distance_to(me)
        var pt=g.project(e.p,5.6*e.size)
        if e.has("flagship"):
            if not screen.has_point(g.project(e.p,1.)):signs.pin(pt,RED,"foe%d"%[7,9,16][g.armada.id],6.)
            elif screen.has_point(pt) and g.boss_age>2.6:chief_sign(pt)
            continue
        if not screen.has_point(pt):continue
        if g.can_board(e) and away<near:
            near=away
            take=e
            continue
        if away<8.5 and e.hp<e.max:
            life_bar(Rect2(pt-Vector2(31,5),Vector2(62,11)),e.hp/float(e.max),RED,str(e.id))
        else:
            var wide=34.*e.hp/float(e.max)
            draw_rect(Rect2(pt-Vector2(19,4),Vector2(38,8)),Color(.01,.05,.08,.8))
            draw_rect(Rect2(pt-Vector2(17,2),Vector2(wide,4)),g.sides.hostile_tone())
    var cry=w.get("cry")
    for b in r.boats:
        if not b.has("ally") or b.hp<=0:continue
        var pt=g.project(b.p,6.*b.size)
        if cry!=null and b.id==cry.id:
            if screen.has_point(g.project(b.p,1.)):help_sign(pt,b.hp/float(b.max))
            else:signs.pin(pt,OURS,"buoy",5.)
            continue
        if not screen.has_point(pt):continue
        draw_rect(Rect2(pt-Vector2(23,5),Vector2(46,10)),Color(.01,.05,.08,.85))
        draw_rect(Rect2(pt-Vector2(21,3),Vector2(42.*b.hp/float(b.max),6)),Color("9dffb0") if b.get("mend_until",0.)>r.time else OURS)
    # The captain's own ship: a gold arrow over the mast that nothing else wears.
    var top=g.project(me,7.2*g.player.size)-Vector2(0,8.+(0. if calm() else 3.*sin(g.clock*3.4)))
    for k in 2:
        var s=1. if k else 1.34
        draw_colored_polygon(PackedVector2Array([top+Vector2(-17,-13)*s,top+Vector2(0,-6)*s,top+Vector2(17,-13)*s,top+Vector2(0,13)*s]),Color("ffd75e") if k else Color(.02,.06,.09,.9))
    return take

func help_sign(pt,share):
    var beat=0. if calm() else .5+.5*sin(g.clock*8.)
    var at=pt-Vector2(0,20)
    signs.taken.append(Rect2(at-Vector2.ONE*32,Vector2.ONE*64))
    draw_circle(at,31.+5.*beat,Color(1.,.35,.2,.35),true,-1,true)
    draw_circle(at,28,Color(.01,.06,.10,.9),true,-1,true)
    draw_arc(at,25,-PI*.5,-PI*.5+TAU*clampf(share*2.6,.03,1.),40,Color("ff6a4a").lerp(Color.WHITE,.4*beat),5.,true)
    paint_art("buoy",at,42)

func chief_sign(pt):
    var at=pt-Vector2(0,24)
    draw_colored_polygon(PackedVector2Array([at+Vector2(-22,8),at+Vector2(-26,-16),at+Vector2(-12,-5),at+Vector2(0,-23),at+Vector2(12,-5),at+Vector2(26,-16),at+Vector2(22,8)]),Color(.01,.05,.08,.9))
    draw_colored_polygon(PackedVector2Array([at+Vector2(-18,5),at+Vector2(-21,-11),at+Vector2(-10,-1),at+Vector2(0,-18),at+Vector2(10,-1),at+Vector2(21,-11),at+Vector2(18,5)]),Color("ffcf5a"))

# --- routing --------------------------------------------------------------------------------
func _draw():
    super._draw()
    if not g or not g.player or g.primer.active:return
    if g.mode=="home" and sheet=="fleets":fleets_page(g.dock)

func parent_sheet():return "voyages" if sheet=="fleets" else super.parent_sheet()

func workshop(action_id,n):
    if action_id=="fleets":sheet="fleets"
    elif action_id.begins_with("armada"):g.sail(false,-1,"armada%d"%clampi(n,0,2))
    else:super.workshop(action_id,n)
