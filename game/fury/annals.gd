extends "res://fury/quay.gd"
# The long-term pages: achievements, the collection book and the pages of its stories, and the small toast.
# The data is in goals.gd and lore.gd. This file only draws it and listens.
const Goals=preload("res://fury/goals.gd")
const MEDAL=[Color("45616b"),Color("d08a52"),Color("cfdbe2"),Color("ffc94f")]
const LADDERS=["daily","deep"]
var leaf_id=0        # the open section of the collection
var tale_id=0        # the open page, as a place in PAGES
var order=[]         # achievements as sorted when the page was opened
var look_at=-9.
var toasts=[]
var toast_at=-9.

# --- a list that follows the finger ----------------------------------------------
var roll=0.
var slide_to=0.      # how far the list can go
var slide_speed=0.
var slide_id=-1
var slide_from=Vector2.ZERO
var slide_was=0.
var slide_moved=false
var window=Rect2()

func sliding_page():return g and g.mode=="home" and sheet in ["goals","album"] and not stage.busy()

func rest():
    roll=0.
    slide_speed=0.
    slide_id=-1

func contact(idx,p,pressed):
    if sliding_page():
        if pressed and slide_id<0 and window.has_point(p):
            slide_id=idx
            slide_from=p
            slide_was=roll
            slide_moved=false
            # A finger on a running list stops it and presses nothing.
            if absf(slide_speed)>60.:
                slide_speed=0.
                slide_moved=true
                return
        elif not pressed and idx==slide_id:
            slide_id=-1
            if slide_moved:
                if held_id==idx:held_id=-1
                queue_redraw()
                return
    super.contact(idx,p,pressed)

func motion(idx,p):
    if idx==slide_id and sliding_page():
        if absf(p.y-slide_from.y)>12.:
            slide_moved=true
            if held_id==idx:held_id=-1
        if slide_moved:
            var to=clampf(slide_was+slide_from.y-p.y,0.,slide_to)
            slide_speed=lerpf(slide_speed,(to-roll)*60.,.4)
            roll=to
        queue_redraw()
        return
    super.motion(idx,p)

func tick(dt):
    super.tick(dt)
    if slide_id<0 and absf(slide_speed)>8.:
        roll=clampf(roll+slide_speed*dt,0.,slide_to)
        slide_speed*=exp(-dt*4.5)
    elif slide_id>=0:slide_speed*=exp(-dt*9.)
    if absf(g.clock-look_at)<.5 or not g.dock.coral:return
    look_at=g.clock
    deeds_ready=g.dock.goals.waiting(g.dock)
    # Ships bought, guns raised and gifts taken in port count at once.
    herald(g.dock.goals.news(g.dock))
    look_at_trims()

func reset_touch():
    super.reset_touch()
    slide_id=-1

# A shelf nothing shines through, because the list passes under its head and its foot.
func slab(y):
    shelf(y)

const PAD=12.        # room above the first row and below the last
func open_window(y):
    window=Rect2(col_l()-8,y+184,col_r()-col_l()+16,base()-136-y-184)
    slab(y)

func close_window(y):
    deck_part(Rect2(0,y+44,bounds.x,window.position.y-y-44))
    deck_part(Rect2(0,window.end.y,bounds.x,bounds.y-window.end.y+80))
    shade_on(self,Rect2(0,window.position.y,bounds.x,16),DECK_INK,false)
    shade_on(self,Rect2(0,window.end.y-26,bounds.x,26),DECK_INK,true)
    roll=minf(roll,slide_to)
    if slide_to>4.:
        var full=window.size.y
        var long=maxf(60.,full*full/(full+slide_to))
        draw_rect(Rect2(col_r()+10,window.position.y+(full-long)*roll/slide_to,6,long),Color("c9924a"))

# Draws one row of the list. Words on a row cut by the edge are not shown to the layout audit, its keys are not live.
func in_window(box,painter):
    if box.end.y<window.position.y-8. or box.position.y>window.end.y+8.:return
    var whole=box.position.y>=window.position.y-1. and box.end.y<=window.end.y+1.
    var kept=ledger
    var keys=buttons.size()
    if not whole:ledger=null
    painter.call()
    ledger=kept
    if not whole:buttons.resize(keys)

# --- pictures ---------------------------------------------------------------------
func framed(name_of,box,tint=Color.WHITE,anchor=.4,rim=Color("5b4026")):
    # A wooden frame with brass corners; thin pictures in a grid get a plain one.
    if box.size.x<200.:
        draw_rect(box.grow(4),Color(.05,.03,.02,.9))
        draw_rect(box.grow(3),rim)
        fill_with(self,painting(name_of),box,tint,anchor)
        for q in [box.position,Vector2(box.end.x,box.position.y),box.end,Vector2(box.position.x,box.end.y)]:stamp("nail",q,15,Color.WHITE if tint==Color.WHITE else Color(.5,.5,.52))
        return
    fill_with(self,painting(name_of),box,tint,anchor)
    tile_of("port",box.grow(5),Color.WHITE if tint.v>.5 else Color(.45,.45,.48),22.)

func picture(art,p,side,known=true):
    var part=art.split("+")
    var main=part[0]
    var tint=Color.WHITE if known else Color(.13,.22,.27)
    if main.begins_with("hull"):
        var bit=main.trim_prefix("hull").split(".")
        draw_texture_rect(tex("glow"),Rect2(p-Vector2(side*.8,side*.16),Vector2(side*1.6,side*.62)),false,Color(.25,.82,.88,.42 if known else .12))
        fleet_icon(int(bit[0]),p,side*1.62,tint,int(bit[1]) if bit.size()>1 else 3)
    elif main.begins_with("boss") or main.begins_with("sea") or main.begins_with("fort"):
        framed(main,Rect2(p-Vector2(side*.60,side*.5),Vector2(side*1.2,side)),(Color(.55,.62,.68) if part.size()>1 else Color.WHITE) if known else Color(.16,.24,.29),.35 if main.begins_with("boss") else .5)
    elif main.begins_with("foe"):draw_texture_rect_region(preload("res://art/fury_foes_big.png"),Rect2(p-Vector2.ONE*side*.5,Vector2.ONE*side),Rect2(int(main.trim_prefix("foe"))*256,0,256,256),tint)
    elif painting(main):draw_texture_rect(painting(main),Rect2(p-Vector2.ONE*side*.5,Vector2.ONE*side),false,tint)
    else:paint_art(main,p,side,tint)
    if part.size()<2 or not known:return
    # On a sea the small picture is the subject. On a ship it is a badge.
    var at=p if main.begins_with("sea") else p+Vector2(side*.52,side*.26)
    var wide=side*(.74 if main.begins_with("sea") else .42)
    if painting(part[1]):draw_texture_rect(painting(part[1]),Rect2(at-Vector2.ONE*wide*.5,Vector2.ONE*wide),false)
    elif part[1].begins_with("foe"):picture(part[1],at,wide)
    else:paint_art(part[1],at,wide)

# A medal for an achievement: the metal tells how many of its steps are done.
func medallion(p,r,art,metal):
    var col=MEDAL[metal]
    draw_circle(p+Vector2(0,2),r,Color(0,0,0,.35),true,-1,true)
    draw_circle(p,r,col.darkened(.35),true,-1,true)
    draw_circle(p,r*.93,col,true,-1,true)
    draw_circle(p,r*.80,Color("0c2f3b") if metal else Color("0b222b"),true,-1,true)
    draw_arc(p,r*.865,PI*1.05,PI*1.75,24,Color(1,1,1,.55 if metal else .15),r*.07,true)
    var side=r*(1.30 if not art.begins_with("hull") else 1.18)
    if art.begins_with("medal"):side=r*1.66
    picture(art,p,side)
    if not metal:draw_circle(p,r*.80,Color(.03,.12,.16,.45),true,-1,true)

func metal_of(n,d):return 0 if n==0 else 3-(d[5].size()-n)

# --- achievements -------------------------------------------------------------------
func short_count(n):
    return "%dK"%int(n/1000) if n>=10000 else coins_text(n)

func deed_words(d,n):
    var line=loc(d[3])
    return line%(Kit.ROMAN[clampi(n,1,5)-1] if d[4]=="tier" else coins_text(n)) if "%s" in line else line

# What can be claimed first, then what is closest, then what is done.
func sort_deeds(port):
    var book=port.goals
    var rank={}
    order=range(Goals.DEEDS.size())
    for i in order:
        var d=Goals.DEEDS[i]
        var n=book.reached(port,d)
        var share=0. if n==d[5].size() else minf(1.,float(book.value(port,d[4]))/d[5][n])
        rank[i]=3. if book.ready(port,d) else (-1. if n==d[5].size() else share)
    order.sort_custom(func(a,b):return rank[a]>rank[b] if rank[a]!=rank[b] else a<b)

func goals_page(port):
    buttons.clear()
    var L=col_l()
    var R=col_r()
    var B=base()
    var y=B-900.
    var book=port.goals
    if order.is_empty():sort_deeds(port)
    purse(port)
    open_window(y)
    var step=116.
    slide_to=maxf(0.,order.size()*step+PAD*2-10.-window.size.y)
    for k in order.size():
        var box=Rect2(L,window.position.y+PAD+k*step-roll,R-L,106)
        in_window(box,deed_row.bind(port,order[k],box))
    close_window(y)
    var total=book.done(port)
    heading("Sổ chiến tích","",y,"%d / %d"%[total,Goals.DEEDS.size()])
    tabs(["Thành tựu","Chiến công","Tàu thưởng","Trùm biển"],BOOK_KEYS,0,y+82)
    var foot=B-122.
    chevron(Rect2(L,foot,92,92))
    var keys=[["Sổ sưu tầm","shop_album"]]
    if g.league.has_badges():keys.append(["Play Games","shop_medals"])
    var many=Goals.DEEDS.filter(func(d):return book.ready(port,d)).size()>1
    if many:keys.append(["Nhận hết","shop_allclaim"])
    var w=(R-L-104.-10.*(keys.size()-1))/keys.size()
    for i in keys.size():
        var box=Rect2(L+104+i*(w+10),foot,w,92)
        if keys[i][1]=="shop_allclaim":bold(keys[i][0],solid_button(box,"green",keys[i][1]),w-24,24,Color.WHITE,Color("173c12"))
        else:quiet_button(box,keys[i][0],keys[i][1],22,Color("ffd76a") if i==0 else PAPER)

func deed_row(port,i,box):
    var d=Goals.DEEDS[i]
    var book=port.goals
    var have=book.value(port,d[4])
    var n=book.reached(port,d)
    var last=d[5].size()
    var got=book.paid.get(d[0],0)
    var hot=n>got
    var full=n==last and not hot
    # The step on show: the last one reached while there is something to collect, else the one being worked on.
    var at=n-1 if hot else mini(n,last-1)
    board(box,(.06 if not full else .035)*6.,hot)
    medallion(box.position+Vector2(56,53),45,d[1],metal_of(n,d))
    var x=box.position.x+114
    bold(d[2],Vector2(x,box.position.y+27),350,24,Color("ffd88e") if n else PAPER,Color(0,0,0,0),-1)
    fit(deed_words(d,d[5][at]),Vector2(x,box.position.y+59),350,19,Color("d6c8ab"),-1)
    var bar=Rect2(x,box.position.y+86,350,7)
    var part=clampf(float(have)/d[5][at],0.,1.)
    groove(bar,part,Color("ffd27a") if full else (LEAF if hot else Color("7fd4ff")))
    var act=Rect2(box.end.x-158,box.position.y+9,148,88)
    var prize=d[6][at]
    if hot:
        prize=0
        for k in range(got,n):prize+=d[6][k] if d[6][k] is int else 0
        var mid=solid_button(act,"green","shop_claim%d"%i)
        if prize:
            paint_art("gem",mid-Vector2(36,0),42)
            bold("+%d"%prize,mid+Vector2(-8,0),74,28,Color.WHITE,Color("173c12"),-1)
        else:paint_art("unique5",mid,66)
    elif full:
        tick_mark(act.get_center()-Vector2(0,13))
        text_at("Đã xong",act.get_center()+Vector2(0,24),18,Color("b3a283"),0,0)
    else:
        bold("%s / %s"%[short_count(mini(have,d[5][at])),short_count(d[5][at])],act.get_center()-Vector2(0,17),150,21,PAPER)
        if prize is int:
            paint_art("gem",act.get_center()+Vector2(-18,20),27)
            bold("+%d"%prize,act.get_center()+Vector2(0,20),60,20,Color("d6c8ab"),Color(0,0,0,0),-1)
        else:paint_art("unique5",act.get_center()+Vector2(0,20),38)

func claim_deeds(list):
    var port=g.dock
    var gems=0
    var sail=false
    for i in list:
        var prize=port.goals.claim(port,Goals.DEEDS[i][0])
        gems+=prize.gems
        sail=sail or prize.sail
    if gems==0 and not sail:return
    look_at=-9.
    g.persist()
    sound("gem")
    if sail:stage.play("item",{"art":"unique5","name":"Buồm Hắc Kỳ","title":"THÀNH TỰU","note":"Treo buồm trong Kho báu","col":Color("ffc650")})
    else:feedback("+%d kim cương"%gems)

# --- the collection ------------------------------------------------------------------
const CELL=Vector2(162,152)
func album_page(port):
    buttons.clear()
    var L=col_l()
    var R=col_r()
    var B=base()
    var y=B-900.
    var Lore=Goals.lore()
    purse(port)
    open_window(y)
    var list=range(Lore.PAGES.size()).filter(func(i):return Lore.PAGES[i][0]==leaf_id)
    slide_to=maxf(0.,ceili(list.size()/4.)*CELL.y+PAD*2-window.size.y)
    for k in list.size():
        var box=Rect2(Vector2(L+(k%4)*CELL.x,window.position.y+PAD+int(k/4)*CELL.y-roll),CELL)
        in_window(box,album_cell.bind(port,list[k],box))
    close_window(y)
    heading("Sổ sưu tầm","",y,"%d / %d"%[port.goals.opened(port),Lore.PAGES.size()])
    var w=(R-L)/Lore.SECTIONS.size()
    for i in Lore.SECTIONS.size():
        var box=Rect2(L+w*i,y+82,w,88)
        var on=i==leaf_id
        if on:slip_for(box.grow_individual(1,-4,1,-4),Lore.SECTIONS[i])
        bold(Lore.SECTIONS[i],box.get_center()-Vector2(0,13),w-20,20,tab_ink(on))
        text_at("%d/%d"%[port.goals.opened(port,i),Lore.PAGES.filter(func(p):return p[0]==i).size()],box.get_center()+Vector2(0,17),18,QUILL_SOFT if on else Color("b8a98c"),0,0)
        buttons.append([box,"shop_leaf%d"%i])
    chevron(Rect2(L,B-122.,92,92))

func album_cell(port,i,box):
    var entry=Goals.lore().PAGES[i]
    var known=port.goals.opens(port,entry[1])
    if press_of(box):board(box.grow(-3),(.08)*6.)
    var mid=box.get_center()-Vector2(0,20)
    picture(entry[2],mid,92,known)
    if not known:bold("?",mid,80,44,Color(.72,.84,.88,.85),Color("04141b"))
    fit(entry[3] if known else "Chưa gặp",mid+Vector2(0,69),CELL.x-12,19,PAPER if known else Color("a39272"))
    buttons.append([box,"shop_tale%d"%i])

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

func tale_page(port):
    buttons.clear()
    var L=col_l()
    var R=col_r()
    var B=base()
    var y=B-900.
    var Lore=Goals.lore()
    var entry=Lore.PAGES[tale_id]
    var art=entry[2]
    var known=port.goals.opens(port,entry[1])
    purse(port)
    slab(y)
    # The page of the ending keeps room for its key.
    var last=entry[1].begins_with("end")
    var box=Rect2(L,y-10,R-L,310 if last else 430)
    var mid=box.get_center()
    var scene="sea%d"%tale_sea(entry)
    var dim=Color(.30,.38,.43) if known else Color(.13,.19,.23)
    var number=entry[1].to_int()
    if entry[0]==2:framed("boss%d"%number,box,Color.WHITE if known else Color(.12,.18,.22),.30,Color("d1ab6c") if known else Color("5b4026"))
    elif entry[0]==5:framed(Tales.ENDINGS[number].cards[0][0] if last else (Tales.sea_page(number) if entry[1].begins_with("water") else "fort%d"%number),box,Color.WHITE if known else Color(.12,.18,.22),.35,Color("d1ab6c") if known else Color("5b4026"))
    else:
        framed(scene,box,Color(.72,.78,.82) if known and entry[0]!=3 else dim,.56,Color("d1ab6c") if known else Color("5b4026"))
        draw_texture_rect(tex("glow"),Rect2(mid-Vector2.ONE*260,Vector2.ONE*520),false,Color(1.,.84,.5,.34 if known else .06))
        if entry[0]==4:picture(art.get_slice("+",1),mid,220,known)
        else:picture(art,mid,300 if art.begins_with("hull") else 260,known)
    if not known:bold("?",mid,300,150,Color(.72,.84,.88,.9),Color("04141b"))
    var row=box.end.y+46.
    bold(entry[3] if known else "Chưa gặp",Vector2(L,row),R-L,40,PAPER,Color("04141b"),-1)
    if known:
        fit(tale_fact(entry),Vector2(L,row+44),R-L,21,Color("ffd88e"),-1)
        thread(row+74)
        story_lines(entry[5],Vector2(L,row+110),R-L,24,Color("eadfc6"),38)
        if last:bold("Xem lại đoạn kết",solid_button(Rect2(L,B-234,R-L,92),"gold","shop_ending%d"%number),R-L-40,30,Color("4a2505"))
    else:
        fit("Trang này còn trống",Vector2(L,row+44),R-L,21,Color("b3a283"),-1)
        thread(row+74)
        var hint=port.requirement(number) if entry[0]==0 else ("Qua ải %d để ghi vào sổ"%(Tales.ENDINGS[number].stop+1) if last else Lore.HINTS[entry[0]])
        story_lines(hint,Vector2(L,row+110),R-L,24,Color("d6c8ab"),38)
    var foot=B-122.
    chevron(Rect2(L,foot,92,92))
    var mates=range(Lore.PAGES.size()).filter(func(i):return Lore.PAGES[i][0]==entry[0])
    text_at("%d / %d"%[mates.find(tale_id)+1,mates.size()],Vector2(c.x,foot+46),22,Color("d6c8ab"),0,0)
    for i in 2:
        var key=Rect2(R-194+102*i,foot,92,92)
        plank_key(key,press_of(key))
        var s=1. if i else -1.
        draw_polyline(PackedVector2Array([key.get_center()+Vector2(-7*s,-15),key.get_center()+Vector2(8*s,0),key.get_center()+Vector2(-7*s,15)]),Color("ffd88e"),6.,true)
        buttons.append([key,"shop_turn%d"%i])

func tale_fact(entry):
    if entry[0]!=2:return entry[4]
    var stop=Coral.lair(entry[1].to_int())
    return "Ải %d"%(stop+1)+"  ·  "+Coral.BOOK.SEAS[int(stop/10)]

# The water behind the picture.
func tale_sea(entry):
    if entry[0]==4:return entry[2].get_slice("+",0).to_int()
    if entry[0]==1:return {"foe_ram":1,"foe_big":2,"foe_guard":2,"foe_twin":4,"foe_ambush":5,"foe_mend":6,"foe_elite":7,"foe_owl":9,"foe_chime":9,"foe_paper":10,"foe_tin":10,"foe_squid":11,"foe_kite":11}.get(entry[1],0)
    return entry[1].to_int()%12 if entry[0]==0 else 7

# --- the toast -------------------------------------------------------------------------
# Shown over the result screen and the open port, never over a fight or a page.
func herald(list):
    var looks=g.dock.goals.new_trims(g.dock)
    toasts.append_array(looks)
    if looks:unseen=g.dock.goals.unseen_trims(g.dock)
    if list.is_empty():return
    # Many at once are told in one line.
    if list.size()>3:toasts.append(list.size())
    else:toasts.append_array(list)
    order.clear()

func toast_draw():
    if toasts.is_empty():return
    var calm_water=g.mode=="home" and sheet=="" and not stage.busy() and g.clock>=msg_until
    if not (calm_water or g.mode=="result" and (g.ending>1. or g.test)):return
    if g.clock-toast_at>2.9 or toast_at>g.clock:toast_at=g.clock
    var t=g.clock-toast_at
    var show=smoothstep(0.,.25,t)*(1.-smoothstep(2.5,2.8,t))
    var news=toasts[0]
    if t>2.8:
        toasts.pop_front()
        toast_at=-9.
        return
    var y=(roof+192. if g.mode=="home" else roof+5.)-(0. if calm() else 30.*(1.-show))
    var look=news is String and news.begins_with("trim")
    var what=[news.trim_prefix("trim").get_slice("_",0).to_int(),news.get_slice("_",1).to_int()] if look else []
    var d=Goals.row(news) if news is String and not look else []
    var name_of=Trim.name_of(what[0],what[1]) if look else (d[2] if d else loc("%d thành tựu mới")%news)
    var wide=clampf(serif.get_string_size(loc(name_of),HORIZONTAL_ALIGNMENT_LEFT,-1,24).x+124.,300.,520.)
    var box=Rect2(c.x-wide*.5,y,wide,68)
    draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)
    strip_of("scroll",box.grow_individual(18,7,18,7),Color(1,1,1,show))
    if show<.6:return
    if look:trim_art(what[0],what[1],box.position+Vector2(42,34),62)
    else:medallion(box.position+Vector2(40,34),28,d[1] if d else "ic_crown",metal_of(g.dock.goals.reached(g.dock,d),d) if d else 3)
    text_at("Món trang trí mới" if look else ("Thành tựu mới" if d else "Sổ chiến tích"),box.position+Vector2(82,19),18,QUILL_SOFT,-1,0)
    bold(name_of,box.position+Vector2(82,46),wide-100,24,QUILL,Color(0,0,0,0),-1)

# A red dot on every door that leads to a cosmetic just earned, and on the piece itself until it has been on the shelf for a moment.
var unseen=[]
var shelf_at={}
func trim_dots():
    if unseen.is_empty() or sheet not in ["","depot","wear"] or stage.busy():return
    for b in buttons:
        var hot=b[1]=="shop_depot" or b[1].begins_with("shop_wear") and unseen.any(func(row):return row[0]==b[1].right(1).to_int()) \
            or sheet=="wear" and b[1].begins_with("shop_try") and unseen.any(func(row):return row[0]==wear_tab and row[1]==b[1].to_int())
        if hot:new_dot(Vector2(b[0].end.x-14 if sheet!="" else b[0].get_center().x+38.,b[0].position.y+(14 if sheet!="" else 16)))

func look_at_trims():
    unseen=g.dock.goals.unseen_trims(g.dock)
    if g.mode!="home" or sheet!="wear":
        shelf_at.clear()
        return
    for row in unseen:
        if row[0]!=wear_tab:continue
        if not shelf_at.has(row[2]):shelf_at[row[2]]=g.clock
        elif g.clock-shelf_at[row[2]]>2.5:
            g.dock.goals.told[row[2]]=2
            g.persist()

# --- Play Games -----------------------------------------------------------------------------
# The two strips that have a ladder give up their right end to it.
func side_key(key):
    var k=["shop_day","shop_deep"].find(key)
    return 136. if k>=0 and g.league.has_board(LADDERS[k]) else 0.
func voyages(port):
    super.voyages(port)
    for item in buttons.duplicate():
        var k=["shop_day","shop_deep"].find(item[1])
        if k<0 or not g.league.has_board(LADDERS[k]):continue
        var key=Rect2(item[0].end.x-132,item[0].position.y+5,124,item[0].size.y-10)
        item[0].size.x-=136
        plank_key(key,press_of(key))
        podium(key.get_center()-Vector2(0,16))
        fit("Xếp hạng",Vector2(key.get_center().x,key.end.y-22),114,18,Color("ffd88e"))
        buttons.append([key,"shop_ladder%d"%k])

func podium(p):
    for i in 3:
        var tall=[20,32,14][i]
        draw_style_box(flat(MEDAL[[2,3,1][i]],3),Rect2(p+Vector2(-29+20*i,18-tall),Vector2(18,tall)))

func report_panel(done):
    super.report_panel(done)
    if not done:return
    var k=["day","deep"].find(r.kind)
    if k>=0 and g.league.has_board(LADDERS[k]) and (g.ending>1.1 or g.test):quiet_button(Rect2(c.x-150,roof+246,300,88),"Bảng xếp hạng","shop_ladder%d"%k,22,Color("ffd76a"))

# --- routing ----------------------------------------------------------------------------------
func _draw():
    super._draw()
    if not g or not g.player or g.primer.active:return
    if g.mode=="home":
        match sheet:
            "goals":goals_page(g.dock)
            "album":album_page(g.dock)
            "tale":tale_page(g.dock)
        trim_dots()
    toast_draw()

func parent_sheet():
    return {"tale":"album","album":"goals"}.get(sheet,super.parent_sheet())

func workshop(action_id,n):
    var story=g.dock.coral
    if not story:
        super.workshop(action_id,n)
        return
    var key=action_id.rstrip("0123456789")
    match key:
        "goals":
            sheet="goals"
            order.clear()
            rest()
        "claim":claim_deeds([clampi(n,0,Goals.DEEDS.size()-1)])
        "allclaim":claim_deeds(range(Goals.DEEDS.size()))
        "album":
            sheet="album"
            rest()
        "leaf":
            leaf_id=clampi(n,0,5)
            rest()
        "tale":
            tale_id=clampi(n,0,Goals.lore().PAGES.size()-1)
            sheet="tale"
        "ending":ending(clampi(n,0,Tales.ENDINGS.size()-1))
        "turn":
            var pages=Goals.lore().PAGES
            var mates=range(pages.size()).filter(func(i):return pages[i][0]==pages[tale_id][0])
            tale_id=mates[posmod(mates.find(tale_id)+(1 if n else -1),mates.size())]
        "ladder":g.league.open_board(LADDERS[clampi(n,0,1)])
        "medals":g.league.open_badges()
        _:super.workshop(action_id,n)
