extends RefCounted
# Everything made of ice: loose plates that drift and crack, the ridge an icebreaker leaves, bergs, spires, shards,
# and the crust, the floes and the icicles round a ship that is frozen. Only pictures: nothing here touches the fight.
var material
var meshes={}
var dice=RandomNumberGenerator.new()

func skin(g):
    if material==null:
        material=ShaderMaterial.new()
        material.shader=preload("res://ice.gdshader")
        material.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
        # sea.gd and tides.gd keep the hour and the weather of every coat in this book.
        g.models.daylight.ice=material
    return material

# ---- building

var points:PackedVector3Array
var tints:PackedColorArray
func begin(name_of):
    dice.seed=hash(name_of)
    points=PackedVector3Array()
    tints=PackedColorArray()
func commit():
    var arrays=[]
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=points
    arrays[Mesh.ARRAY_COLOR]=tints
    var mesh=ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
    return mesh
func tri(a,b,c,x,y,z):
    points.append_array([a,b,c])
    tints.append_array([x,y,z])
func quad(a,b,c,d,x,y):
    # a b below, d c above
    tri(a,b,c,x,x,y)
    tri(a,c,d,x,y,y)
func cap(ring,tint):
    var flat_=PackedVector2Array()
    for p in ring:flat_.append(Vector2(p.x,p.z))
    var order=Geometry2D.triangulate_polygon(flat_)
    for i in range(0,order.size(),3):tri(ring[order[i]],ring[order[i+1]],ring[order[i+2]],tint,tint,tint)
func lift(poly,y,xf=Transform3D()):
    var out=[]
    for p in poly:out.append(xf*Vector3(p.x,y,p.y))
    return out
func blob(r,n,rough,at=Vector2.ZERO,long=1.):
    var out=PackedVector2Array()
    var from=dice.randf()*TAU
    for i in n:
        var a=from+(i+dice.randf_range(-.26,.26))*TAU/n
        out.append(at+Vector2(cos(a)*long,sin(a))*r*dice.randf_range(1.-rough,1.))
    return out
func shrink(poly,by):
    var out=Geometry2D.offset_polygon(poly,-by,Geometry2D.JOIN_MITER)
    return out[0] if out else PackedVector2Array()

const SIDE0=Color(0.,.02,0.,1.)
const SIDE1=Color(0.,.62,0.,1.)
const EDGE=Color(.1,.9,1.,1.)
const SNOW=Color(1.,1.,0.,1.)

# One flat piece with a broken side, a bright edge and snow on top.
func slab(poly,thick,xf=Transform3D(),snow=SNOW,foot=.10):
    if poly.size()<3:return
    if Geometry2D.is_polygon_clockwise(poly):poly.reverse()
    var low=lift(poly,-foot,xf)
    var top=lift(shrink(poly,0.),thick-.035,xf)
    var rim=shrink(poly,.055)
    if rim.size()<3:return
    var n=poly.size()
    for i in n:
        var j=(i+1)%n
        quad(low[i],low[j],xf*Vector3(poly[j].x,thick-.035,poly[j].y),xf*Vector3(poly[i].x,thick-.035,poly[i].y),SIDE0,SIDE1)
    var high_=lift(rim,thick,xf)
    if rim.size()==n:
        # The offset may begin at another corner.
        var turn=0
        var near=INF
        for k in n:
            if rim[k].distance_squared_to(poly[0])<near:
                near=rim[k].distance_squared_to(poly[0])
                turn=k
        for i in n:
            var j=(i+1)%n
            quad(xf*Vector3(poly[i].x,thick-.035,poly[i].y),xf*Vector3(poly[j].x,thick-.035,poly[j].y),high_[(j+turn)%n],high_[(i+turn)%n],EDGE,EDGE)
    else:cap(lift(poly,thick-.035,xf),EDGE)
    cap(high_,snow)

# The part under water, seen through it, and the shade on the side away from the sun.
func belly(poly,out=.34,strong=.9):
    if Geometry2D.is_polygon_clockwise(poly):poly.reverse()
    var n=poly.size()
    var mid=Vector2.ZERO
    for p in poly:mid+=p/n
    for pass_ in 2:
        var shade=pass_==0
        var push=Vector2(.26,-.02) if shade else Vector2.ZERO
        var y=.030 if shade else .040
        var full=Color(0.,0.,0.,.62) if shade else Color(0.,1.,0.,strong)
        var none=Color(0.,0. if shade else 1.,0.,0.)
        for i in n:
            var a=poly[i]+push
            var b=poly[(i+1)%n]+push
            var c=b+(b-mid-push).normalized()*out*(.8 if shade else 1.)
            var d=a+(a-mid-push).normalized()*out*(.8 if shade else 1.)
            quad(Vector3(a.x,y,a.y),Vector3(b.x,y,b.y),Vector3(c.x,y,c.y),Vector3(d.x,y,d.y),full,none)
            tri(Vector3(mid.x+push.x,y,mid.y+push.y),Vector3(a.x,y,a.y),Vector3(b.x,y,b.y),full,full,full)

func slush(r0,r1,many,least=.05,most=.15):
    for i in many:
        var a=i*2.399+dice.randf()
        var p=Vector2.from_angle(a)*dice.randf_range(r0,r1)
        var s=dice.randf_range(least,most)
        var poly=blob(s,5,.3,p)
        slab(poly,s*.5+.02,Transform3D(),SNOW if dice.randf()<.7 else SIDE1,.05)

# A plate that cracked: two or three straight breaks through it, the pieces a hand apart.
func plate(r,cuts,thick,long=1.):
    var whole=blob(r,11,.22,Vector2.ZERO,long)
    belly(whole)
    var parts=[whole]
    for c in cuts:
        var a=c*PI*.62/maxf(1.,cuts)+dice.randf_range(-.4,.4)
        var at=Vector2.from_angle(a+PI*.5)*r*(dice.randf_range(.22,.5) if c%2 else dice.randf_range(-.45,-.05))
        var axis=Vector2.from_angle(a)
        # The break is not quite straight.
        var bend=axis.orthogonal()*dice.randf_range(-.22,.22)*r
        var halfs=[]
        for side in [-1.,1.]:
            halfs.append(PackedVector2Array([at-axis*9.,at-axis*.25*r+bend,at+axis*.3*r-bend,at+axis*9.,at+axis*9.+axis.orthogonal()*side*9.,at-axis*9.+axis.orthogonal()*side*9.]))
        var next=[]
        for p in parts:
            for h in halfs:
                for q in Geometry2D.intersect_polygons(p,h):
                    if q.size()>2:next.append(q)
        parts=next
    for p in parts:
        var small=shrink(p,.035*maxf(.6,r)) if cuts>0 else p
        if small.size()<3:continue
        var mid=Vector2.ZERO
        for q in small:mid+=q/small.size()
        var drift=mid*dice.randf_range(.0,.07)
        var tip=Basis(Vector3(dice.randf_range(-1,1),0,dice.randf_range(-1,1)).normalized(),dice.randf_range(.0,.055))
        slab(small,thick*dice.randf_range(.8,1.2),Transform3D(tip,Vector3(drift.x,0.,drift.y)))
    return whole

# A prism of clear ice with a slanted point.
func spire(at,r,h,lean,sides=5):
    var a0=dice.randf()*TAU
    var up=(Vector3.UP+lean).normalized()
    var u=up.cross(Vector3.FORWARD).normalized()
    var w=u.cross(up)
    var ring=func(y,s):
        var out=[]
        for i in sides:
            var a=a0+i*TAU/sides
            out.append(at+up*y+(u*cos(a)+w*sin(a))*r*s*(1.+.18*sin(i*2.7+a0)))
        return out
    var rows=[ring.call(-.3,1.12),ring.call(h*.12,1.05),ring.call(h*.62,.80)]
    var tip=at+up*h+(u*cos(a0)+w*sin(a0))*r*.35
    var grades=[SIDE0,Color(0.,.34,0.,1.),Color(0.,.86,.12,1.)]
    for i in sides:
        var j=(i+1)%sides
        for k in 2:quad(rows[k][i],rows[k][j],rows[k+1][j],rows[k+1][i],grades[k],grades[k+1])
        tri(rows[2][i],rows[2][j],tip,Color(.55,.8,.1,1.),Color(.55,.8,.1,1.),Color(.9,1.,.85,1.))

# A small berg: a worn waist at the water, broad shoulders, a slanted field of snow on top.
func mound(at,r,h,long=1.):
    var n=8
    var a0=dice.randf()*TAU
    var rough=[]
    for i in n:rough.append(dice.randf_range(.80,1.12))
    var slant=Vector2.from_angle(dice.randf()*TAU)*.32
    var rows=[]
    for k in [[1.06,-.25,0.],[.90,.14,0.],[1.0,.36,.15],[.84,.80,.9],[.60,.97,1.]]:
        var ring=[]
        for i in n:
            var a=a0+i*TAU/n
            var p=Vector2(cos(a)*long,sin(a))*r*k[0]*rough[i]*(1.+.06*sin(i*3.+k[1]*7.))
            ring.append(Vector3(at.x+p.x,h*k[1]*(1.+slant.dot(p)/r*k[2]),at.y+p.y))
        rows.append(ring)
    var grade=[SIDE0,Color(0,.14,0,1),Color(0,.45,0,1),Color(.25,.92,.75,1),Color(1,1,.1,1)]
    for k in 4:
        for i in n:quad(rows[k][i],rows[k][(i+1)%n],rows[k+1][(i+1)%n],rows[k+1][i],grade[k],grade[k+1])
    cap(rows[4],SNOW)

# ---- the kinds

func shape(kind,v=0):
    var key=kind+str(v)
    if meshes.has(key):return meshes[key]
    begin(key)
    match kind:
        "plate":
            plate([1.,1.25,.8,1.1,.7][v%5],[2,2,1,2,0][v%5],.24,[1.,1.25,1.1,.85,1.][v%5])
            slush(1.05,1.55,7)
        "ridge":
            # Plates the iron bow broke and drove over each other. The hull that meets them stops.
            plate(1.18,2,.13)
            var way=dice.randf()*TAU
            mound(Vector2.from_angle(way)*.18,.46,.92,1.25)
            mound(Vector2.from_angle(way+2.3)*.60,.30,.55)
            mound(Vector2.from_angle(way-2.)*.62,.24,.40)
            for i in 4:
                # Broken plates lean against the heap, their edges up.
                var a=way+[1.1,3.5,4.9,.1][i]+dice.randf_range(-.2,.2)
                var turn=Basis(Vector3.UP,-a)*Basis(Vector3.BACK,-dice.randf_range(.75,1.15))*Basis(Vector3.RIGHT,dice.randf_range(-.25,.25))
                slab(blob(dice.randf_range(.40,.54),5,.3,Vector2.ZERO,1.2),.17,Transform3D(turn,Vector3(cos(a)*.58,.26,sin(a)*.58)),Color(.70,1.,0.,1.),.02)
            slush(1.0,1.5,8,.06,.17)
        "berg":
            var foot=blob(1.12,9,.12)
            belly(foot,.55,.95)
            mound(Vector2(-.10,.05),.80,[1.35,1.15,1.6][v%3],1.1)
            mound(Vector2(.58,-.28),.46,.78)
            mound(Vector2(-.42,.60),.36,.44)
            slush(1.05,1.55,7,.06,.17)
        "spires":
            var foot=blob(.80,8,.2)
            belly(foot,.45,.9)
            plate(.78,3,.10)
            spire(Vector3(.02,0.,.0),.27,1.75,Vector3(.10,0.,-.05),6)
            for i in 6:
                var a=i*TAU/6.+dice.randf_range(-.3,.3)
                var out=Vector3(cos(a),0.,sin(a))
                spire(out*dice.randf_range(.26,.44),dice.randf_range(.13,.20),dice.randf_range(.65,1.25),out*dice.randf_range(.28,.62))
            slush(.8,1.25,7,.05,.12)
        "shard":
            spire(Vector3(0,-.35,0),.20+.05*v,.95,Vector3(.1,0,.1),5)
            points.append_array([])
        "chip":slab(blob(.34,6,.3),.14,Transform3D(),Color(.5,1,0,1),.06)
    meshes[key]=commit()
    return meshes[key]

func put(g,key,kind,v,p,h,s=1.,angle=0.):
    var node=g.extras.get(key)
    if node==null:
        node=MeshInstance3D.new()
        node.material_override=skin(g)
        node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        g.add_child(node)
        g.extras[key]=node
    node.mesh=shape(kind,v)
    node.visible=true
    node.position=g.to3(p,h)
    node.rotation=Vector3(0.,-angle,0.)
    node.scale=s if s is Vector3 else Vector3.ONE*s
    return node

# A piece that floats: it nods with the swell and settles when it is born or goes. life: seconds since, left: seconds to go.
func afloat(g,key,kind,v,p,s,angle,life,left):
    var born=smoothstep(0.,.45,life)
    var gone=smoothstep(0.,.8,left)
    var wob=exp(-life*2.4)*sin(life*11.)
    var node=put(g,key,kind,v,p,-.9*(1.-born)*s-.75*(1.-gone)*s+.035*sin(g.clock*1.7+angle*3.)+.10*wob,s*lerpf(.55,1.,born)*lerpf(.72,1.,gone),angle+.05*sin(g.clock*.5+angle))
    node.rotation.x=.045*sin(g.clock*1.3+angle*5.)+.14*wob
    node.rotation.z=.040*sin(g.clock*1.1+angle*2.)
    return node

# ---- a frozen ship. hold() is asked every frame by whoever paints a hull and answers how far the frost has come, 0 to .45.

var cold={}
var bits=[]
func hold(g,boat):
    var id=boat.id
    var main=id==g.player.id
    var hatching=boat.get("egg",false) and not boat.get("reborn",false)
    var frozen=boat.hp>0 and ((boat.ice>0. and not hatching) or (not main and g.buff("freeze")))
    if not frozen and not cold.has(id):return 0.
    var c=cold.get(id)
    if c==null:
        c={"t":g.clock,"now":0.,"on":g.clock}
        cold[id]=c
    var dt=clampf(g.clock-c.t,0.,.1)
    c.t=g.clock
    c.now=move_toward(c.now,1. if frozen else 0.,dt*(4.5 if frozen else 6.))
    var node=boat.get("node")
    if is_instance_valid(node):crust(g,boat,node,c,frozen)
    if not frozen and c.now<=0.:cold.erase(id)
    return .45*c.now

func crust(g,boat,node,c,frozen):
    if not frozen:
        if c.has("shell") and is_instance_valid(c.shell):
            # The ice lets go: it bursts off the hull and the pieces fall into the sea.
            if g.clock-c.on>.25:burst(g,boat)
            c.shell.queue_free()
        c.erase("shell")
        return
    if not c.has("shell") or not is_instance_valid(c.shell) or c.shell.get_parent()!=node:
        if not node is MeshInstance3D or node.mesh==null:return
        c.shell=MeshInstance3D.new()
        c.shell.mesh=casing(node.mesh,boat.has("deep"))
        c.shell.material_override=skin(g)
        c.shell.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        node.add_child(c.shell)
    var grow=smoothstep(0.,1.,c.now)
    c.shell.scale=Vector3(lerpf(.90,1.,grow),lerpf(.25,1.,grow),lerpf(.84,1.,grow))
    # The floes stay on the water whatever the hull does.
    c.shell.position.y=-node.position.y/maxf(.1,node.scale.y)*.9

func burst(g,boat):
    if g.d.quality<1 or boat.p.distance_squared_to(g.player.p)>400.:return
    while bits.size()>40:bits.pop_front()
    for i in [0,8,11,14][g.d.quality]:
        var a=i*2.399+boat.id
        var along=Vector2.from_angle(boat.dir)*2.2*boat.size*sin(i*1.7)
        bits.append({"p":boat.p+along,"v":Vector2.from_angle(a)*(2.2+1.7*fposmod(i*.618,1.)),"up":3.+3.2*fposmod(i*.37,1.),"born":g.clock,"n":i,"s":(.45+.45*fposmod(i*.77,1.))*boat.size})
    g.surface.stamp(boat.p,Vector2.from_angle(boat.dir),4.6*boat.size,3.6*boat.size,7.,.8)

# The spires of the Ice Dragon stand for a moment after the blow, then crumble. They strike only once: see combat.gd.
var spikes={}
func strike(g,key,z,t,n):
    var v=int(z.p.x*7.)&3
    var s=z.radius*.74
    if t<0.:put(g,key,"spires",v,z.p,(-1.75+.62*clampf(1.+t,0.,1.)+1.2*smoothstep(-.07,.0,t)+.03*sin(g.clock*31.+n)*float(t>-.6))*s,s,n*1.7)
    spikes[key]={"p":z.p,"s":s,"v":v,"end":g.r.time-t,"n":n}

func draw(g):
    var stay=.85
    for key in spikes.keys():
        var k=spikes[key]
        var t=g.r.time-k.end
        if t>stay or t<-9.:spikes.erase(key)
        elif t>=0.:
            var node=put(g,key,"spires",k.v,k.p,(.07+.20*exp(-t*9.)*cos(t*26.)-2.1*smoothstep(.45,stay,t))*k.s,k.s,k.n*1.7)
            node.rotation.x=.12*smoothstep(.4,stay,t)*sin(k.n*3.)
    for id in cold.keys():
        if g.clock-cold[id].t>1. or g.clock<cold[id].t:cold.erase(id)
    for i in range(bits.size()-1,-1,-1):
        var b=bits[i]
        var t=g.clock-b.born
        var h=.9+b.up*t-7.*t*t
        if t<0. or h<-.5:
            bits.remove_at(i)
            continue
        var node=put(g,"bit%d_%d"%[int(b.born*30.),b.n],"chip" if b.n%3 else "shard",0,b.p+b.v*t,h,b.s,b.n)
        node.rotation=Vector3(t*(4.+b.n%3),b.n,t*(3.+b.n%4))

# The crust is cut to the hull: floes where the planking meets the water, icicles under everything that hangs over.
func casing(mesh,beast):
    var key="case%d"%mesh.get_rid().get_id()
    if meshes.has(key):return meshes[key]
    var faces=mesh.get_faces()
    var box=mesh.get_aabb()
    begin("case%d"%faces.size())
    # Half width of the hull at the water, stem to stern.
    const N=14
    var wide=[]
    wide.resize(N)
    wide.fill(0.)
    var eaves=[]
    var step=3*maxi(1,int(faces.size()/3/2600))
    for i in range(0,faces.size()-2,step):
        var mid=(faces[i]+faces[i+1]+faces[i+2])/3.
        if mid.y<.75 and mid.y>-.3:
            for q in [faces[i],faces[i+1],faces[i+2]]:
                var slot=clampi(int((q.x-box.position.x)/maxf(.01,box.size.x)*N),0,N-1)
                wide[slot]=maxf(wide[slot],absf(q.z))
        elif mid.y>.7 and not beast:
            var n=(faces[i+1]-faces[i]).cross(faces[i+2]-faces[i])
            if n.length()>.004 and absf(n.normalized().y)>.45:
                var low=faces[i]
                for q in [faces[i+1],faces[i+2]]:if q.y<low.y:low=q
                eaves.append(low)
    var edge=PackedVector2Array()
    var across=PackedVector2Array()
    for k in N:
        if wide[k]<.05:continue
        var w=minf(wide[k],box.size.x*.30)
        var x=box.position.x+(k+.5)*box.size.x/N
        edge.append(Vector2(x,w*.94))
        across.append(Vector2(x,-w*.94))
    if edge.size()>2:
        across.reverse()
        var hull=edge.duplicate()
        hull.append(Vector2(hull[-1].x+box.size.x*.045,0.))
        hull.append_array(across)
        hull.append(Vector2(hull[-1].x-box.size.x*.045,0.))
        belly(hull.duplicate(),.75,.92)
        # Broken plates all round, each against the hull, no two alike.
        var total=0.
        for i in hull.size():total+=hull[i].distance_to(hull[(i+1)%hull.size()])
        var at=0.
        var i=0
        var walked=0.
        while at<total and i<hull.size():
            var a=hull[i]
            var b=hull[(i+1)%hull.size()]
            var long=a.distance_to(b)
            if at>walked+long:
                walked+=long
                i+=1
                continue
            var size=dice.randf_range(.16,.40)+(.34 if dice.randf()<.30 else 0.)
            var p=a.lerp(b,(at-walked)/maxf(.001,long))
            var out=(b-a).orthogonal().normalized()
            if out.dot(p-Vector2(box.get_center().x,0.)*.0)<0. and absf(p.y)>.2:out=-out
            if absf(p.y)<=.2:out=Vector2(signf(p.x-box.get_center().x),0.)
            var tilt=Basis(Vector3(out.y,0.,-out.x),-dice.randf_range(.05,.42))
            var poly=blob(size,5+dice.randi()%3,.42,Vector2.ZERO,dice.randf_range(.9,1.5))
            slab(poly,.14,Transform3D(tilt,Vector3(p.x+out.x*size*.45,.06+.10*dice.randf(),p.y+out.y*size*.45)),SNOW,.08)
            at+=size*dice.randf_range(1.2,1.9)+(.35 if dice.randf()<.2 else 0.)
        for k in 12:
            var p=hull[k*hull.size()/12]
            var s=dice.randf_range(.07,.15)
            slab(blob(s,5,.3,p*1.0+p.normalized()*dice.randf_range(.5,.95)),s*.5,Transform3D(),SNOW,.04)
    if not eaves.is_empty():
        for k in mini(44,eaves.size()):
            var p=eaves[dice.randi()%eaves.size()]
            var long=dice.randf_range(.16,.50)
            var r=.035+.055*long
            for j in 4:
                var a=j*TAU/4.
                var b=(j+1)*TAU/4.
                tri(p+Vector3(cos(a),.3,sin(a))*r,p+Vector3(cos(b),.3,sin(b))*r,p-Vector3(0.,long,0.),Color(.3,.95,.5,1.),Color(.3,.95,.5,1.),Color(0.,.7,.35,1.))
    meshes[key]=commit() if points.size()>0 else ArrayMesh.new()
    return meshes[key]
