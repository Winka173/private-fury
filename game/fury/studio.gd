extends RefCounted
# One camera and the same vessel, crew, weapons and water as the battle.
var width=10.
var pitch=44.
var center=Vector3.ZERO
var spin=0.
var yaw=-.28
var velocity=0.
var hold=0.
var focus=Vector2.ZERO
var burst=-10.
var level_at=-10.
var swapped=-10.
var aim=0
var display=-1
var preview_tier=0
var sweep_at=-10.
var mount_at=-10.
var mount_guns=[]
var bore=1.

func reset(g):
    display=g.pilot
    yaw=-.28
    velocity=0.
    hold=0.
    spin=0.
    width=9.9
    pitch=44.
    center=Vector3.ZERO
    preview_tier=0

func change(g,id):
    if g.views.has(g.player.id):
        g.discard(g.views[g.player.id])
        g.views.erase(g.player.id)
    display=id
    g.d.hull=g.Dock.MODEL[id]
    g.d.rank.fill(0)
    g.d.rank[g.d.hull]=g.dock.tiers[id] if g.dock.coral else 1
    g.player.model="wood" if g.d.hull==8 else "ship"+str(g.d.hull)
    g.player.fore_archers=id==14
    g.player.armament=Vector2i(g.Dock.pairs(id,g.dock.tiers[id]),g.Dock.ARCHERS[id])
    swapped=g.clock
    hold=0.
    velocity=0.
    yaw=-.53
    preview_tier=0

func rank_shown(g):
    if not g.dock.coral:return 1
    if g.ui.sheet=="fleet" and preview_tier:return preview_tier
    return g.dock.tiers[display]

func pose(g,dt):
    var sheet=g.ui.sheet
    if sheet!="fleet" and display!=g.pilot:change(g,g.pilot)
    var rank=rank_shown(g)
    var pairs=g.Dock.pairs(display,rank)
    g.player.armament=Vector2i(pairs,g.Dock.ARCHERS[display])
    g.player.size=g.Dock.hull_scale(display,rank)
    var fitting=sheet=="gear" and g.ui.focus_slot!=2 and g.ui.focus_slot!=10
    for shot in g.shots.duplicate():
        if not shot.has("demo"):continue
        shot.age+=dt
        if shot.age<0.:continue
        shot.p=shot.start+shot.v*shot.age
        if shot.age>=shot.life:
            g.shots.erase(shot)
            g.effect(shot.end_at,"spout")
            g.effects[-1].axis=shot.v.normalized()
            g.effects[-1].caliber=.57
        elif not shot.lit:
            shot.lit=true
            g.player[shot.key]=g.clock
            g.effect(shot.start,"gun")
            g.effects[-1].merge({"axis":shot.v.normalized(),"weight":shot.weight,"h":shot.h0,"element":-1})
            if g.sfx and g.d.sound:g.sfx[1].play()
    var handling=g.ui.orbit_id!=-1
    if not handling:
        yaw+=velocity*dt
        velocity*=exp(-5.*dt)
        hold=maxf(0.,hold-dt)
    if sheet=="fleet":
        if not handling and hold<=0.:yaw+=dt*.25
    elif sheet!="outfit" and not handling and hold<=0.:
        var goal=(-PI+.075 if aim%2==0 else -.075) if fitting else -.26+.095*sin(g.clock*.46)
        yaw=lerp_angle(yaw,goal,1.-exp(-dt*6.5))
    if sheet=="outfit":
        # Bow up: port guns on the left thumb, starboard on the right.
        yaw=lerp_angle(yaw,-PI*.5,1.-exp(-dt*7.))
    g.ui.tick(dt)
    var cast=g.ui.stage
    if cast.kind=="ship":g.player.size=lerpf(g.Dock.hull_scale(display,cast.data.to-1),g.Dock.hull_scale(display,cast.data.to),smoothstep(0.,.45,g.clock-level_at) if level_at>cast.data.clock else 0.)
    var t=clampf((g.clock-level_at)/1.65,0.,1.)
    spin=TAU*smoothstep(0.,1.,t)
    g.player.dir=yaw+spin
    g.ui.queue_redraw()

func paint(g,node):
    play(g)
    var home=g.mode=="home"
    var id=display if home else g.pilot
    var hull=hull_name(id,hull_rank(g,home))
    g.battery.set_rig(Hulls.PORTS[id][clampi(g.dock.pairs(id,hull_rank(g,home)),1,3)-1])
    if node.get_meta("hull","")!=hull:
        node.set_meta("hull",hull)
        node.mesh=g.models.make_mesh(hull)
        g.models.throw_shade(node,hull)
        g.views[g.player.id].mirror.material_override.set_shader_parameter("atlas",load("res://art/mirror_%s.png"%hull))
    if not node.has_meta("trim"):
        node.mesh=g.models.make_mesh(hull)
    var mat=node.material_override
    var skin=(g.ui.sail_pick if g.ui.sheet=="depot" and g.ui.sail_pick>=0 else g.dock.skin) if home or g.r.get("kind","")!="day" else 0
    var color=Color(g.Dock.COLORS[id]) if not skin else Color(["","93caff","e55938","ecd176","af85ff"][skin])
    mat.set_shader_parameter("livery",Vector4(color.r,color.g,color.b,1. if skin else 99.))
    if home:
        var u=clampf((g.clock-maxf(level_at,sweep_at))/1.65,0.,1.)
        mat.set_shader_parameter("refit",u if u<1. else -1.)
        node.scale=Vector3.ONE*g.player.size*(.87+.13*smoothstep(.0,.38,g.clock-swapped))
    elif g.buff("phantom"):node.visible=false
    var guns=g.dock.guns_for(id,rank_shown(g)) if home else g.r.get("units",[])
    if home:
        # A tier preview may move in either direction on the same ship.
        for i in range(guns.size(),6):
            var spare=node.get_node_or_null("port_%s_%s"%[g.battery.ORDER[int(i/2)],-1 if i%2==0 else 1])
            if spare:spare.visible=false
        g.views[g.player.id].mirror.mesh.size=Vector2.ONE*10.*g.player.size
    for i in guns.size():
        var side=-1 if i%2==0 else 1
        var key="port_%s_%s"%[g.battery.ORDER[int(i/2)],side]
        var gun=node.get_node_or_null(key)
        if not gun:continue
        var selected=home and g.ui.sheet=="gear" and g.ui.focus_slot not in [2,10] and i==aim
        var kind=g.ui.candidate if selected else guns[i]
        var barrel=g.dock.tuning[id][2*i] if home and g.dock.coral else (0 if home else g.r.tune[2*i])
        if selected:
            barrel=g.ui.preview_barrel
            bore=lerpf(bore,[1.,1.19,.83][barrel],.16)
        gun.scale=Vector3([.73,.66,.61,.51][kind]*(bore if selected else [1.,1.19,.83][barrel]),[.67,.49,.69,.87][kind],[.64,.45,.83,.94][kind])
        if selected:
            if gun.material_override==g.models.paint:gun.material_override=g.models.paint.duplicate()
            gun.material_override.set_shader_parameter("flash",.12+.09*sin(g.clock*5.))
            focus=g.cam.unproject_position(gun.global_position)
            gun.position.z+=side*.08
        elif gun.material_override!=g.models.paint:gun.material_override=g.models.paint
        if home and g.ui.seen_grade(kind):gun.material_override=tinted(g,g.ui.seen_grade(kind),selected)
        if gun.get_meta("kind",-1)!=kind:
            gun.set_meta("kind",kind)
            for child in gun.get_children():child.queue_free()
            if kind in [1,2]:
                for j in [-1,1]:
                    var twin=g.models.make("carriage36",.72 if kind==1 else .69)
                    twin.position=Vector3(.03,.11,j*.245)
                    twin.rotation.y=-j*.19 if kind==2 else 0.
                    gun.add_child(twin)
        if kind==3:gun.rotation.z+=.38
        gun.position.z+=side*1.1*(Hulls.BEAM[id]-1.)
        if selected and g.ui.stage.kind=="gun":g.ui.stage.work(g,gun)
        if home:
            # Run the old gun in, run the new one out.
            var run=g.clock-mount_at
            if run<.6 and i in mount_guns:
                var slide=1.-smoothstep(0.,.10,run) if run<.10 else sin(minf(1.,(run-.10)/.34)*PI*.5)*(1.+.35*sin(PI*clampf((run-.10)/.34,0.,1.)))
                gun.position.z-=side*.62*(1.-slide)
            var cast=g.ui.stage
            if cast.kind=="ship" and i>=cast.data.old_guns:gun.scale*=maxf(.001,cast.bounce((cast.t-1.15-.13*(i-cast.data.old_guns))/.2)) if cast.t>1.15+.13*(i-cast.data.old_guns) else .001
    if not node.has_meta("trim"):
        node.set_meta("trim",true)
        dress(g,node,id)
    var hands=g.views[g.player.id].get("hands",[])
    for i in mini(2,hands.size()):hands[i].position.z=(-1. if i==0 else 1.)*(.69+1.05*(Hulls.BEAM[id]-1.))
    if hands.size()>2:hands[2].position=Vector3(Hulls.HELM_X[id],Hulls.HELM[id][hull_rank(g,home)-1],hands[2].position.z)
    if home and g.dock.coral:
        var rank=rank_shown(g)
        for part in node.get_meta("parts"):
            part.visible=part.get_meta("tier")<=rank
            part.position.y=0.
            var cast=g.ui.stage
            if cast.kind=="ship" and part.get_meta("tier")==cast.data.to:
                part.visible=cast.t>.5
                part.position.y=5.5*pow(1.-clampf((cast.t-.5)/.55,0.,1.),2.)

# Quality shows on the metal itself. One material per quality.
var metal={}
func tinted(g,rank,selected):
    var key=rank*2+int(selected)
    if not metal.has(key):
        metal[key]=g.models.paint.duplicate()
        metal[key].set_shader_parameter("dye",[Vector3.ONE,Vector3(.55,.95,1.55),Vector3(1.15,.65,1.6),Vector3(1.7,.95,.4)][rank])
    if selected:metal[key].set_shader_parameter("flash",.10+.07*sin(g.clock*5.))
    return metal[key]

# Hulls that are rebuilt for every tier instead of wearing add-ons.
const Hulls=preload("res://fury/fleet_data.gd")
func hull_name(id,rank):
    return "tier_%s_%d"%[Hulls.NAME[id],rank]

func hull_rank(g,home):
    if not home:return g.r.get("tier",1)
    var cast=g.ui.stage
    if cast.kind=="ship" and cast.t<1.05:return cast.data.to-1
    return rank_shown(g)

func dress(g,node,id):
    node.set_meta("parts",[])
    # The old shared gilt belongs to the retired hull.
    var gilt=g.models.make_mesh("craft_trim")
    for child in node.get_children():
        if child is MeshInstance3D and child.mesh==gilt:child.visible=false

func frame(g,dt):
    var size=g.ui.bounds
    var sheet=g.ui.sheet
    var fleet=sheet=="fleet"
    var fitting=sheet=="gear" and g.ui.focus_slot not in [2,10]
    # Shared framing in the yard, close inspection for guns, hero framing in port.
    var target_width=4.3*g.player.size if fitting else (10.65 if fleet else 11.3*g.player.size)
    if fleet:target_width=maxf(target_width,7200./maxf(600.,size.y-648.))
    if fleet and g.clock-level_at<1.65:target_width-=.73*sin(PI*clampf((g.clock-level_at)/1.65,0.,1.))
    var plan=sheet=="outfit"
    if plan:target_width=maxf(6.4,g.Dock.meters(display,rank_shown(g))/5.*1.72)*maxf(1.,660./maxf(500.,size.y-640.))
    var cast=g.ui.stage
    var cine=cast.kind in ["ship","sail"]
    if cine:target_width=maxf(8.2,g.Dock.meters(display,rank_shown(g))/5.*1.36)*(1.-.10*float(cast.kind=="ship" and cast.t>cast.REVEAL.ship))
    if cast.kind=="gun":target_width=(2.7-.10*cast.heat)*g.player.size if cast.t<cast.REVEAL.gun else 3.5*g.player.size
    var flight=g.clock-burst
    var recoil=smoothstep(0.,.28,flight)*(1.-smoothstep(.58,1.1,flight)) if fitting else 0.
    target_width+=2.7*recoil
    var blend=1.-exp(-dt*6.6) if dt>0. else 1.
    width=lerpf(width,target_width,blend)
    pitch=lerpf(pitch,25. if fitting else (31. if fleet else (63. if plan else 40.)),blend) if not cine else lerpf(pitch,17. if cast.kind=="ship" and cast.t>cast.REVEAL.ship-.5 else 30.,blend)
    var aim_at=g.to3(g.player.p,(1.84 if fleet else 1.65)*g.player.size)
    if fitting:
        var key="port_%s_%s"%[g.battery.ORDER[int(aim/2)],-1 if aim%2==0 else 1]
        var gun=g.views[g.player.id].node.get_node_or_null(key)
        if gun:
            var heading=g.player.dir+(-PI*.5 if aim%2==0 else PI*.5)
            aim_at=gun.global_position+Vector3(0,.22,0)+g.to3(Vector2.from_angle(heading)*recoil*1.05)
    if center==Vector3.ZERO:center=aim_at
    center=center.lerp(aim_at,blend)
    g.cam.rotation_degrees.x=-pitch
    g.cam.size=width*size.y/size.x
    var dock_top=size.y-(648 if fleet else (470 if fitting else (500 if plan else (616 if sheet=="depot" else (486 if sheet=="" and g.dock.coral else 700)))))
    if cine:dock_top=size.y*.86
    if cast.kind=="gun":
        dock_top=size.y*.86
    var offset=(size.y*.5-(dock_top+(157. if fleet else 108.))*.5)*width/size.x
    g.cam.position=center+g.cam.basis.z*48.-g.cam.basis.y*offset
    if fitting:
        var node=g.views[g.player.id].node
        var gun=node.get_node_or_null("port_%s_%s"%[g.battery.ORDER[int(aim/2)],-1 if aim%2==0 else 1])
        if gun:focus=g.cam.unproject_position(gun.global_position)

func fire_sample(g):
    if not g.views.has(g.player.id):return
    var sign_x=-1 if aim%2==0 else 1
    var slot=g.battery.ORDER[int(aim/2)]
    var key="port_%s_%s"%[slot,sign_x]
    var gun=g.views[g.player.id].node.get_node_or_null(key)
    if not gun or g.clock-burst<.54:return
    burst=g.clock
    var point=gun.global_position
    var axis=Vector2.from_angle(g.player.dir+sign_x*PI*.5)
    var kind=g.ui.candidate
    var origin=Vector2(point.x,point.z)+axis*.23
    for j in [1,3,5,1][kind]:
        var ray=axis.rotated((j-2)*.14 if kind==2 else 0.)
        var span=[3.1,2.75,2.5,3.4][kind]
        var speed=[6.2,8.,5.8,4.6][kind]
        g.shots.append({"demo":true,"lit":kind==2 and j!=0,"key":key,"weight":[.64,.37,.6,.8][kind],
            "p":origin,"start":origin,"v":ray*speed,"age":-.13*j if kind==1 else 0.,"life":span/speed,
            "type":-1,"good":true,"heavy":kind!=1,"arc_length":span,"h0":point.y+.16,
            "h1":0.,"lift":.96 if kind==3 else .10,"end_at":origin+ray*span})


# --- the harbour answers back ------------------------------------------------
var cheer=-9.
var leaps=[]
var statues=[]
var statue_key=""
var gilt
func poke(g,p):
    var from=g.cam.project_ray_origin(p)
    var ray=g.cam.project_ray_normal(p)
    var spot=from-ray*(from.y/ray.y)
    var point=Vector2(spot.x,spot.z)
    var deck=from-ray*((from.y-1.1*g.player.size)/ray.y)
    if Vector2(deck.x,deck.z).distance_to(g.player.p)<3.1*g.player.size:
        if g.clock-cheer<1.5:return
        cheer=g.clock
        broadside(g)
        g.ui.sound("cannon36",1.,-5.)
        g.ui.buzz(35)
        return
    if point.distance_to(g.home_center)<6.2:
        cheer=g.clock-.2
        g.ui.sound("stick36",1.8,-10.)
        return
    if leaps.size()>4:return
    for j in 1+randi()%3:
        var fish=g.models.make("blue_swim"+str(randi()%2),.62,false)
        g.add_child(fish)
        leaps.append({"node":fish,"p":point+Vector2(randf_range(-.8,.8),randf_range(-.6,.6))*j,"way":randf_range(-.6,.6)+(PI if randf()<.5 else 0.),"at":g.clock+.17*j,"wet":0})
    g.effect(point,"spout")
    g.effects[-1].merge({"axis":Vector2.RIGHT,"caliber":.4})

func play(g):
    for leap in leaps.duplicate():
        var u=(g.clock-leap.at)/1.15
        var node=leap.node
        node.visible=u>0. and u<1. and g.mode=="home"
        if u>=1. or g.mode!="home":
            node.queue_free()
            leaps.erase(leap)
            continue
        if u<=0.:continue
        var way=Vector2.from_angle(leap.way)
        node.position=g.to3(leap.p+way*(u-.5)*3.1,2.0*sin(PI*u)-.35)
        node.rotation=Vector3(0,-leap.way,1.05*cos(PI*u))
        if leap.wet==0 or leap.wet==1 and u>.93:
            leap.wet+=1
            g.effect(leap.p+way*(u-.5)*3.1,"spout")
            g.effects[-1].merge({"axis":way,"caliber":.3})
    # Crew hop while the guns salute.
    var glad=g.clock-cheer
    if g.mode=="home" and glad<2.2 and g.views.has(g.player.id):
        for child in g.views[g.player.id].node.get_children():
            if str(child.name).begins_with("Archer") or child in g.views[g.player.id].get("hands",[]):
                child.position.y+=.26*absf(sin(glad*8.+child.get_index()))*(1.-smoothstep(1.5,2.2,glad))
    trophies(g)
    if gilt:gilt.set_shader_parameter("night",g.tides.night)

# One gilded statue on the lawn for every boss that has fallen.
func trophies(g):
    var beaten=int(g.dock.coral.cleared/10) if g.dock.coral else 0
    var key=str(g.mode=="home",beaten,g.dock.coral!=null)
    if key==statue_key and (statues.is_empty() or is_instance_valid(statues[0])):return
    statue_key=key
    for node in statues:
        if is_instance_valid(node):node.queue_free()
    statues.clear()
    if g.mode!="home":return
    for i in beaten:
        var at=g.home_center+Vector2([-.95,.55,1.62,2.7][i%4]+.35*int(i/4),1.0+int(i/4)*1.35+.22*absf(i%4-1.5))
        var base=g.models.make("post_stone",1.,false)
        g.add_child(base)
        base.position=g.to3(at,.90)
        base.scale=Vector3.ONE*.62
        statues.append(base)
        var node=g.models.make(["tier_corsair_5","titan0","titan1","titan2","titan3","tier_ghost_5","titan4","titan5"][i],1.,true)
        g.add_child(node)
        var box=node.mesh.get_aabb()
        var fit=1.22/maxf(box.size.x,box.size.y*1.2)
        node.scale=Vector3.ONE*fit
        node.position=g.to3(at,1.19-box.position.y*fit)
        node.rotation.y=-.7
        if not gilt:
            gilt=ShaderMaterial.new()
            gilt.shader=load("res://gilt.gdshader")
        node.material_override=gilt
        statues.append(node)

# Both batteries fire at once for the end of a hull refit.
func broadside(g):
    if not g.views.has(g.player.id):return
    var node=g.views[g.player.id].node
    for i in g.dock.guns_for(display,rank_shown(g)).size():
        var side=-1 if i%2==0 else 1
        var key="port_%s_%s"%[g.battery.ORDER[int(i/2)],side]
        var gun=node.get_node_or_null(key)
        if not gun:continue
        var point=gun.global_position
        g.player[key]=g.clock
        g.effect(Vector2(point.x,point.z)+Vector2.from_angle(g.player.dir+side*PI*.5)*.3,"gun")
        g.effects[-1].merge({"axis":Vector2.from_angle(g.player.dir+side*PI*.5),"weight":.9,"h":point.y+.16,"element":-1})
