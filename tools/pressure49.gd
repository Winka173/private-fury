extends "res://balance.gd"
var low=1.
var down=0
var up=0
var boss_at=-1.
var above=0
var shields=0
var helm=Vector2.ZERO
func evade_zones():return false
func advance_test(i):
    if i%6==0:helm=g.steer
    g.steer=helm
    if i%21==0 and g.can_salvo():g.unleash()
    var hp=g.player.hp
    if boss_at<0. and g.r.boss:boss_at=g.r.time
    if g.buff("shield"):shields+=1
    g.fight(.1)
    var ratio=float(g.player.hp)/g.player.max
    low=minf(low,ratio)
    if ratio>.9:above+=1
    down+=maxi(0,hp-g.player.hp)
    up+=maxi(0,g.player.hp-hp)
func _initialize():
    var args=OS.get_cmdline_user_args()
    difficulty=int(args[0])
    strategy=int(args[1])
    var path="res://../build/"+args[2]+"49-"+str(difficulty)+str(strategy)
    log_file=FileAccess.open(path+"-run.csv",FileAccess.WRITE)
    var result=FileAccess.open(path+".csv",FileAccess.WRITE)
    result.store_line("stage,difficulty,strategy,won,seconds,boss_s,low_pct,above90_pct,shield_pct,net_loss,net_heal,hp_max,revive")
    for n in [9,29,49,69,79]:
        g=Game.new()
        g.book.path=""
        g.d=g.book.d
        g.d.intro=true
        g.map_seed=4012+strategy*412
        seed(g.map_seed)
        low=1.
        down=0
        up=0
        above=0
        shields=0
        boss_at=-1.
        setup(n)
        play(n)
        var t=g.r.time
        result.store_line("%s,%d,%d,%d,%.1f,%.1f,%.1f,%.1f,%.1f,%d,%d,%d,%d"%[g.book.stage(n),difficulty,strategy,int(g.r.won),t,t-boss_at if boss_at>0 else 0.,100.*low,10.*above/t,10.*shields/t,down,up,g.player.max,int(g.r.revived)])
        result.flush()
        g.free()
    log_file.close()
    result.close()
    print("Pressure runs ",wins,"/",wins+deaths)
    quit()
