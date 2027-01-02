extends RefCounted
# Small things the model library has no shape for, put together from plain solids.
var made={}
func solid(kind,low,high,tall,at,tone,turn=Vector3.ZERO,squash=Vector3.ONE):
    var mesh
    if kind=="tube":
        mesh=CylinderMesh.new()
        mesh.bottom_radius=low
        mesh.top_radius=high
        mesh.height=tall
        mesh.radial_segments=9
        mesh.rings=1
    else:
        mesh=SphereMesh.new()
        mesh.radius=low
        mesh.height=low*(2. if kind=="ball" else 1.)
        mesh.is_hemisphere=kind=="dome"
        mesh.radial_segments=12
        mesh.rings=5
    return [mesh,Transform3D(Basis.from_euler(turn)*Basis.from_scale(squash),at),tone]

func shape(id):
    if made.has(id):return made[id]
    var parts=[]
    match id:
        "shell":
            parts=[solid("dome",1.,0.,0.,Vector3(0.,.12,0.),Color("c98bd6"),Vector3(PI,0.,0.),Vector3(1.,.42,1.15)),solid("tube",.9,.9,.04,Vector3(0.,.13,0.),Color("e08fb8"),Vector3.ZERO,Vector3(1.,1.,1.15))]
        "lid":
            parts=[solid("dome",1.,0.,0.,Vector3(1.,0.,0.),Color("b06fc4"),Vector3.ZERO,Vector3(1.,.5,1.15)),solid("tube",.9,.9,.04,Vector3(1.,.01,0.),Color("ffd0e6"),Vector3.ZERO,Vector3(1.,1.,1.15))]
        "gem":parts=[solid("ball",.4,0.,0.,Vector3(0.,.45,0.),Color("fffbee"))]
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for part in parts:
        var data=part[0].get_mesh_arrays()
        st.set_color(Color(part[2],0.))
        for i in data[Mesh.ARRAY_INDEX]:
            st.set_normal((part[1].basis.inverse().transposed()*data[Mesh.ARRAY_NORMAL][i]).normalized())
            st.add_vertex(part[1]*data[Mesh.ARRAY_VERTEX][i])
    made[id]=st.commit()
    return made[id]

func put(g,key,id,p,s,h,angle=0.):
    var node=g.kings.stand(g,key,"cargo",p,s,h,angle)
    if node.mesh!=shape(id):node.mesh=shape(id)
    return node
