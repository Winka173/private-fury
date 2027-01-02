extends "res://combat.gd"
const Models=preload("res://models.gd")
const Hud=preload("res://hud.gd")
const TINT=["ffffff","96ffdb","9acce8","a3e5ff","ff9872","cc99ff","72ffef","ab91dc","7fc4ff","ffc9b8","a8f0dc","f0d29a"]
const TABS=["Hải trình","Xưởng tàu","Công trình","Lò rèn","Thủy thủ","Cổ vật","Nhật ký","Thiết lập"]
const DYES=["ffffff","ef9255","62d9ff","cc8dff","93fba3"]
var network=null
var sea_detail=preload("res://sea_detail.gd").new()
var trial=null
var meter=preload("res://frame_meter.gd").new()
var controls=preload("res://helm.gd").new()
var powder=preload('res://powder.gd').new()
var score=preload("res://score.gd").new()
var models=Models.new()
var abyss=preload("res://abyss47.gd").new()

func sea_aspect():
    return ui.bounds.x/maxf(1.,ui.bounds.y)

func manual_steer():
    return controls.movement(self)

func skip_scene():
    if reveal:close_arrival()
    elif finale>0.:
        finale=0.
        effects.clear()
        visuals(0.)
        ui.queue_redraw()
var surface=preload("res://surface_memory.gd").new()
var wash=preload("res://wash.gd").new()
var tempest=preload("res://tempest.gd").new()
var artillery=preload("res://artillery.gd").new()
var squall=0.
var wildlife=preload("res://ocean_life.gd").new()
var rime=preload("res://fury/frost.gd").new()
var finish_length=0.
var sinking_at=Vector2.ZERO
var tides=preload("res://tides.gd").new()
var shores=preload("res://shores.gd").new()
var isle_life=preload("res://isle_life.gd").new()
var cam=Camera3D.new()
var ui=Hud.new()
var views={}
var props=[]
var lands=[]
var rotors=[]
var extras={}
var test=false
var sub=0
var cooldown_ui=0.
var ward=0
var decoration=-1
var chapter_page=0
const DECOR=["Dừa","Hoa","Đuốc","Rương","Pha lê"]
const FLAGS=["Xanh biển","Đỏ son","Tím","Ngọc","Đen"]
const THEMES=["ffffff","e4c694","95d8ff","c295ff"]
var home_center=Vector2(-15.54,2.13)

var clarity=ColorRect.new()

func _ready():
    var sparring=OS.has_feature("windows") and "--kraken" in OS.get_cmdline_user_args()
    if sparring:test=true
    var light=DirectionalLight3D.new()
    light.rotation_degrees=Vector3(-53,-40,0)
    light.shadow_enabled=false
    add_child(light)
    cam.projection=Camera3D.PROJECTION_ORTHOGONAL
    cam.rotation_degrees.x=-PITCH
    cam.near=.1
    cam.far=100
    add_child(cam)
    add_child(models.sea())
    wash.setup(self)
    tempest.setup(self)
    artillery.setup(self)
    tides.wreckage.setup(self)
    surface.setup(self)
    models.ocean.set_shader_parameter("turbulence",preload("res://art/squall.png"))

    var layer=CanvasLayer.new()
    add_child(layer)
    # First canvas item samples the completed 3D scene. HUD stays unfiltered.
    clarity.mouse_filter=Control.MOUSE_FILTER_IGNORE
    clarity.material=ShaderMaterial.new()
    clarity.material.shader=preload("res://clarity.gdshader")
    layer.add_child(clarity)
    clarity.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui.g=self
    layer.add_child(ui)
    for key in ["","gun0","wood_big","coin","reveal0","","broadside","boom","thunder","ready","heal","shield","gun3"]:sfx.append(powder.bank.Cue.new(powder.bank,key))
    powder.setup(self)
    score.setup(self)
    Input.joy_connection_changed.connect(_pad_connection)

    open_profile(sparring)

func open_profile(sparring):
    if test:book.path=""
    else:book.restore()
    d=book.d
    if ui.desktop and not test:
        get_window().min_size=Vector2i(960,540)
        if d.fullscreen:get_window().mode=Window.MODE_FULLSCREEN
    apply_settings()
    if sparring:
        start_kraken_trial()
    elif book.pending:
        resume_run()
        render_map()
    elif not d.intro:start(0,false,0,true)
    else:home()
    if not sparring:visuals(0.)

func start_kraken_trial():
    assert(test and book.path=="")
    d.clear=30
    d.intro=true
    d.hull=5
    d.rank[5]=4
    d.music=65
    map_seed=362
    start(29)
    r.start=true
    r.boss=true
    r.mini=true
    r.time=r.limit+1.
    r.charge=100.
    r.lv[0]=5
    r.level=20
    r.ambush=9000.
    r.zones_next=9000.
    r.next=9000.
    r.spawn=9000.
    enemies.clear()
    r.loot.clear()
    player.max=2600
    player.hp=player.max
    var k=spawn(8,constrain(player.p+Vector2(9.,-1.),3.8),true)
    k.max=3200
    k.hp=k.max
    k.reload=1.81
    storm=.87
    wildlife.rain=.71
    visuals(0.)
    arrive(k)
    print("Kraken trial ready, temporary profile")

func _exit_tree():
    for a in sfx+score.tracks+powder.voices+[artillery.gust]:a.stop()

func _pad_connection(device,connected):
    if trial:return
    if not connected and device==controls.device:
        var using_pad=controls.gamepad
        controls.reset()
        controls.device=-1
        controls.gamepad=false
        if using_pad:ui.aiming=false
        if using_pad and not ui.cover and mode=="play":
            if reveal:close_arrival()
            phase("pause")

func apply_settings():
    sound=d.sound
    AudioServer.set_bus_mute(0,not sound)
    var desktop=ui.desktop
    var density=[.72,.9,1.,1.25] if desktop else [.55,.7,.85,1.]
    var aa=[0,1,2,2] if desktop else [0,0,1,1]
    get_viewport().scaling_3d_scale=[0.,1.,1.25,1.5][d.density] if desktop and d.density else density[d.quality]
    meter.reset(get_viewport().scaling_3d_scale)
    get_viewport().msaa_3d=d.samples if desktop and d.samples else aa[d.quality]
    clarity.visible=desktop and d.quality>=2
    clarity.material.set_shader_parameter("strength",.29 if d.quality==3 else .21)
    models.ocean.set_shader_parameter("fine",d.quality>=2)
    models.paint.set_shader_parameter("fine",d.quality>=2)
    for mat in models.daylight.values():mat.set_shader_parameter("fine",d.quality>=2)
    for b in views.values():b.node.material_override.set_shader_parameter("fine",d.quality>=2)
    AudioServer.set_bus_volume_db(0,linear_to_db(d.volume*.01) if d.volume>0 else -80)
    Engine.max_fps=[30,60,90,120][d.cap] if ui.desktop else [30,45,60,60][d.quality]

var finale=0.

func rig_contact(e,shot,origin,step):
    # A beast or a hand has a skeleton instead of one mesh: nothing to hang in.
    if not views.has(e.id) or views[e.id].node.mesh==null:return 2.
    var cells=artillery.triangles(views[e.id].node)
    var a=to3((origin-e.p).rotated(-e.dir),battery.altitude(shot,origin.distance_to(shot.start)))/e.size
    var b=to3((origin+step-e.p).rotated(-e.dir),battery.height(shot))/e.size
    var best=2.
    for x in range(floori(minf(a.x,b.x)),floori(maxf(a.x,b.x))+1):
        for z in range(floori(minf(a.z,b.z)),floori(maxf(a.z,b.z))+1):
            var faces=cells.get(Vector2i(x,z),[])
            for j in range(0,faces.size(),3):
                var pt=Geometry3D.segment_intersects_triangle(a,b,faces[j],faces[j+1],faces[j+2])
                if pt!=null:best=minf(best,a.distance_to(pt)/maxf(.00001,a.distance_to(b)))
    return best

func landing(e,point,axis):
    var deck=super.landing(e,point,axis)
    if not views.has(e.id) or e.model.begins_with("beast"):return deck
    return artillery.intercept(views[e.id].node,e,deck,axis)

func impact(ship,point,axis,element):
    super.impact(ship,point,axis,element)
    powder.contact(self,ship,point)
    var fx=effects[-1]
    if fx.surface==battery.DECK and ship.model!="wood" and not ship.get("keg_lost",false) and ship.hp>0:
        ship.keg_lost=true
        fx.keg=to3(ship.p+Vector2(.18,.61).rotated(ship.dir)*ship.size,ship.size*1.01)
        fx.launch=Vector2(.28,2.64).rotated(ship.dir)*ship.size
        fx.yaw=-ship.dir
        fx.keg_scale=ship.size

func retire_guard(foe):
    abyss.sink(self,foe)

func record_sink(foe,element):
    super.record_sink(foe,element)
    tides.remember_ship(self,foe)
    abyss.sink(self,foe)
    if foe.boss:sinking_at=foe.p
    if foe.p.distance_to(player.p)<19. and (foe.get("detonated",false) or foe.model.begins_with("beast")):
        powder.emit(self,"break",foe.p,-8.,.84 if foe.boss else 1.07,.34)
        powder.dip=1.
        # Each living thing makes its own foam; only a blast needs the wide one.
        var wide=9.8 if foe.get("detonated",false) else 4.6
        surface.stamp(foe.p,Vector2.RIGHT,wide*foe.size,wide*foe.size,3.,.83 if wide>9. else .4)
    if foe.boss or foe.role==8 or foe.has("magazine") or foe.has("bullion"):
        wildlife.shock(foe.p,foe.boss)

func effect(p,kind,label=""):
    super.effect(p,kind,label)
    if kind in ["blast","splash"] or (kind=="burst" and (not wildlife.rings or wildlife.rings[0][1]>.25)):
        wildlife.shock(p,false)

func phase(id):
    if id in ["victory","result"] and r.get("won",false) and not r.intro and not r.endless:
        finish_length=4.2 if d.cinema else .7
        if d.cinema:
            for w in tides.debris:
                if w.boss and w.hull:finish_length=maxf(finish_length,w.span-w.age+.64)
        finale=finish_length
    else:finale=0.
    super.phase(id)
    ui.results_age=0.
    if id!="play":artillery.gust.stop()
    controls.reset()
    ui.fade=.18 if id not in ["play","home"] else 0.
    if id!="home" and not ui.cover:controls.bindings=false
    if id=="cards" and sfx.size()>4:sfx[4].play()
    ui.release()
    ui.queue_redraw()

func start(n,quick=false,level_id=0,tutorial=false):
    sinking_at=Vector2.ZERO
    begin(n,quick,level_id,tutorial)
    if mode=="play":
        strike=0.
        next_storm=8.
        render_map()

func clear_scene():
    isle_life.clear()
    sea_detail.clear()
    powder.clear()
    abyss.clear()
    artillery.fire.clear()
    artillery.pyre.clear()
    artillery.flight.clear()
    surface.clear()
    wildlife.clear()
    tides.clear()
    bastions.nodes.clear()
    for view in views.values():discard(view)
    for node in props+extras.values():node.queue_free()
    views.clear()
    props.clear()
    extras.clear()
    rotors.clear()
    lands.clear()
    coast_props.clear()
    coast_zone=-1

func prop(model,p,s=1.,h=0.):
    var node=models.make(model,s)
    props.append(node)
    add_child(node)
    node.position=to3(p,h)
    return node

var dock_yaw=-.4
var dock_zoom=1.
var dock_pan=Vector2.ZERO
var dock_size=0.
var dock_test=-10.
var showcase_rank=false
var coast_props=[]
var coast_zone=-1

func test_broadside():
    if mode!="home" or tab!=TABS[1] or clock-dock_test<2.:return
    dock_test=clock
    var side=1. if cos(player.dir)>0. else -1.
    var guns=Book.arms(index,clampi(d.rank[index]+int(showcase_rank),1,5)).x
    for j in guns:
        var slot=battery.ORDER[j]
        var p=player.p+battery.port(slot,side).rotated(player.dir)*player.size
        effect(p,"gun")
        effects[-1].merge({"axis":Vector2.from_angle(player.dir+PI*.5*side),"h":.94*player.size})
        effects[-1].t=-j*.107
        player["port_"+str(slot)+"_"+str(int(side))]=clock+j*.107

func update_coast():
    if coast_zone==r.zone:return
    coast_zone=r.zone
    for node in coast_props:
        node.mesh=models.make_mesh("craft_reef"+str(r.zone))

const Crew=preload("res://crew.gd")
func deckhands(view,main):
    if view.model.begins_with("beast") or view.model=="galley":return
    if view.model.begins_with("ship") or view.model in ["azure","admiral"]:
        if main or view.boss:view.node.add_child(models.make("craft_trim"))
    if not main and view.role!=-1 and not view.boss:return
    view.hands=[]
    view.crew_jobs=[]
    for i in (1 if view.model=="wood" else (3 if main else 2)):
        var hull=get("pilot") if main and get("pilot")!=null else -1
        if main and mode=="home" and get("studio"):hull=get("studio").display
        var sailor=Crew.make(self,"captain" if i==2 or view.model=="wood" else ["gunner","hand"][i%2],hull,r.zone,i)
        if not main:sailor.scale=Vector3.ONE*1.1
        view.node.add_child(sailor)
        view.hands.append(sailor)
        view.crew_jobs.append({})

# Crew make local decisions. Their tasks never mutate the combat RNG, HP or timers.
func crew_motion(view,dt):
    if not view.has("hands"):return
    var now=clock if mode=="home" else r.time
    var hit_age=now-view.get("impact_at",-50.)
    var alarm=view.get("smolder",0.)>.36
    for i in view.hands.size():
        var hand=view.hands[i]
        var work=view.crew_jobs[i]
        var side=-1 if i==0 else 1
        var wood=view.model=="wood"
        var phase=clock+float(view.id%47)+2.26*i
        var rest=(.83 if i==0 else -.87)+.34*sin(phase*.88)
        if wood:rest=-.66+.24*sin(phase)
        var task="watch"
        var goal=rest
        var bend=.0
        var turn=-side*PI*.5+.58*sin(phase)
        var last=work.get("last",-10.)
        var slot=work.get("port",3)
        for k in 8:
            var fired=view.get("port_"+str(k)+"_"+str(side),-30.)
            if fired>last and fired<=now:
                last=fired
                slot=k
        work.last=last
        work.port=slot
        var age=now-last
        if i==2:
            task="helm"
            goal=-2.87
            turn=clampf(view.get("yaw",0.)*.4,-.54,.54)+.09*sin(phase)
            bend=.05+abs(turn)*.26
        elif hit_age>=0. and hit_age<.48:
            task="brace"
            goal=work.get("x",rest)
            bend=.81*sin(PI*hit_age/.48)
        elif alarm and side*view.get("ignition",Vector3.ONE).z>=0.:
            task="fight_fire"
            goal=clampf(view.get("ignition",Vector3.ZERO).x,-1.62,1.61)
            bend=.44+.32*sin(phase*6.)
        elif age>=0. and age<2.52:
            task="load"
            goal=battery.deck(slot,side).x if view==views.get(player.id) else battery.port(slot,side).x
            turn=-side*PI*.5
            bend=.35+.29*cos(age*8.)
        elif view.water_speed>4.55:
            task="rigging"
            goal=1.36 if i==0 else -.86
            turn=side*PI*.5
            bend=.18+.19*sin(phase*3.42)
        if wood:goal=clampf(goal,-.96,.19)
        var x=work.get("x",rest)
        var speed=1.57 if task in ["load","fight_fire"] else .78
        var walk=smoothstep(.02,.22,absf(x-goal))
        if walk>.55:turn=PI if goal<x else 0.
        x=move_toward(x,goal,speed*dt) if i!=2 else goal
        work.x=x
        work.job=task
        work.lean=lerpf(work.get("lean",.0),bend*(1.-walk),1.-exp(-dt*13.))
        hand.rotation.y=rotate_toward(hand.rotation.y,turn,dt*6.3)
        # The figure bends its own back and swings its own limbs.
        var glad=now-view.get("cheer_at",-9.)
        if glad>=0. and glad<2.2:task="cheer"
        Crew.act(self,hand,"walk" if walk>.35 and task!="cheer" else ("cheer" if task=="cheer" else Crew.TASK[task]),dt)
        hand.rotation.z=0.
        hand.rotation.x=.03*sin(phase*2.6)
        var foot=0.
        hand.position=Vector3(x,.872+.028*x*x+foot,side*.69)
        if wood:hand.position=Vector3(x,.81+foot,.19)
        elif i==2:hand.position=Vector3(x,1.805,.04*sin(phase))

func render_map():
    clear_scene()
    var shoals=PackedVector3Array()
    for i in range(outer_start,islands.size()):
        var a=islands[i]
        shoals.append(Vector3(a[0],a[1],a[2]))
    while shoals.size()<OUTER_COUNT:shoals.append(Vector3(500.,500.,0.))
    models.ocean.set_shader_parameter("outer",shoals)
    models.ocean.set_shader_parameter("chart_limit",LIMIT)
    var shelf="shelf"+r.layout
    # The open sea takes its depth from the islands. No chart of the bed is loaded for it.
    if not has_method("open_waters"):
        if not models.cache.has(shelf):models.cache[shelf]=load("res://art/"+shelf+".png")
        models.ocean.set_shader_parameter("shelf",models.cache[shelf])
    models.ocean.set_shader_parameter("turn",r.turn)
    models.ocean.set_shader_parameter("spread",r.scale)
    shores.build(self)
    for i in islands.size():
        var item=islands[i]
        if item[3]=="lobe":break
        var land=bastions.build(self,i,item)
        lands.append(land)
    wildlife.populate(self,false)
    sea_detail.populate(self)
    isle_life.build(self)

# Pushed off one lobe a hull may land on the next. Go round until it lies free of all.
func constrain(p:Vector2,r:float):
    for turn in 4:
        var free=super.constrain(p,r)
        if free.distance_squared_to(p)<.000001:return free
        p=free
    return p

func sample_track(final_sample=false):
    shores.follow(self)
    super.sample_track(final_sample)

func home():
    dock_size=0.
    phase("home")
    tab="Cảng"
    ward=0
    decoration=-1
    placement=false
    hunt=false
    route=min(d.clear,79)
    diff=0
    r={"uid":0,"zone":0,"block":0,"loot":[]}
    player=boat(home_center+Vector2(3.5,7.28),-.4,"wood" if d.hull==8 else "ship"+str(d.hull),.76,1,0)
    enemies=[]
    effects.clear()
    shots.clear()
    storm=0.
    remaining=0.
    book.calendar()
    build_port()
    persist()

func plot_pos(id):
    return home_center+d.plots.get(id,[Vector2(0,-.5),Vector2(-2.7,1.1),Vector2(2.7,1.1),Vector2(-2.64,-1.84),Vector2(2.64,-1.84),Vector2(0,-3.33),Vector2(1.6,3.4),Vector2(-1.6,3.4),Vector2(-4,-.2),Vector2(4,-.2)][id])

func build_port():
    clear_scene()
    effects.clear()
    dock_test=-10.
    enemies.clear()
    models.ocean.set_shader_parameter("chart_limit",0.)
    models.ocean.set_shader_parameter("shelf",preload("res://art/shelf.png"))
    models.ocean.set_shader_parameter("turn",0.)
    models.ocean.set_shader_parameter("spread",1.)
    sea_detail.haven.build(self)
    if tab in ["Cảng",TABS[2]] and ward==0:sea_detail.port(self)
    if tab=="Cảng":wildlife.populate(self,true)
    for id in 10:
        if not d.build[id] or d.isles.get(id,0)!=ward:continue
        var loc=plot_pos(id)
        var k=(.81 if id>0 else 1.14)+.029*d.build[id]
        prop("house"+str(id),loc,k,.9)
        if id==7:
            var blades=prop("rotor",loc,k*.54,.9+.11*k+2.77*k*.54)
            blades.position.z+=1.36*k*.54
            rotors.append(blades)
        for j in d.build[id]-1:prop("upgrade"+str(j),loc,k,.9)
    for ornament in d.decor:
        if ornament.ward==ward:prop("deco"+str(ornament.id),home_center+ornament.p,1.,.92)
    if ward:
        for j in 3:
            prop("deco"+str([0,2,0,4][ward]),home_center+Vector2.from_angle(3.95+.63*j)*4.4,1.45,.88)
    for id in 8:
        if d.rank[id] and id!=d.hull and enemies.size()<3:
            enemies.append(boat(home_center+Vector2(-4.4-2.*enemies.size(),6.-2.*enemies.size()),.4,"ship"+str(id),.48,1,0))
    var preview=preview_ship()
    player.model="wood" if preview==8 else "ship"+str(preview)

func to3(p:Vector2,h=0.):
    return Vector3(p.x,h,p.y)

func project(p:Vector2,h=0.):
    return cam.unproject_position(to3(p,h))


func vessel(p,angle,kind,scale_factor,life):
    var node=models.make(kind.replace("beast","titan"),scale_factor,true)
    add_child(node)
    if not kind.begins_with("beast"):
        node.material_override.set_shader_parameter("vessel",true)
    var wake=MeshInstance3D.new()
    wake.mesh=PlaneMesh.new()
    wake.mesh.size=Vector2(8.,4.4)*scale_factor
    wake.material_override=ShaderMaterial.new()
    wake.material_override.shader=preload("res://wake.gdshader")
    wake.material_override.set_shader_parameter("swell",preload("res://art/atlas_noise.png"))
    wake.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(wake)
    var mirror=MeshInstance3D.new()
    mirror.mesh=PlaneMesh.new()
    mirror.mesh.size=Vector2(10.,10.)*scale_factor
    mirror.material_override=ShaderMaterial.new()
    mirror.material_override.shader=preload("res://mirror.gdshader")
    mirror.material_override.render_priority=-1
    var file="mirror" if kind=="azure" or kind.begins_with("beast") else "mirror_"+kind
    if not models.cache.has(file):models.cache[file]=load("res://art/"+file+".png")
    mirror.material_override.set_shader_parameter("atlas",models.cache[file])
    mirror.material_override.set_shader_parameter("swell",preload("res://art/swell.png"))
    mirror.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(mirror)
    return {"mirror":mirror,"node":node,"p":p,"dir":angle,"v":Vector2.ZERO,"hp":life,"max":life,
            "reload":randf_range(1.65,3.95),"wake":wake,"size":scale_factor,"flash":0.,"phase":randf()*6.28}

func discard(boat):
    boat.node.queue_free()
    boat.wake.queue_free()
    boat.mirror.queue_free()


func visual_extra(key,model,p,s,h,angle=0.):
    if not extras.has(key):
        var mesh=models.make(model,s)
        add_child(mesh)
        extras[key]=mesh
    var node=extras[key]
    node.visible=true
    node.rotation.y=-angle
    node.position=to3(p,h)
    if model=="beast1":
        if not node.has_meta("deep"):
            var body=abyss.feeler(node)
            body.erase("node")
            node.set_meta("deep",body)
        var body=node.get_meta("deep")
        body.node=node
        abyss.pose(self,body,clock,-3.,0.,0.)
        body.erase("node")

func visuals(dt):
    var at_home=mode=="home"
    tides.update(self,dt,at_home)
    var focus=home_center+Vector2((ui.bounds.y/720.)*8.32,1.38) if at_home else player.p-Vector2(0,1.4)
    if not at_home:update_coast()
    # The lens sits a little closer than the sea the rules work on: what is near reads larger.
    cam.size=17.5 if at_home else 22./zoom
    if at_home and tab=="Cảng":
        cam.size=16.15 if not d.estate else 18.1+1.6*d.estate
        focus=home_center+(Vector2(-4.16,1.73) if not d.estate else Vector2(-2.35,-.2))
    if at_home and tab==TABS[1]:
        player.dir=dock_yaw
        cam.size=9.35/dock_zoom
        focus=player.p+Vector2(cam.size*.474,-1.03)
    if at_home:
        if tab in [TABS[3],TABS[4],TABS[5]]:
            var building=[2,3,8][TABS.find(tab)-3]
            if d.build[building] and d.isles.get(building,0)==0:
                cam.size=12.6
                focus=plot_pos(building)+Vector2(5.85,-.94)
        if dock_size>0. and not placement and d.cinema and dt>0.:
            var blend=1.-exp(-dt*8.9)
            focus=dock_pan.lerp(focus,blend)
            cam.size=lerpf(dock_size,cam.size,blend)
        dock_pan=focus
        dock_size=cam.size
    if finale>0. and d.cinema and d.shake:
        var beat=finish_length-finale
        var f=smoothstep(.0,.84,beat)*(1.-smoothstep(finish_length-1.26,finish_length,beat))
        focus=focus.lerp(sinking_at-Vector2(0,1.1),.93*f)
        cam.size*=1.-f*.37
    wildlife.update(self,dt,at_home,focus)
    sea_detail.animate(self,at_home,dt)
    squall=tempest.update(self,at_home)
    cam.position=to3(focus)+cam.basis.z*48.
    isle_life.update(self,dt)
    for blades in rotors:blades.rotation.z-=dt*(.41+wildlife.gust*.93)
    for mat in models.daylight.values():mat.set_shader_parameter("biome",-1 if at_home else r.zone)
    var flash_level=pow(maxf(.0,strike/.42),2.) if d.flashes and not at_home else 0.
    for mat in [models.paint,models.ocean]+models.daylight.values():
        mat.set_shader_parameter("bolt",flash_level)
        if mat!=models.ocean:mat.set_shader_parameter("player_clear",Vector3(player.p.x,player.p.y,0. if at_home else player.size))
        mat.set_shader_parameter("clock",clock)
        if mat!=models.ocean:
            mat.set_shader_parameter("wind",wildlife.wind)
            mat.set_shader_parameter("breeze",wildlife.gust)
            mat.set_shader_parameter("blast_age",maxf(0.,clock-wildlife.blast_time))
            mat.set_shader_parameter("blast_origin",wildlife.blast_origin)
        mat.set_shader_parameter("storm",min(1.,wildlife.rain+squall*.41))
    models.ocean.set_shader_parameter("focus",focus)
    models.ocean.set_shader_parameter("air",Vector2.from_angle(wildlife.wind))
    models.ocean.set_shader_parameter("region",-1 if at_home else r.zone)
    models.ocean.set_shader_parameter("engagement",.0 if at_home else clampf(1.-(r.time-player.get("fired_at",-20.))*.24,0.,1.))
    models.ocean.set_shader_parameter("tint",Color(THEMES[ward]) if at_home else Color.WHITE)
    var active={}
    for boat_data in enemies+[player]+r.get("boats",[]):
        # A wall is drawn by fury/siege.gd, not as a ship.
        if boat_data.has("fort"):continue
        var id=boat_data.id
        active[id]=true
        var main=id==player.id
        if not views.has(id):
            var view=vessel(boat_data.p,boat_data.dir,boat_data.model,boat_data.size,1)
            views[id]=view
            var mask=7
            match boat_data.model:
                "wood","galley":mask=2
                "ship0","ship4":mask=6
                "ship1":mask=3
            view.node.material_override.set_shader_parameter("rig_mask",mask)
            if boat_data.has("bullion"):view.node.material_override.set_shader_parameter("treasure",true)
            if boat_data.boss:
                var kind=boat_data.get("zone",r.zone)
                if kind==5:view.node.material_override.set_shader_parameter("spectral",true)
                if kind==0:view.node.add_child(models.make("rank3"))
    
            if boat_data.model.begins_with("beast"):
                view.node.material_override.set_shader_parameter("beast",1 if boat_data.model in ["beast1","beast4"] else 2)
                view.deep=abyss.beast(self,view.node,boat_data.model,boat_data.boss)
            if (main and not boat_data.has("armament")) or boat_data.model=="admiral":
                var fittings=models.make("blue_deck"+str(int(boat_data.model=="wood")))
                view.node.add_child(fittings)
            if main:
                view.node.material_override.set_shader_parameter("dye",Color(DYES[d.dye]))
                var preview=preview_ship()
                if preview<8 and not boat_data.has("armament"):
                    view.node.add_child(models.make("ensign"+str(d.flag)))
                    view.node.add_child(models.make("prow"+str(preview)))
                    for j in max(0,d.rank[preview]-1+int(at_home and tab==TABS[1] and showcase_rank and d.rank[preview]<5)):view.node.add_child(models.make("rank"+str(j)))
        var boat=views[id]
        boat_data.flash=max(0.,boat_data.flash-dt)
        var speed=boat_data.v.length()
        if dt>0. and boat.has("water_speed"):
            speed=minf(speed,boat.p.distance_to(boat_data.p)/dt)
        boat.water_speed=lerpf(boat.get("water_speed",speed),speed,1.-exp(-dt*5.))
        if not at_home and not boat_data.model.begins_with("beast"):
            artillery.fire.develop(boat_data,dt)
        boat.merge(boat_data,true)
        var visible_here=main or (abs(boat.p.x-focus.x)<cam.size*ui.bounds.x/max(ui.bounds.y,1.)*.5+6. and abs(boat.p.y-focus.y)<cam.size*.68+8.)
        var submerge=0.
        if not at_home and boat.has("surfaced_at"):
            submerge=1.-smoothstep(.0,1.16 if boat.boss else .73,r.time-boat.surfaced_at)
        if not at_home and boat.role==7 and buff("dive"+str(id)):
            submerge=smoothstep(0.,.28,.84-(r.timer["dive"+str(id)]-r.time))
        boat.node.visible=visible_here
        boat.wake.visible=visible_here and not at_home and (main or d.quality>0)
        boat.mirror.visible=visible_here and (main or d.quality>=2) and not boat.model.begins_with("beast")
        if not visible_here:continue
        if main:artillery.mount(self,boat)
        if not boat.has("outfitted"):
            boat.outfitted=true
            deckhands(boat,main)
        if main or at_home or d.quality>=2 or boat.p.distance_squared_to(player.p)<108.:
            crew_motion(boat,dt)
        else:
            boat.crew_step=boat.get("crew_step",.0)+dt
            if not boat.has("crew_refresh") or clock>=boat.crew_refresh:
                crew_motion(boat,boat.crew_step)
                boat.crew_step=.0
                boat.crew_refresh=clock+.065+.003*(boat.id%7)
        var node:MeshInstance3D=boat.node
        var paint:ShaderMaterial=node.material_override
        var creature:bool=boat.model.begins_with("beast")
        var swell=boat.p.dot(Vector2.from_angle(wildlife.wind))*.85-clock*2.29
        var wave_force=wildlife.rain*.77+squall*.32
        var heave=.035*sin(swell)+(.018+.11*wave_force)*sin(swell*1.17+boat.phase)
        var roller=boat.p.dot(Vector2(.61,.37))-clock*1.48
        heave+=sea_detail.wave*.125*sin(roller)
        node.position=to3(boat.p,.031+heave)
        paint.set_shader_parameter("bolt",flash_level)
        if creature:
            node.position.y-=boat.size*(.18+.09*cos(clock*2.43)+submerge*5.6)
            if submerge>.46:boat.wake.hide()
        if boat.boss and boat.get("egg",false):
            node.scale=Vector3.ONE*boat.size*(.42 if not boat.get("reborn",false) else 1.)
        node.rotation=Vector3((.032+.036*wave_force)*sin(swell+.82),-boat.dir,(.025+.042*wave_force)*cos(swell))
        var yaw=boat.get("yaw",0.)
        node.rotation.x+=clampf(yaw*.048,-.12,.12)*clampf(boat.v.length()*.23,0.,1.)
        # Smooth pitch and heel independently of gunnery and simulation yaw.
        var drive=clampf(boat.water_speed/8.,0.,1.)
        var old=boat.get("trim_speed",drive)
        boat.trim_speed=lerpf(old,drive,1.-exp(-dt*2.9))
        var inertia=clampf(drive-old,-.45,.45)
        boat.bank=lerpf(boat.get("bank",0.),clampf(yaw*drive*.061,-.088,.088),1.-exp(-dt*3.5))
        if not creature:
            node.rotation.x+=boat.bank+.014*sin(swell*.62+boat.phase)
            node.rotation.z+=drive*.019+inertia*.115
        var elapsed=10. if at_home else r.time-boat.get("impact_at",-10.)
        if boat.get("mark_time")!=boat.get("impact_at",-10.):
            boat.mark_time=boat.get("impact_at",-10.)
            var contact=boat.get("strike_point",Vector2.ZERO)
            paint.set_shader_parameter("contact",boat.get("cut",Vector3(contact.x,.84,contact.y)))
        models.damage_strip(self,boat,boat)
        paint.set_shader_parameter("bruise",clampf(1.-elapsed/3.2,0.,1.))
        if not creature:
            var wear=boat.get("weathering",0.)
            var side=1. if boat.get("ignition",Vector3.ONE).z>=0. else -1.
            var list_amount=smoothstep(.48,1.,wear)
            var flood=boat.get("flood",0.)
            var target=Vector2(-boat.get("ballast",0.)*.21,-boat.get("trim_bias",0.)*.14)*flood
            boat.listing=boat.get("listing",Vector2.ZERO).lerp(target,1.-exp(-dt*1.64))
            node.rotation.x+=side*.105*list_amount+boat.listing.x
            node.rotation.z+=boat.listing.y+.043*sea_detail.wave*cos(roller)
            boat.draft=lerpf(boat.get("draft",.0),flood,1.-exp(-dt*1.27))
            node.position.y-=.116*boat.draft*boat.size
            if boat.has("tear"):
                sea_detail.loose_line(self,boat)
                var torn=boat.tear
                paint.set_shader_parameter("tear",Vector4(torn.x,torn.y,torn.z,smoothstep(.0,.83,r.time-boat.tear_at)))
            node.position.y-=boat.size*.16*list_amount
            paint.set_shader_parameter("fallen",side)
            paint.set_shader_parameter("wear",wear)
            if boat.has("spar_at"):
                var age=maxf(.0,r.time-boat.spar_at)
                paint.set_shader_parameter("spar_hit",Vector2(boat.spar_x,sin(age*24.)*exp(-age*3.8)))
            if boat.get("glass_broken",false) and not boat.get("glass_shown",false):
                paint.set_shader_parameter("shattered",true)
                boat.glass_shown=true
            if boat.get("keg_lost",false) and not boat.get("rack_shown",false):
                paint.set_shader_parameter("empty_rack",true)
                boat.rack_shown=true
            paint.set_shader_parameter("embers",smoothstep(.13,.95,boat.get("smolder",0.)))
            var recoil_age=maxf(.0,r.get("time",0.)-boat.get("fired_at",-20.))
            if recoil_age<2. or not boat.get("rested",false):
                boat.rested=recoil_age>=2.
                paint.set_shader_parameter("kick",Vector3(boat.get("kick_x",0.),minf(2.,recoil_age),exp(-recoil_age*7.)))
            paint.set_shader_parameter("wind",wildlife.wind-boat.dir)
            paint.set_shader_parameter("breeze",wildlife.gust)
        paint.set_shader_parameter("night",tides.night)
        paint.set_shader_parameter("amber",tides.amber)
        paint.set_shader_parameter("flash",maxf(.6*(1.-elapsed/.08) if elapsed>=0. else 0.,boat.flash) if d.flashes else 0.)
        if not at_home:
            paint.set_shader_parameter("frost",rime.hold(self,boat))
        paint.set_shader_parameter("clock",clock)
        paint.set_shader_parameter("storm",wildlife.rain)
        if boat.has("deep"):
            boat.wake.hide()
            abyss.swim(self,boat,dt,flash_level)
        if boat.boss and not at_home:sea_detail.transition(self,boat)
        if boat.mirror.visible:
            boat.mirror.position=to3(boat.p+Vector2(0,1.5*boat.size),.012)
            boat.mirror.material_override.set_shader_parameter("clock",clock)
            boat.mirror.material_override.set_shader_parameter("angle",boat.dir)
        if not boat.wake.visible:continue
        boat.wake.position=to3(boat.p,.024)
        boat.wake.rotation.y=-boat.dir
        boat.wake.material_override.set_shader_parameter("clock",clock)
        boat.wake.material_override.set_shader_parameter("night",tides.night*(1. if main else .45))
        boat.wake.material_override.set_shader_parameter("heel",clampf(yaw*.5,-1.,1.))
        boat.wake.material_override.set_shader_parameter("speed",clampf(boat.water_speed/8.,0.,1.)*(.53 if boat.role==-1 else 1.))


    for key in views.keys():
        if not active.has(key):
            discard(views[key])
            views.erase(key)
    for node in extras.values():node.hide()
    if not at_home:abyss.update(self)
    surface.update(self,at_home)
    wash.update(self,not at_home and mode not in ["result","victory"])
    artillery.update(self,at_home,squall)
    if at_home:return
    bastions.animate(self)
    for j in r.mines.size():
        var loc=r.mines[j][0]
        if loc.distance_squared_to(player.p)<900.:
            visual_extra("powder"+str(j),"deep47_mine",loc,.79,.16+.08*sin(clock*2.9+j),clock*.4+j)
    var count=0
    for c in r.loot:
        if c.id==7 and not c.has("rescue") and c.p.distance_to(player.p)<25. and r.time-c.get("dropped",-1.)>(1.7 if c.get("sea",false) else .46) and not tides.covered(c.p):
            artillery.pyre.shows.prize(self,c,count)
            count+=1
    if r.hunt and r.tracks:visual_extra("clue","deco4",r.tracks[0],1.22,.23)
    if r.event:
        var ev=r.event
        visual_extra("event"+str(ev.id),["galley","cargo","beast1","house0","wood","house8","house4","cargo","wood","wood","house5","cargo"][ev.id],ev.p,[.57,1.38,.6,.76,.64,.74,.86,.92,.45,.55,.68,1.3][ev.id],.04,-.6)
    if r.has("beacon"):visual_extra("beacon","house5",r.beacon,.53,.04)
    if r.fort!=null:visual_extra("fort","house5",r.fort,.77,.08)
    if r.block>=3:
        for land in lands:land.position.y=-.46*(r.block-2)

func age_effects(dt):
    for fx in effects.duplicate():
        fx.t+=dt
        if fx.t>=artillery.duration(fx):effects.erase(fx)

func _process(delta):
    if trial:
        trial.tick(self,minf(delta,.1))
        return
    meter.sample(self)
    if mode=="home" and tab==TABS[1] and controls.gamepad and not ui.cover and absf(controls.axes[2])>.24:
        dock_yaw=wrapf(dock_yaw+controls.axes[2]*minf(delta,.1)*2.4,-PI,PI)
    powder.update(self,min(delta,.1))
    score.update(self,min(delta,.1))
    if mode=="home" and placement and controls.gamepad and not ui.cover:controls.position_plot(self,min(delta,.1))
    if ui.fade>0:
        ui.fade=max(0.,ui.fade-delta)
        ui.queue_redraw()
    if ui.cover:return
    if mode in ["result","victory"] and finale<=0. and ui.results_age<2.2:
        ui.results_age+=delta
        ui.queue_redraw()
    var dt=min(delta,.1)
    if reveal:
        artillery.gust.stop()
        animate_arrival(dt)
        return
    if finale>0.:
        finale=max(0.,finale-dt)
        clock+=dt
        age_effects(dt*.85)
        if finale<=0.:effects.clear()
        visuals(dt)
        ui.queue_redraw()
        return
    var show_notice=remaining>0
    remaining-=dt
    cooldown_ui-=dt
    if mode in ["home","play"]:
        clock+=dt
        hit_screen=max(0.,hit_screen-dt)
        age_effects(dt)
        if mode=="play":
            if r.boss and not r.endless and not r.get("arrival_seen",false) and d.cinema and not test:
                for e in enemies:
                    if e.boss:
                        arrive(e)
                        return
            fight(dt)
            strike=max(0.,strike-dt)
            if wildlife.rain>.48 and r.time>=next_storm and not r.intro:
                next_storm=r.time+11.+4.*sin(clock)
                strike_x=.5+.34*sin(clock*1.32)
                strike=.42
                if not sfx[8].playing:sfx[8].play()
            last_save+=dt
            if last_save>10:persist()
        visuals(dt)
    if (mode=="home" and tides.night>.01) or mode in ["play","pause"] or show_notice or cooldown_ui>0 or int((clock-dt)*5)!=int(clock*5):ui.queue_redraw()

func _notification(what):
    if not is_node_ready():return
    if network and what==NOTIFICATION_WM_GO_BACK_REQUEST:
        network.close()
        return
    if trial:
        if what in [NOTIFICATION_WM_GO_BACK_REQUEST,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT]:
            trial.close(self)
        return
    if what==NOTIFICATION_WM_GO_BACK_REQUEST:
        if reveal or finale>0.:skip_scene()
        else:action("back")
    if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_CLOSE_REQUEST,NOTIFICATION_APPLICATION_FOCUS_OUT]:
        controls.reset()
        if reveal:close_arrival()
        if mode=="play":phase("pause")
        else:persist()




func action(id):
    if cooldown_ui>0:return
    cooldown_ui=.11
    var i=0
    if id is Array:
        i=id[1]
        id=id[0]
    if id in ["sound","labels","motion"]:
        if id=="labels":d.labels=not d.labels
        elif id=="motion":d.shake=not d.shake
        else:d.sound=not d.sound
        apply_settings()
        persist()
        return
    if mode=="home":
        port_action(id,i)
        if mode=="home" and not id in ["tab","back","index","route","sub","hunt","diff","place","ward","decorate","chapter_page","clan"]:persist()
        return
    if id=="back":
        if mode=="play":phase("pause")
        elif mode=="pause":phase("play")
        elif mode=="confirm":phase("pause")
        elif mode in ["result","victory"]:home()
        return
    match id:
        "pause":phase("pause" if mode=="play" else "play")
        "map":radar=not radar
        "in":zoom=min(2.05,zoom+.15)
        "out":zoom=max(.7,zoom-.15)
        "cards":choose(i)
        "reroll":
            if r.redraw:
                r.redraw-=1
                draw_cards()
        "hold":
            r.hold=r.cards[i]
            r.held=true
            persist()
        "ban":
            r.seal-=1
            r.ban.append(r.cards[i][0])
            if r.hold==r.cards[i]:r.hold=[]
            draw_cards()
        "skip":
            r.gold+=15
            phase("play")
        "branch":
            r.branch[r.branch_id]=i
            phase("play")
        "pact":
            r.pact=i
            if i==0:
                player.max=roundi(player.max*.5)
                player.hp=min(player.hp,player.max)
            if i==2:r.bonus+=55
            phase("play")
        "shop":trade(i)
        "revive":
            if d.relic==0 or book.pay(10,true):
                r.revived=true
                player.hp=roundi(player.max*.6)
                grant("shield",6.)
                phase("play")
            else:say("Cần 10 kim cương")
        "endless":endless()
        "leave":finish((r.endless and mode!="revive") or r.intro)
        "home":home()
        "retry":start(r.n,r.hunt,r.diff)
        "advance":start(r.n+1,false,r.diff)
        "confirm":phase("confirm")
        "cancel":phase("pause")

func price_ship(i):
    return book.hull_cost(i)

func cost_build(i):
    return book.building_cost(i)

func item():
    return d.bag[index] if index>=0 and index<d.bag.size() else null

func port_action(id,i):
    book.calendar()
    match id:
        "back","tab":
            if id=="back" and placement:
                placement=false
                decoration=-1
                return
            var previous=tab
            tab=TABS[i] if id=="tab" else "Cảng"
            if tab=="Cảng":
                hunt=false
                route=min(79,d.clear)
                diff=0
            placement=false
            decoration=-1
            chapter_page=0
            ward=0
            sub=0
            index=0
            if tab==TABS[1]:index=d.hull
            if tab==TABS[3]:index=max(0,d.bag.size()-1)
            if previous!=tab:
                dock_yaw=-.4
                dock_zoom=1.
                showcase_rank=false
                dock_test=-10.
                effects.clear()
                build_port()
        "index":
            showcase_rank=false
            index=i
            if tab==TABS[1]:build_port()
        "clan":index=i
        "chapter_page":chapter_page=i
        "ward":
            if i<book.outposts():
                ward=i
                build_port()
        "decorate":
            decoration=i
            controls.plot=Vector2.ZERO
            placement=true
        "undo":
            for j in range(d.decor.size()-1,-1,-1):
                if d.decor[j].ward==ward:
                    d.decor.remove_at(j)
                    build_port()
                    break
        "flag":
            d.flag=(d.flag+1)%FLAGS.size()
            build_port()
        "sub":
            sub=i
            chapter_page=0
            index=0
        "hunt":
            hunt=not hunt
            route=(int(d.clear/10.)*10-1) if hunt else min(79,d.clear)
        "route":route=i
        "difficulty":diff=i
        "start":start(route,hunt,diff)
        "income":
            var take=book.income(true)
            say("+%d vàng"%take if take else "Chưa có vàng để thu")
        "ship":
            if d.rank[index]==0:
                if not book.pay(price_ship(index)):
                    say("Chưa đủ vàng")
                    return
                d.rank[index]=1
            d.hull=index
            build_port()
        "estate":
            if d.estate==3:say("Phố cảng đã hoàn tất")
            elif book.expand():
                build_port()
                say("Đã xây "+Book.GROUNDS[d.estate-1])
            else:say("Chưa đủ vàng hoặc chưa mở bến")
        "rank":
            if not d.rank[index] in [1,2,3,4]:return
            if book.pay(price_ship(index)):
                d.rank[index]+=1
                build_port()
            else:say("Chưa đủ vàng")
        "dye":
            d.dye=(d.dye+1)%5
            build_port()
        "build":
            if d.build[index]>=5 or (index>d.clear and index<9):return
            if not d.build[index] and not legal_plot(plot_pos(index)-home_center,index):
                var vacant=vacant_plot(index)
                if vacant==null:
                    say("Hãy chọn đảo khác hoặc dọn chỗ")
                    return
                d.plots[index]=vacant
            if book.pay(cost_build(index)):
                book.income(true)
                if not d.build[index]:d.isles[index]=ward
                else:ward=d.isles.get(index,0)
                d.build[index]+=1
                build_port()
            else:say("Chưa đủ vàng")
        "place":
            controls.plot=Vector2.ZERO
            placement=true
            decoration=-1
        "move":
            var p=i-home_center
            if not legal_plot(p,index if decoration<0 else -1):
                say("Chọn đất trống trong đảo")
                return
            if decoration>=0:
                if d.decor.size()>=80:
                    say("Tối đa 80 vật trang trí")
                    return
                d.decor.append({"ward":ward,"p":p,"id":decoration})
            else:
                book.income(true)
                d.isles[index]=ward
                d.plots[index]=p
            placement=false
            decoration=-1
            build_port()
        "gear_slot":
            for j in d.bag.size():
                if d.bag[j].id==d.wear[i]:index=j
        "forge":
            if book.pay(90):
                book.forge(int(pow(randf(),3.)*4.99))
                index=d.bag.size()-1
            else:say("Chưa đủ vàng")
        "wear":
            var x=item()
            d.wear[x.slot]=-1 if x.id in d.wear else x.id
        "lock":item().locked=not item().locked
        "upgrade":
            if not item() or item().lvl>=20:return
            if book.pay(book.equipment_cost(item())):item().lvl+=1
            else:say("Chưa đủ vàng")
        "roll":
            if book.pay(45):book.roll(item())
            else:say("Chưa đủ vàng")
        "scrap":
            if not item().locked and not item().id in d.wear:
                d.gold+=30*(1+item().tier)
                d.bag.remove_at(index)
                index=max(0,index-1)
        "fuse":
            var target=item()
            if book.fuse(target):index=d.bag.find(target)
            else:say("Cần thêm 2 món cùng phẩm, chưa khóa và chưa mặc")
        "pull":
            var ships=range(8).filter(func(h):return d.rank[h]<5)
            var crew=range(24).filter(func(j):return d.crew.get(j,0)<5)
            if ships.is_empty() and crew.is_empty():
                say("Tất cả tàu và thủy thủ đã đạt tối đa")
                return
            if d.free or book.pay(15,true):
                d.free=false
                if crew.is_empty() or (not ships.is_empty() and randf()<.15):
                    var h=ships.pick_random()
                    d.rank[h]+=1
                    say(Book.HULL[h]+"  ★ "+str(d.rank[h]))
                    build_port()
                else:
                    index=crew.pick_random()
                    say(book.recruit(index))
            else:say("Chưa đủ kim cương")
        "buy":
            if d.crew.get(index,0)>=5:return
            if book.pay(book.crew_cost(index)):say(book.recruit(index))
            else:say("Chưa đủ vàng")
        "crew":
            if not d.crew.has(index) or d.clear<4:return
            if index in d.team:d.team.erase(index)
            elif d.team.size()<5:d.team.append(index)
            else:say("Đã đủ 5 người")
        "captain":
            if not index in d.team:return
            d.team.erase(index)
            d.team.push_front(index)
        "relic":
            if i in d.relics:d.relic=i
        "mission":
            var task=book.missions()[i]
            if task[1]>=task[2] and not i in d.claimed:
                d.claimed.append(i)
                d.gem+=task[3]
                say("+%d kim cương"%task[3])
        "quality":
            d.quality=i
            apply_settings()


func preview_ship():
    return index if tab==TABS[1] and mode=="home" else d.hull

func legal_plot(p,id):
    if p.length()>(4.33 if id>=0 else 4.72):return false
    for j in 10:
        if j!=id and d.build[j] and d.isles.get(j,0)==ward:
            if (home_center+p).distance_to(plot_pos(j))<(1.92 if id>=0 else 1.24):return false
    for item_data in d.decor:
        if item_data.ward==ward and item_data.p.distance_to(p)<(1.24 if id>=0 else .66):return false
    return true

func vacant_plot(id):
    for k in 5:
        for j in 16:
            var p=Vector2.from_angle(j*PI/8.)*k
            if legal_plot(p,id):return p
    return null


# Isolated stage on render layer 2. Gameplay stops while it is visible.
var reveal=null
var surge=null
var horizon=null
var rival=null
var reveal_age=0.
var reveal_distance=10.
var strike=0.
var next_storm=8.
var strike_x=.3

func stage_mesh(mesh,shader):
    var surface=MeshInstance3D.new()
    surface.mesh=mesh
    surface.material_override=ShaderMaterial.new()
    surface.material_override.shader=shader
    surface.layers=2
    surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    reveal.add_child(surface)
    return surface

func arrive(enemy):
    if reveal or enemy.hp<=0:return
    ui.release()
    r.arrival_seen=true
    reveal_age=0.
    reveal=Node3D.new()
    add_child(reveal)
    var sea_plane=PlaneMesh.new()
    sea_plane.size=Vector2(42,42)
    sea_plane.subdivide_depth=136 if d.quality>0 else 70
    sea_plane.subdivide_width=sea_plane.subdivide_depth
    surge=stage_mesh(sea_plane,preload("res://surge.gdshader"))
    surge.material_override.set_shader_parameter("swell",preload("res://art/swell.png"))
    var plane=QuadMesh.new()
    plane.size=Vector2(2,2)
    horizon=stage_mesh(plane,preload("res://horizon.gdshader"))
    horizon.extra_cull_margin=96
    horizon.material_override.set_shader_parameter("cloud",preload("res://art/Storm.png"))
    var hue=Color(TINT[r.zone])
    horizon.material_override.set_shader_parameter("tint",Vector3(hue.r,hue.g,hue.b))
    rival=models.make("tier_model_5" if enemy.get("zone",0)==12 else enemy.model.replace("beast","titan"),1.,true)
    rival.layers=2
    reveal.add_child(rival)
    var mat=rival.material_override
    mat.set_shader_parameter("beast",1 if r.zone in [1,2,6] else (0 if r.zone in [0,5] or not enemy.model.begins_with("beast") else 2))
    mat.set_shader_parameter("spectral",r.zone==5)
    mat.set_shader_parameter("dramatic",true)
    if enemy.model.begins_with("beast"):
        abyss.entry=abyss.beast(self,rival,enemy.model,true)
    elif r.zone==0:
        var crest=models.make("rank3" if not r.zone else "crown"+str(r.zone))
        crest.layers=2
        rival.add_child(crest)
    var span=rival.get_aabb().size
    reveal_distance=max(8.7,span.x*.92,span.y*2.07,span.z*.8)
    if abyss.entry:reveal_distance={"beast0":12.6,"beast1":16.,"beast2":15.5,"beast3":11.6,"beast4":17.5,"beast5":15.8,"beast6":14.,"beast7":14.,"beast8":16.5,"beast9":19.,"beast10":20.,"beast11":15.2,"beast12":19.5}.get(enemy.model,9.75)
    if r.zone==4:reveal_distance*=1.33
    cam.cull_mask=2
    cam.projection=Camera3D.PROJECTION_PERSPECTIVE
    cam.fov=42.
    sfx[8].play()
    animate_arrival(0.)

func animate_arrival(delta):
    reveal_age+=delta
    var t=reveal_age
    if t>=(3.64 if abyss.entry else 2.85):
        close_arrival()
        return
    var flash=pow(max(0.,1.-abs(t-.84)*2.1),2.) if d.flashes else 0.
    var lift=smoothstep(.24,1.19,t)
    if r.zone==1:lift=smoothstep(.49,1.28,t)
    if r.zone==2:lift=smoothstep(.3,1.52,t)
    if r.zone==5:lift=smoothstep(.04,1.84,t)
    if r.zone in [0,5]:lift=.89+.11*lift
    var pitch=1. if r.zone in [0,5] else .76
    var distance=reveal_distance*(1.14-.14*smoothstep(.0,2.7,t) if d.shake else 1.)
    var height=distance*.184*pitch
    cam.position=Vector3(0.,height,distance)
    cam.look_at(Vector3(0.,distance*.207,0.))
    var heading=-1.63 if r.zone in [2,6] else (-.18 if r.zone in [3,7] else (-1.21 if r.zone==4 else -.52))
    rival.rotation=Vector3(.03*sin(t*4.),heading+.065*t,.038*cos(t*3.))
    var draft=.19*rival.get_aabb().size.y if r.zone not in [0,5] else .06
    rival.position=Vector3(0.,-(1.-lift)*rival.get_aabb().size.y+.11*sin(4.*t)-draft*lift,0.)
    if r.zone==1:
        rival.position.x=2.84*(1.-smoothstep(.0,1.83,t))
        rival.rotation.z+=.27*sin(PI*smoothstep(.5,1.83,t))
    elif r.zone in [0,5]:rival.position.x=-2.9*(1.-smoothstep(.0,2.7,t))
    elif r.zone in [3,4,7]:rival.rotation.z+=.24*sin(3.*lift+1.6*t)*exp(-.58*t)
    rival.material_override.set_shader_parameter("clock",clock+t)
    rival.material_override.set_shader_parameter("flash",flash*.17)
    if abyss.entry:
        rival.position.y=-5.45*(1.-lift)+.145*sin(t*4.)-.12
        rival.rotation.y=-1.86+.136*t
        abyss.pose(self,abyss.entry,t,t-1.94,2,flash,0.,true)
    surge.material_override.set_shader_parameter("age",t)
    surge.material_override.set_shader_parameter("flash",flash)
    surge.material_override.set_shader_parameter("power",.38 if r.zone in [0,5] else 1.)
    surge.material_override.set_shader_parameter("region",r.zone)
    horizon.material_override.set_shader_parameter("flash",flash)
    ui.queue_redraw()

func close_arrival():
    if not reveal:return
    reveal.queue_free()
    abyss.entry={}
    reveal=null
    cam.cull_mask=1
    cam.projection=Camera3D.PROJECTION_ORTHOGONAL
    cam.rotation_degrees=Vector3(-PITCH,0.,0.)
    for e in enemies:
        if e.boss:
            wildlife.shock(e.p,true)
            for side in [-1.,1.]:
                var axis=Vector2.from_angle(e.dir+side*PI*.5)
                var wake=e.p+axis*1.11*e.size
                surface.stamp(wake,axis,4.*e.size,6.*e.size,7.,1.)
                effect(wake,"splash")
                effects[-1].axis=axis
    visuals(0.)
    ui.release()
    ui.queue_redraw()

