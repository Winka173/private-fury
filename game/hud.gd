extends Node2D

const ATLAS=preload("res://art/controls.png")
const ICONS={"boat":0,"pause":1,"sound":2,"map":4,0:5,1:6,2:7,3:8}
const INK=Color("0b1418")
const NAVY=Color("082939ef")
const BRASS=Color("b89c66")
const IVORY=Color("ece6d8")
const GOLD=Color("d4bc8e")
const RED=Color("ff5745")
const MINT=Color("a2ed67")
const VISTAS=preload("res://art/regions46.png")
const PAINTINGS=preload("res://art/cards46.png")
var hud_hidden=false
var rotating=-1
var drag_x=0.
var results_age=0.
var g
var font=FontVariation.new()
var bounds=Vector2.ZERO
var pad=22.
var left
var buttons=[]
var fingers=[-1,-1]


const TITLE_ART=preload("res://art/Tide52.png")
const FOLIO=preload("res://art/Atlas52.png")
const QUARTERS=preload("res://art/Quarters52.png")
const SEALS=preload("res://art/Seals52.png")
const NEED=[0,1,0,2,3,10,0,0]
const DESKTOP_LABELS=["Tiếp tục","Thiết lập","Điều khiển","Thoát trò chơi"]
const PAPER=Color("fff2d7")
const OCHRE=Color("edc178")
const FAINT=Color("af997351")
const NIGHT=Color("0b1418")
var desktop=not OS.has_feature("mobile")
var fade=0.
var cover=false
var leaf=0
var focus_slot=0
var pointer=Vector2(-100,-100)
var nav=-1
var serif=FontVariation.new()
var gradient=GradientTexture1D.new()
var reverse_gradient=GradientTexture1D.new()
var mist:ImageTexture
var flare:ImageTexture

func _ready():
    texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    font.base_font=preload("res://art/BeVietnamPro.ttf")
    serif.base_font=preload("res://art/Lora.ttf")
    serif.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("weight"):500}
    gradient.gradient=Gradient.new()
    gradient.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0)])
    reverse_gradient.gradient=Gradient.new()
    reverse_gradient.gradient.colors=PackedColorArray([Color(1,1,1,0),Color.WHITE])
    bake_vapor()
    cover=desktop and not g.test
    get_viewport().size_changed.connect(layout)
    layout()

func shade(rect,col,vertical=false,reverse=false):
    var span=rect.size
    if vertical:span=Vector2(span.y,span.x)
    draw_texture_rect_region(reverse_gradient if reverse else gradient,Rect2(rect.position,span),Rect2(0,0,gradient.get_width(),1),col,vertical)

func typeface(s,p,sz=24,col=PAPER,align=0):
    var span=serif.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
    draw_string(serif,(p+Vector2(-(align+1)*span*.5,sz*.34)).round(),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

func tracked(s,p,sz=12,col=OCHRE,gap=2.0,align=-1):
    var widths=[]
    var span=0.
    for letter in s:
        var width=font.get_string_size(letter,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x+gap
        widths.append(width)
        span+=width
    p.x-=(align+1)*(span-gap)*.5
    for i in s.length():
        text_at(s[i],p,sz,col,-1,0)
        p.x+=widths[i]

func keycap(s,p,w=32):
    var rect=Rect2(p-Vector2(w,22)*.5,Vector2(w,22))
    draw_rect(rect,Color("0c151aab"))
    draw_rect(rect,Color("d9cba775"),false,1.)
    text_at(s,p,12,PAPER,0,0)

func dispatch(id):
    var ctrl=g.controls
    if id is String and id in ["back","return"] and ctrl.bindings:
        ctrl.listening=-1
        ctrl.bindings=false
        ctrl.note=""
        id="settings" if cover else "settings_here"
    if id is Array and id[0]=="bind":
        ctrl.listening=id[1]
        ctrl.note=""
        queue_redraw()
        return
    if (id is String and id in ["settings","help","cover","continue","back","return","bindings","settings_here"]) or (id is Array and id[0]=="tab"):fade=.18
    buttons.clear()
    nav=-1
    queue_redraw()
    match id:
        "continue":
            cover=false
            leaf=0
            g.cooldown_ui=0.
            if g.mode=="pause":g.action("pause")
        "cover":
            if g.mode=="play":g.phase("pause")
            cover=true
            leaf=0
            focus_slot=0
            release()
        "settings":leaf=1
        "settings_here":pass
        "bindings":ctrl.bindings=true
        "reset_keys":
            g.d.keys=ctrl.DEFAULT.duplicate()
            ctrl.note="Đã khôi phục phím mặc định."
            g.persist()
        "hud_size":
            d.hud_size=(d.get("hud_size",1)+1)%3
            g.persist()
        "adaptive":
            g.d.adaptive=not g.d.adaptive
            g.apply_settings()
            g.persist()
        "network":
            if g.mode=="home" and not g.network and not cover:
                g.network=preload("res://harbor_net.gd").new()
                g.network.g=g
                set_process_input(false)
                get_parent().add_child(g.network)
        "sea_trial":
            if g.mode=="home" and not cover and not g.trial:
                g.trial=preload("res://sea_trial.gd").new()
                g.trial.begin(g)
        "meter":g.meter.enabled=not g.meter.enabled
        "trial":g.test_broadside()
        "polish":
            g.showcase_rank=not g.showcase_rank
            g.build_port()
        "near_view":g.dock_zoom=minf(1.48,g.dock_zoom+.12)
        "wide_view":g.dock_zoom=maxf(.78,g.dock_zoom-.12)
        "music":
            g.d.music=(g.d.music+20)%120
            g.persist()
        "help":leaf=2
        "return":leaf=0
        "exit":
            g.persist()
            get_tree().quit()
        "fullscreen":
            if not desktop:return
            var full=get_window().mode==Window.MODE_FULLSCREEN
            get_window().mode=Window.MODE_WINDOWED if full else Window.MODE_FULLSCREEN
            g.d.fullscreen=not full
            g.persist()
        "visual_light","cinema":
            if id=="cinema":g.d.cinema=not g.d.cinema
            else:g.d.flashes=not g.d.flashes
            g.persist()
        "salvo":g.unleash()
        "audio_down","audio_up":
            g.d.volume=clampi(g.d.volume+(10 if id=="audio_up" else -10),0,100)
            g.apply_settings()
            g.persist()
        "density","samples":
            g.d[id]=(g.d[id]+1)%4
            g.apply_settings()
            g.persist()
        "limit":
            g.d.cap=(g.d.cap+1)%4
            g.apply_settings()
            g.persist()
        _:
            if cover and id is Array and id[0]=="quality":
                g.d.quality=id[1]
                g.apply_settings()
                g.persist()
            else:
                g.cooldown_ui=0.
                g.action(id)

func keyboard(e):
    var k=e.keycode
    if g.controls.listening>=0:
        g.controls.set_key(g,k)
        return
    var digit=k-KEY_1
    if k==KEY_F11 or (k==KEY_ENTER and e.alt_pressed):
        dispatch("fullscreen")
        return
    if k==KEY_F9 and not k in g.d.keys and desktop and not cover and g.mode=="play":
        g.meter.enabled=not g.meter.enabled
        queue_redraw()
        return
    if k==KEY_F10 and not k in g.d.keys and desktop and not cover and g.mode=="play":
        hud_hidden=not hud_hidden
        queue_redraw()
        return
    if k==KEY_M:
        dispatch("sound")
        return
    if k==KEY_ESCAPE and g.controls.bindings:
        dispatch("return")
        return
    if k==KEY_ESCAPE and aiming:
        aiming=false
        return
    if k==KEY_ESCAPE:
        if cover:
            if leaf:dispatch("return")
            elif g.mode!="play" or g.r.get("start",false):dispatch("continue")
        elif g.mode=="home" and g.tab=="Cảng" and desktop:dispatch("cover")
        else:dispatch("back")
        return
    if cover and not leaf:
        if k in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_W,KEY_S,KEY_TAB]:
            focus_slot=posmod(focus_slot+(-1 if k in [KEY_UP,KEY_LEFT,KEY_W] or e.shift_pressed else 1),4)
            pointer=Vector2(-100,-100)
            queue_redraw()
        if k in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:dispatch(["continue","settings","help","exit"][focus_slot])
        return
    if k in [KEY_TAB,KEY_DOWN,KEY_UP,KEY_LEFT,KEY_RIGHT] and (cover or g.mode!="play") and buttons:
        var rev=k in [KEY_UP,KEY_LEFT] or e.shift_pressed
        nav=posmod((buttons.size() if nav<0 and rev else nav)+(-1 if rev else 1),buttons.size())
        pointer=Vector2(-100,-100)
        queue_redraw()
        return
    if k in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] and (cover or g.mode!="play") and nav>=0 and nav<buttons.size():
        dispatch(buttons[nav][1])
        return
    if cover:return
    if g.mode=="play":
        if k==g.d.keys[5]:dispatch("map")
        if k==g.d.keys[6]:dispatch("pause")
        if k==g.d.keys[4]:dispatch("salvo")
        if k in [KEY_EQUAL,KEY_PLUS,KEY_KP_ADD]:dispatch("in")
        if k in [KEY_MINUS,KEY_KP_SUBTRACT]:dispatch("out")
    elif g.mode=="pause":
        if k in [KEY_ENTER,KEY_SPACE,g.d.keys[6]]:dispatch("pause")
    elif g.mode=="home":
        if g.controls.bindings:return
        if digit>=0 and digit<8 and g.d.clear>=NEED[digit]:dispatch(["tab",digit])
        if k in [KEY_ENTER,KEY_KP_ENTER] and g.tab in ["Cảng",g.TABS[0]]:dispatch("start")
    elif g.mode in ["cards","branch"] and digit>=0 and digit<3:dispatch([g.mode,digit])
    elif g.mode=="cards" and k==g.d.keys[7] and g.r.redraw:dispatch("reroll")

func _input(event):
    if not is_instance_valid(g):return
    if g.trial:
        trial_input(event)
        return
    if g.meter.enabled and g.mode=="play" and not cover:
        if (event is InputEventJoypadMotion and absf(event.axis_value)>.24) or event is InputEventScreenDrag or (event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton or event is InputEventScreenTouch) and event.pressed:
            g.meter.mark_input()
    if event is InputEventJoypadButton or event is InputEventJoypadMotion:
        if event is InputEventJoypadMotion and (event.axis>3 or (abs(event.axis_value)<.24 and not g.controls.gamepad)):return
        g.controls.handle(self,event)
        return
    if (event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch) and event.pressed:
        if g.controls.listening>=0 and not event is InputEventKey:
            g.controls.set_key(g,KEY_ESCAPE)
            return
        if g.controls.gamepad:
            g.controls.reset()
            aiming=false
        g.controls.gamepad=false
    if g.reveal or g.finale>0.:
        if (event is InputEventKey and event.pressed and event.keycode in [KEY_SPACE,KEY_ENTER,KEY_ESCAPE]) or ((event is InputEventMouseButton or event is InputEventScreenTouch) and event.pressed):
            g.skip_scene()
        return
    if event is InputEventKey and event.pressed and not event.echo:
        keyboard(event)
    elif event is InputEventScreenTouch:touch(event.index,event.position,event.pressed)
    elif event is InputEventScreenDrag:drag(event.index,event.position)
    elif event is InputEventMouseButton:
        if event.button_index==MOUSE_BUTTON_LEFT:touch(100,event.position,event.pressed)
        elif event.button_index==MOUSE_BUTTON_RIGHT and not cover and g.mode=="play":
            pointer=event.position
            if event.pressed:aiming=g.can_salvo()
            elif aiming:
                aiming=false
                g.unleash(aim_world())
        elif event.pressed and not cover:
            if event.button_index==MOUSE_BUTTON_RIGHT and g.mode in ["home","pause","confirm"]:dispatch("back")
            if g.mode=="home" and g.tab==g.TABS[1] and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
                dispatch("near_view" if event.button_index==MOUSE_BUTTON_WHEEL_UP else "wide_view")
            if g.mode=="play" and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
                dispatch("in" if event.button_index==MOUSE_BUTTON_WHEEL_UP else "out")
    elif event is InputEventMouseMotion:
        if g.controls.gamepad and g.controls.manual:return
        pointer=event.position
        nav=-1
        drag(100,pointer)
        queue_redraw()

func layout():
    bounds=get_viewport_rect().size
    pad=22.
    if not desktop:
        var safe=DisplayServer.get_display_safe_area()
        var viewport=DisplayServer.screen_get_size()
        if viewport.x>viewport.y:
            pad=max(pad,float(max(safe.position.x,viewport.x-safe.end.x))*bounds.x/viewport.x+6.)
    left=Vector2(pad+99,bounds.y-126)
    queue_redraw()

func release():
    rotating=-1
    if g.mode!="play":hud_hidden=false
    fingers=[-1,-1]
    aiming=false
    nav=-1
    buttons.clear()
    layout()
    g.steer=Vector2.ZERO

func touch(id,p,down):
    if down:
        for b in buttons:
            if b[0].has_point(p):
                dispatch(b[1])
                return
        if cover:return
        if g.mode=="home" and g.tab==g.TABS[1] and p.x<bx-335:
            rotating=id
            drag_x=p.x
            return
        if g.mode=="home" and g.placement:
            if p.x>=bx-335:return
            var ray=g.cam.project_ray_origin(p)
            var dir=g.cam.project_ray_normal(p)
            var point=ray+dir*(.9-ray.y)/dir.y
            g.action(["move",Vector2(point.x,point.z)])
        if g.mode!="play" or fingers[0]!=-1:return
        fingers[0]=id
        if g.r.start or p.distance_to(left)>128:left=p.clamp(Vector2(pad+65,110.),bounds-Vector2(pad+65,82))
        drag(id,p)
    elif rotating==id:rotating=-1
    elif fingers[0]==id:
        release()
        layout()

func drag(id,p):
    if id==rotating and g.mode=="home" and not cover:
        g.dock_yaw=wrapf(g.dock_yaw+(p.x-drag_x)*.008,-PI,PI)
        drag_x=p.x
        return
    if fingers[0]==id:g.steer=((p-left)/53.).limit_length()

func text_at(s,p,sz=18,col=IVORY,align=0,stroke=3):
    var length=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
    var q=(p+Vector2(-length*(align+1)*.5,sz*.33)).round()
    if stroke:draw_string_outline(font,q,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,stroke,Color("00131eca"))
    draw_string(font,q,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

func panel(rect,r=14,color=NAVY,line=Color("d4b776bb"),width=1):
    var style=StyleBoxFlat.new()
    style.set_corner_radius_all(r)
    style.bg_color=color
    style.border_color=line
    style.set_border_width_all(width)
    style.shadow_size=3
    style.shadow_offset=Vector2(0,2)
    style.shadow_color=Color("00182875")
    draw_style_box(style,rect)

func ring(p,r,c,width=1.6):
    draw_arc(p,r,0,TAU,64,c,width,true)

func disc(p,r,fill=NAVY):
    draw_circle(p+Vector2(0,2),r+3,Color("00111b9f"),true,-1,true)
    draw_circle(p,r+1,INK,true,-1,true)
    draw_circle(p,r-1,fill,true,-1,true)
    ring(p,r-1,BRASS,2.)
    draw_arc(p,r-3,PI+.32,TAU-.32,32,Color("fff7ce9a"),1.3,true)

func poly(points,col):
    var a=PackedVector2Array()
    for i in range(0,points.size(),2):a.append(Vector2(points[i],points[i+1]))
    draw_colored_polygon(a,col)
    a.append(a[0])
    draw_polyline(a,col,1.,true)

func line(a,b,c,w=2.):
    draw_line(Vector2(a[0],a[1]),Vector2(b[0],b[1]),c,w,true)

func icon(id,p,s=1.):
    draw_set_transform(p,0.,Vector2.ONE*s)
    match id:
        1,"boat":
            poly([-14,6,-2,-15,-2,6],IVORY)
            poly([2,-11,14,6,2,6],GOLD)
            poly([-16,9,16,9,10,13,-10,13],GOLD)
        "pause":
            for i in [-5,5]:
                draw_line(Vector2(i,-9),Vector2(i,9),GOLD,5.,true)
                for j in [-9,9]:draw_circle(Vector2(i,j),2.5,GOLD,true,-1,true)
        "sound":
            poly([-13,-4,-8,-4,-1,-11,-1,11,-8,4,-13,4],GOLD)
            if g.sound:
                for r in [8.,13.]:draw_arc(Vector2(-1,0),r,-.89,.89,20,GOLD,2.5,true)
            else:
                line([4,4],[12,-4],GOLD,2.5)
                line([4,-4],[12,4],GOLD,2.5)
        "map":
            ring(Vector2.ZERO,11,GOLD,1.5)
            for i in 4:
                var d=Vector2.from_angle(i*PI*.5)
                draw_line(d*9,d*15,GOLD,1.8,true)
            poly([-7,8,-3,-2,7,-8,3,2],GOLD)
            poly([-7,8,3,2,-2,-1],Color("e98047"))
        0:
            poly([-15,-3,8,-13,14,-2,-9,6],Color("eb9044"))
            line([-15,-3],[8,-13],IVORY,2.3)
            line([6,-13],[12,0],GOLD,3.)
            line([-9,-4],[-5,4],GOLD,2.8)
            draw_circle(Vector2(-6,8),6.4,INK)
            ring(Vector2(-6,8),5,GOLD,2.6)
            line([0,12],[13,12],GOLD,3.)
            draw_circle(Vector2(8,6),3.,IVORY)
        2:
            poly([-13,-8,-7,-14,1,-7,-6,0],GOLD)
            line([-6,-7],[12,12],GOLD,5.)
            line([-12,12],[7,-8],IVORY,5.)
            poly([0,-12,7,-14,15,-5,14,0],GOLD)
        3:
            for i in range(5):
                var w=15-i*2.6
                var y=-10.+i*5.6
                draw_arc(Vector2((i-2)*-1.1,y),w,.34,2.73,22,IVORY if i%2 else GOLD,2.7,true)
            draw_arc(Vector2.ZERO,16,PI+.37,TAU-.8,20,IVORY,2.2,true)
        "in","out":
            line([-7,0],[7,0],GOLD,3.)
            if id=="in":line([0,-7],[0,7],GOLD,3.)
        "box":
            draw_rect(Rect2(-7,-7,14,14),GOLD,false,2.,true)
            line([-6,-6],[6,6],GOLD)
            line([-6,6],[6,-6],GOLD)
        "clock":
            ring(Vector2.ZERO,7.5,GOLD,2.)
            line([0,-5],[0,0],GOLD)
            line([0,0],[4,2],GOLD)
    draw_set_transform(Vector2.ZERO)

func sprite(i,p,side=96.,color=Color.WHITE):
    var rect=Rect2(192*(i%5),192*floori(i/5.),192,192)
    if i==10:
        draw_texture_rect(flare,Rect2(p-Vector2.ONE*side*.7,Vector2.ONE*side*1.4),false,color)
        return
    if i==11:rect=Rect2(576,384,384,384)
    draw_texture_rect_region(ATLAS,Rect2(p-Vector2.ONE*side*.5,Vector2.ONE*side),rect,color)

func button(id,p,r=25):
    buttons.append([Rect2(p-Vector2.ONE*(r+4),Vector2.ONE*(r+4)*2),id])
    sprite(3 if ICONS[id]==2 and not g.sound else ICONS[id],p)
func base_stick(p):
    draw_circle(p,78,Color("06223755"),true,-1,true)
    ring(p,78,Color("fff5d292"),1.8)
    ring(p,72,Color("f7efdd37"),1.)
    for j in 4:
        var v=Vector2.from_angle(j*PI/2.)
        draw_line(p+v*68,p+v*75,IVORY,2.,true)

func knob(q):
    draw_circle(q+Vector2(0,3),30,Color("0817268c"),true,-1,true)
    for j in 13:
        var bright=Color("a95e2b").lerp(Color("ffe299"),j/15.)
        draw_circle(q-Vector2(3,7)*j/12.,27-j*1.82,bright,true,-1,true)
    ring(q,27,GOLD,1.7)

func stick(p,d,label):
    sprite(11,p,192.)
    sprite(9,p+d*52)
    text_at(label,p+Vector2(0,99),16)

const SITE_COLORS={"wall":"ff795a","shrine":"7eeaff","yard":"85ffa8","lava":"f4a54b"}

const HARBORS=preload("res://art/nautical34.png")
const ISLETS=preload("res://art/pilot34.png")
const SOUNDINGS=preload("res://art/vellum34.png")
const CARTOUCHE={"port":0,"village":1,"lagoon":2,"palm":3,"arch":4,"wall":5,"yard":6,"lava":7,"shrine":8,"ruins":9}

func ship_marker(position_on_chart,angle,size,col,is_boss=false):
    draw_set_transform(position_on_chart,angle,Vector2.ONE*size)
    draw_colored_polygon(PackedVector2Array([Vector2(1.3,0),Vector2(-.18,.91),Vector2(-1.,.76),Vector2(-1.,-.76),Vector2(-.18,-.91)]),INK)
    draw_colored_polygon(PackedVector2Array([Vector2(1.,0),Vector2(-.12,.6),Vector2(-.72,.5),Vector2(-.72,-.5),Vector2(-.12,-.6)]),col)
    draw_set_transform(Vector2.ZERO)
    if is_boss:
        draw_set_transform(position_on_chart-Vector2(0,size+4.))
        poly([-6,2,-8,-4,-3,-1,0,-6,3,-1,8,-4,6,2],GOLD)
        draw_set_transform(Vector2.ZERO)

func chart_glyph(kind,point,size):
    var color=Color(SITE_COLORS[kind])
    draw_circle(point,size*1.45,Color("08212b"),true,-1,true)
    draw_set_transform(point,0.,Vector2.ONE*size)
    match kind:
        "wall":draw_colored_polygon(PackedVector2Array([Vector2(-1,1),Vector2(-1,-1),Vector2(-.52,-1),Vector2(-.52,-.5),Vector2(.52,-.5),Vector2(.52,-1),Vector2(1,-1),Vector2(1,1)]),color)
        "yard":
            draw_rect(Rect2(-1,-.3,2,.6),color)
            draw_rect(Rect2(-.3,-1,.6,2),color)
        "shrine":draw_colored_polygon(PackedVector2Array([Vector2(0,-1.24),Vector2(.83,0),Vector2(0,1.24),Vector2(-.83,0)]),color)
        "lava":draw_colored_polygon(PackedVector2Array([Vector2(-1,.84),Vector2(0,-1.12),Vector2(1,.84)]),color)
    draw_set_transform(Vector2.ZERO)

func sea_chart():
    var large=g.radar
    var w=minf(412.,bounds.y*.58) if large else (174. if desktop else 152.)*[.81,1.,1.2][d.get("hud_size",1)]
    var origin=Vector2(bounds.x-pad-w*.5-8.,68.+w*.5)
    var k=(w*.5-7.)/g.LIMIT
    var frame=Rect2(origin-Vector2.ONE*w*.5,Vector2.ONE*w)
    var panel_rect=frame.grow(5.)
    if large:panel_rect.size.y+=55.
    bevel(panel_rect,9.,Color("07161afa"),Color("ae8a54"),1.6)
    draw_texture_rect(SOUNDINGS,frame,false)
    rosette(origin,w*.161,.15)
    for j in 4:
        draw_set_transform(origin,j*PI*.5)
        var top=-w*.5
        line(Vector2(top+4,top),Vector2(-top-4,top),Color("ac8b55b0"),1.)
        line(Vector2(top-4,top+6),Vector2(top+6,top-4),GOLD,2.)
        for i in range(1,20):
            var tick=top+w*i/20.
            line(Vector2(tick,top),Vector2(tick,top+(4. if i%5==0 else 2.)),Color("dcb979b0"),1.)
    draw_set_transform(Vector2.ZERO)
    var half=k*g.LIMIT
    for j in range(-2,3):
        var t=j*half/3.
        line(origin+Vector2(t,-half),origin+Vector2(t,half),Color("94c8cc24"),1.)
        line(origin+Vector2(-half,t),origin+Vector2(half,t),Color("94c8cc24"),1.)
    draw_rect(Rect2(origin-Vector2.ONE*half,Vector2.ONE*half*2.),Color("d8c69752"),false,1.)
    if large:
        for item in g.islands:
            if item[3]=="lobe":continue
            var center=origin+Vector2(item[0],item[1])*k
            var rim=minf(half-maxf(absf(center.x-origin.x),absf(center.y-origin.y)),k*(item[2]+2.7))
            if rim<=1.:continue
            draw_circle(center,rim,Color("74ded919"))
            ring(center,rim,Color("83d8cb46"),1.)
        if g.funnel>0.:
            var storm_point=origin+g.vortex*k
            for j in 3:draw_arc(storm_point,6+j*4,g.clock*2.+j,g.clock*2.+j+PI*1.43,23,Color("b0cdffe1"),1.6,true)
    var sites={}
    if r.block<3:
        for s in r.sites:sites[s.index]=s
    var atlas=HARBORS if large else ISLETS
    var cell=64 if large else 24
    for i in g.islands.size():
        var island=g.islands[i]
        if island[3]=="lobe":break
        var pos=origin+Vector2(island[0],island[1])*k
        var size=maxf((30. if large else 15.),3.25*island[2]*k)
        var site=sites.get(i)
        var index=CARTOUCHE[("ruins" if site.hp<=0 else site.kind) if site else island[3]]
        draw_texture_rect_region(atlas,Rect2(pos-Vector2.ONE*size*.5,Vector2.ONE*size),Rect2((index%4)*cell,int(index/4)*cell,cell,cell))
        if site and not site.used and site.hp>0:
            chart_glyph(site.kind,pos+Vector2(.22,-.22)*size,5.3 if large else 2.9)
    if large and r.track.points.size()>1:
        var track=PackedVector2Array()
        for i in range(maxi(0,r.track.points.size()-20),r.track.points.size()):track.append(origin+r.track.points[i]*k)
        track.append(origin+g.player.p*k)
        draw_polyline(track,Color("ffe8b281"),1.45,true)
    if large:
        for j in 4:
            var point=frame.position+Vector2(15+j%2*frame.size.x*.5,w+17+24*(j/2))
            chart_glyph(["wall","yard","lava","shrine"][j],point,5.5)
            text_at(["Hải pháo","Xưởng sửa tàu","Núi lửa","Đền tạo khiên"][j],point+Vector2(13,0),14,PAPER,-1,0)
        for loot in r.loot:
            if loot.id!=0:draw_rect(Rect2(origin+loot.p*k-Vector2.ONE*2,Vector2.ONE*4),GOLD)
    var focus=origin+g.player.p*k
    var span=Vector2(bounds.x/bounds.y,1./.743)*g.cam.size*k
    var view=Rect2(focus-span*.5-Vector2(0,1.4*k),span).intersection(Rect2(origin-Vector2.ONE*half,Vector2.ONE*half*2.))
    draw_rect(view,Color("9adce317"))
    draw_rect(view,Color("d4f5ef60"),false,1.)
    for b in r.boats:ship_marker(origin+b.p*k,b.dir,4. if large else 2.7,ICE)
    for enemy in g.enemies:
        if enemy.hp<=0 or (enemy.role==7 and g.buff("dive"+str(enemy.id))):continue
        var pos=origin+enemy.p*k
        var radius=6.7 if enemy.boss else (4.8 if large else 3.65)
        ship_marker(pos,enemy.dir,radius,GOLD if enemy.has("bullion") else RED,enemy.boss)
    var goals=[]
    if r.event:goals.append(r.event.p)
    if r.tracks:goals.append(r.tracks[0])
    if r.has("beacon"):goals.append(r.beacon)
    for goal in goals:
        var pos=origin+goal*k
        if large:draw_dashed_line(focus,pos,Color("ffd384ac"),1.5,5.,true)
        draw_set_transform(pos,0.,Vector2.ONE*(1.+.13*sin(g.clock*4.)))
        poly([0,-9,2,-2,7,0,2,2,0,9,-2,2,-7,0,-2,-2],Color("ffcd65"))
        draw_set_transform(Vector2.ZERO)
    draw_set_transform(focus,g.player.dir,Vector2.ONE*(1.18 if large else .9))
    poly([10,0,-7,6,-4,0,-7,-6],INK)
    poly([8,0,-5,4,-2,0,-5,-4],IVORY)
    draw_set_transform(Vector2.ZERO)
    var north=Vector2(origin.x,frame.position.y)
    line(north-Vector2(5,0),north+Vector2(5,0),GOLD,2.)
    draw_set_transform(north)
    poly([-6,3,0,-6,6,3,0,1],GOLD)
    draw_set_transform(Vector2.ZERO)
    if large:text_at("B",north+Vector2(0,12),12,GOLD)
    buttons.append([panel_rect,"map"])

func world_overlay():
    if g.mode!="home":
        if g.finale>0.:return
        for boat in g.enemies+[g.player]:
            var player=boat.id==g.player.id
            if player or boat.boss or (boat.hp==boat.max and boat.role!=8) or (boat.role==7 and g.buff("dive"+str(boat.id))):continue
            var p=g.project(boat.p)+Vector2(0,64*g.zoom) if player else g.project(boat.p,(3.4 if boat.model.begins_with("beast") else 6.46)*boat.size)-Vector2(0,12)
            if not player and not Rect2(Vector2(15,18),bounds-Vector2(30,36)).has_point(p):
                var d=(p-bounds*.5).normalized()
                var dist=min((bounds.x*.5-34)/max(.001,abs(d.x)),(bounds.y*.5-36)/max(.001,abs(d.y)))
                draw_set_transform(bounds*.5+d*dist,d.angle())
                poly([-7,-8,10,0,-7,8,-3,0],RED)
                draw_set_transform(Vector2.ZERO)
            else:
                var w=(71. if player else 58.)*sqrt(g.zoom)
                draw_rect(Rect2(p.x-w*.5-2,p.y-4,w+4,8),Color("101425db"))
                draw_rect(Rect2(p.x-w*.5,p.y-2,w*boat.hp/float(boat.max),4),MINT if player else RED)
        # Red rims remain legible when the real shot goes behind a sail.
        var labels=[]
        for j in range(g.effects.size()-1,-1,-1):
            if labels.size()>=8:break
            particles(g.effects[j],labels)
        danger_edges()
    if d.flashes and g.hit_screen>0:
        draw_rect(Rect2(Vector2.ZERO,bounds),Color(1.,.13,.04,g.hit_screen*.35))
    if (g.wildlife.rain>.015 or g.squall>.05) and r.zone!=3:
        downpour(g.clock,min(1.,g.wildlife.rain+g.squall*.65))
        if d.flashes and g.strike>0.:
            var a=g.strike/.42
            forked_bolt(bounds.x*g.strike_x,0,bounds.y*.39,a,roundi(g.next_storm))
            shade(Rect2(0,0,bounds.x,bounds.y),Color(.65,.86,1.,.18*a),true)

func particles(fx,labels):
    if fx.kind not in ["hit","heal"] or fx.t<0. or fx.t>=.91 or fx.label=="":return
    if not d.labels and (fx.kind=="hit" or fx.label.begins_with("+")):return
    var p=g.project(fx.p,.7)+Vector2(15,-30.-fx.t*54.)
    if not Rect2(Vector2.ZERO,bounds).has_point(p):return
    for used in labels:
        if absf(p.x-used.x)<56. and absf(p.y-used.y)<22.:return
    labels.append(p)
    var color=GOLD if fx.label.begins_with("+") else IVORY
    color.a=1.-smoothstep(.62,.91,fx.t)
    text_at(fx.label,p,18,color)

const SEA=Color("0c3444")
const ICE=Color("acc8c2")
const GRAY=Color("a5b0ad")
const GOLDEN=Color("f8b84f")
const RARITY=["eeeece","92f382","5edaff","cf90ff","ffad42","ff6753"]
var bx
var by
var d
var r
var c

func fit(s,p,w,size=22,color=IVORY,align=0):
    var wide=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
    text_at(s,p,min(size,floori(size*w/max(1.,wide))),color,align,0)

func btn(label,pos,w,id,bright=false,h=55,fs=21):
    var rect=Rect2(pos-Vector2(w,h)*.5,Vector2(w,h))
    var enabled=id!=null
    if not enabled and (label.begins_with("Mở ") or label in ["Tối đa","Đã nhận"]):bright=false
    plate(rect,bright,enabled)
    if enabled:buttons.append([rect,id])
    var size=min(fs,18) if desktop else min(fs,19)
    if bright and w>215 and h>=54 and serif.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,size+1).x<w-42:
        typeface(label,pos,size+1,INK)
    else:
        fit(label,pos,w-19,size,INK if bright else (PAPER if enabled else MUTED))

func info(label,y,size=22,color=IVORY):
    fit(label,Vector2(bx,by+y),618,size,color)

func act(label,y,id,bright=false,w=600,x=0,h=55):
    btn(label,Vector2(bx+x,by+y),w,id,bright,h)

func pair(a,b,y,id1,id2,selected=1):
    act(a,y,id1,selected==0,294,-153)
    act(b,y,id2,selected==1,294,153)

func row(items,y,cmd,sel=-1,start=0,spacing=65,cols=3):
    var w=610./cols
    for i in items.size():
        act(items[i],y+int(i/cols)*spacing,[cmd,i+start],sel==i+start,w-10,w*(i%cols+.5)-305,spacing-9)

func bank():
    var stats=g.book.stats()
    shade(Rect2(0,0,bounds.x,173),Color("071216e7"),true)
    shade(Rect2(0,bounds.y-194,bounds.x,194),Color("060e12e1"),true,true)
    coin_bar(Vector2(pad+31,43))
    text_at("Công +%d%%     /     Máu +%d%%     /     %d XP"%[stats[0],stats[1],d.xp],Vector2(pad+19,82),15,PAPER,-1,2)

func slide():
    return 15.*pow(fade/.18,2) if g.d.shake else 0.

func port():
    bx=bounds.x-pad-334+slide()
    by=(bounds.y-720)*.5
    var tab=g.TABS.find(g.tab)
    if tab==-1:
        harbor()
        return
    if tab==0:
        var region=int(g.route/10.)
        var size=VISTAS.get_size()/Vector2(2.,4.)
        var left_side=Rect2(0,0,bx-331,bounds.y)
        draw_rect(left_side,NIGHT)
        var corner=Vector2(region%2,int(region/2))*size
        var crop=size-Vector2(8,8)
        var visible=crop.min(left_side.size*minf(crop.x/left_side.size.x,crop.y/left_side.size.y))
        draw_texture_rect_region(VISTAS,left_side,Rect2(corner+(size-visible)*.5,visible))
        shade(left_side,Color("061520f9"),true,true)
        shade(Rect2(0,by+317,left_side.size.x,403),Color("061520ef"),true,true)
        var margin=pad+25
        tracked("HẢI VỰC   %02d"%(region+1),Vector2(margin,by+398),14,OCHRE,3.)
        typeface(g.Book.SEAS[region],Vector2(margin,by+449),40,PAPER,-1)
        text_at("Đối đầu   ·   "+g.Book.BOSSES[region],Vector2(margin,by+505),20,PAPER,-1,1)
        line(Vector2(margin,by+549),Vector2(left_side.end.x-margin,by+549),OCHRE,1.)
    elif tab>=3:
        var area=Rect2(0,0,bx-331,bounds.y)
        var canvas=QUARTERS if tab!=7 else TITLE_ART
        var cell=canvas.get_size()*(.5 if tab!=7 else 1.)
        var pivot=cell*(Vector2((tab-3)%2,int((tab-3)/2.)) if tab!=7 else Vector2.ZERO)
        var crop=area.size*minf((cell.x-10)/area.size.x,(cell.y-10)/area.size.y)
        var offset=Vector2(.5 if tab!=7 else .76,.5)
        draw_texture_rect_region(canvas,area,Rect2(pivot+(cell-crop)*offset,crop))
        shade(Rect2(0,by+300,area.size.x,420),Color("02101af7"),true,true)
        if tab==3:draw_rect(area,Color("0615226c"))
    bank()
    compass_frame(Rect2(bx-331,by+16,662,688))
    var i=g.index
    seal(tab,Vector2(bx-253,by+69),52)
    typeface(g.tab,Vector2(bx-212,by+70),32,PAPER,-1)
    act("Esc   /   Về cảng" if desktop else "Về cảng",72,"back",false,161,208,49)
    divider(Vector2(bx,by+111),575)
    match tab:
        0:voyage()
        1:
            for j in 8:
                var slot=Vector2(bx-152+304*(j%2),by+168+72*int(j/2.))
                var rect=Rect2(slot-Vector2(147,34),Vector2(294,68))
                var tone=INK if j==i else PAPER
                plate(rect,i==j)
                buttons.append([rect,["index",j]])
                typeface(g.Book.HULL[j],slot-Vector2(123,10),19,tone,-1)
                var title="Đang dùng" if d.hull==j else ("Bậc "+str(d.rank[j]) if d.rank[j] else "Chưa đóng")
                text_at(title,slot+Vector2(123,-10),13,tone,1,0)
                var guns=g.Book.arms(j,d.rank[j])
                fit("%d pháo    /    %d cung"%[guns.x,guns.y],slot+Vector2(-123,13),231,14,INK if j==i else GOLD,-1)
            var arms=g.Book.arms(i,d.rank[i])
            info(g.Book.HULL[i]+"    •    Bậc %d / 5"%d.rank[i]+"    •    "+g.Book.GIFT[i],443,21,GOLD)
            info("%d pháo mỗi mạn     /     %d cung thủ"%[arms.x,arms.y],477,18,IVORY)
            pair("Đổi màu buồm   ›","Cờ  •  "+g.FLAGS[d.flag]+"  ›",529,"dye","flag",-1)
            pair("Đang dùng" if i==d.hull else ("Chọn tàu" if d.rank[i] else "Đóng • %d vàng"%g.price_ship(i)),"Nâng • %d vàng"%g.price_ship(i) if d.rank[i]<5 else "Tối đa",626,"ship" if i!=d.hull else null,"rank" if d.rank[i] in [1,2,3,4] else null,0 if i!=d.hull else 1)
        2:
            var total=g.book.outposts()
            for j in 4:
                act(g.Book.OUTPOST[j] if j<total else "Mở %d-10"%j,159,["ward",j] if j<total else null,g.ward==j,145,-228+j*152,52)
            info(["Đảo chính","Mỗi cấp nhà +2% công","Mỗi cấp nhà +1% tốc độ","Mỗi cấp nhà +4 vàng/giờ"][g.ward]+"     •     %d vàng/giờ"%g.book.hourly(),210,19,ICE)
            if g.placement:
                for j in 10:
                    if d.build[j] and d.isles.get(j,0)==g.ward:
                        var pt=g.project(g.plot_pos(j),.92)
                        ring(pt,39,GOLD if j==i else GRAY,2.)
                        text_at(g.Book.HOUSE[j],pt,18)
                info(g.Book.HOUSE[i] if g.decoration<0 else g.DECOR[g.decoration],303,31,GOLD)
                if g.controls.gamepad:
                    var target=g.controls.plot
                    var ok=g.legal_plot(target,-1 if g.decoration>=0 else i)
                    var at=g.project(g.home_center+target,.92)
                    ring(at,25,MINT if ok else RED,3.)
                    draw_circle(at,4.,PAPER)
                    info("Cần phải để chọn vị trí   ·   X để đặt",370,20)
                else:info("Chọn đảo rồi chọn vùng đất trống bên trái",370,23)
                act("Hủy",546,"back")
            elif g.sub==1:
                row(g.DECOR,304,"decorate",-1,0,78,3)
                info("Trang trí miễn phí   •   %d / 80"%d.decor.size(),461,23,GOLD)
                act("Cất vật vừa đặt trên đảo này",509,"undo",false,600,0,46)
                var cost="Hoàn tất phố cảng" if d.estate==3 else (g.Book.GROUNDS[d.estate]+"   ·   "+str(g.Book.INVEST[d.estate])+" vàng")
                act(cost if d.clear>=10 else "Bến thương hồ   ·   Mở sau 1-10",567,"estate" if d.estate<3 and d.clear>=10 else null,false,600,0,48)
                act("Công trình",629,["sub",0])
            else:
                var list=[]
                for j in 10:list.append(g.Book.HOUSE[j]+"  •  "+str(d.build[j]))
                row(list,261,"index",i,0,53,2)
                var source=g.Book.OUTPOST[d.isles.get(i,0)] if d.build[i] else "Chưa xây"
                info(g.Book.SERVICE[i]+"   /   "+source,521,20,ICE)
                var lock=i>d.clear and i<9
                pair("Di chuyển",("Mở ở 1-"+str(i) if lock else ("Tối đa" if d.build[i]>=5 else ("Nâng" if d.build[i] else "Xây")+" • %d vàng"%g.cost_build(i))),574,"place" if d.build[i] else null,null if lock or d.build[i]>=5 else "build")
                pair("Trang trí","Thu %d vàng"%g.book.income(),645,["sub",1],"income",-1)
        3:inventory(i)
        4:crew(i)
        5:
            for j in 8:
                var owned=j in d.relics
                var pt=Vector2(bx-151+302*(j%2),by+185+118*int(j/2))
                var box=Rect2(pt-Vector2(142,51),Vector2(284,102))
                plate(box,d.relic==j,owned)
                badge([13,15,1,5,8,6,12,14][j] if owned else 11,pt-Vector2(102,0),54.)
                var tone=INK if d.relic==j else IVORY
                fit(g.Book.SEAS[j],pt+Vector2(32,-21),202,20,tone)
                fit(g.Book.RELIC[j] if owned else g.Book.BOSSES[j],pt+Vector2(32,17),202,18,tone if owned else MUTED)
                if owned:buttons.append([box,["relic",j]])
            info("Chọn một cổ vật   •   Sở hữu %d / 8"%d.relics.size(),640,20,PALE)
        6:journal()
        7:choices()
    if tab==0:
        for j in 8:
            var max_zone=int((min(d.clear,79) if not g.hunt else d.clear-1)/10.)
            var dest=min(d.clear,j*10+g.route%10)
            btn(str(j+1),Vector2((bx-331)*.5+(j-3.5)*65,by+648),57,["route",dest] if j<=max_zone else null,g.route/10==j,58,24)
        tracked("CHỌN CHƯƠNG",Vector2((bx-331)*.5,by+586),14,GOLD,3.,0)
    elif tab==1:
        var space=bx-352.-pad
        shade(Rect2(0,by+456,bx-332,264),Color("05121cf5"),true,true)
        shade(Rect2(0,by+495,bx-332,225),Color("04111bf0"),true,true)
        typeface(g.Book.HULL[i],Vector2(pad+12,by+566),31,PAPER,-1)
        var selected=g.Book.arms(i,mini(5,d.rank[i]+int(g.showcase_rank)))
        var fitted=g.Book.arms(d.hull,d.rank[d.hull])
        var comparison="Pháo/mạn  %+d    Cung thủ  %+d"%[selected.x-fitted.x,selected.y-fitted.y]
        fit(comparison,Vector2(pad+space*.72,by+567),space*.5,16,ICE)
        var state="Tối đa" if d.rank[i]>=5 else ("Xem bậc "+str(d.rank[i]+1) if not g.showcase_rank else "Bậc hiện tại")
        for j in 4:
            var frac=[.06,.18,.44,.79][j]
            btn(["−","+",state,"Bắn thử"][j],Vector2(pad+space*frac,by+664),space*[.12,.12,.38,.31][j],["wide_view","near_view","polish","trial"][j] if j!=2 or d.rank[i]<5 else null,j==3,46,16)
        fit("Cần phải xoay · LB/RB zoom · X bắn" if g.controls.gamepad else ("Kéo để xoay   ·   Cuộn để thu phóng" if desktop else "Kéo để xoay"),Vector2(pad+space*.72,by+607),space*.52,15,MUTED)
        text_at(("★".repeat(d.rank[i])+"☆".repeat(5-d.rank[i]))+"    /    "+("Đang dùng" if i==d.hull else "Xem trước"),Vector2(pad+14,by+607),16,IVORY,-1)
    elif tab==2:
        text_at(g.Book.OUTPOST[g.ward],Vector2(pad+10,by+660),26,GOLD,-1)
    elif tab in [5,6,7] and not (tab==6 and g.sub==1 and d.charts):
        var caption=["ĐANG TRANG BỊ","HỒ SƠ THUYỀN TRƯỞNG","ĐIỀU KHIỂN"][tab-5]
        var display=[g.Book.RELIC[d.relic] if d.relic>=0 else "Chưa có cổ vật","%d trận thắng   ·   %d tàu đã hạ"%[d.wins,d.kills],"Tay cầm" if g.controls.gamepad else ("Bàn phím và chuột" if desktop else "Cảm ứng")][tab-5]
        tracked(caption,Vector2(pad+20,by+589),14,GOLD)
        typeface(display,Vector2(pad+20,by+639),26,PAPER,-1)


func inventory(i):
    var x=g.item()
    act("Rèn trang bị   •   90 vàng",167,"forge",true)
    for k in 6:
        btn(g.Book.SLOT[k],Vector2(pad+46+91*k,by+643),84,["gear_slot",k] if d.wear[k]!=-1 else null,x!=null and d.wear[k]==x.id,51,18)
    cargo_hold()
    if not x:
        info("Chưa có trang bị",326)
        return
    act("‹",261,["index",posmod(i-1,d.bag.size())],false,84,-259)
    act("›",261,["index",(i+1)%d.bag.size()],false,84,259)
    info("%d/%d    %s +%d    •    %s"%[i+1,d.bag.size(),g.Book.SLOT[x.slot],x.lvl,g.Book.RARE[x.tier]],254,24,Color(RARITY[x.tier]))
    var subs=[]
    for stat in x.sub:subs.append(g.Book.ATTR[stat]+" +2")
    var count=0
    for piece in d.bag:
        if piece.id in d.wear and piece.set==x.set:count+=1
    info(g.Book.ATTR[x.slot]+" +%d%%   •   Bộ "%(4+x.tier*4+x.lvl)+g.Book.CLAN[x.set]+"   %d/6"%count,313,21,GOLD)
    info("   •   ".join(subs) if subs else "Chưa có dòng phụ",354,20)
    info("Đỏ +15%   /   "+["Đạn xuyên mỗi 3 giây","Khiên 15 giây đầu trận","Khiên mỗi 25 tàu","Né kích hoạt cuồng nộ","+2 lần đổi bài","+50% công khi trùm vào pha 3"][x.slot] if x.tier==5 else "Mỗi 2 món cùng bộ tăng 10% "+g.Book.ATTR[x.set],395,18,GRAY)
    pair("Tháo" if x.id in d.wear else "Trang bị","Mở khóa" if x.locked else "Khóa",461,"wear","lock",0)
    pair("Nâng   •   %d vàng"%g.book.equipment_cost(x) if x.lvl<20 else "Tối đa","Đổi dòng   •   45 vàng",535,"upgrade" if x.lvl<20 else null,"roll" if x.tier and not x.locked else null,-1)
    pair("Ghép 3 món cùng phẩm","Rã   •   +%d vàng"%((x.tier+1)*30),609,"fuse" if not x.locked and x.tier<5 else null,"scrap" if not x.locked and not x.id in d.wear else null,-1)
    info("Ghép tiêu hao 2 món chưa khóa, chưa trang bị theo thứ tự kho.",665,17,GRAY)

func crew(i):
    crew_deck(i)
    info(g.Book.CLAN[i%6]+"   •   "+str(d.crew.get(i,0))+" sao    /    "+g.Book.SPECIAL[i],402,21,GOLD)
    var team=[]
    for id in d.team:team.append(("★ " if id==d.team[0] else "")+g.Book.CREW[id])
    info("    /    ".join(team) if team else "Một thuyền trưởng và bốn thủy thủ",440,20,ICE)
    pair((("Mời" if not i in d.crew else "Nâng")+"   •   %d vàng"%g.book.crew_cost(i)) if d.crew.get(i,0)<5 else "Tối đa","Rút miễn phí" if d.free else "Rút   •   15 KC",502,"buy" if d.crew.get(i,0)<5 else null,"pull")
    pair("Rời đội" if i in d.team else "Vào đội","Làm thuyền trưởng",578,"crew" if i in d.crew and d.clear>=4 else null,"captain" if i in d.team else null,-1)
    var tier=g.book.synergy()[i%6]
    info(("Cộng hưởng %d   •   "%(tier*2)+["Giáp","Chiến lợi phẩm","Hút máu","Đóng băng","Tốc bắn","Hộ vệ"][i%6]+"   •   " if tier else "Mở đội ở 1-4    •    Cộng hưởng 2/4 người ở 1-9    •    ")+"Rút có 15% ra tàu",650,18,GRAY)

func journal():
    row(["Nhiệm vụ","Lịch sử","Sổ tay","Vô tận"],163,"sub",g.sub,0,65,4)
    match g.sub:
        0:
            var tasks=g.book.missions()
            for i in range(g.chapter_page*7,min(tasks.size(),g.chapter_page*7+7)):
                var t=tasks[i]
                var ok=i in d.claimed
                var ready=not ok and t[1]>=t[2]
                var center=Vector2(bx,by+229+55*(i%7))
                var rect=Rect2(center-Vector2(297,24),Vector2(594,48))
                if ready:
                    plate(rect,true)
                    buttons.append([rect,["mission",i]])
                var base=center+Vector2(-279,16)
                var tone=INK if ready else (MUTED if ok else PAPER)
                fit(t[0],center+Vector2(-279,-2),308,17,tone,-1)
                fit("%d / %d"%[mini(t[1],t[2]),t[2]],center+Vector2(85,-2),126,15,tone)
                fit("Đã nhận" if ok else ("Nhận %d KC" if ready else "+%d KC")%t[3],center+Vector2(274,-2),127,16,INK if ready else GOLD,1)
                if not ready:
                    line(base,base+Vector2(552,0),Color("68999255"),2.)
                    if t[1]:line(base,base+Vector2(552*minf(1.,float(t[1])/t[2]),0),BRASS if ok else ICE,2.)
            row(["Hành trình","Thử thách","Sưu tập"],628,"chapter_page",g.chapter_page)
        1:
            for i in d.history.size():
                if i<d.charts.size():act(d.history[i],226+i*46,["index",i],g.index==i,588,0,46)
                else:info(d.history[i],226+i*46,17,MUTED)
            if g.index<d.charts.size():voyage_log(d.charts[g.index])
            elif d.history:info("Các trận từ bản 3.1 sẽ có hải đồ.",677,15,MUTED)
            if not d.history:info("Chưa có trận hoàn tất",320)
        3:
            info("VÔ TẬN   /   5 HẢI TRÌNH DÀI NHẤT",245,25,GOLD)
            if not d.records:info("Hạ trùm ở ải cuối chương để mở Vô tận.",342)
            for i in d.records.size():info("#%d      •      "%(i+1)+time_label(d.records[-1-i]),320+58*i,24,ICE)
        2:
            row(["Tiến hóa","Tổ hợp","Bí mật","Sự kiện"],230,"chapter_page",g.chapter_page,0,61,4)
            match g.chapter_page:
                0:
                    for i in 8:info("%s 8 + %s   ›   %s"%[g.NAMES[i],g.NAMES[g.PARTNER[i]],g.EVO[i]],297+i*47,21,GOLD if i in d.evolutions else GRAY)
                1:
                    for i in 8:info("%s + %s   ›   %s"%[g.NAMES[g.CONDITIONS[i][0]],g.NAMES[g.CONDITIONS[i][1]],g.RECIPES[i]],297+i*47,21,GOLD if i in d.combinations else GRAY)
                2:
                    for i in 5:info((g.SECRET[i] if i in d.secrets else "???")+"   /   "+g.RIDDLES[i],315+i*68,23,GOLD if i in d.secrets else GRAY)
                3:
                    for i in 12:fit(g.EVENTS[i],Vector2(bx-150+i%2*300,by+307+int(i/2)*58),283,21,GOLD if i in d.log else GRAY)

func time_label(seconds):
    return "%d:%02d"%[int(seconds/60.),int(seconds)%60]

func bar(p,w,value,color,h=10):
    panel(Rect2(p,Vector2(w,h)),h/2,INK,Color("aacbba"))
    draw_rect(Rect2(p+Vector2(3,3),Vector2((w-6)*clamp(value,0.,1.),h-6)),color)

func marker(p,label,color):
    var screen=g.project(p)
    var spot=screen.clamp(Vector2(pad+60,150),bounds-Vector2(pad+65,90))
    var angle=(screen-c).angle()
    ring(spot,19,color,3)
    draw_set_transform(spot,angle)
    poly([-6,-9,11,0,-6,9,-1,0],color)
    draw_set_transform(Vector2.ZERO)
    text_at(label,spot-Vector2(0,35),18,color)

func water_fx():
    weather_fx()
    for x in r.loot:
        if r.time-x.get("dropped",-1.)<.46 or g.tides.covered(x.p):continue
        var p=g.project(x.p,.4+.14*sin(g.clock*3.+x.p.x))
        var color=Color(["70ffb9","9dff62","c788ff","ff5c42","72e0fe","ff9438","bafaff","ffcb58"][x.id])
        if x.id==7:
            ring(p,27,GOLD,2)
            continue
        var size=7. if x.id==0 else 17.
        sprite(10,p,size*4,Color(color,.29))
        draw_circle(p,size+2,INK)
        draw_circle(p,size,color)
        if x.id:fit(["","+","H","B","K","×2","B"][x.id],p,30,19,INK)
        else:draw_circle(p-Vector2(2,2),3,IVORY)
    if r.event:
        var ev=r.event
        var cue="Hạ đội canh" if ev.get("defenders",[]) else g.objective(ev.id)
        if ev.id in [3,4]:cue+="   %.1fs"%ev.hold
        marker(ev.p,cue+"  ·  %ds"%ceili(ev.end-r.time),GOLD)
    if r.hunt and r.tracks:
        marker(r.tracks[0],"Dấu vết   %d / 3"%(1+r.clues),ICE)
    if r.has("beacon"):
        line(g.project(g.player.p),g.project(r.beacon),Color("62fffaaa"),3.)
        marker(r.beacon,"Đến hải đăng",ICE)


func battle():
    shade(Rect2(0,0,bounds.x,115),Color("050d1296"),true)
    var health=float(max(0,g.player.hp))/g.player.max
    var p=Vector2(pad+10,28)
    var boost=[-1,0,3][d.get("hud_size",1)]
    text_at("Cấp "+str(r.level),p,15+boost,OCHRE,-1,0)
    text_at(str(g.player.hp)+"  /  "+str(g.player.max),p+Vector2(201,0),14+boost,PAPER,1,0)
    for i in 2:
        var stripe=Rect2(p+Vector2(0,16+10*i),Vector2(201,5-i*2))
        draw_rect(stripe,Color("0c1718dd"))
        stripe.size.x*=health if not i else min(1.,r.xp/g.need())
        if stripe.size.x>0:draw_rect(stripe,(Color("de5947") if health<.27 else Color("95caad")) if not i else OCHRE)
    var total=0.
    var hp=0.
    for e in g.enemies:
        if e.boss:
            total+=e.max
            hp+=e.hp
    var label="Tập lái" if r.intro else (g.book.stage(r.n)+"    •    "+time_label(max(0,ceili(r.limit-r.time))))
    if r.hunt:label="Săn trùm    •    "+time_label(max(0,ceili(r.limit-r.time)))
    if r.endless:label="Vô tận    •    "+time_label(r.extra)
    if total>0:label=g.Book.BOSSES[r.zone] if r.block<10 else "Bóng của thuyền trưởng"
    typeface(label,Vector2(c.x,30),(21 if total else 17)+boost,PAPER)
    if total>0:
        draw_rect(Rect2(c.x-152,51,304,6),INK)
        draw_rect(Rect2(c.x-151,52,302*hp/total,4),Color("df765c"))
        for split in [.15,.4,.7]:draw_rect(Rect2(c.x-152+302*split,50,3,8),NIGHT)
    for j in 2:
        var pt=Vector2(bounds.x-pad-38-j*(108 if desktop else 55),33)
        if desktop:
            keycap(("Start" if not j else "Y") if g.controls.gamepad else ("Esc" if not j else g.controls.name_of(g,5).left(5)),pt-Vector2(26,0),43)
            text_at("Dừng" if not j else "Hải đồ",pt+Vector2(17,0),13,PAPER)
        else:badge(6 if not j else 5,pt,30,PAPER)
        buttons.append([Rect2(pt-Vector2(47 if desktop else 25,24),Vector2(91 if desktop else 50,48)),["pause","map"][j]])
    if r.start and not r.intro:salvo_status()
    var x=pad+14
    for j in 5:
        var key=["shield","fury","freeze","slow","light"][j]
        if not g.buff(key):continue
        var center=Vector2(x,80)
        draw_circle(center,13,Color("021d29c8"))
        draw_arc(center,12,-PI/2,-PI/2+TAU*clamp((r.timer[key]-r.time)/[5.,10.,5.,2.,12.][j],.02,1.),20,ICE,2.,true)
        emblem([15,1,4,6,13][j],center,.51)
        x+=33
    sea_chart()
    if not r.start:
        var message="Tàu tự bắn. Lái vào rương vàng để lên cấp." if r.intro else ("Theo dấu xanh để làm yếu trùm" if r.hunt else g.Book.RULES[r.n%10])
        shade(Rect2(0,bounds.y-188,bounds.x,188),Color("02080bf7"),true,true)
        typeface(("Cần trái" if g.controls.gamepad else " ".join(g.d.keys.slice(0,4).map(func(k):return OS.get_keycode_string(k))))+"    /    Lái tàu" if desktop else "Kéo để lái",Vector2(c.x,bounds.y-103),24,PAPER)
        text_at(message,Vector2(c.x,bounds.y-66),19,IVORY)
    if not desktop and (not r.start or fingers[0]>=0):
        var stick_pos=left+g.steer*46
        draw_circle(left,60,Color("06273c36"))
        ring(left,60,Color("ffebaf94"),1.8)
        sprite(9,stick_pos,77,Color(1,1,1,.82))

func cards():
    ribbon(c-Vector2(0,278),345,"LÊN CẤP   "+str(r.level),27)
    text_at("Chọn nâng cấp cho chuyến đi",c-Vector2(0,222),16,MUTED)
    for j in 3:
        var pos=c+Vector2((j-1)*340,0)
        var card=r.cards[j]
        var id=card[0]
        var color=Color(RARITY[card[1]])
        var rect=Rect2(pos-Vector2(157,194),Vector2(314,335))
        var chosen=rect.has_point(pointer) or nav==buttons.size()
        if chosen:
            pos.y-=5
            rect.position.y-=5
        draw_rect(rect.grow(5),Color("01070986"))
        draw_texture_rect(FOLIO,rect,false)
        draw_rect(rect.grow(1),color if chosen else Color(color,.55),false,2. if chosen else 1.)
        var art=Rect2(rect.position+Vector2(6,6),Vector2(302,138))
        var plate_id=mini(15,id) if id<16 else 0
        var cell=PAINTINGS.get_size()/4.
        var src=Rect2(Vector2(plate_id%4,int(plate_id/4))*cell+Vector2(5,20),cell-Vector2(10,40))
        draw_texture_rect_region(PAINTINGS,art,src,Color.WHITE if chosen else Color("e4e3dd"))
        shade(art,Color("03131bed"),true,true)
        if desktop:keycap(str(j+1),art.position+Vector2(22,21),25)
        buttons.append([rect,["cards",j]])
        var kind="Vũ khí" if id<4 else ("Kỹ năng" if id<8 else "Nội tại")
        fit(("Đã giữ" if card==r.hold else kind)+"   ·   "+g.Book.RARE[card[1]],pos-Vector2(0,74),260,16,color.lightened(.25))
        line(pos+Vector2(-150,-49),pos+Vector2(150,-49),Color(color,.66),1.2)
        typeface(g.NAMES[id] if id<16 else "Hỏa lực",pos-Vector2(0,19),26,PAPER)
        var gain="Bậc %d   →   %d"%[g.level(id),g.level(id)+1] if id<16 else "+%d%% sát thương"%(5+card[1]*2)
        fit(gain,pos+Vector2(0,13),280,16,GOLD)
        fit(g.DESC[id] if id<16 else "Cộng dồn vô hạn",pos+Vector2(0,45),281,17)
        divider(pos+Vector2(0,69),222)
        if id<8:
            fit(("Cấp 8 + "+g.NAMES[g.PARTNER[id]]) if d.clear>=5 else "Sau ải 1-5",pos+Vector2(0,90),264,15,MUTED)
            fit(g.EVO[id],pos+Vector2(0,115),264,17,ICE)
        else:fit("Hiệu lực trong chuyến đi",pos+Vector2(0,103),265,16,ICE)
        btn("Giữ",pos+Vector2(-82,174),147,["hold",j] if not r.held else null,false,50,19)
        btn("Loại",pos+Vector2(82,174),147,["ban",j] if r.seal else null,false,50,19)
    btn(("R    /    Đổi bài   ×" if desktop else "Đổi bài   ×")+str(r.redraw),c+Vector2(-149,270),280,"reroll" if r.redraw else null,true)
    btn("Bỏ qua   +15 vàng",c+Vector2(149,270),280,"skip")

func manifest():
    var origin=c-Vector2(212,0)
    compass_frame(Rect2(origin-Vector2(317,274),Vector2(634,548)))
    ribbon(origin-Vector2(0,239),348,"NHẬT KÝ TRẬN",25)
    fit(g.Book.SEAS[r.zone]+"   •   "+time_label(r.time)+"   •   Cấp "+str(r.level),origin-Vector2(0,182),550,24,PALE)
    fit("Hạ %d tàu     •     %d vàng     •     Đã giữ %d     •     %d sự kiện"%[r.kills,r.gold,r.safe,r.done],origin-Vector2(0,140),565,19)
    divider(origin-Vector2(0,107),525)
    var next=0
    for j in 16:
        if j>=8 and not g.level(j):continue
        var col=next%4
        var row_id=int(next/4)
        var pos=origin+Vector2(-207+col*138,-67+row_id*75)
        draw_circle(pos,23,Color("021624bf"))
        ring(pos,22,GOLD if g.level(j) else Color("4d696b"))
        if g.level(j)>0:
            emblem(j,pos,1.02)
            var name=g.NAMES[j] if j>=8 or not g.evolved(j) else g.EVO[j]
            fit(name+" "+str(g.level(j)),pos+Vector2(0,34),130,16,ICE if j>=8 else GOLD)
        else:fit("–",pos,38,19,MUTED)
        next+=1
    var extra=("%d tổ hợp    •    "%r.badges.size() if r.badges else "")+"Đâm %d lần   •   Khép vòng %d lần"%[r.rams,r.loops]
    if r.endless:extra="Vô tận   •   "+time_label(r.extra)+"   •   "+(g.CURSES[r.curse_id] if r.curse_id>=0 else "Chưa có lời nguyền")
    fit(extra,origin+Vector2(0,232),542,17,ICE)
    var controls=c+Vector2(325,0)
    compass_frame(Rect2(controls-Vector2(196,228),Vector2(392,456)))
    fit("TẠM DỪNG",controls-Vector2(0,164),322,28,GOLD)
    divider(controls-Vector2(0,125),274)
    btn("Tiếp tục",controls-Vector2(0,72),312,"pause",true,61)
    btn("Âm thanh   •   "+("Bật" if g.sound else "Tắt"),controls+Vector2(0,5),312,"sound")
    btn("Thu nhỏ",controls+Vector2(-80,74),150,"out",false,51,18)
    btn("Phóng to",controls+Vector2(80,74),150,"in",false,51,18)
    btn("Bỏ qua hướng dẫn" if r.intro else ("Về cảng đủ thưởng" if r.endless else "Rút lui"),controls+Vector2(0,155),312,"leave" if r.endless or r.intro else "confirm")

func modal():
    draw_rect(Rect2(Vector2.ZERO,bounds),Color("04090bc6"))
    if g.mode=="pause":
        manifest()
        if desktop:btn("Màn hình chính",c+Vector2(323,282),308,"cover",false,49)
        return
    if g.mode=="cards":
        cards()
        return
    bx=c.x
    by=c.y-360
    if g.mode in ["victory","result"] and not r.intro:
        bx=c.x+216
        after_action()
    compass_frame(Rect2(Vector2(bx,c.y)-Vector2(350,256),Vector2(700,512)))
    var title={"pause":"Tạm dừng","branch":"Chọn hướng nâng cấp","pact":"Khế ước biển sâu","shop":"Gặp gỡ trên biển","revive":"Tàu sắp chìm","victory":"Chinh phục hải vực","result":"Chiến thắng" if r.won else "Tàu đã chìm","confirm":"Rời trận?"}.get(g.mode,"")
    if g.mode=="result":
        if r.intro:title="Chào thuyền trưởng!"
        elif r.endless and r.won:title="Hoàn tất Vô tận"
        elif not r.won and g.player.hp>0:title="Đã rút lui"
    ribbon(Vector2(bx,by+156),425,title.to_upper(),26)
    match g.mode:
        "confirm","revive":
            var kept=int(.5*r.gold) if r.endless else r.safe+int(.5*(r.gold-r.safe))
            info("Giữ %d / %d vàng nếu rời trận"%[kept,r.gold],268,23)
            if g.mode=="revive":
                info("Chỉ được hồi sinh một lần    •    Có %d KC"%d.gem,330,21,ICE)
                act("Hồi sinh   •   "+("Cổ vật" if d.relic==0 else "10 KC"),422,"revive",true)
            else:act("Quay lại",422,"cancel",true)
            act("Kết thúc trận" if g.mode=="revive" else "Chấp nhận rút lui",513,"leave")
        "victory","result":
            var report=r.report if g.mode=="victory" else g.result
            if r.won and not r.intro and not r.endless and not r.hunt:
                honors(Vector2(bx,by+224),1+int(not r.revived)+int(r.done>0))
                report=[report[0],report[1].replace("★","").strip_edges()]
            else:badge(8 if r.won else 14,Vector2(bx,by+224),67)
            info(report[0],276,20)
            if g.mode=="result" and not r.intro:
                info("Hạ %d tàu    •    %s    •    Cấp %d    •    %d sự kiện"%[r.kills,time_label(r.time),r.level,r.done],333,21,ICE)
                if report[1].strip_edges()!="":info(report[1],382,21,GOLD)
                else:info("Liên hạ cao nhất   ×%d     /     %d loạt Bão pháo"%[r.record_streak,r.salvos],381,17,GOLD)
            else:info(report[1],329,22,ICE)
            if g.mode=="victory":
                info("Đã cất thưởng chiến dịch. Có thể rút bất cứ lúc nào.",385,20)
                act("Đi tiếp   •   Vô tận",459,"endless",true)
            elif not r.intro and not r.endless:
                if r.won and not r.hunt and r.n<79:pair("Chơi lại","Ải kế   •   "+g.book.stage(r.n+1),438,"retry","advance")
                else:act("Chơi lại",445,"retry")
            act("Về cảng",526,"home",g.mode!="victory" and (not r.won or r.intro or r.hunt or r.endless))
        "branch":
            info(g.NAMES[r.branch_id]+"   •   Bậc 4",237,24,ICE)
            for j in 3:act(((str(j+1)+"    /    ") if desktop else "")+g.PATH_NAMES[r.branch_id][j]+"   •   "+g.PATH_DESC[r.branch_id][j],320+j*90,["branch",j])
        "pact":
            for j in 3:act(["+150% phép   /   Giảm nửa máu tối đa","Hai hộ vệ   /   Cấm hồi máu","+55% sát thương   /   Địch đến dày hơn"][j],263+81*j,["pact",j])
            act("Từ chối",522,"pause")
        "shop":
            info(g.EVENTS[r.shop],247,23,ICE)
            var lines={5:["Hồi 60 máu và khiên 14 giây","Đổi 22% máu tối đa lấy +22% công"],6:["Sửa tàu   •   30 vàng","Lấy 65 vàng và gọi tinh anh"],9:["Thêm một lần đổi bài và 35 vàng","Lấy 120 vàng và đánh đàn cá mập"]}[r.shop]
            act(lines[0],330,["shop",1] if r.shop!=6 or r.gold>=30 else null)
            act(lines[1],416,["shop",2])
            act("Bỏ qua",505,["shop",0])

func _draw():
    buttons.clear()
    if not g or not g.player:return
    c=bounds*.5
    d=g.d
    r=g.r
    if g.trial:
        trial_panel(g.trial)
        return
    if hud_hidden and g.mode=="play" and not cover and not g.reveal and g.finale<=0.:
        if g.wildlife.rain>.015 and r.zone!=3:downpour(g.clock,g.wildlife.rain)
        return
    if g.reveal:
        arrival()
        return
    if not cover:lanterns()
    if cover:front()
    elif g.mode=="home":port()
    else:
        if g.finale<=0.:water_fx()
        world_overlay()
        if g.finale>0.:
            shade(Rect2(0,0,bounds.x,110),Color("080e11d8"),true)
            if d.cinema:
                var bars=44.*smoothstep(0.,.36,min(g.finale,g.finish_length-g.finale))
                draw_rect(Rect2(0,0,bounds.x,bars),Color("061013ed"))
                draw_rect(Rect2(0,bounds.y-bars,bounds.x,bars),Color("061013ed"))
            typeface("Đã hạ "+g.Book.BOSSES[r.zone],Vector2(c.x,78),25,GOLD)
        elif g.mode=="play":
            battle()
            if g.meter.enabled:
                var line=g.meter.label if g.meter.label else "Đang đo…"
                var w=minf(386.,bounds.x-2.*pad)
                draw_rect(Rect2(c.x-w*.5,68,w,27),Color("041420e6"))
                fit(line,Vector2(c.x,81),w-12,15,ICE)
        else:modal()
    if fade>0. and g.d.shake:draw_rect(Rect2(Vector2.ZERO,bounds),Color(.02,.06,.08,.30*pow(fade/.18,2)))
    if desktop or g.controls.gamepad:
        var over=false
        for k in buttons.size():
            var rect=buttons[k][0]
            if rect.has_point(pointer):over=true
            if k==nav:
                draw_rect(rect.grow(-1.),Color("e7cc8940"),false,1.5)
                line(Vector2(rect.position.x+6,rect.end.y-2),rect.end-Vector2(6,2),OCHRE,1)
        Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if over else Input.CURSOR_ARROW)
    if not cover and g.remaining>0 and g.mode in ["play","home","revive"]:
        var p=Vector2(c.x,87 if g.mode=="play" else bounds.y-125)
        text_at(g.notice,p,19,GOLD)


func emblem(id,p,s):
    draw_set_transform(p,0.,Vector2.ONE*s)
    match id:
        0,5,7,9,12:
            icon({0:0,5:3,7:"boat",9:1,12:2}[id],p,s)
        1:poly([-1,-17,-12,2,-2,2,-7,17,13,-5,3,-5,10,-17],GOLD)
        2:
            poly([-12,11,-15,-2,-9,1,-7,-12,-3,-7,13,-17,8,-1,14,-4,9,11,0,16],Color("f25a25"))
            poly([-8,11,1,-6,2,4,7,1,6,12,0,15],GOLD)
        3:
            for i in 8:
                var v=Vector2.from_angle(i*PI/4.)
                line(v*10,v*15,BRASS,3)
                draw_circle(v*15,2.3,GOLD)
            ring(Vector2.ZERO,10,GOLD,3)
            draw_circle(Vector2(-3,-3),3,IVORY)
        4:
            for i in 6:
                var v=Vector2.from_angle(i*PI/3.)
                line([0,0],v*16,ICE,2.3)
                for j in [-1,1]:line(v*8,v*12+v.orthogonal()*j*4,ICE,2)
        6:
            for j in 3:
                var y=j*9-10
                for k in 2:draw_arc(Vector2(-8+k*16,y),8,0.,PI,12,ICE,3.,true)
        8:
            for q in [Vector2(-8,5),Vector2(8,5),Vector2(0,-8)]:
                draw_circle(q,6.8,BRASS)
                draw_circle(q-Vector2(2,2),2,IVORY)
        10:
            draw_arc(Vector2.ZERO,11,0.,PI,24,RED,8,true)
            for x in [-11,11]:
                line([x,0],[x,-9],RED,8)
                line([x,-10],[x,-16],IVORY,8)
        11:
            for j in [-1,1]:poly([j,-8,j*14,-13,j*14,9,j,14],IVORY)
        13,14:
            for j in (1 if id==13 else 3):
                var x=0 if id==13 else (j-1)*11
                var y=0 if j==0 else 7
                var radius=10 if id==13 else 5
                draw_circle(Vector2(x,y),radius,ICE if id==14 else GOLD)
                poly([x-radius,y,x,y-radius*2,x+radius,y],ICE if id==14 else GOLD)
        15:
            poly([0,-16,14,-11,11,6,0,16,-11,6,-14,-11],GOLD)
            poly([0,-11,9,-7,7,4,0,10],SEA)
        _:icon("in",p,s)
    draw_set_transform(Vector2.ZERO)


func weather_fx():
    for e in g.enemies:
        if e.ice>0 and e.get("egg",false) and not e.get("reborn",false):
            text_at("Trứng lửa  %.1fs"%(e.ice*.5),g.project(e.p,3.),20,GOLD)
    for ember in r.embers:
        for i in 16:
            var p=g.project(ember[0]+Vector2.from_angle(i*2.4)*(.23*i),.25)
            sprite(10,p,15.+6.*sin(g.clock*7.+i),Color("ff8c3dcc"))
    if r.zone in [3,4] and d.quality>0:
        for i in d.quality*37:
            var pos=Vector2(fposmod(i*357.+g.clock*49.+sin(g.clock+i)*19,bounds.x),fposmod(i*137.+g.clock*(52. if r.zone==3 else -77.),bounds.y))
            draw_circle(pos,1+i%3,Color("edfeffb2") if r.zone==3 else Color("ffb447c4"))
    if r.fog or g.buff("mist"):
        for side in [-1,1]:
            for i in 12:
                var point=Vector2(c.x+side*(c.x-i*9.),i*bounds.y/11.+22*sin(i+g.clock))
                sprite(10,point,520.,Color("cad9fa19"))
    if r.flow.length()>.25:
        var origin=Vector2(bounds.x-pad-100,141)
        draw_set_transform(origin,r.flow.angle())
        poly([-22,-3,5,-3,5,-9,23,0,5,9,5,3,-22,3],ICE)
        draw_set_transform(Vector2.ZERO)
        text_at("Dòng chảy",origin+Vector2(0,29),16)

const BADGES=preload("res://art/engraving.svg")
const COPPER=Color("be803d")
const PALE=Color("e1c394")
const ROPE=Color("f5c775")
const ABYSS=Color("062033")
const TRIM=Color("553222")
const TEAL=Color("126073")
const MUTED=Color("a7b1af")

func badge(id,point,side=55.,shade=OCHRE):
    var uv=Rect2(200*(id%4),200*int(id/4.),200,200)
    var corner=point-Vector2.ONE*side*.5
    draw_texture_rect_region(BADGES,Rect2(corner+Vector2(0,3),Vector2.ONE*side),uv,Color("0013238c"))
    draw_texture_rect_region(BADGES,Rect2(corner,Vector2.ONE*side),uv,shade)

func rosette(p,size,opacity=.1):
    var v=Color(PALE,opacity)
    ring(p,size,v,1.5)
    ring(p,size*.86,v)
    for j in 48:
        var u=Vector2.from_angle(TAU*j/48.)
        line(p+u*size,p+u*size*(.81 if j%3==0 else .94),v,1.5)
    for j in 8:
        var scale_by=size*(.59 if j%2 else 1.13)
        draw_set_transform(p,j*PI/4.,Vector2.ONE*scale_by)
        draw_colored_polygon(PackedVector2Array([Vector2.ZERO,Vector2(.155,-.19),Vector2(0,-1)]),v)
        draw_set_transform(Vector2.ZERO)
        var u=Vector2.from_angle(j*PI/4.)
        line(p+u*scale_by,p+u.orthogonal()*scale_by*.15,v)
        line(p+u*scale_by,p-u.orthogonal()*scale_by*.15,v)

func gem_at(p,size,col=GOLD):
    draw_set_transform(p)
    poly([0,-size,size,0,0,size,-size,0],col)
    draw_set_transform(Vector2.ZERO)

func bevel(rect,cut,fill_col,border,width=1.5):
    var a=rect.position
    var b=rect.end
    var pts=PackedVector2Array([Vector2(a.x+cut,a.y),Vector2(b.x-cut,a.y),Vector2(b.x,a.y+cut),Vector2(b.x,b.y-cut),Vector2(b.x-cut,b.y),Vector2(a.x+cut,b.y),Vector2(a.x,b.y-cut),Vector2(a.x,a.y+cut)])
    draw_colored_polygon(pts,fill_col)
    if width>0:
        pts.append(pts[0])
        draw_polyline(pts,border,width,true)

func honors(center,count):
    for side in [-1.,1.]:
        draw_line(center+Vector2(108*side,0),center+Vector2(172*side,0),Color("ae905563"),1.5,true)
        gem_at(center+Vector2(105*side,0),3.,OCHRE)
    for j in 3:
        var on=j<count
        var t=smoothstep(.0,.38,results_age-.15*j) if g.d.cinema and on else 1.
        var pos=center+Vector2(65*(j-1),(-4 if j==1 else 3)+8*(1.-t))
        var radius=(31. if j==1 else 25.)*(.78+.22*t+.18*sin(t*PI))
        var vertices=PackedVector2Array()
        for k in 10:
            vertices.append(pos+Vector2.from_angle(-PI/2.+k*PI/5.)*radius*(1. if k%2==0 else .475))
        for k in 10:
            var shade_color=[Color("fff2bc"),Color("edc369"),Color("cc8a3e"),Color("a46932")][(k+int(k%2==0)*2)%4]
            var col=Color("253740").lerp(shade_color,t if on else 0.)
            draw_colored_polygon(PackedVector2Array([pos,vertices[k],vertices[(k+1)%10]]),col)
        vertices.append(vertices[0])
        draw_polyline(vertices,GOLD if on else Color("526365"),1.3,true)

# The circular cut keeps the four-by-two painted atlas independent of its backdrop.
func seal(id,p,diameter,tint=Color.WHITE):
    var pts=PackedVector2Array()
    var uv=PackedVector2Array()
    var mid=Vector2((id%4+.5)/4.,(int(id/4)+.5)/2.)
    for j in 48:
        var ray=Vector2.from_angle(TAU*j/48.)
        pts.append(p+ray*diameter*.5)
        uv.append(mid+ray*Vector2(.122,.244))
    draw_circle(p+Vector2(0,2),diameter*.5+1,Color("020c15aa"))
    draw_colored_polygon(pts,tint,uv,SEALS)
    ring(p,diameter*.49,Color(OCHRE,tint.a),1.)

func plate(rect,hot=false,active=true):
    var box=rect.grow(-3)
    var hover=active and (rect.has_point(pointer) or nav==buttons.size())
    var accent=OCHRE if hover else Color("729ea390")
    var cut=minf(9.,box.size.y*.18)
    if hot:
        bevel(box,cut,Color("f7d591") if hover else Color("d4a458"),Color("ffe4a6"),1.25)
        shade(box.grow(-4),Color("fff5ca9a"),true)
        shade(box.grow(-4),Color("9a5d2635"),true,true)
        bevel(box.grow(-3),cut*.72,Color.TRANSPARENT,Color("663613bb"),1.)
        if box.size.x>215 and box.size.y>=48:
            for k in [-1,1]:gem_at(box.get_center()+Vector2(k*(box.size.x*.5-14),0),2.6,Color("714321"))
    elif active:
        bevel(box,cut,Color("175364e8") if hover else Color("0c2c3bc7"),accent,1.)
        shade(box.grow(-4),Color("65ddca29" if hover else "66bcb91b"),true)
        if hover:bevel(box.grow(-3),cut*.66,Color.TRANSPARENT,Color("ffcf7859"),1.)
    else:
        bevel(box,cut,Color("06172487"),Color("87988637"),1.)

func compass_frame(rect):
    for i in [12.,8.,4.]:draw_rect(rect.grow(i),Color("00091134"))
    draw_texture_rect(FOLIO,rect,false)

func divider(p,width):
    for side in [-1,1]:
        line(p+Vector2(10*side,0),p+Vector2(width*.5*side,0),FAINT,1)
    gem_at(p,4,OCHRE)
    for k in [-1,1]:
        line(p+Vector2(k*9,0),p+Vector2(k*minf(52.,width*.38),0),OCHRE,1.)
        gem_at(p+Vector2(k*width*.5,0),2,BRASS)

func ribbon(p,w,label,fs=22):
    typeface(label,p,fs,OCHRE)
    divider(p+Vector2(0,fs*.94),w)

func coin_bar(pos):
    for j in 2:
        var pt=pos+Vector2(j*144,0)
        badge(9+j,pt,22,OCHRE if not j else ICE)
        text_at(str(d.gold if j==0 else d.gem),pt+Vector2(20,0),16,PAPER,-1,0)

func setting_toggle(label,offset,y,action,enabled,w=294.):
    var mid=Vector2(bx+offset,by+y)
    var rect=Rect2(mid-Vector2(w*.5,27),Vector2(w,54))
    var over=rect.has_point(pointer) or nav==buttons.size()
    if over:shade(rect,Color("50cabc32"))
    buttons.append([rect,action])
    var tick=Vector2(rect.end.x-23.,mid.y)
    line(rect.position+Vector2(4,53),rect.end-Vector2(4,1),Color("e8c78d51"),1.)
    fit(label,rect.position+Vector2(10,27),w-94,17,PAPER if enabled else MUTED,-1)
    ring(tick,10.,OCHRE if enabled else MUTED,1.3)
    if enabled:gem_at(tick,6,OCHRE)
    text_at("Bật" if enabled else "Tắt",tick-Vector2(21,0),15,OCHRE if enabled else MUTED,1,0)

func choices():
    var ctrl=g.controls
    if ctrl.bindings:
        info("PHÍM TRONG TRẬN",152,17,OCHRE)
        for j in 8:
            var waiting=j==ctrl.listening
            act(ctrl.LABELS[j]+"   ·   "+("Nhấn phím…" if waiting else ctrl.name_of(g,j)),214+int(j/2)*68,["bind",j],waiting,292,(-154 if j%2==0 else 154),54)
        info(ctrl.note if ctrl.note else "Chọn một lệnh rồi nhấn phím mới. Phím trùng sẽ đổi chỗ.",461,16,GOLD)
        info("Cần trái lái    ·    Cần phải ngắm    ·    A bắn    ·    Y hải đồ",505,17,PAPER)
        info("LB / RB  thu phóng    ·    Start tạm dừng    ·    B trở về",538,16,MUTED)
        info("D-pad chọn    ·    A xác nhận    ·    X đổi thẻ",569,16,MUTED)
        pair("Khôi phục mặc định","Xong",638,"reset_keys","return",1)
        return
    if desktop:
        act("Kết xuất  ·  "+["Tự động","100%","125%","150%"][d.density],149,"density",false,294,-153,42)
        act("MSAA  ·  "+["Tự động","2×","4×","8×"][d.samples],149,"samples",false,294,153,42)
    else:setting_toggle("Tự chỉnh độ phân giải",0,149,"adaptive",d.adaptive,560.)
    row(["Thấp","Vừa","Cao","Tối đa"],205,"quality",d.quality,0,62,4)
    if desktop:
        setting_toggle("Toàn màn hình",-153,271,"fullscreen",get_window().mode==Window.MODE_FULLSCREEN)
        act("Giới hạn   ·   "+str([30,60,90,120][d.cap])+" FPS",271,"limit",false,294,153,47)
    elif not cover:act("Thử tải    ·    20 giây",271,"sea_trial",false,600,0,50)
    setting_toggle("Âm thanh",-153,340,"sound",d.sound)
    act("−",340,"audio_down",false,56,33)
    info_at(str(d.volume)+"%",Vector2(bx+153,by+333))
    var start=Vector2(bx+73,by+355)
    line(start,start+Vector2(160,0),Color("517681"),3.)
    if d.volume>0:line(start,start+Vector2(1.6*d.volume,0),OCHRE,3.)
    gem_at(start+Vector2(d.volume*1.6,0),4,OCHRE)
    act("+",340,"audio_up",false,56,273)
    setting_toggle("Số sát thương",-153,407,"labels",d.labels)
    setting_toggle("Chuyển cảnh",153,407,"motion",d.shake)
    setting_toggle("Chớp sáng",-153,474,"visual_light",d.flashes)
    setting_toggle("Cảnh trùm",153,474,"cinema",d.cinema)
    if desktop:pair("Nhạc nền   ·   "+str(d.music)+"%","Phím và tay cầm",558,"music","bindings",-1)
    else:act("Nhạc nền   ·   "+str(d.music)+"%",558,"music")
    var sizing="Giao diện trận   ·   "+["Nhỏ","Vừa","Lớn"][d.get("hud_size",1)]
    if desktop and not cover:
        act(sizing,636,"hud_size",false,215,-193)
        act("Thử tải · 20 giây",636,"sea_trial",false,178,14)
        act("Màn hình chính",636,"cover",false,185,207)
    else:pair(sizing,"Đo FPS   ·   "+("Bật" if g.meter.enabled else "Tắt"),635,"hud_size","meter",-1)
    if desktop:info("F9   Đo FPS      ·      F10   Ẩn hoặc hiện giao diện",679,14,MUTED)

func info_at(s,pt):
    text_at(s,pt,16,PAPER,0,0)

func front():
    var art=TITLE_ART.get_size()
    var size=art*max(bounds.x/art.x,bounds.y/art.y)
    draw_texture_rect(TITLE_ART,Rect2((bounds-size)*Vector2(.43,.43),size),false)
    shade(Rect2(0,0,bounds.x*.59,bounds.y),Color("040e14cf"))
    shade(Rect2(0,bounds.y-130,bounds.x,130),Color("03090dc7"),true,true)
    var origin=Vector2(clampf(bounds.x*.067,72.,155.),c.y-220)
    var gold=Color("ffcf80")
    var pearl=Color("fff2d4")
    var mid=origin.x+188
    var crest=Vector2(mid,origin.y-18)
    rosette(crest,36,.91)
    for k in [-1,1]:
        line(crest+Vector2(k*46,0),crest+Vector2(k*177,0),gold,1.)
        gem_at(crest+Vector2(k*180,0),3,gold)
    for j in 2:
        var title="SAN HÔ" if j else "HẢI CHIẾN"
        var loc=Vector2(mid,origin.y+(149 if j else 65))
        var fs=86 if j else 63
        typeface(title,loc+Vector2(1.5,4),fs,Color("000913bf"))
        typeface(title,loc,fs,gold if j else pearl)
    divider(Vector2(mid,origin.y+211),345)
    if leaf:
        bx=bounds.x-374+slide()
        by=c.y-360
        draw_rect(Rect2(Vector2.ZERO,bounds),Color("03090d78"))
        compass_frame(Rect2(bx-331,by+16,662,688))
        seal(7 if leaf==1 else 0,Vector2(bx-253,by+69),52)
        typeface(DESKTOP_LABELS[leaf],Vector2(bx-212,by+70),33,PAPER,-1)
        act("Esc   /   Trở về",72,"return",false,155,210,49)
        divider(Vector2(bx,by+112),565)
        if leaf==1:choices()
        else:
            var keys=[" ".join(g.d.keys.slice(0,4).map(func(k):return OS.get_keycode_string(k))),"Chuột trái","Cuộn chuột",g.controls.name_of(g,5),"Esc","1   2   3",g.controls.name_of(g,7),"M","F11","1 – 8",g.controls.name_of(g,4)+" / Phải"]
            var labels=["Lái tàu, tự động khai hỏa","Giữ và kéo để lái","Thu nhỏ hoặc phóng to","Bật hoặc tắt hải đồ","Tạm dừng, trở về","Chọn thẻ, chọn nhánh","Đổi bộ thẻ","Bật hoặc tắt âm thanh","Toàn màn hình","Chuyển khu vực ở cảng","Bão pháo tự ngắm / giữ để ngắm"]
            for i in keys.size():
                var p=Vector2(bx-270,by+152+48*i)
                fit(keys[i],p,166,16,OCHRE,-1)
                text_at(labels[i],p+Vector2(174,0),17,PAPER,-1,0)
                line(p+Vector2(0,25),p+Vector2(540,25),Color("ffffff15"),1)
        return
    var menu=Vector2(mid,origin.y+264)
    for i in 4:
        if Rect2(menu+Vector2(-143,52*i-25),Vector2(286,50)).has_point(pointer):focus_slot=i
    for i in 4:
        var p=menu+Vector2(0,52*i)
        var active=focus_slot==i
        var name=DESKTOP_LABELS[i]
        if not i:name="Vào cảng" if g.mode=="home" else ("Bắt đầu" if r.get("intro",false) and not r.get("start",false) else "Tiếp tục")
        var rect=Rect2(p-Vector2(143,25),Vector2(286,50))
        if active:
            bevel(rect.grow(-2),15,Color("102c38de"),Color("d39e5e"),1.)
            shade(rect.grow(-9),Color("c6954a23"),true)
            for k in [-1,1]:
                gem_at(p+Vector2(k*120,0),4,gold)
                line(p+Vector2(k*146,0),p+Vector2(k*173,0),gold,1.)
        typeface(name,p+Vector2(1,2),24 if active else 22,Color("000a17ca"))
        typeface(name,p,24 if active else 22,gold if active else pearl)
        buttons.append([rect,["continue","settings","help","exit"][i]])
    tracked("PHIÊN BẢN   "+ProjectSettings.get_setting("application/config/version","4.6"),Vector2(origin.x,bounds.y-35),11,Color("c1c4b6"),2.)
    text_at("↑  ↓     Chọn           Enter     Xác nhận",bounds-Vector2(48,35),14,PAPER,1,0)

func harbor():
    var w=bounds.x
    var x=pad+36.
    var y=c.y-360.
    shade(Rect2(0,0,525,bounds.y),Color("071525d5"))
    shade(Rect2(0,0,w,120),Color("051720e7"),true)
    shade(Rect2(0,bounds.y-166,w,166),Color("04131ef8"),true,true)
    compass_frame(Rect2(x-39,y+15,368,690))
    tracked("CẢNG NHÀ",Vector2(x+145,y+66),12,OCHRE,3.,0)
    typeface("Đảo Bình Minh",Vector2(x+145,y+105),34,PAPER)
    divider(Vector2(x+145,y+143),273)
    coin_bar(Vector2(w-298,41))
    btn("Liên minh",Vector2(w-408,42),160,"network",false,46,17)
    var entry=Vector2(x+27,y+183)
    for j in 8:
        var p=entry+Vector2(0,j*48+(14 if j==7 else 0))
        var rect=Rect2(p-Vector2(24,23),Vector2(316,46))
        var open=d.clear>=NEED[j]
        var hot=rect.has_point(pointer) or (open and nav==buttons.size())
        if open:buttons.append([rect,["tab",j]])
        if hot and open:
            shade(rect,Color("eac28639"))
            draw_rect(Rect2(rect.position,Vector2(2,46)),OCHRE)
        var tone=(OCHRE if hot else PAPER) if open else Color("9ca6a1")
        seal(j,p,40 if hot and open else 35,Color.WHITE if open else Color(.65,.69,.7,.68))
        typeface(g.TABS[j],p+Vector2(36,0),21,tone,-1)
        if j<6:line(p+Vector2(35,24),p+Vector2(251,24),Color("d8d8b727"),1.)
        if not open:
            badge(11,p+Vector2(201,0),14,MUTED)
            text_at("1–"+str(NEED[j]),p+Vector2(217,0),14,MUTED,-1,0)
        elif desktop:keycap(str(j+1),p+Vector2(230,0),25)
        if j==6 and open:
            var tasks=g.book.missions()
            for k in tasks.size():
                if not k in d.claimed and tasks[k][1]>=tasks[k][2]:
                    gem_at(p+Vector2(166,0),4,OCHRE)
                    break
    # Anchored interaction targets follow the camera and the actual island plots.
    for house in [0,1,2,3,8]:
        var idx={0:0,1:1,2:3,3:4,8:5}[house]
        if not d.build[house] or d.isles.get(house,0)!=0 or d.clear<NEED[idx]:continue
        var pt=g.project(g.plot_pos(house),2.25)
        if pt.x<x+338 or pt.y<64 or pt.y>bounds.y-148:continue
        var hit=Rect2(pt-Vector2(43,36),Vector2(86,72))
        buttons.append([hit,["tab",idx]])
        if hit.has_point(pointer):
            var tip=pt-Vector2(0,54)
            bevel(Rect2(tip-Vector2(75,18),Vector2(150,36)),6,INK,OCHRE)
            text_at(g.TABS[idx],tip,17,PAPER)
        gem_at(pt,4,OCHRE)
    var dock=Vector2(x+13,y+611)
    divider(Vector2(x+145,y+566),273)
    tracked("KHO BẠC",dock,11,OCHRE)
    text_at("%d vàng / giờ"%g.book.hourly(),dock+Vector2(0,31),15,IVORY,-1,0)
    var earned=g.book.income()
    btn("Thu   +%d"%earned if earned else "Chưa có vàng",dock+Vector2(214,13),148,"income" if earned else null,earned>0,48,17)
    var sail=bounds-Vector2(pad+148,70)
    var start=Rect2(sail-Vector2(132,29),Vector2(264,58))
    plate(start,true)
    typeface("Ra khơi",sail-Vector2(16 if desktop else 0,1),23,INK)
    if desktop:text_at("Enter",sail+Vector2(83,0),14,Color("563815"),0,0)
    buttons.append([start,"start"])
    var loc=sail-Vector2(170,0)
    text_at("ẢI   "+g.book.stage(g.route)+"     /     "+g.Book.SEAS[int(g.route/10.)].to_upper(),loc-Vector2(0,15),15,PAPER,1,2)
    var arms=g.Book.arms(d.hull,d.rank[d.hull])
    text_at(g.Book.HULL[d.hull]+"   ·   %d pháo/mạn   ·   %d cung thủ"%[arms.x,arms.y],loc+Vector2(0,15),16,IVORY,1,2)

func voyage():
    var n=g.route
    var zone=int(n/10.)
    pair("Chiến dịch","Săn trùm" if d.clear>=10 else "Săn trùm  ·  1-10",160,("hunt" if g.hunt else null),("hunt" if not g.hunt and d.clear>=10 else null),int(g.hunt))
    info("Chương %d   /   "%(zone+1)+g.Book.SEAS[zone],222,26,GOLD)
    var course=Rect2(bx-302,by+255,604,131)
    draw_texture_rect_region(FOLIO,course,Rect2(Vector2(45,280),FOLIO.get_size()-Vector2(90,640)),Color(1.6,1.8,1.65))
    draw_rect(course,BRASS,false,1.)
    for k in 13:line(course.position+Vector2(k*50,0),course.position+Vector2(k*50,131),Color("d2ba7a11"),1)
    for k in 5:line(course.position+Vector2(0,k*32),course.position+Vector2(604,k*32),Color("d2ba7a11"),1)
    rosette(Vector2(bx+186,by+319),52,.2)
    var prev=null
    for j in 10:
        var q=Vector2(bx-265+j*59,by+315+sin(j*1.19)*23)
        if prev!=null:draw_dashed_line(prev,q,Color("e3bf83cc"),1.75,5.,true)
        prev=q
    for j in 10:
        var q=Vector2(bx-265+j*59,by+315+sin(j*1.19)*23)
        var num=zone*10+j
        var ok=num<=d.clear and (not g.hunt or j==9)
        var selected=num==n
        draw_circle(q,17,OCHRE if selected else NIGHT)
        ring(q,17,OCHRE if ok else FAINT,1.)
        if selected:
            ring(q,22,OCHRE,1)
            gem_at(q-Vector2(0,29),4,GOLD)
        if not ok:badge(11,q,16,MUTED)
        else:
            fit(str(j+1),q,36,17,INK if selected else PAPER)
            buttons.append([Rect2(q-Vector2(28,36),Vector2(56,72)),["route",num]])
        var count=d.stars.get(g.book.stage(num)+"."+str(g.diff),0)
        if count:text_at("★".repeat(count),q+Vector2(0,32),13,GOLD)
    info(g.Book.STAGES[n%10]+"    •    "+g.Book.BOSSES[zone]+"    •    "+time_label(g.duration(n,g.hunt)),421,22,GOLD)
    info("Mỗi dấu vết làm trùm mất 14% máu ban đầu" if g.hunt else g.Book.RULES[n%10],463,19)
    row(["Thường","Khó","Ác mộng"],519,"difficulty",g.diff)
    info("Thắng nhận rương và cổ vật" if g.hunt else "★  Hạ trùm     ★  Không hồi sinh     ★  Xong 1 sự kiện",571,18,ICE)
    act(("Săn trùm" if g.hunt else "Xuất phát")+"    •    "+g.book.stage(n),634,"start",true,600,0,65)


const FACES=preload("res://art/Officers.png")
func face(id,pt,w):
    draw_texture_rect_region(FACES,Rect2(pt-Vector2.ONE*w*.5,Vector2.ONE*w),Rect2(256*(id%6)+3,256*int(id/6.)+3,250,250))

func crew_deck(i):
    var faction=i%6
    row(g.Book.CLAN,155,"clan",faction,0,56,6)
    for j in 4:
        var id=faction+6*j
        var center=Vector2(bx-225+j*150,by+286)
        var rect=Rect2(center-Vector2(69,90),Vector2(138,180))
        plate(rect,id==i,true)
        buttons.append([rect,["index",id]])
        var color=INK if id==i else IVORY
        face(id,center-Vector2(0,30),93)
        fit(g.Book.CREW[id],center+Vector2(0,32),125,22,color)
        fit("★".repeat(d.crew[id]) if d.crew.has(id) else "Chưa mời",center+Vector2(0,62),122,16,color if id==i else (GOLD if d.crew.has(id) else GRAY))
        if id in d.team:badge(13 if id==d.team[0] else 14,center+Vector2(43,-64),34)
    var p=Vector2((bx-331+pad)*.5,by+590)
    var step=min(91.,(bx-370-pad)/5.)
    compass_frame(Rect2(p-Vector2(step*2.5+15,78),Vector2(step*5+30,156)))
    text_at("THỦY THỦ ĐOÀN",p-Vector2(0,99),17,PAPER,0,2)
    for j in 5:
        var q=p+Vector2((j-2)*step,0)
        draw_rect(Rect2(q-Vector2.ONE*step*.365,Vector2.ONE*step*.73),FAINT,false,1)
        if j<d.team.size():
            var id=d.team[j]
            face(id,q,step*.72)
            if j==0:badge(13,q+Vector2(26,-24),26)
            fit(g.Book.CREW[id],q+Vector2(0,50),step-6,16,PALE)
            buttons.append([Rect2(q-Vector2(37,37),Vector2(74,90)),["index",id]])
        else:
            icon("in",q,.9)
            fit("Trống",q+Vector2(0,50),step-6,15,GRAY)

func cargo_hold():
    var pt=Vector2((bx-331+pad)*.5,by+376)
    var w=min(485.,bx-368-pad)
    compass_frame(Rect2(pt-Vector2(w*.5,194),Vector2(w,388)))
    ribbon(pt-Vector2(0,166),236,"KHO TÀU",21)
    var page=int(g.index/12.)
    var pages=max(1,ceili(d.bag.size()/12.))
    for j in 12:
        var slot=page*12+j
        var v=pt+Vector2((j%4-1.5)*(w-56)/4.,-92+int(j/4)*78)
        var rect=Rect2(v-Vector2(40,34),Vector2(80,68))
        if slot>=d.bag.size():
            bevel(rect,8,Color("131d21"),Color("384344"))
            continue
        var x=d.bag[slot]
        var on=slot==g.index
        bevel(rect,8,Color("3a4b48") if on else Color("141c1f"),Color(RARITY[x.tier]),3. if on else 1.3)
        buttons.append([rect,["index",slot]])
        badge([15,1,5,14,12,13][x.slot],v-Vector2(0,6),42)
        fit(g.Book.SLOT[x.slot],v+Vector2(0,21),75,14,PALE)
        if x.id in d.wear:badge(13,v-Vector2(25,19),20)
        if x.locked:badge(11,v+Vector2(26,-18),19)
    btn("‹",pt+Vector2(-119,142),67,["index",(page-1)*12] if page>0 else null,false,44)
    btn("›",pt+Vector2(119,142),67,["index",(page+1)*12] if page<pages-1 else null,false,44)
    fit("Trang %d / %d"%[page+1,pages],pt+Vector2(0,142),159,18,IVORY)
    tracked("ĐANG TRANG BỊ",Vector2(pad+9,by+595),14,GOLD)



var aiming=false

func aim_world():
    if g.controls.gamepad and g.controls.manual:return g.controls.aim_point(g)
    var origin=g.cam.project_ray_origin(pointer)
    var direction=g.cam.project_ray_normal(pointer)
    var point=origin-direction*origin.y/direction.y
    return g.player.p+(Vector2(point.x,point.z)-g.player.p).limit_length(19.)

func salvo_status():
    var ready=g.can_salvo()
    var p=Vector2(pad+10,bounds.y-39)
    shade(Rect2(0,bounds.y-130,bounds.x,130),Color("0712169b"),true,true)
    var rect=Rect2(p-Vector2(10,32),Vector2(228,66))
    var color=OCHRE if ready else PAPER
    if desktop:keycap("A" if g.controls.gamepad else g.controls.name_of(g,4).left(6),p+Vector2(26,-5),59)
    text_at("Bão pháo",p+Vector2(69 if desktop else 0,-5),16,color,-1,2)
    var pct=int(r.charge)
    text_at("%d%%"%pct,p+Vector2(201,-5),14,color,1,2)
    draw_rect(Rect2(p+Vector2(0,14),Vector2(201,3)),Color("111815"))
    draw_rect(Rect2(p+Vector2(0,14),Vector2(2.01*pct,3)),Color("ffda88") if ready else OCHRE)
    if ready:
        buttons.append([rect,"salvo"])
        if r.charge_cue>r.time or rect.has_point(pointer):
            text_at(("Cần phải để ngắm" if g.controls.gamepad else "Chuột phải để ngắm") if desktop else "Chạm để khai hỏa",p-Vector2(0,34),14,GOLD,-1)
    if aiming and ready:
        gem_at(g.project(aim_world()),5,GOLD)
    if r.chain_until>r.time and r.streak>=3:
        var fade=min(1.,(r.chain_until-r.time)*3.5)
        var at=Vector2(bounds.x-pad-39,bounds.y-54)
        shade(Rect2(at-Vector2(200,43),Vector2(260,97)),Color(.02,.045,.05,.8*fade),false,true)
        typeface("×"+str(r.streak),at,32,Color(PAPER,fade))
        text_at("Liên hạ",at-Vector2(48,0),15,Color(OCHRE,fade),1,0)

func bake_vapor():
    var smoke=Image.create(128,128,false,Image.FORMAT_RGBA8)
    var shine=Image.create(128,128,false,Image.FORMAT_RGBA8)
    var noise=FastNoiseLite.new()
    noise.frequency=.054
    noise.fractal_octaves=5
    for y in 128:
        for x in 128:
            var radial=Vector2(x-63.5,y-63.5).length()/63.5
            var n=noise.get_noise_2d(x,y)
            var a=clamp(1.15-radial*1.55+n*.61,0.,1.)
            var value=clamp(.76+n*.56,0.,1.)
            smoke.set_pixel(x,y,Color(value,value,value,a))
            shine.set_pixel(x,y,Color(1,1,1,pow(max(0.,1.-radial),2.6)))
    mist=ImageTexture.create_from_image(smoke)
    flare=ImageTexture.create_from_image(shine)

func danger_edges():
    if r.block<3:
        for site in r.sites:
            if site.kind!="wall" or site.hp<=0:continue
            var p=g.project(site.p,4.11*site.size)
            if site.warning>=0. or site.hp<site.max:
                draw_rect(Rect2(p-Vector2(32,3),Vector2(64,6)),INK)
                draw_rect(Rect2(p-Vector2(30,1.5),Vector2(60.*site.hp/site.max,3)),RED)
    for e in g.enemies:
        if e.get("bullion",0.)>r.time:
            var coin=g.project(e.p,5.45)
            draw_circle(coin,15,NIGHT)
            draw_arc(coin,15,-PI*.5,TAU*(e.bullion-r.time)/45.-PI*.5,36,GOLD,2.,true)
            badge(9,coin,25.,GOLD)
        if e.get("magazine",0.)<=r.time:continue
        var point=g.project(e.p,4.1)
        draw_circle(point,15,NIGHT)
        draw_arc(point,15,-PI*.5,TAU*minf(1.,(e.magazine-r.time)/8.)-PI*.5,36,OCHRE,2.4,true)
        emblem(2,point,.56)
func forked_bolt(x,top,drop,opacity,seed_id):
    var prev=Vector2(x,top)
    for i in range(1,29):
        var v=float(i)/28.
        var point=Vector2(x+sin(i*42.76+seed_id)*12+sin(i*.44)*22+v*46.,top+drop*v)
        for j in 3:
            line(prev,point,Color(.54,.77,1.,opacity*[.08,.28,.97][j]),[16.,6.,2.][j])
        if i%8==4:
            var fork=point
            for k in 7:
                var tip=fork+Vector2(13.*sign(sin(i)) + cos(k*41.)*6.,8.+sin(k*23.)*7.)
                line(fork,tip,Color(.82,.91,1.,opacity*.67),1.35)
                fork=tip
        prev=point
    sprite(10,prev,126.,Color(.48,.8,1.,opacity*.87))

func downpour(t,intensity):
    var drops=PackedVector2Array()
    for i in [76,143,205,284][d.quality]:
        var p=Vector2(fposmod(sin(i*13.418)*41775.-t*204.,bounds.x),fposmod(cos(i*2.538)*21926.+t*720.,bounds.y))
        drops.append(p)
        drops.append(p+Vector2(-5,18)*(1.+.43*sin(i)))
    draw_multiline(drops,Color(.76,.91,1.,.32*intensity),1.3,true)

func arrival():
    var t=g.reveal_age
    var strike=pow(max(0.,1.-abs(t-.86)*1.74),2.)
    if d.flashes:
        forked_bolt(bounds.x*.174,0,bounds.y*.548,strike,18)
        forked_bolt(bounds.x*.772,0,bounds.y*.49,strike*.8,31)
    downpour(t,.91)
    if r.zone==4:
        for j in 59:
            var q=Vector2(c.x+sin(j*66.1+t*.72)*320.,c.y+114.-fposmod(77.*j+t*129.,363.))
            sprite(10,q,18.+sin(j)*11.,Color("ff8228db"))
            line(q,q+Vector2(2.,4.),GOLD,1.5)
    var point=g.project(Vector2.ZERO,.18)
    var scale_factor=bounds.y/720.
    for i in [64,95,154,210][d.quality]:
        var a=t-.27-abs(.57*sin(33.3*i))
        if a<0. or a>1.26:continue
        var speed=100.+abs(sin(86.*i))*493.
        var y=-speed*a+533.*a*a
        if y>18:continue
        var x=sign(cos(i*12.19))*(153.+sin(369.*i)*96.+a*(120+sin(i)*146.))
        var q=point+Vector2(x,y+sin(i*2.)*26.)*scale_factor
        var size=(42.+i%13)*(.26+a)*scale_factor
        draw_texture_rect(mist,Rect2(q-Vector2.ONE*size,Vector2.ONE*size*2.),false,Color(.72,.94,1.,.48*(1.-a*.66)))
        line(q,q+Vector2(4.,(1066.*a-speed)*.028),Color(.87,.97,1.,.69),1.+i%3)
    shade(Rect2(0,bounds.y-225,bounds.x,225),Color("040b10fa"),true,true)
    var alpha=smoothstep(.34,1.1,t)
    tracked(g.Book.SEAS[r.zone].to_upper(),Vector2(c.x,bounds.y-144),13,Color(OCHRE,alpha),4.,0)
    typeface(g.Book.BOSSES[r.zone],Vector2(c.x,bounds.y-94),47,Color(PAPER,alpha))
    draw_rect(Rect2(0,0,bounds.x,27),NIGHT)
    draw_rect(Rect2(0,bounds.y-27,bounds.x,27),NIGHT)
    text_at("Space   /   Bỏ qua" if desktop else "Chạm để bỏ qua",bounds-Vector2(39,52),14,PAPER,1,0)
    var fade=max(1.-smoothstep(.0,.21,t),smoothstep(3.42,3.64,t) if g.abyss.entry else smoothstep(2.63,2.85,t))
    draw_rect(Rect2(Vector2.ZERO,bounds),Color(.03,.05,.07,fade))

func lanterns():
    var strength=g.tides.night+.43*g.tides.amber
    if strength<.025:return
    for lamp in g.tides.lamps:
        var h=lamp[1] if g.mode=="home" else lamp[1]-.46*max(0,r.block-2)
        if h<0.:continue
        var origin=g.project(lamp[0],h)
        if not Rect2(-420,-420,bounds.x+840,bounds.y+840).has_point(origin):continue
        if lamp[2]:
            var heading=Vector2.from_angle(g.clock*.58)
            var target=g.project(lamp[0]+heading*12.,h-1.25)
            var edge=(target-origin).orthogonal()*.105
            draw_polygon(PackedVector2Array([origin,target+edge,target-edge]),PackedColorArray([Color(1.,.81,.46,.29*strength),Color(1.,.9,.53,0),Color(1.,.9,.53,0)]))
        var radius=(102 if lamp[2] else 53)*(.96+.04*sin(g.clock*4.+origin.x))
        sprite(10,origin,radius,Color(1.,.55,.11,strength*.89))
        sprite(10,origin,radius*.29,Color(1.,.90,.54,strength))
        draw_circle(origin,3 if lamp[2] else 1.8,Color(1.,.91,.62,strength))
    if g.mode=="home":return
    var stern=g.player.p-Vector2.from_angle(g.player.dir)*(1.81*g.player.size)
    var point=g.project(stern,1.25*g.player.size)
    sprite(10,point,46.,Color(1.,.54,.11,.64*strength))
    sprite(10,point,13.,Color(1.,.94,.55,strength))

func log_islands(track,origin,unit):
    var kinds=track.get("types",[])
    for i in track.land.size():
        var land=track.land[i]
        var center=origin+Vector2(land.x,land.y)*unit
        var radius=land.z*unit
        var halo=radius+2.5
        ring(center,halo,Color("7ed3c247"),1.)
        if i>=kinds.size():
            draw_circle(center,radius,Color("819b76"))
            ring(center,radius,Color("dcc49c90"),1.)
            continue
        var index=CARTOUCHE.get(kinds[i],3)
        var size=maxf(13.,radius*2.92)
        var source=Rect2((index%4)*64,int(index/4)*64,64,64)
        draw_texture_rect_region(HARBORS,Rect2(center-Vector2.ONE*size*.5,Vector2.ONE*size),source,Color("fff4d4df"))

func voyage_log(track):
    var width=min(502.,bx-386.-pad)
    var p=Vector2((bx-331.+pad)*.5,by+385)
    var half=track.get("extent",30.)
    var unit=min(width-26.,354.)/(2.*half+10.)
    compass_frame(Rect2(p-Vector2(width*.5,269),Vector2(width,538)))
    var mode="Vô tận" if track.endless else ("Săn trùm" if track.hunt else "Chiến dịch")
    tracked(mode.to_upper()+"   /   "+g.book.stage(track.stage),p-Vector2(0,230),13,OCHRE,3,0)
    divider(p-Vector2(0,202),width-56.)
    for i in range(-4,5):
        var col=Color("d2c49412")
        var off=i*unit*half*.25
        line(p+Vector2(off,-180),p+Vector2(off,177),col,1.)
        line(p+Vector2(-unit*half,off),p+Vector2(unit*half,off),col,1.)
    rosette(p+Vector2(unit*half,-150),22,.4)
    log_islands(track,p,unit)
    for key in track.sinks:
        var pos=p+(Vector2(key)*4.-Vector2(30.,30.))*unit
        var size=min(10.,2.4+sqrt(track.sinks[key])*1.02)
        draw_circle(pos,size,Color("d6764b83"))
        ring(pos,size,Color("d3915c"),.9)
    var path=PackedVector2Array()
    for point in track.points:path.append(p+point*unit)
    if path.size()>1:draw_polyline(path,Color("efd195aa"),1.35,true)
    ring(path[0],5.,PAPER,1.4)
    if track.has("treasure"):badge(9,p+track.treasure*unit,18.,GOLD)
    if track.has("boss"):badge(13,p+track.boss*unit,23.,GOLD)
    gem_at(path[-1],6.,ICE)
    divider(p+Vector2(0,187),width-56.)
    fit("Tàu bị hạ   ·   %d       /       %s"%[track.kills,time_label(track.elapsed)],p+Vector2(0,213),width-32.,17,PAPER)
    fit("Trắng  ·  Khởi hành      Cam  ·  Giao tranh      Ngọc  ·  Kết thúc",p+Vector2(0,241),width-24.,14,MUTED)


func after_action():
    var middle=c-Vector2(371,0)
    var plate_rect=Rect2(middle-Vector2(208,256),Vector2(416,512))
    compass_frame(plate_rect)
    tracked("NHẬT KÝ HẢI TRÌNH",middle-Vector2(0,220),15,OCHRE,2.6,0)
    var origin=middle-Vector2(0,48)
    var track=r.track
    var unit=135./maxf(30.,track.get("extent",54.))
    var rect=Rect2(origin-Vector2(139,139),Vector2(278,278))
    draw_texture_rect(SOUNDINGS,rect,false)
    draw_rect(rect,FAINT,false)
    rosette(origin+Vector2(98,-100),25,.32)
    log_islands(track,origin,unit)
    var amount=clampf(results_age/2.1,.0,1.)
    var points=PackedVector2Array()
    var limit=ceili(track.points.size()*amount)
    for j in limit:points.append(origin+track.points[j]*unit)
    if points.size()>1:draw_polyline(points,GOLD,1.7,true)
    if track.has("boss"):badge(13,origin+track.boss*unit,23.,GOLD)
    if points:
        ring(points[0],4.,PAPER,1.3)
        gem_at(points[-1],5.,ICE)
    for key in track.sinks:
        var pos=origin+(Vector2(key)*4.-Vector2(30.,30.))*unit
        draw_circle(pos,minf(6.,2.+sqrt(track.sinks[key])),Color("ed7656a6"))
    divider(middle+Vector2(0,111),348)
    var shots=r.get("fired",0)
    var tally=1.-pow(1.-clampf(results_age/1.12,0.,1.),3.) if g.d.cinema else 1.
    var accuracy=str(roundi(tally*100.*r.get("connected",0)/shots))+"%" if shots else "—"
    for j in 3:
        var p=middle+Vector2(0,141+j*36)
        text_at(["Đạn pháo chính","Tỷ lệ trúng","Tổng sát thương"][j],p-Vector2(158,0),17,IVORY,-1,0)
        text_at([str(roundi(shots*tally)),accuracy,str(roundi(r.get("dealt",0)*tally))][j],p+Vector2(158,0),19,GOLD,1,0)

func trial_input(event):
    var back=false
    var kind=""
    if event is InputEventKey and event.pressed and not event.echo:
        back=event.keycode==KEY_ESCAPE
        kind="Phím"
    elif event is InputEventJoypadButton and event.pressed:
        back=event.button_index==JOY_BUTTON_B
        kind="Tay cầm"
    elif (event is InputEventScreenTouch or event is InputEventMouseButton) and event.pressed:
        back=Rect2(bounds.x-pad-156,12,156,58).has_point(event.position)
        kind="Chạm" if event is InputEventScreenTouch else "Chuột"
    if kind.is_empty():return
    if back or g.trial.done:g.trial.close(g)
    else:g.trial.press(kind)

func trial_panel(t):
    if not t.done:
        if g.wildlife.rain>.1:downpour(g.clock,g.wildlife.rain)
        shade(Rect2(0,0,bounds.x,154),Color("021217ef"),true)
        tracked("THỬ TẢI   /   %02d GIÂY"%ceili(20.-t.elapsed),Vector2(pad+12,38),15,GOLD)
        var title="12 tàu    ·    26 viên đạn" if t.stage==0 else "40 tàu    ·    112 viên đạn    ·    2 lốc xoáy"
        typeface(title,Vector2(c.x,35),23,PAPER)
        fit(g.meter.label.get_slice("    PC",0).get_slice("    CHẠM",0).get_slice("    PAD",0),Vector2(c.x,68),560,16,ICE)
        draw_rect(Rect2(pad+10,85,bounds.x-2.*pad-20,3),Color("09191eee"))
        draw_rect(Rect2(pad+10,85,(bounds.x-2.*pad-20)*t.elapsed/20.,3),GOLD)
        btn("Dừng",Vector2(bounds.x-pad-78,41),156,"stop_trial",false,48)
        shade(Rect2(0,bounds.y-110,bounds.x,110),Color("021217f7"),true,true)
        var hint="Chạm hoặc nhấn phím để đo phản hồi" if t.inputs.is_empty() else "%s    ·    %.1f ms    ·    %d mẫu"%[t.device,t.inputs[-1],t.inputs.size()]
        if not t.start_us or t.elapsed<2.:hint="Đang chuẩn bị cảnh thử… Lần đầu có thể mất thêm thời gian."
        text_at(hint,Vector2(c.x,bounds.y-42),18,ICE if t.pulse<=0 else GOLD)
        return
    draw_rect(Rect2(Vector2.ZERO,bounds),Color("030e16cb"))
    compass_frame(Rect2(c-Vector2(402,273),Vector2(804,546)))
    tracked("BÁO CÁO THỬ TẢI",c-Vector2(339,220),16,GOLD)
    text_at("%d × %d     /     3D %d–%d%%"%[get_viewport().size.x,get_viewport().size.y,roundi(100.*t.min_scale),roundi(100.*g.meter.base)],c+Vector2(339,-220),16,ICE,1)
    for j in 2:
        var col=c+Vector2(-177+354*j,-166)
        typeface(["Hải chiến","Giữa bão"][j],col,24,PAPER)
        var v=t.stats[j]
        text_at("%.1f FPS"%v.fps,col+Vector2(0,54),34,GOLD)
        text_at("P50  %.1f ms     P95  %.1f ms"%[v.p50,v.p95],col+Vector2(0,102),16,ICE)
        var gpu="GPU %.1f ms"%v.gpu_ms if v.gpu_ms!=null else "GPU n/a"
        text_at("%s    ·    %d / %d trên 50 ms"%[gpu,v.slow,v.frames],col+Vector2(0,132),15,PAPER)
    var base=c+Vector2(-340,71)
    var step=680./maxi(1,t.history.size())
    for j in t.history.size():
        var height=minf(72.,t.history[j]*1.2)
        draw_rect(Rect2(base+Vector2(step*j,-height),Vector2(maxf(1.,step-1.),height)),GOLD if t.history[j]>33.34 else ICE)
    line(base,base+Vector2(680,0),FAINT,1.)
    text_at("Thời gian khung hình    ·    Cột vàng vượt 33,3 ms",c+Vector2(0,98),15,MUTED)
    var summary="Chưa có mẫu thao tác"
    if t.inputs.size():summary="Nhận thao tác đến vẽ xong    ·    P50 %.1f ms    ·    %d mẫu"%[t.stats[2].p50,t.inputs.size()]
    text_at(summary,c+Vector2(0,144),18,PAPER)
    var prep="Chuẩn bị %.2f s    ·    "%[(t.setup_ms[0]+t.setup_ms[1])*.001]
    text_at(prep+("Đã lưu kết quả trên máy" if t.written else "Kết quả chỉ hiển thị trong phiên này"),c+Vector2(0,176),14,MUTED)
    btn("Về thiết lập",c+Vector2(0,224),236,"stop_trial",true,48)

