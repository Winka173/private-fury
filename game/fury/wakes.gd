extends RefCounted
# One wake for every ship: two arms that open behind it, churned water between, all of it fading with age (furrow.gdshader),
# and the bow wave at its stem (wake.gdshader). A step of the way is written once and then left alone.
const LIMIT=960
const Hulls=preload("res://fury/hulls.gd")
const Foes=preload("res://fury/foes.gd")
var bed
var material
var stem
var cursor=0
var written=0
var runs={}
var paper=0.

func setup(g):
    material=ShaderMaterial.new()
    material.shader=preload("res://furrow.gdshader")
    material.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
    material.render_priority=-1
    bed=g.artillery.batch(g,strip(8,3),material,LIMIT,true)
    stem=bow()

func strip(across,along):
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for j in along+1:
        for i in across+1:st.add_vertex(Vector3(-1.+2.*i/across,0.,float(j)/along))
    for j in along:
        for i in across:
            var a=j*(across+1)+i
            for k in [a,a+1,a+across+1,a+1,a+across+2,a+across+1]:st.add_index(k)
    return st.commit()

func bow():
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var base=0
    for part in 2:
        var n=18 if part==0 else 20
        var m=5 if part==0 else 2
        for side in [-1.,1.]:
            for j in m+1:
                for i in n+1:
                    st.set_uv2(Vector2(part,0.))
                    # The sheet is cut in facets: every second row stands half a step further.
                    var a=(i+(.5 if part==0 and j%2 and i>0 and i<n else 0.))/float(n)
                    st.add_vertex(Vector3(a,float(j)/m,side))
            for j in m:
                for i in n:
                    var a=base+j*(n+1)+i
                    for k in [a,a+1,a+n+1,a+1,a+n+2,a+n+1]:st.add_index(k)
            base+=(n+1)*(m+1)
    return st.commit()

func clear():
    cursor=0
    written=0
    runs.clear()
    if bed:bed.visible_instance_count=0

func next():
    var at=cursor
    cursor=(cursor+1)%LIMIT
    written=mini(written+1,LIMIT)
    return at

func write(slot,a,b,size,dye,weight):
    bed.set_instance_transform(slot,Transform3D(Basis(Vector3(a.p.x,a.p.y,a.t),Vector3(b.p.x,b.p.y,b.t),Vector3(a.n.x,a.n.y,a.s)),Vector3(b.n.x,b.n.y,b.s)))
    bed.set_instance_custom_data(slot,Color(size,dye,a.way,weight))

# The stern of a ship under way draws the live end of its furrow. Every so often that end is left behind for good.
func lay(g,b,dye):
    var axis=Vector2.from_angle(b.dir)
    var size=maxf(.3,b.size*(.72 if b.model.begins_with("beast") else 1.))
    var speed=clampf(b.water_speed/8.,0.,1.1)
    var p=b.p-axis*(form(g,b).x*.80*b.size)
    var run=runs.get(b.id)
    if run and (run.last.distance_squared_to(p)>6. or g.clock-run.seen>.5):run=null
    if speed<.045:
        runs.erase(b.id)
        return
    if run==null:
        run={"end":{"p":p,"t":g.clock,"n":axis.orthogonal(),"s":0.,"way":0.},"slot":next(),"last":p,"seen":g.clock,"along":axis}
        runs[b.id]=run
    var step=p-run.end.p
    var far=step.length()
    if p.distance_squared_to(run.last)>.000004:run.along=run.along.slerp((axis*.45+run.last.direction_to(p)*.55).normalized(),.35) if run.along.dot(axis)>-.5 else axis
    run.last=p
    run.seen=g.clock
    var now={"p":p,"t":g.clock,"n":run.along.orthogonal().normalized(),"s":speed,"way":run.end.way+far}
    write(run.slot,run.end,now,size,dye,.72 if b.role==-1 else 1.)
    if far>(.62 if b.id==g.player.id else .85)*maxf(.55,size):
        run.end=now
        run.slot=next()
        write(run.slot,now,now,size,dye,0.)

func form(g,b):
    if g.mode=="home":return Vector3(Hulls.STERN[g.dock.hull],Hulls.NOSE[g.dock.hull],Hulls.SIDE[g.dock.hull])
    if b.has("waterline"):return b.waterline
    var f=Hulls.COMMON
    if b.has("foe"):f=Foes.FORM.get(b.foe,f)
    elif not b.model.begins_with("beast"):
        var i=g.pilot if b.id==g.player.id else (b.form if b.has("form") else (-1 if b.get("role",0)<0 else Hulls.Fleet.NAME.find(g.hull_of(b).trim_prefix("tier_").get_slice("_",0))))
        if i>=0 and i<Hulls.STERN.size():f=[Hulls.STERN[i],Hulls.NOSE[i],Hulls.SIDE[i]]
    b.waterline=Vector3(f[0],f[1],f[2])
    return b.waterline

# The bow wave is a mesh on the view that sea.gd already places and turns.
func dress(g,b):
    if not b.has("stemmed"):
        b.stemmed=true
        b.wake.mesh=stem
        b.wake.custom_aabb=AABB(Vector3(-5,-1,-4),Vector3(10,4,8))
        b.wake.material_override.set_shader_parameter("seed",fposmod(b.get("phase",0.)*3.7,9.))
    b.wake.scale=Vector3.ONE*b.size
    var f=form(g,b)
    if b.get("stem_form")!=f:
        b.stem_form=f
        b.wake.material_override.set_shader_parameter("hull",f)

func update(g,home,dye):
    material.set_shader_parameter("clock",g.clock)
    material.set_shader_parameter("paper",paper)
    material.set_shader_parameter("night",g.tides.night)
    if home and g.ui.sheet!="wear":written=0
    if not home:material.set_shader_parameter("run",Vector2.ZERO)
    material.set_shader_parameter("fine",g.d.quality>0)
    for b in g.views.values():
        if not is_instance_valid(b.wake) or not b.wake.visible:continue
        dress(g,b)
        if not home and (b.id==g.player.id or b.p.distance_squared_to(g.player.p)<480.):lay(g,b,dye if b.id==g.player.id else 0)
    for id in runs.keys():
        if g.clock-runs[id].seen>1.:runs.erase(id)
    bed.visible_instance_count=written

# In port the ship lies still and the water is made to run past it: the whole furrow is written anew, already of every age.
func run_past(g,b,dye):
    dress(g,b)
    var axis=Vector2.from_angle(b.dir)
    var size=b.size
    var ends=[]
    for i in 15:
        var back=i*.95*size
        ends.append({"p":g.player.p-axis*(form(g,b).x*.80*size+back),"t":g.clock-back/5.2,"n":axis.orthogonal(),"s":.72,"way":-back-g.clock*5.2})
    for i in 14:write(i,ends[i+1],ends[i],size,dye,1.)
    cursor=14
    written=14
    bed.visible_instance_count=14
    material.set_shader_parameter("run",axis*g.clock*5.2)
