extends RefCounted
# Islands of any outline, told to the fight as circles. Drawn by tools/isles.py, written to art/shores.json.
# The first g.lands.size() entries of g.islands are the islands themselves. After them come their lobes:
# [x, y, radius, "lobe", island, offset]. Whatever reads g.islands (hulls, helmsmen, surf) needs nothing more.
static var charted={}

static func sheet(g,i):
    if charted.is_empty():charted=JSON.parse_string(FileAccess.get_file_as_string("res://art/shores.json"))
    var item=g.islands[i]
    return charted["%d_%s"%[g.r.zone,item[3]+("ab"[(i/2)%2] if item[3]=="palm" else "")]]

func build(g):
    g.islands=g.islands.filter(func(a):return a[3]!="lobe")
    var many=g.islands.size()
    # Old charts turn and stretch their islands. Only the open sea sets them down as they were drawn.
    if not g.has_method("open_waters"):return
    for i in many:
        var land=sheet(g,i)
        g.islands[i][2]=land.r*g.r.scale
        for lobe in land.lobes:
            var off=Vector2(lobe[0],lobe[1])*g.r.scale
            g.islands.append([g.islands[i][0]+off.x,g.islands[i][1]+off.y,lobe[2]*g.r.scale,"lobe",i,off])

# Islands left astern are set down again ahead. Their lobes go with them.
func follow(g):
    for a in g.islands:
        if a[3]!="lobe":continue
        var home=g.islands[a[4]]
        a[0]=home[0]+a[5].x
        a[1]=home[1]+a[5].y
