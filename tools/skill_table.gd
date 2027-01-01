extends SceneTree
# How hard the three big modes are: every one of them sailed by simulated captains of three skills (tools/captain.gd), several times.
# godot --headless --path game --script ../tools/skill_table.gd -- [armada0 fort2 hunt5 ...] [good fair poor] [luck=5] [log]
const Captain=preload("res://../tools/captain.gd")
const STEP=.05
# The ship such a captain has by then: stages won, hull, tier, level.
const SHIP={"armada0":[22,1,2,24],"armada1":[52,5,3,52],"armada2":[82,10,4,80],"fort0":[22,2,2,22],"fort1":[52,5,3,50],"fort2":[82,10,4,80],"hunt5":[52,10,4,55],"hunt10":[90,10,5,90]}
var g
func _initialize():call_deferred("run")

static func outfit(g,job):
    g.home()
    var port=g.dock
    var s=SHIP[job]
    port.coral.cleared=s[0]
    port.records.fill(0)
    port.shop.ships=0
    port.hull=s[1]
    for i in port.tiers.size():
        port.tiers[i]=maxi(1,s[2]-1)
        port.levels[i]=mini(port.level_cap(i),s[3]-8)
    port.tiers[s[1]]=s[2]
    port.levels[s[1]]=mini(port.level_cap(s[1]),s[3])
    port.grade.fill(clampi(int((s[0]+4)/22),0,3))
    port.kits[s[1]]=[0,1,mini(4,int(s[0]/15))]

# One voyage. Gives won, seconds, hull left, lowest hull, and how far it came.
static func sail(g,job,skill,luck,cap=1500.):
    outfit(g,job)
    seed(luck*31+7)
    g.sail(false,-1,job)
    g.rng.seed=luck*131+3
    g.r.start=true
    g.r.revived=true
    var him=Captain.new(g,skill,luck)
    var low=1.
    var flag=-1
    for i in int(cap/STEP):
        if g.mode=="breather":
            g.chase.resume(g)
            continue
        him.steer()
        g.fight(STEP)
        g.clock+=STEP
        g.age_effects(STEP)
        if i%40==0:g.visuals(STEP)
        low=minf(low,float(g.player.hp)/g.player.max)
        if flag<0 and g.r.has("armada") and g.r.armada.flag>0:flag=int(g.r.time)
        if g.mode!="play" and g.mode!="breather":break
    var r=g.r
    var far="flag %d, %d%% left"%[flag,roundi(100.*r.armada.get("flag_hp",1.))] if r.has("armada") else ("parts %d"%r.siege.down.size() if r.has("siege") else "kings %d"%r.rulers.won)
    return {"won":bool(r.get("won",false)),"time":r.time,"left":float(g.player.hp)/g.player.max,"low":low,"far":far,"late":r.get("late",false)}

func run():
    var words=Array(OS.get_cmdline_user_args())
    var luck=5
    for w in words:
        if w.begins_with("luck="):luck=w.to_int()
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=77
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    for job in SHIP:
        if words.any(func(w):return w in SHIP) and not job in words:continue
        for skill in Captain.SKILL:
            if words.any(func(w):return w in Captain.SKILL) and not skill in words:continue
            var won=0
            var left=0.
            var spent=0.
            var notes=[]
            for k in luck:
                var out=sail(g,job,skill,k+1)
                won+=int(out.won)
                left+=out.left if out.won else 0.
                spent+=out.time
                notes.append("%s%d/%.2f %s"%["W" if out.won else ("T" if out.late else "L"),out.time,out.low,out.far])
            print("SKILL %-8s %-5s won %d of %d, hull left %.2f, %.0f s"%[job,skill,won,luck,left/maxi(1,won),spent/luck],"   "+" | ".join(notes) if "log" in words else "")
    g.home()
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit()
