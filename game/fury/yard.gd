extends "res://fury/portrait.gd"
# Shipyard, gun choice and refit ceremony. Everything else stays in portrait.gd.
const TIERCOL=[Color("cfc6ad"),Color("62b8ff"),Color("c990ff"),Color("ffa24d")]
const LEAF=Color("8fe06a")
const RUST=Color("ff9983")
const ROLE=["Tàu to ở xa  ·  Một viên thẳng","Tàu nhỏ, nhanh  ·  Bắn liên tục","Cụm địch áp sát  ·  Năm viên tỏa quạt","Đội hình chậm, đông  ·  Rơi cầu vồng, nổ lan"]
const TOOLS=[["Mũi đâm","Pháo mũi"],["Mìn","Phao mồi"],["Lướt né","Căng gió"]]
const TOOLTIP=[["Lao thẳng qua đội hình","Bắn phía trước khi rượt đuổi"],["Gài kẻ bám theo","Kéo đạn địch đi chỗ khác"],["Vừa trúng đạn là tự lách đi","Lướt sát đạn thì tự tăng tốc"]]
const ARROWTIP=["Bắn nhanh","Làm chậm","Xuyên hai tàu"]
const TOOLGATE=[14,13,17]
var from_yard=false
var picked=-1
var stage=preload("res://fury/stage.gd").new()
var textures={}
var boxes={}
var voices={}
var held_id=-1
var held_key=""
var held_rect=Rect2()
var was_view=""
var enter=1.
var gold_seen=-1.
var gems_seen=-1.
var gold_free=true
var purse_shake=-10.
var pops={}
var reach_seen=18.
var sail_pick=-1
const MARGIN={"disc":78,"frame":72,"plaque":40,"tile":18,"rim":18,"rim_bold":18,"track":12,"fill":9,"pill":22,"btn_gold":26,"btn_green":26,"btn_wood":26,"btn_red":26,"btn_off":26}
const SAILS=["Buồm gốc","Buồm Ánh Trăng","Buồm Đỏ","Buồm Mặt Trời","Buồm Tinh Vân","Buồm Ngọc Bích","Buồm San Hô","Buồm Hắc Kỳ","Buồm Bạch Kim","Buồm Hoàng Gia"]
const SAILCOL=[Color("e9dcc0"),Color("93caff"),Color("e55938"),Color("ecd176"),Color("af85ff"),Color("3fc9a0"),Color("ff8fa3"),Color("3a4152"),Color("f2f6ff"),Color("2f55d4")]
# The shelf shows four sails and a key to the next four.
const SAILROW=[0,2,3,1,4,5,6,7,8,9]
const SAILFEE={2:750,3:10,5:15,6:15,7:20,8:20,9:30}
var sail_page=0
const TOOLART=[["ram","gun0"],["mine","buoy"],["sail0","sail1"]]

func _ready():
    super._ready()
    font.base_font=preload("res://art/BeVietnamPro-SemiBold.ttf")
    serif.base_font=preload("res://art/Bevan.ttf")
    serif.variation_opentype={}
    serif.spacing_space=5
    stage.g=g
    stage.ui=self
    stage.mouse_filter=Control.MOUSE_FILTER_IGNORE
    stage.visible=false
    stage.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    get_parent().add_child.call_deferred(stage)
    stage.set_anchors_and_offsets_preset.call_deferred(Control.PRESET_FULL_RECT)

# --- skin --------------------------------------------------------------------
func tex(name_of):
    if not textures.has(name_of):textures[name_of]=load("res://art/ui/"+name_of+".png")
    return textures[name_of]

# Painted pictures are optional. Without the file the drawn version stays.
var paintings={}
func painting(name_of):
    if not paintings.has(name_of):
        var file="res://art/paint/"+name_of+".png"
        paintings[name_of]=load(file) if ResourceLoader.exists(file) else null
    return paintings[name_of]

# Fills the box and keeps the proportions. The anchor picks which part stays.
func fill_with(node,picture,box,tint=Color.WHITE,anchor=.5):
    var full=picture.get_size()
    var k=maxf(box.size.x/full.x,box.size.y/full.y)
    var part=box.size/k
    node.draw_texture_rect_region(picture,box,Rect2((full-part)*Vector2(.5,anchor),part),tint)

func nine_on(node,name_of,rect,col=Color.WHITE):
    if name_of=="disc":
        node.draw_texture_rect(tex(name_of),rect,false,col)
        return
    if not boxes.has(name_of):
        var style=StyleBoxTexture.new()
        style.texture=tex(name_of)
        style.set_texture_margin_all(MARGIN[name_of])
        boxes[name_of]=style
    boxes[name_of].modulate_color=col
    node.draw_style_box(boxes[name_of],rect)

func nine(name_of,rect,col=Color.WHITE):
    nine_on(self,name_of,rect,col)

func paint_art(name_of,p,side,col=Color.WHITE):
    draw_texture_rect(tex(name_of),Rect2(p-Vector2.ONE*side*.5,Vector2.ONE*side),false,col)

func typeface(s,p,sz=24,col=PAPER,align=0):
    super.typeface(s,p,maxi(18,roundi(sz*.86)),col,align)

# Shrinks to its width, but never under 18. Then it breaks into two lines.
func fit(s,p,w,size=22,color=IVORY,align=0):
    var line=loc(s)
    size=maxi(18,roundi(size*1.14) if signs.big else size)
    var wide=font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
    if wide<=w:
        text_at(s,p,size,color,align,0)
        return
    if floori(size*w/wide)>=18:
        text_at(s,p,floori(size*w/wide),color,align,0)
        return
    var word=line.split(" ")
    var best=1
    var least=INF
    for i in range(1,word.size()):
        var span=maxf(font.get_string_size(" ".join(word.slice(0,i)),HORIZONTAL_ALIGNMENT_LEFT,-1,18).x,font.get_string_size(" ".join(word.slice(i)),HORIZONTAL_ALIGNMENT_LEFT,-1,18).x)
        if span<least:
            least=span
            best=i
    text_at(" ".join(word.slice(0,best)),p-Vector2(0,10),18,color,align,0)
    text_at(" ".join(word.slice(best)),p+Vector2(0,11),18,color,align,0)

# --- column, safe area and preferences ----------------------------------------
func col_l():return c.x-324.
func col_r():return c.x+324.
func base():return bounds.y-sill
var system_calm=false
func prefs():return g.story_port
func calm():
    return system_calm if prefs().calm<0 else prefs().calm==1

func apply_prefs():
    var own=prefs()
    for port in [g.story_port,g.trial_port]:port.sound=own.sound
    g.d.sound=own.sound
    g.d.volume=own.volume
    g.d.music=own.music
    if g.has_method("set_detail"):g.call("set_detail",own.detail)
    g.apply_settings()

func layout():
    super.layout()
    if desktop:return
    var safe=DisplayServer.get_display_safe_area()
    var screen=DisplayServer.screen_get_size()
    if screen.y<=0 or screen.x>screen.y:return
    var per=bounds.y/screen.y
    roof=clampf(safe.position.y*per-14.,0.,120.)
    sill=clampf((screen.y-safe.end.y)*per-10.,0.,80.)

func touch_box(rect):
    return rect.grow_individual(maxf(0.,88.-rect.size.x)*.5,maxf(0.,88.-rect.size.y)*.5,maxf(0.,88.-rect.size.x)*.5,maxf(0.,88.-rect.size.y)*.5)

func chevron(back,key="back"):
    draw_style_box(flat(Color(1,1,1,.17 if press_of(back) else .09),18),back)
    draw_polyline(PackedVector2Array([back.get_center()+Vector2(9,-17),back.get_center()+Vector2(-9,0),back.get_center()+Vector2(9,17)]),PAPER,6.,true)
    buttons.append([back,key])

# Rounded box with one smooth gradient.
func soft_box(rect,r,top,low):
    var pts=PackedVector2Array()
    var cols=PackedColorArray()
    var mid=[rect.position+Vector2(r,r),Vector2(rect.end.x-r,rect.position.y+r),rect.end-Vector2(r,r),Vector2(rect.position.x+r,rect.end.y-r)]
    for k in 4:
        for i in 9:
            var p=mid[k]+Vector2.from_angle(PI+PI*.5*k+PI*.5*i/8.)*r
            pts.append(p)
            cols.append(top.lerp(low,(p.y-rect.position.y)/rect.size.y))
    draw_polygon(pts,cols)
    pts.append(pts[0])
    cols.append(cols[0])
    draw_polyline_colors(pts,cols,1.2,true)

# Wood-type label that shrinks to its box.
func bold(s,p,w,sz,col=PAPER,edge=Color(0,0,0,0),align=0):
    s=loc(s)
    if signs.big and sz<34:sz=roundi(sz*1.12)
    var wide=serif.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
    if wide>w:
        sz=maxi(18,floori(sz*w/wide))
        wide=serif.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
    var q=(p+Vector2(-(align+1)*wide*.5,sz*.34)).round()
    if ledger!=null:jot(serif,s,p,sz,align)
    if edge.a>0.:draw_string_outline(serif,q+Vector2(0,2),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,5,edge)
    draw_string(serif,q,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

func bevel(rect,cut,fill_col,border,width=1.5):
    if rect.size.x<37. or rect.size.y<37.:
        super.bevel(rect,cut,fill_col,border,width)
        return
    var radius=mini(18,int(rect.size.y*.3))
    if width>=2.4 and border.a>0.:draw_style_box(flat(border,radius+3),rect.grow(3))
    if fill_col.a>0.:draw_style_box(flat(fill_col,radius),rect)
    if fill_col.a>.5:draw_style_box(flat(Color(1,1,1,.05),radius),Rect2(rect.position+Vector2(3,3),Vector2(rect.size.x-6,rect.size.y*.4)))

func press_of(rect):
    return held_id!=-1 and held_rect.grow(1).encloses(rect) and held_rect.get_center().distance_to(rect.get_center())<4.

# One look for every button: flat glass, or a raised gold or green key.
func press_face(rect,kind):
    var down=press_of(rect)
    if kind in ["gold","green"]:
        raised_key(rect,kind)
        return Vector2(0,2 if down else -3)
    if kind=="wood":draw_style_box(flat(Color(.01,.09,.13,.62),mini(18,int(rect.size.y*.3))),rect)
    draw_style_box(flat(Color(1,1,1,.20 if down else (.11 if kind=="wood" else .04)),mini(18,int(rect.size.y*.3))),rect)
    return Vector2(0,1 if down else -1)

func plate(rect,hot=false,active=true):
    if rect.size.y<40.:
        super.plate(rect,hot,active)
        return
    press_face(rect,"gold" if hot else ("wood" if active else "off"))

func compass_frame(rect):
    var ink=Color(.008,.075,.105,.965)
    if rect.end.y>bounds.y-70.:
        # A shelf that rises out of the sea. No box around it.
        shade_on(self,Rect2(0,rect.position.y-104,bounds.x,108),ink,true)
        draw_rect(Rect2(0,rect.position.y+4,bounds.x,bounds.y-rect.position.y+120),ink)
        return
    draw_style_box(flat(Color(0,0,0,.30),42),rect.grow(5))
    draw_style_box(flat(Color(.02,.12,.16,.95),38),rect)
    shade_on(self,Rect2(rect.position.x+38,rect.position.y+2,rect.size.x-76,2),Color(1,.86,.6,.35),true)

func ribbon(p,w,label,fs=22):
    bold(label,p-Vector2(0,3),w,fs+4,Color("ffe3a8"),Color("04141b"))
    var half=minf(w*.30,120.)
    for side in [-1,1]:draw_polygon(PackedVector2Array([p+Vector2(side*5,fs*.5+15),p+Vector2(side*half,fs*.5+16.5),p+Vector2(side*5,fs*.5+18)]),PackedColorArray([OCHRE,Color(OCHRE,0.),OCHRE]))

func button_box(rect,label,key,hot=false,fs=26):
    var shift=press_face(rect,"gold" if hot else "wood")
    bold(label,rect.get_center()+shift,rect.size.x-34,roundi(fs*.94),Color("4a2505") if hot else PAPER)
    buttons.append([rect,key])

func badge(id,point,side=55.,shade_col=OCHRE):
    if id==9:paint_art("chest0" if side>42. else "coin",point,side*1.35)
    else:super.badge(id,point,side,shade_col)

func gun_mark(pt,kind,unique):
    if not unique:paint_art("gun"+str(kind),pt,72)
    elif kind>=0:paint_art("unique"+str(kind),pt,66)
    else:
        for j in 8:draw_arc(pt,20,j*PI/4.,j*PI/4.+.45,6,Color("7fa9ad"),2.5,true)
        line(pt-Vector2(8,0),pt+Vector2(8,0),Color("7fa9ad"),3.)
        line(pt-Vector2(0,8),pt+Vector2(0,8),Color("7fa9ad"),3.)

func purse_point():
    return Vector2(40,roof+60)

func coins_text(v):
    var s=str(roundi(v))
    for i in range(s.length()-3,0,-3):s=s.insert(i,"," if g.dock.english else ".")
    return s

func purse(port):
    var jolt=Vector2(sin((g.clock-purse_shake)*70.)*7.*maxf(0.,1.-(g.clock-purse_shake)*2.4),0) if g.clock-purse_shake<.42 else Vector2.ZERO
    for i in (2 if port.coral else 1):
        var box=Rect2(Vector2(20,roof+33+58*i)+jolt,Vector2(158,54))
        nine("pill",box,Color(1.5,.8,.7) if jolt!=Vector2.ZERO else Color.WHITE)
        var rolling=absf((gold_seen-port.gold) if i==0 else (gems_seen-port.coral.diamonds))>1.
        paint_art("coin" if i==0 else "gem",box.position+Vector2(22,26),(62. if i==0 else 52.)*(1.12 if rolling else 1.))
        bold(coins_text(gold_seen if i==0 else gems_seen),box.position+Vector2(146,26),92,23,PAPER,Color(0,0,0,0),1)
    if port.coral and sheet=="":
        # The gem purse opens the shop; the gold purse opens the treasure room.
        var plus=Rect2(Vector2(186,roof+101)+jolt,Vector2(34,34))
        draw_style_box(flat(LEAF,17),plus)
        draw_rect(Rect2(plus.get_center()-Vector2(9,2),Vector2(18,4)),Color.WHITE)
        draw_rect(Rect2(plus.get_center()-Vector2(2,9),Vector2(4,18)),Color.WHITE)
        buttons.append([Rect2(8,roof+24,172,128),"shop_depot"])
        buttons.append([Rect2(180,roof+74,88,88),"shop_market"])

func sound(name_of,pitch=1.,level=-4.):
    if g.test and not g.has_meta("loud") or not g.d.sound:return
    g.powder.bank.play(name_of,level+4.,pitch)

func buzz(ms):
    if not g.test and prefs().haptics:Input.vibrate_handheld(ms)

func pop(key):
    pops[key]=g.clock

func popped(key):
    var u=g.clock-pops.get(key,-10.)
    return 1.+.20*sin(minf(1.,u/.32)*PI) if u<.32 else 1.

# One clock for transitions, money and moments. The studio calls it every home frame.
var prefs_set=false
func tick(dt):
    var port=g.dock
    if not prefs_set:
        prefs_set=true
        signs.ui=self
        signs.g=g
        signs.restore(not g.test)
        if not g.test:apply_prefs()
    stage.tick(dt)
    flights_tick()
    var gems=port.coral.diamonds if port.coral else 0
    if gold_seen<0.:
        gold_seen=port.gold
        gems_seen=gems
    if gold_free:
        gold_seen=lerpf(gold_seen,port.gold,1.-exp(-dt*7.))
        if absf(gold_seen-port.gold)<1.:gold_seen=port.gold
    gems_seen=lerpf(gems_seen,gems,1.-exp(-dt*8.))
    if absf(gems_seen-gems)<.5:gems_seen=gems
    reach_seen=lerpf(reach_seen,Kit.REACH[candidate]*[1.,1.22,.8][preview_barrel],1.-exp(-dt*11.))
    var view=sheet+str(focus_slot in [2,10])
    if view!=was_view:
        was_view=view
        enter=0.
        held_id=-1
    enter=minf(1.,enter+dt/.24)
    var e=1.-pow(1.-enter,3.)
    position.y=0. if calm() else (1.-e)*46.
    if not stage.busy():modulate.a=.15+.85*e

# --- shared rules -----------------------------------------------------------
func parent_sheet():
    return "outfit" if sheet=="gear" and from_yard else ""

func can_raise(gun):
    var port=g.dock
    return port.available(0,gun) and port.grade[gun]<port.grade_cap() and port.prints[gun]>=Kit.COST[port.grade[gun]]

func can_raise_arrow():
    var port=g.dock
    return port.coral and port.arrow_grade<port.grade_cap() and port.prints[1]>=Kit.COST[port.arrow_grade]

func can_refit(h):
    var port=g.dock
    return port.coral and port.owned(h) and port.tiers[h]<port.tier_cap() and port.gold>=port.price(h)

# Volley damage, reload, reach and damage per second for one gun.
func ballistics(gun,rank,fork,barrel):
    var hit=Kit.POWER[gun]*Kit.MULT[rank]*(5. if gun==2 else 1.)*(1.25 if rank==3 and not fork else 1.)
    var load_time=Kit.RELOAD[gun]*[1.,1.17,.78][barrel]*(.78 if rank==3 and fork else 1.)
    return [hit,load_time,Kit.REACH[gun]*[1.,1.22,.8][barrel],hit/load_time]

func side_rate(side):
    var port=g.dock
    var total=0.
    var guns=port.active_guns()
    for i in range(side,guns.size(),2):
        var gun=guns[i]
        total+=ballistics(gun,port.grade[gun],port.fork[gun],port.tuning[port.hull][2*i])[3]
    return total

func short(v):
    return str(snappedf(v,.1)).trim_suffix(".0")

func seen_grade(gun):
    return g.dock.grade[gun]

func forging():
    return stage.busy()

# --- input ------------------------------------------------------------------
var poke_at=Vector2.ZERO
var poke_time=-1.
func contact(idx,p,pressed):
    if chart_touch(idx,p,pressed):return
    if stage.busy():
        if pressed:stage.tap()
        return
    if g.mode=="home" and sheet=="":
        # A short tap on the scene itself, not on a button and not a drag.
        if pressed:
            poke_at=p
            poke_time=g.clock
        elif idx==orbit_id and p.distance_to(poke_at)<14. and g.clock-poke_time<.35:g.studio.poke(g,p)
    # Buttons sink on touch and act on release, so a finger can slide off to cancel.
    if pressed and g.mode!="play":
        if enter<.7:return
        for item in buttons:
            if item[0].has_point(p):
                if held_id!=-1:return
                held_id=idx
                held_key=item[1]
                held_rect=item[0]
                sound("tap",1.,-6.)
                buzz(8)
                queue_redraw()
                return
    elif not pressed and idx==held_id:
        var key=held_key
        var inside=held_rect.grow(16).has_point(p)
        held_id=-1
        queue_redraw()
        if inside:select_item(key)
        return
    super.contact(idx,p,pressed)

func reset_touch():
    super.reset_touch()
    held_id=-1
    if g.mode!="home":settle()

# Only the port animates its sheets. Battle and results must start fully opaque.
func settle():
    if stage.busy():stage.close()
    enter=1.
    was_view=""
    position=Vector2.ZERO
    modulate.a=1.

func select_item(key):
    if stage.busy():stage.close()
    var was=sheet
    var slot=key.to_int()
    if key.begins_with("slot") and not g.dock.slot_open(slot):
        var need=5 if slot==10 else Kit.gun_tier(g.dock.hull,int(maxi(0,slot-1)/2))
        feedback("Mở khi tàu lên bậc "+Kit.ROMAN[clampi(need,1,5)-1])
        return
    if key.begins_with("slot"):
        unique_pick=-1
        tuning_open=false
        from_yard=was=="outfit" or was=="gear" and from_yard
    var before=[g.dock.kits[g.dock.hull].duplicate(),g.dock.extra[g.dock.hull].duplicate()] if g.dock.coral else []
    var rates=[side_rate(0),side_rate(1)] if g.dock.coral else [0.,0.]
    super.select_item(key)
    if key.begins_with("equip") and was!=sheet:
        if focus_slot in [2,10]:
            var spot=focus_slot
            fly("unique"+str(key.to_int()),Vector2(c.x,base()-756.),Vector2(.3,.9),func():
                sound("seat",1.1)
                pop("u"+str(spot)))
        else:
            var moved_guns=[g.studio.aim]
            if before and paired:moved_guns.append(g.studio.aim^1)
            var wait=0. if calm() or g.test and not g.has_meta("show") else .46
            g.studio.mount_at=g.clock+wait
            g.studio.mount_guns=moved_guns
            for k in moved_guns.size():
                var i=moved_guns[k]
                fly("gun"+str(key.to_int()),Vector2(col_l()+key.to_int()*163.5+79.,base()-223.),i,func():
                    if k==0:
                        seat(moved_guns)
                        rate_old=rates
                        rate_at=g.clock)
        paired=false
        if from_yard and sheet=="":sheet="outfit"

var paired=false
# Guns run in and out with a clack, and their cards jump.
func seat(list):
    g.studio.mount_at=g.clock
    g.studio.mount_guns=list
    for i in list:pop("g"+str(i))
    sound("seat",1.,-3.)
    sound("rope",1.1,-7.)
    buzz(28)

func poor(text):
    purse_shake=g.clock
    sound("denied")
    buzz(20)
    feedback(text)

func rows_for_gun(gun,from,to):
    var port=g.dock
    var a=ballistics(gun,from,0,0)
    var b=ballistics(gun,to,port.fork[gun],0)
    var count=port.active_guns().count(gun)
    return [["Sát thương",a[0],b[0],""],["Mỗi giây",a[3],b[3],""],["Số khẩu mạnh lên",count,count,""]]

func workshop(action_id,n):
    var port=g.dock
    var h=port.hull
    var story=port.coral
    if action_id=="outfit":picked=-1
    if action_id=="depot":
        sail_pick=port.skin
        ware=0
    if action_id.begins_with("ware"):
        ware=n
        pop("w"+str(n))
        sound("stick36",1.2,-10.)
        return
    if action_id.begins_with("hunt"):
        select_item("chart")
        sea_index=int(n/10)
        select_item("stop"+str(n))
        return
    if action_id.begins_with("smith"):
        var at=port.active_guns().find(n)
        select_item("slot%d"%(0 if at<0 else (at if at<2 else at+1)))
        candidate=n
        return
    if action_id=="rank":
        var from=port.grade[candidate]
        if not port.upgrade(candidate):return
        g.persist()
        stage.play("gun",{"gun":candidate,"to":from+1,"name":Kit.GUN[candidate],"from":g.studio.focus,"bar":Vector2(c.x+150,bounds.y-200),
            "first":from<2,"rows":rows_for_gun(candidate,from,from+1)})
    elif action_id=="arank":
        var rank=port.arrow_grade
        super.workshop(action_id,n)
        if port.arrow_grade>rank:
            pop("t3")
            stage.play("item",{"art":"arrow"+str(port.arrow),"name":"Tên "+Kit.QUALITY[rank+1],"title":"CUNG THỦ MẠNH HƠN","note":"Áp dụng cho mọi tàu trong đội","col":TIERCOL[rank+1]})
    elif action_id=="hire":
        var id=g.studio.display
        if not story or port.owned(id):return
        var fee=port.gem_price(id)
        if story.diamonds<fee:
            poor("Thiếu %d kim cương"%(fee-story.diamonds))
            return
        if hire_for!=id or g.clock-hire_at>3.:
            hire_for=id
            hire_at=g.clock
            return
        hire_for=-1
        port.buy_ship(id)
        pop("t2")
        sound("gem")
        g.persist()
        feedback("Đã mua tàu  ·  "+Kit.HULLS[id])
    elif action_id=="train":
        var id=g.studio.display
        if not port.train(id):
            if port.owned(id) and port.levels[id]<port.level_cap(id):poor("Thiếu %d vàng"%(port.train_price(id)-port.gold))
            return
        pop("t2")
        g.persist()
        feedback("Cấp %d"%port.levels[id])
    elif action_id=="upgrade":
        var id=g.studio.display
        var tier=port.tiers[id]
        if not port.tier_up(id):
            if port.owned(id) and tier<port.tier_cap():poor("Thiếu %d vàng"%(port.price(id)-port.gold))
            return
        g.persist()
        roster_rank=0
        g.studio.preview_tier=0
        g.studio.hold=0.
        stage.play("ship",{"to":tier+1,"clock":g.clock,"name":Kit.HULLS[id],"old_guns":2*Kit.pairs(id,tier),"new_guns":2*Kit.pairs(id,tier+1),
            "rows":[["Trần cấp",port.CAPS[tier-1],port.CAPS[tier],""],["Tốc độ",100+port.speed_bonus(id,tier),100+port.speed_bonus(id,tier+1),"%"],["Ô lắp",Kit.slot_count(id,tier),Kit.slot_count(id,tier+1),""]]})
    elif action_id=="gold":
        if story.diamonds<3:
            poor("Thiếu %d kim cương  ·  Hạ trùm lần đầu để nhận"%(3-story.diamonds))
            return
        story.diamonds-=3
        port.gold+=120
        gold_free=false
        g.persist()
        stage.play("gold",{"amount":120})
    elif action_id.begins_with("print"):
        if not port.available(0,n):return
        if story.diamonds<2:
            poor("Thiếu %d kim cương  ·  Hạ trùm lần đầu để nhận"%(2-story.diamonds))
            return
        story.diamonds-=2
        port.prints[n]+=5
        g.persist()
        stage.play("prints",{"gun":n,"amount":5,"old":port.prints[n]-5,"now":port.prints[n],"need":maxi(1,Kit.COST[port.grade[n]]) if port.grade[n]<3 else 999,"name":Kit.GUN[n]})
    elif action_id=="drawer":
        tuning_open=not tuning_open
        sound("page")
    elif action_id.begins_with("unique"):
        unique_pick=n
        pop("up")
        sound("switch",1.1,-7.)
    elif action_id.begins_with("cloth"):
        sail_pick=n
        ware=10+n
        g.studio.sweep_at=g.clock
        pop("s"+str(n))
        sound("sail",1.1)
    elif action_id=="sailpage":
        sail_page=(sail_page+1)%3
        sound("stick36",1.2,-10.)
    elif action_id=="hoist":
        var paid=""
        if not sail_owned(sail_pick):
            paid="coin" if sail_pick==2 else "gem"
            if sail_pick==2:
                if port.gold<750:
                    poor("Thiếu %d vàng"%(750-port.gold))
                    return
                port.gold-=750
                port.skins|=1
            elif sail_pick==3:
                if story.diamonds<10:
                    poor("Thiếu %d kim cương  ·  Hạ trùm lần đầu để nhận"%(10-story.diamonds))
                    return
                story.diamonds-=10
                port.skins|=2
            elif sail_pick>=5:
                var fee=SAILFEE[sail_pick]
                if story.diamonds<fee:
                    poor("Thiếu %d kim cương"%(fee-story.diamonds))
                    return
                story.diamonds-=fee
                port.skins|=1<<(sail_pick-3)
            else:
                poor("Vượt tầng 5 Biển Vô Tận" if sail_pick==1 else "Cần 12 vé mùa")
                return
        port.skin=sail_pick
        g.persist()
        stage.play("sail",{"name":SAILS[sail_pick],"col":SAILCOL[sail_pick],"paid":paid})
    elif action_id.begins_with("setbarrel"):
        preview_barrel=n
        sound("switch",1.+.08*n)
        pop("b"+str(n))
    elif action_id.begins_with("setaim"):
        preview_priority=n
        sound("switch",.9+.08*n)
        pop("a"+str(n))
    elif action_id.begins_with("fork"):
        port.fork[candidate]=n
        sound("seat",1.1)
        pop("f"+str(n))
        g.persist()
    elif action_id=="pair":
        if not port.available(0,candidate):return
        var own_slot=focus_slot
        var other=g.studio.aim^1
        port.tuning[h][other*2]=preview_barrel
        port.tuning[h][other*2+1]=preview_priority
        if other<2:port.kits[h][other]=candidate
        else:port.extra[h][other-2]=candidate
        focus_slot=own_slot
        paired=true
        super.workshop("mount",0)
    elif action_id.begins_with("pick"):
        picked=-1 if picked==n else n
        pop("t"+str(n))
        sound("switch",1.1,-7.)
    elif action_id.begins_with("option"):
        if picked==3:
            if n<=(2 if port.coral.cleared>=43 else (1 if port.coral.cleared>=16 else 0)):port.arrow=n
            else:return
        elif n==0 or port.coral.cleared>=TOOLGATE[picked]:port.extra[h][4+picked]=n
        else:return
        var from=Vector2(col_l()+(n*326.+52. if picked<3 else n*147.+73.),base()-190.)
        var j=picked
        fly("arrow"+str(n) if j==3 else TOOLART[j][n],from,[Vector2(2.7,.6),Vector2(-2.6,.6),Vector2(0,2.2),Vector2(.6,1.)][j],func():demo_tool(j,n))
        g.persist()
    elif action_id=="choose" and port.owned(g.studio.display):
        super.workshop(action_id,n)
        g.studio.sweep_at=g.clock
        sound("sail")
        sound("rope",.9,-5.)
    elif action_id=="apply":
        super.workshop(action_id,n)
        var all=[]
        for i in port.active_guns().size():
            all.append(i)
            fly("gun"+str(port.gun_at(i)),Vector2(c.x+160.,base()-190.),i,func():pop("g"+str(i)),.09*i)
        seat(all)
        for j in 4:pop("t"+str(j))
    else:super.workshop(action_id,n)

# The fitted item shows itself once, where it lives on the hull.
func demo_tool(j,v):
    pop("t"+str(j))
    pop("o"+str(v))
    buzz(20)
    sound(["iron","seat","rope","bow"][j],1.,2.)
    var ship=g.player
    var fore=Vector2.from_angle(ship.dir)
    var reach=ship.size*2.9
    match j:
        0:g.effect(ship.p+fore*(reach+.3),"gun" if v else "splash")
        1:g.effect(ship.p-fore*(reach+.5),"spout" if v==0 else "splash")
        2:
            g.studio.sweep_at=g.clock
            for side in [-1,1]:g.effect(ship.p-fore*reach*.6+fore.orthogonal()*side*1.,"splash")
        3:g.effect(ship.p+fore.orthogonal()*2.5,"splash")
    if g.effects and g.effects[-1].kind=="gun":g.effects[-1].merge({"axis":fore,"weight":.6,"h":1.,"element":-1})

func sail_owned(k):
    var port=g.dock
    if k>=5:return bool(port.skins & (1<<(k-3)))
    return [true,port.coral.depth>=5,bool(port.skins & 1),bool(port.skins & 2),port.cycle.sail][k]

# --- pieces -----------------------------------------------------------------
func up_mark(p,s=1.):
    var bob=Vector2(0,sin(g.clock*4.)*1.5)
    draw_circle(p+bob,15*s,Color("0b2a1c"))
    ring(p+bob,15*s,LEAF,2.)
    poly([p.x-7*s,p.y+bob.y+5*s,p.x,p.y+bob.y-7*s,p.x+7*s,p.y+bob.y+5*s],LEAF)

func leaf_button(rect,label,key,fs=24):
    var glow=.5+.5*sin(g.clock*3.2)
    draw_texture_rect(tex("glow"),rect.grow_individual(46,34,46,34),false,Color(LEAF,.16+.16*glow))
    var shift=press_face(rect,"green")
    if label:bold(label,rect.get_center()+shift,rect.size.x-34,fs,Color.WHITE,Color("173c12"))
    buttons.append([rect,key])

func quiet(rect,label,fs=22):
    plate(rect,false,false)
    fit(label,rect.get_center(),rect.size.x-24,fs,ICE)

func meter(rect,have,need,col):
    var box=Rect2(rect.position-Vector2(0,maxf(0.,(24.-rect.size.y)*.5)),Vector2(rect.size.x,maxf(24.,rect.size.y)))
    nine("track",box)
    var w=(box.size.x-8.)*clampf(float(have)/maxf(1.,need),0.,1.)
    if w>18.:nine("fill",Rect2(box.position+Vector2(4,4),Vector2(w,box.size.y-8.)),col)

func segments(rect,labels,notes,active,key):
    var w=rect.size.x/labels.size()
    for i in labels.size():
        var box=Rect2(rect.position+Vector2(w*i,0),Vector2(w,rect.size.y)).grow_individual(-3,0,-3,0)
        var on=i==active
        bevel(box,8,Color("28606f") if on else Color("0f2c39"),OCHRE if on else Color("5b7a84"),3. if on else 1.5)
        var mid=box.get_center()
        bold(labels[i],mid-Vector2(0,14),w-22,19,PAPER if on else ICE)
        fit(notes[i],mid+Vector2(0,14),w-22,18,Color("ffd88e") if on else ICE)
        buttons.append([box,key+str(i)])

func header(title,sub,port,bright=false):
    # Wide screens bring the bright quay up behind the title, so the shade runs deeper there.
    var deep=bright or bounds.x>bounds.y*.62
    shade(Rect2(0,0,bounds.x,roof+(270 if deep else 190)),Color("021420ee" if deep else "021420d8"),true)
    typeface(title,Vector2(c.x+30,roof+66),37,PAPER)
    if sub:text_at(sub,Vector2(c.x+30,roof+106),18,Color("ffd88e") if deep else OCHRE,0,5 if deep else 3)
    purse(port)

# --- port -------------------------------------------------------------------
func round_key(p,r,key):
    var box=Rect2(p-Vector2.ONE*(r+8),Vector2.ONE*(r+8)*2.)
    draw_circle(p,r,Color(.01,.09,.13,.78 if not press_of(box) else .95),true,-1,true)
    draw_arc(p,r-1.5,0,TAU,40,Color(1,.86,.6,.38),2.,true)
    buttons.append([box,key])

# --- battle -----------------------------------------------------------------
var ghosts={}
func life_bar(rect,share,col,key=""):
    # Rounded bar. Lost health stays pale for a moment, then drains.
    var r=int(rect.size.y*.5)
    share=clampf(share,0.,1.)
    draw_style_box(flat(Color(.01,.05,.08,.82),r),rect)
    var room=rect.grow(-2.)
    if key!="":
        var old=ghosts.get(key,share)
        old=share if share>old else move_toward(old,share,maxf(.004,(old-share)*.06))
        ghosts[key]=old
        if old>share+.004:draw_style_box(flat(Color("fff0cf"),r-2),Rect2(room.position,Vector2(maxf(room.size.y,room.size.x*old),room.size.y)))
    if share<=0.:return
    var body=Rect2(room.position,Vector2(maxf(room.size.y,room.size.x*share),room.size.y))
    draw_style_box(flat(col,r-2),body)
    if rect.size.y>14.:draw_style_box(flat(Color(1,1,1,.24),int(r*.5)),Rect2(body.position+Vector2(4,2),Vector2(maxf(1.,body.size.x-8),body.size.y*.34)))

func hull_bar(rect,hp,top):
    var low=hp/float(top)<.3
    if low:draw_style_box(flat(Color(RED,.25+.2*sin(g.clock*9.)),24),rect.grow(6))
    life_bar(rect,hp/float(top),RED if low else Color("6ccf4a"),"me")
    bold("%d"%maxi(0,ceili(hp)),rect.get_center()-Vector2(0,1),160,24,Color.WHITE,Color("0b2a1c"))

func blast_orb(p,charge,ready):
    # Powder rises inside the port. No figures to read: full is bright.
    var pulse=.5+.5*sin(g.clock*6.) if not calm() else .5
    if ready:draw_texture_rect(tex("glow"),Rect2(p-Vector2.ONE*(150+14*pulse),Vector2.ONE*(300+28*pulse)),false,Color(1.,.62,.18,.75))
    draw_circle(p,82,Color(.01,.05,.08,.90),true,-1,true)
    draw_circle(p,68,Color("e29a35") if ready else Color("16323d"),true,-1,true)
    if ready:draw_circle(p-Vector2(0,5),62,Color("ffc45e"),true,-1,true)
    elif charge>2.:
        var top=1.-charge*.02
        var from=asin(clampf(top,-1.,1.))
        var pts=PackedVector2Array()
        for i in 33:pts.append(p+Vector2.from_angle(lerpf(from,PI-from,i/32.))*68.)
        for i in range(1,16):
            var u=i/16.
            pts.append(pts[32].lerp(pts[0],u)+Vector2(0,0. if calm() else 3.*sin(u*TAU+g.clock*4.)*sin(u*PI)))
        if charge<97.:draw_colored_polygon(pts,Color("a8651f"))
        else:draw_circle(p,68,Color("a8651f"),true,-1,true)
        draw_line(pts[32]+Vector2(4,0),pts[0]-Vector2(4,0),Color("ffc874"),3.,true)
    var gain=1.-clampf((g.clock-signs.charge_at)/.5,0.,1.)
    draw_arc(p,75,0,TAU,64,Color("ffd27a") if ready else Color(1.,.86,.6,.34+.6*gain),5.+5.*gain,true)
    paint_art("gun2",p-Vector2(0,14 if ready else 2),(96+8*pulse if ready else 104+10*gain),Color.WHITE if ready else Color(.80,.86,.90))
    if ready:bold("BẮN",p+Vector2(0,40),120,30,Color.WHITE,Color("4a2505"))

func gun_tile(p,side,item,rank,share,hot,boost,slots):
    var box=Rect2(p-Vector2.ONE*side*.5,Vector2.ONE*side)
    var col=TIERCOL[rank]
    if side<70.:
        # Extra guns: one small reload dial each, a gold dot per boost.
        draw_circle(p,24,Color(.01,.08,.11,.78),true,-1,true)
        paint_art("gun"+str(item),p,42,Color.WHITE if share>=1. else Color(.5,.57,.62))
        draw_arc(p,23,-PI*.5,-PI*.5+TAU*maxf(.01,share),32,MINT if hot else col,3.5,true)
        for j in boost:draw_circle(p+Vector2((j-(boost-1)*.5)*10.,24),4.,Color("ffd27a"),true,-1,true)
        return
    if hot:draw_style_box(flat(Color(MINT,.9),20),box.grow(4))
    draw_style_box(flat(Color(.01,.08,.11,.84),18),box)
    draw_style_box(flat(Color(col,.26),18),box)
    paint_art("gun"+str(item),p-Vector2(0,3),side*.96,Color.WHITE if share>=1. else Color(.55,.62,.68))
    if share<1.:draw_style_box(flat(Color(0,0,0,.42),14),Rect2(box.position,Vector2(side,side*(1.-share))))
    var gap=side/(slots+.6)
    for j in slots:draw_style_box(flat(Color("ffd27a") if j<boost else Color(1,1,1,.18),3),Rect2(box.position.x+gap*(j+.3)+2,box.end.y+7,gap-4,7))

# --- setting sail -------------------------------------------------------------
# sky top, sky bottom, sun, sea
const SKIES=[["2b9fc4","ffe3a6","fff3c4","117a86"],["2f8f9c","ffd08a","ffe9b0","0f6a63"],["1a2340","6d6b9a","c9b8ff","14304f"],["5f9fc9","eaf6ff","ffffff","2a6f9a"],
    ["3a0f16","ff7a2f","ffd25c","4a1414"],["0c1a2c","3f7f86","b9ffe2","0d2b38"],["0f5f86","9ff0e0","f4ffd8","0b5a72"],["0b0820","5a2f86","e6b0ff","140d33"],
    ["050b1e","1b4f74","ffe3a0","07304a"]]
var poster
var poster_key=""
func stage_poster():
    poster=SubViewport.new()
    poster.size=Vector2i(720,620)
    poster.own_world_3d=true
    poster.transparent_bg=true
    poster.msaa_3d=Viewport.MSAA_4X
    poster.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    add_child(poster)
    var cam=Camera3D.new()
    cam.projection=Camera3D.PROJECTION_ORTHOGONAL
    cam.size=8.6
    cam.rotation_degrees.x=-9.
    poster.add_child(cam)
    cam.position=Vector3(.3,2.5,0)+cam.basis.z*20.
    cam.current=true
    var hull=g.models.make(g.studio.hull_name(g.pilot,g.r.get("tier",1)),1.,true)
    hull.name="hull"
    poster.add_child(hull)
    if g.boss_trip:
        var foe=g.models.make(["tier_corsair_5","titan0","titan1","titan2","titan3","tier_ghost_5","titan4","titan5","titan7","titan6"][g.king_id()],1.,true)
        foe.name="foe"
        var lamp=ShaderMaterial.new()
        lamp.shader=load("res://loom.gdshader")
        lamp.set_shader_parameter("tone",Color(SKIES[g.r.zone][3]).darkened(.35))
        foe.material_override=lamp
        poster.add_child(foe)
        if int(g.r.zone) in [2,6,7]:
            var crown=g.models.make("crown%d"%g.r.zone,1.,true)
            crown.material_override=lamp
            foe.add_child(crown)

func _process(_dt):
    if g and g.primer.active:
        var key=str(g.pilot,"/",g.r.get("tier",1),"/",g.r.zone,"/",g.boss_trip)
        if poster and poster_key!=key:
            poster.queue_free()
            poster=null
        if not poster:
            poster_key=key
            stage_poster()
        queue_redraw()
    elif poster and g and not g.primer.active:
        poster.queue_free()
        poster=null

func voyage_card(progress,caption):
    var t=Time.get_ticks_msec()*.001
    var z=int(g.r.zone)
    var sky=SKIES[z].map(func(q):return Color(q))
    if not poster:return
    var hull=poster.get_node("hull")
    hull.rotation=Vector3(.05*sin(t*1.4),.42+.05*sin(t*.5),.055*sin(t*1.7))
    hull.scale=Vector3.ONE*minf(1.,4.1/hull.mesh.get_aabb().size.y)
    hull.position=Vector3(-.5,.10*sin(t*1.7+1.),0)
    var foe=poster.get_node_or_null("foe")
    if foe:
        var box=foe.mesh.get_aabb()
        foe.scale=Vector3.ONE*minf(5.6/box.size.y,9.2/maxf(box.size.x,box.size.z))
        foe.position=Vector3(1.1,-3.2-box.position.y*foe.scale.x+3.1*smoothstep(0.,.8,progress)+.10*sin(t),-9.)
        foe.rotation.y=-.75+.05*sin(t*.6)
    var sea=bounds.y*.62
    var scene=painting("sea%d"%z)
    if scene:
        fill_with(self,scene,Rect2(Vector2.ZERO,bounds))
        hull.position.y-=.2
        var at=bounds.y*.68
        draw_texture_rect(tex("glow"),Rect2(c.x-330,at-30,660,120),false,Color(.0,.08,.14,.75))
        draw_texture_rect(poster.get_texture(),Rect2(c.x-396,at-538,792,682),false)
        # A band of water over the keel that melts into the painting.
        var tone=sky[3].lightened(.10)
        for k in 2:
            var pts=PackedVector2Array()
            var cols=PackedColorArray()
            for i in 25:
                var u=i/24.
                pts.append(Vector2(c.x-360.+720.*u,at+26.+k*16.+7.*sin(u*17.+t*(1.3-k*2.))))
                cols.append(Color(tone,.92*pow(sin(PI*u),.5)))
            draw_polyline_colors(pts,cols.duplicate() if k else PackedColorArray(Array(cols).map(func(q):return Color(1.,1.,1.,q.a*.75))),5.,true)
            for i in 25:
                pts.append(Vector2(c.x+360.-720.*(i/24.),at+120.))
                cols.append(Color(tone,0.))
            draw_polygon(pts,cols)
        shade(Rect2(0,0,bounds.x,330),Color(sky[0].darkened(.75),.62),true)
        shade_on(self,Rect2(0,bounds.y-430,bounds.x,430),Color(.0,.06,.10,.92),true)
    else:
        draw_polygon(PackedVector2Array([Vector2.ZERO,Vector2(bounds.x,0),Vector2(bounds.x,sea),Vector2(0,sea)]),PackedColorArray([sky[0],sky[0],sky[1],sky[1]]))
        draw_rect(Rect2(0,sea,bounds.x,bounds.y-sea),sky[3].darkened(.55))
        var sun=Vector2(c.x+150,sea-250)
        draw_texture_rect(tex("glow"),Rect2(sun-Vector2.ONE*420,Vector2.ONE*840),false,Color(sky[2],.75))
        draw_circle(sun,96,Color(sky[2],.92),true,-1,true)
        for i in 5:
            var y=bounds.y*(.20+.065*i)
            var x=fposmod(i*237.+t*(9.+4.*i),bounds.x+520.)-260.
            for k in 3:draw_texture_rect(tex("glow"),Rect2(x-330.+k*110.,y-26.+k*9.,560.-k*70.,58.),false,Color(sky[1].lightened(.5),.42))
        if z in [2,5,7] and fmod(t,2.6)<.13:draw_rect(Rect2(Vector2.ZERO,bounds),Color(.85,.9,1.,.30))
        swell(sea-34,20.,t*.6,sky[3].lerp(sky[1],.42),bounds.y)
        swell(sea+2,24.,-t*.8+2.,sky[3].lerp(sky[1],.20),bounds.y)
        draw_texture_rect(poster.get_texture(),Rect2(c.x-396,sea-538,792,682),false)
        swell(sea+26,26.,t*1.1+4.,Color(sky[3],.94),bounds.y)
        swell(sea+96,22.,-t*1.3,sky[3].darkened(.28),bounds.y)
        shade_on(self,Rect2(0,sea+150,bounds.x,bounds.y-sea-150),sky[3].darkened(.72),true)
        shade(Rect2(0,0,bounds.x,330),Color(sky[0].darkened(.55),.75),true)
    text_at("HẢI VỰC %02d"%(z+1),Vector2(c.x,96),22,Color(1,1,1,.85))
    bold(Coral.BOOK.SEAS[z],Vector2(c.x,150),660,64,PAPER,sky[0].darkened(.75))
    var place="Thử thách ngày" if g.r.kind=="day" else ("Biển Vô Tận" if g.r.kind=="deep" else ("Ải %02d  ·  %s"%[g.r.stop+1,Coral.ROUTES[g.r.stop][0]] if g.r.kind=="story" and g.r.stop>=0 else ("Tinh anh  ·  Ải %02d"%(g.r.stop+1) if g.r.kind=="elite" else "")))
    if place:fit(place,Vector2(c.x,212),620,25,Color("ffe08a"))
    # Progress is a course line. The marker sails to the cross.
    var y=bounds.y-190.
    var a=Vector2(96,y)
    var b=Vector2(bounds.x-96,y)
    draw_dashed_line(a,b,Color(1,1,1,.35),4.,12.)
    draw_line(a,a.lerp(b,progress),Color("ffd27a"),6.,true)
    for d in [-1,1]:draw_line(b+Vector2(-13,-13*d),b+Vector2(13,13*d),RED,7.,true)
    var at=a.lerp(b,progress)
    draw_circle(at,20,Color("06202c"),true,-1,true)
    icon("boat",at,.62)
    text_at(caption,Vector2(c.x,y+50),19,ICE)
    var tips=["Xoay mạn trái hoặc phải về phía tàu địch để bắn.","Lái qua kiện đồ để tăng sức mạnh cho một mạn.","Lướt sát đạn hoặc khép vòng để nạp Bão pháo."]
    fit(tips[(int(g.r.stop)+g.dock.voyages)%3],Vector2(c.x,y+100),620,23,PAPER)

func swell(y,height,phase,col,floor_y):
    var pts=PackedVector2Array([Vector2(0,floor_y)])
    for i in 31:
        var x=bounds.x*i/30.
        pts.append(Vector2(x,y+height*(.62*sin(x*.0125+phase)+.38*sin(x*.027-phase*1.4))))
    pts.append(Vector2(bounds.x,floor_y))
    draw_colored_polygon(pts,col)
    draw_polyline(pts.slice(1,32),Color(col.lightened(.35),.8),3.,true)

func soft_card(rect):
    draw_style_box(flat(Color(.01,.08,.115,.80),24),rect)

# --- shipyard ---------------------------------------------------------------
func outfit(port):
    var h=port.hull
    var tier=port.tiers[h]
    header("KHO TRANG BỊ","CHẠM VÀO SÚNG ĐỂ ĐỔI",port,true)
    var top=roof+176.
    var low=base()-500.
    shade(Rect2(0,0,240,bounds.y),Color("01121dc0"))
    shade(Rect2(bounds.x-240,0,240,bounds.y),Color("01121dc0"),false,true)
    var rows=[]
    for pair in [1,0,2]:
        if Kit.gun_tier(h,pair)<=5:rows.append(pair)
    var pitch=(low-top)/rows.size()
    for k in rows.size():
        var pair=rows[k]
        for side in 2:
            var i=pair*2+side
            var slot=i if i<2 else i+1
            var mid=Vector2(84. if side==0 else bounds.x-84.,top+pitch*(k+.5))
            var box=Rect2(mid-Vector2(73,68),Vector2(146,136))
            if not port.slot_open(slot):
                box=Rect2(mid-Vector2(58,46),Vector2(116,92))
                paint_art("lock",mid-Vector2(0,14),54,Color(.72,.78,.8))
                text_at("Bậc "+Kit.ROMAN[Kit.gun_tier(h,pair)-1],mid+Vector2(0,28),20,Color("c9d6d6"))
                buttons.append([box,"slot"+str(slot)])
                continue
            var gun=port.gun_at(i)
            var col=TIERCOL[port.grade[gun]]
            var at=gun_point(i)
            if at!=Vector2.INF:rope(mid+Vector2(52 if side==0 else -52,4),at,col)
            var jump=popped("g"+str(i))
            if press_of(box):jump*=.94
            draw_texture_rect(tex("glow"),Rect2(mid-Vector2(104,92),Vector2(208,176)),false,Color(.0,.05,.08,.86))
            draw_texture_rect(tex("glow"),Rect2(mid-Vector2(92,86),Vector2(184,156)),false,Color(col,.50 if port.grade[gun] else .22))
            turn_to(mid,0.,Vector2.ONE*jump)
            paint_art("gun"+str(gun),Vector2(0,-14),132)
            bold(Kit.GUN[gun],Vector2(0,44),142,21,PAPER,Color("04141b"))
            turn_to(Vector2.ZERO)
            quality_marks(mid+Vector2(0,66),port.grade[gun])
            if can_raise(gun):up_mark(Vector2(box.end.x-14 if side==0 else box.position.x+14,box.position.y+14))
            buttons.append([box,"slot"+str(slot)])
    var x=col_l()
    var y=base()-486.
    shelf(y)
    bold(Kit.HULLS[h],Vector2(x,y+22),330,42,PAPER,Color("04141b"),-1)
    text_at("Bậc "+Kit.ROMAN[tier-1]+"  ·  %d ô lắp"%Kit.slot_count(h,tier),Vector2(x,y+66),20,Color("ffd88e"),-1,0)
    # The two broadsides weigh against each other. A new gun rolls the figure up.
    for side in 2:
        var at=Vector2(x+430+side*150,y+22)
        var now=side_rate(side)
        var u=smoothstep(.0,.65,g.clock-rate_at)
        var step=now-rate_old[side] if rate_at>0. else 0.
        var fresh=absf(step)>.04 and g.clock-rate_at<2.2
        var tone=(LEAF.lightened(.15) if step>0. else RUST) if fresh else PAPER
        turn_to(at,0.,Vector2.ONE*(1.+.22*sin(PI*clampf((g.clock-rate_at)/.5,0.,1.)) if fresh and not calm() else 1.))
        bold(short(lerpf(rate_old[side],now,u) if fresh else now),Vector2.ZERO,130,34,tone,Color("04141b"))
        turn_to(Vector2.ZERO)
        if fresh:bold(("+" if step>0. else "−")+short(absf(step)),at-Vector2(0,40),120,22,Color(tone,1.-smoothstep(1.7,2.2,g.clock-rate_at)),Color("04141b"))
        text_at("Mạn trái /s" if side==0 else "Mạn phải /s",at+Vector2(0,40),19,Color("b9d0d0"),0,0)
    thread(y+98)
    var cards=[]
    for j in 3:
        if Kit.tool_tier(h,["B","T","S"][j])<=5:cards.append(j)
    cards.append_array([4]+([5] if "U" in Kit.SLOTS[h] else [])+[3])
    var w=648./cards.size()
    for k in cards.size():
        var j=cards[k]
        var box=Rect2(x+w*k,y+104,w,130)
        var mid=box.get_center()
        var need=1
        if j<3:need=Kit.tool_tier(h,["B","T","S"][j])
        if j==5:need=5
        var title=["Mũi","Đuôi","Buồm","Cung","Độc nhất I","Độc nhất II"][j]
        if need>tier:
            fit(title,mid-Vector2(0,49),w-8,18,Color("9fb8bb"))
            paint_art("lock",mid-Vector2(0,4),50,Color(.72,.78,.8))
            text_at("Bậc "+Kit.ROMAN[need-1],mid+Vector2(0,44),18,Color("b9c9c9"))
            continue
        var tone=TIERCOL[port.arrow_grade] if j==3 else (Color("5fe0cf") if j>3 else Color("6fc3d6"))
        if picked==j or press_of(box):draw_style_box(flat(Color(1.,.83,.5,.22) if picked==j else Color(1,1,1,.10),20),box.grow(-3))
        else:draw_texture_rect(tex("glow"),Rect2(mid-Vector2(62,70),Vector2(124,124)),false,Color(tone,.24))
        fit(title,mid-Vector2(0,49),w-8,18,Color("b9d0d0"))
        var item=-1
        var label=""
        if j<3:label=TOOLS[j][port.extra[h][4+j]]
        elif j==3:label=Kit.ARROW[port.arrow]
        else:
            item=port.kits[h][2] if j==4 else port.extra[h][7]
            label=Kit.UNIQUE[item] if item>=0 else "Trống"
        turn_to(mid-Vector2(0,7 if j<4 else 9),0.,Vector2.ONE*popped("t%d"%j if j<4 else ("u2" if j==4 else "u10")))
        if j>3:gun_mark(Vector2.ZERO,item,true)
        else:tool_mark(Vector2.ZERO,j,port.arrow if j==3 else port.extra[h][4+j])
        turn_to(Vector2.ZERO)
        fit(label,mid+Vector2(0,43),w-8,19,PAPER if picked!=j else Color("ffe3a8"))
        if j==3 and can_raise_arrow():up_mark(Vector2(box.end.x-14,box.position.y+14),.85)
        buttons.append([box,"shop_pick%d"%j if j<4 else ("slot2" if j==4 else "slot10")])
    if picked>=0 and picked<3:
        for v in 2:
            var open=v==0 or port.coral.cleared>=TOOLGATE[picked]
            choice(Rect2(x+v*326+2,y+248,318,96),TOOLS[picked][v],TOOLTIP[picked][v] if open else "Qua ải %d"%TOOLGATE[picked],port.extra[h][4+picked]==v,open,"shop_option"+str(v),TOOLART[picked][v],"o"+str(v))
    elif picked==3:
        for v in 3:
            var open=port.coral.cleared>=[0,16,43][v]
            choice(Rect2(x+v*147+2,y+248,143,96),loc(Kit.ARROW[v]).trim_suffix(" arrows"),ARROWTIP[v] if open else "Ải %d"%[0,16,43][v],port.arrow==v,open,"shop_option"+str(v))
        var box=Rect2(x+446,y+248,202,96)
        var rank=port.arrow_grade
        if rank>=port.grade_cap():fit("Tên "+Kit.QUALITY[rank],box.get_center(),190,21,TIERCOL[rank])
        elif can_raise_arrow():leaf_button(box,"Nâng "+Kit.QUALITY[rank+1],"shop_arank",23)
        else:
            fit("Bản vẽ Liên thanh",box.get_center()-Vector2(0,28),196,18,Color("b9d0d0"))
            soft_meter(Rect2(box.position+Vector2(14,44),Vector2(174,12)),float(port.prints[1])/Kit.COST[rank],TIERCOL[rank+1])
            text_at("%d / %d"%[port.prints[1],Kit.COST[rank]],box.get_center()+Vector2(0,28),20,PAPER,0,0)
    else:
        quiet_button(Rect2(x,y+252,318,88),"Lưu bộ mẫu","shop_store",22)
        if port.preset:quiet_button(Rect2(x+330,y+252,318,88),"Áp bộ mẫu","shop_apply",22)
        else:fit("Lưu cách lắp này để dùng lại sau",Vector2(x+489,y+296),300,20,Color("b9d0d0"))
    chevron(Rect2(x,y+364,92,92))
    var act=Rect2(x+104,y+364,544,92)
    if can_refit(h):
        var at=solid_button(act,"green","shop_fleet")
        bold("Nâng tàu lên bậc "+Kit.ROMAN[tier],at-Vector2(0,15),500,29,Color.WHITE,Color("1d4d19"))
        paint_art("coin",at+Vector2(-42,21),36)
        bold(coins_text(port.price(h)),at+Vector2(-18,20),200,21,Color.WHITE,Color("1d4d19"),-1)
    else:quiet_button(act,"Xem và nâng tàu  ›","shop_fleet",24)

func soft_meter(rect,share,col):
    var r=int(rect.size.y*.5)
    draw_style_box(flat(Color(1,1,1,.15),r),rect)
    if share>.01:draw_style_box(flat(col,r),Rect2(rect.position,Vector2(maxf(rect.size.y,rect.size.x*minf(1.,share)),rect.size.y)))

# Quality reads by count as well as by colour.
func quality_marks(p,rank,s=1.):
    for k in rank:gem_dot(p+Vector2((k-(rank-1)*.5)*18.*s,0),7.*s,TIERCOL[rank].lightened(.3))

# Where a gun of the shown ship stands on the screen.
func gun_node(i):
    var node=g.views[g.player.id].node if g.views.has(g.player.id) else null
    return node.get_node_or_null("port_%s_%s"%[g.battery.ORDER[int(i/2)],-1 if i%2==0 else 1]) if node else null

func gun_point(i):
    var part=gun_node(i)
    return g.cam.unproject_position(part.global_position) if part else Vector2.INF

# --- fitting ------------------------------------------------------------------
# The chosen thing leaves the shelf, crosses the water and lands where it lives.
var flights=[]
var rate_old=[0.,0.]
var rate_at=-10.
func ship_point(place):
    if place is int:return gun_point(place) if gun_point(place)!=Vector2.INF else bounds*.4
    var ship=g.player
    var fore=Vector2.from_angle(ship.dir)
    return g.project(ship.p+fore*ship.size*place.x,place.y*ship.size)

func fly(art,from,place,land,delay=0.):
    if calm() or g.test and not g.has_meta("show"):
        land.call()
        return
    flights.append({"art":art,"from":from,"place":place,"land":land,"at":g.clock+delay,"span":.46,"done":false})
    sound("rope36",1.5,-7.)

func flights_tick():
    for f in flights:
        if not f.done and g.clock>=f.at+f.span:
            f.done=true
            f.land.call()
            buzz(28)
            g.studio.center.y-=.16*g.player.size
    flights=flights.filter(func(f):return g.clock<f.at+f.span+.5 and g.mode=="home")

func flights_draw():
    for f in flights:
        var to=ship_point(f.place)
        var u=(g.clock-f.at)/f.span
        if u<0.:continue
        if u<1.:
            var way=u*u*(3.-2.*u)
            for k in 5:
                var v=maxf(0.,way-.05*k)
                var p=f.from.lerp(to,v)-Vector2(0,sin(PI*v)*150.)
                paint_art(f.art,p,lerpf(150.,58.,v),Color(1,1,1,1. if k==0 else .20-.035*k))
            continue
        var v=(u-1.)*f.span/.5
        draw_arc(to,18.+74.*(1.-pow(1.-v,3.)),0.,TAU,48,Color(1.,.88,.6,1.-v),9.*(1.-v)+1.,true)
        draw_texture_rect(tex("glow"),Rect2(to-Vector2.ONE*90,Vector2.ONE*180),false,Color(1.,.75,.35,.8*(1.-v)))
        for k in 12:
            var dir=Vector2.from_angle(TAU*k/12.+.3)*(26.+90.*sqrt(v))*(1. if k%2 else .7)
            draw_line(to+dir*.7,to+dir+Vector2(0,60.*v*v),Color(1.,.82,.45,1.-v),4.*(1.-v)+.5,true)

func choice(box,title,note,on,open,key,art="",hop=""):
    if on or press_of(box):draw_style_box(flat(Color(1.,.83,.5,.24) if on else Color(1,1,1,.12),18),box)
    else:draw_style_box(flat(Color(1,1,1,.05),18),box)
    var mid=box.get_center()
    var room=box.size.x-16
    if art:
        turn_to(Vector2(box.position.x+50,mid.y),0.,Vector2.ONE*popped(hop))
        paint_art(art,Vector2.ZERO,88,Color.WHITE if open else Color(.45,.5,.55))
        turn_to(Vector2.ZERO)
        mid.x+=40
        room-=78
    bold(title,mid-Vector2(0,23),room,22,Color("ffe3a8") if on else (PAPER if open else Color("a9bfbd")))
    fit(note,mid+Vector2(0,20),room,19,Color("ffd88e") if on else Color("b9d0d0"))
    if open:buttons.append([box,key])

# Tray for one item: quality rim, inner glow and studs for colour-blind players.
func item_tile(rect,rank,lit=false):
    var col=TIERCOL[rank]
    nine("tile",rect,Color("3b4a50").lerp(col,.0 if rank==0 else .42).darkened(.18 if lit else .45))
    if rank:draw_texture_rect(tex("glow"),rect.grow(-8),false,Color(col,.55 if lit else .28))
    nine("rim_bold",rect.grow(2),col if rank else Color("c9b48a"))
    for k in rank:
        var p=Vector2(rect.get_center().x+(k-(rank-1)*.5)*17.,rect.position.y+5)
        gem_dot(p,7.,col.lightened(.35))

func gem_dot(p,r,col):
    draw_colored_polygon(PackedVector2Array([p+Vector2(0,-r-2),p+Vector2(r+1,0),p+Vector2(0,r+2),p+Vector2(-r-1,0)]),Color("0a0f14"))
    draw_colored_polygon(PackedVector2Array([p+Vector2(0,-r),p+Vector2(r-1,0),p+Vector2(0,r),p+Vector2(1-r,0)]),col)

# Before and after on one bar. Green is gained, red is lost.
func stat_bar(p,w,label,old,now,top,tail="",lower=false):
    text_at(label,p+Vector2(0,0),20,ICE,-1,0)
    var bar=Rect2(p+Vector2(138,-13),Vector2(w-138-168,26))
    nine("track",bar)
    var gain=now>old+.02
    var loss=now<old-.02
    var full=bar.size.x-8.
    var share=func(v):
        return clampf((float(top)/maxf(.01,v) if lower else float(v)/top),0.04,1.)*full
    var a=share.call(old)
    var b=share.call(now)
    if maxf(a,b)>18.:
        nine("fill",Rect2(bar.position+Vector2(4,4),Vector2(maxf(18.,maxf(a,b)),18)),(LEAF if b>a else RUST) if absf(a-b)>1. else Color("e8b75a"))
        if absf(a-b)>1. and minf(a,b)>18.:nine("fill",Rect2(bar.position+Vector2(4,4),Vector2(minf(a,b),18)),Color("e8b75a"))
    var better=(now-old)*(-1. if lower else 1.)
    var tone=PAPER if not gain and not loss else (LEAF.lightened(.15) if better>0. else RUST)
    var end=p.x+w
    bold(short(now)+tail,Vector2(end,p.y),84,24,tone,Color(0,0,0,0),1)
    if gain or loss:text_at(short(old)+tail+" ›",Vector2(end-90,p.y),19,ICE,1,0)

func tool_mark(p,j,v):
    paint_art("arrow"+str(v) if j==3 else TOOLART[j][v],p,76)

# Rope with a brass hook, sagging a little between the card and the gun port.
func rope(a,b,col):
    var pts=PackedVector2Array()
    var low=(a+b)*.5+Vector2(0,16.+a.distance_to(b)*.07)
    for i in 19:
        var u=i/18.
        pts.append(a.lerp(low,u).lerp(low.lerp(b,u),u))
    draw_polyline(pts,Color("0b060390"),8.,true)
    draw_polyline(pts,Color("7d5528"),5.,true)
    for i in range(1,19):
        var d=(pts[i]-pts[i-1])*.5
        draw_line(pts[i-1]+d*.4+d.orthogonal().normalized()*2.5,pts[i-1]+d*1.5-d.orthogonal().normalized()*2.,Color("dcab66"),2.2,true)
    draw_circle(b,13,Color("0b0603b0"),true,-1,true)
    ring(b,9,Color("f0bd62"),5.)
    draw_circle(b,5,col,true,-1,true)

# --- gun choice and refit ---------------------------------------------------
# --- gun screen -------------------------------------------------------------
# The ship is the screen. One dark shelf, one raised button, everything else flat.
var tuning_open=false
var flats={}
func flat(col,radius=16):
    var key=col.to_html()+str(radius)
    if not flats.has(key):
        if flats.size()>160:flats.clear()
        var box=StyleBoxFlat.new()
        box.bg_color=col
        box.set_corner_radius_all(radius)
        box.anti_aliasing_size=1.2
        flats[key]=box
    return flats[key]

func shade_on(node,rect,col,up):
    # up: transparent at the top, solid at the bottom.
    var clear=Color(col,0.)
    var a=clear if up else col
    var b=col if up else clear
    node.draw_polygon(PackedVector2Array([rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)]),PackedColorArray([a,a,b,b]))

func quiet_button(rect,label,key,sz=22,col=PAPER):
    var down=press_of(rect)
    draw_style_box(flat(Color(.01,.09,.13,.62),18),rect)
    draw_style_box(flat(Color(1,1,1,.17 if down else .09),18),rect)
    bold(label,rect.get_center()+Vector2(0,1 if down else -1),rect.size.x-24,sz,col)
    buttons.append([touch_box(rect),key])

func solid_button(rect,kind,key):
    raised_key(rect,kind)
    buttons.append([rect,key])
    return rect.get_center()+Vector2(0,2.5 if press_of(rect) else -3.5)

func raised_key(rect,kind):
    var down=press_of(rect)
    var tone={"gold":[Color("ffd27a"),Color("e29a35"),Color("8a4d12")],"green":[Color("a4e05f"),Color("4fa53a"),Color("245c1f")]}[kind]
    var r=mini(20,int(rect.size.y*.28))
    var box=Rect2(rect.position,rect.size-Vector2(0,7))
    if kind=="green":draw_texture_rect(tex("glow"),rect.grow_individual(60,44,60,44),false,Color(LEAF,.20+.12*sin(g.clock*3.2)))
    draw_style_box(flat(tone[2],r),rect)
    if down:box.position.y+=6
    soft_box(box,r,tone[0],tone[1])
    draw_style_box(flat(Color(1,1,1,.38),2),Rect2(box.position+Vector2(r,3),Vector2(box.size.x-r*2,3)))

func water_fan(idx):
    # Reach painted on the sea beside the gun, at one fifth of battle scale.
    var node=g.views[g.player.id].node if g.views.has(g.player.id) else null
    var part=node.get_node_or_null("port_%s_%s"%[g.battery.ORDER[int(idx/2)],-1 if idx%2==0 else 1]) if node else null
    if not part:return
    var root=part.global_position
    var way=g.player.dir+(-PI*.5 if idx%2==0 else PI*.5)
    var spot=func(a,r):
        return g.cam.unproject_position(Vector3(root.x+cos(way+a)*r,.05,root.z+sin(way+a)*r))
    var r=.55+reach_seen*.092
    var pts=PackedVector2Array()
    for j in 25:pts.append(spot.call(lerpf(-.976,.976,j/24.),r))
    var rim=pts.duplicate()
    for j in 25:pts.append(spot.call(lerpf(.976,-.976,j/24.),.45))
    draw_colored_polygon(pts,Color(.0,.10,.16,.34))
    draw_colored_polygon(pts,Color(TIERCOL[g.dock.grade[candidate]],.26))
    draw_polyline(rim,Color(1.,.95,.8,.9),4.,true)
    var t=fmod(g.clock*.8,1.)
    var shots=[[0.],[0.],[-.32,-.16,0.,.16,.32],[0.]][candidate]
    for a in shots:
        for k in (4 if candidate==1 else 1):
            var u=fmod(t+k*.25,1.)
            var p=spot.call(a,lerpf(.45,r,u))
            if candidate==3:p.y-=sin(PI*u)*70.
            draw_circle(p,[8.,5.,6.,9.][candidate],Color("fff4d6"),true,-1,true)

# Three marks on the water: the nearest, the weakest, the king. The sight jumps to the chosen one.
var sight=0.
func targets(y):
    sight=lerpf(sight,preview_priority,.22) if not calm() else float(preview_priority)
    draw_texture_rect(tex("glow"),Rect2(c.x-190,y-70,420,140),false,Color(.0,.05,.08,.80))
    for k in 3:
        var p=Vector2(c.x-72.+92.*k,y)
        fleet_icon([1,0,KING+(Coral.king_of(g.dock.coral.selected) if g.dock.coral else 0)][k],p,[92.,92.,104.][k],Color.WHITE if k==preview_priority else Color(.62,.70,.74))
        life_bar(Rect2(p+Vector2(-26,30),Vector2(52,9)),[1.,.22,.8][k],RED)
    var at=Vector2(c.x-72.+92.*sight,y)
    var turn=0. if calm() else g.clock*.8
    for k in 4:draw_arc(at,43.,turn+k*PI*.5+.25,turn+k*PI*.5+1.2,12,Color("ffe3a8"),4.,true)

# The latest open stage whose crates favour this gun.
func hunt_stop(gun):
    var story=g.dock.coral
    if not story:return -1
    for i in range(mini(Coral.STAGES-1,story.cleared),-1,-1):
        if Coral.ROUTES[i][4]==gun:return i
    return -1

# The real hull from the masthead. Each gun hangs beside its own port.
var chart_room
var plan_key=""
var plan_span=8.
func plan_view():
    var ship=g.studio.hull_name(g.studio.display,g.studio.rank_shown(g))
    if plan_key==ship:return chart_room.get_texture()
    plan_key=ship
    if chart_room:chart_room.queue_free()
    chart_room=SubViewport.new()
    chart_room.size=Vector2i(400,800)
    chart_room.own_world_3d=true
    chart_room.transparent_bg=true
    chart_room.msaa_3d=Viewport.MSAA_4X
    chart_room.render_target_update_mode=SubViewport.UPDATE_ONCE
    add_child(chart_room)
    var hull=g.models.make(ship,1.,true)
    chart_room.add_child(hull)
    var box=hull.mesh.get_aabb()
    plan_span=box.size.x*1.04
    var cam=Camera3D.new()
    cam.projection=Camera3D.PROJECTION_ORTHOGONAL
    cam.size=plan_span
    cam.far=90.
    chart_room.add_child(cam)
    cam.look_at_from_position(Vector3(box.get_center().x,40,0),Vector3(box.get_center().x,0,0),Vector3.RIGHT)
    cam.current=true
    hull.set_meta("mid",box.get_center().x)
    chart_room.set_meta("mid",box.get_center().x)
    return chart_room.get_texture()

func deck_plan(right,top,idx,guns,port):
    var rows=int(guns.size()/2)
    var tall=[236.,300.,360.][rows-1]
    var center=Vector2(right-114.,top+tall*.5)
    var picture=plan_view()
    for k in 2:draw_texture_rect(tex("glow"),Rect2(center-Vector2(250,tall*.86),Vector2(500,tall*1.72)),false,Color(.0,.05,.08,.80))
    draw_texture_rect(picture,Rect2(center-Vector2(tall*.25,tall*.5),Vector2(tall*.5,tall)),false)
    var per=tall/plan_span
    var order={1:[0],2:[1,0],3:[1,0,2]}[rows]
    for i in guns.size():
        var side=-1. if i%2==0 else 1.
        var p=center+Vector2(side*70.,(order.find(int(i/2))-(rows-1)*.5)*90.)
        var part=gun_node(i)
        var on=i==idx
        var tone=TIERCOL[port.grade[guns[i]]]
        if part:
            var spot=center+Vector2(side*absf(part.position.z),-(part.position.x-chart_room.get_meta("mid")))*per
            draw_line(p-Vector2(side*18,0),spot,Color(.01,.05,.08,.8),6.,true)
            draw_line(p-Vector2(side*18,0),spot,PAPER if on else Color("d9a860"),2.5,true)
            draw_circle(spot,6.,Color(.01,.05,.08,.9),true,-1,true)
            draw_circle(spot,4.,PAPER if on else tone,true,-1,true)
        draw_circle(p,33 if on else 25,Color(.01,.06,.09,.88),true,-1,true)
        if on:draw_circle(p,30,Color(tone,.42),true,-1,true)
        paint_art("gun"+str(guns[i]),p,60 if on else 46)
        if on:draw_arc(p,32,0,TAU,40,PAPER,3.5,true)
        quality_marks(p+Vector2(0,34 if on else 27),port.grade[guns[i]],.7)
        buttons.append([Rect2(p-Vector2(45,44),Vector2(90,88)),"slot"+str(i if i<2 else i+1)])

func gunnery(port):
    buttons.clear()
    var lens=g.studio
    var h=port.hull
    var idx=lens.aim
    var gun=candidate
    var L=col_l()
    var R=col_r()
    var active=port.gun_at(idx)
    var ready=port.available(0,gun)
    var story=port.coral
    var rank=port.grade[gun]
    var old_barrel=port.tuning[h][idx*2] if story else 0
    var old_aim=port.tuning[h][idx*2+1] if story else 0
    var changed=story and (old_barrel!=preview_barrel or old_aim!=preview_priority)
    var guns=port.active_guns()
    var fresh=active!=gun or changed
    var tone=TIERCOL[rank]
    # The tuning drawer needs more room, so the whole shelf rises with it.
    var lift_by=70. if tuning_open and story and story.cleared>=31 else 0.
    var floor_b=base()
    var B=floor_b-lift_by
    if not stage.busy():water_fan(idx)
    shade_on(self,Rect2(0,0,bounds.x,roof+150),Color("04141bd0"),false)
    shade_on(self,Rect2(0,B-560,bounds.x,170),Color("06161e"),true)
    draw_rect(Rect2(0,B-390,bounds.x,bounds.y-B+470),Color("06161e"))
    purse(port)
    if not stage.busy():deck_plan(bounds.x-8.,roof+22.,idx,guns,port)
    quiet_button(Rect2(R-160,B-572,160,76),"Bắn thử","shop_sample",21)
    # Name, quality, purpose.
    bold(Kit.GUN[gun],Vector2(L,B-452),430,50,PAPER,Color("06161e"),-1)
    var wide=serif.get_string_size(loc(Kit.GUN[gun]),HORIZONTAL_ALIGNMENT_LEFT,-1,50).x
    bold(Kit.QUALITY[rank],Vector2(L+wide+22,B-445),150,26,tone,Color("06161e"),-1)
    fit(ROLE[gun],Vector2(L,B-404),R-L,22,Color("b9d0d0"),-1)
    # Only what matters: three numbers, old value shown when it differs.
    var now=ballistics(gun,rank,port.fork[gun],preview_barrel)
    var was=ballistics(active,port.grade[active],port.fork[active],old_barrel)
    var shown=[0,1,2]
    if absf(now[0]-was[0])<.02 and absf(now[3]-was[3])>.02:shown=[3,1,2]
    for k in 3:
        var i=shown[k]
        var x=L+k*220.
        var better=(now[i]-was[i])*(-1. if i==1 else 1.)
        var differs=absf(better)>.02
        text_at(["Sát thương","Nạp đạn","Tầm bắn","Mỗi giây"][i],Vector2(x,B-362),20,Color("8fabad"),-1,0)
        var s=short(now[i])+("s" if i==1 else "")
        bold(s,Vector2(x,B-324),130,38,PAPER if not differs else (LEAF.lightened(.12) if better>0. else RUST),Color(0,0,0,0),-1)
        if differs:
            var w=serif.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,38).x
            var at=Vector2(x+w+20,B-326)
            var d=-1. if better>0. else 1.
            poly([at.x-8,at.y-5*d,at.x+8,at.y-5*d,at.x,at.y+7*d],LEAF if better>0. else RUST)
            text_at(short(was[i])+("s" if i==1 else ""),at+Vector2(16,1),20,Color("8fabad"),-1,0)
    # Four guns, or the tuning drawer in the same place.
    var row=B-284.
    if tuning_open and story and story.cleared>=31:
        var names=[["Nòng chuẩn","Nòng dài","Nòng ngắn"],["Gần nhất","Yếu nhất","Trùm trước"]]
        for line_id in 2:
            for k in 3:
                var box=Rect2(L+k*218,row+line_id*92,212,88)
                var on=k==(preview_barrel if line_id==0 else preview_priority)
                draw_style_box(flat(Color(1.,.83,.5,.24) if on else Color(1,1,1,.06),14),box)
                bold(names[line_id][k],box.get_center(),190,22,Color("ffd88e") if on else Color("b9d0d0"))
                buttons.append([box,("shop_setbarrel" if line_id==0 else "shop_setaim")+str(k)])
    else:
        for i in 4:
            var box=Rect2(L+i*163.5,row,157.5,122)
            var mid=box.get_center()
            var on=i==gun
            var open=port.available(0,i)
            draw_style_box(flat(Color(TIERCOL[port.grade[i]],.26) if on else Color(1,1,1,.05),18),box)
            var lift=6. if on else 0.
            if on:draw_texture_rect(tex("glow"),Rect2(mid-Vector2(85,85),Vector2(170,170)),false,Color(tone,.42))
            paint_art("gun"+str(i),mid-Vector2(0,6+lift),132 if on else 108,Color.WHITE if open else Color(.16,.22,.26))
            if not open:
                paint_art("lock",mid-Vector2(0,10),46)
                text_at("Ải %02d"%[0,1,11,21][i],mid+Vector2(0,44),19,Color("8fabad"),0,0)
            elif i==active:text_at("Đang lắp",mid+Vector2(0,46),18,Color("ffd88e"),0,0)
            for q in (port.grade[i] if open else 0):gem_dot(Vector2(box.position.x+18+17*q,box.position.y+17),6.,TIERCOL[port.grade[i]])
            if on:draw_style_box(flat(tone,3),Rect2(mid.x-28,box.end.y+5,56,5))
            if can_raise(i):up_mark(Vector2(box.end.x-16,box.position.y+18),.9)
            buttons.append([box,"shop_gun"+str(i)])
    if tuning_open and story and story.cleared>=31 and not stage.busy():targets(B-548.)
    # One raised action. The state decides what it is.
    var foot=floor_b-138.
    chevron(Rect2(L,foot,92,92))
    var side_box=Rect2(L+104,foot,176,92)
    var main_box=Rect2(L+292,foot,R-L-292,92)
    if story and story.cleared>=31 and ready:quiet_button(side_box,"Xong" if tuning_open else "Tinh chỉnh","shop_drawer",21,Color("ffd88e") if tuning_open else PAPER)
    else:main_box=Rect2(L+104,foot,R-L-104,92)
    if not ready:
        if story:bold("Thử trên biển",solid_button(main_box,"gold","shop_test"),main_box.size.x-40,29,Color("4a2505"))
    elif fresh:
        var twin=story and port.gun_at(idx^1)!=gun
        bold("Lắp pháo" if active!=gun else "Lưu",solid_button(main_box,"gold","shop_mount")-Vector2(0,1),main_box.size.x-40,32,Color("4a2505"))
        if twin and active!=gun:quiet_button(Rect2(L,B-572,190,76),"Cả hai mạn","shop_pair",20)
    elif can_raise(gun):
        var mid=solid_button(main_box,"green","shop_rank")
        bold("Nâng "+Kit.QUALITY[rank+1],mid-Vector2(0,15),main_box.size.x-40,31,Color.WHITE,Color("1d4d19"))
        paint_art("scroll",mid+Vector2(-52,22),36)
        bold("%d / %d"%[port.prints[gun],Kit.COST[rank]],mid+Vector2(16,21),150,20,Color.WHITE,Color("1d4d19"))
    elif rank==3:
        for v in 2:
            var box=Rect2(main_box.position+Vector2(v*(main_box.size.x*.5+4),0),Vector2(main_box.size.x*.5-4,92))
            var on=port.fork[gun]==v
            draw_style_box(flat(Color(1.,.63,.3,.34) if on else Color(1,1,1,.08),18),box)
            bold(["Uy lực","Thần tốc"][v],box.get_center()-Vector2(0,14),box.size.x-16,21,PAPER)
            text_at(["+25% lực","+28% nhịp"][v],box.get_center()+Vector2(0,19),18,Color("ffd88e") if on else Color("b9d0d0"),0,0)
            buttons.append([box,"shop_fork"+str(v)])
    else:
        draw_style_box(flat(Color(1,1,1,.06),18),main_box)
        if rank>=port.grade_cap():fit("Phẩm kế tiếp mở ở ải %d"%(21 if rank==1 else 61),main_box.get_center(),main_box.size.x-30,21,Color("b9d0d0"))
        else:
            var part=clampf(float(port.prints[gun])/Kit.COST[rank],0.,1.)
            draw_style_box(flat(Color(TIERCOL[rank+1],.34),18),Rect2(main_box.position,Vector2(maxf(40.,main_box.size.x*part),92)))
            var stop=hunt_stop(gun)
            if stop>=0:
                if press_of(main_box):draw_style_box(flat(Color(1,1,1,.12),18),main_box)
                buttons.append([main_box,"shop_hunt"+str(stop)])
            paint_art("scroll",main_box.position+Vector2(52,46),60)
            bold("%d / %d"%[port.prints[gun],Kit.COST[rank]],main_box.position+Vector2(94,33),240,26,PAPER,Color(0,0,0,0),-1)
            fit("Thiếu %d  ·  Săn ở ải %d  ›"%[Kit.COST[rank]-port.prints[gun],stop+1] if stop>=0 else "Thiếu %d để lên %s"%[Kit.COST[rank]-port.prints[gun],Kit.QUALITY[rank+1]],main_box.position+Vector2(94,64),main_box.size.x-104,19,Color("b9d0d0"),-1)

# --- unique weapons ---------------------------------------------------------
var unique_pick=-1
func armory(port):
    buttons.clear()
    purse(port)
    var L=col_l()
    var B=base()
    var y=B-606.
    var ink=Color(.008,.075,.105,.965)
    shade_on(self,Rect2(0,y-96,bounds.x,140),ink,true)
    draw_rect(Rect2(0,y+44,bounds.x,bounds.y-y+80),ink)
    var active=port.kits[port.hull][2] if focus_slot==2 else port.extra[port.hull][7]
    var elsewhere=port.kits[port.hull][2] if focus_slot==10 else port.extra[port.hull][7]
    if unique_pick<0:unique_pick=maxi(0,active)
    var pick=unique_pick
    var have=port.available(focus_slot,pick)
    # The chosen one floats over the sea, large.
    var air=Vector2(c.x,y-150+(0. if calm() else 6.*sin(g.clock*1.8)))
    draw_texture_rect(tex("glow"),Rect2(air-Vector2.ONE*230,Vector2.ONE*460),false,Color(.01,.09,.13,.72))
    draw_texture_rect(tex("glow"),Rect2(air-Vector2.ONE*170,Vector2.ONE*340),false,Color("5fe0cf",.45 if have else .12))
    paint_art("unique"+str(pick),air,212*popped("up"),Color.WHITE if have else Color(.20,.28,.33))
    if not have:paint_art("lock",air,84)
    bold(Kit.UNIQUE[pick],Vector2(L,y+14),648,42,PAPER,Color("04141b"),-1)
    fit(Kit.DESC[pick],Vector2(L,y+60),648,22,Color("b9d0d0"),-1)
    var count=15 if port.coral else 2
    for i in count:
        var box=Rect2(L+(i%5)*129.6,y+88+int(i/5)*124,129.6,122)
        var mid=box.get_center()
        var open=port.available(focus_slot,i)
        var on=i==pick
        if on or press_of(box):draw_style_box(flat(Color(1.,.83,.5,.22) if on else Color(1,1,1,.10),20),box.grow(-3))
        elif open:draw_texture_rect(tex("glow"),Rect2(mid-Vector2.ONE*66,Vector2.ONE*132),false,Color("5fe0cf",.20))
        paint_art("unique"+str(i),mid-Vector2(0,10 if not open or i==active else 0),100 if on else 90,Color.WHITE if open else Color(.17,.24,.29))
        if not open:
            paint_art("lock",mid-Vector2(0,10),40)
            text_at("Ải %d"%Kit.UNLOCK[i] if Kit.UNLOCK[i]>0 else "Chiến tích",mid+Vector2(0,45),18,Color("8fabad"),0,0)
        elif i==active:text_at("Đang lắp",mid+Vector2(0,47),18,Color("ffd88e"),0,0)
        elif i==elsewhere:text_at("Ô còn lại",mid+Vector2(0,47),18,Color("b9d0d0"),0,0)
        buttons.append([box,"shop_unique"+str(i)])
    var foot=B-122.
    chevron(Rect2(L,foot,92,92))
    var act=Rect2(L+104,foot,544,92)
    if have and pick not in [active,elsewhere]:bold("Lắp lên tàu",solid_button(act,"gold","equip"+str(pick)),500,32,Color("4a2505"))
    elif not have and Kit.UNLOCK[pick]<=0:quiet_button(act,"Xem cách mở  ›","feats",24)
    else:
        var why="Đang dùng ở ô còn lại" if pick==elsewhere and pick!=active else ("Đang lắp" if have else "Nhận khi qua ải %d"%Kit.UNLOCK[pick])
        fit(why,act.get_center(),500,24,Color("b9d0d0"))

# --- shipyard ---------------------------------------------------------------
func fleet(port):
    var lens=g.studio
    var h=lens.display
    var tier=port.tiers[h]
    var compare=lens.preview_tier
    var next_tier=compare if compare else mini(5,tier+1)
    var own=port.owned(h)
    var mine=port.hull==h
    var cost=port.price(h)
    var open_tier=own and next_tier==tier+1 and tier<port.tier_cap()
    var spare=own and not mine
    var L=col_l()
    var R=col_r()
    var B=base()
    # Two rows of keys at the foot: a ship to choose, or one to buy.
    var two=spare or (not own and port.coral!=null)
    var y=B-(620. if two else 520.)
    shade(Rect2(0,0,bounds.x,roof+170),Color("021420c8"),true)
    purse(port)
    draw_style_box(flat(Color(.01,.09,.13,.60),20),Rect2(c.x-54,roof+37,108,40))
    text_at("%d / %d"%[h+1,Kit.HULLS.size()],Vector2(c.x,roof+56),22,Color("ffe3a8"),0,0)
    for sign_x in [-1,1]:
        var point=Vector2(c.x+sign_x*(c.x-54),(roof+y)*.5)
        var box=Rect2(point-Vector2.ONE*46,Vector2.ONE*92)
        draw_circle(point,40,Color(.01,.09,.13,.60 if not press_of(box) else .92),true,-1,true)
        draw_polyline(PackedVector2Array([point+Vector2(-7*sign_x,-15),point+Vector2(7*sign_x,0),point+Vector2(-7*sign_x,15)]),PAPER,6.,true)
        buttons.append([box,"shop_previous" if sign_x<0 else "shop_next"])
    var ink=Color(.008,.075,.105,.965)
    shade_on(self,Rect2(0,y-96,bounds.x,140),ink,true)
    draw_rect(Rect2(0,y+44,bounds.x,bounds.y-y+80),ink)
    quiet_button(Rect2(R-320,y-34,154,84),"Thử lái","shop_test",22)
    quiet_button(Rect2(R-156,y-34,156,84),"Đội tàu","shop_roster",22)
    # The gem of a diamond ship stands between its name and the keys.
    var room=284. if Kit.PREMIUM.has(h) else 320.
    bold(Kit.HULLS[h],Vector2(L,y+12),room,44,PAPER,Color("04141b"),-1)
    if Kit.PREMIUM.has(h):paint_art("gem",Vector2(L+minf(room,serif.get_string_size(loc(Kit.HULLS[h]),HORIZONTAL_ALIGNMENT_LEFT,-1,44).x)+22,y+13),28)
    fit(Kit.TRAITS[h],Vector2(L,y+62),648,20,Color("ffd88e"),-1)
    fit(Kit.SALVOS[h],Vector2(L,y+87),648,20,ICE,-1)
    # Five berths on one rope. Each names what it adds.
    var from=Vector2(L+44,y+140)
    draw_line(from,from+Vector2(560,0),Color(1,1,1,.12),8.,true)
    draw_line(from,from+Vector2(140.*(tier-1),0),Color("f0bd62"),8.,true)
    for i in 5:
        var at=from+Vector2(140*i,0)
        var here=i+1==(compare if compare else tier)
        var have=i<tier
        var box=Rect2(at-Vector2(52,42),Vector2(104,112))
        var size_now=36. if here else 28.
        if i==tier and own and tier<port.tier_cap():draw_texture_rect(tex("glow"),Rect2(at-Vector2.ONE*66,Vector2.ONE*132),false,Color(LEAF,.35+.15*sin(g.clock*3.2)))
        draw_circle(at,size_now,Color("06202c"),true,-1,true)
        draw_circle(at,size_now-4,Color("c98a35") if have else Color("17404d"),true,-1,true)
        if here:draw_arc(at,size_now+3,0,TAU,48,LEAF if compare else Color("ffe3a8"),3.,true)
        bold(Kit.ROMAN[i],at-Vector2(0,1),60,26 if here else 21,Color("fff2d7") if have else Color("b9d0d0"))
        var gain="Gốc"
        if i:
            var guns=2*(Kit.pairs(h,i+1)-Kit.pairs(h,i))
            var more=Kit.slot_count(h,i+1)-Kit.slot_count(h,i)
            gain="+%d pháo"%guns if guns else ("+%d ô"%more if more else "+Máu")
        text_at(gain,at+Vector2(0,56),19,LEAF.lightened(.2) if i==tier else Color("b9d0d0"),0,0)
        buttons.append([box,"shop_tier"+str(i+1)])
    var lv=port.levels[h]
    var top=port.level_cap(h)
    stat_bar(Vector2(L,y+236),648,"Thân tàu",Kit.life_at(h,lv),Kit.life_at(h,mini(lv+1,top)),Kit.life_at(h,80))
    stat_bar(Vector2(L,y+270),648,"Tốc độ",100+port.speed_bonus(h,tier),100+port.speed_bonus(h,next_tier),140.,"%")
    # The level on the same columns as the bars above, and the coin that buys the next one.
    var can_train=own and lv<top
    bold("Cấp %d"%lv,Vector2(L,y+326),130,27,PAPER,Color("04141b"),-1)
    text_at("Trần cấp %d"%top,Vector2(L,y+356),18,ICE,-1,0)
    var bar=Rect2(L+138,y+313,342,26)
    nine("track",bar)
    var share=1. if lv>=top else float(port.xp[h])/port.level_need(lv)
    if share>.03:nine("fill",Rect2(bar.position+Vector2(4,4),Vector2(maxf(18.,share*(bar.size.x-8.)),18)),Color("e8b75a") if lv>=top else Color("7fd4ff"))
    fit("Nâng bậc để mở cấp %d"%port.CAPS[mini(4,tier)] if lv>=top and tier<5 else ("Cấp cao nhất" if lv>=top else "%d / %d kinh nghiệm"%[port.xp[h],port.level_need(lv)]),Vector2(L+138,y+356),bar.size.x if can_train else R-L-138,18,Color("b9d0d0"),-1)
    if can_train:
        var fee=port.train_price(h)
        var key=Rect2(R-156,y+297,156,84)
        var mid=key.get_center()
        quiet_button(key,"","shop_train")
        bold("Luyện",mid-Vector2(0,16),132,22)
        var sum=coins_text(fee)
        var wide=serif.get_string_size(sum,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x
        paint_art("coin",mid+Vector2(-wide*.5-4,18),30)
        bold(sum,mid+Vector2(16-wide*.5,17),100,20,PAPER if port.gold>=fee else Color("ff9b86"),Color(0,0,0,0),-1)
    var foot=B-122.
    chevron(Rect2(L,foot,92,92))
    var act=Rect2(L+104,foot,544,92)
    var refit=Rect2(L,foot-102,648,92) if two else act
    if tier<5 or compare:
        var look=Rect2(refit.position,Vector2(168,92))
        quiet_button(look,"Hiện tại" if compare else "Xem "+Kit.ROMAN[next_tier-1],"shop_inspect",22)
        refit=Rect2(refit.position+Vector2(178,0),refit.size-Vector2(178,0))
    if open_tier:
        var rich=port.gold>=cost
        var mid=refit.get_center()
        if rich and not spare:mid=solid_button(refit,"green","shop_upgrade")
        else:
            draw_style_box(flat(Color(LEAF,.20) if rich else Color(1,1,1,.09),18),refit)
            if press_of(refit):draw_style_box(flat(Color(1,1,1,.10),18),refit)
            buttons.append([refit,"shop_upgrade"])
        bold("Nâng bậc "+Kit.ROMAN[next_tier-1],mid-Vector2(0,16),refit.size.x-30,29,Color.WHITE,Color("173c12") if rich else Color(0,0,0,0))
        paint_art("coin",mid+Vector2(-54,22),38)
        bold(coins_text(cost),mid+Vector2(-28,21),120,23,Color.WHITE if rich else Color("ff9b86"),Color("173c12") if rich else Color(0,0,0,0),-1)
        if port.tiers.max()>tier:text_at("−50%",mid+Vector2(92,21),20,Color("ffe08a"))
    elif own or tier==5:
        var why="Bậc tối đa" if tier==5 else "Bậc %s mở sau ải %d"%[Kit.ROMAN[tier],70 if tier==4 else 20*tier]
        if compare and own and compare!=tier+1:why="Tàu đang ở bậc "+Kit.ROMAN[tier-1]
        fit(why,refit.get_center(),refit.size.x-20,22,Color("b9d0d0"))
    if not own:
        if Kit.PREMIUM.has(h):fit(port.requirement(h),refit.get_center(),refit.size.x-20,23,Color("ffd88e"))
        elif Kit.OPEN[h]>0:fit("Nhận khi "+port.requirement(h).to_lower(),refit.get_center(),refit.size.x-20,23,Color("ffd88e"))
        else:quiet_button(refit,port.requirement(h)+"  ›","shop_records",22)
        if port.coral:
            # Or now, for diamonds. A second tap confirms.
            var fee=port.gem_price(h)
            var rich=port.coral.diamonds>=fee
            var mid=solid_button(act,"gold","shop_hire")
            if hire_for==h and g.clock-hire_at<3.:bold("Chạm lần nữa để mua",mid,500,30,Color("4a2505"))
            else:
                bold("Mua tàu",mid-Vector2(84,0),220,32,Color("4a2505"))
                paint_art("gem",mid+Vector2(38,0),46)
                bold(str(fee),mid+Vector2(66,0),140,32,Color("4a2505") if rich else Color("a3200f"),Color(0,0,0,0),-1)
    elif spare:bold("Chọn tàu này",solid_button(act,"gold","shop_choose"),500,32,Color("4a2505"))

# --- market -----------------------------------------------------------------
# Everything lies on one shelf. Tap to look, one raised button to buy.
var ware=0
var hire_for=-1
var hire_at=-9.
func price_tag(p,art,amount,ok=true):
    paint_art(art,p-Vector2(20,0),34)
    bold(str(amount),p+Vector2(2,-1),70,22,PAPER if ok else Color("ff9b86"),Color("04141b"),-1)

func depot(port):
    var story=port.coral
    var L=col_l()
    var y=base()-572.
    header("KHO BÁU","",port)
    shelf(y)
    var name_of=["Rương vàng"]
    var note="Đổi kim cương lấy 120 vàng để nâng tàu"
    var gun=ware-1
    if ware in [1,2,3,4]:
        name_of="Bản vẽ "+Kit.GUN[gun]
        if not port.available(0,gun):note="Có bán sau ải %d"%[0,1,11,21][gun]
        elif port.grade[gun]>=3:note="Súng này đã đạt phẩm cao nhất"
        else:note="Đang có %d / %d  ·  Phẩm tiếp: %s"%[port.prints[gun],Kit.COST[port.grade[gun]],Kit.QUALITY[port.grade[gun]+1]]
    elif ware==0:name_of=name_of[0]
    else:
        sail_pick=ware-10
        name_of=SAILS[sail_pick]
        note=["Vải mộc của xưởng, không đổi màu tàu","Vượt tầng 5 Biển Vô Tận","Đang thử trên tàu của bạn","Đang thử trên tàu của bạn","Cần 12 vé mùa"][sail_pick] if sail_pick<5 else "Đang thử trên tàu của bạn"
        if sail_owned(sail_pick):note="Đã có trong kho buồm"
    if ware<10:sail_pick=port.skin
    bold(name_of,Vector2(L,y+14),460,42,PAPER,Color("04141b"),-1)
    fit(note,Vector2(L,y+58),456,21,Color("b9d0d0"),-1)
    quiet_button(Rect2(col_r()-176,y-12,176,88),"Cửa hàng","shop_market",22,Color("ffd76a"))
    var w=129.6
    plank(y+188)
    for i in 5:
        var box=Rect2(L+w*i,y+86,w,154)
        var mid=box.get_center()
        var open=i==0 or port.available(0,i-1)
        var on=ware==i
        if on or press_of(box):draw_style_box(flat(Color(1.,.83,.5,.22) if on else Color(1,1,1,.10),20),box.grow(-3))
        else:draw_texture_rect(tex("glow"),Rect2(mid-Vector2(70,86),Vector2(140,140)),false,Color(Color("ffc650") if i==0 else Color("8fd6ff"),.26 if open else .06))
        turn_to(mid-Vector2(0,24),0.,Vector2.ONE*popped("w"+str(i)))
        if i==0:paint_art("chest1",Vector2.ZERO,118 if on else 106)
        else:
            paint_art("scroll",Vector2(-10,-4),104 if on else 94,Color.WHITE if open else Color(.26,.32,.36))
            paint_art("gun"+str(i-1),Vector2(12,12),88 if on else 80,Color.WHITE if open else Color(.17,.24,.29))
        turn_to(Vector2.ZERO)
        if open:
            bold("+120" if i==0 else "+5",mid+Vector2(-31 if i==0 else -34,54),62,20 if i==0 else 22,Color("ffd76a") if i==0 else PAPER,Color("04141b"))
            price_tag(mid+Vector2(40,54),"gem",3 if i==0 else 2,story.diamonds>=(3 if i==0 else 2))
        else:
            paint_art("lock",mid-Vector2(0,24),46)
            text_at("Ải %d"%[0,1,11,21][i-1],mid+Vector2(0,54),19,Color("b9c9c9"),0,0)
        if i and open and can_raise(i-1):up_mark(Vector2(box.end.x-18,box.position.y+18),.9)
        buttons.append([box,"shop_ware"+str(i)])
    thread(y+247)
    for k in 5:
        var box=Rect2(L+w*k,y+254,w,154)
        var mid=box.get_center()
        if k==4 or sail_page*4+k>=SAILROW.size():
            if k<4:continue
            # The last place on the shelf turns it to the next four sails.
            if press_of(box):draw_style_box(flat(Color(1,1,1,.10),20),box.grow(-3))
            var tip=mid-Vector2(0,24)
            draw_polyline(PackedVector2Array([tip+Vector2(-9,-20),tip+Vector2(11,0),tip+Vector2(-9,20)]),Color("ffd88e"),6.,true)
            fit("Thêm",mid+Vector2(0,30),w-10,20,PAPER)
            text_at("%d / 3"%(sail_page+1),mid+Vector2(0,58),18,Color("b9d0d0"),0,0)
            buttons.append([box,"shop_sailpage"])
            continue
        var id=SAILROW[sail_page*4+k]
        var on=ware==10+id
        var own=sail_owned(id)
        if on or press_of(box):draw_style_box(flat(Color(1.,.83,.5,.22) if on else Color(1,1,1,.10),20),box.grow(-3))
        turn_to(mid-Vector2(0,28),0.,Vector2.ONE*popped("s"+str(id)))
        paint_art("sail1",Vector2(4,0),112 if on else 100,SAILCOL[id].lightened(.12) if id else Color.WHITE)
        turn_to(Vector2.ZERO)
        var word=loc(SAILS[id]).split(" ")
        fit(("Gốc" if id==0 else " ".join(word.slice(1))) if not port.english else word[0],mid+Vector2(0,30),w-10,20,PAPER)
        if id==port.skin:text_at("Đang dùng",mid+Vector2(0,58),18,Color("ffd88e"),0,0)
        elif own:text_at("Đã có",mid+Vector2(0,58),18,LEAF.lightened(.2),0,0)
        elif id==2:price_tag(mid+Vector2(-6,58),"coin",750,port.gold>=750)
        elif SAILFEE.has(id):price_tag(mid+Vector2(4,58),"gem",SAILFEE[id],story.diamonds>=SAILFEE[id])
        else:paint_art("lock",mid+Vector2(0,56),36)
        buttons.append([box,"shop_cloth"+str(id)])
    var foot=base()-122.
    chevron(Rect2(L,foot,92,92))
    var act=Rect2(L+104,foot,544,92)
    if ware<10:
        if gun>=0 and not port.available(0,gun):
            fit("Có bán sau ải %d"%[0,1,11,21][gun],act.get_center(),500,23,Color("ffd88e"))
            return
        if gun>=0 and can_raise(gun):
            quiet_button(Rect2(act.position,Vector2(190,92)),"Mua thêm","shop_print"+str(gun),22)
            bold("Nâng luôn",solid_button(Rect2(act.position+Vector2(200,0),Vector2(344,92)),"green","shop_smith"+str(gun)),310,31,Color.WHITE,Color("1d4d19"))
            return
        buy_button(act,"gem",3 if ware==0 else 2,story.diamonds,"shop_gold" if ware==0 else "shop_print"+str(gun))
    elif sail_pick==port.skin:fit("Đang treo trên tàu",act.get_center(),500,23,Color("d3e2e2"))
    elif sail_owned(sail_pick):bold("Kéo buồm này lên",solid_button(act,"gold","shop_hoist"),500,30,Color("4a2505"))
    elif sail_pick in [1,4]:fit("Vượt tầng 5 Biển Vô Tận" if sail_pick==1 else "Cần 12 vé mùa",act.get_center(),500,23,Color("ffd88e"))
    else:buy_button(act,"coin" if sail_pick==2 else "gem",SAILFEE[sail_pick],port.gold if sail_pick==2 else story.diamonds,"shop_hoist")

# A board across the shelf, so goods stand on something.
func plank(y):
    var box=Rect2(col_l()-10,y,col_r()-col_l()+20,14)
    var wood=painting("wood_dark")
    if wood:fill_with(self,wood,box,Color(1.7,1.5,1.3),.12)
    else:draw_rect(box,Color("5a3620"))
    draw_rect(Rect2(box.position,Vector2(box.size.x,2)),Color(1.,.78,.5,.55))
    shade_on(self,Rect2(box.position.x,box.end.y,box.size.x,16),Color(0,0,0,.45),false)

# Green when it can be paid. Otherwise it says how much is missing.
func buy_button(act,art,cost,have,key):
    if have>=cost:
        var at=solid_button(act,"green",key)
        bold("Mua",at-Vector2(70,1),170,32,Color.WHITE,Color("173c12"))
        paint_art(art,at+Vector2(22,0),50)
        bold(str(cost),at+Vector2(54,-1),110,30,Color.WHITE,Color("173c12"),-1)
        return
    draw_style_box(flat(Color(1,1,1,.16 if press_of(act) else .08),18),act)
    paint_art(art,act.position+Vector2(56,46),54)
    bold("Còn thiếu %d"%(cost-have),act.position+Vector2(96,32),420,26,Color("ffb3a3"),Color(0,0,0,0),-1)
    fit("Hạ trùm lần đầu để nhận kim cương" if art=="gem" else "Vàng đến từ mỗi chuyến ra khơi",act.position+Vector2(96,64),432,19,Color("b9d0d0"),-1)
    buttons.append([act,key])

# --- spoils -----------------------------------------------------------------
func spoil_art(text):
    for i in Kit.HULLS.size():
        if text==Kit.HULLS[i]:return ["hull",i]
    for i in Kit.UNIQUE.size():
        if text.begins_with(Kit.UNIQUE[i]):return ["unique"+str(i),0]
    if "Lên cấp" in text or "kinh nghiệm" in text:return ["level",0]
    if "kim cương" in text:return ["gem",0]
    if "bản vẽ" in text:return ["scroll",0]
    for i in Kit.GUN.size():
        if text.begins_with(Kit.GUN[i]):return ["gun"+str(i),0]
    if text.begins_with("Tên "):return ["arrow1" if "móc" in text else "arrow2",0]
    if "Pháo mũi" in text:return ["gun0",0]
    if "Phao mồi" in text:return ["buoy",0]
    if "gió" in text or "buồm" in text.to_lower():return ["sail1",0]
    if "mảnh" in text:return ["shard",0]
    return ["chest1",0]

# The ship's level on a round seal. The blue ring is what it has learnt towards the next one.
func level_seal(p,r,h):
    var port=g.dock
    var lv=int(port.levels[h])
    var share=1. if lv>=port.level_cap(h) else float(port.xp[h])/port.level_need(lv)
    draw_circle(p,r,Color("04141b"),true,-1,true)
    draw_circle(p,r*.76,Color("8a4d12"),true,-1,true)
    draw_circle(p,r*.70,Color("c98a35"),true,-1,true)
    draw_arc(p,r*.88,0.,TAU,48,Color(1,1,1,.16),r*.14,true)
    if share>.02:draw_arc(p,r*.88,-PI*.5,-PI*.5+TAU*share,48,Color("ffd27a") if share>=1. else Color("7fd4ff"),r*.14,true)
    bold(str(lv),p-Vector2(0,1),r*1.3,roundi(r*.68),Color("fff2d7"),Color("4a2505"))

func fireworks(t):
    for i in 7:
        var span=1.9
        var age=fposmod(t-.27*i,span)
        var turn=int((t-.27*i)/span)
        if t<.27*i:continue
        var seed_at=fposmod(sin((i+1)*12.9898+turn*78.233)*43758.5453,1.)
        var other=fposmod(sin((i+3)*39.346+turn*11.135)*24634.6345,1.)
        var top=Vector2(lerpf(70.,bounds.x-70.,seed_at),lerpf(90.,bounds.y*.33,other))
        var col=[Color("ffd35c"),Color("ff7a4a"),Color("7fe3ff"),Color("c89bff"),Color("8ff08a")][(i+turn)%5]
        if age<.45:
            var u=age/.45
            var from=top+Vector2(24.*(seed_at-.5),bounds.y*.34)
            var at=from.lerp(top,1.-pow(1.-u,2.))
            draw_line(at,at+Vector2(0,34.*(1.-u)+6),Color(1,.9,.65,.8),3.,true)
            continue
        var v=(age-.45)/(span-.45)
        var reach=(150.+80.*other)*(1.-pow(1.-v,3.))
        var fade=pow(1.-v,1.3)
        if v<.16:draw_texture_rect(tex("glow"),Rect2(top-Vector2.ONE*170,Vector2.ONE*340),false,Color(col.lightened(.5),1.-v/.16))
        for k in 40:
            var wild=fposmod(sin(k*91.7+turn*7.3+i)*4375.85,1.)
            var dir=Vector2.from_angle(TAU*(k+wild*.7)/40.)*reach*(.42+.58*sqrt(wild))
            var fall=Vector2(0,95.*v*v)
            var head=top+dir+fall
            var tail=top+dir*(1.-.30*(1.-v))+fall*.75
            var warm=col.lightened(.22*(1.-v))
            if v>.02:draw_polygon(PackedVector2Array([tail,head+dir.orthogonal().normalized()*4.4*(1.-v*.6),head-dir.orthogonal().normalized()*4.4*(1.-v*.6)]),PackedColorArray([Color(warm,0.),Color(warm,fade),Color(warm,fade)]))
            var spark=(7.4-3.6*v)*smoothstep(.02,.30,v)*(1. if k%4 else 1.+.7*sin(t*37.+k))
            draw_circle(head,maxf(.6,spark),Color(warm.lightened(.4),fade),true,-1,true)

# A boss gets a proper entrance. Controls stay live underneath.
func sea_ui(port):
    var hurt=1.-smoothstep(.12,.34,g.player.hp/float(g.player.max))
    if hurt>0. and r.start:
        var red=Color(.75,.04,.03,hurt*(.38+.14*sin(g.clock*6.)))
        shade_on(self,Rect2(0,0,bounds.x,230),red,false)
        shade_on(self,Rect2(0,bounds.y-300,bounds.x,300),red,true)
        shade(Rect2(0,0,120,bounds.y),red)
        shade(Rect2(bounds.x-120,0,120,bounds.y),red,false,true)
    super.sea_ui(port)
    if g.boss_age<2.6 and r.start:boss_card(g.boss_age)

func boss_card(t):
    var show=ease(clampf(t/.28,0.,1.),.35)*(1.-smoothstep(2.15,2.6,t))
    var mid=bounds.y*.60
    # Nearly solid: labels on the water must not show through behind the name.
    var ink=Color(.01,.02,.04,minf(1.,1.12*show)*.985)
    draw_polygon(PackedVector2Array([Vector2(0,mid-92),Vector2(bounds.x,mid-136),Vector2(bounds.x,mid+104),Vector2(0,mid+136)]),PackedColorArray([ink,ink,ink,ink]))
    var slide=(1.-show)*420.
    draw_line(Vector2(-slide,mid-92),Vector2(bounds.x-slide,mid-136),Color(RED,show),5.,true)
    draw_line(Vector2(slide,mid+136),Vector2(bounds.x+slide,mid+104),Color(RED,show),5.,true)
    draw_texture_rect(tex("glow"),Rect2(bounds.x-390+slide,mid-210,400,400),false,Color(RED,.55*show))
    var portrait=painting("boss%d"%g.king_id())
    if portrait:
        var frame=Rect2(bounds.x-330+slide,mid-122,330,246)
        var pts=PackedVector2Array([frame.position+Vector2(70,9),Vector2(frame.end.x,frame.position.y-10),frame.end-Vector2(0,20),Vector2(frame.position.x,frame.end.y-3)])
        var full=portrait.get_size()
        var uvs=PackedVector2Array()
        for q in pts:uvs.append(Vector2((q.x-frame.position.x)/frame.size.x,.5+((q.y-frame.position.y)/frame.size.y-.55)*(frame.size.y/frame.size.x)*full.x/full.y))
        draw_polygon(pts,PackedColorArray([Color(1,1,1,show),Color(1,1,1,show),Color(1,1,1,show),Color(1,1,1,show)]),uvs,portrait)
        draw_line(pts[0],pts[3],Color(RED,show),4.,true)
    else:fleet_icon(KING+g.king_id(),Vector2(bounds.x-178+slide,mid-18),330,Color(1,1,1,show))
    var title=loc(Coral.BOOK.BOSSES[g.king_id()])
    var words=title.split(" ")
    var cut=int(ceil(words.size()/2.))
    text_at("TRÙM HẢI VỰC %02d"%(r.zone+1),Vector2(38-slide,mid-68),20,Color(OCHRE,show),-1)
    # One line whenever the name fits beside the portrait: a lone last word looks broken.
    var wide=serif.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,60).x
    var room=bounds.x-372.
    if wide*38./60.<=room:bold(title,Vector2(36-slide,mid+14),room,clampi(int(60.*room/wide),38,60),Color(PAPER,show),Color(.2,0,0,show),-1)
    elif words.size()>2:
        # Two lines of about the same length, sized to stay clear of the portrait.
        var best=INF
        for k in range(1,words.size()):
            var longest=maxf(serif.get_string_size(" ".join(words.slice(0,k)),HORIZONTAL_ALIGNMENT_LEFT,-1,54).x,serif.get_string_size(" ".join(words.slice(k)),HORIZONTAL_ALIGNMENT_LEFT,-1,54).x)
            if longest<best:
                best=longest
                cut=k
        var sz=clampi(int(54.*room/best),38,54)
        bold(" ".join(words.slice(0,cut)),Vector2(36-slide,mid-14),room,sz,Color(PAPER,show),Color(.2,0,0,show),-1)
        bold(" ".join(words.slice(cut)),Vector2(36-slide,mid-14+sz*1.11),room,sz,Color(PAPER,show),Color(.2,0,0,show),-1)
    else:bold(title,Vector2(36-slide,mid+14),400,60,Color(PAPER,show),Color(.2,0,0,show),-1)
    if g.dock.coral:fit("Càng mất máu, trùm càng hung dữ",Vector2(38-slide,mid+94),360,20,Color(ICE,show),-1)

# --- living chart
var atlas=null
func route_map(story):
    if not atlas:
        atlas=load("res://fury/atlas.gd").new()
        atlas.setup(self)
    atlas.paint(story)

func chart_touch(idx,p,pressed):
    if not atlas or g.mode!="home" or sheet!="chart" or stage.busy() or pressed and enter<.7:return false
    var kept=atlas.touch(idx,p,pressed)
    if kept and held_id==idx:held_id=-1
    if kept:queue_redraw()
    return kept

func motion(idx,p):
    if atlas and g.mode=="home" and sheet=="chart":
        atlas.drag(idx,p)
        queue_redraw()
        return
    super.motion(idx,p)
# --- end living chart
