extends Control
# Manual port sync. A device's last accepted revision never advances on refresh.
const LOCAL=["quality","density","cap","fullscreen","samples","adaptive","music","sound","volume","hud_size","shake","flashes","cinema","labels","keys"]
const FONT=preload("res://art/BeVietnamPro.ttf")
const TITLE=preload("res://art/Lora.ttf")
const GOLD=Color("e2c18c")
const PALE=Color("efebdc")
const DIM=Color("a6c6c5")
var g
var http=HTTPRequest.new()
var panel=Control.new()
var server
var field
var notice
var cfg=ConfigFile.new()
var path="user://harbor5.cfg"
var action=""
var url=""
var token=""
var revision=0
var me={}
var board=[]
var members=[]
var page=0
var staged={}
var message=""
var peer_rev=0
var backup=""

func _ready():
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter=Control.MOUSE_FILTER_STOP
    if g.test:path=""
    if path and cfg.load(path)==OK:
        url=cfg.get_value("device","url","")
        token=cfg.get_value("device","token","")
        revision=cfg.get_value("device","revision",0)
    http.timeout=10.
    http.max_redirects=0
    http.body_size_limit=3100000
    add_child(http)
    http.request_completed.connect(reply)
    add_child(panel)
    panel.size=Vector2(1000,636)
    resized.connect(place)
    place()
    paint()
    if token:send("status")

func place():
    panel.position=(get_viewport_rect().size-panel.size)*.5

func _draw():
    draw_rect(Rect2(Vector2.ZERO,size),Color("010d15da"))
    draw_texture_rect(preload("res://art/Atlas52.png"),Rect2(panel.position,panel.size),false)
    for x in [34,504]:
        draw_line(panel.position+Vector2(x,104),panel.position+Vector2(x+423,104),Color("ac946778"))

func style(fill,edge):
    var s=StyleBoxFlat.new()
    s.bg_color=Color(fill)
    s.border_color=Color(edge)
    s.set_border_width_all(1)
    s.set_corner_radius_all(4)
    s.content_margin_left=10
    s.content_margin_right=10
    return s

func put(node,x,y,w,h,fs=17,col=PALE):
    panel.add_child(node)
    node.position=Vector2(x,y)
    node.size=Vector2(w,h)
    node.add_theme_font_override("font",TITLE if fs>=27 else FONT)
    node.add_theme_font_size_override("font_size",fs)
    node.add_theme_color_override("font_color",col)
    return node

func label(s,x,y,w,fs=17,color=PALE):
    var l=Label.new()
    l.clip_text=true
    l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    l.text=s
    return put(l,x,y,w,42,fs,color)

func entry(hint,x,y):
    var input=LineEdit.new()
    input.placeholder_text=hint
    input.max_length=180
    input.add_theme_stylebox_override("normal",style("08181f","587278"))
    input.add_theme_stylebox_override("focus",style("0a1a21","dfc18a"))
    return put(input,x,y,418,52)

func button(s,x,y,w,key,bright=false):
    var b=Button.new()
    b.text=s
    b.add_theme_stylebox_override("normal",style("d8b982" if bright else "193640","dcc389" if bright else "486266"))
    b.add_theme_stylebox_override("hover",style("f7d591" if bright else "185364","eed196"))
    b.add_theme_stylebox_override("focus",style("ffffff00","ffda94"))
    for state in ["font_hover_color","font_focus_color","font_pressed_color"]:
        b.add_theme_color_override(state,Color("15262c") if bright else PALE)
    b.add_theme_stylebox_override("pressed",style("d6ad67" if bright else "164455","ba915b"))
    b.pressed.connect(select.bind(key))
    return put(b,x,y,w,49,16,Color("15262c") if bright else PALE)

func paint():
    for node in panel.get_children():
        panel.remove_child(node)
        node.queue_free()
    label("Liên minh hải cảng",37,36,457,32,GOLD)
    button("Về cảng",818,33,144,"close")
    if not token:
        label("Máy chủ riêng",39,126,420,20)
        server=entry("https://…",39,177)
        server.text=url
        field=entry("Tên mới hoặc mã ghép máy",39,245)
        button("Tạo hồ sơ",39,320,201,"register",true)
        button("Ghép máy",254,320,203,"link")
        label("Chơi ngoại tuyến vẫn giữ nguyên tiến độ.",39,404,433,16,DIM)
        label("Chỉ kết nối máy chủ bạn tin cậy.",39,444,428,16,DIM)
        label("Trên thiết bị đầu tiên",505,125,447,21,GOLD)
        var lines=["Nhập địa chỉ máy chủ và tên thuyền trưởng.","Tạo hồ sơ rồi chọn Đưa lên để lưu tiến độ.","Tên, bang và thành tích sẽ hiện trên bảng hạng.","","Trên thiết bị khác","Lấy mã từ máy đầu. Nhập cùng địa chỉ máy chủ","và mã trong 5 phút, chọn Ghép máy rồi Tải về."]
        for i in lines.size():label(lines[i],505,181+46*i,466,17,GOLD if i==4 else PALE)
    else:
        label(me.get("name","Thuyền trưởng")+"   ·   "+(me.get("guild","") if me.get("guild","") else "Chưa vào bang"),38,116,420,19,GOLD)
        label("Máy này   %d/80    ·    Máy chủ   %d/80"%[g.d.clear,me.get("cleared",0)],38,156,420,17)
        if staged:
            label("Thay tiến độ máy này bằng bản đã tải?",38,219,430,18,GOLD)
            label("%d/80  ·  %d vàng  ·  %d KC"%[staged.clear,staged.gold,staged.gem],38,265,430,17)
            button("Xác nhận thay",38,330,202,"accept",true)
            button("Hủy",254,330,200,"cancel")
        else:
            button("Đưa lên",38,213,200,"upload",true)
            button("Tải về",254,213,200,"download")
            button("Lấy mã ghép máy",38,279,200,"pair")
            button("Ngắt máy khác",254,279,200,"revoke")
            if me.get("guild",""):
                button("Rời bang",38,354,416,"leave")
            else:
                field=entry("Tên bang",38,354)
                button("Lập bang",38,420,200,"create")
                button("Gia nhập",254,420,200,"join")
            button("Làm mới",38,494,200,"status")
            button("Quên liên kết",254,494,200,"forget")
        button("Xếp hạng",504,124,214,"board",page==0)
        button("Thành viên",732,124,220,"members",page==1)
        label("TOP 10     /     THUYỀN TRƯỞNG",505,185,315,13,GOLD)
        label("ẢI      VÔ TẬN",832,185,125,13,GOLD)
        var rows=board if page==0 else members
        if not rows:label("Chưa có thành tích." if page==0 else "Chưa có thành viên.",505,257,440,17,DIM)
        for j in mini(10,rows.size()):
            var item=rows[j]
            var y=221+j*32
            label("%02d"%[j+1],505,y,37,15,GOLD)
            label(str(item[0])+("  ·  "+str(item[3]) if item.size()>3 and item[3] else ""),544,y,273,16)
            label("%d      %s"%[item[1],g.ui.time_label(int(item[2]))],830,y,134,15,DIM)
    notice=label(message,38,565,922,16,GOLD)
    queue_redraw()

func store():
    if not path:return
    cfg.set_value("device","url",url)
    cfg.set_value("device","token",token)
    cfg.set_value("device","revision",revision)
    if cfg.save(path)!=OK:message="Không thể ghi liên kết lên thiết bị."

func select(id):
    if id=="close":
        close()
        return
    if action:return
    match id:
        "board","members":
            page=int(id=="members")
            paint()
        "cancel":
            staged={}
            message=""
            paint()
        "accept":accept_cloud()
        "forget":
            if message!="Bấm Quên liên kết lần nữa để xóa khóa trên máy này.":
                message="Bấm Quên liên kết lần nữa để xóa khóa trên máy này."
                notice.text=message
                return
            token=""
            revision=0
            me={}
            board=[]
            members=[]
            message=""
            store()
            paint()
        _:send(id)

func send(id):
    if action or g.mode!="home":return
    var body={}
    var headers=PackedStringArray(["Content-Type: application/json"])
    if id in ["register","link"]:
        url=server.text.strip_edges().trim_suffix("/")
        var local=url=="http://127.0.0.1" or url.begins_with("http://127.0.0.1:")
        if not (url.begins_with("https://") or local) or "@" in url or "?" in url or "#" in url or "\\" in url:
            notice.text="Cần HTTPS hoặc địa chỉ thử http://127.0.0.1:8765."
            return
        body["name" if id=="register" else "code"]=field.text.strip_edges()
    else:
        headers.append("Authorization: Bearer "+token)
        if id in ["join","create"]:body.name=field.text.strip_edges()
        if id=="upload":
            if int(me.get("revision",0))!=revision:
                notice.text="Máy khác đã lưu. Hãy tải về trước."
                return
            var payload=g.d.duplicate(true)
            for key in LOCAL:payload.erase(key)
            if not valid(payload):
                notice.text="Bản lưu hiện tại không tương thích. Chưa đưa lên máy chủ."
                return
            body={"revision":revision,"record":int(g.d.record),"cleared":int(g.d.clear),"data":Marshalls.variant_to_base64(payload,false)}
    action=id
    message="Đang kết nối…"
    notice.text=message
    if http.request(url+"/v1/"+id,headers,HTTPClient.METHOD_POST,JSON.stringify(body))!=OK:
        action=""
        notice.text="Không thể kết nối máy chủ."

func valid(data):
    if not data is Dictionary:return false
    var original=g.Book.new().d
    for key in original:
        if key in LOCAL:continue
        if not data.has(key) or typeof(data[key])!=typeof(original[key]):return false
    for k in data:
        if not original.has(k) or k in LOCAL:return false
    if data.rank.size()!=9 or data.build.size()!=10 or data.wear.size()!=6:return false
    if data.clear<0 or data.clear>80 or data.hull<0 or data.hull>8 or data.estate<0 or data.estate>3:return false
    if data.flag<0 or data.flag>=g.FLAGS.size() or data.dye<0 or data.dye>=g.DYES.size():return false
    for value in data.rank+data.build:
        if not value is int or value<0 or value>5:return false
    if data.relic< -1 or data.relic>=8 or data.decor.size()>80 or data.xp<0:return false
    for i in data.plots:
        if not i is int or i<0 or i>=10 or not data.plots[i] is Vector2 or not data.plots[i].is_finite():return false
    for item in data.decor:
        if not item is Dictionary or not item.has_all(["ward","id","p"]):return false
        if not item.p is Vector2 or not item.p.is_finite() or not item.id is int or item.id<0 or item.id>=g.DECOR.size():return false
        if not item.ward is int or item.ward<0 or item.ward>=g.Book.OUTPOST.size():return false
    for i in data.crew:
        if not i is int or i<0 or i>=g.Book.CREW.size() or not data.crew[i] is int or data.crew[i]<0 or data.crew[i]>5:return false
    for i in data.team:
        if not i is int or i<0 or i>=24 or not data.crew.has(i):return false
    for item in data.bag:
        if not item is Dictionary or not item.has_all(["slot","tier","set","sub","locked","id","lvl"]):return false
        if not item.slot is int or item.slot<0 or item.slot>5 or not item.tier is int or item.tier<0 or item.tier>5:return false
        if not item.sub is Array or not item["set"] is int or item["set"]<0 or item["set"]>=6:return false
        for idx in item.sub:
            if not idx is int or idx<0 or idx>=6:return false
        if not item.id is int or not item.lvl is int or not item.locked is bool:return false
    return data.gold>=0 and data.gem>=0 and data.team.size()<=5

func compatible(resp,op):
    if not resp.me.has_all(["name","guild","revision","cleared"]):return false
    if not resp.me.name is String or not resp.me.guild is String:return false
    if not resp.me.revision is float or not resp.me.cleared is float:return false
    if op in ["link","register"] and not resp.get("token") is String:return false
    if op=="pair" and not resp.get("code") is String:return false
    if op=="download" and not resp.get("data") is String:return false
    for key in ["board","members"]:
        if not resp.get(key) is Array or resp[key].size()>10:return false
        for item in resp[key]:
            if not item is Array or item.size()<3:return false
            if not item[0] is String or not item[1] is float or not item[2] is float:return false
    return true

func reply(result,status,_headers,raw):
    var op=action
    action=""
    if not op:return
    var resp=JSON.parse_string(raw.get_string_from_utf8()) if raw.size() else null
    if result!=HTTPRequest.RESULT_SUCCESS or not resp is Dictionary:
        notice.text="Chưa kết nối được. Tiến độ trên máy vẫn giữ nguyên."
        return
    if status!=200 or not resp.get("me") is Dictionary:
        notice.text=str(resp.get("error","Máy chủ không phản hồi đúng."))
        return
    if not compatible(resp,op):
        notice.text="Máy chủ không tương thích. Chưa cập nhật dữ liệu."
        return
    me=resp.me
    board=resp.get("board",[])
    members=resp.get("members",[])
    message="Đã cập nhật    ·    Bản lưu trên máy chủ #%d"%me.revision
    if op in ["link","register"]:
        token=resp.token
        revision=0
        store()
    elif op=="pair":message="Mã dùng một lần    "+str(resp.code)+"    ·    Hết hạn sau 5 phút. Chỉ nhập trên máy của bạn."
    elif op=="upload":
        revision=int(me.revision)
        message="Đã lưu lên máy chủ    ·    Bản #%d"%revision
        store()
    elif op=="download":
        var data=Marshalls.base64_to_variant(resp.get("data",""),false)
        if not valid(data):
            notice.text="Bản lưu không tương thích. Giữ nguyên tiến độ trên máy."
            return
        staged=data
        peer_rev=int(me.revision)
        message="Game sẽ sao lưu tiến độ cũ trước khi thay."
    elif op in ["join","create"]:page=1
    elif op=="revoke":message="Đã ngắt các máy khác và hủy mã ghép máy."
    paint()

func accept_cloud():
    if not staged or g.mode!="home":return
    if g.book.path:
        backup=g.book.path+".before-sync"
        var file=FileAccess.open(backup,FileAccess.WRITE)
        if not file:
            notice.text="Không thể sao lưu. Tiến độ chưa thay đổi."
            return
        file.store_var({"data":g.d,"run":{}})
        file.close()
        if g.book.snapshot(backup).get("data")!=g.d:
            notice.text="Lỗi sao lưu. Tiến độ chưa thay đổi."
            return
    var old=g.d.duplicate(true)
    g.d.merge(staged,true)
    g.home()
    if g.book.path and g.book.snapshot(g.book.path).get("data")!=g.d:
        g.d.merge(old,true)
        g.home()
        notice.text="Ghi thất bại. Đã trả lại tiến độ cũ."
        return
    revision=peer_rev
    staged={}
    message="Đã nhận tiến độ. Giữ nguyên thiết lập riêng trên máy này."
    store()
    paint()

func close():
    action=""
    http.cancel_request()
    g.network=null
    g.ui.set_process_input(true)
    g.ui.release()
    queue_free()

func _input(event):
    if event is InputEventScreenTouch and event.index==0:
        var ev=InputEventMouseButton.new()
        ev.button_index=MOUSE_BUTTON_LEFT
        ev.pressed=event.pressed
        ev.position=event.position
        ev.global_position=event.position
        get_viewport().set_input_as_handled()
        get_viewport().push_input(ev,true)

func _unhandled_input(event):
    if (event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE) or (event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_B):
        get_viewport().set_input_as_handled()
        close()
