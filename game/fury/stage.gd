extends Control
# Full-screen moments: refit a gun, refit a hull, open a purchase.
# State is already saved when a moment starts. Skipping never changes the result.
const TIERNAME=["Thường","Lam","Tím","Cam"]
const REVEAL={"gun":2.45,"ship":3.4,"gold":.62,"prints":.55,"sail":.5,"item":.7,"sea":.6,"ending":.9,"hoard":.62}
const CLOSE={"gold":2.1,"hoard":2.5,"prints":2.3,"sail":2.0}
const HITS=[1.0,1.4,1.8]
var g
var ui
var kind=""
var data={}
var t=0.
var rate=1.
var hold=0.
var shake=0.
var flash=0.
var fired=0
var bits=[]
var tally={}
var beats=[]
var heat=0.
var page=0
var page_at=0.

func busy():
    return kind!=""

func play(what,info):
    kind=what
    data=info
    t=0.
    fired=0
    hold=0.
    heat=0.
    bits.clear()
    tally[what]=tally.get(what,0)+1
    rate=1. if tally[what]<3 else 1.7
    if ui.calm():rate=2.2
    beats=[]
    if not ui.calm():pay(what)
    # The two highest qualities take their time, unless seen before.
    if what=="gun" and info.to>1 and tally[what]<3:rate=.86
    page=0
    page_at=0.
    match what:
        "ending":beats=[[.05,"rope"],[REVEAL.ending,"horizon"]]
        "gun":beats=[[.42,"thud"],[HITS[0],"hit"],[HITS[1],"hit"],[HITS[2],"hit"],[2.1,"quench"],[REVEAL.gun,"bloom"],[2.75,"tick"],[2.95,"tick"],[3.15,"tick"]]
        "ship":
            beats=[[1.05,"land"]]
            for i in range(data.old_guns,data.new_guns):beats.append([1.25+.13*(i-data.old_guns),"clank"])
            beats.append_array([[2.05 if data.new_guns-data.old_guns>4 else 1.8,"grow"],[REVEAL.ship,"salute"],[3.65,"tick"],[3.85,"tick"],[4.05,"tick"]])
        "gold":beats=[[.2,"thud"],[REVEAL.gold,"coins"],[1.2,"bank"]]
        "hoard":beats=[[.2,"thud"],[REVEAL.hoard,"stars"]]
        "prints":beats=[[.2,"thud"],[REVEAL.prints,"open"],[1.35,"tick"]]
        "item":beats=[[.12,"rope"],[REVEAL.item,"found"]]
        "sea":beats=[[.1,"rope"],[REVEAL.sea,"horizon"]]
        "sail":beats=[[.12,"rope"],[REVEAL.sail,"unfurl"]]
    visible=true

# What was paid leaves the purse first and flows into the thing.
func pay(what):
    var art="coin" if what=="ship" or data.get("paid","")=="coin" else ("gem" if what in ["gold","prints"] or data.get("paid","")=="gem" else "")
    if art=="":return
    var from=ui.purse_point()+Vector2(0,58 if art=="gem" else 0)
    for i in (16 if art=="coin" else 4):
        bits.append({"p":from,"v":Vector2(randf_range(40.,260.),randf_range(-40.,320.)),"g":0.,"drag":2.,"age":-.045*i,"life":2.,"size":.95 if art=="coin" else 1.2,"col":Color.WHITE,"kind":"coin","art":art,"rot":0.,"spin":randf_range(-9.,9.),"home":mid()-Vector2(0,20 if what=="ship" else 40),"home_at":.12})

func purse_left():
    # The purse stays in sight while it empties.
    var a=1.-ease_out((t-.95)/.25)
    if a<=0. or kind!="ship":return
    quad(ui.purse_point(),Vector2.ONE*62.,"coin",Color(1,1,1,a))
    words(ui.coins_text(ui.gold_seen),ui.purse_point()+Vector2(96,0),30,Color(1.,.93,.78,a),7)

func close():
    kind=""
    bits.clear()
    visible=false
    ui.modulate.a=1.
    ui.gold_free=true
    g.studio.level_at=minf(g.studio.level_at,g.clock-1.)
    queue_redraw()
    ui.moment_over()

func tap():
    if kind=="":return
    if kind=="ending":
        # Each touch turns a page; the last one closes the book.
        if t-page_at<.9:return
        if page<data.cards.size()-1:
            page+=1
            page_at=t
            cue("page")
        else:close()
        return
    if t>=REVEAL[kind]:
        if t>REVEAL[kind]+.35:close()
        return
    if kind=="gun" and fired in [1,2,3] and t>.5:
        t=HITS[fired-1]
        return
    while fired<beats.size() and beats[fired][0]<REVEAL[kind]:
        if beats[fired][1]=="grow":g.studio.level_at=g.clock-1.2
        fired+=1
    heat=0.
    t=REVEAL[kind]

func tick(dt):
    if kind=="":return
    if hold>0.:
        hold-=dt
        queue_redraw()
        return
    t+=dt*rate
    if ui.calm():
        shake=0.
        flash=0.
    shake=move_toward(shake,0.,dt*70.)
    flash=move_toward(flash,0.,dt*3.6)
    if kind=="gun" and t>2.1:heat=move_toward(heat,0.,dt*3.)
    while fired<beats.size() and t>=beats[fired][0]:
        var name_of=beats[fired][1]
        fired+=1
        cue(name_of)
        if kind=="":return
    for b in bits:
        b.age+=dt
        if b.age<0.:continue
        b.p+=b.v*dt
        b.v.y+=b.g*dt
        b.v*=exp(-b.drag*dt)
        b.rot+=b.spin*dt
        if b.has("home") and b.age>b.home_at:
            var u=clampf((b.age-b.home_at)/.42,0.,1.)
            if not b.has("leave"):b.leave=b.p
            b.p=b.leave.lerp(b.home,u*u*(3.-2.*u))
            if u>=1.:b.age=b.life
    bits=bits.filter(func(b):return b.age<b.life)
    if CLOSE.has(kind) and not data.get("stay",false) and t>CLOSE[kind]:close()
    queue_redraw()

func mid():
    return Vector2(size.x*.5,size.y*.5)

func gun_spot():
    return g.studio.focus

func spray(p,n,col,speed=520.,grav=900.,kind_of="spark",life=.7):
    for i in n:
        var a=randf()*TAU
        var v=Vector2.from_angle(a)*speed*randf_range(.35,1.)
        if kind_of=="spark":v.y=-absf(v.y)*randf_range(.4,1.1)
        bits.append({"p":p,"v":v,"g":grav,"drag":1.2 if kind_of!="smoke" else 2.4,"age":0.,"life":life*randf_range(.6,1.2),"size":randf_range(.6,1.2),"col":col,"kind":kind_of,"rot":randf()*TAU,"spin":randf_range(-7.,7.)})

func cue(what):
    match what:
        "thud":
            shake=9.
            ui.sound("thud")
            spray(gun_spot()+Vector2(0,95) if kind=="gun" else mid()+Vector2(0,110),12,Color("cbb089"),260.,120.,"smoke",.7)
        "hit":
            var n=HITS.find_custom(func(h):return absf(h-t)<.12)
            heat=minf(1.,heat+.36)
            hold=.045+.02*maxi(0,n)
            shake=13.+7.*maxi(0,n)
            flash=.30+.12*maxi(0,n)
            g.powder.bank.strike(n)
            ui.buzz(24+12*maxi(0,n))
            spray(gun_spot()+Vector2(-18,-6),26+14*maxi(0,n),Color("ffc45a"),780.,1500.)
        "quench":
            ui.sound("quench")
            spray(gun_spot()+Vector2(0,40),44,Color("e8f4f4"),420.,-260.,"smoke",1.25)
        "bloom":
            hold=.06
            shake=16.
            flash=.9
            ui.sound("reveal%d"%clampi(data.to,0,3))
            ui.sound("thump",1.,-2.)
            ui.buzz(80)
            spray(gun_spot(),50,ui.TIERCOL[data.to],760.,700.,"gem",1.5)
        "land":
            hold=.05
            shake=20.
            flash=.25
            ui.sound("wood_big",.85,2.)
            ui.sound("iron_big",.9,0.)
            ui.buzz(55)
            spray(mid()+Vector2(0,20),34,Color("d8b98a"),520.,420.,"smoke",.9)
            spray(mid(),24,Color("ffc45a"),700.,1300.)
        "clank":
            shake=7.
            ui.sound("seat",1.+.04*(fired%7))
            ui.buzz(18)
        "grow":
            g.studio.level_at=g.clock
            ui.sound("grow")
            ui.sound("sail",.9,-4.)
        "salute":
            hold=.06
            shake=24.
            flash=.8
            ui.sound("reveal%d"%clampi(data.to-1,1,3))
            ui.sound("broadside",1.,-4.)
            ui.buzz(110)
            g.studio.broadside(g)
            spray(mid()-Vector2(0,120),56,ui.OCHRE,820.,650.,"gem",1.7)
        "coins":
            hold=.04
            shake=14.
            flash=.55
            ui.sound("purse")
            ui.sound("reveal1",1.,-6.)
            ui.buzz(50)
            for i in 46:
                var v=Vector2(randf_range(-330.,330.),randf_range(-1250.,-620.))
                bits.append({"p":mid()+Vector2(randf_range(-70,70),-20),"v":v,"g":2100.,"drag":.2,"age":-.006*i,"life":2.,"size":randf_range(.7,1.1),"col":Color.WHITE,"kind":"coin","rot":0.,"spin":randf_range(-9.,9.),"home":ui.purse_point(),"home_at":.55+.012*i})
        "stars":
            hold=.04
            shake=12.
            flash=.5
            ui.sound("purse")
            ui.sound("reveal2",1.,-6.)
            ui.buzz(50)
            spray(mid()-Vector2(0,40),40,Color("ffd25e"),860.,760.,"gem",1.6)
            for i in (22 if data.coins else 0):bits.append({"p":mid()+Vector2(randf_range(-70,70),-20),"v":Vector2(randf_range(-420.,420.),randf_range(-1150.,-620.)),"g":2100.,"drag":.2,"age":-.006*i,"life":1.5,"size":randf_range(.7,1.1),"col":Color.WHITE,"kind":"coin","rot":0.,"spin":randf_range(-9.,9.)})
            for i in mini(12,data.gems):bits.append({"p":mid()+Vector2(randf_range(-60,60),-20),"v":Vector2(randf_range(-360.,360.),randf_range(-1250.,-760.)),"g":2100.,"drag":.2,"age":-.01*i,"life":1.6,"size":1.1,"col":Color.WHITE,"kind":"coin","art":"gem","rot":0.,"spin":randf_range(-9.,9.)})
        "bank":
            ui.gold_free=true
            ui.sound("coin",1.,2.)
        "open":
            shake=8.
            flash=.35
            ui.sound("paper",1.,-2.)
            spray(mid()-Vector2(0,60),26,Color("ffe9b8"),560.,500.,"paper",1.2)
        "found":
            hold=.05
            shake=16.
            flash=.7
            ui.sound("reveal2",1.,-5.)
            ui.sound("crate",1.,2.)
            ui.buzz(70)
            spray(mid()-Vector2(0,110),64,data.col,860.,620.,"gem",1.8)
        "horizon":
            flash=.5
            g.score.sound_sting("unlock",g)
            ui.sound("sail",.8)
            ui.buzz(70)
        "rope":ui.sound("rope",.9)
        "page":
            ui.sound("paper",.9,-2.)
            ui.sound("reveal%d"%mini(3,page+1),1.,-6.)
            ui.buzz(30)
        "unfurl":
            shake=10.
            flash=.35
            g.studio.sweep_at=g.clock
            ui.sound("sail",1.,2.)
            ui.sound("reveal1",1.,-5.)
            ui.buzz(45)
            spray(mid()-Vector2(0,130),60,data.col,760.,420.,"paper",1.7)
        "tick":ui.sound("coin",1.+.08*(fired%4))

func ease_out(u):
    u=clampf(u,0.,1.)
    return 1.-pow(1.-u,3.)

func bounce(u):
    u=clampf(u,0.,1.)
    return 1.+2.70158*pow(u-1.,3.)+1.70158*pow(u-1.,2.)

func quad(p,s,name_of,col=Color.WHITE,rot=0.):
    draw_set_transform(p,rot)
    draw_texture_rect((ui.painting(name_of) if not ResourceLoader.exists("res://art/ui/%s.png"%name_of) else ui.tex(name_of)),Rect2(-s*.5,s),false,col)
    draw_set_transform(Vector2.ZERO)

# What the layout audit reads while a moment covers the screen.
var ink=[]
func note(s,box,sz):
    if ui.ledger!=null:ink.append({"text":s,"size":int(sz),"rect":box,"world":false})

func words(s,p,sz,col,edge=6):
    var f=ui.serif
    if sz<9:return
    s=ui.loc(s)
    sz=int(sz)
    var w=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
    if w>size.x-60.:
        sz=int(sz*(size.x-60.)/w)
        w=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
    note(s,Rect2(p-Vector2(w*.5,sz*.4),Vector2(w,sz*.76)),sz)
    var q=(p+Vector2(-w*.5,sz*.34)).round()
    draw_string_outline(f,q+Vector2(0,3),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,edge,Color(.04,.02,.01,col.a*.9))
    draw_string(f,q,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

# Old name, an arrow, new name. The change itself is the headline.
func change(old,now,y,from,col_old,col_now,big=72):
    var f=ui.serif
    old=ui.loc(old)
    now=ui.loc(now)
    var a=f.get_string_size(old,HORIZONTAL_ALIGNMENT_LEFT,-1,34).x
    var b=f.get_string_size(now,HORIZONTAL_ALIGNMENT_LEFT,-1,big).x
    var x=size.x*.5-(a+b+76.)*.5
    var u=ease_out((t-from)/.25)
    words(old,Vector2(x+a*.5,y+8),34,Color(col_old,.86*u),7)
    var tip=Vector2(x+a+38.,y+8)
    draw_polyline(PackedVector2Array([tip+Vector2(-9,-13),tip+Vector2(7,0),tip+Vector2(-9,13)]),Color(1.,.93,.8,u),5.,true)
    var hop=bounce((t-from)/.32)
    if hop>.15:words(now,Vector2(x+a+76.+b*.5,y),big*minf(1.12,hop),col_now,12)

func rays(p,col,u,span=1150.):
    if u<=0.:return
    quad(p,Vector2.ONE*span*(.6+.4*ease_out(u)),"rays",Color(col,.75*minf(1.,u*2.)),t*.22)
    quad(p,Vector2.ONE*span*.9,"rays",Color(col.lightened(.4),.4*minf(1.,u*2.)),-t*.15)
    quad(p,Vector2.ONE*620.,"glow",Color(col,.8*minf(1.,u*2.)))

func backdrop(region,alpha,tint=.50):
    var need=size.x/size.y
    var src=Rect2(region.position,Vector2(region.size.y*need,region.size.y))
    src.position.x+=(region.size.x-src.size.x)*.5
    draw_texture_rect_region(ui.QUARTERS,Rect2(Vector2.ZERO,size).grow(40),src,Color(tint,tint,tint,alpha))
    draw_rect(Rect2(Vector2.ZERO,size).grow(40),Color(.0,.02,.04,.42*alpha))

func stat_rows(rows,from_t,y):
    # The figures stand on the deck, like on every page.
    var open=ease_out((t-from_t+.25)/.35)
    ui.deck_on(self,y-44.,size,open)
    for i in rows.size():
        var u=(t-from_t-.2*i)/.45
        if u<=0.:continue
        var row=rows[i]
        var fade=minf(1.,u*3.)
        var slide=0. if ui.calm() else (1.-ease_out(u*2.))*60.
        var left=size.x*.5-292.+slide
        var end=size.x*.5+292.+slide
        var mid_y=y+i*72.+22.
        var f=ui.font
        var label=ui.loc(row[0])
        draw_string(f,Vector2(left,mid_y+9),label,HORIZONTAL_ALIGNMENT_LEFT,-1,25,Color(Color("e6dcc4"),fade))
        note(label,Rect2(left,mid_y-10,f.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,25).x,20),25)
        var v=lerpf(row[1],row[2],ease_out(u))
        if row[1] is int:v=roundf(v)
        var s=ui.short(v)+row[3]
        var better=absf(row[2]-row[1])>.01
        var w=ui.serif.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,40).x
        var beat=1.+(0. if ui.calm() else .25*maxf(0.,1.-absf(u-.25)*5.))
        draw_set_transform(Vector2(end-w*.5,mid_y),0.,Vector2.ONE*beat)
        draw_string(ui.serif,Vector2(-w*.5,14),s,HORIZONTAL_ALIGNMENT_LEFT,-1,40,Color(ui.LEAF.lightened(.15) if better else ui.PAPER,fade))
        draw_set_transform(Vector2.ZERO)
        note(s,Rect2(end-w,mid_y-16,w,30),40)
        if better:
            var old=ui.short(row[1])+row[3]
            var ow=f.get_string_size(old,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x
            var tip=Vector2(end-w-30.,mid_y)
            draw_polyline(PackedVector2Array([tip+Vector2(-5,-8),tip+Vector2(4,0),tip+Vector2(-5,8)]),Color(1.,.85,.55,fade),3.5,true)
            draw_string(f,Vector2(tip.x-20.-ow,mid_y+9),old,HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color(Color("e0c79c"),fade))
            note(old,Rect2(tip.x-20.-ow,mid_y-10,ow,20),24)

func footer(at):
    if t<at:return
    var s=ui.loc("Chạm để tiếp tục")
    var w=ui.font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x
    note(s,Rect2((size.x-w)*.5,size.y-80.-ui.sill,w,20),24)
    draw_string_outline(ui.font,Vector2((size.x-w)*.5,size.y-62.-ui.sill),s,HORIZONTAL_ALIGNMENT_LEFT,-1,24,5,Color("06121a"))
    draw_string(ui.font,Vector2((size.x-w)*.5,size.y-62.-ui.sill),s,HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color(1,.95,.84,.82+.18*sin(t*4.)))

func particles():
    for b in bits:
        if b.age<0.:continue
        var left=1.-b.age/b.life
        match b.kind:
            "spark":
                draw_line(b.p,b.p-b.v*.028,Color(b.col.lerp(Color("ff5a18"),1.-left),minf(1.,left*2.)),5.*b.size*left+1.,true)
            "smoke":quad(b.p,Vector2.ONE*(70.+150.*(1.-left))*b.size,"glow",Color(b.col,left*.55))
            "gem":
                draw_set_transform(b.p,b.rot,Vector2.ONE*b.size*left*1.4)
                draw_colored_polygon(PackedVector2Array([Vector2(0,-10),Vector2(6,0),Vector2(0,10),Vector2(-6,0)]),b.col.lightened(.35))
                draw_set_transform(Vector2.ZERO)
            "paper":
                draw_set_transform(b.p,b.rot,Vector2(b.size*absf(cos(b.age*6.+b.rot))+.15,b.size)*1.2)
                draw_colored_polygon(PackedVector2Array([Vector2(-7,-11),Vector2(5,-12),Vector2(8,2),Vector2(4,12),Vector2(-6,10),Vector2(-9,-1)]),Color(b.col.lightened(.35*absf(sin(b.age*6.+b.rot))),minf(1.,left*2.)))
                draw_set_transform(Vector2.ZERO)
            "coin":
                draw_set_transform(b.p,0.,Vector2(absf(cos(b.age*9.+b.spin))*.85+.15,1.)*b.size)
                draw_texture_rect(ui.tex(b.get("art","coin")),Rect2(-25,-25,50,50),false)
                draw_set_transform(Vector2.ZERO)

func _draw():
    ink.clear()
    if kind=="":return
    var off=Vector2(sin(t*91.),cos(t*77.))*shake
    draw_set_transform(Vector2.ZERO)
    position=off
    match kind:
        "gun":forge()
        "ship":launch()
        "gold":chest()
        "hoard":hoard()
        "prints":plans()
        "sail":canvas()
        "item":treasure()
        "sea":frontier()
        "ending":epilogue()
    # Light bursts from the thing itself. The rest of the picture keeps its colours.
    if flash>0.:
        var from=gun_spot() if kind=="gun" else mid()-Vector2(0,40)
        quad(from,Vector2.ONE*(260.+620.*flash),"glow",Color(1.,.90,.66,minf(1.,flash*1.1)))
        quad(from,Vector2.ONE*(120.+260.*flash),"glow",Color(1.,.98,.92,minf(1.,flash*1.3)))

# The real gun on the real deck takes the heat, the blows and the new colour.
var glow_mat
func work(g,gun):
    if not glow_mat:glow_mat=g.models.paint.duplicate()
    var tone=[Vector3.ONE,Vector3(.55,.95,1.55),Vector3(1.15,.65,1.6),Vector3(1.7,.95,.4)]
    var dye=tone[data.to-1]
    if t>=REVEAL.gun:
        dye=tone[data.to]*(1.+1.6*maxf(0.,1.-(t-REVEAL.gun)*1.4))
        gun.scale*=1.+.45*(1.-bounce((t-REVEAL.gun)/.45))
    dye=dye.lerp(Vector3(4.6,1.15,.22),heat*(.86+.14*sin(t*23.)))
    glow_mat.set_shader_parameter("dye",dye)
    glow_mat.set_shader_parameter("flash",.55*heat)
    gun.material_override=glow_mat
    for b in HITS:
        var k=t-b
        if k>=0. and k<.18:gun.scale*=Vector3(1.+.12*(1.-k/.18),1.-.26*(1.-k/.18),1.+.12*(1.-k/.18))

func forge():
    ui.modulate.a=1.-ease_out(t/.2)
    var spot=gun_spot()
    var col=ui.TIERCOL[data.to]
    var show_new=t>=REVEAL.gun
    var dark=ease_out(t/.35)*(1.-.35*float(show_new))
    # Darkness closes in from the edges only, so the metal stays clean.
    ui.shade_on(self,Rect2(-40,-40,size.x+80,size.y*.36),Color(.0,.03,.06,dark*.92),false)
    if not show_new:ui.shade_on(self,Rect2(-40,size.y*.62,size.x+80,size.y*.38+40),Color(.0,.03,.06,dark*.95),true)
    if heat>0.:
        quad(spot,Vector2.ONE*(330.+60.*heat),"glow",Color(1.,.42,.08,.55*heat))
        quad(spot,Vector2.ONE*150.,"glow",Color(1.,.85,.5,.5*heat))
    if show_new:
        var v=t-REVEAL.gun
        var fade=maxf(.0,1.-v*.8)
        quad(spot,Vector2.ONE*(420.+900.*ease_out(v)),"rays",Color(col.lightened(.2),.85*fade),t*.25)
        quad(spot,Vector2.ONE*420.,"glow",Color(col,maxf(.34,.7*fade)))
        if v<.8:draw_arc(spot,40.+420.*ease_out(v/.8),0,TAU,72,Color(col.lightened(.4),1.-v/.8),14.*(1.-v/.8)+1.,true)
    for j in 7:
        var k=clampf((t-.12-j*.06)/.40,0.,1.)
        if k>0. and k<1.:quad(data.bar.lerp(spot,k*k)-Vector2(sin(PI*k)*(j-3)*66.,sin(PI*k)*150.),Vector2.ONE*(118.-66.*k),"scroll",Color.WHITE,k*3.+j)
    if t>.55 and t<2.1:
        var angle=.30
        for b in HITS:
            var k=t-b
            if k>-.17 and k<=0.:angle=lerpf(.46,-.98,pow(1.+k/.17,2.))
            elif k>0. and k<.22:angle=lerpf(-.98,.30,ease_out(k/.22))
        draw_set_transform(spot+Vector2(190,130),angle,Vector2.ONE*ease_out((t-.55)/.18)*(1.-ease_out((t-1.98)/.12)))
        draw_texture_rect(ui.tex("hammer"),Rect2(-190,-350,380,380),false)
        draw_set_transform(Vector2.ZERO)
        if data.first:words("Chạm theo nhịp búa",Vector2(size.x*.5,size.y*.80),29,Color(1,.93,.8,.75+.25*sin(t*8.)))
    particles()
    if show_new:
        var v=t-REVEAL.gun
        banner(data.name,Vector2(size.x*.5,ui.roof+78.),38,ui.PAPER,ease_out(v/.25))
        change(TIERNAME[data.to-1],ui.loc(TIERNAME[data.to]).to_upper(),ui.roof+160.,REVEAL.gun,ui.TIERCOL[data.to-1],col.lightened(.25))
        for k in data.to:
            var hop=bounce((v-.25-.12*k)/.3)
            if hop>.05:
                draw_set_transform(Vector2(size.x*.5+(k-(data.to-1)*.5)*46.,ui.roof+232.),0.,Vector2.ONE*2.2*hop)
                draw_colored_polygon(PackedVector2Array([Vector2(0,-10),Vector2(8,0),Vector2(0,10),Vector2(-8,0)]),Color("120a18"))
                draw_colored_polygon(PackedVector2Array([Vector2(0,-7.5),Vector2(6,0),Vector2(0,7.5),Vector2(-6,0)]),col.lightened(.3))
                draw_set_transform(Vector2.ZERO)
        stat_rows(data.rows,2.7,size.y-ui.sill-330.)
        footer(3.6)

func launch():
    ui.modulate.a=1.-ease_out(t/.22)
    # Bars close for the work and open wide for the new ship.
    var bars=ease_out(t/.4)*(1.-ease_out((t-REVEAL.ship)/.5))
    for side in 2:
        var h=size.y*.085*bars
        if h>1.:draw_rect(Rect2(-40,-40 if side==0 else size.y-h,size.x+80,h+40),Color("050b10"))
    ui.shade_on(self,Rect2(-40,0,size.x+80,size.y*.34),Color(.0,.03,.07,.85*bars),false)
    ui.shade_on(self,Rect2(-40,size.y*.60,size.x+80,size.y*.40),Color(.0,.03,.07,.85*bars),true)
    if t>1.0 and t<1.5:quad(mid(),Vector2.ONE*(400.+1300.*(t-1.)),"glow",Color(1.,.75,.35,.8*(1.-(t-1.)*2.)))
    if t>REVEAL.ship:
        var v=t-REVEAL.ship
        for k in 3:
            var q=v-k*.16
            if q>0. and q<1.1:
                draw_set_transform(mid()+Vector2(0,90),0.,Vector2(1.,.45))
                draw_arc(Vector2.ZERO,120.+520.*q,0,TAU,72,Color(1.,.96,.85,.7*(1.-q/1.1)),12.*(1.-q/1.1)+1.,true)
                draw_set_transform(Vector2.ZERO)
        ui.shade_on(self,Rect2(-40,-40,size.x+80,ui.roof+330.),Color(.0,.05,.10,.80*ease_out(v/.4)),false)
        banner(data.name,Vector2(size.x*.5,ui.roof+78.),38,ui.PAPER,ease_out(v/.25))
        change(ui.loc("Bậc ")+ui.Kit.ROMAN[data.to-2],ui.loc("BẬC ")+ui.Kit.ROMAN[data.to-1],ui.roof+166.,REVEAL.ship,Color("e0c79c"),Color("ffd57e"))
        stat_rows(data.rows,3.65,size.y-ui.sill-330.)
        footer(4.5)
    if not ui.calm():purse_left()
    particles()

# --- what a find is shown on --------------------------------------------------------------
# The ship's own deck at night, one lantern over it. Every find of the game lies on these planks.
func night_deck(show,light,at):
    var wood=ui.painting("wood_dark")
    ui.fill_with(self,wood,Rect2(Vector2.ZERO,size).grow(40),Color(Color(.62,.60,.62),show))
    quad(at,Vector2.ONE*1250.,"glow",Color(1.,.60,.24,(.34+(0. if ui.calm() else .025*sin(t*7.3)))*show*light))
    ui.shade_on(self,Rect2(-40,-40,size.x+80,size.y*.30),Color(.01,.02,.05,.88*show),false)
    ui.shade_on(self,Rect2(-40,size.y*.72,size.x+80,size.y*.28+40),Color(.01,.02,.05,.88*show),true)

# Dark sailcloth with words on it, for the lettering that hangs over a picture.
func banner(s,p,sz,col,show=1.):
    if show<=.01 or sz<9:return
    note(ui.loc(s),ui.banner_on(self,s,p,sz,col,show),sz)

# Torn parchment that is rolled out from the middle: a name in ink and a line or two under it.
func letter(name_of,text,p,show,out=1.):
    if show<=0.:return
    var f=ui.serif
    var most=minf(size.x-60.,640.)
    var room=most-96.
    name_of=ui.loc(name_of)
    var big=46
    var w=f.get_string_size(name_of,HORIZONTAL_ALIGNMENT_LEFT,-1,big).x
    if w>room:
        big=maxi(24,int(big*room/w))
        w=f.get_string_size(name_of,HORIZONTAL_ALIGNMENT_LEFT,-1,big).x
    var rows=wrapped(text,room,22)
    var tall=big+38.+rows.size()*30.
    var wide=w
    for row in rows:wide=maxf(wide,ui.font.get_string_size(row,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x)
    wide=minf(most,maxf(360.,wide+96.))
    var open=ease_out(show/.35)
    var box=Rect2(p.x-wide*.5*open,p.y-tall*.5,wide*open,tall)
    ui.strip_on(self,"chart",Rect2(box.position+Vector2(3,7),box.size),Color(0,0,0,.40*out))
    ui.strip_on(self,"chart",box,Color(1,1,1,out))
    var ink=ease_out((show-.16)/.3)*out
    if ink<=0.:return
    var y=box.position.y+19.+big*.72
    draw_string(f,Vector2(p.x-w*.5,y).round(),name_of,HORIZONTAL_ALIGNMENT_LEFT,-1,big,Color(ui.QUILL,ink))
    note(name_of,Rect2(p.x-w*.5,y-big*.72,w,big*.76),big)
    for row in rows:
        y+=30.
        w=ui.font.get_string_size(row,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x
        draw_string(ui.font,Vector2(p.x-w*.5,y+4.).round(),row,HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color(ui.QUILL_SOFT,ink))
        note(row,Rect2(p.x-w*.5,y-12.,w,17),22)

func wrapped(text,room,sz):
    var cut=ui.Lang.pieces(ui.loc(text))
    var rows=[]
    var row=[]
    for word in cut[0]:
        if not row.is_empty() and ui.font.get_string_size(cut[1].join(row+[word]),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>room:
            rows.append(cut[1].join(row))
            row=[]
        row.append(word)
    if not row.is_empty():rows.append(cut[1].join(row))
    return rows

# A chest dropped on the planks.
func chest():
    var show=ease_out(t/.2)*(1.-ease_out((t-1.8)/.3))
    var p=mid()
    var open=t>=REVEAL.gold
    night_deck(show,.5 if not open else 1.3,p)
    if open:rays(p-Vector2(0,30),Color("ffc650"),(t-REVEAL.gold)*(1. if t<1.7 else maxf(0.,(2.1-t)*2.5)),1000.)
    var drop=(1.-minf(1.,t/.2))*-700.
    var wobble=sin(t*70.)*.06*float(t>.3 and not open)*(t/.6)
    var s=1.+(.22*(1.-ease_out((t-REVEAL.gold)/.3)) if open else 0.)
    draw_set_transform(p+Vector2(0,112),0.,Vector2(1.,.24))
    draw_circle(Vector2.ZERO,170.,Color(0,0,0,.45*show*clampf(1.+drop/700.,0.,1.)),true,-1,true)
    draw_set_transform(Vector2.ZERO)
    quad(p+Vector2(0,drop),Vector2.ONE*340.*s*(1.-ease_out((t-1.8)/.3)*.99),"chest1" if open else "chest0",Color.WHITE,wobble)
    particles()
    if open:banner("+%d"%data.amount,p+Vector2(0,224),roundi(56*minf(1.1,bounce((t-REVEAL.gold)/.3))),Color("ffd76a"),show)

# A star chest: three stars light on the lid, then what was inside is counted out on sailcloth.
func hoard():
    var out=ease_out((t-2.2)/.3)
    var show=ease_out(t/.2)*(1.-out)
    var p=mid()
    var open=t>=REVEAL.hoard
    night_deck(show,1.3 if open else .5,p)
    if open:rays(p-Vector2(0,30),Color("ffc650"),(t-REVEAL.hoard)*(1.-out),1000.)
    var drop=(1.-minf(1.,t/.2))*-700.
    draw_set_transform(p+Vector2(0,112),0.,Vector2(1.,.24))
    draw_circle(Vector2.ZERO,170.,Color(0,0,0,.45*show*clampf(1.+drop/700.,0.,1.)),true,-1,true)
    draw_set_transform(Vector2.ZERO)
    var s=1.+(.22*(1.-ease_out((t-REVEAL.hoard)/.3)) if open else 0.)
    quad(p+Vector2(0,drop),Vector2.ONE*340.*s,"chest1" if open else "chest0",Color(1,1,1,show),sin(t*70.)*.06*float(t>.3 and not open)*(t/.6))
    for k in 3:
        var hop=bounce((t-.24-.11*k)/.22)*(1.-out)
        if hop>.05:quad(p+Vector2((k-1)*112.,-236.-(18. if k==1 else 0.)),Vector2.ONE*96.*hop,"star")
    particles()
    if not open:return
    var gifts=[["coin",data.coins],["gem",data.gems]].filter(func(q):return q[1]>0)
    for i in gifts.size():
        var at=p+Vector2((i-(gifts.size()-1)*.5)*250.,226)
        var word="+%d"%gifts[i][1]
        banner(word,at+Vector2(24,0),roundi(46*minf(1.1,bounce((t-REVEAL.hoard-.12*i)/.3))),Color("ffd76a") if i==0 and data.coins else Color("bfe9ff"),show)
        quad(at-Vector2(ui.serif.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,46).x*.5+22.,0),Vector2.ONE*66.,gifts[i][0],Color(1,1,1,show))

# Plans are spread out on the deck, a cannon ball on two corners.
func plans():
    var out=ease_out((t-2.0)/.3)
    var show=ease_out(t/.2)*(1.-out)
    var p=mid()-Vector2(0,90)
    var open=t>=REVEAL.prints
    night_deck(show,1. if open else .5,p)
    var a=Color(1,1,1,1.-out)
    var drop=(1.-minf(1.,t/.2))*-700.
    var wide=560.*(1. if open else .30)
    if open:wide=lerpf(168.,560.,ease_out((t-REVEAL.prints)/.25))
    var sheet=Rect2(p.x-wide*.5,p.y-150.+drop,wide,300.)
    ui.strip_on(self,"chart",Rect2(sheet.position+Vector2(4,10),sheet.size),Color(0,0,0,.42*show))
    ui.strip_on(self,"chart",sheet,a)
    if open:
        # Drawn in ink first, then the gun itself.
        for k in 5:draw_line(Vector2(sheet.position.x+70.,p.y-96.+k*48.),Vector2(sheet.end.x-70.,p.y-96.+k*48.),Color(.42,.27,.12,.16*(1.-out)),1.5,true)
        for k in 9:draw_line(Vector2(p.x-192.+k*48.,p.y-112.),Vector2(p.x-192.+k*48.,p.y+112.),Color(.42,.27,.12,.16*(1.-out)),1.5,true)
        for x in [-1,1]:ui.stamp_on(self,"ball",p+Vector2(232.*x,104.),58,a)
        quad(p+Vector2(0,-6),Vector2.ONE*250.*bounce((t-REVEAL.prints)/.35),"gun"+str(data.gun),a)
        banner("+%d  "%data.amount+ui.loc("Bản vẽ")+" "+ui.loc(data.name),p+Vector2(0,216),32,Color("fff0cf"),1.-out)
        var bar=Rect2(size.x*.5-240,p.y+282,480,34)
        var have=lerpf(data.old,data.now,ease_out((t-.75)/.6))
        var part=clampf(have/data.need,0.,1.)
        ui.gauge_on(self,bar.grow_individual(14,3,14,3),part,ui.LEAF if have>=data.need else Color("62b8ff"),-1.,1.-out)
        words("%d / %d"%[roundi(have),data.need],bar.get_center(),24,Color("ffffff",1.-out),6)
        if data.now>=data.need and t>1.35:words("Đủ để nâng!",p+Vector2(0,365),36*bounce((t-1.35)/.3),Color(ui.LEAF.lightened(.25),1.-out),9)
    particles()

func canvas():
    var stay=data.get("stay",false)
    var fade=1. if stay else 1.-ease_out((t-1.65)/.3)
    ui.modulate.a=0. if stay and t>.2 else 1.-ease_out(t/.2)*(1.-ease_out((t-1.7)/.3))
    if stay:
        # Deep enough to sit behind the name itself: the quay behind it is bright stone.
        ui.shade_on(self,Rect2(-40,-40,size.x+80,ui.roof+size.y*.17+220.),Color(.01,.06,.09,.66*ease_out(t/.4)),false)
        ui.shade_on(self,Rect2(-40,size.y*.74,size.x+80,size.y*.26),Color(.01,.06,.09,.80*ease_out(t/.4)),true)
    if t>REVEAL.sail:
        var top=ui.roof+size.y*.17
        if not stay:ui.shade_on(self,Rect2(-40,-40,size.x+80,top+420.),Color(.01,.06,.09,.94*fade),false)
        if not stay:banner(data.name,Vector2(size.x*.5,top),roundi(50*minf(1.06,bounce((t-REVEAL.sail)/.35))),Color(1.,.93,.78),fade)
        else:
            # Her name board is let down on two ropes, what she is good at is written under her.
            nameboard(data.name,Vector2(size.x*.5,top),t-REVEAL.sail)
            if data.has("title"):banner(data.title,Vector2(size.x*.5,top-92),26,Color("ffd88e"),fade)
        if data.has("note"):parchment_line(data.note,size.y*.80,t-.9)
        if stay:footer(1.4)
    particles()

func caption(s,y,from):
    var u=ease_out(from/.35)
    if u<=0.:return
    s=ui.loc(s)
    var w=ui.font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,25).x
    var sz=25 if w<size.x-70. else maxi(18,int(25*(size.x-70.)/w))
    w=ui.font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
    note(s,Rect2((size.x-w)*.5,y-sz*.75,w,sz*.8),sz)
    draw_string_outline(ui.font,Vector2((size.x-w)*.5,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,7,Color(.02,.07,.10,.9*u))
    draw_string(ui.font,Vector2((size.x-w)*.5,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,Color(1.,.95,.84,u))

# One or two lines of ink on a strip of parchment.
func parchment_line(s,y,from):
    if from<=0.:return
    var open=ease_out(from/.3)
    var rows=wrapped(s,minf(size.x-60.,640.)-90.,23)
    var wide=0.
    for row in rows:wide=maxf(wide,ui.font.get_string_size(row,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x)
    wide=(wide+90.)*open
    var tall=40.+rows.size()*31.
    ui.strip_on(self,"chart",Rect2((size.x-wide)*.5+3,y-tall*.5+6.,wide,tall),Color(0,0,0,.4))
    ui.strip_on(self,"chart",Rect2((size.x-wide)*.5,y-tall*.5,wide,tall))
    var ink=ease_out((from-.16)/.3)
    if ink<=0.:return
    for i in rows.size():
        var w=ui.font.get_string_size(rows[i],HORIZONTAL_ALIGNMENT_LEFT,-1,23).x
        var at=Vector2((size.x-w)*.5,y-tall*.5+20.+31.*i+23.).round()
        draw_string(ui.font,at,rows[i],HORIZONTAL_ALIGNMENT_LEFT,-1,23,Color(ui.QUILL,ink))
        note(rows[i],Rect2(at-Vector2(0,17),Vector2(w,18)),23)

# A dark plank with brass straps that comes down on two ropes and swings to rest.
func nameboard(s,p,from,big=54):
    if from<=0.:return
    s=ui.loc(s)
    var f=ui.serif
    var most=size.x-60.
    var w=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,big).x
    if w>most-190.:
        big=maxi(26,int(big*(most-190.)/w))
        w=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,big).x
    var box=Vector2(minf(most,maxf(430.,w+190.)),104.)
    var fall=0. if ui.calm() else 1.-bounce(from/.4)
    var swing=0. if ui.calm() else .035*sin(from*6.)*exp(-from*1.6)
    var at=p-Vector2(0,fall*240.)
    for x in [-1,1]:
        var top=Vector2(at.x+x*box.x*.30,-60.)
        var end=at+Vector2(x*box.x*.34,-40.).rotated(swing)
        draw_line(top,end,Color("3a220c"),9.,true)
        draw_line(top,end,Color("c9954e"),5.5,true)
    draw_set_transform(at,swing)
    ui.strip_on(self,"tar",Rect2(-box*.5,box),Color(1.25,1.2,1.15))
    var q=Vector2(-w*.5,big*.34)
    draw_string_outline(f,q+Vector2(0,3),s,HORIZONTAL_ALIGNMENT_LEFT,-1,big,6,Color(.05,.02,.01,.9))
    draw_string(f,q,s,HORIZONTAL_ALIGNMENT_LEFT,-1,big,Color("ffe2a6"))
    draw_set_transform(Vector2.ZERO)
    note(s,Rect2(at-Vector2(w*.5,big*.38),Vector2(w,big*.76)),big)

# A weapon behind a porthole: two wooden shutters part, the light comes out first.
const PORT=206.
func treasure():
    var show=ease_out(t/.25)
    var p=mid()-Vector2(0,116)
    var open=t>=REVEAL.item
    var wide=ease_out((t-REVEAL.item)/.32) if open else 0.
    night_deck(show,.5+.7*wide,p)
    if open:
        quad(p,Vector2.ONE*(900.+120.*wide),"rays",Color(data.col,.30*wide),t*.12)
        quad(p,Vector2.ONE*760.,"glow",Color(data.col,.55*wide))
    var drop=(1.-ease_out(t/.28))*-60.
    var at=p+Vector2(0,drop)
    # Night behind the glass, lit by the thing itself.
    draw_circle(at,PORT*.86,Color(Color("07222f").lerp(Color(data.col).darkened(.55),.22),show),true,-1,true)
    quad(at,Vector2.ONE*PORT*1.72,"glow",Color(data.col,(.25+.55*wide)*show))
    if open:
        var side=286.*bounce((t-REVEAL.item)/.4)
        quad(at+Vector2(0,0. if ui.calm() else 6.*sin(t*2.)),Vector2.ONE*side,data.art,data.get("dye",Color.WHITE))
    var shut=1.-wide-(0. if open else .05*clampf((t-.3)/.35,0.,1.))
    if shut>.01:for s in [-1.,1.]:shutter(at,PORT*.87,s,shut,show)
    ui.ring_on(self,at,PORT,.15,show,.5*wide,10)
    particles()
    if open:
        banner(data.title,Vector2(size.x*.5,p.y-PORT-52.),27,Color("ffd88e"),wide)
        letter(data.name,data.note,Vector2(size.x*.5,p.y+PORT+98.),t-REVEAL.item-.12)
        footer(1.5)

# Half of a round wooden lid. shut: 1 closed, 0 gone into the frame.
func shutter(p,r,side,shut,show):
    var wood=ui.painting("wood_dark")
    var edge=r*(1.-shut)
    var a=acos(clampf(edge/r,0.,1.))
    if a<.02:return
    var pts=PackedVector2Array()
    var uv=PackedVector2Array()
    var hue=PackedColorArray()
    for i in 25:
        var q=Vector2.from_angle(lerpf(-a,a,i/24.))*r
        pts.append(p+Vector2(q.x*side,q.y))
        uv.append(Vector2(.5+(q.x-edge)*side/900.,.5+q.y/620.))
        hue.append(Color(Color(1.25,1.12,1.).darkened(.25*(q.y/r+1.)*.5),show))
    draw_polygon(pts,hue,uv,wood)
    var h=sin(a)*r
    draw_line(p+Vector2(edge*side,-h),p+Vector2(edge*side,h),Color(1.,.74,.36,.8*show),3.,true)

# The end of the story: painted pages that drift past while star dust rises, one touch each.
func epilogue():
    draw_rect(Rect2(Vector2.ZERO,size).grow(40),Color(.01,.02,.06,ease_out(t/.4)))
    for i in [page-1,page]:
        if i<0 or i<page and t-page_at>1.:continue
        var a=ease_out((t-(page_at if i==page else 0.))/.9)
        var age=0. if ui.calm() else t-(page_at if i==page else 0.)
        # The paintings are wide: the eye starts on one end and is led to the other.
        var picture=ui.painting(data.cards[i][0])
        var full=picture.get_size()
        var box=Rect2(Vector2.ZERO,size).grow(40.)
        var part=Vector2(full.y*box.size.x/box.size.y,full.y).min(full)
        var look=lerpf(data.cards[i][4],data.cards[i][5],smoothstep(1.2,7.5,age))
        draw_texture_rect_region(picture,box,Rect2(Vector2((full.x-part.x)*look,0.),part),Color(1,1,1,a))
    ui.shade_on(self,Rect2(-40,size.y*.60,size.x+80,size.y*.40+40),Color(.01,.03,.08,.90*ease_out(t/.6)),true)
    if not ui.calm():
        for i in 26:
            var life=fposmod(t*(.07+.012*(i%5))+i*.381,1.)
            var p=Vector2(size.x*fposmod(i*.618,1.)+18.*sin(t*.9+i),size.y*(1.-life))
            quad(p,Vector2.ONE*(14.+10.*(i%3)),"glow",Color(1.,.88,.55,.55*sin(life*PI)))
    var from=t-page_at-.35
    if from>0.:
        var card=data.cards[page]
        words(card[1],Vector2(size.x*.5,size.y*.765),54*minf(1.06,bounce(from/.4)),Color("ffe9b8"),12)
        caption(card[2],size.y*.765+66.,from-.35)
        caption(card[3],size.y*.765+104.,from-.60)
        if from>.9:footer(0.)
    particles()

# The next sea opens like a curtain of its own sky.
func frontier():
    var sky=ui.SKIES[data.zone].map(func(q):return Color(q))
    var u=ease_out(t/.6)
    var a=u*(1. if t<9. else 1.)
    var line_y=size.y*.60
    var full=Rect2(Vector2(-40,-40),size+Vector2(80,80))
    draw_polygon(PackedVector2Array([full.position,Vector2(full.end.x,-40),Vector2(full.end.x,line_y),Vector2(-40,line_y)]),PackedColorArray([Color(sky[0],a),Color(sky[0],a),Color(sky[1],a),Color(sky[1],a)]))
    var picture=ui.painting("sea%d"%data.zone)
    if picture:
        ui.fill_with(self,picture,full,Color(1,1,1,a))
        ui.shade_on(self,Rect2(-40,-40,size.x+80,size.y*.30),Color(.01,.05,.09,.50*a),false)
        ui.shade_on(self,Rect2(-40,size.y*.78,size.x+80,size.y*.22+40),Color(.01,.05,.09,.75*a),true)
        if t>REVEAL.sea:
            nameboard(data.name,Vector2(size.x*.5,size.y*.12+98.),t-REVEAL.sea-.08,62)
            banner(data.title,Vector2(size.x*.5,size.y*.12),28,Color("ffd88e"),ease_out((t-REVEAL.sea)/.3))
            parchment_line(data.note,size.y*.85,t-1.)
            footer(1.5)
        particles()
        return
    draw_rect(Rect2(-40,line_y,size.x+80,size.y-line_y+40),Color(sky[3].darkened(.45),a))
    var sun=Vector2(size.x*.5,line_y-30.-150.*ease_out((t-.3)/1.2))
    quad(sun,Vector2.ONE*800.,"glow",Color(sky[2],.8*a))
    draw_circle(sun,92,Color(sky[2],a),true,-1,true)
    for k in 4:
        var pts=PackedVector2Array()
        for i in 31:
            var x=(size.x+80.)*i/30.-40.
            pts.append(Vector2(x,line_y-16.+k*58.+16.*sin(x*.012+(0. if ui.calm() else t*(1.1-.2*k))+k*2.)))
        pts.append(Vector2(size.x+40,size.y+40))
        pts.append(Vector2(-40,size.y+40))
        draw_colored_polygon(pts,Color(sky[3].lerp(sky[1],.34-.11*k),a))
    if t>REVEAL.sea:
        var foe=Vector2(size.x*.5,line_y-20.)
        ui.stamp_icon(self,ui.KING+ui.Coral.king_of(data.zone*10+9),foe,430,Color(sky[3].darkened(.55),.9*ease_out((t-.8)/.6)))
        words(data.title,Vector2(size.x*.5,size.y*.16),27,Color("ffe08a"),7)
        words(data.name,Vector2(size.x*.5,size.y*.23),78*minf(1.1,bounce((t-REVEAL.sea)/.35)),Color("fff6e2"),12)
        caption(data.note,size.y*.83,t-1.)
        footer(1.5)
    particles()
