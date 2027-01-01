extends RefCounted
# The rulers of the Starfall Sea. Meshes: tools/starbeasts.py. Both read the named drives of titan.gd.
# The Jellyfish Queen is one mesh that titan.gdshader moves: the bell beats, the arms (part 2) snake over the water.
# The Island Turtle is a shell with a head, a jaw and four flippers on joints. Its coil drive tucks them in and spins the shell.
const NECK=Vector3(2.45,.62,0)
const HINGE=Vector3(1.20,.14,0)
const JOINTS=[Vector3(1.55,.22,1.95),Vector3(-2.05,.15,1.50)]

static func rig(g,head,body,mat):
    var titan=g.abyss.Titan
    head.custom_aabb=AABB(Vector3(-8,-3,-8),Vector3(16,9,16))
    if body.beast=="jelly":
        head.mesh=g.models.make_mesh("titan_jelly")
        mat.set_shader_parameter("jelly",true)
        return
    head.mesh=g.models.make_mesh("titan_turtle_body")
    body.skull=titan.limb(g,head,"titan_turtle_head",mat)
    body.jaw=titan.limb(g,body.skull,"titan_turtle_jaw",mat)
    body.jaw.position=HINGE
    body.flips=[]
    for i in 4:
        var fin=titan.limb(g,head,"titan_turtle_fin" if i<2 else "titan_turtle_paddle",mat)
        var side=1. if i%2==0 else -1.
        fin.position=JOINTS[int(i/2)]*Vector3(1.,1.,side)
        fin.scale.z=side
        body.flips.append(fin)

static func pose(g,body,t:float,now:Dictionary,dying:float,intro:bool,dt:float):
    var head:MeshInstance3D=body.node
    var blots:=PackedVector4Array()
    if body.beast=="jelly":
        # Gathers its arms and rises, then throws them wide.
        var mat:ShaderMaterial=body.coats[0]
        mat.set_shader_parameter("squeeze",now.windup*(1.-now.attack)-.85*now.attack+.45*now.hurt)
        mat.set_shader_parameter("pulse",t*1.9*(1.+.25*now.rage))
        body.lift=.16*sin(t*1.9-.8)+.55*now.windup-.35*now.attack-1.2*dying
        for i in 8:
            var a=i*TAU/8.+.2
            var far=3.9-1.1*now.windup+.5*now.attack
            blots.append(Vector4(.7+cos(a)*1.2,-.25+sin(a)*1.2,.3+cos(a)*far,sin(a)*far))
    else:
        var tuck:float=clampf(now.coil,0.,1.)
        var stroke:float=sin(t*1.45)
        for i in 4:
            var fin:MeshInstance3D=body.flips[i]
            var side=1. if i%2==0 else -1.
            var front=i<2
            var swing=(.34 if front else .22)*sin(t*1.45+(0. if front else 2.1))
            fin.rotation=Vector3(side*(-.12-(.20 if front else .12)*sin(t*1.45+1.2)+.35*now.windup-.45*dying),side*((-.10 if front else .35)+swing-.5*now.attack),0.)
            fin.position=JOINTS[int(i/2)]*Vector3(1.-.35*tuck,1.,side*(1.-.45*tuck))
            fin.scale=Vector3(1.,1.,side)*(1.-.62*tuck)
        var skull:MeshInstance3D=body.skull
        skull.position=NECK+Vector3(.06*stroke-.55*now.windup+.95*now.attack-1.9*tuck-.25*now.hurt,.07*sin(t*1.1)+.34*now.windup-.10*now.attack-.35*tuck-.5*dying,0.)
        skull.rotation=Vector3(0.,.16*sin(t*.7)*(1.-now.attack)-.35*now.lean,.10+.05*sin(t*1.3)+.24*now.windup-.14*now.attack-.7*dying)
        skull.scale=Vector3.ONE*(1.-.45*tuck)
        var gape=.05+.05*sin(t*1.3)+.62*now.windup+.4*now.breath-.05*now.attack+.3*now.hurt
        if intro:gape+=.5*smoothstep(1.2,1.7,t)*(1.-smoothstep(2.6,3.3,t))
        body.jaw.rotation.z=-maxf(.02,gape)
        # The spin runs free and comes to rest on the old heading.
        if tuck>.05:body.spin=body.get("spin",0.)+dt*13.*tuck
        else:body.spin=lerp_angle(body.get("spin",0.),0.,1.-exp(-dt*6.))
        body.mouth=skull.to_global(Vector3(2.3,.3,0.))
        for q in [[-2.,0.,2.,0.],[-1.2,1.3,1.2,1.3],[-1.2,-1.3,1.2,-1.3],[2.,0.,4.,0.],[1.5,1.9,.8,4.2],[1.5,-1.9,.8,-4.2],[-.6,0.,.6,0.],[-2.,1.5,-2.6,2.6]]:
            var a:Vector3=head.global_basis*Vector3(q[0],0.,q[1])/head.scale.x
            var b:Vector3=head.global_basis*Vector3(q[2],0.,q[3])/head.scale.x
            blots.append(Vector4(a.x+.55,a.z-.25,b.x+.55,b.z-.25))
    if intro:return
    for i in [0,7]:body["elbow"+str(i)]=head.to_global(Vector3(3.4,0.,-1.2 if i==0 else 1.2))
    if body.has("shadow"):g.abyss.Titan.blot(g,body,blots,1.05 if body.beast=="jelly" else 1.25,1.-now.submerge)
