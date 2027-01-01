extends RefCounted
# A simulated captain for the tests of the three big modes. He steers with the stick and presses the salvo, nothing else.
# What he knows is what a player sees: the marks on the water. How well he uses it is his skill:
#   think  seconds between two looks at the sea      see  how often a look takes the marks in
#   err    how far off his hand is, in radians       fire how often a look also finds the salvo button
const SKILL={
    "good":{"think":.2,"see":1.,"err":0.,"fire":1.},
    "fair":{"think":.4,"see":.75,"err":.15,"fire":.5},
    "poor":{"think":.8,"see":.3,"err":.45,"fire":.2}}
var g
var skill=SKILL.good
var dice=RandomNumberGenerator.new()
var awake=true
var look_at=0.
var side=1.

func _init(game=null,name_of="good",luck=1):
    g=game
    skill=SKILL[name_of]
    dice.seed=luck*977+5

# Called before every step of the fight.
func steer():
    var r=g.r
    if r.time<look_at and r.time>look_at-2.:return
    look_at=r.time+skill.think-.001
    awake=dice.randf()<skill.see
    if r.has("siege"):
        var aim=g.siege.PARTS[mini(r.siege.at,6)].p.x*.8
        if g.player.p.x>aim+6.5:side=-1.
        elif g.player.p.x<aim-6.5:side=1.
    else:side=1. if int(r.time/17.)%2 else -1.
    var goal=helm_line() if r.has("armada") else helm_front(side)
    g.steer=screen(goal+dice.randf_range(-1.,1.)*skill.err)
    var near=g.enemies.filter(func(e):return e.hp>0 and e.p.distance_to(g.player.p)<(11. if r.has("armada") else 16.)).size()
    if g.can_salvo() and near>int(r.has("armada")) and dice.randf()<skill.fire:g.unleash()

func screen(angle):
    var v=Vector2.from_angle(angle)
    return Vector2(v.x,v.y*sin(deg_to_rad(g.PITCH))).normalized()

# What is known to hurt at a place and a time, read off the marks on the water.
func threat(p,t,heading=null):
    var r=g.r
    var bad=0.
    for z in r.zones:
        var near=p.distance_to(z.p)<z.radius+.7
        if near and absf(z.end-t)<.16:bad+=10.
        elif near and z.end>t and z.end<t+1.2:bad+=.7
    if r.has("sea"):
        for s in r.sea.lanes:
            var q=(p-s.p).rotated(-s.dir)
            var hit=q.length()<s.span and absf(q.angle())<s.wide+.07 if s.has("wide") else q.x>-.5 and q.x<s.span+.5 and absf(q.y)<s.half+.6
            if hit and absf(s.end-t)<.16:bad+=10.
            elif hit and s.end>t and s.end<t+1.2:bad+=.7
        for s in r.sea.rings:
            if t>=s.go and absf(p.distance_to(s.p)-g.kings.reach_of(s,t))<.9 and not g.kings.in_gap(s,(p-s.p).angle()):bad+=8.
        for s in r.sea.walls:
            var q=(p-g.kings.wall_at(s,t)).rotated(-s.dir)
            if absf(q.y-s.gap)>s.open-.3 and q.x<8. and q.x>-1.:bad+=1.2 if absf(q.x)>.9 or t<s.go else 10.
        for f in r.sea.fields:
            if f.kind in ["fire","floe"] and p.distance_to(f.p)<f.radius+.5:bad+=3.
    if r.has("siege"):
        for k in r.siege.rollers:
            var at=g.siege.here(Vector2(0.,.2))+Vector2.from_angle(k.dir)*(k.far+maxf(0.,t-maxf(k.go,r.time))*g.siege.KEG_SPEED)
            if p.distance_to(at)<2.3:bad+=8.
        var c=r.siege.chain
        if not c.is_empty() and t>c.up and t<c.until:
            var q=(p-c.p).rotated(-c.dir)
            if q.x>0. and q.x<c.span and absf(q.y)<1.3:bad+=5.
    for m in r.get("mines_laid",[]):
        if p.distance_to(m.p)<2.2:bad+=5.
    for e in g.enemies:
        if e.has("fort"):continue
        if e.has("shock_at") or e.rush>0.:
            var q=(p-e.p).rotated(-(e.strike_dir if e.has("strike_dir") else e.dir))
            if q.x>-1. and q.x<13. and absf(q.y)<e.size*2.3+1.4:bad+=5.
        if e.get("aim_at",0.)>r.time and absf(angle_difference(e.aim_dir,(p-e.p).angle()))<e.aim_wide+.12 and p.distance_to(e.p)<12.:bad+=4.
        if e.get("aim_until",0.)>r.time:
            var q=(p-e.p).rotated(-e.lane_dir)
            if q.x>0. and q.x<14. and absf(q.y)<1.8:bad+=3.
        if p.distance_to(e.p)<e.size*2.3+2. and not (g.sides.on and g.can_board(e)):bad+=3. if g.sides.on else 4.
    for shot in g.shots:
        if shot.good or shot.has("duel"):continue
        var at=shot.p+shot.v*(t-r.time)-p
        if at.length_squared()>16.:continue
        # The whole length of the hull is a target.
        if heading==null:bad+=5.*float(at.length()<1.5)
        else:
            at=at.rotated(-heading)
            if absf(at.x)<3.3*g.player.size+.5 and absf(at.y)<1.3*g.player.size+.5:bad+=6.
    return bad

# Water walls and rings show their way through in green. He makes for it.
func way_through(want):
    if not awake or not g.r.has("sea"):return want
    var me=g.player.p
    for s in g.r.sea.walls:
        var q=(me-g.kings.wall_at(s,g.r.time)).rotated(-s.dir)
        if s.has("done") or q.x<-.5 or q.x>14. or absf(q.y-s.gap)<s.open*.45 and q.x>3.:continue
        return Vector2(-.35 if absf(q.y-s.gap)<s.open*.6 else .1,clampf(s.gap-q.y,-1.,1.)).rotated(s.dir).angle()
    for s in g.r.sea.rings:
        var far=me.distance_to(s.p)
        if s.has("done") or g.kings.reach_of(s,g.r.time)>far+1.:continue
        var at=(me-s.p).angle()
        var goal=s.dir if absf(angle_difference(at,s.dir))<PI*.5 else s.dir+PI
        if absf(angle_difference(at,goal))<s.open*.5:continue
        return me.direction_to(s.p+Vector2.from_angle(goal)*maxf(far,4.)).angle()
    return want

func helm_line():
    var me=g.player.p
    var w=g.r.get("armada",{"front":0.})
    var goal=null
    var least=99.
    var hold=5.
    for e in g.enemies:
        if e.hp<=0 or e.has("yielded"):continue
        var far=e.p.distance_to(me)-(5. if e.has("flagship") else 0.)-(4. if g.can_board(e) else 0.)
        if far<least:
            least=far
            goal=e
            hold=0. if g.can_board(e) else (6.8 if e.has("flagship") else 5.)
            # Whoever knows his trade keeps further off once the hull is going.
            if hold>0. and skill.see>=1. and g.player.hp<g.player.max*.35:hold+=2.5
    if w.get("cry")!=null and w.cry.p.distance_to(me)<16.:
        goal=w.cry
        hold=0.
    var want=-PI*.5
    if goal!=null:
        var away=me-goal.p
        var side=1. if away.orthogonal().dot(Vector2.from_angle(g.player.dir))>0. else -1.
        want=(-away).angle() if hold==0. else (away.orthogonal().normalized()*side+away.normalized()*clampf((hold-away.length())*.4,-1.3,1.)).angle()
    want=way_through(want)
    var best=want
    var low=INF
    for k in 12:
        var turn=want+k*TAU/12.
        var p=me
        var a=g.player.dir
        var cost=absf(angle_difference(turn,want))*.6
        for j in 12:
            a=rotate_toward(a,turn,2.1*.18)
            p+=Vector2.from_angle(a)*5.4*.18
            if absf(p.x)>15. or p.y<w.front-11. or p.y>w.front+16.:cost+=1.5
            if awake:cost+=threat(p,g.r.time+(j+1)*.18,a)
        if cost<low:
            low=cost
            best=turn
    return best

func helm_front(side):
    var me=g.player.p
    var want=0.
    if g.r.has("siege"):
        # To and fro along the front, a broadside to the wall.
        var x=me.x-g.siege.AT.x
        var z=me.y-g.siege.AT.y
        var goal=g.siege.PARTS[mini(g.r.siege.at,6)].p.x*.75
        want=(Vector2(side,0.)+Vector2(0.,clampf((8.5-z)*.16,-.7,.7))).angle()
    else:
        var king=null
        for e in g.enemies:
            if e.boss and e.hp>0:king=e
        if king==null:
            want=g.player.dir+.02
            for box in g.r.loot:
                if box.p.distance_to(me)<14.:want=me.direction_to(box.p).angle()
        else:
            var away=me-king.p
            var hold=7. if not king.model.begins_with("beast") else 7.4
            want=(away.orthogonal().normalized()*side+away.normalized()*(1. if away.length()<hold-1. else (-.9 if away.length()>hold+1. else 0.))).angle()
    want=way_through(want)
    var best=want
    var low=INF
    for k in 12:
        var goal=want+k*TAU/12.
        var p=me
        var a=g.player.dir
        var cost=absf(angle_difference(goal,want))*.55
        for j in 12:
            a=rotate_toward(a,goal,2.3*.18)
            p+=Vector2.from_angle(a)*5.4*.18
            if g.constrain(p,1.2).distance_to(p)>.1:cost+=1.5
            if awake:cost+=threat(p,g.r.time+(j+1)*.18,a)
        if cost<low:
            low=cost
            best=goal
    return best
