extends RefCounted
# Solid ships. Every hull is a convex outline that follows its real length and
# beam. Contacts are found along the path of the step, pushed apart by mass and
# answered with an impulse at the point that touched.
const Fleet=preload("res://fury/fleet_data.gd")
# Waterline reach of each drawn hull: stern, stem and half beam, armour and rubbing
# strakes included, measured below the rail. Order as in fleet_data.NAME.
const STERN=[3.15,3.4,2.84,2.92,3.02,3.15,2.98,3.15,3.16,3.04,3.28,3.22,2.86,3.29,2.77,3.53,3.28,3.35,2.77,2.98,3.12,3.08,3.12,3.05,3.05]
# The last metre of the saw ship is blade. It is allowed to bite.
const NOSE=[3.19,3.82,3.29,3.06,3.3,3.19,3.61,3.58,3.24,3.33,3.06,3.08,3.06,3.22,3.06,3.49,3.06,4.1,3.06,3.06,3.44,3.16,3.36,3.15,3.02]
const SIDE=[1.25,1.04,1.44,1.6,1.35,1.38,.86,1.61,1.25,1.1,1.21,1.19,1.17,1.62,1.8,1.22,1.36,.71,1.44,1.23,1.32,1.3,1.15,1.33,1.54]
const COMMON=[3.1,3.24,1.16]
const Foes=preload("res://fury/foes.gd")
const SLOP=.012
const ROUNDS=14
var shapes={}
var bodies=[]
var last={}
var normal=Vector2.RIGHT
var depth=0.
var touching=0
var cost=0
# Full shape tests in one step. Past the budget only the player's own contacts go on;
# a heap of enemies finishes untangling on the next step, unless hulls still sit deep in each other.
const BUDGET=96
const DEEP=.05
var tests=0
var peak_tests=0

func outline(stern,nose,side,size):
    var key=Vector4(stern,nose,side,size)
    if shapes.has(key):return shapes[key]
    var half=[Vector2(-stern,.54),Vector2(-stern*.74,.90),Vector2(-stern*.19,1.),Vector2(nose*.46,.91),Vector2(nose*.77,.58)]
    var points=PackedVector2Array()
    for v in half:points.append(Vector2(v.x,-v.y*side)*size)
    points.append(Vector2(nose,0.)*size)
    for j in range(half.size()-1,-1,-1):points.append(Vector2(half[j].x,half[j].y*side)*size)
    var faces=PackedVector2Array()
    var offsets=PackedFloat32Array()
    for j in points.size():
        var edge=points[(j+1)%points.size()]-points[j]
        var out=Vector2(edge.y,-edge.x).normalized()
        faces.append(out)
        offsets.append(out.dot(points[j]))
    var native=ConvexPolygonShape2D.new()
    native.points=points
    var shape={"native":native,"points":points,"faces":faces,"offsets":offsets,"reach":(maxf(stern,nose)+.15)*size}
    if shapes.size()>90:shapes.clear()
    shapes[key]=shape
    return shape

func index_of(name_of):
    return Fleet.NAME.find(name_of.trim_prefix("tier_").get_slice("_",0))

func form(i):
    return [STERN[i],NOSE[i],SIDE[i]] if i>=0 else COMMON

func body(g,ship,rank):
    var b={"ship":ship,"rank":rank,"angle":ship.dir,"p":ship.p,"moves":0}
    if ship.model.begins_with("beast"):
        b.round=ship.size*2.1
        b.native=CircleShape2D.new()
        b.native.radius=b.round
        b.reach=b.round
        b.mass=ship.size*ship.size*4.4
    elif ship.get("cut_for",0.)==ship.size:
        # In a fleet nobody changes hull: the outline is looked up once.
        var f=ship.cut_form
        b.shape=ship.cut_shape
        b.native=b.shape.native
        b.reach=b.shape.reach
        b.mass=ship.size*ship.size*(f[0]+f[1])*f[2]*.125
    else:
        var f=Foes.FORM[ship.foe] if ship.has("foe") else form(g.pilot if ship.id==g.player.id else ship.form if ship.has("form") else (-1 if ship.role<0 else index_of(g.hull_of(ship))))
        b.shape=outline(f[0],f[1],f[2],ship.size)
        b.native=b.shape.native
        b.reach=b.shape.reach
        b.mass=ship.size*ship.size*(f[0]+f[1])*f[2]*.125
        if g.sides.on and ship.has("berth"):
            ship.cut_for=ship.size
            ship.cut_form=f
            ship.cut_shape=b.shape
    if ship.boss:b.mass*=3.
    elif rank==0:b.mass*=2.2
    elif rank==2 and not ship.has("ally"):b.mass*=.04
    b.inertia=b.mass*b.reach*b.reach*.30
    place(b)
    return b

func place(b):
    if b.has("round"):return
    b.poly=Transform2D(b.ship.dir,b.ship.p)*b.shape.points
    # Nobody turns while a step is being solved.
    if not b.has("out"):b.out=Transform2D(b.ship.dir,Vector2.ZERO)*b.shape.faces

func solid(g,ship):
    if ship.hp<=0 or ship.has("fort"):return false
    if ship.id==g.player.id:return not (g.buff("aloft") or g.buff("phantom"))
    if ship.get("behavior","")=="ghost" or ship.has("bubble"):return false
    if ship.has("dive_to") or (ship.role==7 and g.buff("dive"+str(ship.id))):return false
    if absf(ship.get("sunk",0.))>.4 or ship.get("fade",0.)>.5:return false
    return not (ship.get("ambush_until",0.)>g.r.time and ship.p.distance_to(g.player.p)>8.)

# The engine's own convex test. It reports the deepest pair of points, one on each hull.
func touch(a,b):
    if a.has("round") and b.has("round"):return overlap(a,b)
    var pairs=a.native.collide_and_get_contacts(Transform2D(a.ship.dir,a.ship.p),b.native,Transform2D(b.ship.dir,b.ship.p))
    if pairs.is_empty():return false
    depth=0.
    for i in range(0,pairs.size()-1,2):
        var gap=pairs[i]-pairs[i+1]
        var deep=gap.length()
        if deep<=depth:continue
        depth=deep
        normal=gap/deep
    if depth<.0005:return false
    if normal.dot(b.ship.p-a.ship.p)<0. and depth<minf(a.reach,b.reach)*.2:normal=-normal
    return true

# Overlap of two bodies, b shifted by an offset. Normal points from a to b.
func overlap(a,b,shift=Vector2.ZERO,pad=0.):
    if a.has("round") and b.has("round"):
        var gap=b.ship.p+shift-a.ship.p
        normal=gap.normalized() if gap.length()>.001 else Vector2.RIGHT
        depth=a.round+b.round-gap.length()
        return depth>-pad
    if a.has("round"):
        var hit=overlap(b,a,-shift,pad)
        normal=-normal
        return hit
    if b.has("round"):return dome(a,b.ship.p+shift,b.round,pad)
    var best=-INF
    var axis=Vector2.RIGHT
    var there=b.poly
    var spin=a.ship.p
    # Only sides that face the other hull can be the shortest way out.
    var way=b.ship.p+shift-a.ship.p
    for j in a.out.size():
        var n=a.out[j]
        if n.dot(way)<0.:continue
        var base=a.shape.offsets[j]+n.dot(spin-shift)
        var low=INF
        for q in there:
            var v=n.dot(q)
            if v<low:low=v
        low-=base
        if low>pad:return false
        if low>best:
            best=low
            axis=n
    var here=a.poly
    spin=b.ship.p
    for j in b.out.size():
        var n=b.out[j]
        if n.dot(way)>0.:continue
        var base=b.shape.offsets[j]+n.dot(spin+shift)
        var low=INF
        for q in here:
            var v=n.dot(q)
            if v<low:low=v
        low-=base
        if low>pad:return false
        if low>best:
            best=low
            axis=-n
    normal=axis
    depth=-best
    return true

func dome(a,p,radius,pad):
    if p.distance_to(a.ship.p)>a.reach+radius+pad:return false
    var inside=true
    var best=INF
    var near=p
    var poly=a.poly
    for j in poly.size():
        var k=(j+1)%poly.size()
        if a.out[j].dot(p-poly[j])>0.:inside=false
        var q=Geometry2D.get_closest_point_to_segment(p,poly[j],poly[k])
        var d=p.distance_squared_to(q)
        if d<best:
            best=d
            near=q
    best=sqrt(best)
    if best>.0001:normal=(near-p if inside else p-near)/best
    else:normal=a.ship.p.direction_to(p)
    depth=radius+(best if inside else -best)
    return depth>-pad

func along(b,n):
    if b.has("round"):return Vector2(b.ship.p.dot(n)-b.round,b.ship.p.dot(n)+b.round)
    var low=INF
    var high=-INF
    for q in b.poly:
        var v=n.dot(q)
        low=minf(low,v)
        high=maxf(high,v)
    return Vector2(low,high)

func close_to(g,a,b,pad):
    if not solid(g,a) or not solid(g,b):return false
    var one=body(g,a,0)
    var two=body(g,b,1)
    if a.p.distance_to(b.p)>one.reach+two.reach+pad:return false
    return overlap(one,two,Vector2.ZERO,pad)

func contact_point(a,b):
    if a.has("round"):return a.ship.p+normal*a.round
    if b.has("round"):return b.ship.p-normal*b.round
    var sum=Vector2.ZERO
    var total=0
    for patch in Geometry2D.intersect_polygons(a.poly,b.poly):
        for q in patch:
            sum+=q
            total+=1
    if total:return sum/total
    # Just touching: the corner of b that lies deepest in a, or the reverse.
    var best=INF
    for q in b.poly:
        if normal.dot(q)<best:
            best=normal.dot(q)
            sum=q
    return sum

# Remember where everything was before anyone moved this step.
func mark(g):
    last.clear()
    for ship in [g.player]+g.enemies+g.r.get("boats",[]):last[ship.id]=ship.p

func by_wreck(g,ship):
    for w in g.tides.debris:
        var far=5.*(ship.size+w.size)
        if w.pos.distance_squared_to(ship.p)<far*far:return true
    return false

# wrecks: only those that could touch a hulk.
func gather(g,wrecks=false):
    bodies.clear()
    if solid(g,g.player):bodies.append(body(g,g.player,0))
    # In a fleet, ships away from the captain are worked apart every other step.
    var near=100. if g.sides.on and g.sides.beat%2 else INF
    for e in g.enemies:
        if near<INF and e.p.distance_squared_to(g.player.p)>near:continue
        if wrecks and not by_wreck(g,e):continue
        if solid(g,e):bodies.append(body(g,e,1))
    for b in g.r.get("boats",[]):
        if near<INF and b.p.distance_squared_to(g.player.p)>near:continue
        # Boats pass over hulks.
        if wrecks and not b.has("ally"):continue
        if wrecks and not by_wreck(g,b):continue
        if solid(g,b):bodies.append(body(g,b,2))
    for i in g.sea_detail.cargo.size():
        var t=g.sea_detail.cargo[i]
        if t.origin.distance_to(g.player.p)>t.span+30.:continue
        var hulk=berth(t)
        hulk.ship.id=-900-i
        bodies.append(hulk)

# A king about to rise from mist or depth: ships over the spot drift aside, so nobody is thrown when he turns solid.
func make_room(g,e,dt):
    var king=body(g,e,1)
    for other in g.enemies:
        if other.id==e.id or not solid(g,other):continue
        var b=body(g,other,1)
        if e.p.distance_to(other.p)<king.reach+b.reach and overlap(king,b):shift(g,b,normal*minf(depth,dt*3.))

func solve(g,dt):
    var began=Time.get_ticks_usec()
    tests=0
    gather(g)
    touching=0
    var pairs=[]
    var spots=PackedVector2Array()
    var reach=PackedFloat32Array()
    for b in bodies:
        spots.append(b.ship.p)
        reach.append(b.reach+3.21)
    for i in bodies.size():
        var spot=spots[i]
        var far=reach[i]
        for j in range(i+1,spots.size()):
            # Too far whatever the step was: a shift of more than 4 does not count, see below.
            var wide=far+reach[j]
            if spot.distance_squared_to(spots[j])>wide*wide:continue
            var a=bodies[i]
            var b=bodies[j]
            var rel=(b.ship.p-last.get(b.ship.id,b.ship.p))-(a.ship.p-last.get(a.ship.id,a.ship.p))
            # Anything faster than this was set down elsewhere, it did not sail there.
            if rel.length()>4.:rel=Vector2.ZERO
            if a.ship.p.distance_to(b.ship.p)>a.reach+b.reach+rel.length()+2.4:continue
            pairs.append([a,b,rel,false,-1,-1])
    var deepest=0.
    for turn in ROUNDS:
        var moved=false
        # Whole rounds only: cut short, the same last pairs would starve. A hull that came up under others is worked free first.
        var tired=tests>=BUDGET and deepest<DEEP
        deepest=0.
        for pair in pairs:
            var a=pair[0]
            var b=pair[1]
            # Neither has moved since they were last found apart.
            if pair[4]==a.moves and pair[5]==b.moves:continue
            if tired and a.rank!=0:continue
            var found=false
            if turn==0 and pair[2].length()>.34:
                tests+=2
                found=sweep(a,b,pair[2])
            if not found:
                if a.ship.p.distance_to(b.ship.p)>a.reach+b.reach:
                    pair[4]=a.moves
                    pair[5]=b.moves
                    continue
                tests+=1
                found=touch(a,b)
            if not found or depth<=SLOP:
                pair[4]=a.moves
                pair[5]=b.moves
                continue
            moved=true
            deepest=maxf(deepest,depth)
            var n=normal
            var amount=depth
            if not pair[3]:
                pair[3]=true
                touching+=1
                respond(g,a,b,n,contact_point(a,b),dt)
                # A ship that went down under the blow no longer holds the other up.
                if a.ship.hp<=0 or b.ship.hp<=0:continue
            if a.ship.hp<=0 or b.ship.hp<=0:continue
            part(g,a,b,n,amount,turn)
        if not moved:break
    peak_tests=maxi(peak_tests,tests)
    cost=Time.get_ticks_usec()-began

# At rush speed a hull crosses a small ship in two steps. Walk the path.
func sweep(a,b,rel):
    var steps=ceili(rel.length()/.34)
    if overlap(a,b,-rel):return false
    for k in range(1,steps+1):
        if not overlap(a,b,-rel*(1.-float(k)/steps)):continue
        depth=along(a,normal).y-along(b,normal).x
        return depth>0.
    return false

func part(g,a,b,n,amount,turn):
    amount+=.002
    # Mass decides first. A small ship squeezed between two big ones needs both to yield.
    var share=lerpf(a.mass/(a.mass+b.mass),.5,clampf((turn-1)*.3,0.,1.))
    var done=shift(g,b,n*amount*share).dot(n)
    var left=amount-done
    if left<=0.:return
    left+=shift(g,a,-n*left).dot(n)
    # The heavier one is against a shore. The other gives way after all.
    if left<=.004:return
    left-=shift(g,b,n*left).dot(n)
    # Both are held by land. Let the lighter one slip along the other's side.
    if left>.03:
        var way=n.orthogonal()*(1. if b.ship.id%2 else -1.)*maxf(.15,left)
        if shift(g,b,way).length()<.05:shift(g,b,-way*2.)

func shift(g,b,step):
    var ship=b.ship
    var from=ship.p
    if b.rank==0:ship.p=g.navigate(ship,from+step)
    elif not b.has("shore"):
        b.shore=g.islands.any(func(q):return absf(q[0]-from.x)<q[2]+7. and absf(q[1]-from.y)<q[2]+7.)
        return shift(g,b,step)
    elif not b.shore:
        ship.p=from+step
        if b.rank==3:b.trader.origin+=step
    elif b.rank==3:
        ship.p=g.constrain(from+step,.75)
        b.trader.origin+=ship.p-from
    else:ship.p=g.constrain(from+step,room(ship) if b.rank==1 else .64)
    if ship.p!=from:
        b.moves+=1
        place(b)
    return ship.p-from

func room(e):
    return e.size*(3.48 if e.boss and e.model in ["beast1","beast4","beast6","beast7","beast8","beast9","beast10","beast11","beast12"] else 1.48)

func respond(g,a,b,n,point,dt):
    var one=a.ship
    var two=b.ship
    var ra=point-one.p
    var rb=point-two.p
    var wa=one.get("yaw",0.)
    var wb=two.get("yaw",0.)
    var va=one.v+ra.orthogonal()*-wa
    var vb=two.v+rb.orthogonal()*-wb
    var rel=vb-va
    var closing=-rel.dot(n)
    var slide=n.orthogonal()
    var graze=rel.dot(slide)
    g.on_contact(a,b,n,point,closing,graze)
    if closing<=0. or one.hp<=0 or two.hp<=0:return
    var ca=ra.cross(n)
    var cb=rb.cross(n)
    var inverse=1./a.mass+1./b.mass+ca*ca/a.inertia+cb*cb/b.inertia
    var j=closing*(1.12 if closing>2.2 else 1.)/inverse
    var drag=clampf(-graze/(1./a.mass+1./b.mass),-j*.10,j*.10)
    var push=n*j+slide*drag
    one.v-=push/a.mass
    two.v+=push/b.mass
    turn(one,wa-ra.cross(push)/a.inertia)
    turn(two,wb+rb.cross(push)/b.inertia)
    # A bow that meets a wall of oak looks for the shorter way past it.
    if a.rank!=0:return
    var head=Vector2.from_angle(one.dir)
    var press=head.dot(n)
    if press<.55:return
    var side=head.dot(slide)
    # Steered straight at the middle of him neither way is shorter, and a fresh choice every step cancels out.
    # The side first taken is kept until the two come apart.
    if absf(side)<.34:
        if one.get("skirt_until",-1.)>g.r.time and one.skirt_id==two.id:side=one.skirt
        elif absf(side)<.14:
            side=(point-two.p).dot(slide)
            if absf(side)<.01:side=one.v.dot(slide)
    one.skirt=1. if side>=0. else -1.
    one.skirt_id=two.id
    one.skirt_until=g.r.time+.5
    one.v+=slide*(1. if side>=0. else -1.)*minf(3.,closing)*.55*press

func turn(ship,yaw):
    ship.yaw=clampf(yaw,-2.6,2.6)

# Hulls that went under still float for a while. They are shoved aside, and the
# ship that shoves them loses a little way.
func wrecks(g,dt):
    if g.tides.debris.is_empty():return
    # Runs before the ships are solved, so a ship held back by a hulk is then set clear of its neighbours.
    gather(g,true)
    for w in g.tides.debris:
        if w.age>w.span*.46 or w.boss and w.age>w.span*.35:continue
        var f=Foes.FORM.get(w.model.trim_prefix("tier_").get_slice("_",0),form(index_of(w.model)))
        var shape=outline(f[0],f[1],f[2],w.size*.94)
        var hulk={"ship":{"p":w.pos,"dir":w.dir},"shape":shape,"reach":shape.reach}
        place(hulk)
        for b in bodies:
            if b.rank==2 and not b.ship.has("ally") or b.ship.hp<=0 or w.pos.distance_to(b.ship.p)>hulk.reach+b.reach:continue
            if not overlap(b,hulk):continue
            # A waterlogged hulk is heavy. It gives way slowly, a little faster to a
            # king, and the ship that leans on it is held back and loses its way.
            var into=maxf(0.,b.ship.v.dot(normal))
            var give=minf(depth,dt*(.12+into*(.34 if b.ship.get("boss",false) else .16)))
            var step=normal*give
            w.p+=step
            w.pos+=step
            hulk.ship.p=w.pos
            place(hulk)
            if depth-give>SLOP:
                shift(g,b,-normal*(depth-give))
                place(b)
            var spin=(contact_point(b,hulk)-w.pos).cross(normal)
            w.dir=wrapf(w.dir+clampf(spin,-1.,1.)*dt*.12*minf(1.,into*.4),-PI,PI)
            b.ship.v-=normal*into*minf(1.,dt*9.)
            b.ship.v*=exp(-dt*(1.6 if b.rank==0 else 1.))
            if b.rank==0:g.wreck_rub(w,b.ship.p+normal*minf(b.reach,w.pos.distance_to(b.ship.p)*.6))

# Peaceful traders sail a fixed loop. They are as solid as anyone else: a hull that
# leans on one moves the whole loop. They are solved together with the fighting ships,
# so nobody is squeezed through anybody between a trader and a shore.
func berth(t):
    var axis=t.axis
    var w=t.angle
    var p=t.origin+axis*sin(w)*t.span+axis.orthogonal()*cos(w)*1.23
    var v=axis*cos(w)*t.span-axis.orthogonal()*sin(w)*1.23
    var hulk={"ship":{"id":-900,"p":p,"dir":v.angle(),"v":v*.082,"hp":1,"size":.53,"model":"trader","role":-9,"boss":false},"shape":outline(3.1,3.24,1.16,.53),"rank":3,"moves":0,"trader":t}
    hulk.reach=hulk.shape.reach
    hulk.native=hulk.shape.native
    hulk.mass=.27
    hulk.inertia=hulk.mass*hulk.reach*hulk.reach*.30
    place(hulk)
    return hulk
