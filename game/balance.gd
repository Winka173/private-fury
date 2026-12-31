extends SceneTree
const Game=preload("res://combat.gd")
var g
var log_file
var difficulty
var stress=false
var strategy=0
var wins=0
var deaths=0

func _initialize():
    var args=OS.get_cmdline_user_args()
    difficulty=int(args[0]) if args else 0
    stress=difficulty==3
    var trial=int(args[1]) if args.size()>1 else 0
    strategy=int(args[2]) if args.size()>2 else 0
    var filename="balance%d.csv"%difficulty if trial==0 else "balance%d-%d.csv"%[difficulty,trial]
    log_file=FileAccess.open("res://../build/"+filename,FileAccess.WRITE)
    log_file.store_line("stage,difficulty,result,seconds,kills,level,hp,max_hp,events,revived,block,peak,salvos,best_streak,convoys")
    g=Game.new()
    g.book.path=""
    g.d=g.book.d
    g.d.intro=true
    g.d.gem=10
    g.map_seed=523+100*difficulty+731*trial
    if args.size()>3:g.map_seed=523+100*difficulty+731*int(args[3])
    seed(g.map_seed)
    var stages=[79] if stress else range(80)
    if args.size()>4:stages=Array(args[4].split(",")).map(func(s):return int(s))
    for n in stages:
        setup(n)
        play(n)
    print("Complete wins=",wins," deaths=",deaths)
    log_file.close()
    g.free()
    quit()

# Standardized gear budgets by chapter, independent from the previous trial.
func setup(n):
    g.d.clear=n
    var zone=int(n/10.)
    g.d.hull=8 if n==0 else 0
    g.d.rank[0]=min(5,1+int(n/6.))
    g.d.xp=n*480
    g.d.build.fill(0)
    for i in min(9,n+1):g.d.build[i]=min(5,1+zone)
    g.d.bag.clear()
    g.d.wear.fill(-1)
    if n>=2:
        for j in min(6,n-1):
            var x=g.book.forge(min(4,1+zone/2),j)
            x.lvl=min(13,zone*2)
            g.d.wear[j]=x.id
    g.d.team=[]
    if n>=4:
        for id in [0,6,12,3,9].slice(0,min(n-3,5)):
            g.d.crew[id]=min(5,1+zone/2)
            g.d.team.append(id)
    g.d.relic=0 if n>=10 else -1

func evade_zones():return true

func advance_test(_i):
    if g.can_salvo():g.unleash()
    g.fight(.1)

func play(n):
    g.begin(n,false,0 if stress else difficulty)
    var peak=0
    var i=0
    while i<(45000 if stress else 8300):
        if g.mode=="cards":
            var best=-1
            var slot=0
            for j in 3:
                var skill=g.r.cards[j][0]
                var weight=[[10,8,9,5,6,5,4,7,8,1,2,1,5,3,2,2,2,2,2],[6,4,6,9,8,10,9,4,4,3,3,5,6,5,9,6,2,2,2],[9,9,4,4,4,4,4,10,5,8,5,7,4,3,3,6,2,2,2]][strategy][skill]
                if weight>best:
                    slot=j
                    best=weight
            g.choose(slot)
        if g.mode=="branch":
            g.r.branch[g.r.branch_id]=(n+g.r.branch_id)%3
            g.phase("play")
        if g.mode=="shop":g.trade(1)
        if g.mode=="pact":g.phase("play")
        if g.mode=="revive" and g.d.relic==0:
            g.r.revived=true
            g.player.hp=roundi(g.player.max*.6)
            g.grant("shield",6.)
            g.phase("play")
        if stress and g.mode=="victory":g.endless()
        if stress and g.r.extra>=3605:break
        if g.mode!="play":break
        var goal=g.player.p+Vector2.from_angle(i*.036)*4.
        if g.r.loot:goal=g.r.loot[0].p
        if g.r.event:goal=g.r.event.p
        if strategy==1:
            for foe in g.enemies:
                if foe.has("bullion"):goal=foe.p
        for e in g.enemies:
            if e.boss:goal=e.p+Vector2.from_angle(i*(.044 if strategy!=2 else -.033))*[6.,8.,4.5][strategy]
        if g.r.has("beacon"):goal=g.r.beacon
        for z in (g.r.zones if evade_zones() else []):
            if z.end-g.r.time<1.1 and g.player.p.distance_to(z.p)<z.radius+1.:
                goal=g.player.p+(g.player.p-z.p).normalized()*4.
                break
        g.steer=g.player.p.direction_to(goal)
        if g.steer.length()<.1:g.steer=Vector2.RIGHT
        advance_test(i)
        peak=max(peak,g.enemies.size())
        i+=1
    var won=g.r.won or (stress and g.r.extra>=3600)
    if won:wins+=1
    else:deaths+=1
    log_file.store_line("%s,%d,%s,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d"%[g.book.stage(n),difficulty,"win" if won else g.mode,int(g.r.time),g.r.kills,g.r.level,g.player.hp,g.player.max,g.r.done,int(g.r.revived),g.r.block,peak,g.r.salvos,g.r.record_streak,g.r.convoys])
    log_file.flush()

