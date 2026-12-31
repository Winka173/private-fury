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
    elif not handling and hold<=0.:
        var goal=(-PI+.075 if aim%2==0 else -.075) if fitting else -.26+.095*sin(g.clock*.46)
        yaw=lerp_angle(yaw,goal,1.-exp(-dt*6.5))
    var t=clampf((g.clock-level_at)/1.65,0.,1.)
    spin=TAU*smoothstep(0.,1.,t)
    g.player.dir=yaw+spin
    g.ui.queue_redraw()

func paint(g,node):
    var home=g.mode=="home"
    var id=display if home else g.pilot
    if not node.has_meta("trim"):
        node.mesh=g.models.make_mesh("fury_ship"+str(id))
        var mirror=g.views[g.player.id].mirror.material_override
        mirror.set_shader_parameter("atlas",load("res://art/mirror_fury_ship%d.png"%id))
    var mat=node.material_override
    var skin=g.dock.skin if home or g.r.get("kind","")!="day" else 0
    var color=Color(g.Dock.COLORS[id]) if not skin else Color(["","93caff","e55938","ecd176","af85ff"][skin])
    mat.set_shader_parameter("livery",Vector4(color.r,color.g,color.b,1.+id%5))
    if id==11:mat.set_shader_parameter("spectral",true)
    if home:
        var u=clampf((g.clock-level_at)/1.65,0.,1.)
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
        if selected:barrel=g.ui.preview_barrel
        gun.scale=Vector3([.73,.66,.61,.51][kind]*[1.,1.19,.83][barrel],[.67,.49,.69,.87][kind],[.64,.45,.83,.94][kind])
        if selected:
            if gun.material_override==g.models.paint:gun.material_override=g.models.paint.duplicate()
            gun.material_override.set_shader_parameter("flash",.12+.09*sin(g.clock*5.))
            focus=g.cam.unproject_position(gun.global_position)
            gun.position.z+=side*.08
        elif gun.material_override!=g.models.paint:gun.material_override=g.models.paint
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
    if not node.has_meta("trim"):
        node.set_meta("trim",true)
        dress(g,node,id)
    if home and g.dock.coral:
        var rank=rank_shown(g)
        for part in node.get_meta("parts"):
            part.visible=part.get_meta("tier")<=rank

func dress(g,node,id):
    var home=g.mode=="home"
    var tier=(g.dock.tiers[id] if g.dock.coral else 1) if home else g.r.get("tier",1)
    # Shared material keeps breeze, impact and the refit sweep in phase.
    var parts=[]
    for step in range(2,6 if home and g.dock.coral else tier+1):
        var piece=g.models.make("fury_ship%d_%d"%[id,step])
        piece.name="Fitting%d"%step
        piece.material_override=node.material_override
        piece.set_meta("tier",step)
        piece.visible=step<=tier
        parts.append(piece)
        node.add_child(piece)
    node.set_meta("parts",parts)

func frame(g,dt):
    var size=g.ui.bounds
    var sheet=g.ui.sheet
    var fleet=sheet=="fleet"
    var fitting=sheet=="gear" and g.ui.focus_slot not in [2,10]
    # Shared framing in the yard, close inspection for guns, hero framing in port.
    var target_width=4.75*g.player.size if fitting else (10.65 if fleet else 11.3*g.player.size)
    if fleet:target_width=maxf(target_width,7200./maxf(600.,size.y-648.))
    if fleet and g.clock-level_at<1.65:target_width-=.73*sin(PI*clampf((g.clock-level_at)/1.65,0.,1.))
    var flight=g.clock-burst
    var recoil=smoothstep(0.,.28,flight)*(1.-smoothstep(.58,1.1,flight)) if fitting else 0.
    target_width+=2.7*recoil
    var blend=1.-exp(-dt*6.6) if dt>0. else 1.
    width=lerpf(width,target_width,blend)
    pitch=lerpf(pitch,25. if fitting else (31. if fleet else 40.),blend)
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
    var dock_top=size.y-(648 if fleet else (678 if fitting else 700))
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
