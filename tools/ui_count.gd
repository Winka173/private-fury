extends "res://../tools/ui_tour.gd"
# How many things the interface puts on the screen: pictures, plates, bars and words, each counted once.
# A plate with a word on it is two. OUT=folder SIZE=1440x2560 godot --path game -s ../tools/ui_count.gd -- [sail]
# With "sail" it also steers real fights and photographs them, so two versions can be laid side by side.
const SCREENS=["hud-2","hud-4","hud-6","hud-boss","hud-prize","hud-edge","lesson-crate","port-mid","port-late","port-lure","chart","chart-last","chart-new","win","win-gift","loss","pause","outfit","yard","voyages-late","journal","crew","market","roster"]
const FIGHTS=[[100,14,60.],[46,11,70.],[89,16,0.]]
const SPY="""extends "%s"
var tally=0
var deep=0
func stamp(a,b,c,d=Color.WHITE):
    tally+=int(deep==0)
    super.stamp(a,b,c,d)
func strip_of(a,b,c=Color.WHITE):
    tally+=int(deep==0)
    super.strip_of(a,b,c)
func tile_of(a,b,c=Color.WHITE,d=18.):
    tally+=int(deep==0)
    super.tile_of(a,b,c,d)
func paint_art(a,b,c,d=Color.WHITE):
    tally+=int(deep==0)
    super.paint_art(a,b,c,d)
func fleet_icon(a,b,c,d,e=1):
    tally+=int(deep==0)
    super.fleet_icon(a,b,c,d,e)
func crate_mark(a):
    tally+=int(deep==0)
    super.crate_mark(a)
func gauge(a,b,c,d=-1.):
    tally+=int(deep==0)
    super.gauge(a,b,c,d)
func groove(a,b,c):
    tally+=int(deep==0)
    super.groove(a,b,c)
func cord_line(a,b,c,d=9.,e=Color.WHITE):
    tally+=int(deep==0)
    super.cord_line(a,b,c,d,e)
func jot(a,b,c,d,e):
    tally+=1
    super.jot(a,b,c,d,e)
func plank_key(a,b=false,c=true,d=0.):
    tally+=1
    deep+=1
    super.plank_key(a,b,c,d)
    deep-=1
func raised_key(a,b):
    tally+=1
    deep+=1
    super.raised_key(a,b)
    deep-=1
func _draw():
    tally=0
    super._draw()
"""
func shoot(name_of):
    ui.ledger=[]
    ui.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    print("COUNT %-14s things=%d words=%d keys=%d"%[name_of,ui.tally,ui.ledger.size(),ui.buttons.size()])
    var pic=root.get_texture().get_image()
    pic.convert(Image.FORMAT_RGB8)
    pic.save_png(out+name_of+".png")

func run():
    var part=OS.get_environment("SIZE").split("x")
    root.borderless=true
    root.size=Vector2i(int(part[0]),int(part[1]))
    await process_frame
    out=ProjectSettings.globalize_path("res://../tmp/"+OS.get_environment("OUT")+"/")
    DirAccess.make_dir_recursive_absolute(out)
    seed(902)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    var spy=GDScript.new()
    spy.source_code=SPY%g.ui.get_script().resource_path
    if spy.reload()!=OK:quit(1)
    g.ui.free()
    g.ui=spy.new()
    root.add_child(g)
    g.set_process(false)
    await process_frame
    ui=g.ui
    g.switch_port()
    port=g.dock
    port.path=""
    story=port.coral
    port.lang="vi"
    for row in scenes():
        if row[0] not in SCREENS or "only-sail" in OS.get_cmdline_user_args():continue
        row[1].call()
        ui.ledger=[]
        await roll(row[2])
        await shoot(row[0])
    if "sail" in OS.get_cmdline_user_args() or "only-sail" in OS.get_cmdline_user_args():
        for f in FIGHTS:await fight(f[0],f[1],f[2])
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    g.queue_free()
    await process_frame
    quit()

# A real fight steered in slow circles past the nearest foe, the way a thumb would.
func fight(stop,hull,from):
    fresh(stop,stop)
    port.hull=hull
    rank(hull,5 if stop>80 else 3)
    port.kits[hull]=[0,3,10]
    g.home()
    seed(77+stop)
    ui.select_item("short")
    g.r.start=true
    ui.drag_id=5
    ui.anchor=Vector2(360,960)
    ui.moved=true
    for i in int((from+44.)*30.):
        var near=g.enemies.filter(func(e):return e.hp>0)
        near.sort_custom(func(a,b):return a.p.distance_squared_to(g.player.p)<b.p.distance_squared_to(g.player.p))
        if near:
            var way=g.player.p.direction_to(near[0].p)
            g.steer=way.rotated(1.25 if near[0].p.distance_to(g.player.p)<7. else .3)
        g.player.hp=maxf(g.player.hp,g.player.max*.55)
        if g.can_salvo() and i%240==0:g.unleash()
        g.clock+=1./30.
        g.fight(1./30.)
        if g.mode!="play":break
        g.age_effects(1./30.)
        if i%3==0:
            g.visuals(.1)
            ui.queue_redraw()
            await process_frame
        if i>from*30. and i%120==0:await shoot("fight%d-%02d"%[stop+1,int(i/30.-from)])
    ui.reset_touch()
