extends "res://fury/portrait.gd"
# The look of the interface: fittings of a ship. Planks, brass, rope, sailcloth, parchment and wax.
# Every piece lies on one painted sheet, art/skin.png. tools/skin.py cuts it and writes skin_data.gd.
# A piece keeps its proportions: its ends scale with its height, only the calm middle stretches.
const SKIN=preload("res://art/skin.png")
const PART=preload("res://fury/skin_data.gd").PART
# Ink on parchment, and its red and green.
const QUILL_SOFT=Color("6b4520")
const QUILL_RED=Color("a3200f")
# Small print on wood.
const NOTE=Color("d6c8ab")

# --- drawing a piece -------------------------------------------------------------
# A round or single piece, centred, by its width.
func stamp(name_of,p,wide,col=Color.WHITE):
    var from=PART[name_of][0]
    var size=Vector2(wide,wide*from.size.y/from.size.x)
    draw_texture_rect_region(SKIN,Rect2(p-size*.5,size),from,col)

# A long piece: two ends and a middle.
# A short plank has no room for its brass straps.
const SHORT={"gold":"gold_s","green":"green_s","tar":"tar_s"}
func strip_of(name_of,rect,col=Color.WHITE):strip_on(self,name_of,rect,col)
func strip_on(node,name_of,rect,col=Color.WHITE):
    if SHORT.has(name_of) and rect.size.x<rect.size.y*5.:name_of=SHORT[name_of]
    var q=PART[name_of]
    var from=q[0]
    var k=rect.size.y/from.size.y
    var a=minf(q[1]*k,rect.size.x*.5)
    var b=minf(q[2]*k,rect.size.x*.5)
    var at=rect.position
    node.draw_texture_rect_region(SKIN,Rect2(at,Vector2(a,rect.size.y)),Rect2(from.position,Vector2(q[1],from.size.y)),col)
    node.draw_texture_rect_region(SKIN,Rect2(at+Vector2(a,0),Vector2(rect.size.x-a-b,rect.size.y)),Rect2(from.position+Vector2(q[1],0),Vector2(from.size.x-q[1]-q[2],from.size.y)),col)
    node.draw_texture_rect_region(SKIN,Rect2(at+Vector2(rect.size.x-b,0),Vector2(b,rect.size.y)),Rect2(from.position+Vector2(from.size.x-q[2],0),Vector2(q[2],from.size.y)),col)

# A tile: four corners of one size, edges and a middle that stretch.
func tile_of(name_of,rect,col=Color.WHITE,edge=18.):
    var q=PART[name_of]
    var from=q[0]
    var c0=float(q[1])
    edge=minf(edge,minf(rect.size.x,rect.size.y)*.5)
    for j in 3:
        var y=rect.position.y if j==0 else (rect.position.y+edge if j==1 else rect.end.y-edge)
        var h=edge if j!=1 else rect.size.y-edge*2.
        var v=from.position.y if j==0 else (from.position.y+c0 if j==1 else from.end.y-c0)
        var vh=c0 if j!=1 else from.size.y-c0*2.
        draw_texture_rect_region(SKIN,Rect2(rect.position.x,y,edge,h),Rect2(from.position.x,v,c0,vh),col)
        draw_texture_rect_region(SKIN,Rect2(rect.position.x+edge,y,rect.size.x-edge*2.,h),Rect2(from.position.x+c0,v,from.size.x-c0*2.,vh),col)
        draw_texture_rect_region(SKIN,Rect2(rect.end.x-edge,y,edge,h),Rect2(from.end.x-c0,v,c0,vh),col)

# --- shared pieces -----------------------------------------------------------------
# A hatch for a row, a card or a slot. Lit: the chosen one. Strong: 0 is barely there, 1 is solid.
func board(rect,strong=.5,lit=false,col=Color.WHITE):
    if lit:tile_of("hatch_lit",rect,col)
    else:tile_of("hatch",rect,Color(col,col.a*clampf(strong,0.,1.)))

# The chosen tab: a slip of parchment. Words on it are in QUILL.
func slip(rect):
    if rect.size.x>rect.size.y*1.9:strip_of("chart",rect)
    else:tile_of("chart",rect,Color.WHITE,15.)
# Under a tab's word: as wide as its place, or as the word when that is longer.
func slip_for(box,word):
    var wide=maxf(box.size.x,serif.get_string_size(loc(word),HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+30.)
    slip(Rect2(box.get_center().x-wide*.5,box.position.y,wide,box.size.y))
func tab_ink(on):return QUILL if on else Color("d8ccb2")

# Words that hang over the sea or a picture: dark sailcloth with cut ends.
func cloth(rect,show=1.):strip_of("ribbon",rect.grow_individual(16,0,16,0),Color(.80,.83,.88,show))

# A rope across the page that thins out at both ends, instead of a box around each row.
func cord_line(a,b,y,tall=9.,col=Color.WHITE):
    var from=PART["rope"][0]
    var step=tall*from.size.x/from.size.y
    var n=maxi(1,roundi((b-a)/step))
    step=(b-a)/n
    for i in n:
        var u=absf((i+.5)/n*2.-1.)
        draw_texture_rect_region(SKIN,Rect2(a+step*i,y-tall*.5,step+.5,tall),from,Color(col,col.a*(1.-u*u*u*u)))

# Thin progress: a groove in the wood, its filling, and two brass nails.
func groove(rect,share,col):
    var h=rect.size.y
    var m=rect.get_center().y
    draw_line(Vector2(rect.position.x,m),Vector2(rect.end.x,m),Color(.02,.015,.01,.85),h+5.,false)
    if share>0.:
        var x=rect.position.x+maxf(3.,rect.size.x*minf(1.,share))
        draw_line(Vector2(rect.position.x,m),Vector2(x,m),col,h,false)
        draw_line(Vector2(rect.position.x,m-h*.26),Vector2(x,m-h*.26),Color(1,1,1,.30),maxf(1.,h*.24),false)
    for x in [rect.position.x,rect.end.x]:stamp("nail",Vector2(x,m),h+11.)

# A full gauge: a wooden trough with brass ends.
func gauge(rect,share,col,old=-1.):gauge_on(self,rect,share,col,old)
func gauge_on(node,rect,share,col,old=-1.,show=1.):
    strip_on(node,"gauge",rect,Color(1,1,1,show))
    if show<.99:col=Color(col,show)
    var q=PART["gauge"]
    var k=rect.size.y/q[0].size.y
    var box=Rect2(rect.position+Vector2(q[1],q[3])*k,rect.size-Vector2(q[1]+q[2],q[3]+q[4])*k)
    if old>share+.004:node.draw_rect(Rect2(box.position,Vector2(box.size.x*clampf(old,0.,1.),box.size.y)),Color("fff0cf"))
    if share<=0.:return
    var body=Rect2(box.position,Vector2(maxf(2.,box.size.x*minf(1.,share)),box.size.y))
    node.draw_rect(body,col)
    node.draw_rect(Rect2(body.position,Vector2(body.size.x,body.size.y*.30)),Color(1,1,1,.30*show))
    node.draw_rect(Rect2(body.position+Vector2(0,body.size.y*.74),Vector2(body.size.x,body.size.y*.26)),Color(0,0,0,.20*show))
    if share<1.:node.draw_rect(Rect2(body.end.x-2.,box.position.y,2.,box.size.y),Color(1,1,1,.75*show))

# Below the rail: dark deck planks. The same planks wherever a part of it is drawn again.
var deck_top=0.
func deck(y):
    deck_top=y-22.
    deck_part(Rect2(0,deck_top,bounds.x,bounds.y-deck_top+80.))
    draw_rect(Rect2(0,deck_top+10.,bounds.x,8.),Color(0,0,0,.35))
    rail(y-22.)
func deck_part(rect):
    var wood=painting("wood_dark")
    var full=wood.get_size()
    var k=maxf(bounds.x/full.x,(bounds.y-deck_top+80.)/full.y)
    draw_texture_rect_region(wood,rect,Rect2((rect.position-Vector2(0,deck_top))/k,rect.size/k),DECK)
# The same deck on another canvas, for the moments of stage.gd.
func deck_on(node,top,size,show):
    var wood=painting("wood_dark")
    var full=wood.get_size()
    var box=Rect2(-40,top,size.x+80,size.y-top+40)
    var k=maxf(box.size.x/full.x,box.size.y/full.y)
    node.draw_texture_rect_region(wood,box,Rect2(Vector2.ZERO,box.size/k),Color(DECK,show))
    node.draw_texture_rect_region(SKIN,Rect2(-40,top-12.,size.x+80,24.),PART["rail"][0],Color(1,1,1,show))
const DECK=Color(.50,.66,.80)
const DECK_INK=Color(.112,.080,.063)
func rail(y):
    var from=PART["rail"][0]
    draw_texture_rect_region(SKIN,Rect2(-4,y-12.,bounds.x+8,24.),from)

# A light that runs over brass now and then. Only on the one key that matters.
func glint(rect):
    if calm():return
    var u=fposmod(g.clock,3.4)/.55
    if u>1.:return
    var x=rect.position.x+rect.size.x*(-.05+1.05*u)
    var w=minf(46.,rect.size.x*.12)
    var a=rect.position.x+12.
    var b=rect.end.x-12.
    var top=rect.position.y+6.
    var low=rect.end.y-13.
    var tone=Color(1,1,.9,.30*sin(PI*u))
    draw_primitive(PackedVector2Array([Vector2(clampf(x+14.,a,b),top),Vector2(clampf(x+w+14.,a,b),top),Vector2(clampf(x+w,a,b),low),Vector2(clampf(x,a,b),low)]),PackedColorArray([tone,tone,tone,tone]),PackedVector2Array())

# Words centred on a key keep off its straps and cut ends, in every language: yard.gd asks room_for.
var key_room=0.
func keyed(name_of,rect):
    key_rect=rect
    key_room=rect.size.x-rect.size.y*(1.5 if rect.size.x>=rect.size.y*5. and name_of!="tar_s" else .46)
func room_for(p,w,align):return minf(w,key_room) if align==0 and key_rect.has_point(p) else w
func press_of(_rect):return false
func plank_key(rect,down=false,live=true,words=0.):
    # Straps only where the words leave them room.
    var kind="tar" if words<rect.size.x-rect.size.y*1.5 else "tar_s"
    keyed(kind,rect)
    strip_of(kind,Rect2(rect.position+Vector2(0,2),rect.size-Vector2(0,2)) if down else rect,Color(1.35,1.3,1.25) if down else (Color.WHITE if live else Color(1,1,1,.55)))
func sign_board(rect,down=false):
    draw_texture_rect_region(SKIN,Rect2(rect.position+Vector2(0,2 if down else 0),rect.size),PART["sign"][0],Color(1.35,1.3,1.25) if down else Color.WHITE)
