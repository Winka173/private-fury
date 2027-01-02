extends RefCounted
# What the fleet wears: sails, flags, wakes and prow ornaments. Looks only, nothing here changes a fight.
# The list, the prices and how each is worn. Pictures, models and places on the ships come from tools/trim.py.
const Data=preload("res://fury/trim_data.gd")
const SAIL=0
const FLAG=1
const WAKE=2
const PROW=3
const KINDS=["Buồm","Cờ","Vệt nước","Mũi tàu"]
# Name, colour, paid in, price, and for the earned ones: words, what is counted (see goals.gd), how many.
const ITEMS=[
    [["Buồm gốc","e9dcc0"],["Buồm Ánh Trăng","93caff","",0,"Vượt tầng 5 Biển Vô Tận","depth",5],["Buồm Đỏ","e55938","coin",750],["Buồm Mặt Trời","ecd176","gem",10],
        ["Buồm Tinh Vân","af85ff","",0,"Cần 12 vé mùa","season",1],["Buồm Ngọc Bích","3fc9a0","gem",15],["Buồm San Hô","ff8fa3","gem",15],["Buồm Hắc Kỳ","3a4152","gem",20],
        ["Buồm Bạch Kim","f2f6ff","gem",20],["Buồm Hoàng Gia","2f55d4","gem",30],["Buồm Sao Mẹ","ffe6a0","",0,"Qua ải 100","cleared",100]],
    [["Cờ gốc","e9dcc0"],["Cờ Đỏ Thắm","d8342c","coin",750],["Cờ Sọc Biển","2c62b8","gem",10],["Cờ Mỏ Neo","1f8f88","gem",15],["Cờ Sao Đêm","4a50c0","gem",15],
        ["Cờ Xương Chéo","fff6e2","",0,"Qua ải 10","cleared",10],["Cờ Mặt Trời","f08a24","gem",20],["Cờ Rồng","ffd24a","gem",30],["Cờ Vương Miện","9a5ad8","",0,"Hạ trùm biển 25 lần","kings",25]],
    [["Sóng gốc","bfeaf2"],["Sóng San Hô","ff9ec4","coin",750],["Sóng Ngọc","4fe0a0","gem",15],["Sóng Bụi Vàng","ffc83a","gem",20],["Sóng Bụi Sao","a98bff","gem",30],
        ["Sóng Sương Ma","e6fff6","",0,"Qua ải 60","cleared",60],["Sóng Nét Mực","3f5cc0","",0,"Qua ải 120","cleared",120]],
    [["Mũi gốc","c99746"],["Đèn Lồng","ffc24a","",0,"Thắng Thử thách ngày 3 ngày","daywins",3],["Cừu Vàng","f0b43c","gem",20],["Nàng Tiên Cá","2fae94","gem",30],
        ["Nanh Cá Mập","efe3c8","",0,"Qua ải 20","cleared",20],["Mỏ Neo Sắt","8fb0c4","coin",750],["Sao Bắc Đẩu","ffd24a","gem",15],["Mũi Nút Chai","d9a866","",0,"Qua ải 110","cleared",110]]
]
# The order on the shelf: free and cheap first, earned in between, dear last.
const SHELF=[[0,2,3,1,4,5,6,7,8,9,10],[0,5,1,2,3,4,6,7,8],[0,1,2,3,4,5,6],[0,1,5,6,4,2,3,7]]
const CLOTH=Vector2(1.95,1.22)

static func name_of(kind,n):return ITEMS[kind][n][0]
static func color_of(kind,n):return Color(ITEMS[kind][n][1])
static func currency(kind,n):return ITEMS[kind][n][2] if ITEMS[kind][n].size()>2 else ""
static func price(kind,n):return ITEMS[kind][n][3] if ITEMS[kind][n].size()>2 else 0
static func rule(kind,n):return ITEMS[kind][n].slice(4) if ITEMS[kind][n].size()>4 else []
static func picture(kind,n):return "sail1" if kind==SAIL else ["","flag_","wake_","prow_"][kind]+str(n)

# Everything the player's own ship wears this frame. A borrowed ship of the Daily Trial flies nothing of his.
static func show(g,view,id,tier,home):
    var own=home or g.r.get("kind","")!="day"
    var wake=g.ui.worn(WAKE) if own else 0
    g.surface.dye=wake
    g.wash.dye=wake
    view.wake.material_override.set_shader_parameter("dye",wake)
    if home and g.ui.sheet=="wear" and g.ui.wear_tab==WAKE:churn(g,view)
    wear(g.models,view.node,id,tier,g.ui.worn(FLAG) if own else 0,g.ui.worn(PROW) if own else 0,
        {"clock":g.clock,"night":g.tides.night,"dt":g.get_process_delta_time(),"bronze":g.studio.bronze(g,false)})

# In port the ship lies still, so the water is made to run past it.
static func churn(g,view):
    var mat=view.wake.material_override
    view.wake.visible=true
    view.wake.position=g.to3(g.player.p,.024)
    view.wake.rotation.y=-g.player.dir
    for pair in [["clock",g.clock],["night",g.tides.night],["speed",.8],["heel",0.]]:mat.set_shader_parameter(pair[0],pair[1])
    if g.clock<view.get("churn",0.):return
    view.churn=g.clock+.16
    var axis=Vector2.from_angle(g.player.dir)
    var size=g.player.size
    var turn=int(view.get("churn_at",0))
    view.churn_at=turn+1
    for k in 4:
        # Foam further astern was thrown up longer ago.
        var back=.4*((turn*4+k*5)%16)+randf()*.2
        var at=g.player.p-axis*(1.5+back)*size
        for side in [-1.,0.,1.]:
            if side:g.surface.stamp(at+axis.orthogonal()*side*size*.89,axis.orthogonal()*side,2.1*size,1.7*size,0.,.85,g.surface.dye)
            else:g.surface.stamp(at,axis,1.8*size,1.5*size,1.,.85,g.surface.dye)
            g.surface.age_last(back*.26)

static func wear(models,node,id,tier,flag,prow,now):
    var key=[id,tier,flag,prow]
    if node.get_meta("wears",[])!=key:
        node.set_meta("wears",key)
        fit(models,node,id,clampi(tier,1,5)-1,flag,prow)
    var metal=now.get("bronze")
    for name in ["Staff","Prow0","Prow1"]:
        var part=node.get_node_or_null(name)
        if part and part.visible and metal:part.material_override=metal
    var cloth=node.get_node_or_null("Cloth")
    if not cloth or not cloth.visible:return
    var mat=cloth.material_override
    mat.set_shader_parameter("clock",now.clock)
    mat.set_shader_parameter("night",now.get("night",0.))
    # It streams aft, but leans to the side of the screen, so its face is always seen.
    var aft=PI-node.rotation.y
    var side=cloth.get_meta("side",1.)
    if absf(cos(aft))>.18:side=signf(cos(aft))
    cloth.set_meta("side",side)
    var goal=aft+clampf(angle_difference(aft,0. if side>0. else PI)*.55,-.85,.85)
    var was=cloth.get_meta("way",goal)
    var way=lerp_angle(was,goal,1.-exp(-now.get("dt",1.)*3.2))
    cloth.set_meta("way",way)
    cloth.rotation.y=-(way+node.rotation.y)

static func piece(models,node,name,mesh):
    var part=node.get_node_or_null(name)
    if not part:
        part=MeshInstance3D.new()
        part.name=name
        part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        part.layers=node.layers
        node.add_child(part)
    if mesh!="":part.mesh=models.make_mesh(mesh)
    part.visible=true
    return part

static func fit(models,node,id,t,flag,prow):
    for name in ["Staff","Cloth","Prow0","Prow1"]:
        var old=node.get_node_or_null(name)
        if old:old.visible=false
    if flag>0:
        var at=Data.STAFF[id][t]
        var staff=piece(models,node,"Staff","flagstaff")
        staff.position=Vector3(at[0],at[1],at[2])
        staff.scale=Vector3(1.,(at[3]-at[1])*.5,1.)
        var cloth=piece(models,node,"Cloth","")
        if not cloth.mesh:
            cloth.mesh=PlaneMesh.new()
            cloth.mesh.orientation=PlaneMesh.FACE_Z
            cloth.mesh.size=CLOTH
            cloth.mesh.center_offset=Vector3(CLOTH.x*.5,-CLOTH.y*.5,0.)
            cloth.mesh.subdivide_width=10
            cloth.mesh.subdivide_depth=1
            cloth.extra_cull_margin=1.
            cloth.material_override=ShaderMaterial.new()
            cloth.material_override.shader=preload("res://pennant.gdshader")
            cloth.material_override.set_shader_parameter("sheet",preload("res://art/flags.png"))
        cloth.position=Vector3(at[0],at[3]-.05,at[2])
        cloth.material_override.set_shader_parameter("cell",Vector2((flag-1)%4,int((flag-1)/4)))
    if prow>0:
        var at=Data.PROW[id][t]
        for k in (1 if at[2]==0. else 2):
            var side=1. if k else -1.
            var part=piece(models,node,"Prow%d"%k,"prow_%d"%prow)
            part.position=Vector3(at[0],at[1],at[2]*side)
            part.rotation=Vector3(0.,-at[3]*side,0.)
            part.scale=Vector3.ONE*at[4]
