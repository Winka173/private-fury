extends SceneTree
# Foes held beside the ship for a 100% look.  OUT=folder ROLES=1,2 STOP=24 STEP=4 N=1  S/godot --resolution 1440x2560 --path game --script ../tools/places_foes.gd -- rank|film|swim
# film: KIND held and filmed every STEP frames, N frames. swim: whale, dolphins and fish close by.
var g
var out=OS.get_environment("OUT")+"/"
func env(k,d):return OS.get_environment(k) if OS.get_environment(k) else d
func _initialize():call_deferred("run")
func step(n,hold=Callable()):
    for i in n:
        if g.mode=="pause":g.phase("play")
        g.player.hp=g.player.max
        for k in ["next_wave","prize_at","sea_at","stream_at","mine_at","zones_next"]:g.r[k]=INF
        g.r.call_index=99
        g.r.calm=-1e9
        g.r.zones.clear()
        if hold.is_valid():hold.call()
        g._process(1./30.)
        if hold.is_valid():hold.call()
    await process_frame
func cut(label,p,size):
    await process_frame
    await RenderingServer.frame_post_draw
    var img=root.get_texture().get_image()
    img.convert(Image.FORMAT_RGB8)
    var at=Vector2i(g.cam.unproject_position(g.to3(p,.6))*Vector2(root.size)/Vector2(root.get_visible_rect().size))-size/2
    at=at.clamp(Vector2i.ZERO,img.get_size()-size)
    img.get_region(Rect2i(at,size)).save_jpg(out+label+".jpg",.94)
func run():
    DirAccess.make_dir_recursive_absolute(out)
    root.borderless=true
    root.size=Vector2i(1440,2560)
    seed(902)
    await process_frame
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    g.ui.desktop=false
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=110
    g.dock.hull=5
    g.set_tier(int(env("TIER","2")))
    for word in OS.get_cmdline_user_args():
        for role in (Array(env("ROLES","1,2,3,4,5,6").split(",")) if word=="rank" else [0]):
            g.home()
            g.sail(false,int(env("STOP","24")))
            g.r.start=true
            g.r.intro=false
            g.ui.signs.learned=0xfffffff
            g.r.units=[]
            g.r.uniques=[]
            await step(8)
            g.enemies.clear()
            g.ui.visible=false
            if word=="swim":
                var life=g.wildlife
                for k in int(env("N","8")):
                    if life:
                        for want in [1,0,2]:
                            for i in life.passages.size():
                                if life.passages[i].species==want:
                                    if k==0:
                                        life.passages[i].p=g.player.p+[Vector2(-5.,3.),Vector2(6.,-3.),Vector2(5.,5.)][want]
                                        life.passages[i].stamp+=1
                                    break
                    await step(int(env("STEP","12")))
                    var img=root.get_texture().get_image()
                    img.save_jpg(out+"swim_%02d.jpg"%k,.94)
                continue
            var spot=Vector2(4.8,-3.6)
            var e=g.deploy(int(role),g.player.p+spot) if word=="rank" else g.foes.send(g,env("KIND","siren"),g.player.p+spot)
            e.approaching=false
            e.ambush_until=0.
            e.hp=99999
            e.max=99999
            if word=="film":e.next=INF if not OS.get_environment("SING") else 0.
            var hold=func():
                e.p=g.player.p+spot
                e.v=Vector2(.9,0.) if word=="film" else Vector2.from_angle(2.5)*1.5
                if word=="rank":
                    e.dir=2.5
                    e.reload=9.
                    e.rush=0.
            await step(20,hold)
            for k in (int(env("N","16")) if word=="film" else 1):
                await step(int(env("STEP","2")),hold)
                await cut("film_%s_%02d"%[env("KIND","siren"),k] if word=="film" else "role%s_%s"%[role,env("STOP","24")],e.p,Vector2i(440,440))
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]+g.ui.voices.values():a.stop()
    quit()
