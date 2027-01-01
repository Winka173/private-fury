extends "res://../tools/king_shots.gd"
# The weather and hazards of every sea on one sheet, next to what the water shows for them.
# ONLY=storm,ice limits the list. OUT names the sheet.
func scene(z):
    g.home()
    g.sail(false,z*10+4)
    g.r.start=true
    g.r.time=30.
    g.r.sea_at=INF
    g.r.zones_next=INF
    g.r.next_wave=INF
    g.r.call_index=99
    g.r.stream_at=INF
    for i in 6:
        g.fight(.05)
        g.r.prize_at=INF
    g.enemies.clear()
    g.r.loot.clear()
    g.r.extra_vortex=null
    for k in g.islands.size():g.islands[k][0]=-900.-60.*k
    await roll(1.6,Vector2(.3,-.5))

func run():
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../tmp/look"))
    seed(3)
    root.borderless=true
    root.size=Vector2i(1440,2560)
    await process_frame
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=80
    var way=Vector2(.3,-.5)
    var only=OS.get_environment("ONLY").split(",",false)
    for name_of in ["sea1","storm","ice","fire","fog","current","wind","whirl","ownwhirl","stream","mines"]:
        if only and not only.has(name_of):continue
        await scene({"sea1":1,"storm":2,"ice":3,"fire":4,"fog":5,"current":6,"wind":7,"whirl":6,"ownwhirl":0,"stream":0,"mines":2}[name_of])
        match name_of:
            "storm":
                for k in 3:
                    g.strike=.42
                    await roll(.1,way)
                    await snap("storm_bolt%d"%k)
                    await roll(.6,way)
            "ice":
                g.danger(g.player.p+Vector2(1.,-3.),3.,2.,0,true)
                await roll(1.3,way)
                await snap("ice_warn")
                await roll(.85,way)
                await snap("ice_land")
                await roll(.5,way)
                await snap("ice_after")
                for i in 5:g.kings.field(g,g.player.p+Vector2.from_angle(i*1.3)*(3.+i*.6),.95,"floe",9.)
                await roll(1.)
                await snap("ice_floes")
            "fire":
                g.danger(g.player.p+Vector2(1.,-3.),3.,1.8,0)
                await roll(1.2,way)
                await snap("fire_warn")
                await roll(.75,way)
                await snap("fire_land")
                for i in 4:g.kings.field(g,g.player.p+Vector2.from_angle(i*1.5)*(3.2+i*.5),1.35,"fire",6.,0.)
                await roll(1.)
                await snap("fire_water")
            "fog":
                await snap("fog")
                g.r.beacon=g.player.p+Vector2(3.,-5.)
                await roll(.6)
                await snap("fog_lamp")
                g.grant("light",9.)
                g.r.erase("beacon")
                await roll(1.2)
                await snap("fog_lit")
            "whirl":
                g.r.extra_vortex=[g.player.p+Vector2(2.,-6.),g.r.time+5.,true,g.r.time]
                await roll(1.5)
                await snap("whirl_early")
                await roll(2.)
                await snap("whirl_late")
                await roll(1.3)
                await snap("whirl_end")
            "ownwhirl":
                g.r.extra_vortex=[g.player.p+Vector2(1.,-5.),g.r.time+5.,false,g.r.time]
                await roll(1.6)
                await snap("own_whirl")
            "stream":
                g.r.stream_at=0.
                for k in 40:
                    await roll(.2,way)
                    if g.r.has("stream"):break
                await roll(1.6,way)
                await snap("stream")
            "mines":
                for j in 3:g.r.hazards.append([g.player.p+Vector2(j*3.-3.,-5.),g.r.time+13.])
                g.r.hazards.append([g.player.p+Vector2(-2.5,3.5),g.r.time+13.,true,-1])
                await roll(.6)
                await snap("mines")
            _:
                await snap(name_of)
                await roll(1.,way)
                await snap(name_of+"_b")
    sheet(OS.get_environment("OUT") if OS.get_environment("OUT")!="" else "sea")
    quit()
