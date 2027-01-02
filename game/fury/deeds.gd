extends RefCounted
# How each ship's passive and skill look. Only pictures: what they do is in fury/skills.gd.
# skill() is called once at the press; draw() runs every frame and reads what the rules keep in the run (honey, smoke, saws, flame,
# bound, tide, drain ...); marks() lays the flat signs on the water through feel.put().
const STEEL=[Color("dfe9ee"),Color("9fb2bd"),Color("6d808c"),Color("46545f")]
const SULPHUR=[Color("c9c08e"),Color("a89f78"),Color("e2dbb4"),Color("7f7a62")]
const BLOOD=[Color("e0202c"),Color("ff5a52"),Color("9c1020")]
const THREAD=Color("e8364a")
var pyre
var sheet
var saw
var plate
var skin
var last=0.
var step=0          # how many thirtieths of a second this frame is worth
var n=0
var seen={}

func skill(g,id):
    pyre=g.artillery.pyre
    var p=g.to3(g.player.p,1.)
    var size=g.player.size
    if id in [0,8,15,16,21]:pyre.shows.salvo(g,id)
    match id:
        1:
            pyre.light(p,6.,.3,Color("e9fbff"),.9,pyre.STAR)
            for k in pyre.few(16):
                var a=k*TAU/pyre.few(16)
                pyre.puff(g.to3(g.player.p,.2)+Vector3(cos(a),0.,sin(a))*size*1.6,Vector3(cos(a)*6.,.6,sin(a)*6.),.3,.95,.9,Color("eefaff"),.6,0.,2.)
        2:
            for k in pyre.few(14):
                var side=1. if k%2 else -1.
                pyre.lump_at(bow(g,1.,.3),g.to3(Vector2(-3.,side*pyre.r(2.,6.)).rotated(g.player.dir))+Vector3.UP*pyre.r(2.,5.),.2,pyre.r(.3,.6),.7,pyre.SOLID,Color("eafaff"),1.,-9.)
        3:
            for k in pyre.few(26):
                var a=pyre.dice.randf()*TAU
                var far=pyre.r(2.,6.5)
                pyre.lump_at(p,Vector3(cos(a)*far*1.3,pyre.r(5.,8.),sin(a)*far*1.3),.18,pyre.r(.3,.55),.85,pyre.SOLID,[Color("ffb21e"),Color("ffd257"),Color("d97a08")][k%3],1.05,-12.,.3)
        5:pyre.light(p,6.,.25,pyre.WARM,1.,pyre.STAR)
        7:
            pyre.light(p,5.5,.35,Color("dfefff"),1.,pyre.STAR)
            for k in 14:pyre.dart(side_at(g,pyre.r(-1.,1.),1. if k%2 else -1.,1.),pyre.way(3.,4.),.05,.5,.5,pyre.SPARK,pyre.WARM,1.,-8.)
        12:
            pyre.light(p,7.,.4,Color("ff3324"),1.,pyre.STAR)
            pyre.shows.show("rage",p,1.6)
        14:for k in pyre.few(22):cloud(g,1.8)
        18:pyre.light(p,5.,.35,THREAD,1.,pyre.STAR)
        21:pyre.light(p,6.,.4,Color("ffe27a"),1.,pyre.STAR)
        24:
            for to in g.r.paid_out[0]:
                for k in pyre.few(12):
                    var fly=.55
                    var way=(g.to3(to,1.)-p)/fly+Vector3.UP*4.5*fly+pyre.way(.7)
                    pyre.shows.coin(p,way,fly,-9.,.01,.03*k)

# A shell that carries something extra leaves the gun in a burst of its own.
func hot(g,muzzle,target):
    pyre=g.artillery.pyre
    var at=g.to3(muzzle,1.)
    var tone=Color("ffd34a") if g.pilot==21 else Color("ff5a2a")
    pyre.light(at,4.2,.20,tone,1.,pyre.STAR)
    var way=g.to3(muzzle.direction_to(target.p))
    pyre.dart(at,way,.7,4.6,.24,pyre.FLARE,tone)
    for k in pyre.few(5):pyre.dart(at,way*pyre.r(7.,13.)+pyre.way(1.6,1.5),.06,.7,.42,pyre.SPARK,tone,1.,-5.)

func bow(g,along=1.,high=.6):return g.to3(g.player.p+Vector2.from_angle(g.player.dir)*g.player.size*2.9*along,high)
func side_at(g,along,side,high):return g.to3(g.player.p+Vector2(along*2.2,side*1.05).rotated(g.player.dir)*g.player.size,high)

func draw(g):
    pyre=g.artillery.pyre
    if sheet:sheet.hide()
    if g.mode not in ["play","pause"] or not g.r.has("fury"):return
    if absf(g.clock-last)>1.:last=g.clock
    step=int((g.clock-last)*30.)
    last+=step/30.
    if step>4:step=4
    n+=step
    var r=g.r
    if g.buff("stampede"):
        # The sea stands up before the horn.
        var k=clampf((r.timer.stampede-r.time)*3.,0.,1.)*smoothstep(0.,.25,3.-(r.timer.stampede-r.time))
        g.kings.swell.wave(g,"deed_ram",g.player.p+Vector2.from_angle(g.player.dir)*g.player.size*3.3,g.player.dir,{"half":2.1,"high":1.15*k,"wide":.48,"curl":.7,"wash":.9})
    if r.has("honey"):pool(g,r.honey)
    if r.has("smoke"):for i in step*(3 if pyre.tier>0 else 1):cloud(g)
    if r.has("flame"):flame(g,r.flame)
    if r.has("saws"):saws(g,(r.time-r.saws[0])/g.skills.SAWS[1])
    if r.has("bound"):threads(g,r.bound)
    for a in r.boats:
        if a.get("behavior","")!="ghost" or not g.views.has(a.id):continue
        # Not of this world: pale green, half there.
        g.views[a.id].node.material_override.set_shader_parameter("wraith",1.)
        if step and n%3==0:pyre.light(g.to3(a.p+Vector2(pyre.r(-.9,.9),pyre.r(-.4,.4)).rotated(a.dir),pyre.r(.4,1.5)),pyre.r(.6,1.1),.6,Color("7dffd6"),.9,pyre.ROUND,0.,Vector3.UP*.8)
    if r.has("breaker"):crest(g,r.breaker)
    if r.has("drain"):drain(g,r.drain)
    if g.pilot==5:bombs(g)
    if g.buff("plated"):plates(g,r.timer.plated-r.time)
    var fading=g.buff("phantom")
    if fading and not seen.get("phantom",false):pyre.shows.show("wraith",g.to3(g.player.p,1.),1.8)
    seen.phantom=fading
    for e in g.enemies:if e.hp>0 and r.time-e.get("jolted",-9.)<g.skills.SPARK[1]:spark(g,e)
    if step==0:return
    if g.buff("stampede"):charge(g)
    if g.buff("lucky") and n%2==0:
        var at=side_at(g,pyre.r(-1.2,1.2),pyre.r(-1.,1.),pyre.r(.6,1.4))
        pyre.light(at,pyre.r(.7,1.2),.5,Color("ffe28a"),1.,pyre.STAR,0.,g.to3(g.player.v)+Vector3.UP*1.6)
        if n%6==0:pyre.shows.coin(at,g.to3(g.player.v)+pyre.way(1.,4.),.7)
    if r.has("answer") and r.answer.has(true) and n%3==0:
        # Struck, and the guns glow for the answer.
        var i=r.answer.find(true)
        for k in r.answer.size():
            if not r.answer[k]:continue
            var at=side_at(g,.55-.5*int(k/2),-1. if k%2==0 else 1.,.85)
            pyre.light(at,1.15,.16,Color("ff5a2a"),.95,pyre.ROUND,0.,g.to3(g.player.v))
            if n%6==0:pyre.dart(at,g.to3(g.player.v)+Vector3.UP*2.+pyre.way(.5),.04,.35,.45,pyre.SPARK,Color("ff7a3a"),1.)
    if g.pilot==0 and n%5==0:
        for box in r.loot:
            if not box.has("rescue") and box.p.distance_to(g.player.p)<g.skills.PULL[0]:g.effect(box.p,"skim")
    for e in g.enemies:
        if e.hp<=0 or e.p.distance_squared_to(g.player.p)>500.:continue
        if r.time-e.get("clawed",-9.)<.25:claws(g,e)
        if e.get("fear",0.)>r.time and n%5==0:
            # Sweat flies off the deck.
            for side in [-1.,1.]:pyre.lump_at(g.to3(e.p,1.9*e.size+1.1),Vector3(side*2.3,2.6,0.),.16,.12,.5,pyre.SOLID,Color("bfefff"),1.,-7.)
        if e.has("hired") and n%7==0:pyre.light(g.to3(e.p+Vector2(pyre.r(-.8,.8),pyre.r(-.4,.4)),1.3),.8,.5,Color("ffe28a"),1.,pyre.STAR,0.,Vector3.UP)
        if g.pilot==8 and n%9==0 and e.p.distance_to(g.player.p)<g.skills.DREAD[0]:
            pyre.puff(g.to3(e.p+Vector2(pyre.r(-.8,.8),0.),1.2*e.size+.5),Vector3(0.,.9,0.),.28,.85,1.,Color("1d1728"),.62,.2,1.)

func unlit():
    if skin:return skin
    skin=StandardMaterial3D.new()
    skin.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    skin.vertex_color_use_as_albedo=true
    skin.vertex_color_is_srgb=true
    skin.cull_mode=BaseMaterial3D.CULL_DISABLED
    return skin

func node_of(g,key,mesh):
    var node=g.extras.get(key)
    if node==null:
        node=MeshInstance3D.new()
        node.mesh=mesh
        node.material_override=unlit()
        node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        g.add_child(node)
        g.extras[key]=node
    node.visible=true
    return node

# --- honey -------------------------------------------------------------------------------
func pool(g,h):
    if not sheet or not is_instance_valid(sheet):
        sheet=MeshInstance3D.new()
        sheet.mesh=PlaneMesh.new()
        sheet.mesh.size=Vector2.ONE*2.
        sheet.material_override=ShaderMaterial.new()
        sheet.material_override.shader=preload("res://honey.gdshader")
        sheet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        g.add_child(sheet)
    sheet.show()
    sheet.position=g.to3(h[0],.075)
    sheet.scale=Vector3.ONE*g.skills.HONEY[0]*1.2
    var mat=sheet.material_override
    mat.set_shader_parameter("open",smoothstep(0.,.55,g.r.time-h[1])*smoothstep(0.,.7,h[2]-g.r.time))
    mat.set_shader_parameter("clock",g.clock)
    mat.set_shader_parameter("night",g.tides.night)
    if step==0 or n%3:return
    for e in g.enemies:
        if e.hp<=0 or not g.skills.sticky(g.r,e):continue
        # Strings of it hang from whoever tries to get away.
        var at=Vector2(pyre.r(-1.6,1.6),pyre.r(-.7,.7)).rotated(e.dir)*e.size+e.p
        pyre.lump_at(g.to3(at,.1),Vector3(0.,pyre.r(1.,2.2),0.),.22,.16,.45,pyre.SOLID,Color("ffbe32"),1.05,-7.)

# --- smoke -------------------------------------------------------------------------------
func cloud(g,rush=1.):
    var reach=g.skills.SMOKE[0]
    var a=pyre.dice.randf()*TAU
    var far=sqrt(pyre.dice.randf())*reach*.95
    var out=Vector3(cos(a),0.,sin(a))
    # Thinner over the ship herself: the player must still see her.
    var near=far<reach*.42
    pyre.puff(g.to3(g.player.p,pyre.r(.3,1.4))+out*far,out*.5*rush+g.to3(g.player.v)*.55+Vector3.UP*.35,.45,pyre.r(.9,1.65)*(.6 if near else 1.),pyre.r(.9,1.5),SULPHUR[pyre.dice.randi()%4],.22 if near else .50,.15,.8)

# --- the dragon's breath -------------------------------------------------------------------
func flame(g,f):
    if step==0:return
    var from=bow(g,1.,1.1)
    var far=g.skills.FLAME[0]-g.player.size*2.9
    for i in step*(5 if pyre.tier>0 else 2):
        n+=0
        var a=f[2]+sin(g.clock*9.)*.24+pyre.r(-.45,.45)
        var v=g.to3(Vector2.from_angle(a))*far*pyre.r(1.7,2.25)+g.to3(g.player.v)*.6
        pyre.lump_at(from,v+Vector3.UP*pyre.r(-.6,.7),.22,pyre.r(.9,1.5),pyre.r(.5,.72),pyre.FIRE,Color.WHITE,1.12,1.1,1.35)
        if i%4==0:pyre.puff(from+v*.3,v*.25+Vector3.UP,.3,.9,1.1,pyre.DARK,.38,.6,1.8,.3,pyre.SOOT)
        if i%3==0:pyre.dart(from,v*1.25+Vector3.UP*2.,.06,.6,.5,pyre.SPARK,pyre.WARM,1.,-5.,.8)
    pyre.light(from,3.,.09,pyre.WARM,.7)
    if n%4<step and g.r.time<f[1]-.4:
        var at=g.player.p+Vector2.from_angle(f[2]+pyre.r(-.55,.55))*pyre.r(5.,g.skills.FLAME[0])
        pyre.shows.seat(at,pyre.r(.5,.8),1.3,.3)

# --- saw blades ----------------------------------------------------------------------------
func saw_mesh():
    if saw:return saw
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var teeth=14
    var tri=func(a,b,c,tone):
        st.set_color(tone)
        for v in [a,b,c]:st.add_vertex(v)
    for i in teeth:
        var a=i*TAU/teeth
        var b=(i+1)*TAU/teeth
        var at=func(t,rad,h=0.):return Vector3(cos(t)*rad,h,sin(t)*rad)
        # Each facet has one flat tone, lit from the upper left as the hulls are.
        var lit=.5+.5*sin(a*2.+.6)
        tri.call(at.call(a,.30,.09),at.call(b,.30,.09),at.call(a,.80,.03),STEEL[1].lerp(STEEL[0],lit))
        tri.call(at.call(b,.30,.09),at.call(b,.80,.03),at.call(a,.80,.03),STEEL[1].lerp(STEEL[0],lit*.6))
        tri.call(at.call(a,.80,.03),at.call(b,.80,.03),at.call(a+.06,1.06),STEEL[0] if i%2 else Color.WHITE)
        tri.call(at.call(a,.30,.09),at.call(b,.30,.09),Vector3(0.,.16,0.),Color("a8402c") if i%2 else Color("c75a38"))
        tri.call(at.call(a,.10,.17),at.call(b,.10,.17),Vector3(0.,.22,0.),Color("ffd27a"))
    saw=st.commit()
    return saw

func saws(g,u):
    if u<0. or u>=1.:return
    for i in 4:
        var at=g.skills.saw_at(g,i,u)
        var node=node_of(g,"saw%d"%i,saw_mesh())
        var spin=g.clock*(26. if i%2 else -26.)
        node.transform=Transform3D(Basis(Vector3.RIGHT,.30)*Basis(Vector3.UP,spin)*Basis.from_scale(Vector3.ONE*1.25),g.to3(at,.55))
        if step==0:continue
        # Foam torn off the water on the way out and back.
        for k in step:
            pyre.lump_at(g.to3(at,.15),Vector3(pyre.r(-2.5,2.5),pyre.r(2.,4.),pyre.r(-2.5,2.5)),.2,.14,.45,pyre.SOLID,Color("eefbff"),1.,-9.)
        pyre.light(g.to3(at,.6),2.,.10,Color("dff4ff"),.45)
        if n%3==0:g.effect(at,"skim")

# --- the bound ------------------------------------------------------------------------------
func threads(g,b):
    var alive=[]
    for id in b[0]:
        var e=g.arms.by_id(g,id)
        if e and g.views.has(id):alive.append(e)
    var left=minf(1.,b[2]-g.r.time)
    if left<=0.:return
    var hand=g.to3(g.player.p,1.9)
    var pull=smoothstep(0.,.4,g.r.time-b[1])
    for i in alive.size():
        var e=alive[i]
        var at=g.to3(e.p,1.25*e.size+.5)
        line(hand,hand.lerp(at,pull),.035,THREAD.darkened(.15),.9)
        if alive.size()>1 and pull>=1.:line(at,g.to3(alive[(i+1)%alive.size()].p,1.25*alive[(i+1)%alive.size()].size+.5),.06,THREAD,1.6)
        # A needle stands in each of them.
        var tip=at+Vector3(.12,-.3,.05)
        var eye=tip+Vector3(.55,1.9,-.2)*pull
        pyre.cord([tip,eye],.055,Color("f2f6fa"))
        pyre.light(eye,.75,.06,THREAD,1.,pyre.ROUND)
        if step and g.r.time-e.get("flash_seen",-9.)>.4 and e.get("flash",0.)>.03:
            e.flash_seen=g.r.time
            pyre.light(at,2.6,.22,THREAD,1.,pyre.STAR)
func line(a,b,wide,tone,sag):
    var pts=[]
    for k in 13:
        var x=k/12.
        pts.append(a.lerp(b,x)+Vector3.DOWN*sin(PI*x)*sag*.5*(1.+.15*sin(g_clock()*5.+k)))
    pyre.cord(pts,wide,tone)
func g_clock():return pyre.clock

# --- the wave of the tides --------------------------------------------------------------------
func crest(g,w):
    var u=clampf((g.r.time-w.born)/(w.end-w.born),0.,1.)
    var way=w.from.direction_to(w.to)
    var at=w.from.lerp(w.to,u)
    g.kings.swell.wave(g,"deed_tide",at,way.angle(),{"half":2.9,"high":1.9*smoothstep(0.,.35,u),"wide":.62,"curl":.9*smoothstep(.2,.9,u),"wash":.8})
    for i in step*2:
        var side=pyre.r(-2.6,2.6)
        pyre.lump_at(g.to3(at+way.orthogonal()*side,1.5),g.to3(way)*7.+Vector3(pyre.r(-1.,1.),pyre.r(1.,3.),pyre.r(-1.,1.)),.16,pyre.r(.15,.32),.5,pyre.SOLID,Color("f2fdff"),1.,-9.)

# --- blood ------------------------------------------------------------------------------------
func drain(g,d):
    var t=g.r.time-d[1]
    if t>1.1:
        g.r.erase("drain")
        return
    var to=g.to3(g.player.p,1.2)
    for from in d[0]:
        var a=g.to3(from,1.1)
        var pts=[]
        var wide=[]
        var head=smoothstep(0.,.35,t)
        var tail=smoothstep(.45,1.1,t)
        for k in 15:
            var x=lerpf(tail,head,k/14.)
            pts.append(a.lerp(to,x)+Vector3.UP*sin(PI*x)*1.5+Vector3(sin(x*9.+t*12.),0.,cos(x*9.+t*12.))*.16)
            wide.append(.19*sin(PI*clampf(k/14.,.06,.94)))
        pyre.ribbon(pts,wide,BLOOD[0],.10)
        if step:
            pyre.lump_at(a+pyre.way(.5),(to-a)*1.9+Vector3.UP*2.5,.16,.2,.48,pyre.SOLID,BLOOD[pyre.dice.randi()%3],1.1,-5.,.2)
            if t>.35 and t<1.:pyre.light(to+pyre.way(.9),1.1,.3,Color("ff4a50"),1.,pyre.STAR)

# --- bombs out of the sky --------------------------------------------------------------------------
func bombs(g):
    var k=0
    for shell in g.r.barrage:
        var t=(g.r.time-shell[2])/g.SALVO_FLIGHT
        if t<0. or t>1.:continue
        k+=1
        # Up from the deck in the first quarter, out of the picture, then straight down with fire behind it.
        var down=clampf((t-.22)/.78,0.,1.)
        var node=node_of(g,"bomb%d"%k,bomb_mesh())
        var at=g.to3(shell[1],.3)+Vector3(1.6,15.,-2.6)*(1.-down)
        if t<.22:at=g.to3(g.player.p,1.2)+Vector3(0.,60.*t,-10.*t)
        node.position=at
        node.scale=Vector3.ONE*(.62 if t>=.22 else .4)
        node.rotation=Vector3(t*9.,k,t*5.)
        if step==0:continue
        if t<.22:
            pyre.puff(at,Vector3.UP,.25,.7,.8,pyre.SMOKE,.55,.2,1.5)
            continue
        var back=Vector3(1.6,15.,-2.6).normalized()
        for j in 2:pyre.lump_at(at+back*(.5+.6*j)+pyre.way(.2),back*pyre.r(1.,3.),.5,.1,pyre.r(.16,.30),pyre.FIRE,Color.WHITE,1.15,.2,.6)
        if (n+k)%2==0:pyre.puff(at+back*1.5+pyre.way(.35),back*1.5+pyre.way(.6),.14,pyre.r(.3,.5),pyre.r(.25,.5),pyre.SMOKE,.38,.2,1.5)
var bomb
func bomb_mesh():
    if bomb:return bomb
    # A faceted iron ball, lit from above.
    var ball=SphereMesh.new()
    ball.radial_segments=8
    ball.rings=4
    ball.radius=1.
    ball.height=2.
    var a=ball.get_mesh_arrays()
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var idx=a[Mesh.ARRAY_INDEX]
    for i in range(0,idx.size(),3):
        var tri=[a[Mesh.ARRAY_VERTEX][idx[i]],a[Mesh.ARRAY_VERTEX][idx[i+1]],a[Mesh.ARRAY_VERTEX][idx[i+2]]]
        var mid=(tri[0]+tri[1]+tri[2])/3.
        st.set_color(Color("1f2230").lerp(Color("8f98ad"),clampf(.45+.5*mid.normalized().dot(Vector3(-.4,.8,.3)),0.,1.)))
        for v in tri:st.add_vertex(v)
    bomb=st.commit()
    return bomb

# --- iron plates ---------------------------------------------------------------------------------
func plate_mesh():
    if plate:return plate
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var quad=func(a,b,c,d,tone):
        st.set_color(tone)
        for v in [a,b,c,a,c,d]:st.add_vertex(v)
    # A curved plate: three strips, a light bevel on top, four rivets.
    var w=.5
    var rows=[[-.46,.0],[-.16,.10],[.20,.10],[.46,.0]]
    var tones=[Color("3d5a78"),Color("7fb0d6"),Color("cfeaff")]
    for i in 3:
        quad.call(Vector3(-w,rows[i][0],rows[i][1]),Vector3(w,rows[i][0],rows[i][1]),Vector3(w,rows[i+1][0],rows[i+1][1]),Vector3(-w,rows[i+1][0],rows[i+1][1]),tones[i])
    quad.call(Vector3(-w,.46,0.),Vector3(w,.46,0.),Vector3(w,.56,.03),Vector3(-w,.56,.03),Color("ffd257"))
    for x in [-w,w]:quad.call(Vector3(x-.035,-.46,.02),Vector3(x+.035,-.46,.02),Vector3(x+.035,.46,.13),Vector3(x-.035,.46,.13),Color("e89a2c"))
    for x in [-.38,.38]:
        for y in [-.30,.30]:
            quad.call(Vector3(x-.06,y-.06,.13),Vector3(x+.06,y-.06,.13),Vector3(x+.06,y+.06,.13),Vector3(x-.06,y+.06,.13),Color("ffb84a"))
    plate=st.commit()
    return plate

func plates(g,left):
    var age=8.-left
    for side in [-1.,1.]:
        for i in 5:
            var k=i+(5 if side>0. else 0)
            var node=node_of(g,"plate%d"%k,plate_mesh())
            var up=smoothstep(.05*i,.05*i+.25,age)*smoothstep(0.,.4,left)
            var along=(i-2)*1.02
            var wide=1.42-.12*absf(i-2.)
            var pos=Vector2(along,side*wide).rotated(g.player.dir)*g.player.size
            var out=Vector2(0.,side).rotated(g.player.dir+side*(i-2)*-.10)
            node.position=g.to3(g.player.p+pos,lerpf(-.9,1.0*g.player.size,up))
            # Laid over the rail like shingles: the camera looks down, so they lean well back.
            node.basis=Basis(Vector3.UP,-out.angle()+PI*.5)*Basis(Vector3.RIGHT,-.95)*Basis.from_scale(Vector3(1.05,1.5,1.)*g.player.size)
    # A shell that meets the iron rings off it in a fan of sparks.
    var hit=g.r.get("clang")
    if hit and hit[1]!=seen.get("clang",-1.):
        seen.clang=hit[1]
        var off=g.player.p.direction_to(hit[0])
        var at=g.to3(g.player.p+off*g.player.size*1.5,1.2*g.player.size)
        pyre.light(at,3.4,.18,Color("fff3cf"),1.,pyre.STAR)
        for k in pyre.few(9):pyre.dart(at,g.to3(off.rotated(pyre.r(-1.,1.))*pyre.r(5.,10.))+Vector3.UP*pyre.r(1.,5.),.05,.8,.4,pyre.SPARK,Color("ffd98a"),1.,-9.)
    if step and n%10<step:pyre.light(side_at(g,pyre.r(-1.,1.),pyre.r(-1.,1.),1.1),1.1,.25,Color("f4fbff"),1.,pyre.STAR,0.,g.to3(g.player.v))

# --- the rest ----------------------------------------------------------------------------------------
func charge(g):
    # The horn cuts the sea open: two sheets of water stand off the bow, and dust of foam hangs behind.
    for side in [-1.,1.]:
        for k in step*2:
            var v=g.to3(g.player.v)*.55+g.to3(Vector2(0.,side*pyre.r(3.,6.5)).rotated(g.player.dir))+Vector3.UP*pyre.r(2.,5.5)
            pyre.lump_at(bow(g,pyre.r(.6,1.05),.2),v,.20,pyre.r(.22,.5),.55,pyre.SOLID,[Color("f6fdff"),Color("cdeffa")][k%2],1.,-11.)
        pyre.dart(bow(g,1.15,.9),g.to3(g.player.v)*.9+g.to3(Vector2(0.,side*2.4).rotated(g.player.dir)),.10,2.2,.16,pyre.FLARE,Color("ffe6b0"),.9)
    pyre.light(bow(g,1.2,.9),2.4,.08,Color("ffd9a0"),.8)
    for k in step:pyre.dart(side_at(g,pyre.r(-1.6,.4),(1. if k%2 else -1.)*pyre.r(1.1,1.9),.2),-g.to3(g.player.v)*.35,.05,pyre.r(2.,3.6),.28,pyre.SPARK,Color("f2fcff"),.9)

func claws(g,e):
    if e.get("claw_drawn",-1.)==e.clawed:return
    e.claw_drawn=e.clawed
    var at=g.to3(e.p,1.2*e.size+.5)
    for k in 3:
        var off=Vector3((k-1)*.75*e.size,0.,(k-1)*.25)
        var a=at+off+Vector3(1.1,1.5,-.9)*(e.size+.4)
        var b=at+off-Vector3(1.1,1.3,-.9)*(e.size+.4)
        pyre.dart(a.lerp(b,.5),(b-a).normalized()*.01,.26,a.distance_to(b)*1.1,.30,pyre.FLARE,Color("ffffff") if k==1 else Color("ffd9a8"),1.1,0.,0.,.04*k)
    pyre.light(at,3.4,.22,Color("fff1d6"),1.,pyre.STAR)
    for k in pyre.few(7):pyre.chips(at,Vector3.ZERO,1,.8)

func spark(g,e):
    # Three arcs crawl over her from bow to stern and jump ten times a second.
    var beat=int(g.clock*10.)
    for k in 3:
        var w=beat*2.4+k*2.1+e.id
        var a=Vector2(-2.3+.9*sin(w),1.05*sin(w*1.7))
        var b=Vector2(2.3+.7*cos(w*1.3),1.05*cos(w*2.3))
        pyre.bolt(g.to3(e.p+a.rotated(e.dir)*e.size,1.1),g.to3(e.p+b.rotated(e.dir)*e.size,1.7),.95,1.,w,.6,Color("7fd4ff"))
    if step and n%3==0:pyre.light(g.to3(e.p+Vector2(pyre.r(-2.,2.),pyre.r(-.8,.8)).rotated(e.dir)*e.size,1.5),1.7,.14,Color("bff0ff"),1.,pyre.STAR)

# --- flat signs on the water ------------------------------------------------------------------------------
func marks(g,feel):
    var r=g.r
    for e in g.enemies:
        if e.hp>0 and e.has("hired"):
            var w=2.1+3.*e.size
            feel.put(e.p,Vector2.RIGHT,Vector2.ONE*w,Color(3.,0.,0.,minf(1.,(e.hired-r.time)*2.)),Color("ffd25e"))
    if r.has("bound"):
        for id in r.bound[0]:
            var e=g.arms.by_id(g,id)
            if e:feel.put(e.p,Vector2.RIGHT,Vector2.ONE*(1.9+3.*e.size),Color(5.,.3,-1.,.9*minf(1.,r.bound[2]-r.time)),Color(THREAD,.10))
    if g.pilot==8 and r.time>0.:
        # How far the black flag is seen.
        feel.put(g.player.p,Vector2.RIGHT,Vector2.ONE*g.skills.DREAD[0]*2.,Color(5.,0.,-1.,.30),Color(Color("2a2036"),.022))
    if g.pilot==5:
        for shell in r.barrage:
            var t=(r.time-shell[2])/g.SALVO_FLIGHT
            if t>0. and t<1.:feel.put(shell[1],Vector2.RIGHT,Vector2.ONE*lerpf(4.6,2.4,t),Color(3.,0.,0.,.8*minf(1.,t*3.)),Color("ffb347"))
