extends SceneTree
# A boss at 60 frames a second, the way the fight drives it: idle, wind-up, blow, and a second blow with no
# wind-up (Kraken's grasp and whirl). ZONE=1 OUT=name -> tmp/look/name_idle.png, _attack.png (16 and 24 frames in a
# row), _whole.png (every 8th frame), and the largest jump per frame of the tracked points.
var g
func _initialize():call_deferred("run")
func run():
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
    g.dock.coral.cleared=100
    var z=int(OS.get_environment("ZONE"))
    var out=OS.get_environment("OUT")
    g.ui.select_item("chart")
    g.ui.select_item("stop"+str(g.Coral.lair(z)))
    g.ui.select_item("route")
    g.ui.select_item("short")
    for i in 6:g.fight(.05)
    g.enemies.clear()
    var b=g.spawn(8,g.player.p+Vector2(0,-7.5),true)
    b.dir=1.3
    b.v=Vector2.ZERO
    b.reload=5.
    b.cast47=-9.
    g.r.boss=true
    var dt=1./60.
    var shots={"idle":[],"attack":[],"whole":[]}
    var old={}
    var pace={}
    var worst={"idle":[0.,0.,0],"attack":[0.,0.,0],"second":[0.,0.,0]}
    var log=[]
    # Frames: 0 idle, 120 wind-up, 166 blow (cast47), 330 second blow with no wind-up, 460 end.
    for i in range(-60,460):
        if g.mode=="pause":g.phase("play")
        g.clock+=dt
        g.r.time+=dt
        b.reload=5.
        if i>=120 and i<166:b.reload=maxf(.2,(166-i)*dt)
        if i==166 or i==330:b.cast47=g.r.time
        g.visuals(dt)
        g.ui.visible=false
        var body=g.views[b.id].deep
        var part="idle" if i<120 else ("attack" if i<330 else "second")
        var top=0.
        for key in body:
            if not (str(key).begins_with("elbow") or str(key) in ["mouth","wingtip"]):continue
            var p=body[key]
            if old.has(key):
                var v=p-old[key]
                if pace.has(key) and i>0:
                    worst[part][0]=maxf(worst[part][0],v.length())
                    top=maxf(top,(v-pace[key]).length())
                    if top>worst[part][1]:worst[part][1]=top;worst[part][2]=i
                pace[key]=v
            old[key]=p
        log.append("%d %.4f"%[i,top]+(" wind %.2f blow %.2f at %s"%[body.now.windup,body.now.attack,body.node.to_local(body.mouth).snappedf(.01)] if body.has("now") and body.has("mouth") else ""))
        var want=[]
        if i>=40 and i<56:want.append("idle")
        if i>=162 and i<186:want.append("attack")
        if i>=100 and i<356 and i%8==0:want.append("whole")
        if want:
            await process_frame
            await RenderingServer.frame_post_draw
            var shot=root.get_texture().get_image()
            shot.convert(Image.FORMAT_RGB8)
            var at=g.project(b.p,1.6)*Vector2(root.size)/g.ui.bounds
            shot=shot.get_region(Rect2i(clampi(int(at.x)-560,0,320),maxi(0,int(at.y)-620),1120,1120))
            shot.resize(400,400,Image.INTERPOLATE_LANCZOS)
            for w in want:shots[w].append(shot)
    for w in shots:
        var n=shots[w].size()
        var sheet=Image.create(3200,400*ceili(n/8.),false,Image.FORMAT_RGB8)
        for i in n:sheet.blit_rect(shots[w][i],Rect2i(0,0,400,400),Vector2i(i%8*400,i/8*400))
        sheet.save_png(ProjectSettings.globalize_path("res://../tmp/look/%s_%s.png"%[out,w]))
    for part in worst:print("STRIP %s %s: fastest %.3f m/frame, sharpest change of speed %.3f m/frame at frame %d"%[out,part,worst[part][0],worst[part][1],worst[part][2]])
    var f=FileAccess.open(ProjectSettings.globalize_path("res://../tmp/look/%s.txt"%out),FileAccess.WRITE)
    f.store_string("\n".join(log))
    f=null
    quit()
