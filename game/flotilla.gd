extends RefCounted
# Only plain state is kept in the voyage. Negative IDs never collide with enemy IDs.
const SALVAGER=-1

func outfit(g):
    var r=g.r
    if not r.has("boats"):r.boats=[]
    var count=g.ally_count() if g.level(7) or r.pact==1 else 0
    for b in r.boats.duplicate():
        if b.slot>=count or (b.slot==SALVAGER and g.d.clear<6):r.boats.erase(b)
    for slot in range(SALVAGER if g.d.clear>=6 else 0,count):
        var id=-2-slot
        if r.boats.any(func(b):return b.id==id):continue
        var angle=g.player.dir+[1.55,-1.55,.18,3.14][slot]
        var p=g.player.p
        for trial in 12:
            var candidate=g.player.p+Vector2.from_angle(angle+trial*.53)*4.55
            if candidate.distance_to(g.constrain(candidate,1.12))>.01:continue
            if r.boats.any(func(b):return candidate.distance_to(b.p)<2.8):continue
            p=candidate
            break
        if p==g.player.p:p=g.constrain(p+Vector2.from_angle(angle)*4.55,1.)
        r.boats.append({"id":id,"slot":slot,"model":"wood" if slot==SALVAGER else "azure",
            "size":.295 if slot==SALVAGER else .37,"p":p,"dir":g.player.dir,"v":Vector2.ZERO,
            "side":1 if slot%2==0 else -1,"phase":angle,"goal":p,"target":0,"next":0.,
            "reload":.28+.43*slot,"returning":false,"flash":0.,"ice":0.,"burn":0.,
            "role":-1,"boss":false,"hp":1,"max":1})

func choose_enemy(g,b):
    var best=null
    var score=INF
    var reach=12. if g.r.fog or g.buff("mist") else 18.
    for e in g.enemies:
        if e.hp<=0 or (e.role==7 and g.buff("dive"+str(e.id))):continue
        var distance=b.p.distance_to(e.p)
        if distance>reach or e.p.distance_to(g.player.p)>22.:continue
        var cost=distance+e.p.distance_to(g.player.p)*.25
        if b.target==e.id:cost-=2.3
        if e.rush>0.:cost-=3.
        for other in g.r.boats:
            if other.id!=b.id and other.target==e.id:cost+=8.
        if cost<score:
            best=e
            score=cost
    b.target=best.id if best else 0
    return best

func decide(g,b):
    var r=g.r
    var home=g.player.p
    var distance=b.p.distance_to(home)
    if distance>13.:b.returning=true
    elif distance<6.5:b.returning=false
    var axis=Vector2.from_angle(g.player.dir)
    var cruising=smoothstep(.65,3.6,g.player.v.length())
    var clearance=10.
    for island in g.islands:
        var delta=Vector2(island[0],island[1])-home
        if absf(delta.dot(axis)-2.)<island[2]+3.:
            clearance=minf(clearance,absf(delta.cross(axis))-island[2])
    var narrow=(1.-smoothstep(3.,7.,clearance))*cruising
    var course=Vector2.from_angle(b.phase+r.time*.14*b.side)
    var offset=axis.orthogonal()*b.side*4.87-axis*(2.25+1.67*maxi(0,b.slot))
    var line=-axis*(5.8+3.33*(b.slot+1))
    var wedge=(course*5.35).lerp(offset,cruising).lerp(line,narrow)
    b.goal=home+g.player.v*.26+wedge
    if b.returning:
        b.target=0
        b.goal=home+g.player.v*.4+wedge.limit_length(4.5)
        return
    if b.slot==SALVAGER:
        var cost=INF
        for item in r.loot:
            var dist=item.p.distance_to(home)
            if item.get("towed",false) or dist<3.9 or dist>11.5:continue
            var weight=b.p.distance_to(item.p)-(3. if item.id>0 else 0.)
            if weight<cost:
                b.goal=item.p
                cost=weight
        return
    var e=choose_enemy(g,b)
    if e and narrow<.35:
        # Approach one flank, then cross the enemy's course at stand-off range.
        var radial=e.p.direction_to(b.p)
        var passage=radial.rotated(b.side*.82)*(8.6 if g.branch_of(7)==2 else 5.8)
        b.goal=home+(e.p+e.v*.44+passage-home).limit_length(10.)

func pilot(g,b,dt):
    var goal=g.constrain(b.goal,1.06)
    var wish=b.p.direction_to(goal)
    var distance=b.p.distance_to(goal)
    # Look ahead and take the nearer tangent around a reef.
    for island in g.islands:
        var gap=Vector2(island[0],island[1])-b.p
        var radius=island[2]+1.38
        if gap.length()>radius+3.5 or gap.dot(wish)<=0. or abs(gap.cross(wish))>radius:continue
        var side=sign(gap.cross(wish)) if abs(gap.cross(wish))>.1 else b.side
        wish=gap.normalized().rotated(side*1.59)
        break
    for other in g.r.boats+[g.player]:
        if other.id==b.id:continue
        var offset=b.p-other.p-other.v*.24
        var space=5.1 if other.id==g.player.id else 3.42
        if offset.length()<space:wish+=offset.normalized()*(space-offset.length())*1.18
    for foe in g.enemies:
        var delta=b.p-foe.p
        if delta.length_squared()<8.:wish+=delta.normalized()*(2.85-delta.length())
    var heading=wish.angle()
    g.turn_ship(b,heading,dt,2.28,6.4)
    # Match a moving flagship only when falling behind. Avoid rushing past a pickup.
    var gap=b.p.distance_to(g.player.p)
    var pace=4.35 if b.slot==SALVAGER else 3.85
    var cruise=lerpf(pace,maxf(pace,g.player.v.length()),smoothstep(4.8,9.,gap))
    cruise+=2.4*smoothstep(8.,14.,gap)
    var speed=minf(cruise,distance*1.21)*clampf(.52+.48*cos(heading-b.dir),.14,1.)
    b.v=b.v.lerp(Vector2.from_angle(b.dir)*speed,1.-exp(-dt*2.75))
    var next=b.p+b.v*dt
    for other in g.r.boats+[g.player]:
        if other.id==b.id:continue
        var safe=(other.size+b.size)*3.04+.21
        if next.distance_squared_to(other.p)<safe*safe:
            next=other.p+other.p.direction_to(next)*safe
    b.p=g.navigate(b,next)

func update(g,dt):
    outfit(g)
    var r=g.r
    for b in r.boats:
        if r.time>=b.next:
            decide(g,b)
            b.next=r.time+.22+.023*b.slot
        pilot(g,b,dt)
        if b.slot==SALVAGER:
            r.companion=b.p
            continue
        b.reload-=dt*(2. if g.buff("fury") else 1.)*(1.+r.syn[4]*.09)
        if not b.target:continue
        var enemy=null
        for e in g.enemies:
            if e.id==b.target and e.hp>0:enemy=e
        if not enemy:continue
        g.archery.volley(g,b,enemy,dt)
        if b.has("support") and r.time>=b.support:
            b.erase("support")
            g.fire(b.p,g.lead(b.p,enemy,16.,g.battery.aim_offset(b.p,enemy,b.get("support_lane",.5))),true,b.gun_power,b.shot_kind,16.,b)
        if b.reload>0.:continue
        var lv=g.level(7)
        var branch=g.branch_of(7)
        var damage=g.strength()*(1.+r.stats[5]*.01)*(2.5 if r.pact==0 else 1.)
        damage*=(1.+.25*(lv-1))*r.power[7]*(1.8 if g.evolved(7) else 1.)
        var guns=g.battery.complement(g,b).x
        var lanes=g.battery.lanes(g,guns)
        if guns>1:b.support_lane=lanes[1]
        var dir=g.lead(b.p,enemy,16.,g.battery.aim_offset(b.p,enemy,lanes[0]))
        b.gun_power=(95 if branch==2 else 52)*damage/guns
        b.shot_kind=2 if branch==2 else -1
        g.fire(b.p,dir,true,b.gun_power,b.shot_kind,16.,b)
        if guns>1:b.support=r.time+.168
        b.reload=(3.76+.09*b.slot)/(1.+lv*.0625)
        if b.slot==0 and (branch==1 or g.combo(7)):g.heal(7 if branch==1 else 3)
        r.assists+=1
        if r.assists>=75:g.secret(3)

