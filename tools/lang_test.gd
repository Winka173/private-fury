extends SceneTree
# godot --headless --path game -s ../tools/lang_test.gd
# Choosing a language: the device locale, switching at run time, and the save.
const Lang=preload("res://fury/lang.gd")
var checks=0
var failed=0

func ok(value,what):
    checks+=1
    if not value:
        failed+=1
        print("FAIL ",what)

func _initialize():call_deferred("run")

func run():
    for row in [["vi_VN","vi"],["en_US","en"],["es_MX","es"],["es","es"],["pt_BR","pt-BR"],["pt_PT","pt-BR"],["in_ID","id"],["id_ID","id"],["ru_RU","ru"],["th_TH","th"],["ja_JP","ja"],["ko_KR","ko"],["fr_FR","en"],["zh_CN","en"],["","en"]]:
        ok(Lang.from_locale(row[0])==row[1],"locale '%s' gives %s"%[row[0],Lang.from_locale(row[0])])

    var g=load("res://fury/main.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    await process_frame
    var ui=g.ui
    g.switch_port()
    var port=g.dock
    port.path=""
    var seen={}
    for code in Lang.CODES:
        var at=Lang.CODES.find(code)
        ui.set_option("set_language%d"%at)
        ok(g.story_port.lang==code and g.trial_port.lang==code,"switch to "+code)
        var line=ui.loc("Cài đặt")
        seen[line]=true
        ok(code=="vi" or line!="Cài đặt","%s translates the settings heading"%code)
        # What is drawn next is in the new language.
        press(ui,g,"settings")
        ui.ledger=[]
        for i in 3:
            ui.queue_redraw()
            await process_frame
        ok(ui.ledger.any(func(a):return a.text==line),"%s redraws the settings page"%code)
        ok(ui.ledger.any(func(a):return a.text.begins_with(Lang.NAMES[at])),"%s names itself"%code)
        ui.ledger=null
    ok(seen.size()>=8,"the languages differ: %d"%seen.size())

    var path="user://lang_test-%d.cfg"%OS.get_process_id()
    for code in Lang.CODES:
        var a=g.Dock.new()
        a.campaign()
        a.path=path
        a.lang=code
        a.save()
        var b=g.Dock.new()
        b.campaign()
        b.path=path
        # As on the phone, the locale is guessed first and the save replaces it.
        b.lang="ja"
        b.restore()
        ok(b.lang==code,"save and load keeps %s, got %s"%[code,b.lang])
    # A save from before the other languages.
    for old in [false,true]:
        var f=ConfigFile.new()
        f.load(path)
        if f.has_section_key("dock","lang"):f.erase_section_key("dock","lang")
        f.set_value("dock","english",old)
        f.save(path)
        var b=g.Dock.new()
        b.campaign()
        b.path=path
        b.lang="es"
        b.restore()
        ok(b.lang==("en" if old else "vi"),"old save english=%s gives %s"%[old,b.lang])
    DirAccess.remove_absolute(path)

    # English underneath a key the language lacks, Vietnamese under one both lack.
    var words=Lang.Words.new({"Cài đặt":"Ajustes"})
    ok(words.label("Cài đặt")=="Ajustes" and words.label("Âm lượng")=="Volume" and words.label("Xyz ẩn")=="Xyz ẩn","fallback to English then Vietnamese")

    print("LANGTEST checks=%d failed=%d"%[checks,failed])
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    g.queue_free()
    await process_frame
    quit(int(failed>0))

func press(ui,_g,key):
    ui.select_item(key)
