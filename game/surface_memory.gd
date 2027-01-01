extends RefCounted
# Each crest is issued once in world coordinates. Only the expanding ripple moves.
const LIMIT=2304
var bed
var material
var cursor=0
var written=0
var memory={}
var last_clock=-1.
var next_gust=0.
var gust_index=0
var dye=0        # the wake the player chose, see fury/trim.gd

func setup(g):
    var quad=PlaneMesh.new()
    quad.size=Vector2.ONE
    material=ShaderMaterial.new()
    material.shader=preload("res://breakers.gdshader")
    material.set_shader_parameter("noise_map",preload("res://art/atlas_noise.png"))
    material.render_priority=-1
    bed=g.artillery.batch(g,quad,material,LIMIT,true)

func clear():
    cursor=0
    written=0
    memory.clear()
    last_clock=-1.
    next_gust=0.
    gust_index=0
    bed.visible_instance_count=0

func stamp(p,axis,size,width,style,weight,color=0):
    var forward=Vector3(axis.x,0.,axis.y)
    var across=Vector3(-axis.y,0.,axis.x)
    var basis=Basis(forward*size,Vector3.UP,across*width)
    bed.set_instance_transform(cursor,Transform3D(basis,Vector3(p.x,.029,p.y)))
    bed.set_instance_custom_data(cursor,Color(last_clock,style,weight,1.+color))
    cursor=(cursor+1)%LIMIT
    written=mini(written+1,LIMIT)

# Makes the last stamp older than it is, for water shown already running.
func age_last(seconds):
    var at=posmod(cursor-1,LIMIT)
    var data=bed.get_instance_custom_data(at)
    data.r-=seconds
    bed.set_instance_custom_data(at,data)

func lay(g,b):
    var axis=Vector2.from_angle(b.dir)
    var scale=b.size
    var point=b.p-axis*(1.55*scale)
    var prev=memory.get(b.id)
    if not prev or prev.point.distance_squared_to(point)>7. or g.clock-prev.t>.43:
        memory[b.id]={"point":point,"t":g.clock,"normal":axis.orthogonal()}
        return
    var step=point-prev.point
    var length=step.length()
    var elapsed=g.clock-prev.t
    var main=b.id==g.player.id
    var color=dye if main else 0
    var spacing=(.27 if main else .48)*maxf(.55,scale)
    if length<spacing and elapsed<(.084 if main else .14):return
    var speed=clampf(b.water_speed/8.,0.,1.)
    var slowing=maxf(0.,prev.get("pace",speed)-speed)
    if slowing>.025 and scale>.51:
        stamp(point-axis*.46*scale,axis,2.39*scale,2.05*scale,1.,minf(.82,slowing*4.45),color)
    prev.pace=speed
    if speed>.06 and length>.025:
        # At the stern the cross-flow from yaw can be stronger than forward motion.
        var along=(axis*.6+step.normalized()*.4).normalized()
        var normal=prev.normal.slerp(along.orthogonal(),clampf(elapsed*6.,.12,.75))
        var steps=clampi(ceili(length/spacing),1,4)
        for j in steps:
            var k=(j+1.)/steps
            var p=prev.point.lerp(point,k)
            var n=prev.normal.slerp(normal,k)
            var weight=speed*(1.09 if main else (.42 if b.role==-1 else .69))
            var size=maxf(scale,.45)
            for side in [-1.,1.]:
                var outside=side*clampf(b.get("yaw",0.)*.51,-1.,1.)
                var shoulder=p+n*(side*scale*(.89+.16*outside))
                var turbulence=(.91+.09*sin(g.clock*5.73+side))*(1.+.53*outside)
                stamp(shoulder,n*side,(2.16+.63*outside)*size,1.7*size,0.,minf(1.26,weight*turbulence),color)
            if main or g.d.quality>1:
                stamp(p,along,1.82*size,1.52*size,1.,weight,color)
        prev.normal=normal
    else:prev.normal=axis.orthogonal()
    prev.point=point
    prev.t=g.clock

func flood(g,w):
    var u=w.age/w.span
    if u<.22 or u>.97 or w.age<w.get("foam_at",0.):return
    var elapsed=maxf(.03,w.age-w.get("foam_start",w.age-.13))
    w.foam_start=w.age
    w.foam_at=w.age+.115+.085*(.5+.5*sin(w.phase+w.age*5.4))
    if not w.has("edges"):w.edges={}
    var radius=w.size
    if w.hull:
        # Intersect transverse sections of the tilted hull with the water plane.
        for x in [-2.1,-.94,.25,1.46,2.34]:
            var section=g.tides.wreckage.section(w,x).global_transform
            for side in [-1.,1.]:
                var edge=section*Vector3(x,1.,side*(1.-absf(x)*.14))
                var level=edge.y/radius
                var key=Vector2(x,side)
                var sinking=clampf((w.edges.get(key,level)-level)/elapsed,0.,2.3)
                w.edges[key]=level
                if level>.55 or level<-.73:continue
                var t=clampf(.5-level*.86,0.,1.)
                var displaced=sin(t*PI)*(.12+.84*smoothstep(.025,.77,sinking))
                var normal=Vector2.from_angle(w.dir+side*PI*.5)
                if displaced>.13:
                    var pos=Vector2(edge.x,edge.z)
                    stamp(pos,normal,radius*(.91+displaced),radius*1.4,7.,displaced)
                    if sinking>.51:
                        stamp(pos-normal*radius*.3,normal,1.16*radius,1.12*radius,8.,.88)
                        w.last_air=pos
    if u>.74 and not w.has("whorl"):
        w.whorl=true
        var stern=w.get("last_air",w.pos-Vector2.from_angle(w.dir)*radius*1.15)
        stamp(stern,Vector2.from_angle(w.dir+w.age),2.9*radius,2.52*radius,7.,.72)

func update(g,home):
    if last_clock>g.clock:clear()
    var advance=g.clock>last_clock
    last_clock=g.clock
    material.set_shader_parameter("clock",g.clock)
    material.set_shader_parameter("night",g.tides.night)
    material.set_shader_parameter("flow",Vector2.from_angle(g.wildlife.wind)*g.wildlife.gust)
    if advance and not home:
        for b in g.views.values():
            if b.wake.visible and (b.id==g.player.id or b.p.distance_squared_to(g.player.p)<480.):lay(g,b)
        for id in memory.keys():
            if g.clock-memory[id].t>1.:memory.erase(id)
        for w in g.tides.debris:flood(g,w)
    if advance and g.clock>=next_gust:
        gust_index+=1
        var wind=Vector2.from_angle(g.wildlife.wind)
        var start=g.player.p+Vector2.from_angle(gust_index*2.4)*9.-wind*5.
        stamp(start,wind,13.,3.2,4.,.56+.34*g.wildlife.rain)
        next_gust=g.clock+1.62-.86*g.wildlife.rain
    bed.visible_instance_count=written

