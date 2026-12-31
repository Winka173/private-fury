extends RefCounted

# Render-only breakup. Keep the combat random stream and hit boxes untouched.
var chips
var used=0
var contact_shadows
var shade_material
var shaded=0
const CUT_A=-.89
const CUT_B=.99

func setup(g):
    # A tapered plank with a splintered end, batched across all active wrecks.
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var ends=[Vector2(-.5,-.5),Vector2(-.5,.5),Vector2(.49,.5),Vector2(.26,.12),Vector2(.55,-.5)]
    for i in 5:
        var a=ends[i]
        var b=ends[(i+1)%5]
        st.set_color(Color("895139"))
        for q in [Vector3(a.x,-.5,a.y),Vector3(a.x,.5,a.y),Vector3(b.x,-.5,b.y),
                  Vector3(b.x,-.5,b.y),Vector3(a.x,.5,a.y),Vector3(b.x,.5,b.y)]:
            st.add_vertex(q)
        for y in [-.5,.5]:
            st.set_color(Color("eda766") if y>0. else Color("ad7549"))
            for q in [Vector2(-.24,0.),a,b]:st.add_vertex(Vector3(q.x,y,q.y))
    var mat=StandardMaterial3D.new()
    mat.vertex_color_use_as_albedo=true
    mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.cull_mode=BaseMaterial3D.CULL_DISABLED
    chips=g.artillery.batch(g,st.commit(),mat,288)
    var plane=PlaneMesh.new()
    plane.size=Vector2.ONE
    shade_material=ShaderMaterial.new()
    shade_material.shader=preload("res://flotsam.gdshader")
    shade_material.render_priority=-1
    contact_shadows=g.artillery.batch(g,plane,shade_material,160,true)

func shade(g,p,axis,length_m,width,amount):
    if amount<=.01 or shaded>=contact_shadows.instance_count:return
    var cross_axis=axis.orthogonal()
    var plane=Basis(g.to3(axis*length_m),Vector3.UP,g.to3(cross_axis*width))
    contact_shadows.set_instance_transform(shaded,Transform3D(plane,g.to3(p,.018)))
    contact_shadows.set_instance_custom_data(shaded,Color(amount,g.tides.night,0.,0.))
    shaded+=1

# The same travelling swell lifts a mast and any nearby boards. Wet wood
# overshoots the surface once on impact, then loses the momentum of its fall.
func swell(p,t):
    return .038*sin(t*3.26+p.dot(Vector2(.91,1.18)))+.019*sin(t*4.33+p.dot(Vector2(-1.62,.72)))

func sink_time(w,landing,requested):
    return minf(requested,maxf(.0,w.span-landing-.25))

static func section(w,x):
    if not w.fore:return w.hull
    if x>CUT_B:return w.fore
    return w.middle if x>CUT_A else w.hull

func part(g,w,key):
    var node=g.models.make("wreck_"+w.model+"_"+key)
    node.material_override=w.hull.material_override
    node.transform=w.hull.transform
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    g.add_child(node)
    return node

func fracture(g,w):
    var hull=w.hull
    for child in hull.get_children():child.queue_free()
    var id="wreck_"+w.model+"_0"
    if not g.models.cache.has(id):g.models.cache[id]=load("res://art/"+id+".res")
    hull.mesh=g.models.cache[id]
    hull.material_override.set_shader_parameter("broken_rig",true)
    w.fore=part(g,w,"2")
    w.middle=part(g,w,"1")
    # Keep stays between masts only on the intact model. Each falling spar
    # retains its own yards, canvas, shrouds, pennant and impact scars.
    for key in ["aft","main","fore","grate","keg"]:
        if key=="keg" and w.keg_lost:continue
        if not ResourceLoader.exists("res://art/wreck_"+w.model+"_"+key+".res"):continue
        var node=part(g,w,key)
        var bounds=node.mesh.get_aabb()
        if key=="grate" or key=="keg":
            launch(w,bounds.get_center(),w.age,node)
            continue
        node.material_override=hull.material_override.duplicate()
        var base=bounds.position
        var pole=0. if key=="main" else (-1. if key=="aft" else 1.)
        var x=pole*1.68 if pole!=0. else (.734 if w.model=="galley" else (-.45 if w.model=="wood" else -.22))
        var pivot=Vector3(x,maxf(.87,base.y),0.)
        var side=w.side*(-1. if key=="main" else 1.)
        if w.id%2==0 and key=="fore":side=-side
        var lag=0. if key=="main" else (.31 if pole*w.cut.x>=0. else .89)
        # A fouled shroud takes the mast down with the ship in a capsize.
        if (w.style==1 and key!="main") or (w.style==2 and key=="aft"):lag=w.span
        if w.style in [3,4]:lag+=w.dice.randf_range(.0,1.12)
        if w.instant:lag*=w.dice.randf_range(.12,.55)
        var flight=w.dice.randf_range(1.31,2.04)/w.force
        var kick=w.dice.randf_range(.86,1.73)*(1.33 if w.style in [5,6] else 1.)
        var stay=w.dice.randf_range(3.3,5.2) if key=="main" else w.dice.randf_range(1.3,2.65)
        var float_for=sink_time(w,w.age+lag+flight,stay)
        w.rigs.append({"afloat":float_for,"node":node,"pivot":pivot,"tip":bounds.end.y,"side":side,
            "at":w.age+lag,"duration":flight,"kick":kick,"twist":w.dice.randf_range(-.8,.8)})

# Fold around the submerged end of a broken rib. Keep the same horizontal
# position at the seam. Each piece can lose buoyancy independently.
func hinge(base,x,roll,pitch,drop):
    var keel=Vector3(x,.02,0.)
    var rotated=base.basis*Basis.from_euler(Vector3(roll,0.,pitch))
    var pivot=base*keel
    return Transform3D(rotated,pivot-rotated*keel-Vector3.UP*drop)

func sections(g,w,t):
    var base=w.hull.transform
    w.fore.transform=base
    w.middle.transform=base
    if w.style not in [0,5,6]:return
    var triple=w.style==6
    var cut=CUT_B if w.cut.x>=0. else CUT_A
    var left=CUT_A if triple else cut
    var right=CUT_B if triple else cut
    var sag=smoothstep(.04,w.fold_time,t)
    var settle=smoothstep(.4,w.fold_time+1.8,t)
    var roll=w.side*(.17*sag+.18*settle)
    var bow=smoothstep(.04 if w.bow_first else .51,w.fold_time+.46,t)
    var stern=smoothstep(.51 if w.bow_first else .04,w.fold_time+.46,t)
    var stern_drop=(.09 if w.bow_first else .39)*stern
    var bow_drop=(.42 if w.bow_first else .08)*bow
    # The short end tips further than the long one, with no outward translation.
    w.hull.transform=hinge(base,left,roll,.68*stern/(left+3.08),stern_drop*w.size)
    w.fore.transform=hinge(base,right,-roll*1.38,-.74*bow/(3.22-right),bow_drop*w.size)
    if triple:
        # The exposed hold floods first, opening a gap vertically between the ends.
        var loss=.19*sag+.73*settle
        w.middle.transform=hinge(base,.05,-.23*w.side*sag,0.,loss*w.size)
    else:
        w.middle.transform=w.hull.transform if cut==CUT_B else w.fore.transform
    if t>.36 and not w.has("strained"):
        w.strained=true
        g.powder.emit(g,"wood",w.pos,-14.,.69,.28)
    if t>.52 and t<3.6 and w.age>=w.get("seep_at",0.):
        w.seep_at=w.age+.36
        for seam in ([left,right] if triple else [cut]):
            var joint=base*Vector3(seam,0.,0.)
            if joint.y<-.69*w.size:continue
            g.surface.stamp(Vector2(joint.x,joint.z),Vector2.from_angle(w.dir),.74*w.size,2.72*w.size,2.,.56)

func rig(g,w,r):
    var node=r.node
    var pivot=r.pivot
    var mount=section(w,pivot.x)
    var t=w.age-r.at
    if t<0.:
        node.transform=mount.transform
        return
    if not r.has("base"):
        r.base=mount.to_global(pivot)
        r.release=w.pos
        r.start=mount.basis.orthonormalized().get_rotation_quaternion()
        g.powder.emit(g,"wood",Vector2(r.base.x,r.base.z),-12.,.73+.08*r.kick)
    # Angular acceleration as the last shrouds part. Cross the water plane
    # tip first, then roll horizontal and drift with the wash.
    var u=clampf(t/r.duration,0.,1.)
    var wet=maxf(t-r.duration,0.)
    var mat=node.material_override
    mat.set_shader_parameter("clock",g.clock)
    mat.set_shader_parameter("night",g.tides.night)
    mat.set_shader_parameter("flash",0.)
    mat.set_shader_parameter("bolt",0.)
    mat.set_shader_parameter("slack",smoothstep(.0,.94,u))
    mat.set_shader_parameter("soaked",smoothstep(-.06,.71,wet))
    mat.set_shader_parameter("embers",w.smolder*(1.-smoothstep(.47,1.,u)))
    mat.set_shader_parameter("canvas_damage",w.canvas_damage)
    mat.set_shader_parameter("wear",maxf(w.wear,smoothstep(.0,.96,u)))
    var s=w.size
    var lateral=Vector2.from_angle(w.dir+PI*.5*r.side)
    var afloat=r.afloat
    if wet>afloat:
        node.hide()
        return
    # Keep the velocity of the parent while it coasts under the falling mast.
    var drift=w.pos-r.release+lateral*r.kick*(.66*u*u+.12*(1.-exp(-wet*1.62)))*s
    var pos=r.base+g.to3(drift)
    var soak=smoothstep(maxf(0.,afloat-1.24),afloat,wet) if afloat>.0 else 0.
    var water=Vector2(pos.x,pos.z)
    var bob=swell(water,g.clock)
    var lurch=sin(wet*8.4)*exp(-wet*2.7)
    pos.y=lerpf(r.base.y,.038,u*u)+s*(.42*sin(PI*u)-.24*lurch-1.94*soak)+bob*u*u
    var tilt=r.side*(PI*.5*u*u+.064*lurch+.032*sin(wet*2.3+w.phase)*smoothstep(.0,.6,wet)+.28*soak)
    var yaw=-w.dir+r.twist*(u+.17*(1.-exp(-wet*1.8)))
    var goal=Basis.from_euler(Vector3(tilt,yaw,.08*sin(PI*u)+bob*u*.84))
    var turn=Basis(r.start.slerp(goal.get_rotation_quaternion(),smoothstep(0.,.65,u)))
    # An off-centre yard rolls the rig onto its side as the wet sails pull down.
    var heel=smoothstep(.0,.94,wet)*(.86+.083*sin(2.85*wet+w.phase))
    node.basis=(turn*Basis(Vector3.UP,heel)).scaled(Vector3.ONE*s)
    node.position=pos-node.basis*pivot
    var top=node.to_global(Vector3(pivot.x,r.tip,0.))
    if wet>0.:
        var point=Vector2(top.x,top.z)
        var axis=water.direction_to(point)
        shade(g,water.lerp(point,.5),axis,water.distance_to(point)*1.36,1.04*s,(1.-soak)*smoothstep(.0,.18,wet))
        if wet<.38 and wet>=r.get("crest",.0):
            r.crest=wet+.062
            g.surface.stamp(point.lerp(water,wet*2.52),axis.orthogonal(),1.28*s,.91*s,7.,.77)
        if wet>.54 and soak<.45 and w.age>=r.get("wash",0.):
            r.wash=w.age+.74
            g.surface.stamp(water.lerp(point,.72),axis.orthogonal(),.87*s,1.74*s,2.,.32)
    if (top.y<=.085 or wet>0.) and not r.has("wet"):
        r.wet=w.age
        r.contact=top
        var point=Vector2(top.x,top.z)
        g.surface.stamp(point,lateral,2.82*s,1.46*s,3.,.72)
        g.powder.emit(g,"wash",point,-14.,.88)

func launch(w,origin,at,node=null):
    var dice=w.dice
    var angle=dice.randf_range(-PI,PI)+w.dir
    var size=w.size
    var start=section(w,origin.x).to_global(origin)
    var speed=dice.randf_range(1.86,4.48)*size*w.force
    var lift=dice.randf_range(3.15,6.13)*size
    var gravity=7.9*size
    var time=(lift+sqrt(lift*lift+2.*gravity*maxf(0.,start.y)))/gravity
    var dims=Vector3.ONE if node else Vector3(dice.randf_range(.34,1.09),.073,dice.randf_range(.08,.195))
    var spin=Vector3(dice.randf_range(-7.,7.),dice.randf_range(-3.,3.),dice.randf_range(-6.,6.))
    var yaw=Vector3(0.,-w.dir,0.) if node else Vector3(.1,angle,.35)
    # Only a few solid planks stay afloat. Small splinters disappear on contact.
    var keep=node!=null or (w.floaters<5 and (w.floaters==0 or (dims.x>.69 and dice.randf()<.44)))
    if keep and not node:
        w.floaters+=1
        dims.x=maxf(.79,dims.x)
        dims.z=maxf(.134,dims.z)
    var stay=dice.randf_range(2.6,5.1) if keep else 0.
    var afloat=sink_time(w,at+time,stay)
    w.chunks.append({"afloat":afloat,"at":at,"node":node,"local":origin,"p":start,"v":Vector2.from_angle(angle)*speed,
        "up":lift,"fall":gravity,"spin":spin,"yaw":yaw,"land":time,"scale":dims*size,"shade":dice.randf_range(.57,1.)})

func fly(g,w,c):
    if c.has("gone"):return
    var t=w.age-c.at
    var air=minf(t,c.land)
    var p=c.p+g.to3(c.v*air,air*(c.up-.5*c.fall*air))
    var rotation=Basis.from_euler(c.yaw+c.spin*air)
    var tint=Color.WHITE
    if t>=c.land:
        var wet=t-c.land
        var point=Vector2(p.x,p.z)
        if not c.has("landed"):
            c.landed=true
            if c.node or c.scale.x>w.size*.92:
                g.surface.stamp(point,c.v.normalized(),.84*w.size,.6*w.size,2.,.58)
        if wet>=c.afloat:
            c.gone=true
            if c.node:c.node.hide()
            return
        var settle=smoothstep(.0,.49,wet)
        var soak=smoothstep(maxf(.0,c.afloat-1.12),c.afloat,wet)
        var drag=1.-exp(-wet*3.8)
        point+=c.v*.093*drag+w.v*wet*(.89+c.shade*.44)
        var wave=swell(point,g.clock)
        var angle=Vector2(rotation.x.x,rotation.x.z).angle()+c.spin.y*.069*drag+.14*wave
        var axis=Vector2.from_angle(angle)
        # Preserve the face that landed uppermost, even for inverted planks.
        var inverted=PI if rotation.y.y<0. else 0.
        var roll=inverted+.19*sin(3.5*wet+c.shade*9.)+.42*sin(9.*wet)*exp(-wet*2.8)
        var pitch=swell(point+axis*.57,g.clock)-swell(point-axis*.57,g.clock)
        var flat=Basis.from_euler(Vector3(roll,-angle,pitch+.46*soak))
        rotation=rotation.slerp(flat,settle)
        var plunge=.22*sin(minf(PI,wet*8.6))*exp(-wet*2.)
        var height=(.036+wave*.91)*settle-(plunge+.53*soak)*w.size
        p=g.to3(point,height)
        tint=Color.WHITE.lerp(Color(.62,.73,.78),settle*.8+soak*.2)
        var width=.93 if c.node else .48
        shade(g,point,axis,(1.12 if c.node else 1.53*c.scale.x/w.size)*w.size,width*w.size,(1.-soak)*settle)
        if soak>.14 and not c.has("last_ring"):
            c.last_ring=true
            g.surface.stamp(point,axis,.91*w.size,.61*w.size,3.,.41)
    var turn=rotation*Basis.from_scale(c.scale)
    if c.node:
        c.node.transform=Transform3D(turn,p-turn*c.local)
    elif used<chips.instance_count:
        chips.set_instance_transform(used,Transform3D(turn,p))
        chips.set_instance_color(used,tint*(c.shade*(1.-.54*g.tides.night)))
        used+=1

func update(g,w):
    var elapsed=w.age-w.break_at
    if elapsed>=0. and not w.fore:fracture(g,w)
    if w.fore:
        sections(g,w,elapsed)
        for r in w.rigs:rig(g,w,r)
    for charge in w.charges:
        var delay=w.age-charge.at
        if delay<0. or charge.has("shed"):continue
        charge.shed=true
        if delay>.15 or w.pos.distance_squared_to(g.player.p)>1296.:continue
        var heavy=charge.power>1.5
        var count=[7,10,14,18][g.d.quality] if heavy else 3
        for i in count:launch(w,charge.local,charge.at)
    for c in w.chunks:fly(g,w,c)

func release(w):
    for r in w.rigs:r.node.queue_free()
    for c in w.chunks:
        if c.node:c.node.queue_free()
    w.rigs.clear()
    w.chunks.clear()
    for key in ["fore","middle","hull"]:
        if w[key]:
            w[key].queue_free()
            w[key]=null

