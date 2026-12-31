extends SceneTree
# Regressions for camera-aware arrivals, pursuit and ship retirement.
class Horizon extends "res://combat.gd":
    var ratio=16./9.
    func sea_aspect():return ratio

var errors=0
var samples=0
func verify(ok,why):
    if not ok:
        errors+=1
        if errors<10:push_error(why)

func _initialize():
    var g=Horizon.new()
    g.book.path=""
    g.d=g.book.d
    g.map_seed=551
    g.d.clear=80
    for n in [0,10,29,45,59,79]:
        g.begin(n)
        for ratio in [4./3.,16./9.,20./9.,32./9.]:
            g.ratio=ratio
            for zoom in [.7,1.15,2.05]:
                g.zoom=zoom
                for center in [Vector2.ZERO,Vector2(53,52),Vector2(-52,-51),Vector2(35,1),Vector2(-1,48)]:
                    g.enemies.clear()
                    g.player.p=g.constrain(center,1.8)
                    for k in 12:
                        var e=g.deploy(k%7,g.player.p+Vector2.from_angle(k*PI/6)*7.)
                        var delta=e.p-g.player.p+Vector2(0,1.4)
                        var half=12./zoom
                        var margin=maxf(absf(delta.x)-ratio*half,(absf(delta.y)*sin(deg_to_rad(48.))-half))
                        verify(margin>2.,"New ship inside frame %s at %s, %s"%[e.p,g.player.p,zoom])
                        verify(e.p.distance_to(g.constrain(e.p,1.4))<.05,"Land overlap %s to %s @ %s"%[e.p,g.constrain(e.p,1.4),n])
                        samples+=1
    g.begin(0)
    g.enemies.clear()
    var boss=g.spawn(8,Vector2(27,0),true)
    var previous=boss.p
    g.hostile(boss,.05)
    verify(previous.distance_to(boss.p)<1.,"Boss teleported")
    var guard=g.spawn(4,boss.p+Vector2.LEFT*4)
    previous=boss.p
    g.boss_move(boss,Vector2.LEFT)
    verify(boss.p==previous and guard.has("cross_to"),"Formation teleport")
    guard.bullion=0.
    guard.p=g.player.p+Vector2(4,0)
    g.schedule()
    verify(guard in g.enemies and guard.has("escape_course"),"Cargo vanished in sight")
    guard.p=Vector2(-52,-51)
    g.schedule()
    verify(not guard in g.enemies,"Cargo not retired")
    g.free()
    print("Off-screen approach samples ",samples," failures ",errors)
    quit(min(1,errors))
