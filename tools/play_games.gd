extends SceneTree
# Writes what Play Console needs to create the achievements and leaderboards, straight from the game's own tables:
# OUT/play_games.json, and a 512 px picture for each in OUT/icons. Run with --resolution 512x512, OUT=folder.
const Goals=preload("res://fury/goals.gd")
const BOARDS=[
    {"id":"daily","vi":"Thử thách ngày","en":"Daily Challenge","art":"ic_daily","note":"score of one Daily Challenge voyage; 10000 and more means it was won"},
    {"id":"deep","vi":"Biển Vô Tận","en":"Endless Sea","art":"ic_deep","note":"floors cleared in one voyage"}]

class Painter extends "res://fury/annals.gd":
    var art=""
    func _process(_dt):pass
    func _input(_event):pass
    func _draw():
        bounds=Vector2(512,512)
        draw_rect(Rect2(0,0,512,512),Color("0c3b4a"))
        draw_texture_rect(tex("glow"),Rect2(-120,-120,752,752),false,Color(1.,.8,.4,.30))
        medallion(Vector2(256,256),236,art,3)

func _initialize():call_deferred("run")

func number(n,english):
    var s=str(n)
    for i in range(s.length()-3,0,-3):s=s.insert(i,"," if english else ".")
    return s

func words(d,english,port):
    var n=d[5].back()
    var line=port.label(d[3]) if english else d[3]
    return line%("V" if d[4]=="tier" else number(n,english)) if "%s" in line else line

func run():
    var out=OS.get_environment("OUT")
    DirAccess.make_dir_recursive_absolute(out+"/icons")
    var g=load("res://fury/main.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    await process_frame
    var english=preload("res://fury/english.gd").new()
    g.ui.hide()
    var pen=Painter.new()
    pen.g=g
    var layer=CanvasLayer.new()
    layer.layer=100
    root.add_child(layer)
    layer.add_child(pen)
    root.content_scale_size=Vector2i(512,512)
    root.size=Vector2i(512,512)
    var book={"about":"Made by tools/play_games.gd from game/fury/goals.gd. Put each new Play Games id in game/fury/league.gd.","default_language":"en-US","achievements":[],"leaderboards":[]}
    var points=0
    for d in Goals.DEEDS:
        # No points means it stays in the game.
        if d[7]==0:continue
        var n=g.league.steps(d)
        points+=d[7]
        book.achievements.append({"id":d[0],"name":{"vi":d[2],"en-US":english.label(d[2])},"description":{"vi":words(d,false,english),"en-US":words(d,true,english)},
            "type":"incremental" if n>1 else "standard","steps":n if n>1 else null,"game_units_per_step":g.league.shrink(d),"initial_state":"revealed","points":d[7],"order":book.achievements.size()+1,"icon":"icons/%s.png"%d[0]})
        await shoot(pen,d[1],out+"/icons/%s.png"%d[0])
    for b in BOARDS:
        book.leaderboards.append({"id":b.id,"name":{"vi":b.vi,"en-US":b.en},"score_format":"numeric","decimal_places":0,"sort_order":"larger is better","lower_limit":0,"upper_limit":19999 if b.id=="daily" else 1000,
            "tamper_protection":true,"order":book.leaderboards.size()+1,"what":b.note,"icon":"icons/board_%s.png"%b.id})
        await shoot(pen,b.art,out+"/icons/board_%s.png"%b.id)
    book.total_points=points
    var f=FileAccess.open(out+"/play_games.json",FileAccess.WRITE)
    f.store_string(JSON.stringify(book,"  ",false)+"\n")
    f.close()
    print("PLAY achievements=%d points=%d leaderboards=%d"%[book.achievements.size(),points,book.leaderboards.size()])
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    quit()

func shoot(pen,art,file):
    pen.art=art
    pen.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    var pic=root.get_texture().get_image()
    pic.convert(Image.FORMAT_RGB8)
    if pic.get_size()!=Vector2i(512,512):pic.resize(512,512,Image.INTERPOLATE_LANCZOS)
    pic.save_png(file)
