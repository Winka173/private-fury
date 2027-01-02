extends RefCounted
# Every person in the game: crew by role, archers, the people of the port.
# make() builds one, act() changes what it does. The shader moves the limbs, so a figure is one draw call.
const ACTS=["idle","walk","load","brace","cheer","climb","row","helm","shoot","hammer","carry","spy"]
const TASK={"watch":"idle","helm":"helm","brace":"brace","fight_fire":"load","load":"load","rigging":"row"}
# Coat, sash and hat by hull. Ghost and Demon crews are not quite human.
const SKINS=["e2a878","c98655","8a5a3c","f0c39a","a86a42"]
const DRESS=[
    ["2f6f86","e8c46a","8a3324"],["23568a","f3e4c4","1d3f66"],["7a4a2a","e0a33c","5a3420"],["e0a33c","2e2420","3a2c22"],
    ["1f7f80","f3e4c4","155a5e"],["2b4f9a","f0c04e","1c2f66"],["2f9fc8","fff3d8","1b6f98"],["4a5a6a","96d1cb","2c3846"],
    ["2a2530","b3262a","17141c"],["34348a","f0d94e","22225a"],["b3401c","ffb03a","5a1c10"],["2f8a86","a5f2e7","1c5a58"],
    ["5a2a78","e08adf","30164a"],["2a68a8","95e8ff","173f70"],["3f7a4e","d8c86a","2a5236"],["1f4f86","f0c04e","122c50"],
    ["a8281c","f0c04e","5a140e"],["2a6a86","cbf5fa","163e52"],["8a5a30","c9d17a","5a3a1e"],["4a34a0","c0aefb","281a60"],
    ["e8e4da","2a2830","1b1a20"],["178a62","ffcf4a","0b4f3c"],["c3261a","ffd23f","7d1018"],
    ["2f8f80","f2c25a","3a2420"],["e8402c","ffd166","d9b65a"]]
const ENEMY=[["6a2a24","2a2226","241c20"],["3a4a3a","b98149","26301f"],["3a3a52","c9b98a","24243a"],["7a92a8","e8f4ff","4a6478"],
    ["4a1e1a","ff8a3a","2a0f0c"],["3a6a62","9fe8d8","1f4540"],["2a7a88","f0c04e","15505c"],["3a2a6a","ff7ad0","1c1238"],["2c5a66","ffcf5a","17323e"],["5a4a8a","ffd9a8","2c2450"],["3a6a78","e2604a","f2dfb4"],["2a3c80","f0c04e","f8e9c4"]]

static func make(g,role,hull=-1,zone=0,index=0):
    var node=g.models.make("crew_"+role)
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var mat=ShaderMaterial.new()
    mat.shader=preload("res://crew.gdshader")
    var cloth=DRESS[hull] if hull>=0 else ENEMY[zone%ENEMY.size()]
    mat.set_shader_parameter("coat",tone(cloth[0],1.25))
    mat.set_shader_parameter("sash",tone(cloth[1],1.1))
    mat.set_shader_parameter("hat",tone(cloth[2],1.25))
    var skin=SKINS[(index*3+hull+5)%5]
    if hull==12:skin="b48ad8"
    mat.set_shader_parameter("skin",tone(skin,1.08))
    mat.set_shader_parameter("ghost",1. if hull==11 or (hull<0 and zone==5) else 0.)
    mat.set_shader_parameter("phase",index*1.9+hull)
    node.material_override=mat
    node.set_meta("role",role)
    node.set_meta("act",0)
    node.set_meta("turn",1.)
    return node

static func tone(c,k):
    var a=Color(c)
    return Vector3(a.r,a.g,a.b)*k

# A company that did not come off one bench: hats, sashes and coats trade places, skins differ.
static func mixed(node,hull,j):
    var cloth=DRESS[hull]
    var mat=node.material_override
    var coat=Color(cloth[0])
    match j%4:
        1:
            mat.set_shader_parameter("hat",tone(cloth[1],1.05))
            mat.set_shader_parameter("coat",tone(coat.lerp(Color("d8c8a4"),.55).to_html(false),1.1))
        2:
            mat.set_shader_parameter("sash",tone(cloth[2],1.3))
            mat.set_shader_parameter("coat",tone(coat.darkened(.22).to_html(false),1.2))
            mat.set_shader_parameter("hat",tone("6b4a30",1.15))
        3:
            mat.set_shader_parameter("coat",tone(Color(cloth[1]).lerp(coat,.35).to_html(false),1.))
            mat.set_shader_parameter("sash",tone(cloth[0],1.1))
    mat.set_shader_parameter("skin",tone(SKINS[(j*2+hull)%5],1.08))

# Once a frame for every visible figure.
static func act(g,node,name,dt):
    var mat:ShaderMaterial=node.material_override
    var id=ACTS.find(name)
    if id!=node.get_meta("act"):
        mat.set_shader_parameter("from",node.get_meta("act"))
        mat.set_shader_parameter("act",id)
        node.set_meta("act",id)
        node.set_meta("turn",0.)
    var turn=node.get_meta("turn")
    if turn<1.:
        turn=minf(1.,turn+dt*(9. if id in [3,8] else 5.))
        node.set_meta("turn",turn)
        mat.set_shader_parameter("turn",turn)
    mat.set_shader_parameter("clock",g.clock)
    mat.set_shader_parameter("night",g.tides.night)
