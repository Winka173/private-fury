extends RefCounted
# Sea beasts on a real skeleton: Giant Shark (beast0), Kraken (beast1), Ice Sea Dragon (beast2), Phoenix (beast3),
# Hai Than (beast4), Leviathan (beast5), Jellyfish Queen (beast6), Island Turtle (beast7), Star Scorpion (beast8),
# Star Eater (beast9), the Collector (beast10), the Margin Beast (beast11), the Chartmaker (beast12).
# Models: tools/beast_*.py, in the style of the ships. Clips: F:/RigLibrary, fitted by tools/rigkit.py and packed
# by tools/rig_bake.gd into art/rig_*.scn. Nothing here knows damage or hits.
#
# What drives a beast. abyss47.gd fills it in from cast47 and reload, a boss script may override any of it for as long
# as it wants with  boat.act={...}  (missing keys stay automatic):
#   windup, attack  0..1  gathers itself, strikes        hurt    0..1  flinch and flash (from boat.flash)
#   submerge 0..1  gone below (Phoenix: up out of sight)  coil    0..1  a ring, a wrap, drawn into the shell
#   rage     0..1  hotter eyes, faster beat               breath  0..1  holds the jaw open, lights the throat
#   lean    -1..1  leans to one side
# Broken parts are read from boat.parts (0 = broken), the egg of the Phoenix from boat.egg, death from abyss47.sink.
#
# Each frame: drives -> springs -> which clip, where in it, how strong -> one pose -> late parts (tail, beard, cape).
# A blow clip has three marks: `up` (all the way back), `hit` (the blow lands), 1 (at rest again).
const SKIN=preload("res://rigged.gdshader")
const KIND={"beast0":"shark","beast1":"kraken","beast2":"dragon","beast3":"phoenix","beast4":"seagod","beast5":"leviathan","beast6":"jelly","beast7":"turtle","beast8":"scorpion","beast9":"eater","beast10":"collector","beast11":"margin","beast12":"drafter"}
const SPEC={
"shark":{"file":"rig_shark","base":"","add":"swim","rate":.58,"blow":"blow","up":.42,"hit":.55,"spell":"blow","spell_up":.42,"spell_hit":.55,"flinch":.42,"deep":4.6,"float":.0,"bob":.05,"size":1.,
    "seam":Color(.95,.20,.14),"rim":Color(.36,.62,.80),
    # How fast a joint follows the pose it is given. Small = late.
    "late":{"Spine_1":26.,"Spine_2":19.,"Spine_3":14.,"Spine_4":11.,"Tail_0":8.5,"Upper_0":7.,"Lower_0":7.,"Upper_1":6.,"Lower_1":6.,"FinL_1":11.,"FinR_1":11.,"Dorsal":12.},"hang":{},
    "broken":[["Upper_0","Lower_0"],["Dorsal"],[]],"wide":1.15},
"seagod":{"file":"rig_seagod","base":"idle","add":"","rate":.18,"blow":"blow","up":.42,"hit":.56,"spell":"cast","spell_up":.44,"spell_hit":.71,"flinch":.45,"deep":6.6,"float":.0,"bob":.07,"size":1.28,
    "seam":Color(1.,.45,.20),"rim":Color(.42,.86,.90),
    "late":{"LeftLowerArm":22.,"LeftHand":13.,"Head":20.},
    # Hair and cloth: [how much they hang straight down, speed, sway in radians]
    "hang":{"Beard_0":[.55,11.,.03],"Beard_1":[.75,8.,.06],"Beard_2":[.80,5.5,.10],"HairLeft":[.6,8.,.05],"HairRight":[.6,8.,.05],
        "CapeL_0":[.5,9.,.05],"CapeL_1":[.8,6.,.09],"CapeL_2":[.9,4.,.14],"CapeR_0":[.5,9.,.05],"CapeR_1":[.8,6.,.09],"CapeR_2":[.9,4.,.14]},
    "broken":[[],[],[]],"wide":1.05},
"kraken":{"soft":true,"file":"rig_kraken","base":"idle","add":"","rate":.155,"blow":"blow","up":.42,"hit":.55,"spell":"cast","spell_up":.42,"spell_hit":.54,"flinch":.40,"deep":6.2,"float":.0,"bob":.08,"size":1.,
    "seam":Color(1.,.42,.55),"rim":Color(.52,.56,1.),"late":{"Mantle_1":9.,"EarL":8.,"EarR":8.,"Mantle_0":20.},
    "hang":{"BeardL_0":[.35,10.,.07],"BeardL_1":[.5,6.,.13],"BeardM_0":[.35,10.,.06],"BeardM_1":[.5,6.,.12],"BeardR_0":[.35,10.,.07],"BeardR_1":[.5,6.,.13]},
    "swell":"Mantle_1","broken":[["A1_3","A6_3"],[],[]],"wide":1.},
"dragon":{"soft":true,"file":"rig_dragon","base":"","add":"swim","rate":.27,"blow":"blow","up":.42,"hit":.55,"spell":"cast","spell_up":.42,"spell_hit":.52,"flinch":.45,"deep":6.4,"float":.06,"bob":.06,"size":.93,
    "seam":Color(.35,.85,1.),"rim":Color(.45,.85,1.),"late":{"ManeT":11.,"ManeL":9.,"ManeR":9.,"Chin":7.},"hang":{},
    "broken":[["Body_12"],[],[]],"wide":.82,"trail":["Head","Neck_2","Body_2","Body_4","Body_6","Body_8","Body_10","Body_12","Body_15"]},
"leviathan":{"soft":true,"file":"rig_leviathan","base":"","add":"swim","rate":.23,"blow":"blow","up":.42,"hit":.55,"spell":"cast","spell_up":.42,"spell_hit":.52,"flinch":.45,"deep":6.0,"float":.04,"bob":.06,"size":.90,
    "seam":Color(1.,.32,.70),"rim":Color(.80,.52,1.),"late":{"ManeT":10.,"ManeL":7.,"ManeR":7.,"PawL_0":12.,"PawR_0":12.,"PawL_1":7.,"PawR_1":7.},"hang":{},
    "broken":[["Body_11"],[],[]],"wide":1.1,"trail":["Head","Neck_1","Body_1","Body_3","Body_5","Body_7","Body_9","Body_11","Body_13"]},
# own: how much of her colour is her own light, for the night.
"phoenix":{"soft":true,"clean":true,"file":"rig_phoenix","base":"idle","add":"","rate":.19,"blow":"blow","up":.42,"hit":.55,"spell":"cast","spell_up":.42,"spell_hit":.53,"flinch":.42,"deep":-9.,"float":.15,"bob":.0,"size":.95,
    "seam":Color(1.,.72,.22),"rim":Color(1.,.46,.14),"own":.75,"fly":true,
    "late":{"WingL_1":24.,"WingR_1":24.,"WingL_2":15.,"WingR_2":15.,"Crest":9.,"Tail":12.,"LegL":9.,"LegR":9.,"T0_0":13.,"T1_0":13.,"T2_0":13.,"T3_0":13.,"T4_0":13.,"T0_1":8.5,"T1_1":8.5,"T2_1":8.5,"T3_1":8.5,"T4_1":8.5,"T0_2":6.,"T1_2":6.,"T2_2":6.,"T3_2":6.,"T4_2":6.},"hang":{},
    "broken":[["WingL_2"],["Crest"],[]],"wide":.62},
"jelly":{"soft":true,"clean":true,"file":"rig_jelly","base":"idle","add":"","rate":.155,"blow":"blow","up":.42,"hit":.55,"spell":"cast","spell_up":.42,"spell_hit":.54,"flinch":.45,"deep":5.4,"float":.02,"bob":.05,"size":1.,
    "seam":Color(1.,.80,.42),"rim":Color(.62,.72,1.),"own":.65,"late":{"Crown":20.,"Lobe_0":13.,"Lobe_1":13.,"Lobe_2":13.,"Lobe_3":13.,"Lobe_4":13.,"Lobe_5":13.,"Lobe_6":13.,"Lobe_7":13.,"FrillF_0":9.,"FrillR_0":9.,"FrillB_0":9.,"FrillL_0":9.,"FrillF_1":6.,"FrillR_1":6.,"FrillB_1":6.,"FrillL_1":6.},"hang":{},
    "broken":[["A1_2","A6_2"],[],[]],"wide":1.},
"turtle":{"soft":true,"clean":true,"file":"rig_turtle","base":"idle","add":"","rate":.27,"blow":"blow","up":.42,"hit":.55,"spell":"cast","spell_up":.42,"spell_hit":.53,"flinch":.45,"deep":5.6,"float":.20,"bob":.05,"size":1.,
    "seam":Color(1.,.74,.26),"rim":Color(.30,.72,.62),
    "late":{"Palm0_0":9.,"Palm1_0":8.,"Palm2_0":10.,"Palm0_1":5.5,"Palm1_1":5.,"Palm2_1":6.,"Tail_0":9.,"Tail_1":6.,"FinL_1":16.,"FinR_1":16.,"FinL_2":10.,"FinR_2":10.,"LegL_1":12.,"LegR_1":12.},"hang":{},
    # Drawn in under the shell: where the joint goes, and how small it gets.
    "tuck":{"Neck_0":[Vector3(-1.35,-.12,0.),.50],"Tail_0":[Vector3(.9,0.,0.),.4],"FinR_0":[Vector3(-.5,-.05,-.75),.5],"FinL_0":[Vector3(-.5,-.05,.75),.5],"LegR_0":[Vector3(.7,0.,-.55),.5],"LegL_0":[Vector3(.7,0.,.55),.5]},
    "broken":[["Tail_0"],["FinL_2"],[]],"wide":1.25},
"scorpion":{"soft":true,"clean":true,"file":"rig_scorpion","base":"idle","add":"","rate":.22,"blow":"blow","up":.42,"hit":.55,"spell":"cast","spell_up":.42,"spell_hit":.53,"flinch":.42,"deep":6.2,"float":.04,"bob":.05,"size":1.,
    "seam":Color(1.,.82,.40),"rim":Color(.62,.74,1.),"late":{"Tail_0":26.,"Tail_1":22.,"Tail_2":18.,"Tail_3":15.,"Tail_4":12.,"Tail_5":10.,"Sting":8.,"SnapL":16.,"SnapR":16.,"ClawL":20.,"ClawR":20.},"hang":{},
    "broken":[[],[],[]],"wide":.9},
# ring: the eclipse behind its head turns, and loses three pieces with every act.
"eater":{"soft":true,"clean":true,"file":"rig_eater","base":"idle","add":"","rate":.19,"blow":"blow","up":.42,"hit":.55,"spell":"cast","spell_up":.42,"spell_hit":.53,"flinch":.40,"deep":9.6,"float":.0,"bob":.07,"size":1.12,
    "seam":Color(1.,.84,.45),"rim":Color(.66,.50,1.),"ring":Vector3(.80,.60,0.),
    "late":{"Head":14.,"HighL_1":20.,"HighR_1":20.,"HighL_2":13.,"HighR_2":13.,"HighL_3":10.,"HighR_3":10.,"LowL_1":18.,"LowR_1":18.,"LowL_2":12.,"LowR_2":12.,"LowL_3":9.,"LowR_3":9.},
    "hang":{"RagL0_0":[.30,8.,.06],"RagL0_1":[.45,5.5,.11],"RagL0_2":[.55,4.,.17],"RagR0_0":[.30,8.,.06],"RagR0_1":[.45,5.5,.11],"RagR0_2":[.55,4.,.17],
        "RagL1_0":[.30,7.,.06],"RagL1_1":[.45,5.,.12],"RagL1_2":[.55,3.6,.18],"RagR1_0":[.30,7.,.06],"RagR1_1":[.45,5.,.12],"RagR1_2":[.55,3.6,.18]},
    "broken":[[],[],[]],"wide":1.15},
# hands: two arms from above the picture. One that is away on an errand (boat.away) is drawn up and out.
"collector":{"soft":true,"clean":true,"file":"rig_collector","base":"idle","add":"","rate":.17,"blow":"blow","up":.42,"hit":.55,"spell":"cast","spell_up":.42,"spell_hit":.53,"flinch":.45,"deep":9.,"float":.0,"bob":.05,"size":1.05,
    "seam":Color(1.,.80,.50),"rim":Color(.62,.80,.74),"hands":true,"late":{"HandR":18.,"HandL":18.,"F0_1R":14.,"F1_1R":13.,"F2_1R":12.,"F3_1R":11.,"F0_2R":10.,"F1_2R":9.,"F2_2R":9.,"F3_2R":8.},"hang":{},
    "broken":[[],[],[]],"wide":1.1},
# A drawing that comes loose from the chart. fury/chart.gd presses it flat and turns it to ink.
"margin":{"soft":true,"file":"rig_margin","base":"","add":"swim","rate":.25,"blow":"blow","up":.42,"hit":.55,"spell":"cast","spell_up":.42,"spell_hit":.52,"flinch":.45,"deep":6.0,"float":.06,"bob":.06,"size":.96,
    "seam":Color(1.,.62,.30),"rim":Color(.80,.74,.62),"late":{"Spout":9.,"EarL":8.,"EarR":8.,"WhiskL":6.,"WhiskR":6.,"FinL_0":12.,"FinR_0":12.,"FinL_1":7.,"FinR_1":7.},"hang":{},
    "broken":[["Body_10"],[],[]],"wide":1.15,"trail":["Head","Neck_1","Body_1","Body_3","Body_5","Body_7","Body_9","Body_11","Body_12"]},
# The tools of a mapmaker, standing up. stiff: it does not roll over when it falls, it kneels.
"drafter":{"soft":true,"clean":true,"file":"rig_drafter","base":"idle","add":"","rate":.17,"blow":"blow","up":.42,"hit":.55,"spell":"cast","spell_up":.42,"spell_hit":.53,"flinch":.45,"deep":9.,"float":.0,"bob":.04,"size":.94,
    "seam":Color(1.,.80,.45),"rim":Color(.80,.72,.55),"late":{"Needle":7.,"Hat":12.,"HandR":18.,"HandL":18.,"Seal":9.},
    "hang":{"CapeU":[.45,7.,.05],"CapeD":[.60,4.6,.11]},
    "broken":[[],[],[]],"wide":1.0}}
# The long ones: every joint of the trunk follows the pose a little later than the one before it.
const TRUNK=[24.,7.5]
# The ones with eight arms, and the joint near the tip of an arm.
const EIGHT={"kraken":6,"jelly":4}
# Blows that only raise the sea take the other clip: a spell, a breath, a roar, instead of a stab or a bite.
const SPELLS=["tidal","twin_tides","pillars","ink","whirl","breath","hail","spikes","pulse","coils","abyss","fire_ring","fire_rings","embers","boulders","landslide","brood","bloom","weave","crown","tide","deep","swallow","hunt","parade","ten","press","shake","sweep","clutter","spouts","loops","measure","hem","rubout","stamp"]
# Speed (radians a second) and damping (1 = no overshoot) of each drive.
const FEEL={"windup":[8.5,.95],"attack":[13.,.9],"hurt":[18.,.6],"submerge":[13.,1.],"coil":[6.,.9],"rage":[4.,1.],"breath":[9.,.9],"lean":[6.,.85]}
static var kept={}

static func rig(g,head,model):
    var kind:String=KIND[model]
    var spec:Dictionary=SPEC[kind]
    if not kept.has(kind):kept[kind]=load("res://art/%s.scn"%spec.file)
    var bones:Skeleton3D=kept[kind].instantiate()
    var mat:=ShaderMaterial.new()
    mat.shader=SKIN
    mat.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
    mat.set_shader_parameter("seam",Vector3(spec.seam.r,spec.seam.g,spec.seam.b))
    mat.set_shader_parameter("aura",Vector3(spec.rim.r,spec.rim.g,spec.rim.b))
    mat.set_shader_parameter("own",spec.get("own",0.))
    head.mesh=null
    head.material_override=mat
    head.scale*=spec.size
    head.add_child(bones)
    var skin:MeshInstance3D=bones.get_node("skin")
    skin.material_override=mat
    skin.layers=head.layers
    skin.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    skin.custom_aabb=AABB(Vector3(-9,-6,-8),Vector3(18,17,16)) if not spec.has("hands") else AABB(Vector3(-32,-6,-10),Vector3(46,44,20))
    var body={"node":head,"rig":bones,"beast":kind,"big":true,"coats":[mat],"arms":[],"age":0.,"yaw":head.rotation.y,"stage":0,"last":{},"parts":[1.,1.,1.],"gone":Vector3.ZERO,"now":{},
        "names":bones.get_meta("bones"),"up":bones.get_meta("parents"),"clips":bones.get_meta("clips"),"beat":0.,"late":[],"world":[],"state":[]}
    for i in body.names.size():
        var late:float=spec.late.get(body.names[i],0.)
        if spec.has("trail") and body.names[i].begins_with("Body_"):late=lerpf(TRUNK[0],TRUNK[1],int(body.names[i].get_slice("_",1))/15.)
        elif kind in EIGHT and body.names[i].begins_with("A"):late=lerpf(38.,15.,int(body.names[i].get_slice("_",1))/7.) if kind=="kraken" else lerpf(26.,9.,int(body.names[i].get_slice("_",1))/5.)
        body.late.append(late)
        body.world.append(Quaternion())
    if head.layers==1:
        var shadow:=MeshInstance3D.new()
        var pad:=PlaneMesh.new()
        pad.size=Vector2.ONE*(14. if kind in EIGHT else 16.)
        shadow.mesh=pad
        shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        shadow.material_override=ShaderMaterial.new()
        shadow.material_override.shader=preload("res://abyss_shadow47.gdshader") if kind in EIGHT else preload("res://titan_shadow.gdshader")
        shadow.material_override.set_shader_parameter("swell",preload("res://art/swell.png"))
        shadow.material_override.render_priority=-3
        head.add_child(shadow)
        shadow.top_level=true
        body.shadow=shadow
    return body

# --- timing ------------------------------------------------------------------
# A boss script says "attack" when the warning appears, and the sea strikes a second or two later. The beast gathers
# itself through the warning and strikes when the water does. Returns the time before (-) or after (+) the blow.
static func foresee(g,boat,body,phase:float)->float:
    var now:float=g.r.time
    var cast:float=boat.get("cast47",-8.)
    # A script may say "attack" again just before the sea strikes. He is in the middle of it already.
    if cast!=body.get("cast_seen",-99.) and SPEC[body.beast].has("soft") and body.get("land",-99.)>cast-.05 and body.get("land",-99.)<cast+.4:body.cast_seen=cast
    if cast!=body.get("cast_seen",-99.):
        body.cast_seen=cast
        body.land=cast
        body.spell=boat.has("king") and boat.king.get("name","") in SPELLS
        var first:=INF
        # A grasp, a whirlpool, ice from the sky: circles far from him that he himself calls down.
        var own:bool=SPEC[body.beast].has("soft") and boat.has("king")
        if absf(cast-now)<.1:
            if g.r.has("sea"):
                for list in ["lanes","rings","walls"]:
                    for s in g.r.sea[list]:
                        var at:float=s.get("end",s.get("go",-1.))
                        if absf(s.born-cast)<.02 and at-cast>.5:first=minf(first,at)
            for z in g.r.zones:
                if z.end-cast>.9 and z.end-cast<(3.6 if own else 2.4) and (own or z.has("column") or z.p.distance_to(boat.p)<1.):first=minf(first,z.end)
            # Rocks and young leave him long before they come down: he strikes as he lets go of them.
            for z in g.r.zones:
                if absf(z.get("born",-99.)-cast)<.05:
                    if z.has("rock"):first=minf(first,maxf(cast+.35,z.end-z.fly+.05))
                    elif z.has("young"):first=minf(first,cast+.35)
                    elif z.has("dart"):first=minf(first,maxf(cast+.35,z.end-z.fly+.05))
        if first<cast+(3.6 if own else 2.6):body.land=first
    if boat.has("king") and boat.king.get("charge_at",-99.)>maxf(cast,-90.):body.land=boat.king.charge_at
    # Down he goes, and comes up under the keel with the mouth open.
    if boat.has("king") and boat.king.has("move") and boat.king.move.has("up"):body.land=boat.king.move.up
    # Before the warning he only gathers himself: the blow waits until he knows when it lands.
    if phase<0. and now>=body.land:return minf(phase,-.35)
    return now-body.land

static func drive(boat,body,phase:float)->Dictionary:
    var wait:bool=body.get("land",0.)>body.get("cast_seen",0.)+.05 and phase<0.
    var act:={"windup":(maxf(.7,smoothstep(-.95,-.25,phase)) if wait else smoothstep(-.95,-.25,phase))*(1.-smoothstep(-.26,-.11,phase)),
        "attack":smoothstep(-.30,-.18,phase)*(1.-smoothstep(.42,1.35,phase)),
        "hurt":clampf(boat.get("flash",0.)*5.,0.,1.),"submerge":0.,"coil":0.,"rage":0.,"breath":0.,"lean":0.}
    if boat.get("rush",0.)>.1 and body.beast in ["shark","dragon","leviathan","turtle","scorpion","margin"]:act.attack=1.
    act.merge(boat.get("act",{}),true)
    if SPEC[body.beast].has("tuck") and act.coil>0.:
        # Inside the shell there is nothing to strike with: the shell itself jolts as the wave leaves it.
        body.jolt=act.attack
        act.windup*=1.-act.coil
        act.attack*=1.-act.coil
    else:body.jolt=0.
    if body.get("egg",false):
        for key in act:act[key]=0.
    return act

static func spring(store:Dictionary,key:String,goal:float,speed:float,damping:float,dt:float)->void:
    if not store.has(key):
        store[key]=goal
        store[key+"_v"]=0.
    var x:float=store[key]
    var v:float=store[key+"_v"]
    var steps:int=ceili(dt*120.)
    for i in steps:
        var h:float=dt/steps
        v+=((goal-x)*speed*speed-2.*damping*speed*v)*h
        x+=v*h
    store[key]=x
    store[key+"_v"]=v

# Turning has weight: he gathers way into a turn and eases out of it.
static func turn(body:Dictionary,goal:float,dt:float)->void:
    var want:float=clampf(angle_difference(body.yaw,goal)*3.2,-1.64,1.64)
    body.swing=lerpf(body.get("swing",0.),want,1.-exp(-dt*5.))
    body.yaw=wrapf(body.yaw+body.swing*dt,-PI,PI)

# --- pose ----------------------------------------------------------------------
# One moment of a clip, mixed into `pose` (turns as Vector4) with weight w. Returns where its root is.
static func lay(clip:Dictionary,at:float,w:float,pose:PackedVector4Array,way:Vector3)->Vector3:
    if w<=.001:return way
    var n:int=pose.size()
    var x:float=clampf(at,0.,1.)*(clip.frames-1)
    var i:int=mini(int(x),clip.frames-2)
    var f:float=x-i
    var table:PackedVector4Array=clip.turns
    for b in n:
        var a:Vector4=table[i*n+b]
        var c:Vector4=table[i*n+n+b]
        if a.dot(c)<0.:c=-c
        a=a.lerp(c,f)
        if a.dot(pose[b])<0.:a=-a
        pose[b]=pose[b].lerp(a,w).normalized()
    return way.lerp(clip.way[i].lerp(clip.way[i+1],f),w)

static func pose(g,body,t:float,act:Dictionary,light:float,dying:float,intro:bool,dt:float)->void:
    var spec:Dictionary=SPEC[body.beast]
    var clips:Dictionary=body.clips
    var bones:Skeleton3D=body.rig
    if intro:
        dt=clampf(t-body.get("t",t),0.,.1)
        # He comes up, gathers himself over the title and strikes at the glass.
        act={"windup":smoothstep(.9,1.5,t)*(1.-smoothstep(2.05,2.2,t)),"attack":smoothstep(2.08,2.2,t)*(1.-smoothstep(2.6,3.4,t)),"breath":(smoothstep(.2,.5,t)*(1.-smoothstep(.8,1.3,t))) if clips.has("breath") else 0.}
    body.t=t
    var now:Dictionary=body.now
    var eased:Dictionary={}
    for key in FEEL:spring(now,key,0. if dying>0. and key!="hurt" else float(act.get(key,0.)),FEEL[key][0],FEEL[key][1],dt)
    for key in FEEL:eased[key]=clampf(now[key],0.,1.15)
    for i in 3:body.gone[i]=move_toward(body.gone[i],0. if body.parts[i]>0. else 1.,dt*1.5)
    var wind:float=eased.windup
    var blow:float=eased.attack
    # Past the top of the blow he follows through to rest instead of running the clip backwards.
    if blow>.985 or (blow>.5 and now.attack_v<-.2):body.past=true
    elif blow<(.003 if spec.has("soft") else .04):body.past=false
    var move:String=spec.spell if body.get("spell",false) else spec.blow
    var up:float=spec.spell_up if body.get("spell",false) else spec.up
    var hit:float=spec.spell_hit if body.get("spell",false) else spec.hit
    var at:float=lerpf(hit,1.,smoothstep(.0,1.,1.-minf(1.,blow))) if body.get("past",false) else lerpf(up,hit,minf(1.,blow))
    # The blow takes over from the wind-up at full strength, so he never sags back to rest between the two.
    if blow<.02:body.held=smoothstep(0.,.45,wind)
    elif body.get("past",false):body.held=0.
    # A blow out of nothing goes straight from where he is to the strike, not by way of the wind-up.
    if blow<.02:body.cold=spec.has("soft") and wind<.35
    # And a forewarned one starts from where the wind-up really is, slowly for the first frames.
    elif spec.has("soft") and not body.get("past",false):at=lerpf(body.get("from",up),hit,pow(minf(1.,blow),1.15))
    if body.get("cold",false) and not body.get("past",false):at=hit
    body.beat=fposmod(body.beat+dt*spec.rate*(1.+.35*eased.rage)*(1.+.5*wind),1.)
    var pose:=PackedVector4Array()
    pose.resize(bones.get_bone_count())
    pose.fill(Vector4(0,0,0,1))
    var way:Vector3=lay(clips[spec.base],body.beat,1.,pose,Vector3.ZERO) if spec.base!="" else lay(clips[move],0.,1.,pose,Vector3.ZERO)
    var roar:float=maxf(eased.breath,0. if spec.has("fly") else eased.submerge*.9)
    if clips.has("breath"):way=lay(clips.breath,fposmod(t*.6,1.),roar,pose,way)
    else:way=lay(clips.cast,.70+.05*sin(t*2.3),roar,pose,way)
    way=lay(clips.coil if clips.has("coil") else clips.cast,0. if clips.has("coil") else .42,eased.coil,pose,way)
    # While he waits for the sea he keeps breathing: a little of the idle stays, and the tension comes and goes.
    var tense:float=up*smoothstep(0.,1.,minf(1.,wind))*(1.-(.05+.05*sin(t*2.9) if spec.has("soft") else 0.))
    if blow<.02:body.from=tense
    var grip:float=.86 if spec.base!="" and spec.has("soft") else 1.
    var handed:bool=spec.has("soft") and blow>=.02 and not body.get("cold",false)
    way=lay(clips[move],tense,0. if handed else smoothstep(0.,.45,wind)*grip,pose,way)
    if spec.has("clean") and blow>=.02 and not body.get("past",false) and not body.get("cold",false):
        # Straight from the pose he waits in to the strike, without the last bit of the wind-up in between.
        way=lay(clips[move],body.get("from",up),maxf(smoothstep(0.,.30,blow),body.held*grip),pose,way)
        way=lay(clips[move],lerpf(up,hit,pow(minf(1.,blow),1.15)),smoothstep(0.,.80,blow),pose,way)
    else:way=lay(clips[move],at,maxf(smoothstep(0.,1. if body.get("cold",false) and not body.get("past",false) else .30,blow),body.held*(grip if spec.has("soft") and blow>=.02 else smoothstep(0.,.02,blow))),pose,way)
    way=lay(clips.hurt,.5,spec.flinch*eased.hurt,pose,way)
    if dying>0.:way=lay(clips.death,minf(1.,dying*1.7),smoothstep(0.,.10,dying),pose,way)
    # Late parts
    if body.state.is_empty():
        for p in pose:body.state.append(p)
    var swim:float=(1.+.45*eased.rage)*(1.-.6*blow)*(1.-.5*eased.coil)*(1.-dying)
    var extra:Dictionary=clips.get(spec.add,{})
    var x:float=body.beat*(extra.get("frames",2)-1)
    var heads:PackedVector3Array=bones.get_meta("heads")
    var spun:float=wrapf(body.node.rotation.y-body.get("faced",body.node.rotation.y),-PI,PI)
    body.faced=body.node.rotation.y
    for b in pose.size():
        var goal:Vector4=pose[b]
        if body.late[b]>0. and dt>0.:
            var s:Vector4=body.state[b]
            if s.dot(goal)<0.:s=-s
            goal=s.lerp(goal,1.-exp(-dt*body.late[b])).normalized()
            body.state[b]=goal
        var q:=Quaternion(goal.x,goal.y,goal.z,goal.w)
        if extra:
            var i:int=mini(int(x),extra.frames-2)
            var c:Vector4=extra.turns[i*pose.size()+b].lerp(extra.turns[(i+1)*pose.size()+b],x-i)
            c=Vector4(0,0,0,1).lerp(c,swim).normalized()
            q=q*Quaternion(c.x,c.y,c.z,c.w)
        var id:String=body.names[b]
        var above:Quaternion=body.world[body.up[b]] if body.up[b]>=0 else Quaternion()
        if spec.hang.has(id):
            # Hair and cloth keep to the plumb line, come along late, and never stop moving.
            var h:Array=spec.hang[id]
            var sway:float=h[2]*(1.+1.2*wind)
            var side:float=-1. if id.contains("L_") or id.ends_with("Left") else 1.
            var want:Quaternion=above.slerp(Quaternion(),h[0])*Quaternion.from_euler(Vector3(sway*sin(t*1.25+b*.9)*side,0.,sway*sin(t*1.7+b*.7)+.10*blow))
            var was:Quaternion=body.get("hang_"+id,want)
            was=Quaternion(Vector3.UP,-spun)*was
            want=was.slerp(want,1.-exp(-dt*h[1])) if dt>0. else was
            body["hang_"+id]=want
            q=above.inverse()*want
        elif b==0 or body.up[b]==0:
            if id=="Root":q=Quaternion.from_euler(Vector3(now.lean*.28,-now.lean*.30,0.))*q
            elif id=="Hips":q=q*Quaternion.from_euler(Vector3(now.lean*.22,-now.lean*.25,0.))
        # The title card looks up at him from the water: he bows his head to it.
        if intro and id=="Head" and spec.has("trail"):q=q*Quaternion(Vector3.BACK,-.52*smoothstep(0.,.5,wind+roar)*(1.-.6*blow))
        if intro and id=="Head" and (spec.has("fly") or spec.has("tuck") or spec.has("ring")):q=q*Quaternion(Vector3.BACK,(-.62 if spec.has("fly") else -.80*smoothstep(0.,.5,wind+roar))*(1.-.8*blow))
        # A broken fin is a stump, a broken jaw hangs to one side.
        if body.gone.z>0. and id=="Jaw":q=q.slerp(Quaternion.from_euler(Vector3(.22,.10,-.62)),body.gone.z*.8)
        body.world[b]=above*q
        bones.set_bone_pose_rotation(b,q)
    for i in 3:
        for id in spec.broken[i]:bones.set_bone_pose_scale(bones.find_bone(id),Vector3.ONE*(1.-.62*smoothstep(0.,1.,body.gone[i])))
    if spec.has("swell"):
        # He breathes: the dome fills and sinks, and fills more before a blow.
        var full:float=.035*sin(t*1.5)+.07*wind-.05*minf(1.,blow)-.10*dying
        bones.set_bone_pose_scale(bones.find_bone(spec.swell),Vector3(1.+full,1.-full*.6,1.+full))
    bones.set_bone_pose_position(0,heads[0]+way)
    if spec.has("tuck"):shell(body,spec,eased.coil,heads,way,dt)
    if spec.has("fly"):egg(body,t,heads,way,dt)
    if spec.has("ring"):eclipse(body,spec,t,eased,intro,dt)
    if spec.has("hands"):hands(g,body,heads,intro,dt)
    if intro:body.node.position.y=(3.4 if spec.has("fly") else -5.5)*(1.-smoothstep(.15,1.35,t))*body.node.scale.y
    dress(g,body,t,eased,light,dying,intro)
    if not intro:mark(g,body,eased,dying,dt)

# Head and flippers go in under the shell, and the shell spins. It comes to rest on the old heading, after a whole turn.
static func shell(body,spec,tuck:float,heads,way:Vector3,dt:float)->void:
    var bones:Skeleton3D=body.rig
    var k:float=smoothstep(0.,1.,tuck)
    for id in spec.tuck:
        var b:int=bones.find_bone(id)
        bones.set_bone_pose_position(b,heads[b]-heads[body.up[b]]+spec.tuck[id][0]*k)
        bones.set_bone_pose_scale(b,Vector3.ONE*lerpf(1.,spec.tuck[id][1],k)*(1. if not id in spec.broken[0] else 1.-.62*body.gone.x))
    var now:Dictionary=body.now
    if not now.has("spin"):
        now.spin=0.
        now.spin_v=0.
    if body.act.get("coil",0.)>.5 if body.has("act") else false:
        now.spin_v=lerpf(now.spin_v,11.5+5.*body.get("jolt",0.),1.-exp(-dt*3.2))
        now.spin+=now.spin_v*dt
        body.stop=ceilf((now.spin+now.spin_v*.30)/TAU)*TAU
    elif body.has("stop"):
        spring(now,"spin",body.stop,4.6,1.,dt)
        if absf(now.spin-body.stop)<.002 and absf(now.spin_v)<.01:
            now.spin=0.
            now.spin_v=0.
            body.erase("stop")
    spring(now,"jolt",body.get("jolt",0.),16.,.5,dt)
    bones.set_bone_pose_rotation(0,Quaternion(Vector3.UP,-now.spin)*bones.get_bone_pose_rotation(0))
    bones.set_bone_pose_position(0,heads[0]+way+Vector3.DOWN*.34*now.jolt)

# The Star Eater: the ring turns, the pieces it has lost shrink away, and when the eclipse is full it stands wider.
const LEFT=[10,7,4,0]
static func eclipse(body,spec,t:float,now,intro:bool,dt:float)->void:
    var bones:Skeleton3D=body.rig
    var act:int=0 if intro else clampi(body.stage,0,3)
    bones.set_bone_pose_rotation(bones.find_bone("Ring"),Quaternion(spec.ring,body.get("turned",0.)))
    body.turned=fposmod(body.get("turned",0.)+dt*(.16+.20*now.rage),TAU)
    if not body.has("held_pieces"):
        body.held_pieces=[]
        for i in 10:body.held_pieces.append(1. if i<LEFT[act] else 0.)
    for i in 10:
        body.held_pieces[i]=move_toward(body.held_pieces[i],1. if i<LEFT[act] else 0.,dt*1.4)
        var s:float=body.held_pieces[i]
        # One that breaks away swells first.
        bones.set_bone_pose_scale(bones.find_bone("S%d"%i),Vector3.ONE*maxf(.001,s*(1.+1.6*sin(PI*s))*(1.+.10*sin(t*3.+i))))
    body.full_now=lerpf(body.get("full_now",1.),1.34 if act==3 else 1.,1.-exp(-dt*1.6))
    bones.set_bone_pose_scale(bones.find_bone("Halo"),Vector3.ONE*(body.full_now+.025*sin(t*2.1)+.07*now.windup))
    bones.set_bone_pose_scale(bones.find_bone("Maw"),Vector3.ONE*(1.+.07*sin(t*3.3)+.42*now.breath+.16*now.windup))
    preload("res://fury/gullet.gd").dress(body,t,clampf(now.breath+.4*now.windup,0.,1.))

# The Collector: an arm whose hand is busy elsewhere is not here. It leaves the way it came, up its own sleeve.
static func hands(g,body,heads,intro:bool,dt:float)->void:
    var bones:Skeleton3D=body.rig
    var away:Array=body.get("busy",[0.,0.])
    # On a shelf, a card or a poster there is no battle clock: both hands are simply there.
    var still:bool=not g.r.has("time")
    intro=intro and not still
    if not body.has("out"):body.out=[1.,1.] if intro else [0.,0.]
    for i in 2:
        var goal:float=0. if still or not intro and g.r.time>=away[i] else (1. if not intro else 0.)
        body.out[i]=move_toward(body.out[i],goal,dt*(1.7 if not intro else .9))
        var k:float=smoothstep(0.,1.,body.out[i])
        var b:int=bones.find_bone("ArmR" if i==0 else "ArmL")
        bones.set_bone_pose_position(b,heads[b]-heads[0]+Vector3(-11.,12.,.8 if i==0 else -.8)*k)
    g.kings.jar.dress(g,body)

# The Phoenix and her egg: it closes round her as she shrinks, rocks harder as the hour comes near, and bursts open.
static func egg(body,t:float,heads,way:Vector3,dt:float)->void:
    var bones:Skeleton3D=body.rig
    var now:Dictionary=body.now
    spring(now,"egg",float(body.get("egg",false)),6.5,.85,dt)
    var e:float=clampf(now.egg,0.,1.)
    # sea.gd makes the whole beast small in one frame. Here the change is spread over half a second.
    var full:float=body.get("full",1.)
    if not body.has("grown") or dt<=0.:body.grown=body.get("grown",full)
    body.grown=lerpf(body.grown,full,1.-exp(-dt*5.))
    bones.scale=Vector3.ONE*(body.grown/full)
    bones.set_bone_pose_scale(bones.find_bone("Bird"),Vector3.ONE*maxf(.001,1.-smoothstep(.10,.80,e)))
    var low:int=bones.find_bone("EggLow")
    var top:int=bones.find_bone("EggTop")
    var in_:float=smoothstep(.05,.75,e)
    bones.set_bone_pose_scale(low,Vector3.ONE*maxf(.001,2.1*in_))
    if e<.002:return
    var near:float=body.get("hatch",0.)
    var rock:float=(.05+.16*near)*sin(t*(3.+5.*near))*in_
    bones.set_bone_pose_rotation(low,Quaternion.from_euler(Vector3(rock*.7,0.,rock)))
    bones.set_bone_pose_position(low,heads[low]-heads[0]-way+Vector3(0.,-.62*in_+.10*sin(t*2.1),0.))
    var open:float=1.-smoothstep(.45,1.,e)
    bones.set_bone_pose_position(top,heads[top]-heads[low]+Vector3(-.5*open,1.9*open+.05*near*absf(sin(t*7.)),0.))
    bones.set_bone_pose_rotation(top,Quaternion(Vector3.BACK,1.1*open))

static func dress(g,body,t,now,light,dying,intro):
    var mat:ShaderMaterial=body.coats[0]
    mat.set_shader_parameter("clock",t)
    mat.set_shader_parameter("night",.34 if intro else g.tides.night)
    mat.set_shader_parameter("bolt",light)
    mat.set_shader_parameter("charge",maxf(maxf(now.windup,.8*body.now.get("egg",0.)*(.6+.4*sin(t*4.))),maxf(now.breath,now.attack*.6)))
    mat.set_shader_parameter("fadeout",dying)
    mat.set_shader_parameter("flash",body.get("pain",0.)*3.)
    mat.set_shader_parameter("frost",body.get("ice",0.))
    mat.set_shader_parameter("rage",now.rage)
    mat.set_shader_parameter("broken",body.gone)

static func spot(body,id:String,off:=Vector3.ZERO)->Vector3:
    var bones:Skeleton3D=body.rig
    return bones.global_transform*(bones.get_bone_global_pose(bones.find_bone(id))*off)

# Shadow on the water, the points other systems ask for, and white water where the hide cuts the surface.
static func mark(g,body,now,dying,dt):
    var head:MeshInstance3D=body.node
    var chain:Array
    var pairs:Array=[]
    if body.beast=="shark":
        body.mouth=spot(body,"Head",Vector3(2.4,.1,0.))
        for i in [0,7]:body["elbow"+str(i)]=spot(body,"Head",Vector3(1.8,-.5,-.7 if i==0 else .7))
        chain=[body.mouth,spot(body,"Head"),spot(body,"Spine_1"),spot(body,"Spine_2"),spot(body,"Spine_3"),spot(body,"Spine_4"),spot(body,"Tail_0"),spot(body,"Tail_0",Vector3(-1.1,0.,0.))]
    elif EIGHT.has(body.beast):
        body.mouth=spot(body,"Mantle_0",Vector3(2.,.5,0.)) if body.beast=="kraken" else spot(body,"Crown",Vector3(2.6,-.6,0.))
        for i in 8:body["elbow"+str(i)]=spot(body,"A%d_%d"%[i,EIGHT[body.beast]])
    elif body.beast=="phoenix":
        body.mouth=spot(body,"Head",Vector3(1.6,.1,0.))
        body.elbow0=spot(body,"WingL_2",Vector3(-.4,.2,-2.4))
        body.elbow7=spot(body,"WingR_2",Vector3(-.4,.2,2.4))
        var at:Vector3=spot(body,"Body")
        pairs=[[at,spot(body,"Head",Vector3(.6,0.,0.))],[at,spot(body,"T2_2")],[spot(body,"Tail"),spot(body,"T0_2")],[spot(body,"Tail"),spot(body,"T4_2")]]
        for s in ["L","R"]:
            var wrist:Vector3=spot(body,"Wing%s_2"%s)
            pairs.append([spot(body,"Wing%s_0"%s),wrist])
            pairs.append([wrist,body.elbow0 if s=="L" else body.elbow7])
    elif body.beast=="turtle":
        body.mouth=spot(body,"Head",Vector3(2.3,-.1,0.))
        for i in [0,7]:body["elbow"+str(i)]=spot(body,"Fin%s_2"%("L" if i==0 else "R"),Vector3(-.6,0.,-.6 if i==0 else .6))
        for q in [[-2.,0.,2.,0.],[-1.2,1.4,1.2,1.4],[-1.2,-1.4,1.2,-1.4]]:pairs.append([spot(body,"Root",Vector3(q[0],.3,q[1])),spot(body,"Root",Vector3(q[2],.3,q[3]))])
        pairs.append([spot(body,"Neck_0"),spot(body,"Head",Vector3(1.,-.4,0.))])
        for s in ["L","R"]:
            pairs.append([spot(body,"Fin%s_0"%s),body.elbow0 if s=="L" else body.elbow7])
            pairs.append([spot(body,"Leg%s_0"%s),spot(body,"Leg%s_1"%s,Vector3(-.4,0.,-.4 if s=="L" else .4))])
    elif body.beast=="scorpion":
        body.mouth=spot(body,"Head",Vector3(1.6,0.,0.))
        for i in [0,7]:body["elbow"+str(i)]=spot(body,"ClawL" if i==0 else "ClawR",Vector3(2.9,-.4,0.))
        pairs=[[spot(body,"Root",Vector3(-2.2,.2,0.)),spot(body,"Head",Vector3(1.,-.2,0.))],[spot(body,"Root",Vector3(-1.2,.1,-1.)),spot(body,"Root",Vector3(1.4,.1,1.))],[spot(body,"Tail_1"),spot(body,"Tail_3")],[spot(body,"Tail_3"),spot(body,"Sting")]]
        for s in ["L","R"]:
            pairs.append([spot(body,"Arm%s_0"%s),spot(body,"Claw%s"%s)])
            pairs.append([spot(body,"Claw%s"%s),spot(body,"Claw%s"%s,Vector3(2.6,-.3,-.4 if s=="R" else .4))])
    elif body.beast=="eater":
        body.mouth=spot(body,"Maw")
        for i in [0,7]:body["elbow"+str(i)]=spot(body,"HighL_3" if i==0 else "HighR_3",Vector3(.8,0.,0.))
        pairs=[[spot(body,"Root"),spot(body,"Chest",Vector3(0.,1.4,0.))],[spot(body,"Neck"),spot(body,"Halo",Vector3(-.6,2.,0.))],[spot(body,"Ring",Vector3(0.,0.,-1.8)),spot(body,"Ring",Vector3(0.,0.,1.8))]]
        for s in ["L","R"]:
            pairs.append([spot(body,"High%s_0"%s),spot(body,"High%s_3"%s)])
            pairs.append([spot(body,"Low%s_0"%s),spot(body,"Low%s_3"%s)])
    elif body.beast=="drafter":
        body.mouth=spot(body,"Head",Vector3(1.2,1.1,0.))
        for i in [0,7]:body["elbow"+str(i)]=spot(body,"HandR" if i==0 else "HandL",Vector3(.6,-3.6,0.))
        for s in ["L","R"]:
            pairs.append([spot(body,"Leg"+s),spot(body,"Leg"+s,Vector3(0.,-4.4,-2. if s=="L" else 2.))])
            pairs.append([spot(body,"Up"+s),spot(body,"Hand"+s)])
        pairs.append([spot(body,"Body"),spot(body,"Head",Vector3(0.,1.6,0.))])
    elif body.beast=="collector":
        body.mouth=spot(body,"HandR",Vector3(1.,0.,0.))
        for i in [0,7]:body["elbow"+str(i)]=spot(body,"TipA",Vector3(3.6,0.,0.)) if i==0 else spot(body,"F1_2R",Vector3(.5,0.,0.))
        for s in ["L","R"]:
            pairs.append([spot(body,"Hand"+s,Vector3(-3.,0.,0.)),spot(body,"Hand"+s)])
            pairs.append([spot(body,"Hand"+s),spot(body,"Hand"+s,Vector3(2.2,0.,0.))])
            for k in 2:pairs.append([spot(body,"F%d_0%s"%[k*3,s]),spot(body,"F%d_2%s"%[k*3,s])])
    elif SPEC[body.beast].has("trail"):
        body.mouth=spot(body,"Head",Vector3(2.5,-.1,0.))
        for i in [0,7]:body["elbow"+str(i)]=spot(body,"Head",Vector3(1.6,-.5,-.7 if i==0 else .7))
        for id in SPEC[body.beast].trail:chain.append(spot(body,id))
    else:
        body.mouth=spot(body,"Head",Vector3(.9,.4,0.))
        body.elbow0=head.to_global(Vector3(1.9,0.,-1.1))
        body.elbow7=head.to_global(Vector3(1.9,0.,1.5))
        chain=[head.global_position,spot(body,"UpperChest"),spot(body,"Head"),spot(body,"Head",Vector3(0.,1.2,0.))]
        for id in [["LeftUpperArm",Vector3.ZERO],["LeftHand",Vector3(.1,-.4,-.4)],["RightHand",Vector3(-2.6,-.3,.3)],["RightHand",Vector3(4.,-.3,.3)]]:chain.append(spot(body,id[0],id[1]))
    if body.has("shadow"):
        var size:float=head.scale.x
        var blots:=PackedVector4Array()
        if EIGHT.has(body.beast):
            for i in 8:
                var a:Vector3=spot(body,"A%d_1"%i)-head.global_position
                var b:Vector3=body["elbow"+str(i)]-head.global_position
                blots.append(Vector4(a.x+.25*maxf(0.,a.y),a.z-.12*maxf(0.,a.y),b.x+.4*maxf(0.,b.y),b.z-.2*maxf(0.,b.y))/size)
        for q in pairs:
            var a:Vector3=q[0]-head.global_position
            var b:Vector3=q[1]-head.global_position
            blots.append(Vector4(a.x+.5*maxf(0.,a.y),a.z-.23*maxf(0.,a.y),b.x+.5*maxf(0.,b.y),b.z-.23*maxf(0.,b.y))/size)
        for i in chain.size()-1:
            if body.beast=="seagod" and i in [3,5]:continue
            # What is under water throws no shadow on it.
            if chain.size()>8 and maxf(chain[i].y,chain[i+1].y)<-.7*size:continue
            var a:Vector3=chain[i]-head.global_position
            var b:Vector3=chain[i+1]-head.global_position
            blots.append(Vector4(a.x+.5*maxf(0.,a.y),a.z-.23*maxf(0.,a.y),b.x+.5*maxf(0.,b.y),b.z-.23*maxf(0.,b.y))/size)
        while blots.size()<8:blots.append(blots[0] if blots.size() else Vector4(99.,99.,99.,99.))
        body.shadow.global_position=Vector3(head.global_position.x,.019,head.global_position.z)
        body.shadow.scale=head.scale
        var mat:ShaderMaterial=body.shadow.material_override
        mat.set_shader_parameter("shadows",blots)
        if EIGHT.has(body.beast):mat.set_shader_parameter("fine",g.d.quality>0)
        else:mat.set_shader_parameter("wide",SPEC[body.beast].wide)
        mat.set_shader_parameter("clock",g.clock)
        mat.set_shader_parameter("fade",1.-(1.-clampf(now.submerge,0.,1.))*(1.-dying))
    if body.beast=="shark" and dt>0. and g.clock>=body.get("cut_at",0.):
        body.cut_at=g.clock+.16
        for i in range(2,7):
            var a:Vector3=chain[i]
            var b:Vector3=chain[i+1]
            if absf(a.y)<.9*head.scale.x:
                g.surface.stamp(Vector2(a.x,a.z),Vector2(b.x-a.x,b.z-a.z).normalized(),1.7*head.scale.x,1.4*head.scale.x,2.,.34*(1.-now.submerge))
    if EIGHT.has(body.beast) and dt>0.:
        # Every arm tip that comes down through the surface throws up a little water.
        for i in 8:
            var tip:Vector3=body["elbow"+str(i)]
            var was:Vector3=body.last.get(i,tip)
            if was.y>.25 and tip.y<=.25 and tip.distance_squared_to(was)<3.:g.surface.stamp(Vector2(tip.x,tip.z),Vector2(tip.x-head.global_position.x,tip.z-head.global_position.z).normalized(),2.4,1.5,2.,.7*(1.-now.submerge))
            body.last[i]=tip
    elif body.beast=="turtle" and dt>0. and g.clock>=body.get("cut_at",0.):
        # The flippers pull water.
        body.cut_at=g.clock+.16
        for i in [0,7]:
            var tip:Vector3=body["elbow"+str(i)]
            var was:Vector3=body.last.get(i,tip)
            var pull:=Vector2(tip.x-was.x,tip.z-was.z)
            if pull.length()>.07 and pull.length()<3. and now.submerge<.5:g.surface.stamp(Vector2(tip.x,tip.z),pull.normalized(),2.2*head.scale.x,1.5*head.scale.x,2.,minf(.55,pull.length()*1.6))
            body.last[i]=tip
    elif SPEC[body.beast].has("trail") and dt>0. and g.clock>=body.get("cut_at",0.):
        # White water where the back goes under and comes up again.
        body.cut_at=g.clock+.16
        for i in range(1,chain.size()-1):
            var a:Vector3=chain[i]
            var b:Vector3=chain[i+1]
            if a.y*b.y>=0.:continue
            var p:Vector3=a.lerp(b,a.y/(a.y-b.y))
            g.surface.stamp(Vector2(p.x,p.z),Vector2(b.x-a.x,b.z-a.z).normalized(),2.1*head.scale.x,1.6*head.scale.x,2.,.5*(1.-now.submerge))

# --- a single arm of the Kraken ---------------------------------------------------
# The guards, the grasp and the slam: one skinned arm, its ten joints laid along a curve (25 points, in its own space).
static func tentacle(layers:int)->Skeleton3D:
    if not kept.has("arm"):kept.arm=load("res://art/rig_arm.scn")
    var bones:Skeleton3D=kept.arm.instantiate()
    var mat:=ShaderMaterial.new()
    mat.shader=SKIN
    mat.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
    mat.set_shader_parameter("seam",Vector3(1.,.42,.55))
    mat.set_shader_parameter("aura",Vector3(.52,.56,1.))
    var skin:MeshInstance3D=bones.get_node("skin")
    skin.material_override=mat
    skin.layers=layers
    skin.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    skin.custom_aabb=AABB(Vector3(-8,-9,-8),Vector3(16,18,16))
    bones.set_meta("coat",mat)
    return bones

static func lash(bones:Skeleton3D,line:PackedVector3Array,thick:float,roll:float)->void:
    var n:int=bones.get_bone_count()
    var side:=Vector3.BACK
    for k in n:
        var x:float=k*(line.size()-1)/float(n)
        var i:int=mini(int(x),line.size()-2)
        var p:Vector3=line[i].lerp(line[i+1],x-i)
        var to:int=mini(line.size()-1,i+2)
        var f:Vector3=(line[to]-line[maxi(0,i-1)]).normalized()
        side=(side-f*side.dot(f)).normalized()
        bones.set_bone_pose_position(k,p)
        bones.set_bone_pose_rotation(k,(Basis(f,roll)*Basis(f,side.cross(f),side)).get_rotation_quaternion())
        # A short curve squeezes the joints together instead of crumpling them.
        var next:float=(k+1)*(line.size()-1)/float(n)
        var j:int=mini(int(next),line.size()-2)
        bones.set_bone_pose_scale(k,Vector3(p.distance_to(line[j].lerp(line[j+1],next-j))*n/5.,thick,thick))
