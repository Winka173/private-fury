extends SceneTree
# Do the kinds of fury/foes.gd make a stage harder? The same helmsman sails every stage twice per seed, once with them and once
# with the order of battle from before, in a ship of the level of the stage. Hull lost in one voyage, as a share of the hull.
# STOPS=0-9 SEEDS=6 S/godot --headless --path game --script ../tools/foes_calm.gd
const DT=1./20.
# Seas one and two had none of them. The others had the first four.
const BEFORE=[[],[],["miner"],["whaler","miner","whaler"],["mortar","whaler","mortar"],["whaler","miner","mortar"],["ray","mortar","ray"],["ray","miner","whaler"],["mortar","ray","miner","whaler"]]
class Older extends "res://fury/foes.gd":
    func pick(g):
        var list=BEFORE[clampi(int(g.r.zone),0,8)]
        var beat=g.r.wave_index%5
        if list.is_empty() or beat not in [2,4]:return ""
        var kind=list[(int(g.r.wave_index/5)*2+int(beat==4)+maxi(0,g.r.stop)%10)%list.size()]
        return kind if g.enemies.filter(func(e):return e.get("foe","")==kind and e.hp>0).size()<2 else ""
var g
var side=1.
func _initialize():call_deferred("run")
func helm():
    var p=g.player.p
    var way=Vector2.from_angle(g.player.dir)
    var foe=null
    var best=1e9
    for e in g.enemies:
        if e.hp>0 and e.p.distance_to(p)<best:
            best=e.p.distance_to(p)
            foe=e
    if foe:
        var gap=foe.p-p
        var along=gap.normalized().rotated(PI*.5)
        if along.dot(way)<0:along=-along
        way=along+gap.normalized()*clampf((gap.length()-5.)*.30,-.8,1.4)
    for x in g.r.loot:
        var d=x.p-p
        if d.length()<6.5:way+=d.normalized()*.8
    # Leaves a red circle when it stands in one, as anyone learns in the first stage.
    for z in g.r.zones:
        if z.p.distance_to(p)<z.radius+.6:way+=(p-z.p).normalized()*2.
    for a in g.islands:
        var d=p-Vector2(a[0],a[1])
        var reach=float(a[2])+3.2
        if d.length()<reach+2.:way+=d.normalized()*3.2*clampf((reach+2.-d.length())/3.,0.,1.)
    return (way+Vector2(.12,-.16)).normalized()
func voyage(stop,n,foes):
    seed(n*977+stop)
    g.map_seed=100+n
    g.home()
    g.foes=foes
    g.dock.coral.cleared=maxi(stop,1)
    g.dock.coral.selected=stop
    var hull=0 if stop<2 else 1
    g.dock.hull=hull
    g.dock.tiers[hull]=1 if stop<20 else (2 if stop<40 else 3)
    g.dock.levels[hull]=mini(stop+1,60)
    g.sail(false)
    g.rng.seed=n*31+stop
    g.steer=Vector2(0.,-1.)
    var lost=0.
    var sunk=0
    while g.r.time<minf(g.r.limit,178.) and g.mode=="play":
        g.steer=helm()
        var hp=g.player.hp
        g.fight(DT)
        lost+=maxf(0.,hp-g.player.hp)
        g.player.hp=g.player.max
        g.r.fork=[]
    return [lost/g.player.max,g.r.kills]
func run():
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    var span=(OS.get_environment("STOPS") if OS.get_environment("STOPS")!="" else "0-9").split("-")
    var seeds=int(OS.get_environment("SEEDS")) if OS.get_environment("SEEDS")!="" else 6
    var now=g.foes
    var old=Older.new()
    var total=[0.,0.]
    for stop in range(int(span[0]),int(span[1])+1,int(span[2]) if span.size()>2 else 1):
        var sum=[0.,0.]
        var kills=[0,0]
        for n in seeds:
            for k in 2:
                var v=voyage(stop,n,[old,now][k])
                sum[k]+=v[0]/seeds
                kills[k]+=v[1]
        total[0]+=sum[0]
        total[1]+=sum[1]
        print("CALM stage %d hull lost before %.2f now %.2f  kills %d %d"%[stop+1,sum[0],sum[1],kills[0],kills[1]])
    print("CALM all before %.2f now %.2f"%total)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]+g.ui.voices.values():a.stop()
    quit()
