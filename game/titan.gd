extends RefCounted
# The small guards of the Giant Shark: one mesh that titan.gdshader bends. And the skin of the loose things of the
# Starfall Sea: young jellyfish, sting arms, falling stars, flying rocks. The big beasts are in rigged.gd.
const SKIN=preload("res://titan.gdshader")
const FLAT=preload("res://rigged.gdshader")
const LOOK={
"shark":{"seam":Color(.95,.20,.14),"aura":Color(.24,.52,.58)},
"jelly":{"seam":Color(1.,.80,.42),"aura":Color(.62,.72,1.),"own":.65},
"turtle":{"seam":Color(1.,.74,.26),"aura":Color(.30,.72,.62),"own":0.}}

static func skin(kind):
    var mat=ShaderMaterial.new()
    mat.shader=FLAT if LOOK[kind].has("own") else SKIN
    mat.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
    var c=LOOK[kind].seam
    mat.set_shader_parameter("seam",Vector3(c.r,c.g,c.b))
    c=LOOK[kind].aura
    mat.set_shader_parameter("aura",Vector3(c.r,c.g,c.b))
    if LOOK[kind].has("own"):mat.set_shader_parameter("own",LOOK[kind].own)
    return mat

static func rig(g,head):
    var mat=skin("shark")
    head.material_override=mat
    head.extra_cull_margin=9.
    head.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    head.mesh=g.models.make_mesh("titan_shark_lite")
    mat.set_shader_parameter("lite",true)
    return {"node":head,"beast":"shark","big":false,"age":0.,"yaw":head.rotation.y,"stage":0,"now":{},"coats":[mat]}

static func drive(boat,cast):
    var act={"windup":smoothstep(-.95,-.15,cast)*(1.-smoothstep(-.02,.14,cast)),
        "attack":smoothstep(-.04,.16,cast)*(1.-smoothstep(.42,1.35,cast)),
        "hurt":clampf(boat.get("flash",0.)*5.,0.,1.),"submerge":0.,"rage":0.,"breath":0.,"lean":0.}
    act.merge(boat.get("act",{}),true)
    return act

static func pose(g,body,t:float,act:Dictionary,light:float,dying:float,dt:float=.016):
    # Drives are eased, so a script may switch them on and off without a jump.
    var now:Dictionary=body.now
    for key in ["windup","attack","hurt","submerge","rage","breath","lean"]:
        var goal:float=act.get(key,0.)
        now[key]=lerpf(now.get(key,goal),goal,1.-exp(-dt*(22. if key in ["attack","hurt"] else 11.))) if dt>0. else now.get(key,goal)
    var mat:ShaderMaterial=body.coats[0]
    mat.set_shader_parameter("clock",t)
    mat.set_shader_parameter("night",g.tides.night)
    mat.set_shader_parameter("bolt",light)
    mat.set_shader_parameter("charge",maxf(now.windup,maxf(now.breath,now.attack*.6)))
    mat.set_shader_parameter("fadeout",dying)
    mat.set_shader_parameter("flash",body.get("pain",0.)*3.)
    mat.set_shader_parameter("frost",body.get("ice",0.))
    mat.set_shader_parameter("rage",now.rage)
