extends RefCounted

const MAP=preload("res://art/squall.png")
var storms=[]
var body
var spray
var rng=RandomNumberGenerator.new()

var simple
func make_skin(cols=48,rows=37,layers=3):
    # Index each lattice directly, keeping a separate UV seam on each cylinder.
    var mesh=SurfaceTool.new()
    mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
    var stride=cols+1
    for shell in layers:
        var offset=shell*stride*(rows+1)
        for j in rows+1:
            for i in cols+1:
                var uv=Vector2(i,j)/Vector2(cols,rows)
                mesh.set_uv(uv)
                mesh.set_uv2(Vector2(shell,0))
                mesh.add_vertex(Vector3(uv.x,uv.y,float(shell)))
                if j and i:
                    var k=offset+j*stride+i
                    for idx in [k-stride-1,k-stride,k,k-stride-1,k,k-1]:mesh.add_index(idx)
    return mesh.commit()

func setup(g):
    rng.seed=655
    body=make_skin()
    simple=make_skin(32,24,2)
    spray=MultiMesh.new()
    spray.transform_format=MultiMesh.TRANSFORM_3D
    spray.use_custom_data=true
    spray.mesh=QuadMesh.new()
    spray.instance_count=288
    for j in spray.instance_count:
        spray.set_instance_transform(j,Transform3D.IDENTITY)
        spray.set_instance_custom_data(j,Color(rng.randf(),rng.randf(),rng.randf(),fposmod(j*.618034,1.)))
    for j in 2:
        var skin=MeshInstance3D.new()
        skin.mesh=body
        var cloud=MultiMeshInstance3D.new()
        cloud.multimesh=spray
        for node in [skin,cloud]:
            g.add_child(node)
            node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            node.custom_aabb=AABB(Vector3(-9,-1,-10),Vector3(18,16,19))
            node.material_override=ShaderMaterial.new()
            var mat=node.material_override
            mat.shader=preload("res://squall.gdshader") if node==skin else preload("res://spray.gdshader")
            mat.render_priority=2 if node==skin else 1
            mat.set_shader_parameter("turbulence",MAP)
            mat.set_shader_parameter("salt",float(j)*3.42)
            node.hide()
        storms.append([skin,cloud])

# Thunder in the storm sea had a flash and a sound but no lightning. It falls well clear of the ship.
var lit=0.
func thunder(g,home):
    var struck=g.strike>.3 and lit<=.3
    lit=g.strike
    if home or not struck or g.mode!="play" or g.r.get("zone",0)!=2 or g.r.has("fall"):return
    var at=g.player.p+Vector2(rng.randf_range(4.,7.)*(1. if rng.randf()<.5 else -1.),rng.randf_range(-9.,2.))
    g.r.links.append([at+Vector2(rng.randf_range(-2.,2.),-13.),at,g.r.time+.34])
    g.effect(at,"splash")

func update(g,home):
    thunder(g,home)
    var surge=0.
    var lite=g.d.quality==0 or (g.d.quality==1 and g.enemies.size()>=18) or (not g.ui.desktop and g.d.adaptive and g.meter.scale<g.meter.base-.06)
    spray.visible_instance_count=70 if lite else [82,138,210,288][g.d.quality]
    for j in 2:
        var alive=not home and g.mode not in ["result","victory"]
        var center=Vector2.ZERO
        var hostile=false
        var life=0.
        var elapsed=0.
        var radius=5.
        if alive and j==0 and g.funnel>0.:
            center=g.vortex
            elapsed=g.r.get("funnel_age",.6)
            life=g.funnel
            if g.branch_of(5)==1:radius=7.
        elif alive and j==1 and g.r.get("extra_vortex")!=null:
            var x=g.r.extra_vortex
            center=x[0]
            life=x[1]-g.r.time
            hostile=x[2]
            elapsed=g.r.time-x[3] if x.size()>=4 else .6
            if hostile:radius=8.
        var power=smoothstep(-.06,.37,elapsed)*smoothstep(.0,.54,life)
        var pulse=pow(max(0.,sin(g.clock*6.+float(j)*4.)),19.) if g.d.flashes else 0.
        surge=max(surge,power*clampf(1.-center.distance_to(g.player.p)*.037,0.,1.))
        g.surface.surf.gales[j]=[center,radius*1.06,power]   # the hole in the sea itself: fury/surf.gd
        var mesh=simple if lite else body
        if power>.001 and storms[j][0].mesh!=mesh:storms[j][0].mesh=mesh
        # A whirlpool is a hole in the sea. Only the storm of the gale hull stands up as a waterspout.
        if power>.001 and j==0:g.artillery.pyre.shows.whirl(center,power,hostile,j)
        for node in storms[j]:
            node.visible=power>.001 and j==0
            if not node.visible:continue
            node.position=g.to3(center)
            var mat=node.material_override
            mat.set_shader_parameter("age",max(.0,elapsed))
            mat.set_shader_parameter("gust",sin(g.wildlife.wind))
            mat.set_shader_parameter("power",power)
            mat.set_shader_parameter("hostile",hostile and int(g.r.get("zone",0))!=11)
            mat.set_shader_parameter("night",g.tides.night)
            mat.set_shader_parameter("bolt",pulse)
    return surge

