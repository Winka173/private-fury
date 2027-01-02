extends RefCounted
# Waves with a body: the wall of the tides, the sea of a tipped bottle, the rings a hull or a beast throws off.
# Only the picture. Where a wave is, when it strikes and where its way through lies is decided in kings.gd and bottle.gd.
const SHADER=preload("res://swell.gdshader")
# Cross sections from the wake behind (x<0) over the crest (x=0) to the trough in front: [place, swell x, swell y, breaker x, breaker y]
const CUT=[[0.,-8.2,0.,-8.2,0.],[.07,-6.1,0.,-6.1,0.],[.14,-4.3,.02,-4.4,.02],[.21,-3.1,.13,-3.3,.10],[.28,-2.15,.34,-2.4,.28],[.35,-1.4,.60,-1.6,.55],[.42,-.72,.85,-.85,.86],
    [.50,0.,1.,-.05,1.05],[.555,.30,.93,.50,1.04],[.61,.55,.76,.90,.84],[.655,.74,.57,.98,.60],[.71,.90,.39,.62,.50],[.77,1.06,.22,.52,.24],[.84,1.28,.08,.78,.07],[.90,1.65,.02,1.45,.02],[1.,2.6,0.,2.7,0.]]
var meshes={}
var tones={}
var thrown=[]      # rings a leaping body leaves: [place, when, how far, how high]

func mesh_of(tier):
    if meshes.has(tier):return meshes[tier]
    var n=[30,44,60,60][tier]
    var rows=range(CUT.size())
    if tier==0:rows=[0,2,3,5,6,7,8,9,10,12,13,15]
    var dice=RandomNumberGenerator.new()
    dice.seed=41
    var points=PackedVector3Array()
    var normals=PackedVector3Array()
    var uv=PackedVector2Array()
    var uv2=PackedVector2Array()
    var tint=PackedColorArray()
    var index=PackedInt32Array()
    for k in rows.size():
        var c=CUT[rows[k]]
        # Where the water turns here, half swell, half breaker.
        var lean=Vector3.ZERO
        for j in [1,3]:
            var run=CUT[rows[mini(k+1,rows.size()-1)]]
            var was=CUT[rows[maxi(k-1,0)]]
            lean+=Vector3(-(run[j+1]-was[j+1])*1.7,run[j]-was[j],0.).normalized()
        lean=lean.normalized()
        for i in n+1:
            # Every second row is shifted by half a step: facets, not a grid.
            var z=-1.+2.*(i+(.5 if k%2 and i>0 and i<n else 0.)+(dice.randf_range(-.2,.2) if i>0 and i<n else 0.))/n
            var j=dice.randf_range(-.09,.09) if i>0 and i<n else 0.
            points.append(Vector3(c[1]+j,c[2],minf(1.,z)))
            uv.append(Vector2(c[0],0.))
            uv2.append(Vector2(c[3]+j,c[4]))
            normals.append(lean)
            tint.append(Color(0,0,0))
    for k in rows.size()-1:
        for i in n:
            var a=k*(n+1)+i
            var b=a+n+1
            index.append_array([a,b,a+1,a+1,b,b+1] if k%2 else [a,b,b+1,a,b+1,a+1])
    # Drops of spray, each a small eight-sided grain.
    for i in [0,70,130,190][tier]:
        var z=dice.randf_range(-1.,1.)
        var own=Vector2(dice.randf(),dice.randf())
        var way=Vector2(dice.randf(),dice.randf())
        var first=points.size()
        for corner in [Vector3.UP,Vector3.RIGHT,Vector3.BACK,Vector3.LEFT,Vector3.FORWARD,Vector3.DOWN]:
            points.append(Vector3(0,0,z))
            normals.append(corner)
            uv.append(own)
            uv2.append(way)
            tint.append(Color(1,0,0))
        for f in 4:
            index.append_array([first,first+1+f,first+1+(f+1)%4,first+5,first+1+(f+1)%4,first+1+f])
    var arrays=[]
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=points
    arrays[Mesh.ARRAY_NORMAL]=normals
    arrays[Mesh.ARRAY_TEX_UV]=uv
    arrays[Mesh.ARRAY_TEX_UV2]=uv2
    arrays[Mesh.ARRAY_COLOR]=tint
    arrays[Mesh.ARRAY_INDEX]=index
    var out=ArrayMesh.new()
    out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
    meshes[tier]=out
    return out

# The colours of each sea are read from the water itself, so a wave always belongs to the sea it runs on.
func tone(name_of,zone):
    if tones.is_empty():
        for key in ["DEEP","SHOAL","FOAM"]:
            var code=preload("res://water.gdshader").code
            var from=code.find("const vec3 "+key+"[")
            var body=code.substr(from,code.find("};",from)-from)
            tones[key]=[]
            var find=RegEx.create_from_string("vec3\\(([^)]*)\\)")
            for hit in find.search_all(body.substr(body.find("{"))):
                var v=hit.get_string(1).split_floats(",")
                tones[key].append(Vector3(v[0],v[1],v[2]) if v.size()>2 else Vector3.ONE*v[0])
    return tones[name_of][clampi(zone+1,0,tones[name_of].size()-1)]

# look: high, wide, curl, half, gap, open, ring, rise, wash, dye
func wave(g,key,p,angle,look):
    var node=g.extras.get(key)
    if node==null:
        node=MeshInstance3D.new()
        node.material_override=ShaderMaterial.new()
        node.material_override.shader=SHADER
        node.material_override.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
        node.material_override.set_shader_parameter("seed",fposmod(hash(key)*.0137,6.2))
        node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        node.custom_aabb=AABB(Vector3(-24,-1,-24),Vector3(48,6,48))
        g.add_child(node)
        g.extras[key]=node
    node.mesh=mesh_of(g.d.quality)
    node.visible=true
    node.position=g.to3(p)
    node.rotation=Vector3(0.,-angle,0.)
    var mat=node.material_override
    var zone=int(g.r.get("zone",-1))
    var storm=minf(1.,g.wildlife.rain+g.squall*.41)
    for pair in [["deep",tone("DEEP",zone)],["shoal",tone("SHOAL",zone)],["foam",tone("FOAM",zone)],["clock",g.clock],["night",g.tides.night],["amber",g.tides.amber],
        ["gloom",storm*(.34 if zone==4 else (.62 if zone==5 or zone>=7 else 1.))],["bolt",pow(maxf(0.,g.strike/.42),2.) if g.d.flashes else 0.],
        ["fine",g.d.quality>0],["high",look.get("high",1.6)],["wide",look.get("wide",1.)],["curl",look.get("curl",.6)],["half_",look.get("half",13.)],["gap",look.get("gap",0.)],["open",look.get("open",0.)],
        ["ring",look.get("ring",0.)],["rise",look.get("rise",1.)],["wash",look.get("wash",1.)],["dye",look.get("dye",Vector3.ONE)],["glow",look.get("glow",Vector4.ZERO)]]:mat.set_shader_parameter(pair[0],pair[1])
    return node

# Everything that runs outward over the water in a ring. Called by kings.gd with its own pictures.
func rings(g):
    var r=g.r
    if r.has("surge"):
        # The barrage of the Flying Fish, the roar of the Sea Dragon: the hull throws the sea off on all sides.
        for k in (2 if g.d.quality>0 else 1):
            var t=(r.time-r.surge[1]-.16*k)/.95
            if t<=0. or t>=1.:continue
            var roar=r.surge.size()>2
            wave(g,"surge%d"%k,r.surge[0],0.,{"ring":1.4+8.*(1.-pow(1.-t,2.2)),"half":13.,"high":(.9 if roar else 1.75)*[1.,.55][k]*(1.-.45*t),"wide":.55+.35*t,"curl":(.35 if roar else .95)*(1.-.5*t),
                "rise":smoothstep(0.,.14,t)*smoothstep(1.,.62,t),"wash":.9,"glow":Vector4(1.,.76,.48,.55) if roar else Vector4.ZERO})
    if r.has("arms"):
        # The whale of the conch: the sea swells over its back, flies apart when it leaps and again where it falls.
        for w in r.arms.whales:
            if r.time>=w.go-.12 and not w.has("leap"):
                w.leap=true
                thrown.append([w.p,w.go-.12,5.4,1.25])
                thrown.append([w.p+Vector2.from_angle(w.dir)*4.2,w.go+1.42,6.2,1.6])
    for k in range(thrown.size()-1,-1,-1):
        var x=thrown[k]
        var t=(r.time-x[1])/.95
        if t>=1. or t<-3.:thrown.remove_at(k)
        elif t>0.:wave(g,"thrown%d"%(k%4),x[0],0.,{"ring":.7+x[2]*(1.-pow(1.-t,1.9)),"high":x[3]*(1.-.55*t),"wide":.34+.26*t,"curl":.9*(1.-.4*t),"rise":smoothstep(0.,.12,t)*smoothstep(1.,.6,t),"wash":.9})
    if not r.has("sea"):return
    var n=0
    for s in r.sea.rings:
        n+=1
        # A ring of fire is fire, not water.
        if s.has("fire") or r.time<s.go-.25 or s.p.distance_squared_to(g.player.p)>1100.:continue
        var reach=.8+maxf(0.,r.time-s.go)*s.speed
        var tone=s.tone
        wave(g,"roll%d"%n,s.p,s.dir,{"ring":reach,"open":s.open,"high":1.15,"wide":minf(.72,.25+.12*reach),"curl":.55,"rise":smoothstep(s.go-.25,s.go+.35,r.time)*smoothstep(0.,.6,s.until-r.time),
            "wash":.6,"glow":Vector4(tone.r,tone.g,tone.b,.85)})
