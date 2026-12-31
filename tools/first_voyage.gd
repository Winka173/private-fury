extends "res://../tools/fury_pace.gd"
# The first ten minutes from an empty save, with the hunting helmsman at the wheel.
# Photographs every new thing the player is told, then the port after each voyage.
var out
var pics=[]
var names=[]
func snap(name_of):
    g.ui.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    var pic=root.get_texture().get_image()
    pic.convert(Image.FORMAT_RGB8)
    pic.resize(360,640,Image.INTERPOLATE_LANCZOS)
    pics.append(pic)
    names.append(name_of)
func rest(n):
    for i in n:
        g.clock+=.05
        g.age_effects(.05)
        g.visuals(.05)
        g.ui.queue_redraw()
        await process_frame
func run():
    seed(5)
    root.borderless=true
    root.size=Vector2i(720,1280)
    await process_frame
    out=ProjectSettings.globalize_path("res://../tmp/first/")
    DirAccess.make_dir_recursive_absolute(out)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=5
    root.add_child(g)
    g.set_process(false)
    await process_frame
    if not g.dock.coral:g.switch_port()
    g.dock.path=""
    var ui=g.ui
    var tries=0
    while g.dock.coral.cleared<3 and tries<8:
        tries+=1
        await rest(24)
        await snap("port, cleared %d"%g.dock.coral.cleared)
        var aim=ui.goal()
        if aim and aim.hot:
            ui.select_item("goal")
            await rest(24)
            await snap("goal leads to")
            var key="shop_rank" if ui.sheet=="gear" else "shop_upgrade"
            ui.select_item(key)
            await rest(80)
            await snap("after "+key)
            if ui.stage.busy():ui.stage.close()
            g.home()
            await rest(16)
        ui.select_item("short")
        await rest(6)
        await snap("start of stage %d"%(g.r.stop+1))
        var told=-1
        var said=""
        var frame=0
        while g.mode=="play" and frame<9000:
            g.steer=helm()
            if g.can_salvo():g.unleash()
            g.clock+=1./30.
            g.fight(1./30.)
            if g.mode!="play":break
            frame+=1
            if frame%2==0:
                g.visuals(1./15.)
                ui.queue_redraw()
                await process_frame
            if ui.signs.lesson!=told or g.notice!=said and g.remaining>0:
                var was=told
                told=ui.signs.lesson
                said=g.notice
                print("  t=%5.1f lesson=%s notice=%s hp=%d"%[g.r.time,ui.signs.LESSON[told][0] if told>=0 else "-",said if g.remaining>0 else "-",g.player.hp])
                if told>=0 and told!=was:
                    for k in 8:
                        g.clock+=1./30.
                        g.fight(1./30.)
                        g.visuals(1./30.)
                        ui.queue_redraw()
                        await process_frame
                    if g.mode=="play":await snap("lesson "+ui.signs.LESSON[maxi(0,told)][0])
        print("STAGE ",g.r.stop+1," won=",g.r.won," t=%.0f"%g.r.time," kills=",g.r.kills," boxes=",g.r.boxes," loops=",g.r.loops," boarded=",g.r.get("boarded",0)," gold=",g.r.paid)
        await rest(70)
        await snap("result won=%s"%g.r.won)
        var next=""
        for b in ui.buttons:
            if b[1] in ["continue","onward","again"] and (next=="" or b[1]!="again"):next=b[1]
        ui.select_item("continue" if g.r.won else "home")
        for k in 4:
            if not ui.stage.busy():break
            await rest(50)
            await snap("reveal")
            ui.stage.close()
        if ui.sheet!="":g.home()
    for k in ceili(pics.size()/12.):
        var sheet=Image.create(360*6,1280,false,Image.FORMAT_RGB8)
        for i in mini(12,pics.size()-12*k):sheet.blit_rect(pics[12*k+i],Rect2i(0,0,360,640),Vector2i(i%6*360,int(i/6)*640))
        sheet.save_jpg(out+"sheet%d.jpg"%k,.88)
    for i in names.size():print("PIC ",i," ",names[i])
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    g.queue_free()
    await process_frame
    quit()
