extends SceneTree
# tools/beast_src/<name>.glb -> game/art/<name>.scn: one mesh, one skin, one skeleton, and the clips as plain tables.
# godot --headless --path game --script ../tools/rig_bake.gd -- rig_shark rig_seagod
# The tables hold, for every frame and bone, how far the bone has turned from its rest in the axes of the beast
# (x forward, y up). game/rigged.gd mixes them. Meta: bones, parents, heads, rests, clips {name:{frames,turns,way}}.
const FPS=30.
func _initialize():
    for id in OS.get_cmdline_user_args():
        var doc=GLTFDocument.new()
        var state=GLTFState.new()
        if doc.append_from_file(ProjectSettings.globalize_path("res://../tools/beast_src/"+id+".glb"),state)!=OK:
            print("RIG missing ",id)
            quit(1)
            return
        var scene=doc.generate_scene(state)
        root.add_child(scene)
        if "tree" in OS.get_cmdline_user_args():scene.print_tree_pretty()
        var old:Skeleton3D=scene.find_children("*","Skeleton3D",true,false)[0]
        var model=scene.find_children("*","ImporterMeshInstance3D" if scene.find_children("*","ImporterMeshInstance3D",true,false) else "MeshInstance3D",true,false)[0]
        var player:AnimationPlayer=scene.find_children("*","AnimationPlayer",true,false)[0]
        var count=old.get_bone_count()
        var bones=PackedStringArray()
        var parents=PackedInt32Array()
        var heads=PackedVector3Array()
        var rest:Array[Basis]=[]
        for i in count:
            bones.append(old.get_bone_name(i))
            parents.append(old.get_bone_parent(i))
            heads.append(old.get_bone_global_rest(i).origin)
            rest.append(old.get_bone_global_rest(i).basis.orthonormalized())
        # A skeleton whose joints all rest square to the beast: a turn needs no conversion.
        var bare=Skeleton3D.new()
        bare.name="rig"
        for i in count:
            bare.add_bone(bones[i])
            bare.set_bone_parent(i,parents[i])
        var skin=Skin.new()
        for i in count:
            var local=heads[i]-(heads[parents[i]] if parents[i]>=0 else Vector3.ZERO)
            bare.set_bone_rest(i,Transform3D(Basis(),local))
            bare.set_bone_pose_position(i,local)
            skin.add_bind(i,Transform3D(Basis(),-heads[i]))
        var clips={}
        for c in player.get_animation_list():
            var a:Animation=player.get_animation(c)
            var n=roundi(a.length*FPS)+1
            var turns=PackedVector4Array()
            var way=PackedVector3Array()
            var tracks={}
            for t in a.get_track_count():tracks[[a.track_get_type(t),str(a.track_get_path(t)).get_slice(":",1)]]=t
            for k in n:
                for i in count:
                    var q=Quaternion()
                    var key=[Animation.TYPE_ROTATION_3D,bones[i]]
                    if tracks.has(key):
                        # Pose in the bone's own axes -> turn in the beast's axes
                        var up=rest[parents[i]] if parents[i]>=0 else Basis()
                        q=(up*Basis(a.rotation_track_interpolate(tracks[key],k/FPS))*rest[i].inverse()).get_rotation_quaternion()
                    if q.w<0.:q=-q
                    turns.append(Vector4(q.x,q.y,q.z,q.w))
                    if parents[i]<0:
                        key[0]=Animation.TYPE_POSITION_3D
                        way.append(a.position_track_interpolate(tracks[key],k/FPS)-heads[i] if tracks.has(key) else Vector3.ZERO)
            clips[c]={"frames":n,"turns":turns,"way":way}
        # Bone numbers in the mesh are numbers of the old skin. Read them as names once, then keep only what is drawn.
        var was:Skin=model.skin
        var bind=PackedInt32Array()
        for i in was.get_bind_count():bind.append(old.find_bone(was.get_bind_name(i)) if was.get_bind_name(i)!=&"" else was.get_bind_bone(i))
        var from=(model.mesh.get_mesh() if model is ImporterMeshInstance3D else model.mesh).surface_get_arrays(0)
        var arrays=[]
        arrays.resize(Mesh.ARRAY_MAX)
        for k in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV,Mesh.ARRAY_WEIGHTS,Mesh.ARRAY_INDEX]:arrays[k]=from[k]
        var slots=PackedInt32Array()
        for b in from[Mesh.ARRAY_BONES]:slots.append(bind[b])
        arrays[Mesh.ARRAY_BONES]=slots
        var tool=SurfaceTool.new()
        tool.create_from_arrays(arrays)
        tool.index()
        var mesh=tool.commit()
        var node=MeshInstance3D.new()
        node.name="skin"
        node.mesh=mesh
        node.skin=skin
        bare.add_child(node)
        node.owner=bare
        node.skeleton=NodePath("..")
        bare.set_meta("parents",parents)
        bare.set_meta("heads",heads)
        bare.set_meta("bones",bones)
        bare.set_meta("clips",clips)
        var pack=PackedScene.new()
        pack.pack(bare)
        var file="res://art/"+id+".scn"
        ResourceSaver.save(pack,file,ResourceSaver.FLAG_COMPRESS)
        var tri=mesh.surface_get_array_index_len(0)/3
        print("RIG %s %d triangles %d points %d bones %s %d KB"%[id,tri,mesh.surface_get_array_len(0),count,clips.keys(),FileAccess.get_file_as_bytes(file).size()/1024])
    quit()
