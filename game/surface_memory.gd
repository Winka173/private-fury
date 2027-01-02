extends RefCounted
# Each crest is issued once in world coordinates. Only the expanding ripple moves.
const LIMIT=2304
var bed
var material
var cursor=0
var written=0
var last_clock=-1.
var next_gust=0.
var gust_index=0
var surf=preload("res://fury/surf.gd").new()   # wakes, and how the sea meets all that stands in it
var dye=0        # the wake the player chose, see fury/trim.gd

func setup(g):
    var quad=PlaneMesh.new()
    quad.size=Vector2.ONE
    material=ShaderMaterial.new()
    material.shader=preload("res://breakers.gdshader")
    material.set_shader_parameter("noise_map",preload("res://art/atlas_noise.png"))
    material.render_priority=-1
    bed=g.artillery.batch(g,quad,material,LIMIT,true)
    surf.setup(g)

func clear():
    cursor=0
    written=0
    surf.clear()
    last_clock=-1.
    next_gust=0.
    gust_index=0
    bed.visible_instance_count=0

func stamp(p,axis,size,width,style,weight):
    var forward=Vector3(axis.x,0.,axis.y)
    var across=Vector3(-axis.y,0.,axis.x)
    var basis=Basis(forward*size,Vector3.UP,across*width)
    bed.set_instance_transform(cursor,Transform3D(basis,Vector3(p.x,.029,p.y)))
    bed.set_instance_custom_data(cursor,Color(last_clock,style,weight,0.))
    cursor=(cursor+1)%LIMIT
    written=mini(written+1,LIMIT)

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
        for w in g.tides.debris:flood(g,w)
    if advance and g.clock>=next_gust:
        gust_index+=1
        var wind=Vector2.from_angle(g.wildlife.wind)
        var start=g.player.p+Vector2.from_angle(gust_index*2.4)*9.-wind*5.
        stamp(start,wind,13.,3.2,4.,.56+.34*g.wildlife.rain)
        next_gust=g.clock+1.62-.86*g.wildlife.rain
    bed.visible_instance_count=written
    surf.wakes.update(g,home,dye)

