extends SceneTree
# The end of a story as one strip: the last ruler (STOP=99 the Star Eater, 109 the Collector) spared once, the last act, his fall, the result, the three closing pages and the sail.
# EN=1 in English. S/godot --path game --script ../tools/finale.gd  -> tmp/look/finale.jpg
var g
var cells=[]
const CELL=Vector2i(360,640)
func _initialize():call_deferred("run")

func roll(seconds):
    for i in ceili(seconds/.05):
        g.steer=Vector2(.25,-.2)
        g.player.hp=g.player.max
        if g.mode=="play":g.grant("shield",.3)
        g._process(.05)
        if g.ui.stage.busy():g.ui.stage.tick(.0)
        await process_frame

func snap():
    g.ui.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    var img=root.get_texture().get_image()
    img.resize(CELL.x,CELL.y,Image.INTERPOLATE_LANCZOS)
    img.convert(Image.FORMAT_RGB8)
    cells.append(img)

func tap(key):
    for b in g.ui.buttons:
        if b[1]==key:
            g.ui.select_item(key)
            return
    print("FINALE no button ",key)

func run():
    var stop:int=int(OS.get_environment("STOP")) if OS.get_environment("STOP")!="" else 109
    seed(3)
    root.borderless=true
    root.size=Vector2i(1080,1920)
    await process_frame
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.english=OS.get_environment("EN")!=""
    g.dock.coral.cleared=stop
    g.dock.coral.selected=stop
    g.dock.hull=15
    g.dock.tiers[15]=3
    g.sail(true,stop)
    g.r.start=true
    g.r.time=238.
    g.r.boss_at=238.
    g.r.next_wave=INF
    g.r.call_index=99
    g.enemies.clear()
    g.r.boss=true
    var b=g.spawn(8,g.player.p+Vector2(3,-9.),true)
    g.met_boss=b.id
    g.boss_age=9.
    b.dir=1.6
    await roll(.3)
    g.kings.enter(g,b)
    await roll(1.)
    b.hp=1
    b.budget=1e9
    b.budget_time=INF
    for k in 30:
        if b.get("last",false):break
        b.erase("boss_guard")
        g.r.timer.erase("boss_guard"+str(b.id))
        g.hit(b,999.)
        await roll(.1)
    print("FINALE spared ",b.get("last",false)," hull ",b.hp," of ",b.max)
    for wait in [.5,1.2,2.5,3.,3.]:
        await roll(wait)
        await snap()
    b.hp=1
    for k in 30:
        if g.r.has("fall"):break
        b.budget=1e9
        b.erase("boss_guard")
        g.r.timer.erase("boss_guard"+str(b.id))
        g.hit(b,99999.)
        await roll(.1)
    for wait in [.4,1.2,1.,1.,1.,1.2]:
        await roll(wait)
        await snap()
    for k in 200:
        if g.mode=="result":break
        await roll(.1)
    print("FINALE mode ",g.mode," won ",g.r.won," gifts ",g.r.gifts)
    await roll(3.)
    await snap()
    tap("continue")
    for k in 3:
        await roll(.4)
        for late in [1.9,8.]:
            g.ui.stage.t=g.ui.stage.page_at+late
            g.ui.stage.queue_redraw()
            await snap()
        g.ui.stage.tap()
    print("FINALE next ",g.ui.stage.kind)
    g.ui.stage.t=1.9
    g.ui.stage.queue_redraw()
    await snap()
    g.ui.stage.tap()
    await roll(1.5)
    print("FINALE ends on ",g.ui.sheet," grade ",g.ui.grade," stage ",g.ui.preview_stop)
    await snap()
    var cols=6
    var out=Image.create((CELL.x+4)*cols,(CELL.y+4)*ceili(cells.size()/float(cols)),false,Image.FORMAT_RGB8)
    for i in cells.size():out.blit_rect(cells[i],Rect2i(Vector2i.ZERO,CELL),Vector2i((i%cols)*(CELL.x+4),int(i/cols)*(CELL.y+4)))
    out.save_jpg(ProjectSettings.globalize_path("res://../tmp/look/finale.jpg"),.9)
    quit()
