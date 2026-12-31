extends Control
# Full-screen moments: refit a gun, refit a hull, open a purchase.
# State is already saved when a moment starts. Skipping never changes the result.
const TIERNAME=["Thường","Lam","Tím","Cam"]
const REVEAL={"gun":2.45,"ship":3.4,"gold":.62,"prints":.55,"sail":.5,"item":.7,"sea":.6}
const CLOSE={"gold":2.1,"prints":2.3,"sail":2.0}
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
    match what:
        "gun":beats=[[.42,"thud"],[HITS[0],"hit"],[HITS[1],"hit"],[HITS[2],"hit"],[2.1,"quench"],[REVEAL.gun,"bloom"],[2.75,"tick"],[2.95,"tick"],[3.15,"tick"]]
        "ship":
            beats=[[1.05,"land"]]
            for i in range(data.old_guns,data.new_guns):beats.append([1.25+.13*(i-data.old_guns),"clank"])
            beats.append_array([[2.05 if data.new_guns-data.old_guns>4 else 1.8,"grow"],[REVEAL.ship,"salute"],[3.65,"tick"],[3.85,"tick"],[4.05,"tick"]])
        "gold":beats=[[.2,"thud"],[REVEAL.gold,"coins"],[1.2,"bank"]]
        "prints":beats=[[.2,"thud"],[REVEAL.prints,"open"],[1.35,"tick"]]
        "item":beats=[[.12,"rope"],[REVEAL.item,"found"]]
        "sea":beats=[[.1,"rope"],[REVEAL.sea,"horizon"]]
        "sail":beats=[[.12,"rope"],[REVEAL.sail,"unfurl"]]
    visible=true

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
            ui.sound("timber33",.9,-4.)
            spray(gun_spot()+Vector2(0,95) if kind=="gun" else mid()+Vector2(0,110),12,Color("cbb089"),260.,120.,"smoke",.7)
        "hit":
            var n=HITS.find_custom(func(h):return absf(h-t)<.12)
            heat=minf(1.,heat+.36)
            hold=.045+.02*maxi(0,n)
            shake=13.+7.*maxi(0,n)
            flash=.30+.12*maxi(0,n)
            ui.sound("iron36",.82+.1*maxi(0,n),2.)
            ui.buzz(24+12*maxi(0,n))
            spray(gun_spot()+Vector2(-18,-6),26+14*maxi(0,n),Color("ffc45a"),780.,1500.)
        "quench":
            ui.sound("gust33",1.35,2.)
            spray(gun_spot()+Vector2(0,40),44,Color("e8f4f4"),420.,-260.,"smoke",1.25)
        "bloom":
            hold=.06
            shake=16.
            flash=.9
            ui.sound("level",1.,2.)
            ui.sound("broadside34",1.15,-7.)
            ui.buzz(80)
            spray(gun_spot(),50,ui.TIERCOL[data.to],760.,700.,"gem",1.5)
        "land":
            hold=.05
            shake=20.
            flash=.25
            ui.sound("timber33",.75,4.)
            ui.sound("iron36",.7,-2.)
            ui.buzz(55)
            spray(mid()+Vector2(0,20),34,Color("d8b98a"),520.,420.,"smoke",.9)
            spray(mid(),24,Color("ffc45a"),700.,1300.)
        "clank":
            shake=7.
            ui.sound("iron36",1.+.06*(fired%7),-3.)
            ui.buzz(18)
        "grow":
            g.studio.level_at=g.clock
            ui.sound("rope36",.9,2.)
            ui.sound("gust33",.8,-2.)
        "salute":
            hold=.06
            shake=24.
            flash=.8
            ui.sound("level",1.,2.)
            ui.sound("broadside34",.9,2.)
            ui.buzz(110)
            g.studio.broadside(g)
            spray(mid()-Vector2(0,120),56,ui.OCHRE,820.,650.,"gem",1.7)
        "coins":
            hold=.04
            shake=14.
            flash=.55
            ui.sound("loot",.9,0.)
            ui.sound("level",1.25,-6.)
            ui.buzz(50)
            for i in 46:
                var v=Vector2(randf_range(-330.,330.),randf_range(-1250.,-620.))
                bits.append({"p":mid()+Vector2(randf_range(-70,70),-20),"v":v,"g":2100.,"drag":.2,"age":-.006*i,"life":2.,"size":randf_range(.7,1.1),"col":Color.WHITE,"kind":"coin","rot":0.,"spin":randf_range(-9.,9.),"home":ui.purse_point(),"home_at":.55+.012*i})
        "bank":
            ui.gold_free=true
            ui.sound("loot",1.4,0.)
        "open":
            shake=8.
            flash=.35
            ui.sound("rope36",1.3,2.)
            spray(mid()-Vector2(0,60),26,Color("ffe9b8"),560.,500.,"paper",1.2)
        "found":
            hold=.05
            shake=16.
            flash=.7
            ui.sound("level",1.,2.)
            ui.sound("loot",.8,0.)
            ui.buzz(70)
            spray(mid()-Vector2(0,110),64,data.col,860.,620.,"gem",1.8)
        "horizon":
            flash=.5
            ui.sound("level",.9,2.)
            ui.sound("gust33",.8,2.)
            ui.buzz(70)
        "rope":ui.sound("rope36",.9,3.)
        "unfurl":
            shake=10.
            flash=.35
            g.studio.sweep_at=g.clock
            ui.sound("gust33",1.,4.)
            ui.sound("level",1.1,-5.)
            ui.buzz(45)
            spray(mid()-Vector2(0,130),60,data.col,760.,420.,"paper",1.7)
        "tick":ui.sound("loot",1.25+.12*(fired%4),-3.)

func ease_out(u):
    u=clampf(u,0.,1.)
    return 1.-pow(1.-u,3.)

func bounce(u):
    u=clampf(u,0.,1.)
    return 1.+2.70158*pow(u-1.,3.)+1.70158*pow(u-1.,2.)

func quad(p,s,name_of,col=Color.WHITE,rot=0.):
    draw_set_transform(p,rot)
    draw_texture_rect(ui.tex(name_of),Rect2(-s*.5,s),false,col)
    draw_set_transform(Vector2.ZERO)

func words(s,p,sz,col,edge=6):
    var f=ui.serif
    if sz<9:return
    s=ui.loc(s)
    sz=int(sz)
    var w=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
    if w>size.x-60.:
        sz=int(sz*(size.x-60.)/w)
        w=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
    var q=(p+Vector2(-w*.5,sz*.34)).round()
    draw_string_outline(f,q+Vector2(0,3),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,edge,Color(.04,.02,.01,col.a*.9))
    draw_string(f,q,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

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
    for i in rows.size():
        var u=(t-from_t-.2*i)/.45
        if u<=0.:continue
        var row=rows[i]
        var slide=(1.-ease_out(u*2.))*80.
        var box=Rect2(size.x*.5-292+slide,y+i*74,584,66)
        draw_style_box(ui.flat(Color(.02,.09,.12,.80*minf(1.,u*3.)),14),box)
        var f=ui.font
        draw_string(f,box.position+Vector2(30,42),ui.loc(row[0]),HORIZONTAL_ALIGNMENT_LEFT,-1,25,Color("ffeccb"))
        var v=lerpf(row[1],row[2],ease_out(u))
        if row[1] is int:v=roundf(v)
        var s=ui.short(v)+row[3]
        var w=ui.serif.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,33).x
        var end=box.end.x-32.
        var beat=1.+.25*maxf(0.,1.-absf(u-.25)*5.)
        draw_set_transform(Vector2(end-w*.5,box.position.y+33),0.,Vector2.ONE*beat)
        draw_string_outline(ui.serif,Vector2(-w*.5,11),s,HORIZONTAL_ALIGNMENT_LEFT,-1,33,5,Color("1c0f06"))
        draw_string(ui.serif,Vector2(-w*.5,11),s,HORIZONTAL_ALIGNMENT_LEFT,-1,33,ui.MINT if absf(row[2]-row[1])>.01 else ui.PAPER)
        draw_set_transform(Vector2.ZERO)
        if absf(row[2]-row[1])>.01:
            var old=ui.short(row[1])+row[3]+"  ›"
            var ow=f.get_string_size(old,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x
            draw_string(f,Vector2(end-w-22.-ow,box.position.y+42),old,HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color("d8bd93"))

func footer(at):
    if t<at:return
    var s=ui.loc("Chạm để tiếp tục")
    var w=ui.font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x
    draw_string_outline(ui.font,Vector2((size.x-w)*.5,size.y-62.-ui.sill),s,HORIZONTAL_ALIGNMENT_LEFT,-1,24,5,Color("06121a"))
    draw_string(ui.font,Vector2((size.x-w)*.5,size.y-62.-ui.sill),s,HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color(1,.95,.84,.6+.4*sin(t*4.)))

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
                draw_texture_rect(ui.tex("coin"),Rect2(-25,-25,50,50),false)
                draw_set_transform(Vector2.ZERO)

func _draw():
    if kind=="":return
    var off=Vector2(sin(t*91.),cos(t*77.))*shake
    draw_set_transform(Vector2.ZERO)
    position=off
    match kind:
        "gun":forge()
        "ship":launch()
        "gold":chest()
        "prints":plans()
        "sail":canvas()
        "item":treasure()
        "sea":frontier()
    if flash>0.:draw_rect(Rect2(-Vector2.ONE*40,size+Vector2.ONE*80),Color(1.,.93,.78,flash*.8))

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
    var dark=.55*ease_out(t/.35)*(1.-.45*float(show_new))
    ui.shade_on(self,Rect2(0,-40,size.x,size.y*.42),Color(.0,.03,.06,dark*1.5),false)
    ui.shade_on(self,Rect2(0,size.y*.55,size.x,size.y*.45+40),Color(.0,.03,.06,dark*1.7),true)
    draw_rect(Rect2(Vector2.ZERO,size).grow(40),Color(.0,.03,.06,dark*.35))
    if heat>0.:
        quad(spot,Vector2.ONE*(330.+60.*heat),"glow",Color(1.,.42,.08,.55*heat))
        quad(spot,Vector2.ONE*150.,"glow",Color(1.,.85,.5,.5*heat))
    if show_new:
        var v=t-REVEAL.gun
        var fade=maxf(.28,1.-v*.7)
        quad(spot,Vector2.ONE*(420.+900.*ease_out(v)),"rays",Color(col.lightened(.2),.85*fade),t*.25)
        quad(spot,Vector2.ONE*420.,"glow",Color(col,.6*fade))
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
        draw_set_transform(spot+Vector2(190,120),angle,Vector2.ONE*ease_out((t-.55)/.18)*(1.-ease_out((t-1.98)/.12)))
        draw_texture_rect(ui.tex("hammer"),Rect2(-190,-350,380,380),false)
        draw_set_transform(Vector2.ZERO)
        if data.first:words("Chạm theo nhịp búa",Vector2(size.x*.5,size.y*.80),29,Color(1,.93,.8,.75+.25*sin(t*8.)))
    particles()
    if show_new:
        var v=t-REVEAL.gun
        words(data.name,Vector2(size.x*.5,size.y*.115),40,ui.PAPER,8)
        words(ui.loc(TIERNAME[data.to]).to_upper(),Vector2(size.x*.5,size.y*.18),76*maxf(.2,bounce(v/.32)),col.lightened(.25),13)
        stat_rows(data.rows,2.7,size.y*.70)
        footer(3.6)

func launch():
    var dark=ease_out(t/.35)*(1.-.75*ease_out((t-REVEAL.ship)/.4))
    ui.modulate.a=1.-ease_out(t/.22)
    for side in 2:
        var h=size.y*.085*ease_out(t/.4)
        draw_rect(Rect2(-40,-40 if side==0 else size.y-h,size.x+80,h+40),Color("050b10"))
    draw_rect(Rect2(Vector2.ZERO,size).grow(40),Color(.0,.03,.07,.42*dark))
    if t>1.0 and t<1.5:quad(mid(),Vector2.ONE*(400.+1300.*(t-1.)),"glow",Color(1.,.75,.35,.8*(1.-(t-1.)*2.)))
    if t>REVEAL.ship:
        var v=t-REVEAL.ship
        for k in 3:
            var q=v-k*.16
            if q>0. and q<1.1:
                draw_set_transform(mid()+Vector2(0,90),0.,Vector2(1.,.45))
                draw_arc(Vector2.ZERO,120.+520.*q,0,TAU,72,Color(1.,.96,.85,.7*(1.-q/1.1)),12.*(1.-q/1.1)+1.,true)
                draw_set_transform(Vector2.ZERO)
        quad(Vector2(size.x*.5,size.y*.15),Vector2(1000,430),"rays",Color(ui.OCHRE,.6),t*.2)
        words(data.name,Vector2(size.x*.5,size.y*.085),38,ui.PAPER)
        draw_set_transform(Vector2(size.x*.5,size.y*.15),0.,Vector2.ONE*bounce(v/.35))
        var s=ui.loc("BẬC ")+ui.Kit.ROMAN[data.to-1]
        var w=ui.serif.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,72).x
        draw_string_outline(ui.serif,Vector2(-w*.5,26),s,HORIZONTAL_ALIGNMENT_LEFT,-1,72,13,Color("1a0d04"))
        draw_string(ui.serif,Vector2(-w*.5,24),s,HORIZONTAL_ALIGNMENT_LEFT,-1,72,Color("ffd57e"))
        draw_set_transform(Vector2.ZERO)
        stat_rows(data.rows,3.65,size.y*.70)
        footer(4.5)
    particles()

func chest():
    draw_rect(Rect2(Vector2.ZERO,size).grow(40),Color(.0,.04,.07,.72*ease_out(t/.2)*(1.-ease_out((t-1.8)/.3))))
    var p=mid()
    var open=t>=REVEAL.gold
    if open:rays(p-Vector2(0,30),Color("ffc650"),(t-REVEAL.gold)*(1. if t<1.7 else maxf(0.,(2.1-t)*2.5)),1000.)
    var drop=(1.-minf(1.,t/.2))*-700.
    var wobble=sin(t*70.)*.06*float(t>.3 and not open)*(t/.6)
    var s=1.+(.22*(1.-ease_out((t-REVEAL.gold)/.3)) if open else 0.)
    quad(p+Vector2(0,drop),Vector2.ONE*340.*s*(1.-ease_out((t-1.8)/.3)*.99),"chest1" if open else "chest0",Color.WHITE,wobble)
    particles()
    if open:words("+%d"%data.amount,p+Vector2(0,235),66*minf(1.2,bounce((t-REVEAL.gold)/.3)),Color("ffd76a"),12)

func plans():
    var out=ease_out((t-2.0)/.3)
    draw_rect(Rect2(Vector2.ZERO,size).grow(40),Color(.0,.04,.07,.74*ease_out(t/.2)*(1.-out)))
    var p=mid()-Vector2(0,90)
    var open=t>=REVEAL.prints
    var a=Color(1,1,1,1.-out)
    if open:rays(p,Color("9ad8ff"),(t-REVEAL.prints)*(1.-out),900.)
    var drop=(1.-minf(1.,t/.2))*-700.
    draw_set_transform(p+Vector2(0,drop),0.,Vector2(1.,1. if open else .42))
    draw_texture_rect(ui.tex("scroll"),Rect2(-190,-190,380,380),false,a)
    draw_set_transform(Vector2.ZERO)
    if open:
        quad(p+Vector2(0,-6),Vector2.ONE*250.*bounce((t-REVEAL.prints)/.35),"gun"+str(data.gun),a)
        words("+%d  "%data.amount+ui.loc("Bản vẽ")+" "+ui.loc(data.name),p+Vector2(0,232),36,Color("fff0cf",1.-out))
        var bar=Rect2(size.x*.5-240,p.y+282,480,34)
        ui.nine_on(self,"track",bar,a)
        var have=lerpf(data.old,data.now,ease_out((t-.75)/.6))
        var part=clampf(have/data.need,0.,1.)
        if part>.05:ui.nine_on(self,"fill",Rect2(bar.position+Vector2(5,5),Vector2(470.*part,24)),Color(ui.LEAF if have>=data.need else Color("62b8ff"),1.-out))
        words("%d / %d"%[roundi(have),data.need],bar.get_center(),24,Color("ffffff",1.-out),6)
        if data.now>=data.need and t>1.35:words("Đủ để nâng!",p+Vector2(0,365),36*bounce((t-1.35)/.3),Color(ui.LEAF.lightened(.25),1.-out),9)
    particles()

func canvas():
    var stay=data.get("stay",false)
    var fade=1. if stay else 1.-ease_out((t-1.65)/.3)
    ui.modulate.a=0. if stay and t>.2 else 1.-ease_out(t/.2)*(1.-ease_out((t-1.7)/.3))
    if stay:
        for side in 2:
            var h=size.y*.06*ease_out(t/.4)
            draw_rect(Rect2(-40,-40 if side==0 else size.y-h,size.x+80,h+40),Color("050b10"))
        ui.shade_on(self,Rect2(-40,size.y*.66,size.x+80,size.y*.34),Color(.01,.06,.09,.92*ease_out(t/.4)),true)
    if t>REVEAL.sail:
        var top=ui.roof+size.y*.17
        quad(Vector2(size.x*.5,top),Vector2(1000,460),"rays",Color(data.col.lightened(.2),.6*fade),t*.2)
        if data.has("title"):words(data.title,Vector2(size.x*.5,top-66),26,Color(1.,.85,.5,fade),7)
        words(data.name,Vector2(size.x*.5,top),(70 if stay else 56)*minf(1.1,bounce((t-REVEAL.sail)/.35)),Color(1.,.93,.78,fade),11)
        if data.has("note"):caption(data.note,size.y*.80,t-.9)
        if stay:footer(1.4)
    particles()

func caption(s,y,from):
    var u=ease_out(from/.35)
    if u<=0.:return
    s=ui.loc(s)
    var w=ui.font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,25).x
    var sz=25 if w<size.x-70. else maxi(18,int(25*(size.x-70.)/w))
    w=ui.font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
    draw_string_outline(ui.font,Vector2((size.x-w)*.5,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,7,Color(.02,.07,.10,.9*u))
    draw_string(ui.font,Vector2((size.x-w)*.5,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,Color(1.,.95,.84,u))

# A weapon rises out of the dark, then stays until the player has looked at it.
func treasure():
    draw_rect(Rect2(Vector2.ZERO,size).grow(40),Color(.0,.04,.07,.80*ease_out(t/.25)))
    var p=mid()-Vector2(0,110)
    var open=t>=REVEAL.item
    if open:rays(p,data.col,t-REVEAL.item,1150.)
    else:quad(p,Vector2.ONE*(120.+380.*t),"glow",Color(data.col,.5*t))
    var side=340.*(bounce((t-REVEAL.item)/.4) if open else .55*ease_out(t/.5))
    quad(p+Vector2(0,0. if ui.calm() else 7.*sin(t*2.)),Vector2.ONE*side,data.art,Color.WHITE if open else Color(.02,.07,.10))
    particles()
    if open:
        words(data.title,Vector2(size.x*.5,p.y-268),27,Color("ffd27a"),7)
        words(data.name,Vector2(size.x*.5,p.y+236),58*minf(1.1,bounce((t-REVEAL.item)/.35)),Color("fff0cf"),11)
        caption(data.note,p.y+306,t-1.)
        footer(1.5)

# The next sea opens like a curtain of its own sky.
func frontier():
    var sky=ui.SKIES[data.zone].map(func(q):return Color(q))
    var u=ease_out(t/.6)
    var a=u*(1. if t<9. else 1.)
    var line_y=size.y*.60
    var full=Rect2(Vector2(-40,-40),size+Vector2(80,80))
    draw_polygon(PackedVector2Array([full.position,Vector2(full.end.x,-40),Vector2(full.end.x,line_y),Vector2(-40,line_y)]),PackedColorArray([Color(sky[0],a),Color(sky[0],a),Color(sky[1],a),Color(sky[1],a)]))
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
        ui.stamp_icon(self,20+data.zone,foe,430,Color(sky[3].darkened(.55),.9*ease_out((t-.8)/.6)))
        words(data.title,Vector2(size.x*.5,size.y*.16),27,Color("ffe08a"),7)
        words(data.name,Vector2(size.x*.5,size.y*.23),78*minf(1.1,bounce((t-REVEAL.sea)/.35)),Color("fff6e2"),12)
        caption(data.note,size.y*.83,t-1.)
        footer(1.5)
    particles()
