extends "res://../tools/ui_tour.gd"
# Frame strips of every full-screen moment, at a true 30 frames a second.
# OUT=folder godot --path game -s ../tools/moments.gd -- [only=gun,ship] [step=5]
var step_by=5
func strip(name_of,keys,frames):
    if only and not only.has(name_of):return
    var pics=[]
    for key in keys.slice(0,-1):
        ui.select_item(key)
        await roll(24)
    ui.select_item(keys[-1])
    for i in frames:
        g.clock+=1./30.
        g.age_effects(1./30.)
        g.visuals(1./30.)
        ui.queue_redraw()
        await process_frame
        if i%step_by==0:
            await RenderingServer.frame_post_draw
            var pic=root.get_texture().get_image()
            pic.convert(Image.FORMAT_RGB8)
            pic.resize(300,int(300.*pic.get_height()/pic.get_width()),Image.INTERPOLATE_LANCZOS)
            pics.append(pic)
    var h=pics[0].get_height()
    var sheet=Image.create(300*8,h*ceili(pics.size()/8.),false,Image.FORMAT_RGB8)
    for i in pics.size():sheet.blit_rect(pics[i],Rect2i(0,0,300,h),Vector2i(i%8*300,int(i/8)*h))
    sheet.save_jpg(out+name_of+".jpg",.88)
    print("MOMENT ",name_of," frames=",frames)
    if ui.stage.busy():ui.stage.close()

func run():
    var args=OS.get_cmdline_user_args()
    for a in args:
        if a.begins_with("only="):only=Array(a.trim_prefix("only=").split(","))
        if a.begins_with("step="):step_by=a.trim_prefix("step=").to_int()
    root.borderless=true
    root.size=Vector2i(720,1280)
    await process_frame
    out=ProjectSettings.globalize_path("res://../tmp/"+(OS.get_environment("OUT") if OS.get_environment("OUT") else "moments")+"/")
    DirAccess.make_dir_recursive_absolute(out)
    seed(902)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    g.set_meta("show",true)
    root.add_child(g)
    g.set_process(false)
    await process_frame
    ui=g.ui
    g.switch_port()
    port=g.dock
    port.path=""
    story=port.coral
    for row in [["gun",46,["slot0","shop_rank"],132],["ship",66,["shop_fleet","shop_upgrade"],168],["gold",46,["shop_depot","shop_gold"],72],
        ["plans",46,["shop_depot","shop_ware2","shop_print1"],80],["sail",46,["shop_wear0","shop_try3","shop_hoist","shop_hoist"],72],
        ["fit",46,["shop_outfit","slot0","shop_gun2","shop_mount"],80],["unique",46,["shop_outfit","slot2","shop_unique7","equip7"],80],["tool",80,["shop_outfit","shop_pick1","shop_option1"],48]]:
        fresh(row[1])
        await strip(row[0],row[2],row[3])
    for row in [["new-hull",47],["new-gun",20],["new-sea",19]]:
        if only and not only.has(row[0]):continue
        end_run(true,"story",row[1])
        await strip(row[0],["continue"],80)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    g.queue_free()
    await process_frame
    quit()
