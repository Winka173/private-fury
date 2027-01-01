extends SceneTree
# The Sky Sea from the battle camera: three stages, its drifting dark, and the two kinds that debut there at the mark and at the blow.
# S/godot --path game --script ../tools/sky_shots.gd  -> tmp/look/sky.jpg
var g
var cells=[]
const CELL=Vector2i(450,800)
const DT=.05
func _initialize():call_deferred("run")

func roll(seconds,steer):
    for i in ceili(seconds/DT):
        g.steer=steer
        g.player.hp=g.player.max
        g.clock+=DT
        g.r.next_wave=INF
        g.r.prize_at=INF
        g.r.calm=-1e9
        g.r.cool.fill(9.)
        g.fight(DT)
        g.age_effects(DT)
        g.visuals(DT)
        if i%2==0:await process_frame

func snap(label):
    g.ui.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    var img=root.get_texture().get_image()
    img.resize(CELL.x,CELL.y,Image.INTERPOLATE_LANCZOS)
    img.convert(Image.FORMAT_RGB8)
    cells.append(img)
    print("SKY ",label)

func depart(stop):
    g.home()
    g.sail(false,stop)
    g.r.start=true
    g.r.time=34.
    g.r.call_index=99
    g.ui.signs.learned=0xfffffff
    for i in 4:g.fight(DT)
    g.enemies.clear()

func run():
    seed(5)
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
    g.dock.coral.cleared=100
    g.dock.hull=15
    g.dock.tiers[15]=3
    for stop in [90,95,98]:
        depart(stop)
        for k in 3:g.deploy([0,1,4][k],g.player.p+Vector2(-5.+5.*k,-7.+2.*(k%2)))
        await roll(1.6,Vector2(.3,-1.))
        await snap("stage %d"%(stop+1))
    depart(96)
    g.kings.sky.overcast(g)
    for s in g.r.shades:s.p=g.player.p+Vector2(4.,-8.)
    await roll(2.2,Vector2(0.,-1.))
    await snap("the dark")
    for kind in ["owl","chime"]:
        depart(94 if kind=="chime" else 91)
        var e=g.foes.send(g,kind,g.player.p+Vector2(4.5,-5.))
        e.approaching=false
        e.erase("ambush_until")
        e.p=g.player.p+Vector2(4.5,-5.)
        e.next=g.r.time+.3
        await roll(1.5,Vector2(.1,-.2))
        await snap(kind+" mark")
        await roll(.45 if kind=="owl" else .9,Vector2.ZERO)
        await snap(kind+" blow")
    var out=Image.create((CELL.x+4)*4,(CELL.y+4)*2,false,Image.FORMAT_RGB8)
    for i in cells.size():out.blit_rect(cells[i],Rect2i(Vector2i.ZERO,CELL),Vector2i((i%4)*(CELL.x+4),int(i/4)*(CELL.y+4)))
    out.save_jpg(ProjectSettings.globalize_path("res://../tmp/look/sky.jpg"),.9)
    quit()
