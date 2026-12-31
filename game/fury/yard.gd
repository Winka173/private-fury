extends "res://fury/portrait.gd"
# Shipyard, gun choice and refit ceremony. Everything else stays in portrait.gd.
const TIERCOL=[Color("cfc6ad"),Color("62b8ff"),Color("c990ff"),Color("ffa24d")]
const LEAF=Color("8fe06a")
const RUST=Color("ff9983")
const ROLE=["Tàu to ở xa  ·  Một viên thẳng","Tàu nhỏ, nhanh  ·  Bắn liên tục","Cụm địch áp sát  ·  Năm viên tỏa quạt","Đội hình chậm, đông  ·  Rơi cầu vồng, nổ lan"]
const TOOLS=[["Mũi đâm","Pháo mũi"],["Mìn","Phao mồi"],["Lướt né","Căng gió"]]
const TOOLTIP=[["Lao thẳng qua đội hình","Bắn phía trước khi rượt đuổi"],["Gài kẻ bám theo","Kéo đạn địch đi chỗ khác"],["Lách qua đạn","Tăng tốc để khép vòng"]]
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
const SAILS=["Buồm gốc","Buồm Ánh Trăng","Buồm Đỏ","Buồm Mặt Trời","Buồm Tinh Vân"]
const SAILCOL=[Color("e9dcc0"),Color("93caff"),Color("e55938"),Color("ecd176"),Color("af85ff")]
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
    super.typeface(s,p,maxi(14,roundi(sz*.86)),col,align)

func fit(s,p,w,size=22,color=IVORY,align=0):
    super.fit(s,p,w,size,color,align)

# Wood-type label that shrinks to its box.
func bold(s,p,w,sz,col=PAPER,edge=Color(0,0,0,0),align=0):
    s=loc(s)
    var wide=serif.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
    if wide>w:
        sz=floori(sz*w/wide)
        wide=serif.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
    var q=(p+Vector2(-(align+1)*wide*.5,sz*.34)).round()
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
    return held_id!=-1 and held_rect==rect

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
        shade_on(self,Rect2(0,rect.position.y-86,bounds.x,130),ink,true)
        draw_rect(Rect2(0,rect.position.y+44,bounds.x,bounds.y-rect.position.y+80),ink)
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
    return Vector2(40,60)

func coins_text(v):
    var s=str(roundi(v))
    for i in range(s.length()-3,0,-3):s=s.insert(i,"," if g.dock.english else ".")
    return s

func purse(port):
    var jolt=Vector2(sin((g.clock-purse_shake)*70.)*7.*maxf(0.,1.-(g.clock-purse_shake)*2.4),0) if g.clock-purse_shake<.42 else Vector2.ZERO
    for i in (2 if port.coral else 1):
        var box=Rect2(Vector2(20,33+58*i)+jolt,Vector2(158,54))
        nine("pill",box,Color(1.5,.8,.7) if jolt!=Vector2.ZERO else Color.WHITE)
        var rolling=absf((gold_seen-port.gold) if i==0 else (gems_seen-port.coral.diamonds))>1.
        paint_art("coin" if i==0 else "gem",box.position+Vector2(22,26),(62. if i==0 else 52.)*(1.12 if rolling else 1.))
        bold(coins_text(gold_seen if i==0 else gems_seen),box.position+Vector2(146,26),92,23,PAPER,Color(0,0,0,0),1)
    if port.coral and sheet!="depot":buttons.append([Rect2(8,24,180,128),"shop_depot"])

func sound(name_of,pitch=1.,level=-4.):
    if g.test and not g.has_meta("loud") or not g.d.sound:return
    if not voices.has(name_of):
        var a=AudioStreamPlayer.new()
        a.stream=load("res://art/"+name_of+".wav")
        a.max_polyphony=4
        add_child(a)
        voices[name_of]=a
    voices[name_of].pitch_scale=pitch
    voices[name_of].volume_db=level
    voices[name_of].play()

func buzz(ms):
    if not g.test:Input.vibrate_handheld(ms)

func pop(key):
    pops[key]=g.clock

func popped(key):
    var u=g.clock-pops.get(key,-10.)
    return 1.+.20*sin(minf(1.,u/.32)*PI) if u<.32 else 1.

# One clock for transitions, money and moments. The studio calls it every home frame.
func tick(dt):
    var port=g.dock
    stage.tick(dt)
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
    position.y=(1.-e)*46.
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
                sound("stick36",1.5,-16.)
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
    super.select_item(key)
    if key.begins_with("equip") and was!=sheet:
        if focus_slot in [2,10]:
            sound("iron36",1.1,-3.)
            pop("u"+str(focus_slot))
        else:
            var moved_guns=[g.studio.aim]
            if before and paired:moved_guns.append(g.studio.aim^1)
            seat(moved_guns)
        paired=false
        if from_yard and sheet=="":sheet="outfit"

var paired=false
# Guns run in and out with a clack, and their cards jump.
func seat(list):
    g.studio.mount_at=g.clock
    g.studio.mount_guns=list
    for i in list:pop("g"+str(i))
    sound("iron36",1.2,-2.)
    sound("rope36",1.3,-5.)
    buzz(28)

func poor(text):
    purse_shake=g.clock
    sound("warning",1.3,-10.)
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
    if action_id=="depot":sail_pick=port.skin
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
            sound("level",1.1,-2.)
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
            "rows":[["Thân tàu",port.health(id,tier),port.health(id,tier+1),""],["Tốc độ",100+port.speed_bonus(id,tier),100+port.speed_bonus(id,tier+1),"%"],["Ô lắp",Kit.slot_count(id,tier),Kit.slot_count(id,tier+1),""]]})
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
        sound("rope36",1.4,-8.)
    elif action_id.begins_with("unique"):
        unique_pick=n
        sound("stick36",1.2,-10.)
    elif action_id.begins_with("cloth"):
        sail_pick=n
        g.studio.sweep_at=g.clock
        pop("s"+str(n))
        sound("rope36",1.2,-6.)
    elif action_id=="hoist":
        if not sail_owned(sail_pick):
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
            else:
                poor("Vượt tầng 5 Biển Vô Tận" if sail_pick==1 else "Cần 12 vé mùa")
                return
        port.skin=sail_pick
        g.persist()
        stage.play("sail",{"name":SAILS[sail_pick],"col":SAILCOL[sail_pick]})
    elif action_id.begins_with("setbarrel"):
        preview_barrel=n
        sound("iron36",1.4+.1*n,-8.)
        pop("b"+str(n))
    elif action_id.begins_with("setaim"):
        preview_priority=n
        sound("stick36",1.1+.1*n,-8.)
        pop("a"+str(n))
    elif action_id.begins_with("fork"):
        port.fork[candidate]=n
        sound("iron36",1.,-3.)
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
        sound("stick36",1.2,-10.)
    elif action_id.begins_with("option"):
        if picked==3:
            if n<=(2 if port.coral.cleared>=43 else (1 if port.coral.cleared>=16 else 0)):port.arrow=n
            else:return
        elif n==0 or port.coral.cleared>=TOOLGATE[picked]:port.extra[h][4+picked]=n
        else:return
        demo_tool(picked,n)
        g.persist()
    elif action_id=="choose" and port.owned(g.studio.display):
        super.workshop(action_id,n)
        g.studio.sweep_at=g.clock
        sound("rope36",.9,0.)
        sound("wreck",1.6,-16.)
    elif action_id=="apply":
        super.workshop(action_id,n)
        var all=[]
        for i in port.active_guns().size():all.append(i)
        seat(all)
        for j in 4:pop("t"+str(j))
    else:super.workshop(action_id,n)

# The fitted item shows itself once, where it lives on the hull.
func demo_tool(j,v):
    pop("t"+str(j))
    pop("o"+str(v))
    buzz(20)
    sound(["iron36","timber33","rope36","bow36"][j],1.1,-3.)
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

func header(title,sub,port):
    shade(Rect2(0,0,bounds.x,204),Color("021420fc"),true)
    typeface(title,Vector2(c.x,66),37,PAPER)
    fit(sub,Vector2(c.x+12,108),300,18,OCHRE)
    purse(port)

# --- port -------------------------------------------------------------------
func port_ui(port):
    if sheet!="" or not port.coral:
        super.port_ui(port)
        return
    var L=36.
    var R=bounds.x-36.
    var y=bounds.y-486.
    var h=port.hull
    var tier=port.tiers[h]
    shade(Rect2(0,0,bounds.x,190),Color("021420d8"),true)
    typeface("PIRATE FURY",Vector2(c.x,62),34,PAPER)
    purse(port)
    var a=Vector2(R-28,62)
    round_key(a,34,"audio")
    icon("sound",a,1.25)
    a.y+=80
    round_key(a,34,"language")
    text_at("VI" if port.english else "EN",a,20,PAPER)
    for i in 2:
        var b=Vector2(L+30,y-178+i*88)
        round_key(b,37,["feats","shop_depot"][i])
        badge([5,9][i],b,43,OCHRE)
    compass_frame(Rect2(0,y,bounds.x,486))
    typeface(Kit.HULLS[h],Vector2(L,y+16),44,PAPER,-1)
    fit("Bậc "+Kit.ROMAN[tier-1]+"  ·  "+Kit.TRAITS[h],Vector2(L,y+58),424,20,ICE,-1)
    buttons.append([Rect2(L,y-14,420,90),"shop_roster"])
    var yard=Rect2(R-196,y+2,196,70)
    if can_refit(h):leaf_button(yard,"Nâng tàu","shop_fleet",23)
    else:quiet_button(yard,"Xưởng tàu","shop_fleet",22)
    var w=(R-L-20.)/3.
    for i in 3:
        var item=port.kits[h][i]
        var box=Rect2(L+i*(w+10),y+92,w,136)
        var down=press_of(box)
        var rank=port.grade[item] if i<2 else 0
        var col=TIERCOL[rank] if i<2 else Color("5fe0cf")
        draw_style_box(flat(Color(col,.20 if not down else .32) if rank or i==2 else Color(1,1,1,.09 if not down else .16),20),box)
        draw_texture_rect(tex("glow"),Rect2(box.get_center()-Vector2(74,82),Vector2(148,132)),false,Color(col,.30))
        var mid=box.get_center()-Vector2(0,14 if not down else 12)
        if i<2:paint_art("gun"+str(item),mid,116)
        elif item>=0:paint_art("unique"+str(item),mid,104)
        else:text_at("+",mid,48,ICE)
        text_at(["Mạn trái","Mạn phải","Độc nhất"][i],box.position+Vector2(14,18),17,ICE,-1,0)
        fit((Kit.UNIQUE[item] if i==2 else Kit.GUN[item]) if item>=0 else "Qua ải 3",Vector2(mid.x,box.end.y-18),w-20,20,PAPER)
        if i<2:
            for k in rank:gem_dot(Vector2(box.end.x-(42 if can_raise(item) else 18)-19*k,box.position.y+18),7.,TIERCOL[rank].lightened(.3))
            if can_raise(item):up_mark(Vector2(box.end.x-14,box.position.y+14),.9)
        buttons.append([box,"slot"+str(i)])
    var names=["Trang bị","Hải đồ","Hải trình","Nhật ký"]
    var keys=["shop_outfit","chart","shop_voyages","journal"]
    var q=(R-L-30.)/4.
    for i in 4:quiet_button(Rect2(L+i*(q+10),y+242,q,64),names[i],keys[i],21)
    if can_raise_arrow():up_mark(Vector2(L+q-10,y+248),.8)
    var stop=port.coral.selected
    var main=Rect2(L,y+322,R-L,106)
    var at=solid_button(main,"gold","short")
    bold("Ra khơi",at-Vector2(0,15),400,37,Color("4a2505"))
    fit("Ải %02d  ·  %s"%[stop+1,Coral.ROUTES[stop][0]],at+Vector2(0,24),560,20,Color("6b3a0c"))
    var hand=Rect2(c.x-190,y+432,380,48)
    text_at("Bão pháo  ·  "+("Tay trái" if port.left_handed else "Tay phải")+"  ›",hand.get_center(),18,ICE,0,0)
    buttons.append([hand,"hand"])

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
    bold("%d"%maxi(0,ceili(hp)),rect.get_center()-Vector2(0,1),160,20,Color.WHITE,Color("0b2a1c"))

func blast_orb(p,charge,ready):
    var pulse=.5+.5*sin(g.clock*6.)
    if ready:draw_texture_rect(tex("glow"),Rect2(p-Vector2.ONE*(150+14*pulse),Vector2.ONE*(300+28*pulse)),false,Color(1.,.62,.18,.75))
    draw_circle(p,80,Color(.01,.07,.10,.86),true,-1,true)
    draw_circle(p,64,Color("e29a35") if ready else Color(.09,.20,.25,.95),true,-1,true)
    if ready:draw_circle(p-Vector2(0,5),58,Color("ffc45e"),true,-1,true)
    draw_arc(p,72,-PI*.5,PI*1.5,64,Color(1,1,1,.12),9.,true)
    draw_arc(p,72,-PI*.5,-PI*.5+.01+charge*.0627,72,Color("ffd27a"),9.,true)
    paint_art("gun2",p-Vector2(0,14),92+8*pulse*float(ready),Color.WHITE if ready else Color(.62,.70,.75))
    bold("BẮN" if ready else "%d%%"%charge,p+Vector2(0,38),110,25,Color.WHITE if ready else PAPER,Color("4a2505") if ready else Color("03131a"))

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
    ["3a0f16","ff7a2f","ffd25c","4a1414"],["0c1a2c","3f7f86","b9ffe2","0d2b38"],["0f5f86","9ff0e0","f4ffd8","0b5a72"],["0b0820","5a2f86","e6b0ff","140d33"]]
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
        var foe=g.models.make(["tier_corsair_5","titan0","titan1","titan2","titan3","tier_ghost_5","titan4","titan5"][g.r.zone],1.,true)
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
    var place="Thử thách ngày" if g.r.kind=="day" else ("Biển Vô Tận" if g.r.kind=="deep" else ("Ải %02d  ·  %s"%[g.r.stop+1,Coral.ROUTES[g.r.stop][0]] if g.r.kind=="story" and g.r.stop>=0 else ""))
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
    header("KHO TRANG BỊ","CHẠM VÀO TÀU ĐỂ LẮP",port)
    var top=186.
    var base=bounds.y-506.
    shade(Rect2(0,0,300,bounds.y),Color("01121dd8"))
    shade(Rect2(bounds.x-300,0,300,bounds.y),Color("01121dd8"),false,true)
    var rows=[]
    for pair in [1,0,2]:
        if Kit.gun_tier(h,pair)<=5:rows.append(pair)
    var pitch=(base-top)/rows.size()
    var node=g.views[g.player.id].node if g.views.has(g.player.id) else null
    for k in rows.size():
        var pair=rows[k]
        for side in 2:
            var i=pair*2+side
            var slot=i if i<2 else i+1
            var mid=Vector2(84. if side==0 else bounds.x-84.,top+pitch*(k+.5))
            var box=Rect2(mid-Vector2(73,68),Vector2(146,136))
            var open=port.slot_open(slot)
            var label=("Trái " if side==0 else "Phải ")+str(pair+1)
            if not open:
                box=Rect2(mid-Vector2(58,46),Vector2(116,92))
                bevel(box,11,Color("1b2a31"),Color("5d6f76"),1.)
                paint_art("lock",mid-Vector2(0,14),52,Color(.72,.78,.8))
                text_at("Bậc "+Kit.ROMAN[Kit.gun_tier(h,pair)-1],mid+Vector2(0,28),19,Color("b9c9c9"))
                buttons.append([box,"slot"+str(slot)])
                continue
            var gun=port.gun_at(i)
            var col=TIERCOL[port.grade[gun]]
            var part=node.get_node_or_null("port_%s_%s"%[g.battery.ORDER[pair],-1 if side==0 else 1]) if node else null
            if part:
                var at=g.cam.unproject_position(part.global_position)
                var edge=Vector2(box.end.x if side==0 else box.position.x,mid.y)
                rope(edge,at,col)
            var jump=popped("g"+str(i))
            if press_of(box):jump*=.95
            draw_set_transform(mid,0.,Vector2.ONE*jump)
            item_tile(Rect2(-box.size*.5,box.size),port.grade[gun],true)
            paint_art("gun"+str(gun),Vector2(0,-8),112)
            bold(Kit.GUN[gun],Vector2(0,44),124,18,PAPER,Color("0a0f14"))
            draw_set_transform(Vector2.ZERO)
            if can_raise(gun):up_mark(Vector2(box.end.x-10 if side==0 else box.position.x+10,box.position.y+10))
            buttons.append([box,"slot"+str(slot)])
    var x=c.x-302.
    var y=bounds.y-486.
    compass_frame(Rect2(x-43,y-20,690,502))
    typeface(Kit.HULLS[h],Vector2(x+12,y+48),35,PAPER,-1)
    text_at("Bậc "+Kit.ROMAN[tier-1]+"  ·  %d ô lắp"%Kit.slot_count(h,tier),Vector2(x+13,y+88),19,OCHRE,-1)
    for side in 2:
        var at=Vector2(x+400+side*140,y+48)
        typeface(short(side_rate(side)),at,30,PAPER)
        text_at("Trái mỗi giây" if side==0 else "Phải mỗi giây",at+Vector2(0,38),18,ICE)
    var cards=[]
    for j in 3:
        if Kit.tool_tier(h,["B","T","S"][j])<=5:cards.append(j)
    cards.append_array([4]+([5] if "U" in Kit.SLOTS[h] else [])+[3])
    var w=604./cards.size()
    for k in cards.size():
        var j=cards[k]
        var box=Rect2(x+w*k+3,y+112,w-6,118)
        var mid=box.get_center()
        var need=1
        if j<3:need=Kit.tool_tier(h,["B","T","S"][j])
        if j==5:need=5
        var col=Color("6c96a0")
        var title=["Mũi","Đuôi","Buồm","Cung","Độc nhất I","Độc nhất II"][j]
        if need>tier:
            bevel(box,9,Color("1b2a31"),Color("5d6f76"),1.)
            fit(title,mid-Vector2(0,43),w-14,17,Color("a9bfbd"))
            paint_art("lock",mid-Vector2(0,4),54,Color(.72,.78,.8))
            text_at("Bậc "+Kit.ROMAN[need-1],mid+Vector2(0,41),18,Color("b9c9c9"))
            continue
        if j==3:col=TIERCOL[port.arrow_grade]
        if j>3:col=Color("5fe0cf")
        bevel(box,9,Color("245a6c") if picked==j else Color("0f3242"),OCHRE if picked==j else col,3. if picked==j else 2.)
        fit(title,mid-Vector2(0,43),w-14,17,ICE)
        var item=-1
        var label=""
        if j<3:label=TOOLS[j][port.extra[h][4+j]]
        elif j==3:label=Kit.ARROW[port.arrow]
        else:
            item=port.kits[h][2] if j==4 else port.extra[h][7]
            label=Kit.UNIQUE[item] if item>=0 else "Trống"
        var hop=popped("t%d"%j if j<4 else ("u2" if j==4 else "u10"))
        draw_set_transform(mid-Vector2(0,7 if j<4 else 11),0.,Vector2.ONE*hop)
        if j>3:gun_mark(Vector2.ZERO,item,true)
        else:tool_mark(Vector2.ZERO,j,port.arrow if j==3 else port.extra[h][4+j])
        draw_set_transform(Vector2.ZERO)
        if j>3 and loc(label).length()>10:
            var words=loc(label).split(" ")
            var cut=int(ceil(words.size()/2.))
            fit(" ".join(words.slice(0,cut)),mid+Vector2(0,29),w-10,17,PAPER)
            fit(" ".join(words.slice(cut)),mid+Vector2(0,47),w-10,17,PAPER)
        else:fit(label,mid+Vector2(0,41),w-14,19,PAPER)
        if j==3 and can_raise_arrow():up_mark(Vector2(box.end.x-12,box.position.y+12),.85)
        buttons.append([box,"shop_pick%d"%j if j<4 else ("slot2" if j==4 else "slot10")])
    if picked>=0 and picked<3:
        for v in 2:
            var box=Rect2(x+v*302+3,y+240,296,96)
            var open=v==0 or port.coral.cleared>=TOOLGATE[picked]
            var on=port.extra[h][4+picked]==v
            choice(box,TOOLS[picked][v],TOOLTIP[picked][v] if open else "Qua ải %d"%TOOLGATE[picked],on,open,"shop_option"+str(v),TOOLART[picked][v],"o"+str(v))
    elif picked==3:
        for v in 3:
            var open=port.coral.cleared>=[0,16,43][v]
            choice(Rect2(x+v*137+3,y+240,131,96),Kit.ARROW[v],ARROWTIP[v] if open else "Ải %d"%[0,16,43][v],port.arrow==v,open,"shop_option"+str(v))
        var box=Rect2(x+414,y+240,187,96)
        var rank=port.arrow_grade
        if rank>=port.grade_cap():quiet(box,"Tên "+Kit.QUALITY[rank],21)
        elif can_raise_arrow():
            leaf_button(box,"Nâng "+Kit.QUALITY[rank+1],"shop_arank",23)
        else:
            text_at("Bản vẽ Liên thanh",box.get_center()-Vector2(0,26),18,ICE)
            meter(Rect2(box.position+Vector2(8,46),Vector2(171,10)),port.prints[1],Kit.COST[rank],TIERCOL[rank+1])
            text_at("%d / %d"%[port.prints[1],Kit.COST[rank]],box.get_center()+Vector2(0,28),20,PAPER)
    else:
        fit(Kit.TRAITS[h],Vector2(c.x,y+258),590,21,ICE)
        button_box(Rect2(x,y+278,300,62),"Lưu bộ mẫu","shop_store",false,21)
        if port.preset:button_box(Rect2(x+304,y+278,300,62),"Áp bộ mẫu","shop_apply",false,21)
        else:quiet(Rect2(x+304,y+278,300,62),"Chưa có bộ mẫu",20)
    button_box(Rect2(x,y+354,216,84),"Về cảng","back",false,23)
    if can_refit(h):leaf_button(Rect2(x+222,y+354,382,84),"Nâng tàu  ·  %d vàng"%port.price(h),"shop_fleet",24)
    else:button_box(Rect2(x+222,y+354,382,84),"Xem và nâng tàu  ›","shop_fleet",false,23)

func choice(box,title,note,on,open,key,art="",hop=""):
    bevel(box,9,Color("28606f") if on else Color("0f2c39"),OCHRE if on else Color("5b7a84"),3. if on else 1.5)
    var mid=box.get_center()
    var room=box.size.x-22
    if art:
        draw_set_transform(Vector2(box.position.x+48,mid.y),0.,Vector2.ONE*popped(hop))
        paint_art(art,Vector2.ZERO,84,Color.WHITE if open else Color(.45,.5,.55))
        draw_set_transform(Vector2.ZERO)
        mid.x+=40
        room-=78
    bold(title,mid-Vector2(0,17),room,21,PAPER if open else Color("a9bfbd"))
    if font.get_string_size(loc(note),HORIZONTAL_ALIGNMENT_LEFT,-1,18).x>room and " " in loc(note):
        var word=loc(note).split(" ")
        var cut=int(ceil(word.size()/2.))
        fit(" ".join(word.slice(0,cut)),mid+Vector2(0,11),room,18,Color("ffd88e") if on else ICE)
        fit(" ".join(word.slice(cut)),mid+Vector2(0,32),room,18,Color("ffd88e") if on else ICE)
    else:fit(note,mid+Vector2(0,19),room,18,Color("ffd88e") if on else ICE)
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
    if gain or loss:text_at(short(old)+tail+" ›",Vector2(end-86,p.y),19,ICE,1,0)

func tool_mark(p,j,v):
    paint_art("arrow"+str(v) if j==3 else TOOLART[j][v],p,70)

# Rope with a brass hook, sagging a little between the card and the gun port.
func rope(a,b,col):
    var pts=PackedVector2Array()
    var low=(a+b)*.5+Vector2(0,16.+a.distance_to(b)*.07)
    for i in 19:
        var u=i/18.
        pts.append(a.lerp(low,u).lerp(low.lerp(b,u),u))
    draw_polyline(pts,Color("0b0603b0"),11.,true)
    draw_polyline(pts,Color("7d5528"),7.,true)
    for i in range(1,19):
        var d=(pts[i]-pts[i-1])*.5
        draw_line(pts[i-1]+d*.4+d.orthogonal().normalized()*2.5,pts[i-1]+d*1.5-d.orthogonal().normalized()*2.5,Color("dcab66"),2.6,true)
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
    buttons.append([rect,key])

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
    draw_style_box(flat(tone[1],r),box)
    draw_style_box(flat(Color(tone[0],.85),r-3),Rect2(box.position+Vector2(4,3),Vector2(box.size.x-8,box.size.y*.52)))
    draw_style_box(flat(Color(tone[1].lerp(tone[0],.35),.9),r-3),Rect2(box.position+Vector2(4,box.size.y*.30),Vector2(box.size.x-8,box.size.y*.62)))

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

func deck_plan(center,idx,guns,port):
    # Tiny plan of the ship. Tap a dot to jump to that gun.
    var half=78.
    draw_style_box(flat(Color(.01,.08,.11,.62),26),Rect2(center-Vector2(62,half+26),Vector2(124,half*2+52)))
    var hull=PackedVector2Array()
    for j in 9:hull.append(center+Vector2(23.*pow(sin(PI*.5*minf(1.,j/4.5)),.7),-half+j*half*2./8.))
    for j in range(8,-1,-1):hull.append(center+Vector2(-23.*pow(sin(PI*.5*minf(1.,j/4.5)),.7),-half+j*half*2./8.))
    draw_colored_polygon(hull,Color("a8743c"))
    var rows=int(guns.size()/2)
    for i in guns.size():
        var row={1:[0],2:[1,0],3:[1,0,2]}[rows].find(int(i/2))
        var p=center+Vector2(-36 if i%2==0 else 36,(row-(rows-1)*.5)*50.)
        var on=i==idx
        draw_circle(p,17 if on else 12,Color("06151c"),true,-1,true)
        draw_circle(p,13 if on else 9,TIERCOL[port.grade[guns[i]]],true,-1,true)
        if on:draw_arc(p,21,0,TAU,32,PAPER,3.,true)
        buttons.append([Rect2(p-Vector2(26,25),Vector2(52,50)),"slot"+str(i if i<2 else i+1)])

func gunnery(port):
    buttons.clear()
    var lens=g.studio
    var h=port.hull
    var idx=lens.aim
    var gun=candidate
    var B=bounds.y
    var L=36.
    var R=bounds.x-36.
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
    if not stage.busy():water_fan(idx)
    shade_on(self,Rect2(0,0,bounds.x,150),Color("04141bd0"),false)
    shade_on(self,Rect2(0,B-560,bounds.x,170),Color("06161e"),true)
    draw_rect(Rect2(0,B-390,bounds.x,450),Color("06161e"))
    purse(port)
    deck_plan(Vector2(bounds.x-84,170),idx,guns,port)
    quiet_button(Rect2(R-150,B-560,150,64),"Bắn thử","shop_sample",21)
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
        var names=[["Nòng chuẩn","Nòng dài","Nòng ngắn"],["Gần nhất","Yếu nhất","Bộ phận trùm"]]
        for line_id in 2:
            for k in 3:
                var box=Rect2(L+k*218,row+line_id*64,212,58)
                var on=k==(preview_barrel if line_id==0 else preview_priority)
                draw_style_box(flat(Color(1.,.83,.5,.24) if on else Color(1,1,1,.06),14),box)
                bold(names[line_id][k],box.get_center(),190,20,Color("ffd88e") if on else Color("b9d0d0"))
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
    # One raised action. The state decides what it is.
    var foot=B-138.
    var back=Rect2(L,foot,92,92)
    draw_style_box(flat(Color(1,1,1,.17 if press_of(back) else .09),18),back)
    draw_polyline(PackedVector2Array([back.get_center()+Vector2(12,-20),back.get_center()+Vector2(-12,0),back.get_center()+Vector2(12,20)]),PAPER,7.,true)
    buttons.append([back,"back"])
    var side_box=Rect2(L+104,foot,176,92)
    var main_box=Rect2(L+292,foot,R-L-292,92)
    if story and story.cleared>=31 and ready:quiet_button(side_box,"Xong" if tuning_open else "Tinh chỉnh","shop_drawer",21,Color("ffd88e") if tuning_open else PAPER)
    else:main_box=Rect2(L+104,foot,R-L-104,92)
    if not ready:
        if story:bold("Thử trên biển",solid_button(main_box,"gold","shop_test"),main_box.size.x-40,29,Color("4a2505"))
    elif fresh:
        var twin=story and port.gun_at(idx^1)!=gun
        bold("Lắp pháo" if active!=gun else "Lưu",solid_button(main_box,"gold","shop_mount")-Vector2(0,1),main_box.size.x-40,32,Color("4a2505"))
        if twin and active!=gun:quiet_button(Rect2(L,B-560,170,64),"Cả hai mạn","shop_pair",20)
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
            paint_art("scroll",main_box.position+Vector2(52,46),60)
            bold("%d / %d"%[port.prints[gun],Kit.COST[rank]],main_box.position+Vector2(94,33),240,26,PAPER,Color(0,0,0,0),-1)
            fit("Thiếu %d để lên %s"%[Kit.COST[rank]-port.prints[gun],Kit.QUALITY[rank+1]],main_box.position+Vector2(94,64),main_box.size.x-104,19,Color("b9d0d0"),-1)

# --- unique weapons ---------------------------------------------------------
var unique_pick=-1
func armory(port):
    buttons.clear()
    draw_rect(Rect2(Vector2(0,-60),bounds+Vector2(0,120)),Color("021019f4"))
    var y=c.y-520.
    var x=c.x-292.
    compass_frame(Rect2(x-46,y,676,1050))
    ribbon(Vector2(c.x,y+38),440,"Vũ khí độc nhất",30)
    var active=port.kits[port.hull][2] if focus_slot==2 else port.extra[port.hull][7]
    var elsewhere=port.kits[port.hull][2] if focus_slot==10 else port.extra[port.hull][7]
    if unique_pick<0:unique_pick=maxi(0,active)
    for i in (15 if port.coral else 2):
        var box=Rect2(x+(i%4)*147,y+78+int(i/4)*162,141,154)
        var mid=box.get_center()
        var open=port.available(focus_slot,i)
        var on=i==unique_pick
        draw_set_transform(mid,0.,Vector2.ONE*(1.05 if on else (.95 if press_of(box) else 1.)))
        bevel(Rect2(-box.size*.5,box.size),10,(Color("28606f") if on else Color("123848")) if open else Color("1b2a31"),(OCHRE if on else Color("67c9c0")) if open else Color("5d6f76"),3. if on else 2.)
        if open:draw_texture_rect(tex("glow"),Rect2(-64,-76,128,128),false,Color("5fe0cf",.30))
        paint_art("unique"+str(i),Vector2(0,-16),108,Color.WHITE if open else Color(.22,.28,.32))
        if not open:paint_art("lock",Vector2(0,-12),50)
        var label=("Đang lắp" if i==active else Kit.UNIQUE[i]) if open else ("Ải %02d"%Kit.UNLOCK[i] if Kit.UNLOCK[i]>0 else "Chiến tích")
        var word=loc(label).split(" ")
        if word.size()>2:
            fit(" ".join(word.slice(0,int(ceil(word.size()/2.)))),Vector2(0,43),130,17,PAPER if open else ICE)
            fit(" ".join(word.slice(int(ceil(word.size()/2.)))),Vector2(0,62),130,17,PAPER if open else ICE)
        else:fit(label,Vector2(0,53),130,18,Color("ffd88e") if i==active else (PAPER if open else ICE))
        draw_set_transform(Vector2.ZERO)
        buttons.append([box,"shop_unique"+str(i)])
    var show_id=unique_pick
    var row=y+744.
    divider(Vector2(c.x,row-14),540)
    paint_art("unique"+str(show_id),Vector2(x+70,row+66),136,Color.WHITE if port.available(focus_slot,show_id) else Color(.4,.45,.5))
    bold(Kit.UNIQUE[show_id],Vector2(x+152,row+30),430,28,Color("ffe3a8"),Color(0,0,0,0),-1)
    fit(Kit.DESC[show_id],Vector2(x+152,row+72),430,21,PAPER,-1)
    var why="Sẵn sàng" if port.available(focus_slot,show_id) else ("Nhận khi qua ải %02d"%Kit.UNLOCK[show_id] if Kit.UNLOCK[show_id]>0 else "Mở trong Sổ chiến tích")
    if show_id==active:why="Đang lắp"
    elif show_id==elsewhere:why="Đang dùng ở ô còn lại"
    fit(why,Vector2(x+152,row+106),430,19,Color("ffd88e"),-1)
    button_box(Rect2(x,row+164,176,90),"Về kho" if from_yard else "Về cảng","back",false,23)
    var box=Rect2(x+184,row+164,400,90)
    if port.available(focus_slot,show_id) and show_id not in [active,elsewhere]:button_box(box,"Lắp lên tàu","equip"+str(show_id),true,28)
    else:quiet(box,why,21)

# --- shipyard ---------------------------------------------------------------
func fleet(port):
    var lens=g.studio
    var h=lens.display
    var tier=port.tiers[h]
    var compare=lens.preview_tier
    var next_tier=compare if compare else mini(5,tier+1)
    var x=c.x-302.
    var y=bounds.y-648.
    var own=port.owned(h)
    var cost=port.price(h)
    var open_tier=own and next_tier==tier+1 and tier<port.tier_cap()
    for sign_x in [-1,1]:
        var point=Vector2(c.x+sign_x*300,(y+106)*.5)
        var box=Rect2(point-Vector2.ONE*46,Vector2.ONE*92)
        nine("disc",box.grow(2 if not press_of(box) else -3))
        bold("‹" if sign_x<0 else "›",point-Vector2(0,5),60,46,Color("ffe3a8"))
        buttons.append([box,"shop_previous" if sign_x<0 else "shop_next"])
    button_box(Rect2(x,y-112,214,78),"Thử lái","shop_test",false,23)
    button_box(Rect2(x+362,y-112,242,78),"Đội tàu  %d/20"%(h+1),"shop_roster",false,22)
    compass_frame(Rect2(x-43,y-6,690,700))
    ribbon(Vector2(c.x,y+4),400,Kit.HULLS[h],33)
    fit(Kit.TRAITS[h],Vector2(c.x,y+66),590,21,Color("ffd88e"))
    # Five berths on one rope. Each names what it adds.
    var from=Vector2(x+52,y+122)
    draw_line(from,from+Vector2(500,0),Color("0b0603"),13.,true)
    draw_line(from,from+Vector2(500,0),Color("7d5528"),8.,true)
    draw_line(from,from+Vector2(125.*(tier-1),0),Color("f0bd62"),8.,true)
    for i in 5:
        var at=from+Vector2(125*i,0)
        var here=i+1==(compare if compare else tier)
        var have=i<tier
        var box=Rect2(at-Vector2(52,42),Vector2(104,106))
        nine("disc",Rect2(at-Vector2.ONE*(43 if here else 35),Vector2.ONE*(86 if here else 70)),Color.WHITE if have or here else Color(.55,.6,.65))
        if here:ring(at,38,MINT if compare else Color("ffe3a8"),3.)
        bold(Kit.ROMAN[i],at-Vector2(0,1),60,25 if here else 21,Color("ffe3a8") if have else Color("a9bfbd"))
        var gain="Gốc"
        if i:
            var guns=2*(Kit.pairs(h,i+1)-Kit.pairs(h,i))
            var more=Kit.slot_count(h,i+1)-Kit.slot_count(h,i)
            gain="+%d pháo"%guns if guns else ("+%d ô"%more if more else "+Máu")
        text_at(gain,at+Vector2(0,54),18,LEAF.lightened(.2) if i==tier else ICE)
        buttons.append([box,"shop_tier"+str(i+1)])
    var old=[port.health(h,tier),100+port.speed_bonus(h,tier),Kit.slot_count(h,tier)]
    var now=[port.health(h,next_tier),100+port.speed_bonus(h,next_tier),Kit.slot_count(h,next_tier)]
    stat_bar(Vector2(x+4,y+226),596,"Thân tàu",old[0],now[0],port.health(h,5))
    stat_bar(Vector2(x+4,y+264),596,"Tốc độ",old[1],now[1],140.,"%")
    stat_bar(Vector2(x+4,y+302),596,"Ô lắp",old[2],now[2],10.)
    var fitting=["Dáng nguyên bản","Đai giáp đồng","Thêu buồm và cờ đuôi","Đèn lái và giáp mũi","Vương miện và cờ chiến"][next_tier-1]
    fit("Bậc "+Kit.ROMAN[next_tier-1]+"  ·  "+fitting+"  ·  %.0f m"%Kit.meters(h,next_tier),Vector2(c.x,y+342),590,20,PAPER)
    var box=Rect2(x+196,y+368,408,96)
    if tier<5 or compare:button_box(Rect2(x,y+368,188,96),"Hiện tại" if compare else "Xem bậc "+Kit.ROMAN[next_tier-1],"shop_inspect",false,22)
    if open_tier:
        var rich=port.gold>=cost
        if rich:leaf_button(box,"","shop_upgrade")
        else:button_box(box,"","shop_upgrade")
        var shift=Vector2(0,2 if press_of(box) else -2)
        bold("Nâng bậc "+Kit.ROMAN[next_tier-1],box.get_center()+shift-Vector2(0,17),370,29,Color.WHITE,Color("173c12") if rich else Color("160b05"))
        paint_art("coin",box.get_center()+shift+Vector2(-54,23),38)
        bold(coins_text(cost),box.get_center()+shift+Vector2(-28,22),120,23,Color.WHITE if rich else Color("ff9b86"),Color("173c12") if rich else Color("160b05"),-1)
        if port.tiers.max()>tier:text_at("−50%",box.get_center()+shift+Vector2(92,22),20,Color("ffe08a"))
    else:
        var why=port.requirement(h) if not own else ("Bậc tối đa" if tier==5 else "Bậc %s mở sau ải %d"%[Kit.ROMAN[tier],20*tier])
        if compare and own and compare!=tier+1:why="Đang ở bậc "+Kit.ROMAN[tier-1]
        quiet(box if tier<5 or compare else Rect2(x,y+368,604,96),why,22)
    button_box(Rect2(x,y+476,188,90),"Về cảng","back",false,23)
    if not own:button_box(Rect2(x+196,y+476,408,90),"Cách mở tàu","shop_records",false,24)
    elif port.hull==h:quiet(Rect2(x+196,y+476,408,90),"Đang dùng",24)
    else:button_box(Rect2(x+196,y+476,408,90),"Chọn tàu","shop_choose",true,28)

# --- market -----------------------------------------------------------------
func price_tag(p,art,amount,ok=true):
    nine("pill",Rect2(p-Vector2(50,20),Vector2(100,40)))
    paint_art(art,p-Vector2(26,0),32)
    bold(str(amount),p+Vector2(12,-1),52,19,PAPER if ok else Color("ff9b86"))

func depot(port):
    var story=port.coral
    header("KHO BÁU","ĐỔI LẤY SỨC MẠNH VÀ VẺ NGOÀI",port)
    var x=c.x-302.
    var y=bounds.y-616.
    compass_frame(Rect2(x-43,y-6,690,618))
    for i in 5:
        var box=Rect2(x+i*122+3,y+36,110,186)
        var mid=box.get_center()
        var gun=i-1
        var open=i==0 or port.available(0,gun)
        draw_set_transform(mid,0.,Vector2.ONE*(.95 if press_of(box) else 1.))
        bevel(Rect2(-box.size*.5,box.size),10,Color("4a3417") if i==0 else (Color("123848") if open else Color("1b2a31")),Color("f0bd62") if i==0 else (Color("74a9b8") if open else Color("5d6f76")),2.5)
        draw_texture_rect(tex("glow"),Rect2(-58,-92,116,116),false,Color(Color("ffc650") if i==0 else Color("8fd6ff"),.35 if open else 0.))
        if i==0:
            paint_art("chest1",Vector2(0,-36),112)
            bold("+120",Vector2(0,30),108,24,Color("ffd76a"),Color("0a0f14"))
        else:
            paint_art("scroll",Vector2(-10,-42),98,Color.WHITE if open else Color(.35,.4,.45))
            paint_art("gun"+str(gun),Vector2(12,-24),84,Color.WHITE if open else Color(.25,.3,.35))
            bold("+5" if open else "Ải %d"%[0,1,11,21][gun],Vector2(0,30),108,24,PAPER,Color("0a0f14"))
        if open:price_tag(Vector2(0,68),"gem",3 if i==0 else 2,story.diamonds>=(3 if i==0 else 2))
        else:paint_art("lock",Vector2(0,-34),58)
        draw_set_transform(Vector2.ZERO)
        if i and open and can_raise(gun):up_mark(Vector2(box.end.x-12,box.position.y+10),.9)
        buttons.append([box,"shop_gold" if i==0 else "shop_print"+str(gun)])
    divider(Vector2(c.x,y+246),520)
    if sail_pick<0:sail_pick=port.skin
    for k in 5:
        var id=[0,2,3,1,4][k]
        var box=Rect2(x+k*122+3,y+266,110,164)
        var mid=box.get_center()
        var on=id==sail_pick
        var own=sail_owned(id)
        draw_set_transform(mid,0.,Vector2.ONE*popped("s"+str(id))*(1.04 if on else 1.))
        bevel(Rect2(-box.size*.5,box.size),10,Color("28606f") if on else Color("123848"),OCHRE if on else Color("5b7a84"),3. if on else 1.5)
        paint_art("sail1",Vector2(4,-30),104,SAILCOL[id].lightened(.12) if id else Color.WHITE)
        var word=loc(SAILS[id]).split(" ")
        fit(("Gốc" if id==0 else " ".join(word.slice(1))) if not port.english else word[0],Vector2(0,30),108,18,PAPER)
        if id==port.skin:text_at("Đang dùng",Vector2(0,58),17,Color("ffd88e"))
        elif own:text_at("Đã có",Vector2(0,58),17,LEAF.lightened(.2))
        elif id==2:price_tag(Vector2(0,56),"coin",750,port.gold>=750)
        elif id==3:price_tag(Vector2(0,56),"gem",10,story.diamonds>=10)
        else:paint_art("lock",Vector2(0,54),38)
        draw_set_transform(Vector2.ZERO)
        buttons.append([box,"shop_cloth"+str(id)])
    var own=sail_owned(sail_pick)
    var note="Chạm một cánh buồm để xem thử trên tàu"
    if not own and sail_pick in [1,4]:note="Vượt tầng 5 Biển Vô Tận" if sail_pick==1 else "Cần 12 vé mùa"
    fit(note,Vector2(c.x,y+456),590,20,ICE)
    button_box(Rect2(x,y+482,188,92),"Về cảng","back",false,23)
    var act=Rect2(x+196,y+482,408,92)
    if sail_pick==port.skin:quiet(act,"Đang dùng",24)
    elif own:button_box(act,"Kéo buồm này lên","shop_hoist",true,26)
    elif sail_pick in [1,4]:quiet(act,"Chưa mở",24)
    else:
        leaf_button(act,"","shop_hoist")
        var at=act.get_center()+Vector2(0,2 if press_of(act) else -2)
        bold("Mua",at-Vector2(64,1),150,30,Color.WHITE,Color("173c12"))
        paint_art("coin" if sail_pick==2 else "gem",at+Vector2(24,0),46)
        bold("750" if sail_pick==2 else "10",at+Vector2(54,-1),110,28,Color.WHITE,Color("173c12"),-1)

# --- spoils -----------------------------------------------------------------
func spoil_art(text):
    for i in Kit.HULLS.size():
        if text==Kit.HULLS[i]:return ["hull",i]
    for i in Kit.UNIQUE.size():
        if text.begins_with(Kit.UNIQUE[i]):return ["unique"+str(i),0]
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

# The sea itself is the result screen: the ship under fireworks, or going down.
func report_panel(done):
    if not done or r.kind=="demo" or not g.dock.coral:
        super.report_panel(done)
        return
    var t=g.ending if not g.test else maxf(g.ending,3.)
    var x=c.x-274.
    var y=bounds.y-730.
    if r.won:
        draw_texture_rect(tex("glow"),Rect2(c.x-560,-420,1120,1120),false,Color(1.,.72,.28,.42*smoothstep(0.,1.,t)))
        fireworks(t)
    else:shade_on(self,Rect2(0,0,bounds.x,bounds.y*.6),Color(.01,.05,.09,.80*smoothstep(0.,1.5,t)),false)
    var drop=1.+1.4*pow(1.-clampf(t/.34,0.,1.),2.)
    draw_set_transform(Vector2(c.x,150),0.,Vector2.ONE*drop)
    if r.won:
        draw_set_transform(Vector2(c.x,150),t*.12,Vector2.ONE*drop)
        draw_texture_rect(tex("rays"),Rect2(-330,-330,660,660),false,Color(1.,.82,.42,.34))
        draw_set_transform(Vector2(c.x,150),0.,Vector2.ONE*drop)
    bold("Khải hoàn" if r.won else "Tàu đã chìm",Vector2.ZERO,650,86 if r.won else 70,Color("ffe08a") if r.won else Color("d5e4e6"),Color("3a1a06") if r.won else Color("06171f"))
    draw_set_transform(Vector2.ZERO)
    var place="Thử thách ngày" if r.kind=="day" else ("Biển Vô Tận  ·  Tầng %d"%r.get("floor",1) if r.kind=="deep" else "Ải %02d  ·  %s"%[r.stop+1,Coral.ROUTES[r.stop][0]])
    fit(place,Vector2(c.x,222),600,24,PAPER)
    compass_frame(Rect2(0,y+262,bounds.x,bounds.y))
    var numbers=[time_label(r.time),str(r.kills),str(r.boxes),str(r.loops),str(r.salvos)]
    var names=["Thời gian","Tàu hạ","Số kiện","Khép vòng","Bão pháo"]
    for i in 5:
        var at=Vector2(c.x+(i-2)*130.,y+294)
        var u=clampf((t-.25-.09*i)/.25,0.,1.)
        if u<=0.:continue
        bold(numbers[i],at+Vector2(0,18*(1.-u)),124,31,Color(PAPER,u))
        text_at(names[i],at+Vector2(0,33),18,Color(ICE,u),0,0)
    campaign_result(x,y)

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
            draw_polygon(PackedVector2Array([tail,head+dir.orthogonal().normalized()*4.4*(1.-v*.6),head-dir.orthogonal().normalized()*4.4*(1.-v*.6)]),PackedColorArray([Color(warm,0.),Color(warm,fade),Color(warm,fade)]))
            var spark=(7.4-3.6*v)*(1. if k%4 else 1.+.7*sin(t*37.+k))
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
    var ink=Color(.01,.02,.04,.86*show)
    draw_rect(Rect2(0,0,bounds.x,46*show),Color(.01,.02,.04,show))
    draw_polygon(PackedVector2Array([Vector2(0,mid-92),Vector2(bounds.x,mid-136),Vector2(bounds.x,mid+104),Vector2(0,mid+136)]),PackedColorArray([ink,ink,ink,ink]))
    var slide=(1.-show)*420.
    draw_line(Vector2(-slide,mid-92),Vector2(bounds.x-slide,mid-136),Color(RED,show),5.,true)
    draw_line(Vector2(slide,mid+136),Vector2(bounds.x+slide,mid+104),Color(RED,show),5.,true)
    draw_texture_rect(tex("glow"),Rect2(bounds.x-390+slide,mid-210,400,400),false,Color(RED,.55*show))
    fleet_icon(20+int(r.zone),Vector2(bounds.x-178+slide,mid-18),330,Color(1,1,1,show))
    var title=loc(Coral.BOOK.BOSSES[r.zone])
    var words=title.split(" ")
    var cut=int(ceil(words.size()/2.))
    text_at("TRÙM HẢI VỰC %02d"%(r.zone+1),Vector2(38-slide,mid-68),20,Color(OCHRE,show),-1)
    if words.size()>2:
        bold(" ".join(words.slice(0,cut)),Vector2(36-slide,mid-14),400,54,Color(PAPER,show),Color(.2,0,0,show),-1)
        bold(" ".join(words.slice(cut)),Vector2(36-slide,mid+46),400,54,Color(PAPER,show),Color(.2,0,0,show),-1)
    else:bold(title,Vector2(36-slide,mid+14),400,60,Color(PAPER,show),Color(.2,0,0,show),-1)
    if g.dock.coral:fit("Điểm yếu: "+"  ·  ".join(Coral.PARTS[r.zone]),Vector2(38-slide,mid+94),360,20,Color(ICE,show),-1)

func campaign_result(x,y):
    var story=g.dock.coral
    var plans=r.blue.reduce(func(a,b):return a+b,0)
    paint_art("coin",Vector2(c.x-150,y+390),48)
    bold("+"+coins_text(int(r.paid*(1. if g.test else smoothstep(.6,1.5,g.ending)))),Vector2(c.x-118,y+389),130,27,Color("ffd76a"),Color(0,0,0,0),-1)
    paint_art("scroll",Vector2(c.x+54,y+390),50)
    bold("+%d"%plans,Vector2(c.x+88,y+389),110,27,PAPER,Color(0,0,0,0),-1)
    var gifts=[]
    for gift in r.gifts:
        for part in str(gift).split("  ·  "):
            for piece in part.split(" và ") if "kim cương" in part else [part]:
                if piece.strip_edges() and piece.strip_edges() not in gifts:gifts.append(piece.strip_edges())
    if gifts:
        var n=mini(5,gifts.size())
        var w=minf(150.,560./n)
        for i in n:
            var box=Rect2(c.x+(i-n*.5)*w+3,y+420,w-6,104)
            var art=spoil_art(gifts[i])
            bevel(box,9,Color("4a3417"),Color("f0bd62"),2.5)
            draw_texture_rect(tex("glow"),Rect2(box.get_center()-Vector2(56,64),Vector2(112,112)),false,Color("ffc65066"))
            if art[0]=="hull":fleet_icon(art[1],box.get_center()-Vector2(0,14),112,Color.WHITE)
            else:paint_art(art[0],box.get_center()-Vector2(0,20),72)
            var word=loc(gifts[i]).split(" ")
            if word.size()>2:
                var cut=int(ceil(word.size()/2.))
                fit(" ".join(word.slice(0,cut)),box.get_center()+Vector2(0,22),w-18,17,PAPER)
                fit(" ".join(word.slice(cut)),box.get_center()+Vector2(0,40),w-18,17,PAPER)
            else:fit(" ".join(word),box.get_center()+Vector2(0,35),w-18,18,PAPER)
    else:
        var closest=-1
        var help="Giữ bản vẽ và nửa vàng" if not r.won else "Xem chiến tích và trang bị mới ở cảng"
        if r.kind=="story" and not r.won and story.losses>=2:help=story.tip(r.stop)
        else:
            for i in 4:
                if not g.dock.available(0,i) or g.dock.grade[i]>=g.dock.grade_cap():continue
                var gap=maxi(0,Kit.COST[g.dock.grade[i]]-g.dock.prints[i])
                if closest<0 or gap<Kit.COST[g.dock.grade[closest]]-g.dock.prints[closest]:closest=i
        fit(help,Vector2(c.x,y+440),556,21,ICE)
        if closest>=0:
            paint_art("gun"+str(closest),Vector2(c.x-216,y+488),76)
            meter(Rect2(c.x-168,y+475,380,28),g.dock.prints[closest],Kit.COST[g.dock.grade[closest]],LEAF if can_raise(closest) else TIERCOL[g.dock.grade[closest]+1])
            bold("%d / %d"%[g.dock.prints[closest],Kit.COST[g.dock.grade[closest]]],Vector2(c.x+22,y+488),300,20,PAPER,Color("0a0f14"))
    var advance=r.won and r.stop<79 and r.kind=="story"
    if r.contract>=0 and not g.dock.cycle.allowed(r.contract):text_at("Đã nhận thưởng",Vector2(x+131,y+592),21,OCHRE)
    else:button_box(Rect2(x,y+542,263,86),"Chơi lại","again",not advance,24)
    button_box(Rect2(x+274,y+542,274,86),"Chuẩn bị ải %d"%(r.stop+2) if advance else "Về cảng","continue" if advance else "home",advance,23)
    if advance:
        text_at("Về cảng",Vector2(c.x,y+660),21,OCHRE)
        buttons.append([Rect2(x+130,y+634,288,57),"home"])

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
