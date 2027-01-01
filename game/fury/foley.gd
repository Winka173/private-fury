extends RefCounted
# Listens to the state of the game and gives it sound: warnings, sinking, boarding, currents, the port and the chart.
# It only reads, except for a "heard" mark on danger zones.
var bank
var seen={}
var was_mode=""
var was_sheet=""
var was_boss=false
var was={}
var gone=[]
var next_spot=6.
var next_gull=2.5
var next_creak=5.
var next_alarm=0.
var leaps=0
var leg=1.
var sea=-1
var counted=0.
var statues=-1
var hold=0.      # music steps back while this runs
var stage_kind=""
var stream_on=false
var quiet=0.

func reset():
    seen.clear()
    gone.clear()
    was.clear()
    was_boss=false
    stream_on=false

func update(g,dt):
    hold=maxf(0.,hold-dt)
    beds(g)
    if g.ui.cover:return
    var mode=g.mode
    if mode!=was_mode:turn(g,mode)
    if mode=="home":harbour(g,dt)
    elif mode=="play":voyage(g,dt)
    was_mode=mode

func turn(g,mode):
    if mode=="play" and was_mode in ["home","result","victory",""]:
        reset()
        next_spot=9.
        next_alarm=0.
        if g.r.get("time",0.)<1. and not g.r.get("intro",false):bank.play("depart")
    if mode=="pause":bank.play("page")
    if mode in ["result","victory"] and was_mode=="play":
        gone.clear()
        if g.r.get("won",false):bank.play("dawn",-3.)
        else:
            bank.play("sink",2.,.85)
            bank.play("wreck",0.,.85)
        hold=0.

func beds(g):
    var want={"sea_open":0.,"sea_port":0.,"hull":0.,"rain":0.}
    if not g.ui.cover:
        var speed=clampf(g.player.v.length()/7.,0.,1.) if g.player else 0.
        var riding=1.6 if stream_on and riding_stream(g) else 1.
        if g.mode=="home":
            var chart=on_chart(g)
            want.sea_port=.35 if chart else 1.
            want.sea_open=.45 if chart else 0.
            if chart and g.ui.atlas.leg<1.:want.hull=.9
        else:
            want.sea_open=.55 if g.mode in ["pause","cards","branch"] else .85
            if g.mode=="play":want.hull=(.12+.75*speed)*riding
            want.rain=clampf(g.wildlife.rain*1.1,0.,1.)*(1. if g.mode=="play" else .5)
    for key in want:bank.bed_want[key]=want[key]*(1.-.45*g.powder.dip)

func on_chart(g):return g.mode=="home" and g.ui.get("atlas")!=null and g.ui.get("sheet")=="chart"

func riding_stream(g):
    if not g.r.has("stream"):return false
    var s=g.r.stream
    var local=(g.player.p-s.p).rotated(-s.dir)
    return local.x>0. and local.x<s.span and absf(local.y)<s.wide

# --- port and chart --------------------------------------------------------------
func harbour(g,dt):
    var ui=g.ui
    var sheet=str(ui.get("sheet"))
    if sheet!=was_sheet:
        if was_mode=="home":bank.play("paper" if sheet=="chart" else ("back" if sheet=="" else "page"),-2.)
        was_sheet=sheet
    next_gull-=dt
    if next_gull<=0.:
        next_gull=randf_range(5.,13.)
        if not on_chart(g):bank.play("gull",randf_range(-7.,-1.))
    next_creak-=dt
    if next_creak<=0.:
        next_creak=randf_range(8.,17.)
        bank.play("creak",-7.,.85)
    var n=g.studio.leaps.size()
    if n>leaps:
        bank.play("dolphin",0.)
        bank.play("splash",-3.)
    leaps=n
    if ui.get("atlas")!=null:chart(g,ui,dt)
    # Money rolling up or down in the purse.
    var rolling=absf(ui.gold_seen-g.dock.gold) if ui.get("gold_free") and ui.gold_seen>=0. else 0.
    counted+=dt
    if rolling>3. and counted>.065:
        counted=0.
        bank.play("tick",-6.,1.05 if ui.gold_seen<g.dock.gold else .85)
    var stage=ui.get("stage")
    if stage and stage.kind!=stage_kind:
        stage_kind=stage.kind
        if stage_kind!="":hold=6.
        else:hold=minf(hold,.4)

func chart(g,ui,dt):
    if not on_chart(g):
        sea=-1
        return
    if ui.atlas.leg<leg-.2:
        bank.play("rope",-3.)
        bank.play("sail",-3.)
        bank.play("heave",-3.)
    leg=ui.atlas.leg
    if ui.sea_index!=sea:
        sea=ui.sea_index
        bank.play("sea%d"%sea,2.)
        next_spot=9.
    next_spot-=dt
    if next_spot<0.:
        next_spot=randf_range(8.,14.)
        bank.play("sea%d"%sea,-1.)

# --- at sea ------------------------------------------------------------------------
func rose(r,key):
    var v=r.get(key,0)
    var up=v>was.get(key,v)
    was[key]=v
    return up

func voyage(g,dt):
    var r=g.r
    var p=g.player.p
    var powder=g.powder
    var alive={}
    var boss=null
    for e in g.enemies:
        alive[e.id]=true
        if e.hp<=0:continue
        if e.boss:boss=e
        if not seen.has(e.id):seen[e.id]={"aim":0.,"e":e}
        var note=seen[e.id]
        var aim=e.get("aim_at",0.)
        if aim>r.time and aim!=note.aim and e.p.distance_to(p)<17.:
            note.aim=aim
            powder.at(g,"ports",e.p,0.)
    for id in seen.keys():
        var e=seen[id].e
        if e.hp>0 and alive.has(id):continue
        seen.erase(id)
        if e.hp<=0 and not e.has("yielded") and not e.has("fort"):lost(g,e)
    for x in gone.duplicate():
        if g.clock>=x[0]:
            gone.erase(x)
            powder.at(g,x[1],x[2],x[3],x[4])
    if boss and not was_boss:
        hold=2.4
        bank.play("boss_card")
        gone.append([g.clock+.75,"boss%d"%int(boss.get("zone",r.zone)),p.lerp(boss.p,.5),2.,1.])
    was_boss=boss!=null
    for z in r.zones:
        if z.has("heard"):continue
        z.heard=true
        if z.radius>0. and z.p.distance_to(p)<9.:powder.at(g,"incoming",z.p,0.)
    if rose(r,"boarded"):
        powder.at(g,"board",p,0.)
        gone.append([g.clock+.8,"cheer",p,0.,1.])
    if rose(r,"rakes"):powder.at(g,"rake",p,0.)
    if rose(r,"grazes"):powder.at(g,"dash",p,-3.,1.15)
    if rose(r,"broken"):
        powder.at(g,"boss_hurt",p,0.)
        if boss:gone.append([g.clock+.45,"boss%d"%int(boss.get("zone",r.zone)),boss.p,-1.,1.12])
    if rose(r,"chains_won"):powder.at(g,"cheer",p,2.)
    if fresh(r,"dash"):powder.at(g,"dash",p,0.)
    if fresh(r,"shield"):powder.at(g,"shield",p,0.)
    var flowing=r.has("stream")
    if flowing and not stream_on:
        powder.at(g,"wash",p,3.,.8)
        powder.at(g,"dash",p,-1.,.8)
    stream_on=flowing
    next_alarm-=dt
    if g.player.hp>0 and g.player.hp<g.player.max*.27 and next_alarm<=0.:
        next_alarm=9.
        powder.at(g,"alarm",p,0.)
    next_spot-=dt
    if next_spot<=0.:
        next_spot=randf_range(10.,19.)
        bank.play("sea%d"%clampi(int(r.zone),0,10),-3.)

func fresh(r,key):
    var v=r.timer.get(key,0.) if r.has("timer") else 0.
    var up=v>r.time+.2 and was.get("t_"+key,0.)<=r.time
    was["t_"+key]=v
    return up

func lost(g,e):
    if e.p.distance_to(g.player.p)>24.:return
    if e.boss:
        hold=1.8
        gone.append([g.clock+.15,"boss%d"%int(e.get("zone",g.r.zone)),e.p,1.,.82])
        gone.append([g.clock+.5,"boom",e.p,-2.,.85])
        gone.append([g.clock+1.1,"cheer",g.player.p,3.,1.])
    if e.model.begins_with("beast"):
        gone.append([g.clock+.2,"splash_big",e.p,1.,.85])
    else:g.powder.at(g,"wreck",e.p,-1.,clampf(1.25-.25*e.size,.8,1.2))
    gone.append([g.clock+.9,"sink",e.p,0.,clampf(1.2-.2*e.size,.8,1.2)])
    if g.r.get("streak",0)>=3 and randf()<.6:gone.append([g.clock+.5,"cheer",g.player.p,-2.,1.])
