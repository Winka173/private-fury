extends Node2D

const WORLD="res://fury/main.tscn"
const Lang=preload("res://fury/lang.gd")
const TITLE=preload("res://art/Bevan.ttf")
const BODY=preload("res://art/BeVietnamPro-SemiBold.ttf")
var failed=false
var picture

func _ready():
    # Present a small title scene before loading ship meshes and sea materials.
    await get_tree().process_frame
    await get_tree().process_frame
    var scene=load(WORLD)
    if scene and get_tree().change_scene_to_packed(scene)==OK:return
    failed=true
    queue_redraw()

func wave(size,y,height,phase,col):
    var pts=PackedVector2Array([Vector2(0,size.y)])
    for i in 41:
        var x=size.x*i/40.
        pts.append(Vector2(x,y+height*(.62*sin(x*.0125+phase)+.38*sin(x*.027-phase*1.4))))
    pts.append(Vector2(size.x,size.y))
    draw_colored_polygon(pts,col)
    draw_polyline(pts.slice(1,42),Color(col.lightened(.3),.7),2.5,true)

func shape(at,s,list,col):
    var pts=PackedVector2Array()
    for i in range(0,list.size(),2):pts.append(at+Vector2(list[i],list[i+1])*s)
    draw_colored_polygon(pts,col)
    pts.append(pts[0])
    draw_polyline(pts,col,1.5,true)

func _draw():
    # Dawn over open water. Drawn at once, before any mesh or shader is loaded.
    var size=get_viewport_rect().size
    var c=size*.5
    var line_y=size.y*.63
    var words=["Không tải được cảng","The port could not be loaded"] if failed else ["Đang chuẩn bị ra khơi…","Getting ready to sail…"]
    var file=ConfigFile.new()
    var lang=Lang.from_locale(OS.get_locale())
    if file.load("user://fury-coral-v1.cfg")==OK:lang=file.get_value("dock","lang","en" if file.get_value("dock","english",false)==true else "vi")
    Lang.arm()
    # A line the dictionaries lack shows in English rather than Vietnamese.
    var line=Lang.say(lang,words[0])
    if lang!="vi" and line==words[0]:line=words[1]
    if ResourceLoader.exists("res://art/paint/title.png"):
        picture=load("res://art/paint/title.png")
        var full=picture.get_size()
        var k=maxf(size.x/full.x,size.y/full.y)
        draw_texture_rect_region(picture,Rect2(Vector2.ZERO,size),Rect2((full-size/k)*.5,size/k))
        veil(0.,size.y*.30,size.x,Color(.05,.02,.12,.66),Color(.05,.02,.12,0.))
        veil(size.y*.84,size.y,size.x,Color(.0,.08,.12,0.),Color(.0,.08,.12,.80))
        name_plate(size,line)
        return
    var top=Color("123a52")
    var mid=Color("4f8a94")
    var low=Color("f2b26a")
    draw_polygon(PackedVector2Array([Vector2.ZERO,Vector2(size.x,0),Vector2(size.x,line_y*.6),Vector2(0,line_y*.6)]),PackedColorArray([top,top,mid,mid]))
    draw_polygon(PackedVector2Array([Vector2(0,line_y*.6),Vector2(size.x,line_y*.6),Vector2(size.x,line_y+30),Vector2(0,line_y+30)]),PackedColorArray([mid,mid,low,low]))
    var sun=Vector2(c.x,line_y-90)
    for k in 7:draw_circle(sun,118+k*34,Color(1.,.86,.55,.075),true,-1,true)
    draw_circle(sun,112,Color("ffe9b4"),true,-1,true)
    wave(size,line_y-6,16.,1.,Color("3d7f86"))
    var ink=Color("0b2733")
    var at=Vector2(c.x,line_y+8)
    shape(at,1.5,[-92,-26,-66,18,58,18,96,-30,60,-14,-60,-14],ink)
    for m in [[-34,128],[22,150]]:draw_line(at+Vector2(m[0],-12)*1.5,at+Vector2(m[0],-m[1])*1.5,ink,5.,true)
    shape(at,1.5,[-62,-32,-54,-74,-14,-74,-6,-32],ink)
    shape(at,1.5,[-54,-80,-48,-112,-20,-112,-14,-80],ink)
    shape(at,1.5,[-6,-34,2,-84,42,-84,50,-34],ink)
    shape(at,1.5,[2,-90,8,-130,36,-130,42,-90],ink)
    shape(at,1.5,[56,-34,28,-118,92,-32],ink)
    shape(at,1.5,[22,-150,50,-143,22,-136],Color("c8452f"))
    wave(size,line_y+30,20.,3.2,Color("1c5a66"))
    wave(size,line_y+96,20.,5.1,Color("10404d"))
    wave(size,line_y+176,18.,.4,Color("092c38"))
    name_plate(size,line)

func veil(a,b,wide,top,low):
    draw_polygon(PackedVector2Array([Vector2(0,a),Vector2(wide,a),Vector2(wide,b),Vector2(0,b)]),PackedColorArray([top,top,low,low]))

func name_plate(size,line):
    var ink=Color("0b2733")
    var sz=mini(88,int(size.x*.112))
    var y=size.y*.115
    draw_string_outline(TITLE,Vector2(0,y+6),"PIRATE FURY",HORIZONTAL_ALIGNMENT_CENTER,size.x,sz,18,Color("1a0a12"))
    draw_string(TITLE,Vector2(0,y+4),"PIRATE FURY",HORIZONTAL_ALIGNMENT_CENTER,size.x,sz,Color("b06a1e"))
    draw_string(TITLE,Vector2(0,y),"PIRATE FURY",HORIZONTAL_ALIGNMENT_CENTER,size.x,sz,Color("ffe9bd"))
    draw_string_outline(BODY,Vector2(0,y+54),"S H I P   B A T T L E",HORIZONTAL_ALIGNMENT_CENTER,size.x,26,8,ink)
    draw_string(BODY,Vector2(0,y+54),"S H I P   B A T T L E",HORIZONTAL_ALIGNMENT_CENTER,size.x,26,Color("ffdf9e"))
    draw_string_outline(BODY,Vector2(0,size.y-90),line,HORIZONTAL_ALIGNMENT_CENTER,size.x,26,8,ink)
    draw_string(BODY,Vector2(0,size.y-90),line,HORIZONTAL_ALIGNMENT_CENTER,size.x,26,Color("eaf6f2"))
