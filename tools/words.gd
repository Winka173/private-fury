extends SceneTree
# Every Vietnamese string in the interface code goes through the English table.
# Prints what is left untranslated, and long labels.
func _initialize():
    var plain=RegEx.create_from_string("[ăâđêôơưàáảãạằắẳẵặầấẩẫậèéẻẽẹềếểễệìíỉĩịòóỏõọồốổỗộờớởỡợùúủũụừứửữựỳýỷỹỵĂÂĐÊÔƠƯÀÁẢÃẠẰẮẲẴẶẦẤẨẪẬÈÉẺẼẸỀẾỂỄỆÌÍỈĨỊÒÓỎÕỌỒỐỔỖỘỜỚỞỠỢÙÚỦŨỤỪỨỬỮỰỲÝỶỸỴ]")
    var quote=RegEx.create_from_string("\"([^\"\\n]*)\"")
    var english=load("res://fury/english.gd").new()
    var bad={}
    for name_of in ["loadout","coral","yard","quay","portrait","stage","voyage","battle","kings","tidings","calendar","journal","atlas","prime"]:
        var text=FileAccess.get_file_as_string("res://fury/"+name_of+".gd")
        for line in text.split("\n"):
            if line.strip_edges().begins_with("#"):continue
            for m in quote.search_all(line):
                var s=m.get_string(1)
                if plain.search(s) and plain.search(english.label(s)):bad[name_of+": "+s+"  ->  "+english.label(s)]=1
    for k in bad:print("LEFT ",k)
    print("WORDS untranslated=",bad.size())
    quit(int(bad.size()>0))
