extends RefCounted
# How the sea answers what is in it. Shared by the whole game, so nothing looks pasted on:
#   wakes       fury/wakes.gd, the furrow and the bow wave of every ship
#   touch()     foam ring, wet edge and short shadow under anything that stands or floats (seaside.gdshader)
#   whirl()     a whirlpool, coloured by its sea (whirlpool.gdshader)
#   lamps       the beacon on its rock with a turning beam, the ghost light, and the mist both belong to
# Only pictures. Called once a frame by fury/feel.gd, after all things have been placed.
const MOST=72
# Things known by the first letters of their key in g.extras: reach on the water, height.
const THINGS={"powder":[.60,.5],"laid":[.66,.5],"mine":[.72,.5],"foemine":[.64,.5],"bells":[.78,1.3],"gates":[.52,2.6],"clue":[.6,.8],"fort":[1.2,2.],"drift":[.95,.7],"icelock":[1.,.7],"pearl":[1.3,.6],
    "crosses":[.8,.5],"buttons":[.9,.3],"rafts":[.75,.4],"storm":[.72,.6],"spiral":[.50,.4],"save":[1.5,1.],"bottle":[.8,.4],"fireshipc":[.7,.6],"event":[1.,.8],"coin":[.46,.4],"ware":[.62,.5],"cargo":[.9,.6]}
# Keys that start alike but fly, glow or lie under something else.
const LOOSE=["starsb","minefield","raftsm","bottlew","driftw","savew","savef","bottley"]
var wakes=preload("res://fury/wakes.gd").new()
var touches
var skin
var used=0
var pools=[]
var pooled=0
var mist
var thick=0.
var rock
var beam
var flame
var reach_of={}
var gales=[[Vector2.ZERO,5.,0.],[Vector2.ZERO,5.,0.]]   # the two whirls of tempest.gd: where, how wide, how strong

func setup(g):
    wakes.setup(g)
    var quad=PlaneMesh.new()
    quad.size=Vector2.ONE
    skin=coat("res://seaside.gdshader",-1)
    touches=g.artillery.batch(g,quad,skin,MOST,true)

func coat(path,order=0):
    var mat=ShaderMaterial.new()
    mat.shader=load(path)
    mat.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
    mat.render_priority=order
    return mat

func clear():
    wakes.clear()
    thick=0.
    used=0
    pooled=0
    for n in pools+[mist,rock,beam,flame]:
        if n:n.hide()
    if touches:touches.visible_instance_count=0

func touch(p,reach,high=.5,strength=.98,kind=0.):
    if used>=MOST:return
    touches.set_instance_transform(used,Transform3D(Basis.from_scale(Vector3(4.6*reach,1.,4.6*reach)),Vector3(p.x,.031,p.y)))
    touches.set_instance_custom_data(used,Color(reach,high,fposmod(p.x*.37+p.y*.71,1.),kind+clampf(strength,0.,.98)))
    used+=1

func whirl(g,p,radius,power,deep=2.6):
    if power<=.01:return
    if pooled>=pools.size():
        var node=MeshInstance3D.new()
        node.mesh=PlaneMesh.new()
        node.mesh.size=Vector2(2.,2.)
        node.material_override=coat("res://whirlpool.gdshader",-2)
        node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        node.custom_aabb=AABB(Vector3(-16,-1,-16),Vector3(32,2,32))
        g.add_child(node)
        pools.append(node)
    var node=pools[pooled]
    pooled+=1
    node.show()
    node.position=g.to3(p,.021+.0015*pooled)
    var zone=int(g.r.get("zone",0))
    var tone=g.kings.swell.tone
    var storm=minf(1.,g.wildlife.rain+g.squall*.41)
    for pair in [["deep",tone.call("DEEP",zone)],["shoal",tone.call("SHOAL",zone)],["foam",tone.call("FOAM",zone)],["clock",g.clock],["night",g.tides.night],["amber",g.tides.amber],["fine",g.d.quality>0],
        ["gloom",storm*(.34 if zone==4 else (.62 if zone==5 or zone>=7 else 1.))],["power",power],["radius",radius],["deep_",deep],["paper",wakes.paper]]:node.material_override.set_shader_parameter(pair[0],pair[1])

# Everything for one frame.
func draw(g):
    used=0
    pooled=0
    # Snow in the ice sea and ash on the chart leave no rings.
    var wet=0. if g.mode=="home" or int(g.r.get("zone",0)) in [3,11] else smoothstep(.10,.6,g.wildlife.rain)
    g.models.ocean.set_shader_parameter("rain",wet)
    var sheet=g.surface.material.get_shader_parameter("paper")
    wakes.paper=sheet if sheet!=null else 0.
    if g.mode in ["play","pause"]:
        for w in gales:whirl(g,w[0],w[1],w[2])
        meet(g)
        if g.r.has("sea"):
            for f in g.r.sea.fields:
                if f.kind=="whirl" and f.p.distance_squared_to(g.player.p)<900.:
                    whirl(g,f.p,f.radius*.86,smoothstep(0.,.7,g.r.time-f.born)*smoothstep(0.,.6,f.until-g.r.time),3.2)
        lamps(g)
    else:
        thick=0.
        for n in [mist,rock,beam,flame]:
            if n:n.hide()
    for i in range(pooled,pools.size()):pools[i].hide()
    for pair in [["clock",g.clock],["night",g.tides.night],["paper",wakes.paper]]:skin.set_shader_parameter(pair[0],pair[1])
    touches.visible_instance_count=used

# Every loose thing the other files have put on the sea this frame.
func meet(g):
    for key in g.extras:
        var node=g.extras[key]
        if not node.visible:continue
        var form=form_of(key)
        if form==null or node.position.y<-.75 or node.position.y>1.1:continue
        var p=Vector2(node.position.x,node.position.z)
        if p.distance_squared_to(g.player.p)>620.:continue
        touch(p,form[0],form[1],.98*smoothstep(-.75,-.25,node.position.y)*(1.-smoothstep(.55,1.1,node.position.y)))

func form_of(key):
    if reach_of.has(key):return reach_of[key]
    var found=null
    var word=str(key)
    if not LOOSE.any(func(w):return word.begins_with(w)):
        for k in THINGS:
            if word.begins_with(k):
                found=THINGS[k]
                break
    if reach_of.size()>600:reach_of.clear()
    reach_of[key]=found
    return found

# The flat stone of the skipping gun: blue slate with one white vein.
var slate
func pebble(g):
    if slate==null:
        slate=ShaderMaterial.new()
        slate.shader=load("res://skerry.gdshader")
        slate.set_shader_parameter("loose",true)
        slate.set_shader_parameter("tone",Vector3(.40,.44,.50))
    slate.set_shader_parameter("night",g.tides.night)
    slate.set_shader_parameter("amber",g.tides.amber)
    return slate

# ---- the beacon, the ghost light and the mist

func lamps(g):
    var r=g.r
    var near=r.has("beacon") and r.beacon.distance_squared_to(g.player.p)<900.
    if near:
        if rock==null:build(g)
        # The tower of sea.gd is set on a rock of its own; the second lamp of the kings is not needed then.
        rock.show()
        rock.position=g.to3(r.beacon,-.10)
        rock.material_override.set_shader_parameter("clock",g.clock)
        rock.material_override.set_shader_parameter("night",g.tides.night)
        rock.material_override.set_shader_parameter("amber",g.tides.amber)
        var tower=g.extras.get("beacon")
        if tower:tower.position=g.to3(r.beacon+Vector2(.05,-.10),TOP)
        if g.extras.has("lamp_buoy"):g.extras.lamp_buoy.hide()
        touch(r.beacon+Vector2(.0,.10),1.24,1.1)
        beam.show()
        beam.position=g.to3(r.beacon+Vector2(.05,-.10),TOP)
        beam.rotation.y=-g.clock*.85
        beam.material_override.set_shader_parameter("clock",g.clock)
        beam.material_override.set_shader_parameter("power",.62+.5*maxf(g.tides.night,thick*.6))
    elif rock:
        rock.hide()
        beam.hide()
    var light=null
    for c in r.get("calls",[]):
        if c.id=="wisp":light=c
    if light:
        if flame==null:
            flame=MeshInstance3D.new()
            flame.mesh=QuadMesh.new()
            flame.mesh.size=Vector2(2.,2.)
            flame.material_override=coat("res://ghost_flame.gdshader",2)
            flame.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            flame.extra_cull_margin=4.
            g.add_child(flame)
        var gone=smoothstep(0.,.6,r.time-light.born)*smoothstep(0.,.8,light.until-r.time)
        if g.extras.has("wisp"):g.extras.wisp.hide()
        flame.visible=gone>.02
        flame.position=g.to3(light.p,1.2+.16*sin(g.clock*2.1))
        flame.scale=Vector3.ONE*(1.5+.05*sin(g.clock*3.3))*gone
        flame.material_override.set_shader_parameter("clock",g.clock)
        touch(light.p+Vector2(0.,.15),1.75+.10*sin(g.clock*3.3),0.,.9*gone,1.)
    elif flame:flame.hide()
    haze(g,near)

const TOP=.78
func haze(g,near):
    var r=g.r
    # The same rule that shortens the guns: sea.gd, combat.gd.
    var shut=bool(r.get("fog",false)) and not g.buff("light") or g.buff("mist")
    var dt=g.get_process_delta_time() if not g.test else 1./30.
    thick=move_toward(thick,1. if shut else 0.,dt*(.55 if shut else .8))
    if thick<=.005:
        if mist:mist.hide()
        return
    if mist==null:
        mist=MultiMeshInstance3D.new()
        var mm=MultiMesh.new()
        mm.transform_format=MultiMesh.TRANSFORM_3D
        mm.use_custom_data=true
        mm.mesh=QuadMesh.new()
        mm.mesh.size=Vector2(2.,2.)
        mm.instance_count=26
        for i in 26:
            var row=float(i%2)
            mm.set_instance_transform(i,Transform3D.IDENTITY)
            mm.set_instance_custom_data(i,Color(fposmod(i*.618,1.),TAU*(i+.35*sin(i*4.1))/26.,row*(.8+.2*sin(i*2.7)),2.9+1.3*row+.7*sin(i*1.9)))
        mist.multimesh=mm
        mist.material_override=coat("res://sea_mist.gdshader",3)
        mist.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        g.add_child(mist)
    mist.show()
    mist.multimesh.visible_instance_count=[14,20,26,26][g.d.quality]
    mist.custom_aabb=AABB(Vector3(g.player.p.x-40.,-5.,g.player.p.y-40.),Vector3(80,20,80))
    var at=r.get("beacon",Vector2.ZERO) if near else Vector2.ZERO
    for pair in [["clock",g.clock],["night",g.tides.night],["thick",thick],["centre",Vector3(g.player.p.x,g.player.p.y,0.)],["lamp",Vector3(at.x,at.y,float(near))]]:mist.material_override.set_shader_parameter(pair[0],pair[1])

# A skerry cut by hand: two rough drums and a few loose blocks, each face with its own light.
func build(g):
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var dice=RandomNumberGenerator.new()
    dice.seed=23
    var sun=Vector3(.52,.78,-.20).normalized()
    var face=func(a,b,c,tone):
        var n=(b-a).cross(c-a).normalized()
        if n.y<-.05:n=-n
        var light=.52+.62*maxf(0.,n.dot(sun))
        st.set_color(Color(tone.r*light,tone.g*light,tone.b*(light*.9+.1)))
        for v in [a,b,c]:st.add_vertex(v)
    var lump=func(at,wide,high,sides,tone):
        var rows=[]
        for k in 3:
            var row=[]
            for i in sides:
                var turn=TAU*(i+.5*(k%2)+dice.randf_range(-.18,.18))/sides
                var out=wide*[1.12,.92,.62][k]*dice.randf_range(.86,1.12)
                row.append(at+Vector3(cos(turn)*out,high*[-.15,.52,1.][k]*(1. if k==0 else dice.randf_range(.92,1.06)),sin(turn)*out*.86))
            rows.append(row)
        for k in 2:
            for i in sides:
                var a=rows[k][i]
                var b=rows[k][(i+1)%sides]
                var c=rows[k+1][i]
                var d=rows[k+1][(i+1)%sides]
                var own=tone.lightened(dice.randf_range(0.,.10))
                if k%2==0:
                    face.call(a,b,c,own)
                    face.call(b,d,c,own)
                else:
                    face.call(a,b,d,own)
                    face.call(a,d,c,own)
        var top=at+Vector3(0,high,0)
        for i in sides:face.call(rows[2][i],rows[2][(i+1)%sides],top,tone.lightened(.14))
    lump.call(Vector3.ZERO,1.18,TOP+.10,9,Color("7d7f86"))
    lump.call(Vector3(-1.05,0,.35),.50,.42,6,Color("6c6f78"))
    lump.call(Vector3(.95,0,.55),.42,.34,6,Color("777a80"))
    lump.call(Vector3(.55,0,-1.0),.48,.50,6,Color("6a6d75"))
    lump.call(Vector3(-.55,0,1.02),.26,.20,5,Color("80838a"))
    rock=MeshInstance3D.new()
    rock.mesh=st.commit()
    rock.material_override=ShaderMaterial.new()
    rock.material_override.shader=load("res://skerry.gdshader")
    rock.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    g.add_child(rock)
    # The beam: two blades through the lamp, and the band of light they drag over the sea.
    var ray=SurfaceTool.new()
    ray.begin(Mesh.PRIMITIVE_TRIANGLES)
    var lamp=LAMP
    for flat in 2:
        var wide=Vector3(0,0,1) if flat==0 else Vector3.UP
        for v in [[.12,-.10,0.],[11.5,-1.35,1.],[11.5,1.35,1.],[.12,-.10,0.],[11.5,1.35,1.],[.12,.10,0.]]:
            ray.set_color(Color.BLACK)
            ray.set_uv(Vector2(v[2],signf(v[1])))
            ray.add_vertex(Vector3(v[0],lamp,0)+wide*v[1]+Vector3.DOWN*v[2]*(lamp+.2))
    for v in [[1.5,-.25,0.],[14.5,-2.1,1.],[14.5,2.1,1.],[1.5,-.25,0.],[14.5,2.1,1.],[1.5,.25,0.]]:
        ray.set_color(Color(1,0,0))
        ray.set_uv(Vector2(v[2],signf(v[1])))
        ray.add_vertex(Vector3(v[0],.06-TOP,v[1]))
    beam=MeshInstance3D.new()
    beam.mesh=ray.commit()
    beam.material_override=coat("res://lamp_beam.gdshader",2)
    beam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    beam.extra_cull_margin=14.
    g.add_child(beam)
const LAMP=1.35
