extends SceneTree
# Device table and the automatic step down. Headless.
func _initialize():
    var T=load("res://tiers.gd")
    var bad=0
    for q in [["Adreno (TM) 750",11.,8,2],["Adreno (TM) 730",7.5,8,2],["Adreno (TM) 650",7.5,8,1],["Adreno (TM) 619",5.6,8,0],["Adreno (TM) 830",15.,8,2],["Mali-G710 MC10",7.5,8,2],
        ["Mali-G78",7.5,8,1],["Mali-G57 MC2",5.6,8,0],["Mali-G52",3.7,8,0],["Immortalis-G925 MC12",15.,8,2],["Apple A15 GPU",5.6,6,2],["Apple A12 GPU",3.8,6,1],["Samsung Xclipse 940",11.,10,2],["PowerVR Rogue GE8320",2.8,8,0],["Adreno (TM) 740",5.,8,1]]:
        var got=T.grade(q[0],q[1],q[2])
        if got!=q[3]:
            bad+=1
            print("TIERS FAIL ",q," got ",got)
    var meter=load("res://frame_meter.gd").new()
    meter.reset(1.)
    var ticks=0
    while meter.stuck<2 and ticks<200:
        meter.tune(40.,45.,16.7)
        ticks+=1
    if ticks>=200 or meter.scale<.7:
        bad+=1
        print("TIERS FAIL meter ",ticks," ",meter.scale)
    print("TIERS errors=",bad," seconds before a tier is dropped=",ticks," floor=",meter.scale)
    quit(bad)
