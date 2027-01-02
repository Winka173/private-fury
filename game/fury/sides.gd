extends RefCounted
# Sides. In every other mode there is one ship against all, and this file sleeps ("on" is false).
# When a mode switches it on, the player has company: allied ships live in r.boats with "ally" set, enemies stay in g.enemies.
# Every fighting ship has a "quarry", the id of the ship it fights. An enemy whose quarry is the player is steered and fires
# exactly as in any other mode (combat.gd), marks on the water included. All other pairs fight here, in engage().
# Shells between those pairs carry "duel": they hurt only the side they were fired at and never the player.
# An ordinary shell aimed at the player that meets an allied hull stops there. Nobody hurts his own side.
# A mode owns its ships: it musters them, gives each a "post" (where it belongs) and decides how the fight ends. See fury/armada.gd.
const PACE=3.5
const RANGE=9.2
const HOLD=5.4          # the distance two ships keep while they trade broadsides
const SHELL=12.5
const SPARE=.22         # below this share of hull an ally's shells bite less: the last blow is for the player
var on=false
var hunters=3           # most enemies that may go for the player at once
var unit=100.           # hull of an ordinary gun ship of this battle
var bite=.05            # share of it one shell of an enemy takes from an ally
var sting=.04           # and one shell of an ally from an enemy
var half=17.            # nobody sails further to the side than this
var truce=0.            # until then both lines only close in, and nobody fires
var ships={}            # id -> ship, everybody afloat this step
var rows=[]             # the same ships in order, the player last
var beat=0
var orders_at=0.
var cost=0              # microseconds of the last step, the longest and the sum, for tools/fleet_test.gd
var peak=0
var spent=0
var steps=0

func begin():
    on=true
    beat=0
    orders_at=0.
    truce=0.
    peak=0
    spent=0
    steps=0
    ships.clear()
    rows.clear()

func rest():
    on=false
    thin.clear()
    ships.clear()
    rows.clear()

static func friendly(ship):return ship.has("ally")

# An allied ship. look: a model of the ships of the port, form: its place in fury/hulls.gd for the outline.
func enlist(g,p,look,form,size,hull,guns):
    var a=g.boat(p,-PI*.5,"galley",size,hull,0)
    a.merge({"ally":true,"look":look,"form":form,"armament":Vector2i(guns,0),"quarry":0,"tack":1. if a.id%2 else -1.,"post":p,"punch":1.})
    a.reload=g.rng.randf_range(.6,2.6)
    g.r.boats.append(a)
    return a

func allies(g):return g.r.boats.filter(func(b):return b.has("ally") and b.hp>0)

# --- once a step ------------------------------------------------------------------
func tick(g,dt):
    var began=Time.get_ticks_usec()
    beat+=1
    ships.clear()
    rows.clear()
    for e in g.enemies:
        if e.hp>0 and not e.has("yielded"):
            rows.append(e)
            ships[e.id]=e
    for b in g.r.boats:
        if b.has("ally") and b.hp>0:
            rows.append(b)
            ships[b.id]=b
    rows.append(g.player)
    ships[g.player.id]=g.player
    if g.r.time>=orders_at:
        orders_at=g.r.time+.45
        give_orders(g)
    if beat%2==0:spread()
    for b in g.r.boats:
        if b.has("ally") and b.hp>0:engage(g,b,dt)
    cost=Time.get_ticks_usec()-began

func settle(g,began):
    # Called by the last part of the step, so that the numbers hold everything this file costs.
    cost+=Time.get_ticks_usec()-began
    peak=maxi(peak,cost)
    spent+=cost
    steps+=1

# Who fights whom. A few enemies at a time turn on the player: those he has hit, then those nearest to him.
func give_orders(g):
    var now=g.r.time
    var me=g.player
    if now<truce:
        for s in rows:
            if s.id!=me.id:s.quarry=0
        orders_at=minf(orders_at,truce)
        return
    for s in rows:
        s.crowd=0
        if s.has("ally") or s.id==me.id:continue
        s.was=s.get("quarry",0)==me.id
        if not s.has("grudge"):s.quarry=0
        else:s.quarry=me.id
    var room=hunters
    for s in rows:
        if s.get("quarry",0)==me.id:room-=1
    while room>0:
        var best=null
        var least=13.
        for s in rows:
            if s.has("ally") or s.id==me.id or s.quarry==me.id or s.get("joining",false):continue
            var keen=s.p.distance_to(me.p)-(7. if s.get("provoked",0.)>now else 0.)-(3. if s.was else 0.)
            if keen<least:
                least=keen
                best=s
        if best==null:break
        best.quarry=me.id
        room-=1
    for s in rows:
        if s.id==me.id or s.get("quarry",0)==me.id:continue
        var mine=s.has("ally")
        var old=s.get("quarry",0)
        if mine:s.quarry=0
        var best=null
        var least=15.
        for o in rows:
            if o.has("ally")==mine or o.id==me.id or o.get("joining",false) and not mine:continue
            var far=s.p.distance_to(o.p)+2.4*o.crowd-(2. if o.id==old else 0.)-(2.5 if o.get("quarry",0)==s.id else 0.)
            if far<least:
                least=far
                best=o
        if best!=null:
            s.quarry=best.id
            best.crowd+=1

# Hulls keep clear of each other before they touch. The player's helm is his own.
func spread():
    var n=rows.size()
    for s in rows:s.shove=Vector2.ZERO
    for i in n:
        var a=rows[i]
        var p=a.p
        for j in range(i+1,n):
            var b=rows[j]
            var apart=p-b.p
            var far=apart.length_squared()
            if far>26. or far<.0001:continue
            var gap=(a.size+b.size)*2.9
            if far>gap*gap:continue
            far=sqrt(far)
            apart*=(gap-far)/(gap*far)
            a.shove+=apart
            b.shove-=apart

# One ship of either side against its quarry. Answers false when combat.gd should steer it: it is after the player.
func engage(g,s,dt):
    var r=g.r
    var mine=s.has("ally")
    if not mine and s.get("quarry",0)==g.player.id:return false
    if g.buff("freeze") and not mine:return true
    if s.ice>0.:
        s.ice-=dt
        s.v*=exp(-dt*3.)
        return true
    if s.burn>0. and not mine:
        s.burn-=dt
        if int(s.burn*2)!=int((s.burn+dt)*2):g.hit(s,6.*g.strength())
        if s.hp<=0:return true
    var foe=ships.get(s.quarry) if s.has("quarry") else null
    if foe!=null and foe.hp<=0:foe=null
    var off=s.post-s.p
    var wish=off
    var speed=PACE
    var gap=99.
    var dir=Vector2.ZERO
    if s.get("joining",false):
        # Out of the reserve at full sail, until it stands in the line.
        speed=7.4
        if absf(off.y)<2.:s.joining=false
    elif s.get("leaving",0.)>r.time:
        speed=5.6
        wish=Vector2(off.x*.2,6. if mine else -6.)
    elif foe!=null:
        dir=foe.p-s.p
        gap=dir.length()
        dir/=maxf(.01,gap)
        if absf(s.p.x)>half-2. and s.p.x*(dir.orthogonal().x*s.tack)>0.:s.tack=-s.tack
        wish=dir.orthogonal()*s.tack+dir*clampf((gap-HOLD)*.34,-1.2,1.2)+off.limit_length(7.)*s.get("drill",.10)
        if gap>RANGE:speed=5.2
    elif off.length_squared()<4.:
        wish=Vector2.from_angle(s.dir)
        speed=1.2
    if r.time<truce:speed=1.5
    if s.has("shove"):wish=wish.normalized()+s.shove*3.4
    if s.get("dazed",0.)>r.time:speed*=.45
    if s.get("still_until",0.)>r.time:speed*=.15
    g.turn_ship(s,wish.angle(),dt,1.5,4.8)
    speed*=1.-.3*smoothstep(.5,.95,1.-float(s.hp)/s.max)
    s.v=s.v.lerp(Vector2.from_angle(s.dir)*speed,1.-exp(-dt*5.))
    s.p+=s.v*dt
    s.p.x=clampf(s.p.x,-half,half)
    s.reload-=dt
    if s.reload>0. or foe==null or gap>RANGE or s.get("joining",false) or s.get("dazed",0.)>r.time:return true
    if absf(Vector2.from_angle(s.dir).cross(dir))<.5:return true
    volley(g,s,foe,dir,gap)
    return true

# --- a broadside from ship to ship --------------------------------------------------
func volley(g,s,foe,dir,gap,force=1.):
    var mine=s.has("ally")
    var guns=mini(4,maxi(2,g.battery.complement(g,s).x))
    s.reload=g.rng.randf_range(3.9,5.3)
    s.fired_at=g.r.time
    var flight=gap/SHELL
    var aim=foe.p+foe.v*flight
    var side=signf(Vector2.from_angle(s.dir).cross(dir))
    var near=s.p.distance_squared_to(g.player.p)<420.
    for i in guns:
        var gun=g.battery.port(2+i,side).rotated(s.dir)*s.size
        var from=s.p+gun
        var to=aim+Vector2.from_angle(foe.dir)*(i-(guns-1)*.5)*foe.size*1.1+Vector2(g.rng.randf_range(-.9,.9),g.rng.randf_range(-.9,.9))
        var way=to-from
        var shot={"p":from,"start":from,"muzzle":from,"v":way.normalized()*SHELL,"good":mine,"life":1.,"damage":unit*(sting if mine else bite)*s.get("punch",1.)*force,
            "type":-1,"pierced":[],"age":0.,"duel":foe.id,"by":s.id}
        g.battery.trajectory(g,shot,.8*s.size+.3,.6*foe.size,maxf(1.,way.length()))
        g.shots.append(shot)
        if near and i%2==0:
            g.effect(from,"gun")
            g.effects[-1].merge({"axis":way.normalized(),"enemy":not mine,"escort":mine,"pitch":1.1,"weight":.9 if guns>2 else .75})
            # Powder smoke that stays over the line for a few seconds.
            if g.mode=="play":g.artillery.fire.feed(s.id*7+i,g.to3(from+way.normalized()*.9,.45*s.size),1.05,0.,.85)

# Runs before combat.gd moves the shells. It leaves those with "duel" alone.
func shells(g,dt):
    var began=Time.get_ticks_usec()
    for i in range(g.shots.size()-1,-1,-1):
        var shot=g.shots[i]
        if not shot.has("duel"):
            if not shot.good and not shot.has("arrow") and shot.life>0. and shelter(g,shot,dt):g.shots.remove_at(i)
            continue
        shot.life-=dt
        shot.age+=dt
        shot.p+=shot.v*dt
        if shot.life>0.:continue
        g.shots.remove_at(i)
        land(g,shot)
    settle(g,began)

func land(g,shot):
    var at=shot.get("end_at",shot.p)
    var victim=ships.get(shot.duel)
    if victim!=null and victim.hp>0:
        var local=(at-victim.p).rotated(-victim.dir)/victim.size
        if absf(local.x)<3.4 and absf(local.y)<1.9:
            wound(g,victim,shot.damage,at,shot.v.normalized())
            return
    if at.distance_squared_to(g.player.p)<420.:
        g.effect(at,"spout")
        g.effects[-1].merge({"axis":shot.v.normalized(),"steep":shot.get("slope",.52),"caliber":.7})

# An enemy shell on its way to the player, and an ally in between.
func shelter(g,shot,dt):
    var step=shot.v*dt
    for b in rows:
        if not b.has("ally") or b.hp<=0 or b.p.distance_squared_to(shot.p)>16.:continue
        if g.battery.contact(b,shot.p,step)>1.:continue
        wound(g,b,unit*bite,shot.p,shot.v.normalized())
        return true
    return false

func wound(g,ship,amount,at,axis):
    var mine=ship.has("ally")
    if not mine:
        if ship.hp<ship.max*SPARE:amount*=.4
        # A flagship is not won by others.
        if ship.has("flagship"):amount=minf(amount,maxf(0.,ship.hp-ship.max*.15))
    if amount<=0.:return
    ship.hp-=ceili(amount)
    ship.flash=maxf(ship.flash,.10)
    if at.distance_squared_to(g.player.p)<420.:
        g.effect(at,"hit")
        g.impact(ship,at,axis,-1)
    if ship.hp<=0:sink(g,ship)

# A ship that somebody else sent down: the same end as any, but nothing of it is the player's.
func sink(g,ship):
    ship.hp=0
    g.r.fallen=g.r.get("fallen",0)+1
    g.battery.wave(g,ship.p,1.2)
    for k in 2:
        g.effect(ship.p+Vector2.from_angle(ship.dir+k*2.4)*ship.size*(.7+.55*k),"blast" if k==0 else "burst")
        g.effects[-1].t=-.12-.26*k
    g.tides.remember_ship(g,ship)
    if ship.p.distance_to(g.player.p)<16.:g.powder.emit(g,"break",ship.p,-12.,1.1,.34)

# --- what tells the sides apart ---------------------------------------------------------
# Every enemy flies sails of one colour, allies fly theirs over a pale ring on the water.
var hostile_sail=Color("c4202a")
const AMBER=Color("ffcc1a")
const CRIMSON=Color("c4202a")
# The enemy flies red, or amber against a captain whose own sails are red, pink or orange. Friends are always blue.
func choose_sail(mine):
    hostile_sail=AMBER if mine.s>.6 and mine.h<.075 or mine.s>.3 and mine.h>.88 else CRIMSON
func hostile_tone():return Color("ffb21c") if hostile_sail==AMBER else Color("f0503c")

# Light hulls. A fleet on the screen needs a third of the triangles of each ship: what is too small to see from here is left out.
# art/light.json holds one bit for every triangle of a hull, made by tools/light_fleet.py. The corners stay shared with the full hull.
static var thin={}
static var bits={}
static func light(models,look):
    if thin.has(look):return thin[look]
    if bits.is_empty():bits=JSON.parse_string(FileAccess.get_file_as_string("res://art/light.json"))
    var full=models.make_mesh(look)
    thin[look]=full
    if not bits.has(look):return full
    var mask=Marshalls.base64_to_raw(bits[look])
    var data=full.surface_get_arrays(0)
    var index:PackedInt32Array=data[Mesh.ARRAY_INDEX]
    if mask.size()!=ceili(index.size()/24.):return full
    var kept=PackedInt32Array()
    # Whole runs are copied at once.
    var many=index.size()/3
    var from=-1
    for i in many:
        var on_it=(mask[i>>3]>>(i&7))&1
        if on_it and from<0:from=i
        elif not on_it and from>=0:
            kept.append_array(index.slice(from*3,i*3))
            from=-1
    if from>=0:kept.append_array(index.slice(from*3,many*3))
    data[Mesh.ARRAY_INDEX]=kept
    var mesh=ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
    mesh.custom_aabb=full.get_aabb()
    thin[look]=mesh
    return mesh
func draw(g):
    if not on or g.mode not in ["play","pause","result"]:return
    for b in g.r.boats:
        if b.has("ally") and g.views.has(b.id) and not g.views[b.id].has("dressed"):dress(g,b,g.views[b.id])
        if b.has("ally") and g.views.has(b.id) and b.look.begins_with("tier_clock"):g.craft.run(g,g.views[b.id].node)
    for e in g.enemies:
        if not g.views.has(e.id) or g.views[e.id].has("dressed") or not g.views[e.id].has("enlisted"):continue
        g.views[e.id].dressed=true
        # All eyes are on the flagship: it alone keeps every plank.
        if not e.has("flagship"):g.views[e.id].node.mesh=light(g.models,e.faction)
        if e.has("hull"):e.faction=wreck_of(e.faction)
        var tone=e.get("sail",hostile_sail)
        g.views[e.id].node.material_override.set_shader_parameter("livery",Vector4(tone.r,tone.g,tone.b,1.))

# Not every tier of every hull has its broken pieces. The nearest of its kind stands in once it goes down.
static func wreck_of(look):
    for step in [0,-1,1,-2,2,-3,3]:
        var near=look.left(-1)+str(look.right(1).to_int()+step)
        if ResourceLoader.exists("res://art/wreck_%s_0.res"%near):return near
    return "tier_iron_3"

func dress(g,b,view):
    view.dressed=true
    g.craft.still(g,view.node,b.look)
    b.faction=wreck_of(b.look)
    var node=view.node
    node.mesh=light(g.models,b.look)
    g.models.throw_shade(node,b.look)
    var mat=node.material_override
    mat.set_shader_parameter("rig_mask",7)
    mat.set_shader_parameter("foe",0.)
    var tone=b.get("sail",null)
    mat.set_shader_parameter("livery",Vector4(1.,1.,1.,99.) if tone==null else Vector4(tone.r,tone.g,tone.b,1.))
    view.mirror.material_override.set_shader_parameter("atlas",load("res://art/mirror_%s.png"%b.look))

# They strike their colours: white sails.
func surrender(g):
    for e in g.enemies:
        if e.has("yielded") and g.views.has(e.id) and g.views[e.id].has("dressed"):
            g.views[e.id].node.material_override.set_shader_parameter("livery",Vector4(.96,.96,.92,1.))

func marks(g,feel):
    if not on:return
    for e in g.enemies:
        # The flagship lies in a double ring of gold that nothing else has.
        if e.has("flagship") and e.hp>0:
            for k in 2:feel.put(e.p,Vector2.from_angle(e.dir),Vector2(9.+1.5*k,5.4+1.5*k)*e.size,Color(5.,1.,-1.,.85-.35*k),Color(Color("ffcf5a"),.10*(1-k)))
    for b in g.r.boats:
        if not b.has("ally") or b.hp<=0 or b.p.distance_squared_to(g.player.p)>625.:continue
        feel.put(b.p,Vector2.from_angle(b.dir),Vector2(8.4,4.8)*b.size,Color(5.,1.,-1.,.78),Color(Color("7fe0ff"),.07))
