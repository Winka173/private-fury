extends RefCounted
# A short circular history of swept segments shared by the fleet. Dead shells
# leave their segments behind, so impact never erases smoke in midair.
const LIMIT=960
var vapor
var film
var marks
var cursor=0
var used=0
var last=-1.
var points={}
var serial=0

func setup(g):
    film=ShaderMaterial.new()
    film.shader=preload("res://flight.gdshader")
    film.render_priority=1
    vapor=g.artillery.batch(g,QuadMesh.new(),film,LIMIT,true)
    var shade=ShaderMaterial.new()
    shade.shader=preload("res://trace_sea.gdshader")
    var patch=PlaneMesh.new()
    patch.size=Vector2.ONE
    marks=g.artillery.batch(g,patch,shade,400)

func clear():
    points.clear()
    cursor=0
    used=0
    last=-1.
    vapor.visible_instance_count=0
    marks.visible_instance_count=0

func begin(g):
    if last>g.clock:clear()
    last=g.clock
    film.set_shader_parameter("clock",g.clock)
    film.set_shader_parameter("air",Vector2.from_angle(g.wildlife.wind)*g.wildlife.gust)
    for id in points.keys():
        if g.clock-points[id].time>.29:points.erase(id)
    if points.is_empty() and used:
        used=0
        cursor=0
        vapor.visible_instance_count=0

func record(g,id,p,look,hot,speed=0.):
    var old=points.get(id)
    points[id]={"p":p,"time":g.clock}
    if not old:return look
    var dx=p-old.p
    var span=dx.length()
    if span<.001 or span>3.4:return look
    if g.d.quality==0:return dx/span
    var count=clampi(ceili(span/.32),1,7)
    # Preserve the short smoke footprint at the increased muzzle velocity.
    var life=.115 if g.d.quality>1 else .075
    if speed>13.5:life*=13.5/speed
    var step=dx/count
    for j in count:
        var at=old.p+step*(j+.5)
        var side=step.cross(Vector3.UP)
        if side.length_squared()<.000001:side=Vector3.RIGHT
        side=side.normalized()
        var turn=Basis(step,side.cross(step).normalized(),side)
        vapor.set_instance_transform(cursor,Transform3D(turn,at))
        var start=lerpf(old.time,g.clock,(j+.5)/count)
        vapor.set_instance_custom_data(cursor,Color(start,life,fposmod(cursor*.618,1.),hot))
        cursor=(cursor+1)%LIMIT
        used=mini(used+1,LIMIT)
    vapor.visible_instance_count=used
    return dx/span

func key(s):
    if not s.has("trace_id"):
        serial+=1
        s.trace_id=serial
    else:serial=maxi(serial,s.trace_id)
    return s.trace_id

func shadow(index,p,tint):
    var k=clampf(1.-p.y/1.78,0.,1.)
    var extent=.56+.23*k
    marks.set_instance_transform(index,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*extent),Vector3(p.x+.15*p.y,.044,p.z+.08*p.y)))
    marks.set_instance_color(index,Color(tint,k*k))

