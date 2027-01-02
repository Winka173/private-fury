extends "res://../tools/ui_tour.gd"
# Play at the battle camera, for the eye: the Star Eater in every attack (is his head in the picture?), clouds of sea 10, the burning glass, allied clockwork ships.
# OUT=folder godot --resolution 1440x2560 --path game -s ../tools/rough_look.gd -- eater clouds lens allies     -> tmp/<OUT>/rough_*.png
func sail_on(seconds,steer,step=1./30.):
    for i in ceili(seconds/step):
        if g.mode=="pause":g.phase("play")
        g.steer=steer
        g.player.hp=g.player.max
        g.clock+=step
        g.r.next_wave=INF
        g.r.prize_at=INF
        g.r.calm=-1e9
        g.fight(step)
        g.age_effects(step)
        g.visuals(step)
        if i%4==0:await process_frame

func keep(label):
    ui.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    var pic=root.get_texture().get_image()
    pic.convert(Image.FORMAT_RGB8)
    pic.save_png(out+"rough_"+label+".png")

func ruler_at(stop,act):
    fresh(110,stop)
    port.hull=15
    rank(15,3)
    g.home()
    g.sail(false,stop)
    g.r.start=true
    g.r.time=34.
    g.r.call_index=99
    ui.signs.learned=0xfffffff
    for i in 4:g.fight(.05)
    g.enemies.clear()
    g.r.boss=true
    g.r.boss_at=g.r.time-20.
    var e=g.spawn(8,g.player.p+Vector2(1.,-8.),true)
    e.approaching=false
    g.r.hints=g.kings.HINT.keys()
    g.r.openings=9
    await sail_on(3.2,Vector2(.05,-.1))
    e.king.act=act
    return e

func clean(e):
    e.act={}
    e.king.todo.clear()
    e.king.erase("move")
    e.still_until=0.
    e.open_until=0.
    g.r.zones.clear()
    for key in ["beam","tilt","errands","dropped"]:g.r.erase(key)
    for key in g.kings.water(g):g.r.sea[key].clear()

func run():
    var args=OS.get_cmdline_user_args()
    root.borderless=true
    root.size=Vector2i(1440,2560)
    out=ProjectSettings.globalize_path("res://../tmp/"+(OS.get_environment("OUT") if OS.get_environment("OUT") else "rough")+"/")
    DirAccess.make_dir_recursive_absolute(out)
    await process_frame
    seed(902)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    ui=g.ui
    g.switch_port()
    port=g.dock
    port.path=""
    story=port.coral
    # low: the plain lens of the two lowest settings
    if "low" in args:g.d.quality=0
    if "eater" in args:
        var e=await ruler_at(99,2)
        var line=""
        for where in [[Vector2(1.5,-7.5),"near"],[Vector2(-2.,-12.),"far"],[Vector2(3.,5.),"south"]]:
            for name_of in ["claws","swallow","gaze","hunt","ten"]:
                clean(e)
                e.p=g.player.p+where[0]
                g.r.way_out=null
                g.r.erase("way_out")
                await sail_on(.8,Vector2(.1,-.05))
                g.kings.perform(g,e,name_of,e.p.direction_to(g.player.p))
                e.king.next=g.r.time+99.
                var top=9999.
                var low=-9999.
                for k in 30:
                    await sail_on(.1,Vector2(.1,-.05))
                    var rig=g.views[e.id].deep
                    var at=g.cam.unproject_position(g.abyss.Rigged.spot(rig,"Halo",Vector3(-.6,2.,0.)))
                    var size=root.get_visible_rect().size
                    top=minf(top,at.y*1280./size.y)
                    low=maxf(low,g.project(g.player.p).y*1280./size.y)
                    if k==16 and name_of in ["claws","gaze","swallow"]:await keep("eater_%s_%s"%[where[1],name_of])
                line+=" %s-%s %d/%d"%[where[1],name_of,top,low]
        print("LOOK crown top / ship low, canvas units:",line)
    if "clouds" in args:
        for stop in [91,97]:
            fresh(110,stop)
            g.sail(false,stop)
            g.r.start=true
            g.r.time=34.
            g.r.call_index=99
            for i in 4:g.fight(.05)
            g.enemies.clear()
            for k in 7:g.deploy([0,1,4,0,2,1,0][k],g.player.p+Vector2(-5.5+1.9*k,-7.5+4.5*(k%2)))
            await sail_on(1.2,Vector2(.3,-1.))
            await keep("clouds_%d"%stop)
    if "lens" in args:
        var e=await ruler_at(109,2)
        clean(e)
        g.kings.perform(g,e,"scorch",Vector2.DOWN)
        e.king.next=g.r.time+99.
        for k in 4:
            await sail_on([.9,1.1,1.2,1.2][k],Vector2(.5,.15))
            await keep("lens_%d"%k)
    if "allies" in args:
        fresh(90)
        port.shop.ships=3<<23
        rank(23,5)
        g.sail(false,-1,"armada1")
        g.r.start=true
        for i in 120:
            g.player.hp=g.player.max
            g.steer=Vector2(0,-1)
            g.fight(.05)
            g.clock+=.05
            g.age_effects(.05)
            g.visuals(.05)
        var hers=g.r.boats.filter(func(b):return b.has("ally") and str(b.look).contains("clock"))
        print("LOOK allied clockwork ships: ",hers.size())
        if hers:
            for k in 4:
                for i in 6:
                    hers[0].hp=hers[0].max
                    g.player.hp=g.player.max
                    g.fight(.033)
                    g.clock+=.033
                    g.age_effects(.033)
                    g.visuals(.033)
                    await process_frame
                # Her own close-up: the camera goes to her, the fight does not know.
                g.cam.position+=g.to3(hers[0].p-g.player.p+Vector2(0,1.4+3.4))
                g.cam.size*=.28
                ui.hide()
                await keep("ally_%d"%k)
                ui.show()
                var node=g.views[hers[0].id].node
                print("LOOK hand %.2f gear %.2f"%[node.get_node("Hand").rotation.y,node.get_node("Cog0").rotation.y] if node.has_node("Hand") else "LOOK no parts")
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    g.queue_free()
    await process_frame
    quit()
