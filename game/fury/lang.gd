extends RefCounted
# The languages of the game. Every string in the code is Vietnamese; english.gd and
# lang/*.gd map it to another language. A new language is one row here and one file.

const CODES=["vi","en","es","pt-BR","id","ru","th","ja","ko"]
# Each name in its own script. Never translated.
const NAMES=["Tiếng Việt","English","Español","Português","Bahasa Indonesia","Русский","ไทย","日本語","한국어"]
const THOUSANDS={"vi":".","en":",","es":",","pt-BR":".","id":".","ru":" ","th":",","ja":",","ko":","}
const ENGLISH=preload("res://fury/english.gd")
const FILES={"es":"es","pt-BR":"pt_br","id":"id","ru":"ru","th":"th","ja":"ja","ko":"ko"}
const FONTS=["res://art/BeVietnamPro.ttf","res://art/BeVietnamPro-SemiBold.ttf","res://art/Lora.ttf","res://art/Bevan.ttf"]
const SCRIPTS=["NotoSans","NotoSansThai","NotoSansJP","NotoSansKR"]

# A translation with English underneath, by the longest-substring rule of english.gd, but
# on whole words: a short key such as "Cam" must not match inside a translated "Campaña".
class Words extends RefCounted:
    var table={}
    var pattern=RegEx.new()
    var memo={}
    func _init(labels):
        table=ENGLISH.LABELS.duplicate()
        table.merge(labels,true)
        var keys=table.keys()
        keys.sort_custom(func(a,b):return a.length()>b.length())
        var any="|".join(keys.filter(func(k):return k.length()<90)).replace(".","\\.").replace("+","\\+")
        # A match may not start or end between two letters.
        var edge="(?!(?<=\\p{L})\\p{L})"
        pattern.compile(edge+"(?:"+any+")"+edge)
    func label(value):
        var s=str(value)
        if table.has(s):return table[s]
        if memo.has(s):return memo[s]
        var pos=0
        var result=""
        for m in pattern.search_all(s):
            result+=s.substr(pos,m.get_start()-pos)+table[m.get_string()]
            pos=m.get_end()
        result+=s.substr(pos)
        if memo.size()>2048:memo.clear()
        memo[s]=result
        return result

# Only the language in use stays loaded.
static var loaded="vi"
static var words:RefCounted=null
static var armed=false
static var unspaced:RegEx=null

static func say(code,value)->String:
    if code=="vi":return str(value)
    if code!=loaded:
        loaded=code
        words=ENGLISH.new() if code=="en" or not FILES.has(code) else Words.new(load("res://fury/lang/%s.gd"%FILES[code]).LABELS)
    return words.label(value)

# The device locale, such as es_MX or pt_BR, to a language of the game.
static func from_locale(locale)->String:
    var two=str(locale).replace("-","_").get_slice("_",0).to_lower()
    if two=="in":two="id"
    if two=="pt":return "pt-BR"
    return two if two in CODES else "en"

# Fallback glyphs behind the four game fonts, for Cyrillic, Thai, Japanese and Korean.
# The subsets are written by tools/lang_fonts.py from the translation files.
static func arm():
    if armed:return
    armed=true
    for path in FONTS:
        var weight="heavy" if path.ends_with("Bevan.ttf") else "text"
        var more:Array[Font]=[]
        for script in SCRIPTS:
            var file="res://art/lang/%s-%s.ttf"%[script,weight]
            if ResourceLoader.exists(file):more.append(load(file))
        load(path).fallbacks=more

# Thai, kana and Han are written without spaces between words.
static func unbroken(s)->bool:
    if unspaced==null:unspaced=RegEx.create_from_string("[\\x{0E00}-\\x{0E7F}\\x{3000}-\\x{30FF}\\x{4E00}-\\x{9FFF}\\x{FF00}-\\x{FF60}]")
    return unspaced.search(s)!=null

# What a line may be broken into, and what goes between the pieces. Spaced scripts split
# at spaces. Thai breaks at spaces and the zero width spaces of its translation; Japanese
# between any two characters, keeping punctuation with its neighbour.
const NO_START="、。，．！？：；）」』】・ー～ぁぃぅぇぉっゃゅょァィゥェォッャュョ々…%!?:;),."
const NO_END="（「『【("
static func pieces(s:String)->Array:
    if not unbroken(s):return [s.split(" ")," "]
    var out=[]
    var piece=""
    for i in s.length():
        var ch=s[i]
        piece+=ch
        if i+1>=s.length():break
        var next=s[i+1]
        var cut=ch==" " or ch=="\u200b"
        if not cut and (japanese(ch) or japanese(next)):
            cut=next!=" " and not NO_START.contains(next) and not NO_END.contains(ch) and not thai(ch) and not thai(next)
        if cut:
            out.append(piece)
            piece=""
    out.append(piece)
    return [out,""]

static func japanese(ch:String)->bool:
    var c=ch.unicode_at(0)
    return (c>=0x3000 and c<=0x30ff) or (c>=0x4e00 and c<=0x9fff) or (c>=0xff00 and c<=0xff60)

static func thai(ch:String)->bool:
    var c=ch.unicode_at(0)
    return c>=0x0e00 and c<=0x0e7f
