extends RefCounted

var tracks=[]
var weights=[0.,0.,0.,0.,0.,0.]
var pressure=0.
var fanfare=false
var current=-1
var theme=-1
const BOSSES=[
    preload("res://art/rival47_0.ogg"),
    preload("res://art/rival47_1.ogg"),
    preload("res://art/rival47_2.ogg"),
    preload("res://art/rival47_3.ogg"),
    preload("res://art/rival47_4.ogg"),
    preload("res://art/rival47_5.ogg"),
    preload("res://art/rival47_6.ogg"),
    preload("res://art/rival47_7.ogg")
]
func setup(owner):
    for clip in [preload("res://art/score_port.ogg"),preload("res://art/score_sail.ogg"),preload("res://art/score_boss.ogg"),preload("res://art/battle46.ogg"),preload("res://art/timbers46.ogg"),preload("res://art/triumph46.ogg")]:
        var a=AudioStreamPlayer.new()
        clip.loop=tracks.size()!=5
        a.stream=clip
        a.volume_db=-80.
        owner.add_child(a)
        tracks.append(a)

func update(g,dt):
    var calm=g.ui.cover or g.mode in ["home","victory","result"]
    var danger=g.reveal!=null or (not calm and g.r.get("boss",false))
    if danger and g.r.get("endless",false):
        danger=g.enemies.any(func(e):return e.boss and e.hp>0)
    current=0 if calm else (2 if danger else 1)
    if danger:
        var sea=g.r.zone
        if g.r.get("endless",false):
            for e in g.enemies:
                if e.boss and e.hp>0:
                    sea=e.get("zone",sea)
                    break
        if theme!=sea:
            theme=sea
            tracks[2].stop()
            weights[2]=0.
            BOSSES[theme].loop=true
            tracks[2].stream=BOSSES[theme]
    var duck=.42 if not g.ui.cover and g.mode in ["pause","cards","branch","confirm","shop"] else 1.
    duck*=1.-.54*g.powder.dip
    var battling=current==1 and g.mode=="play" and not g.r.get("intro",false)
    var intense=battling and (g.enemies.size()>=6 or g.r.get("streak",0)>=3)
    if intense:pressure=6.2
    else:pressure=maxf(.0,pressure-dt)
    if calm or danger:pressure=0.
    var triumph=g.mode in ["victory","result"] and g.r.get("won",false) and not g.ui.cover
    if not triumph:fanfare=false
    var track=3 if pressure>0. and current==1 else current
    for i in tracks.size():
        var a=tracks[i]
        var playing=i==track and g.d.music>0 and g.d.sound
        if i==4:
            var speed=clampf(g.player.v.length()/7.,0.,1.) if g.player else 0.
            var active=g.d.sound and not g.ui.cover and g.mode in ["play","home"]
            if active and not a.playing:a.play()
            if not active:a.stop()
            a.volume_db=-20.+speed*7.-g.powder.dip*9.
            a.pitch_scale=.92+.14*speed
            continue
        if i==5:
            if triumph and not fanfare and g.d.music>0 and g.d.sound:
                a.play()
                fanfare=true
            if not triumph or not g.d.music or not g.d.sound:a.stop()
            a.volume_db=linear_to_db(maxf(.0001,g.d.music*.005))
            continue
        weights[i]=move_toward(weights[i],1. if playing else 0.,dt*(.58 if playing else .72))
        if weights[i]<=0.:
            if a.playing:a.stop()
            continue
        a.volume_db=linear_to_db(max(.0001,g.d.music*.006*duck*(.24 if triumph and tracks[5].playing else 1.)*sin(weights[i]*PI*.5)))
        if playing and not a.playing:a.play()

