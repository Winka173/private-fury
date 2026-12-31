extends RefCounted
# Hull stations from tools/fleet.py, with the gun deck centred on local X.
const HALF=[Vector2(-3.08,.48),Vector2(-2.8,.704),Vector2(-2.47,.87),Vector2(-2.08,.972),Vector2(-1.77,1.005),Vector2(-1.34,1.04),Vector2(-.62,1.064),Vector2(0,1.06),Vector2(.87,1.02),Vector2(1.54,.932),Vector2(2.07,.778),Vector2(2.48,.60),Vector2(2.81,.38),Vector2(3.06,.175),Vector2(3.22,.018)]
const ORDER=[3,4,2,5,1,6,0,7]
var polygon=PackedVector2Array()

func _init():
    for v in HALF:polygon.append(v)
    for j in range(HALF.size()-1,-1,-1):polygon.append(HALF[j]*Vector2(1,-1))

func width(x):
    for i in range(1,HALF.size()):
        if x<=HALF[i].x:return lerpf(HALF[i-1].y,HALF[i].y,inverse_lerp(HALF[i-1].x,HALF[i].x,x))
    return .018

func port(index,side):
    var x=-1.83+.486*index
    return Vector2(x,side*(width(x)+.146))

# The player's ship spaces its guns by how many it carries. Slot to local X.
var rig={}
func deck(index,side):
    var x=rig.get(int(index),-1.83+.486*index)
    return Vector2(x,side*(width(x)+.146))

func set_rig(xs):
    rig={}
    for i in xs.size():rig[ORDER[i]]=xs[i]

# Swept chord against the hull, in its instantaneous heading. Reverse chord for exit damage.
func contact(ship,origin,step):
    var v=step.rotated(-ship.dir)/ship.size
    var p=(origin-ship.p).rotated(-ship.dir)/ship.size
    if ship.has("keel"):
        p.x/=ship.keel
        v.x/=ship.keel
        p.y/=ship.get("beam",1.)
        v.y/=ship.get("beam",1.)
    if absf(p.y)>1.07+absf(v.y) or absf(p.x)>3.23+absf(v.x):return 2.
    if Geometry2D.is_point_in_polygon(p,polygon):return 0.
    var best=2.
    var a=polygon[-1]
    for b in polygon:
        var edge=b-a
        var den=v.cross(edge)
        if absf(den)>.000001:
            var t=(a-p).cross(edge)/den
            var u=(a-p).cross(v)/den
            if t>=0. and t<=1. and t<best and u>=0. and u<=1.:best=t
        a=b
    return best

func exit_point(ship,p,axis):
    var reverse=-axis*ship.size*7.
    var t=contact(ship,p-reverse,reverse)
    return p+reverse*(t-1.) if t<=1. else p

func lock(g,reach):
    var candidate=null
    var best=reach
    for e in g.enemies:
        if e.hp<=0 or (e.role==7 and g.buff("dive"+str(e.id))) or (e.boss and g.buff("boss_guard"+str(e.id))):continue
        var dist=g.player.p.distance_to(e.p)
        if dist>reach:continue
        if e.id==g.r.get("mark",-1):
            dist*=.54 if e.hp<=e.max*.32 else .8
        if dist<best:
            best=dist
            candidate=e
    return candidate

func complement(g,b):
    if b.has("armament"):return b.armament
    if b.id==g.player.id:return g.Book.arms(g.d.hull,g.d.rank[g.d.hull])
    if b.role==-1:
        if b.slot<0:return Vector2i.ZERO
        return Vector2i(1,2) if b.slot%2==0 else Vector2i(2,1)
    if b.model.begins_with("beast"):return Vector2i.ZERO
    if b.boss:return Vector2i(8,4)
    return [Vector2i(2,1),Vector2i(1,3),Vector2i(0,0),Vector2i(0,2),Vector2i(4,2),
        Vector2i(0,1),Vector2i(0,2),Vector2i.ZERO,Vector2i(3,2),Vector2i.ZERO][b.role]

# Stratified lanes across the silhouette, shuffled per volley. The private
# random stream is serialized with the voyage, separate from loot and crits.
var dispersion=RandomNumberGenerator.new()
func random_unit(g):
    if g.r.has("aim_state"):dispersion.state=g.r.aim_state
    else:dispersion.seed=g.rng.state
    var roll=dispersion.randf()
    g.r.aim_state=dispersion.state
    return roll

func shuffle(g,items):
    for i in range(items.size()-1,0,-1):
        var k=mini(i,int(random_unit(g)*(i+1)))
        var tmp=items[k]
        items[k]=items[i]
        items[i]=tmp

func lanes(g,total):
    var result=[]
    for i in total:
        result.append(2.*(i+.15+.7*random_unit(g))/total-1.)
    shuffle(g,result)
    return result

func aim_offset(origin,target,lane):
    var crossrange=origin.direction_to(target.p).orthogonal()
    var extent=1.24
    if not target.has("kind") and not target.model.begins_with("beast"):
        var local=crossrange.rotated(-target.dir)
        extent=(local*Vector2(2.78,.88)).length()
    return crossrange*lane*extent*target.size

func plan(g,target,power,branch):
    var r=g.r
    var b=g.player
    r.mark=target.id
    var local=b.p.direction_to(target.p).rotated(-b.dir)
    var broad=smoothstep(.46,.87,absf(local.y))
    var upgraded=g.evolved(0)
    var ports=complement(g,b).x
    var count=1+roundi(broad*(ports-1))
    var total=power*(1.+broad*(.12+.043*ports))*(3. if upgraded else 1.)
    var delay=0.
    r.battery=[]
    var available=ORDER.slice(0,ports)
    var lost=b.get("lost_port",Vector2(-10,0))
    if lost.y==signf(local.y) and ports>1:available.erase(int(lost.x))
    shuffle(g,available)
    var zones=lanes(g,mini(count,available.size()))
    for j in zones.size():
        var slot=available[j] if broad>.02 else (-1 if local.x>0 else -2)
        if j>0:
            # Derive timing from the shuffled ports without consuming targeting RNG.
            var pattern=absi(available[j]*13+available[j-1]*5+target.id)
            delay+=.026 if j==2 and pattern%4==1 else .064+.065*(pattern%11)/10.
        r.battery.append({"at":r.time+delay,"id":target.id,"slot":slot,"side":signf(local.y),"power":total/count,
            "type":branch,"lane":zones[j],"height":.32+.54*random_unit(g),"first":j==0,"last":j==count-1,"weight":1.+.055*g.level(0)+.26*broad})
    if r.battery:r.battery[-1].last=true
    advance(g)

func advance(g):
    var r=g.r
    if not r.get("battery",[]):return
    while r.battery and r.battery[0].at<=r.time+.00001:
        var order=r.battery.pop_front()
        var b=g.player
        var aim=null
        for e in g.enemies:
            if e.id==order.id and e.hp>0:aim=e
        if not aim:
            for site in r.sites:
                if order.id==site.id and g.bastions.available(g,site):aim=site
        if not aim:
            r.battery.clear()
            return
        var slot=order.slot
        var port_xy=port(slot,order.side) if slot>=0 else Vector2(3.12 if slot==-1 else -3.05,0.)
        if b.model=="wood" and slot==-1:port_xy.x=2.01
        var origin=b.p+port_xy.rotated(b.dir)*b.size
        var offset=aim_offset(origin,aim,order.get("lane",0.))
        # Fix the firing solution once. Error grows in range and bearing, not in hit probability.
        var span=maxf(1.,origin.distance_to(aim.p))
        var distant=smoothstep(8.,19.,span)
        var scatter=RandomNumberGenerator.new()
        scatter.seed=hash([order.at,order.id,slot,origin])
        var bearing=scatter.randf_range(-.065,.065)*distant
        var range_error=scatter.randf_range(-2.12,2.12)*distant
        var high=slot>=0 and span>10. and not r.intro and scatter.randf()<.13*smoothstep(10.,14.,span) and not aim.has("kind") and not aim.model.begins_with("beast")
        var lead=g.lead(origin,aim,g.SHELL_SPEED,offset)
        var axis=lead.rotated(bearing+order.get("spread",0.))
        # Never shoot back through our own hull when a close target crosses the bow.
        if slot>=0 and axis.rotated(-b.dir).y*order.side<-.12 and origin.distance_to(aim.p)>1.4:
            r.battery.clear()
            return
        if span<1.4 and axis.dot(b.p.direction_to(aim.p))<0.:axis=b.p.direction_to(aim.p)
        g.fire(b.p,axis,true,order.power,order.type,g.SHELL_SPEED,null,origin)
        var shot=g.shots[-1]
        b.kick_x=port_xy.x
        var h0=b.size*(1.075+.032*port_xy.x*port_xy.x if slot>=0 else 1.08)
        var h1=order.get("height",.68)*aim.size
        var velocity=Vector2.ZERO if aim.ice>0. or g.buff("freeze") else aim.v
        var gap=aim.p+offset-origin
        var intercept=gap.length()
        for k in 3:intercept=(gap+velocity*intercept/g.SHELL_SPEED).length()
        high=high and intercept>10.
        var distance=intercept
        if aim.has("kind"):
            shot.wall=aim.p
            h1=aim.size*2.34
        elif not aim.model.begins_with("beast"):
            if high:
                h1=aim.size*scatter.randf_range(1.85,3.72)
            else:
                var chord=(lead-velocity/g.SHELL_SPEED)*(intercept+4.)
                var entry=contact(aim,origin,chord)
                if entry<=1.:distance=maxf(.6,entry*(intercept+4.))
        trajectory(g,shot,h0,h1,maxf(.6,distance+range_error),high)
        g.effects[-1].last_gun=order.last
        g.effects[-1].h=shot.h0
        g.effects[-1].weight=order.weight
        if order.last:r.ram_at=r.time+maxf(.12,r.reload[0]*.39)
        b["port_"+str(slot)+"_"+str(int(order.side))]=r.time

# A single parabola drives display, contact height and the submerged endpoint.
func trajectory(g,s,h0,h1,d,high=false):
    # Height above the chord is proportional to flight time squared. A
    # minimum arch at point blank made short shots look like mortar rounds.
    var lift=lerpf(.004*d*d,minf(.008*d*d+.026*d,3.3),smoothstep(7.,15.,d))
    if high:lift*=.55
    var rise=h1-h0+4.*lift
    var root=(rise+sqrt(rise*rise+16.*lift*h0))/(8.*lift)
    s.h0=h0
    s.h1=h1
    s.arc_length=d
    s.lift=lift
    s.high_arc=high
    var reach=d*root
    s.slope=(8.*lift*root-rise)/d
    s.end_at=s.start+s.v.normalized()*reach
    s.life=reach/s.v.length()
    # A low round can bite into a cliff. Find the first part of the island below the arc.
    var ray=s.v.normalized()
    for isle in g.islands:
        var center=Vector2(isle[0],isle[1])
        var delta=center-s.start
        var radius=isle[2]*.86
        var along=delta.dot(ray)
        if along<=0. or along-radius>=reach or delta.length_squared()<radius*radius:continue
        if s.has("wall") and center.distance_to(s.wall)<isle[2]+.3:continue
        var half_sq=radius*radius-pow(delta.cross(ray),2.)
        if half_sq<=0.:continue
        var edge=along-sqrt(half_sq)
        if edge>=reach:continue
        var far=minf(reach,along+sqrt(half_sq))
        var cliff=1.93 if isle[3] in ["port","village","lagoon"] else .54
        if altitude(s,edge)>cliff:
            if altitude(s,far)>cliff:continue
            var top=far
            for k in 7:
                var mid=(edge+top)*.5
                if altitude(s,mid)>cliff:edge=mid
                else:top=mid
            edge=top
        reach=edge
        s.end_at=s.start+ray*reach
        s.life=reach/s.v.length()
        s.rock=true

# The area ability keeps its fuse, but uses the actual distance of each
# shell from its firing port, including the fan of short and long shots.
func salvo_lift(distance):
    return minf(.0105*distance*distance,4.1)

func salvo_slope(distance,t):
    return (4.*salvo_lift(distance)*(1.-2.*t)-1.1)/maxf(.001,distance)

func altitude(s,x):
    var u=x/s.arc_length
    return maxf(0.,lerpf(s.h0,s.h1,u)+s.get("lift",clampf(s.arc_length*.065,.18,1.46))*4.*u*(1.-u))

func height(s):
    return altitude(s,s.p.distance_to(s.start))

# Lookup in hull coordinates, independent of zoom, team or the lethal flag.
const OAK=0
const CANVAS=5
const IRON=6
const GLASS=7
const WATERLINE=8
const SPAR=9
const DECK=10
const MAGAZINE=11

func material_at(ship,p):
    if ship.model.begins_with("beast"):return 4
    if p.y<.43:return WATERLINE
    if p.y>1.63:
        if absf(p.z)<.15:
            var masts=[-.45] if ship.model=="wood" else ([.734] if ship.model=="galley" else [-1.8,-.24,1.57])
            for x in masts:
                if absf(p.x-x)<.27:return SPAR
        if p.x< -2.21 and p.y<2.21 and ship.model not in ["wood","galley"]:return GLASS
        return CANVAS
    if p.x< -2.21 and p.y>1.01 and ship.model not in ["wood","galley"]:return GLASS
    if p.y>.855:return DECK
    if absf(p.x)<.73 and (ship.has("magazine") or ship.get("cooked",false)):return MAGAZINE
    if ship.model!="wood" and absf(p.x)<2. and absf(p.z)>.72:
        var i=clampi(roundi((p.x+1.83)/.486),0,7)
        if absf(p.x-port(i,1.).x)<.147 and absf(p.y-.54-.03*p.x*p.x)<.113:return IRON
    return OAK

func mark(ship,point,height):
    var local=(point-ship.p).rotated(-ship.dir)/ship.size
    var cut=Vector3(local.x,height/ship.size,local.y)
    if not ship.has("scars"):ship.scars=[]
    if ship.scars.size()>=5:ship.scars.pop_front()
    ship.scars.append(cut)
    if not ship.has("ignition") or ship.get("smolder",0.)<.045:ship.ignition=cut
    if height<ship.size*.83:ship.leak=cut
    if cut.y<1.13 and ship.hp<=ship.max*.52 and not ship.has("lost_port") and not ship.model.begins_with("beast"):
        ship.lost_port=Vector2(clampi(roundi((local.x+1.83)/.486),0,7),1 if local.y>=0 else -1)
    return cut

func wave(g,p,strength):
    for ship in g.enemies:
        if ship.hp<=0:continue
        var dist=ship.p.distance_to(p)
        if dist>6.5:continue
        var push=p.direction_to(ship.p)*strength*(1.-dist/6.5)
        ship.swell=ship.get("swell",Vector2.ZERO)+push*(.23 if ship.boss else .54/ship.size)
    for item in g.r.loot:
        if item.p.distance_squared_to(p)<30.:item.p=g.constrain(item.p+p.direction_to(item.p)*strength*.54,.04)

func drift(g,ship,dt):
    if not ship.has("swell"):return
    var drag=exp(-dt*4.)
    ship.p=g.constrain(ship.p+ship.swell*(1.-drag)*.25,ship.size)
    ship.swell*=drag
    if ship.swell.length_squared()<.001:ship.erase("swell")

