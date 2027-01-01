extends SceneTree
# Every new piece of tools/guns.py close up on one sheet: guns by quality, the uniques, what flies, the archers. -> tmp/look/arms_pieces.png
func _initialize():call_deferred("run")
func run():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../tmp/look"))
	var g=load("res://fury/main.tscn").instantiate()
	g.test=true
	root.add_child(g)
	g.set_process(false)
	await process_frame
	g.switch_port()
	var room=SubViewport.new()
	room.size=Vector2i(480,400)
	room.own_world_3d=true
	room.msaa_3d=Viewport.MSAA_4X
	room.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	var sky=WorldEnvironment.new()
	sky.environment=Environment.new()
	sky.environment.background_mode=Environment.BG_COLOR
	sky.environment.background_color=Color("1c5a72")
	room.add_child(sky)
	root.add_child(room)
	var cam=Camera3D.new()
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	room.add_child(cam)
	cam.look_at_from_position(Vector3(4.,4.4,8.),Vector3.ZERO,Vector3.UP)
	cam.current=true
	var list=[]
	for k in range(4,8):
		for q in 4:list.append("gun_%d_%d"%[k,q])
	list.append_array(["unique_15","unique_16","unique_17","arms_star","arms_fish1","arms_stone","arms_shell","arms_shard","arms_whale0","arms_whale2","arms_whale3","arms_whale4","crew_archer","crew_archer1","crew_archer2","gun_3_0"])
	var sheet=Image.create(480*4,400*8,false,Image.FORMAT_RGB8)
	for i in list.size():
		var id=list[i]
		var node=g.models.make(id)
		if id.begins_with("crew"):
			node.free()
			node=g.Crew.make(g,id.trim_prefix("crew_"),1) if "Crew" in g else preload("res://crew.gd").make(g,id.trim_prefix("crew_"),1)
		elif id.begins_with("gun") or id.begins_with("unique"):node.material_override=g.studio.bronze(g,false)
		room.add_child(node)
		var box=node.mesh.get_aabb()
		node.position=-box.get_center()
		cam.size=maxf(box.size.length()*.92,.3)
		for f in 3:await process_frame
		await RenderingServer.frame_post_draw
		var shot=room.get_texture().get_image()
		shot.convert(Image.FORMAT_RGB8)
		sheet.blit_rect(shot,Rect2i(0,0,480,400),Vector2i(i%4*480,int(i/4)*400))
		node.free()
	sheet.save_png(ProjectSettings.globalize_path("res://../tmp/look/arms_pieces.png"))
	print("PIECES done")
	quit()
