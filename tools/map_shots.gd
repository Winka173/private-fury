extends SceneTree
# The living chart: pictures and rules.  Godot --path game --script ../tools/map_shots.gd [-- pics|rules|cost]
var g
var ui
var failed=0
var made=0
var out=""
func _initialize():call_deferred("run")
func check(ok,label):
    made+=1
    if not ok:
        failed+=1
        push_error("FAIL "+str(label))

# Rules only need the last frame drawn; pictures want every one.
var quick=false
func frames(n,dt=.05):
    if quick:
        for i in n:
            g.clock+=dt
            if ui.atlas and ui.atlas.awake:ui.atlas.step(dt)
        g.visuals(dt)
        ui.queue_redraw()
        await process_frame
        return
    for i in n:
        g.clock+=dt
        if ui.atlas:ui.atlas.step(dt) if ui.atlas.awake else null
        g.visuals(dt)
        ui.queue_redraw()
        await process_frame

func snap(label,n=30,dt=.05):
    await frames(n,dt)
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(out+label+".png")

func window(w,h):
    root.size=Vector2i(w,h)
    await process_frame
    await process_frame

func open_chart(cleared,selected=-1,settled=true):
    var story=g.dock.coral
    story.cleared=cleared
    story.selected=mini(g.Coral.STAGES-1,cleared) if selected<0 else selected
    ui.sheet=""
    await frames(2)
    if ui.atlas:ui.atlas._process(.01)
    ui.select_item("chart")
    ui.queue_redraw()
    await process_frame
    await process_frame
    ui.atlas.manual=true
    if settled:
        ui.atlas.front=mini(g.Coral.STAGES/10,int(cleared/10)+1)*46.+2.5
        ui.atlas.stale=true
    await frames(14)
    # The sheet's entry fade ignores touches; the quick clock skips it.
    if quick:ui.enter=1.

func rect_of(key):
    for b in ui.buttons:
        if b[1]==key:return b[0]
    return null

func tap(p):
    ui.contact(1,p,true)
    ui.contact(1,p,false)

func run():
    out=ProjectSettings.globalize_path("res://../tmp/map/")
    var want=OS.get_cmdline_user_args()
    seed(902)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    ui=g.ui
    g.dock.path=""
    g.dock.tiers[5]=4
    g.dock.hull=5
    g.home()
    if want.is_empty() or "pics" in want:await pictures()
    if want.is_empty() or "rules" in want:await rules()
    if want.is_empty() or "cost" in want:await cost()
    print("MAP checks=",made," errors=",failed)
    quit(1 if failed else 0)

func pictures():
    await window(int(OS.get_environment("WIDE")) if OS.get_environment("WIDE") else 540,int(OS.get_environment("WIDE"))*16/9 if OS.get_environment("WIDE") else 960)
    var bend=[4,16,25,33,46,54,63,76,84,95,106,116]
    for s in bend.size():
        if OS.has_environment("SEA") and int(OS.get_environment("SEA"))!=s:continue
        await open_chart(bend[s])
        if s==2:
            ui.atlas.next_bolt=.3
            await frames(5)
        await snap("sea%d"%(s+1),12)
    await open_chart(g.Coral.STAGES-1)
    await snap("last",36)
    # The lane swings round the hole that ends the eighth sea.
    await open_chart(80)
    ui.atlas.goal=INF
    ui.atlas.at=356.
    await snap("round",1)
    await open_chart(23)
    ui.select_item("shop_nextsea")
    await snap("locked",40)
    await open_chart(49)
    await snap("boss",36)
    await open_chart(27,21)
    ui.select_item("stop26")
    await snap("sail",16)
    await open_chart(9)
    await open_chart(10,10,false)
    await snap("part",6)
    g.dock.english=true
    await open_chart(66)
    await snap("english",12)
    g.dock.english=false
    await open_chart(69)
    await snap("god",36)
    await window(450,1000)
    await open_chart(38)
    await snap("tall",20)

func rules():
    quick=true
    await window(540,960)
    for english in [false,true]:
        g.dock.english=english
        await open_chart(g.Coral.STAGES)
        var story=g.dock.coral
        for i in g.Coral.STAGES:
            for hop in g.Coral.STAGES/10:
                if int(i/10)==ui.sea_index:break
                ui.select_item("shop_nextsea" if int(i/10)>ui.sea_index else "shop_prevsea")
                await frames(40)
            # Scroll the way a thumb does until the stop shows.
            for push in 8:
                var seen=rect_of("stop"+str(i))
                if seen!=null and seen.get_center().y<ui.atlas.shelf_top():break
                var way=-1. if ui.atlas.at>i/10*46.+22. or seen!=null else 1.
                if i%10<4:way=-1.
                ui.contact(1,Vector2(300,560),true)
                for k in 7:
                    ui.motion(1,Vector2(300,560+way*18*k))
                    await frames(1,.05)
                ui.contact(1,Vector2(300,560+way*108),false)
                await frames(16)
            var r=rect_of("stop"+str(i))
            check(r!=null,"stop %d on screen"%i)
            if r==null:continue
            # The first button under the thumb must be this very stop.
            tap(r.get_center())
            check(ui.preview_stop==i,"stop %d answers its tap, got %d"%[i,ui.preview_stop])
            await frames(24)
            check(rect_of("stop"+str(i))!=null and rect_of("stop"+str(i)).get_center().y<ui.atlas.shelf_top(),"stop %d clear of the shelf"%i)
        # Locked stages may be read, never chosen.
        await open_chart(12)
        for i in range(13,90):
            ui.preview_stop=i
            ui.sea_index=int(i/10)
            await frames(1,.3)
            check(rect_of("route")==null,"no choose button for %d"%i)
            ui.select_item("route")
            check(ui.sheet=="chart" and story.selected==12,"locked %d stays locked"%i)
        # Sea keys
        await open_chart(35)
        var start=ui.sea_index
        tap(rect_of("shop_nextsea").get_center())
        await frames(40)
        check(ui.sea_index==start+1 and absf(ui.atlas.at-(start+1)*46.-22.)<8.,"next sea")
        tap(rect_of("shop_prevsea").get_center())
        await frames(40)
        check(ui.sea_index==start and absf(ui.atlas.at-start*46.-22.)<8.,"previous sea")
        # A drag that begins on a stop scrolls and does not choose it.
        await open_chart(35,31)
        var before=ui.preview_stop
        var stop_box=rect_of("stop34")
        var was=ui.atlas.at
        ui.contact(1,stop_box.get_center(),true)
        for k in 12:
            ui.motion(1,stop_box.get_center()+Vector2(0,10.*k))
            await frames(1,.016)
        ui.contact(1,stop_box.get_center()+Vector2(0,110),false)
        check(ui.preview_stop==before and ui.atlas.at>was+2.,"drag scrolls without choosing")
        ui.contact(1,stop_box.get_center(),true)
        ui.motion(1,stop_box.get_center()+Vector2(0,60))
        ui.motion(1,stop_box.get_center())
        ui.contact(1,stop_box.get_center(),false)
        check(ui.preview_stop==before,"drag out and back is still a drag")
        await frames(60)
        ui.contact(1,Vector2(360,500),true)
        for k in 10:
            ui.motion(1,Vector2(360,500+38*k))
            await frames(1,.016)
        ui.contact(1,Vector2(360,880),false)
        await frames(70)
        check(ui.sea_index==4,"fling reaches the next sea, now %d"%ui.sea_index)
        # Rail
        var rail=ui.atlas.rail()
        ui.contact(1,rail.position,true)
        ui.contact(1,rail.position,false)
        await frames(40)
        check(ui.sea_index==g.Coral.STAGES/10-1 and ui.preview_stop==before,"rail jumps to the last sea")
        ui.contact(1,rail.end,true)
        ui.contact(1,rail.end,false)
        await frames(40)
        check(ui.sea_index==0,"rail jumps to the first sea")
        # Choose and leave
        await open_chart(35,31)
        tap(rect_of("stop33").get_center())
        await frames(20)
        tap(rect_of("route").get_center())
        check(ui.sheet=="" and story.selected==33,"choose a stage")
        ui.atlas._process(.01)
        check(ui.atlas.view.render_target_update_mode==SubViewport.UPDATE_DISABLED and ui.atlas.seas.is_empty() and not root.disable_3d,"closed chart costs nothing")
        await open_chart(35)
        tap(rect_of("back").get_center())
        check(ui.sheet=="","back to port")
        ui.atlas._process(.01)
        await open_chart(g.Coral.STAGES)
        check(ui.preview_stop==g.Coral.STAGES-1 and rect_of("route")!=null,"finished story opens on the last stage")
        ui.sheet=""
        ui.atlas._process(.01)
    g.dock.english=false
    # The chart leaves memory when a voyage starts.
    g.dock.coral.cleared=5
    g.dock.coral.selected=3
    ui.select_item("short")
    check(g.mode=="play","voyage starts")
    if ui.atlas:ui.atlas._process(1.)
    await process_frame
    check(ui.atlas==null and not root.disable_3d,"chart freed in battle")
    g.home()
    # Won a new sea: the clouds must start closed and finish open.
    await open_chart(9)
    ui.sheet=""
    ui.atlas._process(.01)
    ui.atlas.free()
    ui.atlas=null
    g.dock.coral.cleared=10
    ui.select_item("chart")
    ui.queue_redraw()
    await process_frame
    await process_frame
    ui.atlas.manual=true
    check(ui.atlas.front<60.,"clouds still closed after the win")
    await frames(80)
    check(is_equal_approx(ui.atlas.front,94.5),"clouds part")

func cost():
    quick=false
    var gpu=0.
    await window(540,960)
    var worst=[0,0]
    for s in 9:
        for shift in [-5.5,0.,5.5]:
            await open_chart(mini(90,s*10+4))
            ui.atlas.goal=INF
            ui.atlas.at=s*46.+22.+shift
            ui.atlas.speed=0.
            await frames(2,.001)
            await RenderingServer.frame_post_draw
            var id=ui.atlas.view.get_viewport_rid()
            RenderingServer.viewport_set_measure_render_time(id,true)
            await frames(4,.001)
            gpu=maxf(gpu,RenderingServer.viewport_get_measured_render_time_gpu(id))
            var calls=RenderingServer.viewport_get_render_info(id,RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE,RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
            var tris=RenderingServer.viewport_get_render_info(id,RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE,RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)
            if shift==0.:print("COST sea ",s+1," calls ",calls," tris ",tris)
            worst=[maxi(worst[0],calls),maxi(worst[1],tris)]
    print("COST worst calls ",worst[0]," tris ",worst[1]," gpu ms ",snappedf(gpu,.01)," root 3D off ",root.disable_3d)
