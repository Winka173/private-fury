extends RefCounted
# Keeps the head of the tall rulers under the clock and the bar at the top: the camera looks a little further up while they stand close.
# It measures the picture as it would be without this, so nothing swings. The ship never sinks lower than LOW.
const TALL={10:"Sting",11:"Halo"}   # ruler (e.zone): the bone its height is read from
const TOP=212.     # canvas units under the notch
const LOW=.70      # of the height of the screen
var lift=0.

func hold(g,dt):
    var want=0.
    if g.mode in ["play","pause"] and not g.r.has("fall"):
        for e in g.enemies:
            if not e.boss or e.hp<=0 or not TALL.has(int(e.get("zone",-1))) or not g.views.has(e.id):continue
            var body=g.views[e.id].get("deep",{})
            if not body.has("rig") or e.p.distance_to(g.player.p)>19.:continue
            var high=g.cam.get_viewport().get_visible_rect().size.y
            var crown=g.cam.unproject_position(g.abyss.Rigged.spot(body,TALL[int(e.zone)],Vector3(-.6,2.,0.) if e.zone==11 else Vector3.ZERO)).y/high
            var ship=g.project(g.player.p).y/high
            want=clampf((g.ui.roof+TOP)/g.ui.bounds.y-crown,0.,maxf(0.,LOW-ship))
    elif g.mode not in ["play","pause"]:lift=0.
    lift=lerpf(lift,want,1.-exp(-dt*2.6))
    if lift>.001:g.cam.position+=g.cam.basis.y*lift*g.cam.size
