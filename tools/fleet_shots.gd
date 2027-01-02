extends SceneTree
# Pictures of the great sea battle. SHOT picks what, WAR=0..2, SIZE=1080x1920, AT=seconds, FLEET=few for a captain with one ship.
#   card    paintings for cards and the page: game/art/paint/fleetN.png and chiefN.png
#   enter   the two lines sighting each other        thick   the middle of the fight, several moments
#   sink    an ally going down and the next arriving  chief   the flagship comes in and fights
#   ends    victory and both defeats                  strip   ten seconds of battle
# Sheets go to tmp/look/fleet_<SHOT>_<WAR>.png. FULL=1 also keeps every single picture.
var g
var cells=[]
var names=[]
var CELL=Vector2i(405,720)
var bot
func _initialize():call_deferred("run")
func env(key,other):return OS.get_environment(key) if OS.get_environment(key)!="" else other

func roll(seconds,dt=.04,drawn=3):
    for i in ceili(seconds/dt):
        if g.mode=="result" and g.ending>4.:return
        if g.mode=="pause":g.phase("play")
        if g.mode=="play":
            if bot.beat%3==0:g.steer=bot.screen(bot.helm())
            bot.beat+=1
            if g.can_salvo() and g.enemies.filter(func(e):return e.hp>0 and e.p.distance_to(g.player.p)<10.).size()>1:g.unleash()
        g._process(dt)
        if i%drawn==0:await process_frame

func snap(label):
    g.ui.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    var img=root.get_texture().get_image()
    if OS.get_environment("FULL")!="":img.save_png(ProjectSettings.globalize_path("res://../tmp/look/fleet_%s.png"%label))
    img.resize(CELL.x,roundi(CELL.x*img.get_height()/float(img.get_width())),Image.INTERPOLATE_LANCZOS)
    img.convert(Image.FORMAT_RGB8)
    cells.append(img)
    names.append(label)

func sheet(file,cols=4):
    var tall=cells[0].get_height()
    var out=Image.create((CELL.x+4)*mini(cols,cells.size()),(tall+4)*ceili(cells.size()/float(cols)),false,Image.FORMAT_RGB8)
    for i in cells.size():out.blit_rect(cells[i],Rect2i(Vector2i.ZERO,cells[i].get_size()),Vector2i((i%cols)*(CELL.x+4),int(i/cols)*(tall+4)))
    out.save_png(ProjectSettings.globalize_path("res://../tmp/look/"+file+".png"))
    print("SHEET ",file," ",names)
    cells.clear()
    names.clear()

func war(n):
    g.home()
    var port=g.dock
    port.coral.cleared=[22,52,90][n]
    for i in port.tiers.size():
        port.tiers[i]=[2,3,4][n]
        port.levels[i]=mini(port.level_cap(i),[18,46,70][n])
    port.hull=int(env("HULL",str([5,10,16][n])))
    port.tiers[port.hull]=[2,3,5][n]
    port.levels[port.hull]=[24,52,80][n]
    port.grade.fill(1+int(n>0)+int(n>1))
    port.kits[port.hull]=[0,1,[0,3,4][n]]
    if env("SKIN","")!="":port.skin=int(env("SKIN",""))
    if env("FLEET","")=="few":
        port.coral.cleared=[22,52,90][n]
        for i in port.tiers.size():port.tiers[i]=1
    g.sail(false,-1,"armada%d"%n)
    g.r.start=true

func ahead(t):
    # Time passes without pictures.
    while g.r.time<t and g.mode=="play":
        if bot.beat%4==0:g.steer=bot.screen(bot.helm())
        bot.beat+=1
        if g.can_salvo():g.unleash()
        g.fight(.05)
        g.clock+=.05
        g.age_effects(.05)
        if bot.beat%10==0:g.visuals(.05)
        g.player.hp=maxi(g.player.hp,int(g.player.max*.5))

func pose(at,pitch,size,file):
    root.size=Vector2i(1440,1080)
    await process_frame
    g.cam.rotation_degrees.x=pitch
    g.cam.size=size
    g.cam.position=g.to3(at,1.2)+g.cam.basis.z*48.
    await process_frame
    await RenderingServer.frame_post_draw
    var img=root.get_texture().get_image()
    img.convert(Image.FORMAT_RGB8)
    img.save_png(ProjectSettings.globalize_path("res://../tmp/look/raw_%s.png"%file))
    cells.append(img.duplicate())
    cells[-1].resize(405,304,Image.INTERPOLATE_LANCZOS)
    names.append(file)
    g.cam.rotation_degrees.x=-g.PITCH

func run():
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../tmp/look"))
    seed(5)
    var size=env("SIZE","1080x1920").split("x")
    root.borderless=true
    root.max_size=Vector2i(4000,4000)
    root.size=Vector2i(int(size[0]),int(size[1]))
    await process_frame
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.ui.desktop=env("PHONE","")==""
    bot=load("res://../tools/fleet_test.gd").new()
    bot.g=g
    g.ui.signs.learned=(1<<30)-1
    var n=int(env("WAR","0"))
    var shot=env("SHOT","thick")
    match shot:
        "enter":
            war(n)
            for k in 8:
                await roll(.9)
                await snap("enter%d"%k)
        "thick":
            war(n)
            for t in env("AT","14,30,50,75").split(","):
                ahead(float(t)-1.6)
                await roll(1.6)
                await snap("thick%s"%t)
        "strip":
            war(n)
            ahead(float(env("AT","24")))
            await roll(1.)
            for k in 10:
                await roll(1.)
                await snap("strip%d"%k)
        "sink":
            war(n)
            ahead(float(env("AT","16")))
            await roll(1.)
            var near=null
            for b in g.r.boats:
                if b.has("ally") and b.hp>0 and (near==null or b.p.distance_to(g.player.p)<near.p.distance_to(g.player.p)):near=b
            near.hp=near.max*.3
            near.saved_at=g.r.time
            await roll(.5)
            await snap("hurt")
            g.sides.wound(g,near,9999.,near.p,Vector2.UP)
            for k in 7:
                await roll(.7)
                await snap("sink%d"%k)
        "chief":
            war(n)
            # The line is spent: the last of the reserve and the flagship.
            while g.r.armada.flag==0 and g.mode=="play":
                g.r.armada.theirs=mini(g.r.armada.theirs,g.armada.GUARD[n])
                ahead(g.r.time+.5)
            # HURT=share: how much of it is left, to see its later stages.
            if env("HURT","")!="":
                await roll(3.)
                for e in g.enemies:
                    if e.has("flagship"):e.hp=int(e.max*float(env("HURT","")))
            for k in 12:
                await roll(float(env("STEP","1.1")))
                await snap("chief%d"%k)
        "card":
            # Low over the water, no words. 960 by 720.
            g.ui.hide()
            for k in 3:
                war(k)
                ahead([11.,13.,13.][k])
                await roll(.8)
                var mid=Vector2(0.,g.r.armada.front+.5)
                g.feel.node.hide()
                await pose(mid,-24.,17.,"fleet%d"%k)
                g.r.armada.theirs=0
                for e in g.enemies:e.hp=0
                for i in 3:g.armada.send_enemy(g)
                g.armada.call_flagship(g)
                for e in g.enemies:
                    if not e.has("flagship"):continue
                    e.p=Vector2(0.,g.r.armada.front-6.)
                    e.dir=.62
                    for o in g.enemies:
                        if o.id!=e.id:o.p=e.p+Vector2([-6.,5.,1.][o.id%3],[-5.,-4.,-8.][o.id%3])
                    for b in g.r.boats:b.p+=Vector2(0.,40.)
                    g.player.p=e.p+Vector2(0.,16.)
                    g.feel.node.hide()
                    g.r.armada.erase("flag_from")
                    g.visuals(.03)
                    g.effects.clear()
                    # The tall red junk of the last war would stand before the flagship.
                    for part in ["node","mirror"]:
                        if k==2 and g.views[g.player.id].get(part):g.views[g.player.id][part].hide()
                    await pose(e.p+Vector2(.4,-2.),-17.,13.,"chief%d"%k)
                    g.feel.node.show()
        "cost":
            for job in ["story","armada0","armada1","armada2"]:
                if job=="story":
                    war(2)
                    g.home()
                    g.dock.coral.selected=77
                    g.sail(false)
                    g.r.start=true
                else:war(job.to_int())
                ahead(20.)
                var draws=0
                var faces=0
                var many=0
                var most=0
                for i in 400:
                    await roll(.04,.04,1)
                    if i%10:continue
                    var d=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
                    draws+=d
                    most=maxi(most,d)
                    faces+=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
                    many+=1
                print("SHEET COST %s: %d draws (most %d), %d thousand faces, %d ships"%[job,draws/many,most,faces/many/1000,g.enemies.size()+g.r.boats.size()+1])
            quit()
            return
        "sails":
            # The same moment under every sail the captain can wear.
            for skin in 10:
                OS.set_environment("SKIN",str(skin))
                war(n)
                ahead(float(env("AT","16")))
                await roll(3.6)
                await snap("sail%d"%skin)
        "ends":
            for how in 3:
                war(n)
                ahead(20.)
                if how==0:
                    while g.r.armada.flag==0 and g.mode=="play":
                        g.r.armada.theirs=mini(g.r.armada.theirs,g.armada.GUARD[n])
                        ahead(g.r.time+.5)
                    ahead(g.r.time+6.)
                    for e in g.enemies:
                        if e.has("flagship"):
                            e.hp=1
                            g.hit(e,50.)
                    for k in 5:
                        await roll(1.1)
                        await snap("win%d"%k)
                    await roll(4.)
                elif how==1:
                    g.r.revived=true
                    g.r.timer.clear()
                    g.player.hp=0
                    await roll(4.5)
                else:
                    g.r.armada.ours=0
                    for b in g.r.boats:b.hp=0
                    await roll(7.)
                await snap("end%d"%how)
    sheet("fleet_%s_%d%s"%[shot,n,env("HURT","")],5 if shot=="sails" else 4)
    print("SHOTS done")
    bot.free()
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]+g.ui.voices.values():a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit()
