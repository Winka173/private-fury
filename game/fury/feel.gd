extends RefCounted
# Weight and warning. Draws intent on the water before it hurts, and turns a
# collision into splinters, spray, sound, shake and heel. Holds no saved state.
const RED=Color("ff4a2e")
const COLD=Color("7fe6ff")
const GOLD=Color("ffd25e")
const STREAM=Color("9dfff0")
const AMOUNT=72
const CODE="""
shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled,shadows_disabled;
uniform float clock=0.;
varying vec4 data;
varying vec4 tone;
void vertex(){data=INSTANCE_CUSTOM;tone=COLOR;}
float band(float x,float at,float w){return 1.-smoothstep(w*.5,w,abs(x-at));}
void fragment(){
    vec2 p=UV*2.-1.;
    float kind=data.x;
    float t=data.y;
    float a=0.;
    if(kind<.5){
        // Shell or tentacle: the inner disc reaches the rim at the moment of impact.
        float r=length(p);
        float dash=step(.36,fract(atan(p.y,p.x)*2.228+clock*.35));
        a=band(r,.94,.075)*(.55+.45*dash)+(1.-smoothstep(t*.9-.03,t*.9+.01,r))*(.20+.24*t);
        a+=band(r,t*.9,.05)*.55;
    }else if(kind<1.5){
        // Broadside: a fan that fills outward from the gun deck.
        float r=length(p);
        float edge=abs(atan(p.y,p.x));
        float fan=1.-smoothstep(data.z-.035,data.z,edge);
        a=fan*(1.-smoothstep(.55,1.,r))*smoothstep(.05,.14,r)*(.15+.32*(1.-smoothstep(t*1.1-.08,t*1.1,r)));
        a+=band(edge,data.z-.02,.022/max(r,.12)*.35)*(1.-smoothstep(.45,.95,r))*step(.1,r)*.7*step(edge,data.z+.06);
    }else if(kind<2.5){
        // Charge: arrows run down the lane the bow will take.
        float side=abs(p.y);
        float run=fract(UV.x*data.z-clock*2.6-side*.42);
        a=(1.-smoothstep(.86,.98,side))*(.13+.28*step(UV.x,t))*(1.-smoothstep(.82,1.,UV.x));
        a+=band(side,.9,.08)*.6*(1.-smoothstep(.8,1.,UV.x))+step(.62,run)*(1.-smoothstep(.7,.8,side))*.32*(1.-smoothstep(.75,1.,UV.x));
    }else if(kind<3.5){
        // A crippled ship that can be boarded.
        float r=length(p);
        float turn=fract(atan(p.y,p.x)*.6366+clock*.55);
        a=band(r,.90-.05*sin(clock*6.),.06)*step(.28,turn)+band(r,.70,.03)*.45;
    }else{
        // A fast current.
        float side=abs(p.y);
        float run=fract(UV.x*data.z-clock*1.1-side*.55);
        a=smoothstep(.70,.98,run)*(1.-smoothstep(.45,.95,side))*.50;
        a+=(1.-smoothstep(.2,1.,side))*.10;
        a*=smoothstep(0.,.14,UV.x)*(1.-smoothstep(.84,1.,UV.x));
    }
    ALBEDO=tone.rgb;
    ALPHA=clamp(a,0.,.92)*data.w;
}
"""
var field
var node
var material
var used=0
var shake=0.
var beat=0.

func setup(g):
    var shader=Shader.new()
    shader.code=CODE
    material=ShaderMaterial.new()
    material.shader=shader
    material.render_priority=1
    var plane=PlaneMesh.new()
    plane.size=Vector2.ONE
    field=MultiMesh.new()
    field.transform_format=MultiMesh.TRANSFORM_3D
    field.use_colors=true
    field.use_custom_data=true
    field.mesh=plane
    field.instance_count=AMOUNT
    node=MultiMeshInstance3D.new()
    node.multimesh=field
    node.material_override=material
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    node.custom_aabb=AABB(Vector3(-65,-10,-65),Vector3(130,40,130))
    g.add_child(node)
    g.artillery.groups.append(node)

func put(p,axis,size,data,tone):
    if used>=AMOUNT:return
    var basis=Basis(Vector3(axis.x,0.,axis.y)*size.x,Vector3.UP,Vector3(-axis.y,0.,axis.x)*size.y)
    field.set_instance_transform(used,Transform3D(basis,Vector3(p.x,.10+.0004*used,p.y)))
    field.set_instance_custom_data(used,data)
    field.set_instance_color(used,tone)
    used+=1

func draw(g):
    if field==null:setup(g)
    used=0
    var r=g.r
    if g.mode in ["play","pause"] and r.has("fury"):
        material.set_shader_parameter("clock",g.clock)
        if r.has("stream"):
            var s=r.stream
            var fade=smoothstep(0.,.8,r.time-s.born)*(1.-smoothstep(s.until-1.2,s.until,r.time))
            put(s.p+Vector2.from_angle(s.dir)*s.span*.5,Vector2.from_angle(s.dir),Vector2(s.span,s.wide*2.),Color(4.,0.,s.span*.42,fade),STREAM)
        for z in r.zones:
            if z.radius<=0. or z.p.distance_squared_to(g.player.p)>700.:continue
            if not z.has("born"):z.born=r.time
            var t=clampf(inverse_lerp(z.born,z.end,r.time),0.,1.)
            put(z.p,Vector2.RIGHT,Vector2.ONE*z.radius*2.1,Color(0.,t,0.,minf(1.,(r.time-z.born)*6.)),COLD if z.ice else RED)
        for e in g.enemies:
            if e.hp<=0 or e.p.distance_squared_to(g.player.p)>625.:continue
            if e.get("aim_at",0.)>r.time:
                var t=1.-(e.aim_at-r.time)/e.aim_for
                put(e.p,Vector2.from_angle(e.aim_dir),Vector2.ONE*24.,Color(1.,t,e.aim_wide,minf(1.,t*6.)),RED)
            if e.get("shock_at",INF)<INF:
                var t=clampf(1.-(e.shock_at-r.time)/.8,0.,1.)
                var axis=Vector2.from_angle(e.strike_dir)
                put(e.p+axis*5.6,axis,Vector2(11.2,e.size*3.),Color(2.,t,5.,minf(1.,t*5.)),RED)
            if e.get("wind_up",0.)>r.time:
                var t=1.-(e.wind_up-r.time)/.8
                if g.station_active(e,0):put(e.p,Vector2.RIGHT,Vector2.ONE*e.size*11.,Color(0.,t,0.,.8),RED)
                if g.station_active(e,1) and int(e.get("zone",r.zone)) in [0,1,4]:put(e.p,Vector2.from_angle(e.wind_dir),Vector2.ONE*26.,Color(1.,t,.78,.75),RED)
            if g.can_board(e) and e.p.distance_squared_to(g.player.p)<196.:
                put(e.p,Vector2.from_angle(e.dir),Vector2(8.2,5.4)*e.size,Color(3.,0.,0.,.95),GOLD)
    if not used:put(g.player.p,Vector2.RIGHT,Vector2.ONE,Color(0.,0.,0.,0.),RED)
    field.visible_instance_count=used

# Two hulls meet. Force runs from 0 for a rub to about 1.6 for a full charge.
func crash(g,ship,other,point,n,force,scrape=false):
    if point.distance_squared_to(g.player.p)>500.:return
    var mine=ship.id==g.player.id or other.id==g.player.id
    if scrape:
        g.effect(point,"hit")
        g.effects[-1].merge({"contact":true,"surface":g.battery.IRON,"axis":n.orthogonal(),"h":.62*other.size})
    else:
        g.effect(point,"splash")
        g.effects[-1].caliber=.8+.5*force
        g.battery.wave(g,point,.35*force)
    for side in [-1.,1.]:
        g.surface.stamp(point+n.orthogonal()*side*.7,n.orthogonal()*side,2.+1.6*force,1.1+force,2.,clampf(.4+.4*force,0.,.95))
    g.powder.emit(g,"wood",point,(-13. if scrape else -5.),.74+.2*randf(),.12)
    if scrape:g.powder.emit(g,"groan",point,-17.,1.35,.5)
    else:
        g.powder.emit(g,"ram",point,-9.+4.*force,.8,.12)
        g.powder.emit(g,"snap",point,-10.,.8,.12)
        g.powder.emit(g,"wash",point,-9.,.8,.12)
        if force>.8:g.powder.emit(g,"bass",point,-8.,.7,.2)
    lean(g,ship,-n,force)
    lean(g,other,n,force)
    if mine:
        shake=maxf(shake,(.10 if scrape else .22+.42*minf(1.4,force)))
        if g.ui.has_method("buzz"):g.ui.buzz(12 if scrape else int(22+30*minf(1.4,force)))

# Local roll and pitch from the push, damped like a hull in water.
func lean(g,ship,push,force):
    if ship.model.begins_with("beast"):return
    var local=push.rotated(-ship.dir)
    ship.jolt=[g.r.time,clampf(local.y*force*.30,-.34,.34),clampf(-local.x*force*.10,-.11,.11)]

func pose(g):
    for ship in g.enemies+[g.player]:
        if not ship.has("jolt") or not g.views.has(ship.id):continue
        var t=g.r.time-ship.jolt[0]
        if t<0. or t>2.4:
            ship.erase("jolt")
            continue
        var swing=sin(minf(t*9.,PI*.5))*cos(maxf(0.,t-.17)*4.4)*exp(-t*1.7)
        var node3=g.views[ship.id].node
        node3.rotation.x+=ship.jolt[1]*swing
        node3.rotation.z+=ship.jolt[2]*swing

func camera(g,dt):
    if shake<=.004:return
    shake*=exp(-dt*7.5)
    beat+=dt
    if not g.d.shake or g.mode!="play":return
    g.cam.position+=g.cam.basis.x*sin(beat*61.)*shake*.55+g.cam.basis.y*sin(beat*47.+1.)*shake*.45
