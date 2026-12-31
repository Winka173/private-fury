extends SceneTree
var g
var net
var errors=0
func _initialize():call_deferred("run")
func check(ok,s):
    if not ok:
        errors+=1
        push_error(s)
func port():
    g.ui.dispatch("network")
    net=g.network
    net.server.text="http://127.0.0.1:"+OS.get_cmdline_user_args()[0]
func request(op,success=true):
    net.select(op)
    for j in 150:
        if not net.action:break
        await process_frame
    check(net.action=="" and (not success or net.me.size()>0),op+" "+net.notice.text)
func photo(name):
    if not OS.has_feature("editor") or not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("res://../build")):return
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../build/look50-"+name+".png"))
func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.book.path="user://qa-sync-test"
    g.d.intro=true
    g.d.gold=256000
    g.d.clear=30
    g.d.hull=0
    g.d.rank[0]=3
    g.d.plots[0]=Vector2(1.25,1.)
    g.book.forge(2)
    g.home()
    g.start(9)
    g.r.kills=115
    g.r.time=606.
    g.r.gold=1821
    g.finish(true)
    g.skip_scene()
    g.home()
    g.d.gold=256000
    for i in 3:g.port_action("estate",0)
    check(g.d.estate==3 and g.d.gold==128000,"estate")
    g.port_action("estate",0)
    check(g.d.gold==128000,"no repeat")
    for i in 24:await process_frame
    await photo("home")
    port()
    var payload=g.d.duplicate(true)
    for key in net.LOCAL:payload.erase(key)
    check(net.valid(payload),"campaign profile")
    payload.bag[0].sub=[100]
    check(not net.valid(payload),"invalid bag")
    await photo("server")
    net.field.text="Thuỷ thủ 01"
    await request("register")
    if not net.token:
        quit(1)
        return
    var device1=net.token
    await request("upload")
    check(net.revision==1 and net.board.size()==1,"published")
    net.field.text="Sóng Bạc"
    await request("create")
    check(net.me.guild=="Sóng Bạc","guild")
    await request("pair")
    var pairing=net.message.split("    ")[1]
    net.close()
    await process_frame
    port()
    net.field.text=pairing
    await request("link")
    check(net.me.guild=="Sóng Bạc" and net.revision==0,"link")
    var device2=net.token
    g.d.gold=17
    g.d.music=20
    await request("upload",false)
    check(net.notice.text.contains("tải về"),"prevent overwrite")
    await request("download")
    check(net.staged and g.d.gold==17,"no implicit replace "+net.notice.text)
    net.select("accept")
    check(g.book.snapshot(g.book.path+".before-sync").get("data",{}).get("gold",0)==17,"backup")
    check(g.d.gold==128000 and g.d.plots[0]==Vector2(1.25,1.) and g.d.music==20,"sync")
    await request("upload")
    check(net.revision==2,"second writer")
    net.token=device1
    net.revision=1
    net.me.revision=1
    await request("upload",false)
    check(net.notice.text.contains("Máy khác"),"revision conflict")
    await request("revoke")
    net.token=device2
    await request("status",false)
    check(net.notice.text.contains("chưa ghép"),"device revoked")
    net.close()
    await process_frame
    port()
    net.field.text=pairing
    await request("link",false)
    check(net.token.is_empty(),"one-use")
    net.field.text="Thuyền Trưởng"
    await request("register")
    net.field.text="sóng bạc"
    await request("join")
    check(net.members.size()==2,"two members")
    g.d.clear=42
    await request("upload")
    net.select("board")
    check(net.board.size()==2 and net.board[0][1]==42,"rank")
    await photo("rank")
    await request("leave")
    check(net.me.guild.is_empty(),"leave")
    net.close()
    await process_frame
    for a in g.sfx+g.score.tracks:a.stop()
    g.queue_free()
    await create_timer(.25).timeout
    print("Online QA failures ",errors)
    quit(errors)
