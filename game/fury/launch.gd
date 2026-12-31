extends Node2D

const WORLD="res://fury/main.tscn"
const TITLE=preload("res://art/Bevan.ttf")
const BODY=preload("res://art/BeVietnamPro-SemiBold.ttf")
const GOLD=Color("efc278")
var failed=false

func _ready():
    # Present a small title scene before loading ship meshes and sea materials.
    await get_tree().process_frame
    await get_tree().process_frame
    var scene=load(WORLD)
    if scene and get_tree().change_scene_to_packed(scene)==OK:return
    failed=true
    queue_redraw()

func _draw():
    var size=get_viewport_rect().size
    var c=size*.5
    draw_rect(Rect2(Vector2.ZERO,size),Color("061e2c"))
    var center=c-Vector2(0,136)
    draw_arc(center,72,0,TAU,90,GOLD,2.,true)
    for j in 8:
        var ray=Vector2.from_angle(TAU*j/8.)
        var tip=center+ray*(96 if j%2==0 else 53)
        for side in [-1,1]:
            draw_colored_polygon(PackedVector2Array([center,tip,center+ray.rotated(.39*side)*24]),GOLD if side==1 else Color("976732"))
    draw_string(TITLE,c+Vector2(-320,39),"PIRATE FURY",HORIZONTAL_ALIGNMENT_CENTER,640,64,Color("fff4de"))
    draw_string(BODY,c+Vector2(-320,94),"S H I P   B A T T L E",HORIZONTAL_ALIGNMENT_CENTER,640,26,GOLD)
    draw_string(BODY,c+Vector2(-320,216),"Không tải được cảng" if failed else "Đang chuẩn bị ra khơi…",HORIZONTAL_ALIGNMENT_CENTER,640,24,Color("aaccca"))

