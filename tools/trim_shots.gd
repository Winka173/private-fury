extends SceneTree
# Contact sheet of the whole fleet from the battle camera, wearing a flag and a prow ornament.
# OUT=name TIERS=5,1 FLAG=n PROW=n YAW=degrees COLS=6 HULLS=0,5,9 T=seconds PITCH=48 WIDE=8.6   or KINDS=flag / prow: every choice on one hull (HULLS).
const Kit=preload("res://fury/loadout.gd")
const Hulls=preload("res://fury/fleet_data.gd")
var models
func env(k,d):return OS.get_environment(k) if OS.get_environment(k)!="" else d
func _initialize():call_deferred("run")
func run():
    var Trim=load("res://fury/trim.gd") if ResourceLoader.exists("res://fury/trim.gd") else null
    models=load("res://models.gd").new()
    var cell=int(env("CELL","400"))
    var metal=ShaderMaterial.new()
    metal.shader=load("res://bronze.gdshader")
    metal.set_shader_parameter("grain",load("res://art/atlas_noise.png"))
    var cols=int(env("COLS","6"))
    var ids=Array(env("HULLS",",".join(range(23).map(func(i):return str(i)))).split(",")).map(func(s):return int(s))
    var kinds=env("KINDS","")
    if env("ICONS","")!="":
        await icons(metal)
        quit()
        return
    for tier in Array(env("TIERS","5").split(",")).map(func(s):return int(s)):
        var list=[]
        if kinds=="":
            for i in ids:list.append([i,int(env("FLAG","0")),int(env("PROW","0"))])
        else:
            for k in int(env("N","8")):list.append([ids[0],k if kinds=="flag" else int(env("FLAG","0")),k if kinds=="prow" else int(env("PROW","0"))])
        var rows=ceili(list.size()/float(cols))
        var view=SubViewport.new()
        view.size=Vector2i(cols*cell,rows*cell)
        view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
        view.msaa_3d=Viewport.MSAA_4X
        view.own_world_3d=true
        root.add_child(view)
        var env3=WorldEnvironment.new()
        env3.environment=Environment.new()
        env3.environment.background_mode=Environment.BG_COLOR
        env3.environment.background_color=Color("2b7f98")
        view.add_child(env3)
        var wide=float(env("WIDE","9.4"))
        var cam=Camera3D.new()
        view.add_child(cam)
        cam.projection=Camera3D.PROJECTION_ORTHOGONAL
        cam.size=wide*rows
        cam.far=400.
        cam.rotation_degrees.x=-float(env("PITCH","48"))
        cam.position=cam.basis.z*120.
        cam.current=true
        for k in list.size():
            var id=list[k][0]
            var node=models.make("tier_%s_%d"%[Hulls.NAME[id],tier],1.,true)
            view.add_child(node)
            node.material_override.set_shader_parameter("vessel",true)
            node.material_override.set_shader_parameter("clock",float(env("T","1")))
            var at=cam.basis.x*((k%cols)-(cols-1)*.5)*wide-cam.basis.y*(int(k/cols)-(rows-1)*.5)*wide
            node.position=at-cam.basis.y*1.6
            node.rotation.y=deg_to_rad(float(env("YAW","-35")))
            if Trim:Trim.wear(models,node,id,tier,list[k][1],list[k][2],{"clock":float(env("T","1")),"bronze":metal})
        for i in 4:await process_frame
        await RenderingServer.frame_post_draw
        var name="%s_t%d"%[env("OUT","fleet"),tier]
        view.get_texture().get_image().save_png("F:/ship-work/trim_files/"+name+".png")
        print("SHEET ",name)
        view.queue_free()
    quit()

# ICONS=1: the shelf pictures of the flags and ornaments, photographed from the real pieces.
func icons(metal):
    var Trim=load("res://fury/trim.gd")
    var view=SubViewport.new()
    view.size=Vector2i(640,640)
    view.transparent_bg=true
    view.own_world_3d=true
    view.msaa_3d=Viewport.MSAA_4X
    view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    root.add_child(view)
    var cam=Camera3D.new()
    view.add_child(cam)
    cam.projection=Camera3D.PROJECTION_ORTHOGONAL
    for row in [["flag_",8,-12.,1.95,Vector3(.84,-.72,0)],["prow_",6,-26.,1.5,Vector3(.38,.10,0)]]:
        cam.size=row[3]
        cam.rotation_degrees.x=row[2]
        for n in range(1,row[1]+1):
            var node=Node3D.new()
            view.add_child(node)
            if row[0]=="prow_":
                var part=models.make("prow_%d"%n)
                part.material_override=metal
                node.add_child(part)
                node.rotation=Vector3(0.,-.62,0.) if n!=5 else Vector3(1.05,-.35,.1)
            else:
                var host=MeshInstance3D.new()
                node.add_child(host)
                Trim.fit(models,host,0,0,n,0)
                var staff=host.get_node("Staff")
                staff.material_override=metal
                staff.position=Vector3(0,-1.65,0)
                staff.scale.y=.85
                host.get_node("Cloth").position=Vector3.ZERO
                host.get_node("Cloth").material_override.set_shader_parameter("clock",1.45)
            cam.position=row[4]+cam.basis.z*20.
            for i in 3:await process_frame
            await RenderingServer.frame_post_draw
            var img=view.get_texture().get_image()
            img.convert(Image.FORMAT_RGBA8)
            img.fix_alpha_edges()
            img.resize(160,160,Image.INTERPOLATE_LANCZOS)
            img.save_png(ProjectSettings.globalize_path("res://art/paint/%s%d.png"%[row[0],n]))
            node.free()
