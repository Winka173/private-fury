extends RefCounted
# The two ships that gold buys, and everything only they do.
# Clockwork (Đồng Hồ): every twelve seconds all guns fire once more for nothing, and the hand on deck shows when.
#   Its salvo holds the hour: for three seconds the fight runs slow, and this ship does not.
# Floating Market (Chợ Nổi): wares go over the stern and whoever chases runs into them. Its salvo throws the whole hold overboard.
const Plan=preload("res://fury/clock_data.gd").PLAN
const CLOCK=23
const MARKET=24
const HOUR=12.       # seconds of the fight between two free volleys
const HOLD=3.        # real seconds the salvo holds the hour
const SLOW=.30       # how fast the rest of the sea runs meanwhile
const LIFE=15.       # seconds a crate floats
const MOST=6         # crates adrift from the stern; the salvo may go past it
const SPILL=15
const SHARE=1.15     # gold of a voyage
const SHELL=.075     # seconds between two pairs of guns in the free volley
var dial

static func swift(r):return r.get("halt",0.)>0.

# --- time -------------------------------------------------------------------------
# Asked once a step. What it gives back is how long the step is for everybody else.
func pace(g,dt):
    var r=g.r
    if not swift(r):return dt
    var step=minf(dt,r.halt)
    r.halt-=dt
    if r.halt<=0.:
        r.erase("halt")
        g.ui.sound("switch",.8)
    var less=step*SLOW+(dt-step)
    # The salvo is ours: its shells keep to our time.
    for shell in r.barrage:shell[2]-=dt-less
    r.salvo_lock=r.get("salvo_lock",0.)-(dt-less)
    return less

# Our own shots fly the rest of the step that the sea has not lived through.
func hasten(g,extra):
    if extra<=0.:return
    var others=g.shots.filter(func(s):return not s.good)
    g.shots=g.shots.filter(func(s):return s.good)
    g.projectiles(extra)
    g.shots.append_array(others)

func tick(g):
    if g.pilot==CLOCK:hours(g)
    elif g.pilot==MARKET:peddle(g)
    if g.r.has("wares"):adrift(g)

# --- the Clockwork ----------------------------------------------------------------
func hour_left(g):return maxf(0.,g.r.get("chime",HOUR)-g.r.time)

func hours(g):
    var r=g.r
    if r.has("peal"):
        if r.time>=r.peal[1]:volley(g)
        return
    if not r.has("chime"):r.chime=r.time+HOUR
    # At twelve the hand waits until a gun can bear: a free volley is never fired into empty water.
    if r.time<r.chime or not g.enemies.any(func(e):return bears(g,e)):return
    r.peal=[0,r.time]
    r.struck=g.clock
    if r.kind!="demo":g.dock.goals.add("chimes")
    g.signal_wave(g.player.p,4.2,"ffd77a")
    g.powder.at(g,"iron_big",g.player.p,1.,1.7)
    g.powder.at(g,"statue",g.player.p,2.,1.25)
    g.ui.buzz(25)

func bears(g,e):
    var gap=e.p-g.player.p
    return e.hp>0 and not e.has("yielded") and gap.length()<12. and absf(gap.normalized().rotated(-g.player.dir).y)>.56

# Two guns at a time, bow to stern. The reloading of the other guns is not touched.
func volley(g):
    var r=g.r
    var k=r.peal[0]
    var kept=[r.cool.duplicate(),r.period.duplicate(),r.get("rolled0",-9.),r.get("rolled1",-9.)]
    for i in r.cool.size():r.cool[i]=0. if i==k or i==k+1 else 99.
    r.rolled0=-9.
    r.rolled1=-9.
    g.guns(0.)
    r.cool=kept[0]
    r.period=kept[1]
    r.rolled0=kept[2]
    r.rolled1=kept[3]
    r.peal=[k+2,r.time+SHELL]
    if k+2>=r.units.size():
        r.erase("peal")
        r.chime=r.time+HOUR

# --- the Floating Market ----------------------------------------------------------
func chased(g):
    var back=Vector2.from_angle(g.player.dir+PI)
    for e in g.enemies:
        if e.hp<=0 or e.has("fort") or e.has("yielded"):continue
        var gap=e.p-g.player.p
        if gap.length()<14. and gap.normalized().dot(back)>.45:return true
    return false

func peddle(g):
    var r=g.r
    if not r.has("sale"):r.sale=r.time+4.
    if r.time<r.sale or g.player.v.length()<1.:return
    if r.get("wares",[]).size()>=MOST:return
    r.sale=r.time+(2.3 if chased(g) else 6.)
    var back=Vector2.from_angle(g.player.dir+PI)
    var wide=g.battery.random_unit(g)*2.-1.
    drop(g,g.player.p+back*g.player.size*3.,g.player.p+back*(g.player.size*3.+1.5)+back.orthogonal()*wide*1.1,.5)
    g.powder.at(g,"rope",g.player.p)

func drop(g,from,to,flight,wait=0.):
    var r=g.r
    if not r.has("wares"):r.wares=[]
    r.ware_count=r.get("ware_count",0)+1
    r.wares.append({"from":from,"p":g.constrain(to,.6),"born":r.time+wait,"land":r.time+wait+flight,"until":r.time+wait+flight+LIFE,
        "kind":r.ware_count%3,"turn":r.ware_count*1.3,"wet":false})

func adrift(g):
    var r=g.r
    for w in r.wares.duplicate():
        if r.time<w.land:continue
        if not w.wet:
            w.wet=true
            g.effect(w.p,"splash")
            g.effects[-1].caliber=.5
        if r.time>=w.until:
            r.wares.erase(w)
            continue
        for e in g.enemies:
            if e.hp<=0 or e.has("fort") or e.has("yielded") or e.p.distance_to(w.p)>1.15+e.size*1.7:continue
            snag(g,w,e)
            r.wares.erase(w)
            break

# Planks in the rudder, melons under the keel: it hurts a little and it stops the chase.
func snag(g,w,e):
    var r=g.r
    if r.kind!="demo":g.dock.goals.add("wares")
    var big=e.boss or e.has("flagship") or e.size>.9
    if not big:
        e.snare=r.time+1.5
        e.v*=.15
        e.erase("aim_at")
    elif not e.boss:g.chill(e,.8)
    e.swell=w.p.direction_to(e.p)*(.3 if big else 1.)
    g.effect(w.p,"splash")
    g.effects[-1].caliber=1.
    g.sea_detail.splinter(g,w.p,w.p.direction_to(e.p),.9)
    g.powder.at(g,"wood_big",w.p,-3.,1.15)
    if not r.has("pulp"):r.pulp=[]
    r.pulp.append([w.p,g.clock,w.kind])
    g.hit(e,(19.+2.*r.zone)*g.strength()/.13,-1,w.p,w.p.direction_to(e.p))

# --- the salvo button ---------------------------------------------------------------
func salvo(g):
    var r=g.r
    if g.pilot==CLOCK:
        r.halt=HOLD
        r.halted=g.clock
        g.feel.shake=maxf(g.feel.shake,.18)
        g.powder.at(g,"iron_big",g.player.p,3.,.55)
        g.powder.at(g,"statue",g.player.p,3.,.6)
        return
    # Two rings of cargo, thrown from the deck, the far one last.
    g.feel.shake=maxf(g.feel.shake,.22)
    g.powder.at(g,"crate",g.player.p,2.,.9)
    g.powder.at(g,"wood_big",g.player.p,2.,.8)
    for i in SPILL:
        var far=i>=6
        var way=g.player.dir+(TAU*(i-6)/9.+.2 if far else TAU*i/6.)
        var reach=(7.6 if far else 4.4)+.5*g.battery.random_unit(g)
        # Thrown from a moving deck, so the ring lies round the ship and not behind it.
        var lead=g.player.v*.75
        drop(g,g.player.p+Vector2.from_angle(way)*.5,g.player.p+lead+Vector2.from_angle(way)*reach,.85 if far else .6,.04*i)

func gold(g,paid):return roundi(paid*SHARE) if g.pilot==MARKET else paid

# --- what is seen ---------------------------------------------------------------------
const PULP=["ffb52e","ff5a3c","f0468a"]
func marks(g,feel):
    var r=g.r
    for w in r.get("wares",[]):
        if r.time<w.land or w.p.distance_squared_to(g.player.p)>500.:continue
        var fade=minf(1.,(r.time-w.land)*3.)*smoothstep(0.,1.,w.until-r.time)
        feel.put(w.p,Vector2.from_angle(w.turn),Vector2.ONE*(2.9+.18*sin(g.clock*3.+w.turn)),Color(3.,0.,0.,.5*fade),Color("ffe08a"))
    if r.has("struck"):
        var t=(g.clock-r.struck)/.8
        if t>=1.:r.erase("struck")
        elif t>=0.:
            var reach=1.5+4.2*(1.-pow(1.-t,2.2))
            feel.put(g.player.p,Vector2.from_angle(g.player.dir),Vector2.ONE*reach*2.1,Color(5.,1.,-1.,1.-t*t),Color(Color("ffd25e"),clampf(.5/reach,.03,.3)))

func draw(g):
    face(g)
    var r=g.r
    if g.mode not in ["play","pause","result"]:return
    var used=[0,0,0]
    for w in r.get("wares",[]):
        var t=clampf((r.time-w.born)/(w.land-w.born),0.,1.)
        if r.time<w.born or w.p.distance_squared_to(g.player.p)>625.:continue
        var key="ware%d_%d"%[w.kind,used[w.kind]]
        used[w.kind]+=1
        var left=w.until-r.time
        var bob=.07*sin(g.clock*2.4+w.turn)
        var high=lerpf(1.1,.10,t)+(2.6 if w.land-w.born>.55 else .9)*4.*t*(1.-t)*.5+bob*t-1.1*(1.-smoothstep(0.,1.1,left))
        g.visual_extra(key,"ware_%d"%w.kind,w.from.lerp(w.p,t),.92,high,w.turn+g.clock*.25+(1.-t)*5.)
        g.extras[key].rotation.x=(1.-t)*4.+.10*sin(g.clock*1.9+w.turn)
    # What bursts out of a broken crate: fruit in the air, then on the water.
    if r.has("pulp"):
        r.pulp=r.pulp.filter(func(q):return g.clock-q[1]<1.1)
        var n=0
        for q in r.pulp.slice(-4):
            var t=(g.clock-q[1])/1.1
            for k in 5:
                var way=Vector2.from_angle(k*1.257+q[1]*7.)
                var key="pulp%d"%n
                n+=1
                g.visual_extra(key,"pulp_%d"%q[2],q[0]+way*2.2*t,1.-.55*t*t,.25+5.2*t*(1.-t)-.9*maxf(0.,t-.8),t*9.+k)

# The dial on the water.
func face(g):
    var on=g.mode in ["play","pause"] and g.pilot==CLOCK and (swift(g.r) or g.clock-g.r.get("halted",-9.)<HOLD+.5) and g.r.has("halted")
    if not on:
        if dial:dial.visible=false
        return
    if not dial:
        dial=MeshInstance3D.new()
        dial.mesh=PlaneMesh.new()
        dial.mesh.size=Vector2.ONE*2.
        dial.material_override=ShaderMaterial.new()
        dial.material_override.shader=preload("res://clockface.gdshader")
        dial.material_override.render_priority=1
        dial.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        g.add_child(dial)
    var left=g.r.get("halt",0.)
    var t=1.-left/HOLD
    var open=smoothstep(0.,.28,g.clock-g.r.halted)
    dial.visible=true
    dial.position=g.to3(g.player.p,.085)
    dial.rotation.y=-g.player.dir
    dial.scale=Vector3.ONE*(8.6*(.55+.45*open)+.5*(1.-smoothstep(0.,.4,left)))
    var mat=dial.material_override
    mat.set_shader_parameter("turn",t)
    mat.set_shader_parameter("shown",open*smoothstep(0.,.35,left))
    mat.set_shader_parameter("clock",g.clock)

# The parts of the Clockwork that turn. Every picture of the ship has them; on the player's own ship they move.
static func fit(g,node,tier):
    var row=Plan[clampi(tier,1,5)-1]
    for part in [["Hand","clock_hand",Vector3(row[0],row[1]-.01,0.),row[2]*.84],["Cog0","clock_gear",Vector3(row[0]-row[2]-row[4]-.10,row[1]-.42,0.),row[4]],
        ["Cog1","clock_gear",Vector3(row[0]+row[2]+row[3]+.10,row[1]-.42,0.),row[3]],["Bob","clock_bob",Vector3(-1.86,row[5]-.06,0.),(row[5]-row[9])*.66],["Key","clock_key",Vector3(row[6],row[7],0.),row[8]]]:
        var piece=node.get_node_or_null(part[0])
        if not piece:
            piece=MeshInstance3D.new()
            piece.name=part[0]
            piece.mesh=g.models.make_mesh(part[1])
            piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            piece.layers=node.layers
            node.add_child(piece)
        piece.material_override=g.studio.bronze(g,false)
        piece.position=part[2]
        piece.visible=part[3]>.01
        piece.scale=Vector3.ONE*maxf(.01,part[3])
    turn(node,{"hour":.14,"spin":.3,"swing":.3})

static func turn(node,now):
    node.get_node("Hand").rotation.y=-TAU*now.hour
    node.get_node("Cog0").rotation.y=now.spin
    node.get_node("Cog1").rotation.y=now.spin*1.07+.2
    node.get_node("Key").rotation.x=-now.spin*.8+.5
    node.get_node("Bob").rotation.x=now.swing

# For a ship that only stands there: in the harbour, on the chart, in a fleet.
static func still(g,node,look):
    var name_of=look.trim_prefix("lod_").trim_prefix("tier_")
    if name_of.begins_with("clock_"):fit(g,node,name_of.right(1).to_int())
    elif node.has_node("Hand"):for part in ["Hand","Cog0","Cog1","Bob","Key"]:node.get_node(part).visible=false

# Her sisters in the captain's fleet: the same works, read straight from the clock.
static func run(g,node):
    if not node.has_node("Hand"):return
    var beat=fposmod(g.clock/HOUR,1.)*12.
    turn(node,{"hour":(floorf(beat)+smoothstep(.72,1.,fposmod(beat,1.)))/12.,"spin":g.clock*.9,"swing":.42*sin(g.clock*2.6)})

func pose(g,node,id,tier,home):
    if id!=CLOCK:return
    if node.get_meta("wound",0)!=tier:
        node.set_meta("wound",tier)
        fit(g,node,tier)
    var was=node.get_meta("ticked",[g.clock,0.])
    var dt=clampf(g.clock-was[0],0.,.2)
    var rush=not home and swift(g.r)
    var spin=was[1]+dt*(4.5 if rush else .9)
    node.set_meta("ticked",[g.clock,spin])
    var hour=fposmod(g.clock/HOUR,1.) if home else 1.-hour_left(g)/HOUR
    # It goes by ticks, each with a little kick, and shivers at twelve until a gun can bear.
    var beat=hour*12.
    hour=(floorf(beat)+smoothstep(.72,1.,fposmod(beat,1.)))/12. if hour<1. else 1.+.006*sin(g.clock*50.)
    if not home and g.r.has("struck"):hour=1.+.05*sin((g.clock-g.r.struck)*30.)*maxf(0.,1.-(g.clock-g.r.struck)*2.)
    turn(node,{"hour":hour,"spin":spin,"swing":.42*sin(spin*2.9)})
