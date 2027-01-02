extends RefCounted
# A tool on deck for every trade of the common ships, so a rammer, a bomber and a gunboat can be told apart before they strike.
# Looks only. The tool is joined to the hull once and kept: no draw call of its own. Built by tools/trade_kits.py.
const TOOL={1:"gun",2:"ram",3:"mortar",4:"guard",5:"mend",6:"call"}
static var kept={}
static var spots={}

static func fit(g,e,node):
    if e.boss or e.has("foe") or e.has("merchant") or e.has("bullion") or e.has("flagship") or e.has("fort") or not TOOL.has(e.role) or e.model.begins_with("beast"):return
    var hull=g.hull_of(e)
    var key=hull+TOOL[e.role]+("_low" if node.mesh!=g.models.make_mesh("tier_"+hull) else "")
    if not kept.has(key):kept[key]=joined(g,node.mesh,hull,TOOL[e.role])
    if kept[key]:node.mesh=kept[key]

static func joined(g,body,hull,tool):
    if spots.is_empty():spots=JSON.parse_string(FileAccess.get_file_as_string("res://art/kits.json"))
    var spot=spots.get(hull)
    if not spot:return null
    var work=SurfaceTool.new()
    work.create_from(body,0)
    var add=func(id,at,size=1.):work.append_from(g.models.make_mesh("kit_"+id),0,Transform3D(Basis.from_scale(Vector3.ONE*size),at))
    if tool=="ram":add.call("ram",Vector3(spot.stem-.25,0.,0.))
    elif spot.deck:add.call(tool,Vector3(spot.deck[0],spot.deck[1]-.04,0.))
    if tool=="guard":
        for post in spot.rail:
            for side in [1,-1]:add.call("shield_r" if side>0 else "shield_l",Vector3(post[0],maxf(.72,post[1]-.12),side*minf(post[2],1.45)))
    return work.commit()
