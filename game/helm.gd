extends RefCounted
const DEFAULT=[KEY_W,KEY_A,KEY_S,KEY_D,KEY_SPACE,KEY_TAB,KEY_P,KEY_R]
const LABELS=["Tiến","Trái","Lùi","Phải","Bão pháo","Hải đồ","Tạm dừng","Đổi thẻ"]
const PAD={JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN}
var listening=-1
var bindings=false
var gamepad=false
var axis_lock=false
var device=-1
var axes=[0.,0.,0.,0.]
var plot=Vector2.ZERO
var manual=false

func position_plot(g,dt):
    var shift=Vector2(axes[2],axes[3])
    if shift.length()<.24:return
    plot=(plot+shift*dt*4.3).limit_length(4.33 if g.decoration<0 else 4.72)
    g.ui.queue_redraw()
var note=""

func name_of(g,i):
    return OS.get_keycode_string(g.d.keys[i])

func set_key(g,k):
    if k==KEY_ESCAPE:
        listening=-1
        note=""
    elif k in [KEY_M,KEY_F9,KEY_F10,KEY_F11,KEY_ENTER,KEY_KP_ENTER,KEY_ALT,KEY_CTRL,KEY_META,KEY_SHIFT,KEY_EQUAL,KEY_PLUS,KEY_MINUS,KEY_KP_ADD,KEY_KP_SUBTRACT,KEY_UNKNOWN,0] or (k>=KEY_0 and k<=KEY_9):
        note="Phím dành cho hệ thống hoặc menu. Hãy chọn phím khác."
    else:
        var other=g.d.keys.find(k)
        if other>=0:g.d.keys[other]=g.d.keys[listening]
        g.d.keys[listening]=k
        listening=-1
        note=""
        g.persist()
    g.ui.queue_redraw()

func movement(g):
    var k=g.d.keys
    var dir=Vector2(float(Input.is_key_pressed(k[3]))-float(Input.is_key_pressed(k[1])),float(Input.is_key_pressed(k[2]))-float(Input.is_key_pressed(k[0])))
    if dir.length_squared()>0:return dir.normalized()
    var stick=Vector2(axes[0],axes[1])
    if stick.length()<.21:return Vector2.ZERO
    return stick.normalized()*clampf((stick.length()-.21)/.79,0.,1.)

func reset():
    axes.fill(0.)
    manual=false
    axis_lock=false

func send(ui,k):
    var key=InputEventKey.new()
    key.keycode=k
    ui.keyboard(key)

func aim_point(g):
    var aim=Vector2(axes[2],axes[3]).limit_length()
    return g.player.p+(g.world(aim)*16.).limit_length(19.)

func handle(ui,event):
    if event is InputEventJoypadMotion:
        if event.axis<0 or event.axis>3:return
        if (event.device!=device or not gamepad) and absf(event.axis_value)<.24:return
    elif not event.pressed:return
    if device!=event.device and manual:ui.aiming=false
    var g=ui.g
    gamepad=true
    if device!=event.device:
        reset()
        device=event.device
    var play=not ui.cover and g.mode=="play"
    if event is InputEventJoypadMotion:
        if event.axis>3 or g.reveal or g.finale>0.:return
        axes[event.axis]=event.axis_value
        var left=Vector2(axes[0],axes[1])
        if play:
            if event.axis>=2:
                var aim=Vector2(axes[2],axes[3])
                manual=aim.length()>.3 and g.can_salvo()
                ui.aiming=manual
                if manual:ui.pointer=g.project(aim_point(g))
        elif event.axis<2:
            if left.length()<.34:axis_lock=false
            if not axis_lock and left.length()>.68:
                axis_lock=true
                if abs(left.x)>abs(left.y):send(ui,KEY_RIGHT if left.x>0 else KEY_LEFT)
                else:send(ui,KEY_DOWN if left.y>0 else KEY_UP)
        return
    if not event.pressed:return
    var b=event.button_index
    if listening>=0:
        if b==JOY_BUTTON_B:set_key(g,KEY_ESCAPE)
        return
    if g.reveal or g.finale>0.:
        if b in [JOY_BUTTON_A,JOY_BUTTON_START,JOY_BUTTON_B]:g.skip_scene()
        return
    if b==JOY_BUTTON_B:
        send(ui,KEY_ESCAPE)
        manual=false
    elif play:
        match b:
            JOY_BUTTON_START:ui.dispatch("pause")
            JOY_BUTTON_Y:ui.dispatch("map")
            JOY_BUTTON_LEFT_SHOULDER:ui.dispatch("out")
            JOY_BUTTON_RIGHT_SHOULDER:ui.dispatch("in")
            JOY_BUTTON_A,JOY_BUTTON_X:
                if manual and ui.aiming:g.unleash(ui.aim_world())
                else:ui.dispatch("salvo")
                manual=false
                ui.aiming=false
    elif not ui.cover and g.mode=="home" and g.tab==g.TABS[1] and b in [JOY_BUTTON_X,JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER]:
        if b==JOY_BUTTON_X:ui.dispatch("trial")
        else:ui.dispatch("near_view" if b==JOY_BUTTON_RIGHT_SHOULDER else "wide_view")
    elif not ui.cover and g.mode=="home" and g.placement and b==JOY_BUTTON_X:
        ui.dispatch(["move",g.home_center+plot])
    elif b==JOY_BUTTON_START and not ui.cover and g.mode=="pause":ui.dispatch("pause")
    elif b==JOY_BUTTON_X and not ui.cover and g.mode=="cards" and g.r.redraw:ui.dispatch("reroll")
    elif b==JOY_BUTTON_A:
        if ui.cover and not ui.leaf:send(ui,KEY_ENTER)
        elif ui.buttons:
            if ui.nav<0:ui.nav=0
            send(ui,KEY_ENTER)
    elif PAD.has(b):send(ui,PAD[b])

