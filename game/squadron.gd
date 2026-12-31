extends RefCounted
# Assign stations in world coordinates, not references to ship dictionaries.
# Orders can therefore survive a mid-volley autosave without circular links.
func plan(g):
    var r=g.r
    if r.intro or r.n<9 or r.get("orders_at",0.)>r.time:return
    r.orders_at=r.time+1.35
    var ships=[]
    var leader=null
    var first=null
    for e in g.enemies:
        e.erase("station")
        if e.hp<=0:continue
        if e.boss:leader=e
        if e.role in [3,4,8] and first==null:first=e
        if e.role in [0,1,3,4,6,8] and not e.boss and not e.has("bullion"):ships.append(e)
    if leader==null:leader=first
    if ships.size()<2:return
    var p=g.player.p
    var course=g.player.v.normalized() if g.player.v.length()>1. else Vector2.from_angle(g.player.dir)
    var crossing=p+g.player.v.limit_length(7.)*.96
    var wounded=ships.filter(func(o):return o.hp<o.max*.28)
    var disengage=wounded.size()>=2 and r.time>=r.get("rally_after",0.)
    if disengage:
        r.rally_after=r.time+12.
        var away=p.direction_to(wounded[0].p)
        var rally=g.constrain(p+away*13.,1.7)
        for j in mini(3,wounded.size()):
            wounded[j].rally=rally+away.orthogonal()*(j-1)*3.1
            wounded[j].fall_back=r.time+3.6
    var guard=0
    var wing=0
    for e in ships:
        if e.get("fall_back",0.)>r.time:
            e.station=e.rally
        elif leader!=null and e.id!=leader.id and guard<2 and e.p.distance_to(leader.p)<13.:
            var axis=leader.p.direction_to(p)
            e.station=leader.p+axis*minf(4.1,p.distance_to(leader.p)*.45)+axis.orthogonal()*(-2.3 if guard==0 else 2.3)
            guard+=1
        elif wing<4 and e!=leader and e.p.distance_to(p)>6.:
            if wing<2:e.station=crossing+course.orthogonal()*(4.8 if wing==0 else -4.8)
            else:e.station=p+course.rotated(2.31 if wing==2 else -2.31)*7.4
            wing+=1
        if e.has("station"):e.station=g.constrain(e.station,1.4)

func steer(g,e,base):
    if not e.has("station") or g.r.time>g.r.get("orders_at",0.)+.1:return base
    var offset=e.station-e.p
    if offset.length_squared()<1.:return base
    var backing=e.get("fall_back",0.)>g.r.time
    return base.lerp(offset.normalized(),.89 if backing else .68)
