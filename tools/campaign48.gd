extends "res://balance.gd"
# Single day, no free rolls, offline income, paid revive or hidden target info.
func evade_zones():return false

func _initialize():
    difficulty=0
    g=Game.new()
    g.book.path=""
    g.d=g.book.d
    g.d.intro=true
    g.d.gold=100
    g.d.gem=10
    g.map_seed=8548
    seed(g.map_seed)
    var base="res://../build/"
    log_file=FileAccess.open(base+"journey48.csv",FileAccess.WRITE)
    log_file.store_line("stage,difficulty,result,seconds,kills,level,hp,max_hp,events,revived,block,peak,salvos,best_streak,convoys")
    var economy=FileAccess.open(base+"wallet48.csv",FileAccess.WRITE)
    economy.store_line("stage,opening,spent,reward,closing,gems,rank,buildings,team,clear")
    for n in 80:
        for attempt in 5:
            var start=g.d.gold
            setup(n)
            var wallet=g.d.gold
            play(n)
            if g.mode=="revive":g.finish(false)
            economy.store_line("%s,%d,%d,%d,%d,%d,%d,%d,%d,%d"%[g.book.stage(n),start,start-wallet,g.d.gold-wallet,g.d.gold,g.d.gem,g.d.rank[g.d.hull],g.d.build.reduce(func(a,b):return a+b),g.d.team.size(),g.d.clear])
            economy.flush()
            if g.d.clear>n:break
        if g.d.clear<=n:break
    print("Campaign clear=",g.d.clear," deaths=",deaths," gold=",g.d.gold)
    economy.close()
    log_file.close()
    g.free()
    quit(0 if wins==80 else 1)

func setup(n):
    var d=g.d
    if n==0:return
    if d.rank[0]<5 and g.book.pay(g.book.hull_cost(0)):d.rank[0]+=1
    if n>=4:
        for id in [0,6,12,3,9]:
            if not d.crew.has(id) and g.book.pay(g.book.crew_cost(id)):g.book.recruit(id)
            if d.crew.has(id) and not id in d.team:d.team.append(id)
    for j in min(9,n+1):
        if d.build[j]<5 and g.book.pay(g.book.building_cost(j)):d.build[j]+=1
    if n>=2:
        var best=[-1,-1,-1,-1,-1,-1]
        for x in d.bag:
            var score=x.tier*5+x.lvl
            if score>best[x.slot]:
                best[x.slot]=score
                d.wear[x.slot]=x.id
        for x in d.bag:
            if x.id in d.wear and x.lvl<20 and g.book.pay(g.book.equipment_cost(x)):x.lvl+=1
    for id in d.team:
        if d.crew[id]<5 and g.book.pay(g.book.crew_cost(id)):g.book.recruit(id)
