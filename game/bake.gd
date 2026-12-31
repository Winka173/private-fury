extends SceneTree
func _initialize():
    if "badge" in OS.get_cmdline_user_args():
        var badge=Image.new()
        badge.load_svg_from_string(FileAccess.get_file_as_string("res://art/crest.svg"))
        badge.save_png(ProjectSettings.globalize_path("res://art/badge.png"))
        quit()
        return
    for model in DirAccess.get_files_at("res://art"):
        if not model.ends_with(".geo"):continue
        if OS.get_cmdline_user_args() and not model.begins_with(OS.get_cmdline_user_args()[0]):continue
        var trimmed="res://art/"+model.get_basename()+".trim"
        var file=FileAccess.open(trimmed if FileAccess.file_exists(trimmed) else "res://art/"+model,FileAccess.READ)
        var count=file.get_32()
        var coords=file.get_buffer(12*count)
        var rgba=file.get_buffer(4*count)
        var occlusion_path="res://art/"+model.get_basename()+".occlusion"
        if FileAccess.file_exists(occlusion_path):
            var occlusion=FileAccess.get_file_as_bytes(occlusion_path)
            assert(occlusion.size()==count,"Rebuild occlusion for "+model)
            for i in count:
                var visibility=occlusion[i]/255.
                for j in 3:rgba[i*4+j]=roundi(rgba[i*4+j]*visibility)
        var arrays=[]
        arrays.resize(Mesh.ARRAY_MAX)
        var points=PackedVector3Array()
        var colors=PackedColorArray()
        points.resize(count)
        colors.resize(count)
        var floats=coords.to_float32_array()
        for i in count:
            points[i]=Vector3(floats[3*i],floats[3*i+1],floats[3*i+2])
            colors[i]=Color8(rgba[4*i],rgba[4*i+1],rgba[4*i+2],rgba[4*i+3])
        arrays[Mesh.ARRAY_VERTEX]=points
        arrays[Mesh.ARRAY_COLOR]=colors
        var mesh=ArrayMesh.new()
        mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
        var indexed=SurfaceTool.new()
        indexed.create_from(mesh,0)
        indexed.index()
        var err=ResourceSaver.save(indexed.commit(),"res://art/"+model.get_basename()+".res",ResourceSaver.FLAG_COMPRESS)
        if err!=OK:quit(1)
    quit()

