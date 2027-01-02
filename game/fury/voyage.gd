extends "res://sea.gd"

const Dock=preload("res://fury/loadout.gd")
const Coral=preload("res://fury/coral.gd")
var dock=Dock.new()
var trial_port=dock
var story_port=Dock.new()
var stop_index=-1
var pilot=0
var run_type="story"
var rules=preload("res://fury/battle.gd").new()
var arms=preload("res://fury/arms.gd").new()
var studio=preload("res://fury/studio.gd").new()
var hulls=preload("res://fury/hulls.gd").new()
var feel=preload("res://fury/feel.gd").new()
var kings=preload("res://fury/kings.gd").new()
var tidings=preload("res://fury/tidings.gd").new()
var foes=preload("res://fury/foes.gd").new()
var siege=preload("res://fury/siege.gd").new()
var chase=preload("res://fury/hunt.gd").new()
var sides=preload("res://fury/sides.gd").new()
var armada=preload("res://fury/armada.gd").new()
const Kin=preload("res://fury/fleet_data.gd")
var coast=bastions
var market=preload("res://fury/market.gd").new()
var cloud=preload("res://fury/cloud.gd").new()
var league=preload("res://fury/league.gd").new()
var chain_slow=0.
var boss_trip=false
var sea_test={}
# The two ships bought with gold: fury/craft.gd.
var craft=preload("res://fury/craft.gd").new()
var primer=preload("res://fury/prime.gd").new()

func prime_mobile():
    await primer.prepare(self)

func _process(delta):
    if primer.active:return
    # An advert covers the screen: the sea waits under it.
    if market.busy:return
    if mode=="play" and run_type!="demo" and r.get("start",false):
        dock.journal.sample(Time.get_ticks_usec())
    if chain_slow>0 and mode=="play":
        chain_slow=maxf(0.,chain_slow-delta)
        delta*=.38
    # The boss card replaces the older full-stop arrival.
    if mode=="play" and r.get("boss",false):r.arrival_seen=true
    super._process(delta)
    if mode=="breather":
        chase.rest(self,minf(delta,.1))
        ui.queue_redraw()
        return
    # The sea keeps moving behind the result screen.
    if mode=="result" and finale<=0. and not ui.cover:
        var dt=minf(delta,.1)
        clock+=dt
        age_effects(dt)
        visuals(dt)
        ui.queue_redraw()

func _init():
    ui.free()
    ui=preload("res://fury/admiral.gd").new()

func _ready():
    super._ready()
    add_child(market)
    market.setup(self)
    add_child(cloud)
    cloud.setup(self)
    add_child(league)
    league.setup(self)
    if ui.desktop and not test and DisplayServer.get_name()!="headless":
        get_tree().auto_accept_quit=false
        get_window().close_requested.connect(close_port,CONNECT_ONE_SHOT)

func close_port():
    # Let the audio mixer release the active voices before the tree is torn down.
    set_process(false)
    ui.set_process_input(false)
    persist()
    for voice in sfx+score.tracks+powder.voices+[artillery.gust]:voice.stop()
    await get_tree().create_timer(.25).timeout
    get_tree().quit()

func open_profile(_sparring):
    book.path=""
    story_port.campaign()
    if test:
        trial_port.path=""
        story_port.path=""
    # First launch follows the phone; a saved choice replaces this.
    if not test:story_port.lang=preload("res://fury/lang.gd").from_locale(OS.get_locale())
    trial_port.restore()
    story_port.restore()
    trial_port.lang=story_port.lang
    dock=trial_port if test else story_port
    d=book.d
    d.intro=true
    d.cinema=false
    d.shake=false
    d.sound=dock.sound
    d.quality=2
    d.build.fill(0)
    d.rank.fill(0)
    apply_settings()
    home()

var tiers=preload("res://tiers.gd").new()
func apply_settings():
    if not ui.desktop:tiers.settle(self)
    super.apply_settings()
    mobile_detail()

func mobile_detail():
    if not ui.desktop:tiers.apply(self)

# -1 automatic, 0 low, 1 medium, 2 high.
func set_tier(id):tiers.pick(self,id)
# The settings sheet counts Auto, High, Medium, Low.
func set_detail(id):
    var want=[-1,2,1,0][clampi(id,0,3)]
    if want!=tiers.choice:set_tier(want)

func switch_port():
    if mode!="home":return
    dock=trial_port if dock==story_port else story_port
    d.sound=dock.sound
    apply_settings()
    home()

func persist():
    last_save=0.
    if dock==story_port:cloud.dirty=true
    if dock.save()!=OK:say("Không thể lưu cấu hình cảng")

func home():
    if bastions==siege:siege.clear_out(self)
    bastions=coast
    sides.rest()
    var returning=run_type=="demo" and not sea_test.is_empty()
    if mode=="pause" and not returning and r.get("start",false):dock.journal.record(self,2)
    chain_slow=0.
    run_type="story"
    pilot=dock.hull
    if dock.coral:dock.cycle.roll(dock.coral.today())
    studio.reset(self)
    d.hull=Dock.MODEL[pilot]
    d.rank.fill(0)
    d.rank[d.hull]=dock.tiers[pilot] if dock.coral else 1
    super.home()
    # Clear the dock even when the largest flagship swings stern-first.
    player.p+=Vector2(.98,1.42)
    player.fore_archers=pilot==14
    player.armament=Vector2i(Dock.pairs(pilot,dock.tiers[pilot] if dock.coral else 1),Dock.ARCHERS[pilot])
    player.dir=-.37
    ui.sheet=""
    if returning:
        if sea_test.sheet=="gear":
            ui.select_item("slot"+str(sea_test.slot))
            ui.candidate=sea_test.gun
            ui.preview_barrel=sea_test.barrel
            ui.preview_priority=sea_test.priority
        else:
            ui.sheet="fleet"
            studio.change(self,sea_test.hull)
            studio.preview_tier=sea_test.tier
        sea_test.clear()
    visuals(0.)

# Every sea has its own fleet: two small hulls and one large.
const FACTION=[["corsair_1","wood_2","corsair_3"],["decoy_2","saw_2","rhino_3"],["thunder_2","storm_2","thunder_4"],["eagle_2","tide_2","iron_3"],
    ["fire_2","demon_1","fire_4"],["ghost_1","ghost_2","ghost_4"],["fish_3","twins_2","tide_4"],["demon_3","hive_2","emperor_4"],["storm_2","eagle_2","tide_4"],["iron_2","tide_2","emperor_4"],["corsair_2","wood_2","fort_4"],["eagle_2","fish_2","storm_4"]]
func hull_of(e):
    if e.has("hull"):return e.hull
    if e.has("foe"):return foes.KIND[e.foe].hull
    if e.boss:return {0:"corsair_5",12:"model_5"}.get(int(e.get("zone",r.zone)),"ghost_5")
    if e.has("merchant"):return "wood_3"
    if e.role==8 or e.has("bullion"):return "emperor_2"
    return FACTION[r.zone][2 if e.role==4 else (0 if e.role in [0,3,6] else 1)]

func enlist(e):
    var view=views[e.id]
    view.enlisted=true
    e.faction="tier_"+hull_of(e)
    var node=view.node
    # Low and Medium leave out fittings too small to see on other ships.
    node.mesh=models.make_mesh(("lod_" if not ui.desktop and tiers.level<2 and not e.boss and not e.has("foe") and ResourceLoader.exists("res://art/lod_"+e.faction+".res") else "")+e.faction)
    preload("res://fury/trade_kits.gd").fit(self,e,node)
    models.throw_shade(node,e.faction)
    node.material_override.set_shader_parameter("rig_mask",7)
    node.material_override.set_shader_parameter("foe",1. if e.faction!="tier_model_5" else .15)
    node.material_override.set_shader_parameter("livery",Vector4(1.,1.,1.,99.))
    view.mirror.material_override.set_shader_parameter("atlas",load("res://art/mirror_%s.png"%(e.faction if not e.has("foe") and hull_of(e)!="model_5" else "tier_"+(foes.KIND[e.foe].like if e.has("foe") else "fort_5"))))
    var spare=[models.make_mesh("rank3"),models.make_mesh("blue_deck0"),models.make_mesh("craft_trim")]
    for child in node.get_children():
        if child is MeshInstance3D and child.mesh in spare:child.hide()

# Two staged moments. They move the camera and the picture, never the fight.
var framing=preload("res://fury/framing.gd").new()
var ending=0.
var met_boss=-1
var boss_age=99.
func direct(dt):
    if mode in ["home","result"]:
        met_boss=-1
        boss_age=99.
    if mode!="result":
        if ending>0.:
            for land in lands:
                if is_instance_valid(land) and land is Node3D:land.visible=true
        ending=0.
    if mode=="play" and r.get("start",false):
        boss_age+=dt
        for e in enemies:
            if e.boss and e.hp>0 and e.id!=met_boss:
                met_boss=e.id
                boss_age=0.
                if not test and not ui.calm():chain_slow=1.5
            if e.boss and e.id==met_boss and boss_age<2.6:
                var pull=smoothstep(0.,.5,boss_age)*(1.-smoothstep(1.7,2.6,boss_age))
                var gap=(e.p-player.p).limit_length(13.)
                cam.position+=to3(gap*.55*pull)
                cam.size*=1.-.10*pull
        if r.has("fall") and bastions!=siege:
            # Stay with the king while the sea takes him.
            var age=r.time-r.fall.born
            var pull=smoothstep(0.,.5,age)*(1.-smoothstep(r.fall.until-r.fall.born-.5,r.fall.until-r.fall.born,age))
            # The last fall of all is the whole picture, however far away the ship has run.
            var all=r.fall.zone in [11,13,15]
            cam.position+=to3((r.fall.p-player.p).limit_length(26. if all else 11.)*(.84 if all else .62)*pull)
            cam.size*=1.-.16*pull
    framing.hold(self,dt)
    if bastions==siege:siege.lens(self)
    if r.has("armada"):armada.lens(self)
    if mode!="result" or finale>0. or not views.has(player.id):return
    if ending<=0.:r.loot.clear()
    ending+=dt
    # Nothing may stand between the camera and the ship.
    for land in lands:
        if is_instance_valid(land) and land is Node3D:
            var away=Vector2(land.global_position.x,land.global_position.z)-player.p
            land.visible=away.y<-7. or away.y>26. or absf(away.x)>17.
    if r.won:
        # The last smoke clears and the sun comes up over the winner.
        if not r.get("cleared_sea",false):
            r.cleared_sea=true
            enemies.clear()
            tides.clear()
        player.hp=player.max
        player.smolder=0.
        player.burn=0.
        var dawn=smoothstep(.2,2.2,ending)
        for mat in [models.paint,models.ocean]+models.daylight.values()+[views[player.id].node.material_override]:
            mat.set_shader_parameter("night",tides.night*(1.-dawn))
            mat.set_shader_parameter("amber",lerpf(tides.amber,.45,dawn))
    var node=views[player.id].node
    var k=smoothstep(0.,1.5,ending)
    cam.rotation_degrees.x=lerpf(-PITCH,-27.,k)
    # After a siege the picture is wider: the ruin burns behind the ship.
    cam.size=lerpf(cam.size,15.5*player.size/maxf(.55,ui.bounds.x/ui.bounds.y)*.5625*(1.45 if bastions==siege and r.won else 1.),k)
    var aim=to3(player.p,1.9*player.size)
    var height=lerpf(0.,cam.size*(.5-.36),k)
    cam.position=lerp(cam.position,aim+cam.basis.z*48.-cam.basis.y*height,k)
    node.visible=true
    var turn=lerpf(0.,wrapf(-.5-node.rotation.y,-PI,PI),k)
    node.rotation.y+=turn+.10*sin(ending*.35)*k
    if r.won:node.rotation.x+=.03*sin(ending*1.7)
    elif not r.has("late"):
        # Down by the head, a list to port, then under. The masts stay above water.
        var sink=smoothstep(.4,7.,ending)
        node.rotation.z+=-.34*sink
        node.rotation.x+=.42*sink
        node.position.y-=1.15*player.size*sink
        views[player.id].wake.hide()

# The name of a salvo stays for a second and a half. Whatever else is said meanwhile waits its turn.
var title_until=-1.
var waiting=""
func hold_title():title_until=clock+1.5
func say(msg):
    if clock<title_until and title_until-clock<=1.5 and msg!=notice:
        waiting=msg
        return
    waiting=""
    super.say(msg)

func visuals(dt):
    if waiting and clock>=title_until:say(waiting)
    kings.jar.roll(self,dt)
    kings.map.page(self,dt)
    if mode=="home":studio.pose(self,dt)
    super.visuals(dt)
    if views.has(player.id):studio.paint(self,views[player.id].node)
    if mode=="play" and r.has("fury"):
        for e in enemies:
            if views.has(e.id) and not views[e.id].has("enlisted") and not e.model.begins_with("beast"):enlist(e)
    kings.draw(self)
    tidings.draw(self)
    foes.draw(self)
    craft.draw(self)
    arms.draw(self)
    if bastions==siege:siege.draw(self)
    sides.draw(self)
    if r.has("armada"):armada.draw(self)
    soundings()
    direct(dt)
    feel.draw(self)
    if mode=="play":
        feel.pose(self)
        feel.camera(self,dt)
        for box in r.loot:
            if box.has("coin") and box.p.distance_to(player.p)<25.:visual_extra("coin"+str(box.p),"cargo",box.p,.62,.10+.09*sin(clock*2.+box.p.y),clock*.8)
    if mode=="play" and r.has("fury") and buff("aloft") and views.has(player.id):
        var lift=clampf((r.timer.aloft-r.time)/2.6,0.,1.)
        views[player.id].node.position.y+=1.26*sin(PI*lift)
        views[player.id].wake.hide()
    if mode=="play" and dock.coral:
        for enemy in enemies:
            if enemy.get("ambush_until",0.)>r.time and views.has(enemy.id):
                var dist=enemy.p.distance_to(player.p)
                views[enemy.id].node.position.y-=3.5*smoothstep(8.,14.,dist)*smoothstep(0.,.85,enemy.ambush_until-r.time)
        for crate in r.loot:
            if not crate.has("rescue") or crate.p.distance_to(player.p)>25.:continue
            var key="rescue"+str(crate.dropped)
            visual_extra(key,"wreck_scarlet_0",crate.p,.66,.05+.07*sin(clock*2.),-.72)
            extras[key].rotation.x=.42
            visual_extra(key+"mast","wreck_scarlet_fore",crate.p+Vector2(.58,.23),.46,.13,.8)
            extras[key+"mast"].rotation.x=1.21
    if mode=="home":
        studio.frame(self,dt)
    artillery.pyre.finish(self)

func duration(_n,_quick):
    if siege.is_kind(run_type):return siege.TIME
    return 240. if boss_trip else 180.

# A dry run uses the combat simulation with a temporary loadout. No changes
# to doctrine, ownership, economy, session log or campaign completion.
func try_at_sea():
    if mode!="home" or not dock.coral or ui.sheet not in ["fleet","gear"]:return
    var id=studio.display if ui.sheet=="fleet" else dock.hull
    sea_test={"hull":id,"tier":studio.preview_tier if ui.sheet=="fleet" else 0,"sheet":ui.sheet,"slot":ui.focus_slot,"index":studio.aim,
        "gun":ui.candidate,"barrel":ui.preview_barrel,"priority":ui.preview_priority}
    sail(false,3,"demo")

func sail(challenge,level_index=-1,kind="story"):
    stop_index=-1
    pilot=dock.hull
    var quarry=[]
    var saved_seed=map_seed
    var day=0
    if dock.coral:
        day=dock.coral.today()
        dock.cycle.roll(day)
        stop_index=dock.coral.selected if level_index<0 else level_index
        if kind=="demo":
            if sea_test.is_empty():return
            pilot=sea_test.hull
            stop_index=3
        elif kind=="day":
            map_seed=day*103
            battery.dispersion.seed=map_seed
            # The daily trial keeps to the first eight seas, or every day to come would change.
            stop_index=(day%8)*10+day%9
            # The ships on loan stay the first twenty, for the same reason. The rest are only sold.
            pilot=day%20
        elif kind.begins_with("order"):
            var order=kind.to_int()
            if dock.coral.cleared<Coral.GATE or order<0 or order>4 or not dock.cycle.allowed(order):return
            stop_index=dock.cycle.level(order)
        elif kind=="deep":
            if dock.coral.cleared<Coral.GATE:return
            stop_index=78
        elif kind in ["elite","night"]:
            # The harder tiers open sea by sea: fury/coral.gd.
            if not dock.coral.can_sail(Coral.grade_of(kind),stop_index):return
        elif siege.is_kind(kind):
            if not siege.open(dock.coral,clampi(kind.to_int(),0,2)):return
            stop_index=siege.SEAS[clampi(kind.to_int(),0,2)]*10+5
        elif armada.is_kind(kind):
            if not armada.open(dock.coral,clampi(kind.to_int(),0,2)):return
            stop_index=armada.SEAS[clampi(kind.to_int(),0,2)]*10+5
        elif chase.is_kind(kind):
            if not chase.open(dock.coral,chase.size_of(kind)):return
            quarry=chase.order(dock.coral,chase.size_of(kind),dock.cycle.week)
            stop_index=Coral.lair(quarry[0])
        elif stop_index>mini(Coral.STAGES-1,dock.coral.cleared):return
        challenge=Coral.is_boss(stop_index)
    run_type=kind
    if dock.coral and kind in Coral.GRADE_RUN:
        ui.grade=Coral.grade_of(kind)
        ui.grade_stop=stop_index if ui.grade else -1
    d.hull=Dock.MODEL[pilot]
    var tier=1 if not dock.coral else (1+int(stop_index/20) if kind=="day" else dock.tiers[pilot])
    if kind=="demo" and sea_test.tier:tier=sea_test.tier
    d.rank.fill(0)
    d.rank[d.hull]=tier
    if kind!="demo":dock.journal.begin(self)
    cam.rotation_degrees.x=-PITCH
    boss_trip=challenge
    if bastions==siege:siege.clear_out(self)
    bastions=siege if siege.is_kind(kind) else coast
    sides.rest()
    armada.clear_out(self)
    start(0)
    map_seed=saved_seed
    r.merge({"fury":true,"stop":stop_index,"gifts":[],"treasures":0,"broken":0,"chains_won":0,"kit":dock.kits[dock.hull].duplicate(),"boost":[0,0],"cool":[0.,0.],
        "boxes":0,"grazes":0,"chain":0,"last_graze":-10.,"burst":0,"stage":1,
        "fork":[],"skipped":[],"rough":false,"chosen":[],"blue":Dock.GUN.map(func(_x):return 0),"unique_at":3.,
        "prize_at":32.,"phase_span":80. if boss_trip else 90.,"next_wave":5.,"mine_at":6.})
    r.merge({"mate":dock.captain if dock.coral and kind not in ["day","demo"] else -1,"kind":kind,"day":day,"floor":1,"curses":0,"tier":tier,"units":dock.guns_for(pilot,tier),"sockets":Dock.sockets(pilot,tier),
        "slots":dock.extra[pilot].duplicate() if dock.coral else [0,0,0,0,0,0,0,-1],
        "tune":dock.tuning[pilot].duplicate() if dock.coral else [0,0,0,0,0,0,0,0,0,0,0,0],
        "grades":dock.grade.duplicate(),"arrow":dock.arrow,"bow":dock.bow,"arrow_grade":dock.arrow_grade,"forks":dock.fork.duplicate(),
        "wings":[],"ready":{},"wave_index":0,"allies":0})
    if kind=="day":
        r.kit=[day%4,(day+1)%4,day%15]
        r.slots=[0,0,0,0,0,0,0,-1]
        r.units=[]
        for i in Dock.pairs(pilot,tier)*2:r.units.append(r.kit[i%2])
        r.grades.fill(mini(3,1+int(r.zone/3)))
        r.tune.fill(0)
        r.forks.fill(0)
        r.arrow=0
        r.bow=0
        r.arrow_grade=1
        dock.journal.opening=[Dock.GUN[r.kit[0]],Dock.GUN[r.kit[1]],Dock.UNIQUE[r.kit[2]]]
    if kind=="demo":
        r.limit=60.
        r.kit=dock.kits[pilot].duplicate()
        if not dock.owned(pilot):
            r.kit=[0,1,-1]
            for i in r.units.size():r.units[i]=r.kit[i%2]
            r.grades.fill(0)
            r.arrow=0
            r.bow=0
            r.arrow_grade=0
        elif sea_test.sheet=="gear":
            var i=sea_test.index
            r.units[i]=sea_test.gun
            if i<2:r.kit[i]=sea_test.gun
            r.tune[2*i]=sea_test.barrel
            r.tune[2*i+1]=sea_test.priority
    r.uniques=[r.kit[2]]
    if "U" in r.sockets and r.slots[7]>=0 and r.slots[7]!=r.kit[2]:r.uniques.append(r.slots[7])
    r.cool.resize(r.units.size())
    r.cool.fill(0.)
    r.period=r.cool.duplicate()
    r.boost.resize(r.units.size())
    r.boost.fill(0)
    if dock.coral:
        r.prize_at=INF if kind=="demo" else 23.
        r.next_wave=8. if stop_index<2 else 5.
    r.charge=0.
    r.stats.fill(0)
    # The captain at the helm sails with the player's own ship, never with a borrowed one.
    var mate=dock.captain if dock.coral and kind not in ["day","demo"] else -1
    r.stats[3]=dock.speed_bonus(pilot,tier)+(6 if mate==4 else 0)
    dock.cycle.prepare(self)
    r.awake=0 if kind=="day" else dock.cycle.awoken
    for id in r.uniques:
        if id>=0 and r.awake & (1<<id):
            grant("blessing",999999.)
            break
    r.loot.clear()
    player.dir=-PI*.5
    player.fore_archers=pilot==14
    player.armament=Vector2i(Dock.pairs(pilot,tier),Dock.ARCHERS[pilot])
    player.turn_rate=1.42+.045*Dock.SPEED[pilot]
    player.size=Dock.hull_scale(pilot,tier)
    player.keel=Dock.DECK[pilot]/6.3
    player.beam=studio.Hulls.BEAM[pilot]
    # Levels: the enemy's comes from the stage, yours from the ship. Borrowed ships sail at the stage's level.
    if dock.coral and stop_index>=0:
        r.level_foe=80 if kind=="deep" else mini(150,stop_index+1+(15 if kind.begins_with("order") else Coral.GRADE_LEVEL[Coral.grade_of(kind)]))
        r.level_me=r.level_foe if kind in ["day","demo"] else dock.levels[pilot]
        player.max=roundi(Dock.life_at(pilot,r.level_me)*(1.1 if mate==0 else 1.))
    else:player.max=roundi((300+60*Dock.LIFE[pilot])*(1.+.65*(tier-1)))
    player.hp=player.max
    if kind=="deep":
        r.limit=INF
        r.prize_at=INF
    if siege.is_kind(kind):siege.begin(self)
    if chase.is_kind(kind):
        r.cycle=dock.cycle.week
        chase.begin(self,quarry)
    if siege.is_kind(kind) or chase.is_kind(kind):r.level_me=dock.levels[pilot]
    if armada.is_kind(kind):armada.begin(self)
    if pilot==4:
        for i in 2:rules.launch(self,"wing",player.p+Vector2(3. if i else -3.,0.),INF)
    zoom=clampf(sea_aspect()*12./11.,.44,.96)
    ui.sheet=""
    feel.due.clear()
    visuals(0.)
    if not test:prime_mobile()

func king_id():return Coral.king_of(stop_index) if stop_index>=0 and int(r.zone)==int(stop_index/10) else int(r.zone)

func spared(e):return kings.sky.spared(self,e) or kings.jar.spared(self,e) or kings.map.spared(self,e)

func chart():
    if stop_index>=0:
        var route_data=Coral.ROUTES[stop_index]
        r.n=stop_index
        r.zone=int(stop_index/10)
        r.layout=str(route_data[1])
        r.turn=route_data[2]
        r.scale=1.
    LIMIT=SPAN
    super.chart()
    r.sites.clear()
    open_waters()

# Endless water with few islands. You leave a harbour and soon there is only sea.
# Islands left far astern are set down again beyond the horizon ahead.
const SPAN=99999.
const RING=64.
const GAP=[15.,11.5,20.,17.,16.,15.,17.,22.,17.,18.,16.,16.5]
const COUNT=[8,11,5,7,8,9,7,5,7,6,8,8]
const REACH={"port":6.35,"village":5.9,"lagoon":5.1,"arch":3.25,"palm":2.45}
const KINDS=["palm","arch","village","palm","lagoon","palm","arch","palm","village","palm","lagoon"]
var landfall=RandomNumberGenerator.new()
func open_waters():
    if siege.is_kind(run_type):
        siege.shores(self)
        outer_start=0
        return
    if armada.is_kind(run_type):
        armada.shores(self)
        outer_start=0
        return
    landfall.seed=5171+maxi(0,stop_index)*977+int(r.zone)*31+int(r.n)
    islands.clear()
    # The harbour you sail from, just over the quarter.
    islands.append([-9.6,9.4,REACH.port,"port"])
    for i in 200:
        if islands.size()>=COUNT[r.zone]:break
        var kind=KINDS[(islands.size()-1+int(r.zone)*2)%KINDS.size()]
        var at=Vector2.from_angle(landfall.randf()*TAU)*landfall.randf_range(REACH[kind]+17.,RING-4.)
        if clear_water(at,REACH[kind],-1):islands.append([at.x,at.y,REACH[kind],kind])
    outer_start=0

func clear_water(at,reach,skip):
    for i in islands.size():
        if i==skip:continue
        if at.distance_to(Vector2(islands[i][0],islands[i][1]))<reach+islands[i][2]+GAP[r.zone]:return false
    return true

# The bay of a siege has an end, and nobody sails round behind the walls.
func constrain(p:Vector2,room:float):
    p=super.constrain(p,room)
    return siege.hold(self,p,room) if bastions==siege else p

func approach_point(p,scale_factor):
    return siege.way_in(self,p) if bastions==siege else super.approach_point(p,scale_factor)

func collision_time(ship,from,step,incoming=false):
    return siege.collision(ship,from,step) if ship.has("fort") else super.collision_time(ship,from,step,incoming)

func roll_horizon():
    if bastions==siege or sides.on:return
    for i in islands.size():
        var land=islands[i]
        if Vector2(land[0],land[1]).distance_to(player.p)<RING+land[2]:continue
        var course=player.v.angle() if player.v.length()>.4 else player.dir
        for k in 6:
            var at=player.p+Vector2.from_angle(course+landfall.randf_range(-1.5,1.5))*landfall.randf_range(46.,RING-2.)
            if not clear_water(at,land[2],i):continue
            land[0]=at.x
            land[1]=at.y
            break

# Pictures follow the chart. Reefs and lamps travel with their island.
var moored=[]
func moor():
    if moored.size()!=lands.size() or lands.is_empty() or moored[0].node!=lands[0]:
        moored.clear()
        var reefs=coast_props.duplicate()
        for i in lands.size():
            var own=[]
            var at=Vector2(islands[i][0],islands[i][1])
            for reef in reefs:
                if absf(Vector2(reef.position.x,reef.position.z).distance_to(at)-islands[i][2])<.6:own.append(reef)
            var lamps=[]
            for lamp in tides.lamps:
                if lamp[0].distance_to(at)<2.:lamps.append(lamp)
            moored.append({"node":lands[i],"at":at,"reefs":own,"lamps":lamps})
    for i in moored.size():
        var now=Vector2(islands[i][0],islands[i][1])
        var step=now-moored[i].at
        if step==Vector2.ZERO:continue
        for node in [moored[i].node]+moored[i].reefs:node.position+=to3(step)
        for lamp in moored[i].lamps:lamp[0]+=step
        moored[i].at=now

var water_plane=null
func soundings():
    # The shader needs only the islands that can touch the screen.
    models.ocean.set_shader_parameter("open_sea",mode!="home")
    if not is_instance_valid(water_plane):
        for child in get_children():
            if child is MeshInstance3D and child.material_override==models.ocean:water_plane=child
    # The sheet of water keeps up with the ship. Its pattern is fixed to the world.
    if water_plane:
        var under=Vector2.ZERO if mode=="home" else player.p.snappedf(8.)
        water_plane.position.x=under.x
        water_plane.position.z=under.y
        artillery.follow(under)
    if mode!="home":
        for trader in sea_detail.cargo:
            if trader.origin.distance_to(player.p)>58.:trader.origin=player.p+Vector2.from_angle(player.dir+landfall.randf_range(-1.2,1.2))*44.
    if mode=="home":return
    moor()
    models.ocean.set_shader_parameter("chart_limit",0.)
    var close=islands.duplicate()
    close.sort_custom(func(a,b):return player.p.distance_squared_to(Vector2(a[0],a[1]))<player.p.distance_squared_to(Vector2(b[0],b[1])))
    var list=PackedVector3Array()
    for i in 16:list.append(Vector3(close[i][0],close[i][1],close[i][2]) if i<close.size() else Vector3(900,900,0))
    models.ocean.set_shader_parameter("outer",list)
    models.ocean.set_shader_parameter("near_count",6)

func action(id):
    if primer.active:return
    if id!="back":return
    if ui.sheet!="":
        ui.sheet=ui.parent_sheet()
        ui.queue_redraw()
    elif mode=="result":home()
    elif mode=="play":phase("pause")
    elif mode=="pause":phase("play")

func phase(id):
    dock.journal.previous=0
    var change_detail=(mode=="home")!=(id=="home")
    super.phase(id)
    if change_detail:mobile_detail()
    if id=="result":finale=0.
    ui.reset_touch()

func spawn(role,p,boss=false):
    var e=super.spawn(role,p,boss)
    e.max=650 if boss else (61 if role==8 else (20 if role==1 else 27))
    e.hp=e.max
    e.manifest=rng.randi_range(0,3)
    if stop_index>=0:
        e.manifest=Coral.ROUTES[stop_index][4] if rng.randf()<.74 else rng.randi_range(0,mini(3,r.zone+1))
        if stop_index==0:e.manifest=0
        var multiplier=pow(1.35,rank_foe())
        e.level=level_foe()
        if boss:
            if run_type=="order3":multiplier*=1.44
            # A king has one hull. The three marks only tell the old code that he fights by acts.
            e.parts=[1.,1.,1.]
            # The two rulers that are ships carry half as much hull again as they did.
            e.max=roundi([975,780,890,760,650,915,600,650,680,600,660,700,760,610,680,660][king_id()]*multiplier)
        else:
            if role==4:e.max=42
            elif role!=8:e.max=roundi(e.max*(.8+.052*(stop_index%10)+(.26 if stop_index in range(3,10) else 0.)))
            e.max=roundi(e.max*multiplier*(1.2 if r.zone==3 else 1.)*(1.18 if stop_index>9 else 1.))
        if r.get("kind","")=="deep":e.max=roundi(e.max*(1.+r.curses*.18))
        e.hp=e.max
    return e

func drop(_p,_id):
    # Legacy XP and card rewards are replaced by one durable crate per wreck.
    pass

func secret(_id):
    pass

func record_sink(foe,element):
    var before=r.convoys
    if foe.boss and r.kind!="deep" and not r.has("fall"):kings.begin_fall(self,foe)
    if r.kind!="demo":dock.goals.sunk(self,foe)
    super.record_sink(foe,element)
    if foe.has("flagship") and r.has("armada"):r.armada.grave=foe.p
    if pilot==16:
        r.roar=r.get("roar",0)+1
        if r.roar%5==0:
            grant("freeze",1.4)
            say("Long hống")
    if foe.has("foe"):foes.fell(self,foe)
    if foe.get("gilded",-1.)>=r.time:
        for i in 4:tidings.coin(self,foe.p+Vector2.from_angle(i*TAU/4.+foe.dir)*1.5)
        effect(foe.p,"heal","Mưa vàng")
    if r.convoys-before>=5:
        chain_slow=.56
        r.chains_won+=1
        r.gold+=60
        say("Nổ liên hoàn  ·  +60 vàng")
    if 12 in r.uniques and not foe.boss and r.boats.size()<7:
        rules.launch(self,"ghost",foe.p,10.)
        worn("wisp",foe.p,.4)
    if not r.has("first_sink"):r.first_sink=r.time
    var treasure=foe.get("bullion",0.)>r.time
    if treasure:r.treasures+=1
    var plans=6 if treasure else (5 if foe.has("merchant") else 1)
    if foe.get("boarded",false):plans*=2
    r.loot.append({"id":7,"p":constrain(foe.p,1.45),"count":1,"dropped":r.time,
        "gun":foe.manifest,"plans":plans*(2 if r.rough else 1),"elite":foe.role==8 and not foe.boss,"hold":0.})
    if foe.model.begins_with("beast"):r.loot.back().sea=true
    if 8 in r.uniques and foe.p.distance_to(player.p)<3. and player.v.length()>4.:
        r.loot.back().p=player.p
        r.loot.back().elite=false
        worn("bite",foe.p,.3)
    if foe.get("boarded",false):
        r.loot.back().p=player.p
        r.loot.back().elite=false
    if foe.boss:
        r.gold+=50
        r.blue[foe.manifest]+=4

func salvage(dt):
    for box in r.loot.duplicate():
        var dist=player.p.distance_to(box.p)
        if box.has("coin"):
            if dist<2.1:
                r.gold+=4+r.zone
                effect(box.p,"heal","+%d vàng"%(4+r.zone))
                powder.at(self,"coin",box.p,0.,1.35-.07*r.loot.filter(func(x):return x.has("coin")).size())
            elif r.time<box.coin:continue
            r.loot.erase(box)
            continue
        if dist>2.2:
            box.hold=0.
            continue
        if box.elite:
            box.hold+=dt
            if box.hold<1.:continue
        elif dist>1.75:continue
        r.loot.erase(box)
        var slot=0 if (box.p-player.p).rotated(-player.dir).y<0 else 1
        var cap=4 if 14 in r.uniques else 3
        for j in range(slot,r.units.size(),2):
            if r.boost[j]<r.boost[slot]:slot=j
        if r.boost[slot]>=cap:slot=r.boost.find(r.boost.min())
        if box.elite:
            r.units[slot]=box.gun
            if slot<2:r.kit[slot]=box.gun
            r.cool[slot]=minf(r.cool[slot],Dock.RELOAD[box.gun])
        var old=r.boost[slot]
        r.boost[slot]=mini(cap,old+(2 if pilot==0 and r.boxes==0 else 1))
        if 14 in r.uniques and r.boost[slot]==4 and old<4:worn("scale",player.p,1.)
        if not r.boxes:r.first_pickup=r.time
        r.boxes+=1
        if box.has("rescue"):dock.goals.see("sea_ev0")
        if box.has("cache"):dock.goals.see("sea_ev3")
        r.gold+=10 if r.rough else 6
        var drawn=Coral.plan(r.stop,box.gun)
        r.blue[drawn]+=box.plans
        var side="Trái" if slot%2==0 else "Phải"
        var reward_text="%s · %s +%d"%[side,Dock.GUN[r.units[slot]],r.boost[slot]]
        if r.kind!="demo":reward_text+="  /  %d bản vẽ %s"%[box.plans,Dock.GUN[drawn]]
        say(reward_text)
        grant("slot"+str(slot),1.35)
        if r.get("weather",-1)==2:r.gold+=15
        if buff("blessing"):grant("shield",.7)
        if r.kind!="night":heal(roundi((.4 if r.contract==0 else 1.)*(65 if box.has("rescue") else (3 if dock.coral else 11))*pow(1.23,rank_me())))
        powder.at(self,"crate",player.p)

func gain_charge(amount,source=""):
    if source not in ["loop","graze"]:return
    if source=="graze":
        r.grazes+=1
        sail_skill(true)
        r.burst=Dock.ARCHERS[pilot]
        if pilot==4:grant("wing_burst",.24)
        if pilot==12:grant("rapid",2.6)
        r.chain=r.chain+1 if r.time-r.last_graze<=6. else 1
        r.last_graze=r.time
        if pilot==1 and r.chain>=3:
            grant("aloft",2.6)
            grant("dodge",2.6)
            grant("dash",2.6)
            r.chain=0
            say("Lướt gió")
    else:
        signal_wave(player.p,4.5,"9ffff4")
    super.gain_charge(amount*(1.5 if pilot==15 else 1.),source)

# Every hull answers the salvo button in its own way, once the shells are on their way.
func unleash(point=null):
    if not super.unleash(point):return false
    rules.signature(self)
    if r.has("armada"):armada.signal_guns(self)
    return true

func salvo_landed(impact):
    if pilot==10 and r.barrage.size()%3==0:area(impact,5.,36.,0)
    if pilot==21:
        # Golden rain: what these shells sink, now or within a breath, pays extra.
        for e in enemies:
            if e.hp>0 and e.p.distance_to(impact)<=2.8:e.gilded=r.time+1.5

# The sails work by themselves: the dodge slips the rest of a volley after a hit, full sail answers a near miss.
func sail_skill(full):
    if mode!="play" or not r.start or not "S" in r.sockets or buff("sail_cd") or (r.slots[6]>0)!=full:return
    grant("sail_cd",6.)
    if full:
        grant("dash",2.3)
        say("Căng gió")
        return
    grant("dodge",1.2)
    grant("dash",1.2)
    say("Lướt né")

# Ten levels are worth what one sea used to be. A ship at the enemy's level fights as it did before levels.
func level_foe():
    return mini(150,r.level_foe+(2*(r.floor-1) if r.kind=="deep" else 0)) if r.has("level_foe") else 0

func rank_me():
    return (r.level_me-5.)/10. if r.has("level_me") else float(r.get("zone",0))

func rank_foe():
    # No ship goes past level 80: on the Nightmare of the last seas the climb beyond level 110 is nearly flat.
    if r.get("kind","")=="night" and r.get("zone",0)>=9:return (minf(level_foe(),110.)+.1*maxf(0.,level_foe()-110.)-5.)/10.
    # The same on the lower two tiers from the eleventh sea on: past the last stage of the tenth the numbers climb on, the blows much less.
    if r.has("level_foe") and r.get("zone",0)>=10 and r.get("kind","") in ["story","elite"]:
        var top=115. if r.kind=="elite" else 100.
        return (minf(level_foe(),top)+.4*maxf(0.,level_foe()-top)-5.)/10.
    return (level_foe()-5.)/10. if r.has("level_foe") else float(r.get("zone",0))

func strength():
    # The old hull collision, closed loop and salvo use the larger 5.2 damage scale.
    return .13*pow(1.23,rank_me())

func guns(dt):
    for i in r.units.size():
        r.cool[i]=maxf(0.,r.cool[i]-dt*((2. if player.hp<player.max*.4 else 1.48) if buff("rapid") else 1.))
        if r.cool[i]>0.:continue
        var gun=r.units[i]
        var side=-1. if i%2==0 else 1.
        var barrel=r.tune[2*i]
        var prefer=r.tune[2*i+1]
        var target=null
        var reach=Dock.REACH[gun]*[1.,1.22,.8][barrel]
        var best=INF
        var score=INF
        for e in enemies:
            var gap=e.p-player.p
            if e.hp<=0 or e.has("yielded") or gap.length()>reach or gap.length()<Dock.NEAR[gun]:continue
            if gap.normalized().rotated(-player.dir).y*side<.56:continue
            var priority=gap.length()
            if prefer==1:priority=e.hp
            if prefer==2 and e.boss:priority-=100.
            if priority>=score:continue
            score=priority
            best=gap.length()
            target=e
        if not target:continue
        # A rolling broadside: the guns of one side speak one after another, bow to stern.
        var bank="rolled"+str(i%2)
        if r.time-r.get(bank,-9.)<.07:continue
        r[bank]=r.time
        if gun!=1:feel.shake=maxf(feel.shake,.09 if gun==3 else .05)
        var orange=r.grades[gun]==3
        r.cool[i]=Dock.RELOAD[gun]*[1.,1.17,.78][barrel]*(.78 if orange and r.forks[gun] else 1.)
        r.period[i]=r.cool[i]
        var power=Dock.POWER[gun]*Dock.MULT[r.grades[gun]]*(1.+r.boost[i]*.32)*(1.25 if orange and not r.forks[gun] else 1.)
        var slot=battery.ORDER[int(i/2)]
        var port_xy=battery.deck(slot,side)
        var muzzle=player.p+port_xy.rotated(player.dir)*player.size
        player.kick_x=port_xy.x
        player["port_"+str(slot)+"_"+str(int(side))]=r.time
        var speed=Dock.PACE[gun]
        var offset=battery.aim_offset(muzzle,target,rng.randf_range(-.55,.55))
        var aim=lead(muzzle,target,speed,offset)
        var length=maxf(1.,muzzle.distance_to(target.p+target.v*best/speed))
        var miss=smoothstep(9.,18.,best)*rng.randf_range(-.065,.065)
        if gun>3:
            arms.loose(self,gun,power,muzzle,target,aim.rotated(miss),length,r.grades[gun])
            continue
        for j in (5 if gun==2 else 1):
            var axis=aim.rotated((j-2)*.123 if gun==2 else miss)
            fire(player.p,axis,true,power,-1,speed,null,muzzle)
            var shot=shots[-1]
            if j>0:effects.pop_back()
            else:
                effects[-1].weight=[1.,.48,.93,1.32][gun]
                effects[-1].h=.94*player.size
            shot.heavy=gun!=1
            shot.gun=gun
            if gun==3:
                shot.mortar=maxf(1.15,length/speed)
                shot.life=shot.mortar
                shot.end_at=muzzle+axis*length
                shot.v=axis*length/shot.life
                shot.merge({"h0":.92,"h1":.0,"lift":3.45,"arc_length":length,"high_arc":true,"slope":1.})
            elif target.has("fort"):battery.trajectory(self,shot,.85,siege.height(target),siege.carry(target,muzzle,axis))
            else:battery.trajectory(self,shot,.85,target.size*.68,length)
    var quarry=near(player.p,14.)
    if r.burst and quarry and not buff("flurry"):
        r.burst=0
        grant("flurry",.3)
        r.remaining_bows=0
        r.bow_cd=0.
    archery.volley(self,player,near(player.p,archery.REACH[r.bow]) if r.get("bow",0) else quarry,dt)
    rules.abilities(self,dt,quarry)
    for mine in r.mines.duplicate():
        if near(mine[0],2.) or r.time>=mine[1]:
            area(mine[0],3.,mine[2])
            if mine.size()>3:
                for j in 5:
                    var pos=constrain(mine[0]+Vector2.from_angle(j*TAU/5.)*3.2,.5)
                    r.mines.append([pos,r.time+6.,11.])
            r.mines.erase(mine)


func fork_position(side):
    # Prefer a gate at the bow, rotate both alternatives into free water at coastlines.
    var best=player.p
    var score=-INF
    for i in 24:
        var delta=Vector2.from_angle(i*TAU/24.)*8.
        var point=constrain(player.p+delta,2.)
        var gap=point-player.p
        if gap.length()<4. or constrain(point,2.).distance_to(point)>.1:continue
        var rank=gap.dot(Vector2(side,-.6))-point.distance_to(player.p+delta)
        for step in [0.25,0.5,0.75]:
            var sample=player.p.lerp(point,step)
            if constrain(sample,1.5).distance_to(sample)>.1:rank-=10.
        if r.fork:rank+=minf(9.,point.distance_to(r.fork[0]))*2.
        if rank>score:
            score=rank
            best=point
    return best

func choose_passage():
    var end=r.stage*r.phase_span
    if end>=r.limit:return
    if r.chosen.size()<r.stage and r.time>=end-18.:
        if not r.fork:
            r.fork.append(fork_position(-1.))
            r.fork.append(fork_position(1.))
            say("Lái qua cờ để chọn luồng kế tiếp")
        for i in 2:
            if player.p.distance_to(r.fork[i])<2.65 or r.time>=end:
                if r.time>=end:r.skipped.append(r.chosen.size())
                r.chosen.append(i)
                r.fork.clear()
                say("Đã chọn luồng dữ" if i else "Đã chọn luồng êm")
                break
    if r.time>=end:
        r.rough=r.chosen.back()==1
        r.stage+=1
        r.prize_at=end+26.
        if r.rough:deploy(8,offshore())
        say("Chặng %d  ·  %s"%[r.stage,"Luồng dữ   ×2 bản vẽ" if r.rough else "Luồng êm"])

func schedule():
    if bastions==siege:
        siege.tick(self,step_now)
        return
    if r.has("rulers"):
        chase.schedule(self)
        return
    if r.has("armada"):
        armada.tick(self,step_now)
        return
    if r.kind=="demo" and r.time>=26. and not r.boss:
        r.boss=true
        r.boss_at=r.time
        deploy(8,offshore(11.),true)
        say(Book.BOSSES[0]+" đang tới")
    if r.kind!="deep":choose_passage()
    else:rules.depth_tick(self)
    for ship in enemies.duplicate():
        if ship.get("bullion",INF)<=r.time:
            ship.erase("bullion")
            ship.escape_course=player.p.direction_to(ship.p)
            ship.until=r.time+7.
        if ship.has("until") and (r.time>=ship.until or not horizon_bounds(1.1).has_point(ship.p)):
            if horizon_bounds(1.1).has_point(ship.p):
                ship.escape_course=player.p.direction_to(ship.p)
                ship.until=r.time+5.
            else:enemies.erase(ship)
    if r.time>=r.limit:
        if boss_trip and not r.boss:
            r.boss=true
            r.boss_at=r.time
            deploy(8,offshore(11.),true)
            say(Book.BOSSES[king_id()]+" đang tới")
        return
    if dock.coral and r.time>=r.prize_at:dock.coral.begin_event(self)
    if r.time>=r.prize_at:
        var prize=deploy(1,offshore())
        prize.bullion=r.time+30.
        say("Tàu chở vàng  ·  30 giây")
        r.prize_at=INF
    if r.time>=r.next_wave:
        r.next_wave=r.time+(4.3 if r.rough else 6.4)-.35*r.stage
        if dock.coral:
            r.next_wave=r.time+(Coral.ROUTES[r.stop][3]-(1.65 if r.rough else 0.)-.3*(r.stage-1))*(1. if r.stop<3 else (.64 if r.stop<10 else .74))
            if r.wave_index%4==3 and r.stop>1:
                r.next_wave+=2.6
                r.lull=r.time+9.
        if enemies.size()<(9 if r.rough else (6 if r.stop<3 or r.zone>=6 else 8)):
            var role=2 if rng.randf()<.17 else rng.randi_range(0,1)
            if dock.coral:
                r.wave_index+=1
                role=rules.wave_role(self)
                if r.stop>=3 and r.stage==2 and not r.elite:
                    r.elite=true
                    role=8
                elif r.kind=="night" and r.get("crowned",0)<r.stage:role=8
                if role==8:r.crowned=r.stage
            var from=offshore(12.)
            if r.has("abeam"):
                r.erase("abeam")
                from=player.p+Vector2(12. if from.x>player.p.x else -12.,-1.5)
            var kind=foes.pick(self) if dock.coral and role!=8 else ""
            if kind!="":foes.send(self,kind,from)
            else:
                var spawned=deploy(role,from)
                rules.assign(self,spawned)

var step_now=0.
func fight(dt):
    step_now=dt
    if arms.rewinding(self,dt):return
    var turning=buff("turn")
    hulls.mark(self)
    helm(dt)
    if not turning and buff("turn"):rules.hard_turn(self)
    if not r.start:return
    # While the Clockwork holds the hour the step is short for all but the player.
    var full=dt
    dt=craft.pace(self,dt)
    r.time+=dt
    sample_track()
    if r.has("fury"):roll_horizon()
    for ship in enemies:battery.drift(self,ship,dt)
    for wave in r.signals.duplicate():
        if wave[3]<=r.time:r.signals.erase(wave)
    storm=move_toward(storm,.55 if r.rough or r.boss else .0,dt*.16)
    schedule()
    if dock.coral:dock.coral.current(self,dt)
    rules.environment(self,dt)
    kings.sea_tick(self,dt)
    tidings.tick(self,dt)
    foes.sea_tick(self,dt)
    if not sides.on:rules.pulse(self,dt)
    guns(full)
    craft.tick(self)
    for e in enemies.duplicate():
        if e.hp>0:hostile(e,dt)
    hulls.wrecks(self,dt)
    hulls.solve(self,dt)
    feel.show_crashes(self)
    if sides.on:sides.shells(self,dt)
    projectiles(dt)
    craft.hasten(self,full-dt)
    arms.tick(self,dt)
    bombard(dt)
    salvage(dt)
    var alive=false
    for e in enemies.duplicate():
        if e.hp<=0:enemies.erase(e)
        elif e.boss:alive=true
    if r.has("armada"):armada.chief_guns(self)
    if player.hp<=0 and arms.rewind(self):return
    if player.hp<=0 and pilot==22 and not r.get("reborn",false):rise_again()
    if player.hp<=0:
        if r.kind!="demo" and not r.get("revived",false) and market.may_rescue():
            r.revived=true
            phase("rescue")
        else:finish(false)
    elif r.has("fall"):
        if bastions!=siege:kings.fall_tick(self,dt)
        if r.time>=r.fall.until:
            if r.has("rulers"):chase.beaten(self)
            else:
                if bastions==siege:siege.pose(self)
                finish(true)
    elif r.has("armada"):armada.verdict(self)
    elif bastions==siege:
        if r.time>=r.limit:
            r.late=true
            finish(false)
    elif (not boss_trip and r.time>=r.limit) or (r.boss and not alive):finish(true)

# Vermilion Bird: the first sinking of a voyage is not the last. It comes before the advert's rescue and does not spend it.
func rise_again():
    r.reborn=true
    player.hp=roundi(player.max*.35)
    grant("shield",2.5)
    say("Tái sinh")
    feel.shake=maxf(feel.shake,.4)
    for i in 9:
        effect(player.p+(Vector2.from_angle(i*TAU/8.)*2.6 if i else Vector2.ZERO),"burst" if i else "blast")
        effects[-1].element=0

# One rescue a voyage, earned by watching an advert: half the hull back and a short shield.
func rescue(yes):
    if mode!="rescue":return
    if not yes:
        finish(false)
        return
    market.watch(func():
        if mode!="rescue":return
        player.hp=roundi(player.max*.5)
        grant("shield",4.)
        phase("play"))

func finish(won):
    if r.has("paid"):return
    r.won=won
    if r.kind=="demo":
        r.paid=0
        phase("result")
        return
    if dock.coral:dock.coral.settle(self,won)
    # What was won from fallen rulers is kept, sunk or not.
    r.paid=r.gold if won or r.kind=="deep" or r.has("rulers") else int(r.gold*.5)
    if r.get("mate",-1)==1:r.paid=roundi(r.paid*1.2)
    if pilot==21:r.paid=roundi(r.paid*1.25)
    r.paid=craft.gold(self,r.paid)
    dock.gold+=r.paid
    for i in r.blue.size():dock.prints[i]+=r.blue[i]
    if r.has("level_me") and r.kind!="day":
        # The ship that sailed learns from the voyage, more from a win.
        var earned=roundi((40+12*r.level_foe)*(1. if won else .4)*(1.25 if r.get("mate",-1)==2 else 1.))
        var rose=dock.gain_xp(pilot,earned)
        # A ship at the cap of its tier learns nothing, so nothing is announced.
        if rose:r.gifts.append("Lên cấp %d"%dock.levels[pilot])
        elif dock.levels[pilot]<dock.level_cap(pilot):r.gifts.append("+%d kinh nghiệm tàu"%earned)
        dock.muster()
    dock.voyages+=1
    if dock.coral:
        dock.cycle.played+=1
        dock.duties.tally(dock.coral.today(),{"kills":r.kills,"grazes":r.grazes,"boxes":r.boxes,"gold":r.paid,"trips":1,"wins":int(won),"kings":r.rulers.won if r.has("rulers") else int(won and boss_trip)})
        dock.goals.count_voyage(self,won)
        ui.herald(dock.goals.news(dock))
        league.voyage_over()
    if won:dock.wins+=1
    dock.journal.record(self,int(won))
    persist()
    phase("result")


func anchor_sweep(dt,quarry):
    if r.time>=r.unique_at and quarry and quarry.p.distance_to(player.p)<=6.:
        r.unique_at=r.time+8.
        r.sweep={"age":0.,"angle":player.p.direction_to(quarry.p).angle(),"hit":[]}
    if not r.has("sweep"):return
    var swing=r.sweep
    swing.age+=dt
    var axis=Vector2.from_angle(swing.angle)
    var end=player.p+axis*6.
    swing.tip=end
    for e in enemies:
        if e.hp<=0 or e.id in swing.hit:continue
        if e.p.distance_to(Geometry2D.get_closest_point_to_segment(e.p,player.p,end))>1.55:continue
        swing.hit.append(e.id)
        hit(e,16.)
        if not e.boss:e.v+=axis.orthogonal()*12.
        effect(e.p,"splash")
    swing.angle+=dt*TAU/1.35
    if swing.age>=1.35:r.erase("sweep")

# Project a shell contact onto the moving hull's local longitudinal axis.
# Damage without a contact (e.g. fire) only reduces hull HP.
func hit(e,amount,element=-1,point=null,axis=Vector2.ZERO,height=-1.,arrow=false):
    if e.has("yielded"):return
    if e.has("fort"):
        siege.strike(self,e,amount,point,axis,height)
        return
    if e.get("protected",0.)>r.time and not r.get("in_loop",false):amount*=.48
    if r.get("mate",-1)==3:amount*=1.08
    # A king grows fiercer at two thirds and at one third of his hull. Each step costs him a crate.
    # A flagship is no prey for tricks that sink a small ship in one blow.
    if e.has("flagship"):amount=minf(amount,e.max*.06)
    if sides.on:e.provoked=r.time+5.
    var act=kings.act_of(e) if e.hp>0 and e.boss and e.has("parts") else 0
    super.hit(e,amount,element,point,axis,height,arrow)
    if act and e.hp>0 and kings.act_of(e)>act:
        e.phase_at=r.time
        r.broken+=1
        wreck_station(e,1)

func wreck_station(e,i):
    var piece=e.p+Vector2.from_angle(e.dir)*[-1.85,.0,1.85][i]*e.size
    effect(piece,"burst")
    r.loot.append({"id":7,"p":constrain(piece,1.45),"count":1,"dropped":r.time,
        "gun":e.manifest,"plans":3,"elite":false,"hold":0.})

func station_active(e,i):
    return e.parts[i]>0. if e.has("parts") else e.stage<=i

func boss_move(e,dir):
    if not e.has("king"):kings.enter(self,e)
    kings.attack(self,e,dir)

func hostile(e,dt):
    if e.has("fort"):return
    if e.has("yielded"):
        e.p=constrain(e.p+e.v*dt,1.1)
        if r.time>=e.yielded or not horizon_bounds(1.).has_point(e.p):e.hp=0
        return
    if 5 in r.uniques and e.role in [0,1] and not e.has("bullion") and not e.has("magazine") and e.hp<=e.max*.32 and e.p.distance_to(player.p)<9.:
        e.yielded=r.time+9.
        e.v=player.p.direction_to(e.p)*6.
        e.dir=e.v.angle()
        r.loot.append({"id":7,"p":constrain(e.p,1.45),"count":1,"dropped":r.time,"gun":e.manifest,
            "plans":2 if r.rough else 1,"elite":false,"hold":0.})
        say("Cờ Đầu Lâu  ·  Địch đầu hàng")
        worn("dread",e.p,1.2)
        return
    if e.has("guard_id"):
        for trader in enemies:
            if trader.id!=e.guard_id or trader.hp<=0:continue
            if e.p.distance_to(trader.p)>4.:
                e.cross_end=r.time+.3
                e.cross_to=trader.p
            break
    var old=e.stage
    if not rules.enemy_tick(self,e,dt):return
    if e.boss and not kings.tick(self,e,dt):return
    if sides.on and sides.engage(self,e,dt):return
    if e.has("foe"):foes.tick(self,e)
    if r.contract==2 or r.get("weather",-1)==3:e.reload-=dt*.42
    super.hostile(e,dt)
    if e.boss and not e.has("parts") and e.stage>old:wreck_station(e,old)

func damage(amount,point=null,axis=Vector2.ZERO,arrow=false):
    if pilot==7 and point!=null and (point-player.p).rotated(-player.dir).x>.5:amount*=.5
    var before=player.hp
    super.damage(amount*pow(1.2,rank_foe())*(1.+.1*r.curses)/(1.+.03*r.zone)*r.get("fierce",1.),point,axis,arrow)
    if player.hp<before:sail_skill(false)

func closed_loop(poly):
    rules.encircle(self,poly)

# The quiet unique weapons leave a small sign the moment they work.
func worn(look,p,h=1.,more={}):artillery.pyre.shows.call(look,self,more,to3(p,h))

func has_reflector(shot):
    if 4 in r.uniques:
        worn("mirror",shot.p,1.,{"axis":-shot.v.normalized()})
        return true
    return pilot==14 and absf((shot.p-player.p).rotated(-player.dir).y)>1.


# Ahead of the bow more often than not: on an open sea the fight comes to you.
func offshore(radius=15.):
    if not r.has("fury") or player.v.length()<2.:return super.offshore(radius)
    var p=player.p
    for i in 12:
        var turn=rng.randf_range(-1.,1.)
        p=constrain(player.p+Vector2.from_angle(player.v.angle()+signf(turn)*pow(absf(turn),1.7)*PI)*radius,1.6)
        if p.distance_to(player.p)>radius*.68:break
    return p

func captain(e,dir,distance,side,wish):return rules.captain(self,e,dir,distance,side,wish)
func cleared_to_fire(e,dir,distance):return rules.cleared_to_fire(self,e,dir,distance)
func wind_charge(e,seconds):rules.wind_charge(self,e,seconds)

# Lay alongside a crippled ship to take it whole. Powder ships and kings refuse.
func can_board(e):
    return e.hp>0 and e.hp<=e.max*.34 and not e.boss and not e.has("fort") and not e.has("flagship") and not e.has("yielded") and not e.has("bubble") and e.get("magazine",0.)<=r.time and not e.model.begins_with("beast")

func on_contact(a,b,n,point,closing,graze):
    if b.rank==3:
        if a.rank==0:wreck_rub(b.trader,point)
        return
    if a.rank==0 and b.rank==1:
        # In a crowd of ships hulls rub all the time. Only a charge, which shows on the water first, hurts in full.
        var fierce=r.get("fierce",1.)
        if sides.on and b.ship.rush<=0.:r.fierce=.3
        meet(b.ship,n,point,closing,graze)
        if r.has("fierce"):r.fierce=fierce
    elif a.rank==1 and b.rank==1:
        # A charge that misses you can still end in a friend.
        for pair in [[a.ship,b.ship,n],[b.ship,a.ship,-n]]:
            var ram=pair[0]
            var other=pair[1]
            other.fend=r.time+.7
            other.fend_axis=pair[2]
            if ram.rush<=0. or closing<3.5 or r.time<other.get("hull_at",0.):continue
            other.hull_at=r.time+.9
            ram.rush=0.
            feel.crash(self,ram,other,point,pair[2],1.)
            blow(other,34.*pow(1.35,rank_me()),point,pair[2])
            effect(point,"heal","Địch đâm nhau!")
    elif a.rank==1 and b.ship.get("behavior","")=="bee":b.ship.until=0.

func blow(e,power,point,n):
    r.hull_blow=true
    hit(e,power,-1,point,n)
    r.hull_blow=false

func meet(e,n,point,closing,graze):
    if e.has("yielded"):return
    e.fend=r.time+1.1
    e.fend_axis=n
    if can_board(e):
        e.boarded=true
        r.boarded=r.get("boarded",0)+1
        r.gold+=8+2*r.zone
        feel.crash(self,player,e,point,n,.7)
        heal(roundi(player.max*.035))
        say("Cướp tàu  ·  ×2 bản vẽ")
        blow(e,e.hp*4.+20.,point,n)
        return
    if r.time<e.get("hull_at",0.):return
    # A great beast is as wide as the water you fight in. Brushing its body costs nothing: only its charge hurts.
    # The Model Ship is as long as they are and follows the same rule.
    var beast=e.boss and (e.model.begins_with("beast") or e.get("zone",0)==12)
    if closing<1.7:
        if absf(graze)<2.4:return
        e.hull_at=r.time+.8
        feel.crash(self,player,e,point,n,.3,true)
        blow(e,24.*strength(),point,n)
        if not beast:damage(5.,point,-n)
        return
    e.hull_at=r.time+.9
    var force=clampf(closing/5.4,.35,1.7)
    var axis=Vector2.from_angle(player.dir)
    var mine=axis.dot(n)>.55 and (point-player.p).dot(axis)>player.size*1.1
    var head=Vector2.from_angle(e.dir)
    var charge=(e.rush>0. or e.role==2 or e.boss and not beast) and head.dot(-n)>.5
    feel.crash(self,player,e,point,n,force)
    if mine:
        r.rams+=1
        var power=88.*strength()*force
        if pilot in [2,17,20]:power*=1.8
        elif "B" in r.sockets and not r.slots[4]:power*=1.35
        if absf(head.dot(n))<.5:power*=1.3
        blow(e,power,point,n)
        if not charge:grant("dodge",.35)
    else:blow(e,22.*strength()*force,point,n)
    if e.hp<=0:return
    if charge:
        damage(32.*clampf(force,.5,1.4),point,-n)
        e.rush=0.
    elif not mine and not beast:damage(9.*force,point,-n)

func wreck_rub(w,point):
    if w.get("rubbed",-9.)>clock-.7:return
    w.rubbed=clock
    feel.crash(self,player,{"id":-1,"model":"beast","size":.6,"dir":0.},point,player.p.direction_to(point),.25,true)

# Three gentle stages, then the guns are real.
func shell_power():return 18. if r.stop<3 else (36.+1.5*(r.stop-3) if r.stop<10 else (45. if r.stop<20 else (39. if r.stop<40 else (43. if r.stop<70 else 30.))))
