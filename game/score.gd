extends RefCounted
# The port has one tune. Every sea has three recorded pieces that run side by side:
# the voyage, the fight and the ruler of that sea. Only one is heard; they cross on the beat.
# Pieces are shared between seas. Titles and authors are in tools/SOUND-CREDITS.md.
const SEAS=[["three_sheets","blackmoor_tides","blackmoor_colossus"],["great_sea","five_armies","black_vortex"],
    ["lost_frontier","volatile_reaction","blackmoor_colossus"],["great_sea","five_armies","black_vortex"],
    ["devastation","volatile_reaction","blackmoor_colossus"],["lost_frontier","blackmoor_tides","black_vortex"],
    ["three_sheets","five_armies","blackmoor_colossus"],["devastation","volatile_reaction","black_vortex"],
    ["lost_frontier","blackmoor_tides","black_vortex"],
    ["great_sea","volatile_reaction","devastation"],
    ["music_box","five_armies","blackmoor_colossus"],
    ["quill_pavane","volatile_reaction","black_vortex"]]
const BEATS=preload("res://art/score/beats.json")
const FADE_UP=3.2
const FADE_DOWN=1.5
var bank
var foley
var tracks=[]
var decks={}
var level={}
var want=""
var layers=[0.,0.,0.]
var goal=[1.,0.,0.]
var due=-1.
var fight=0.
var duck=0.
var veil=20000.
var sting=null
var played=""
var current=0
var owner_node

func setup(owner):
    owner_node=owner
    sting=AudioStreamPlayer.new()
    sting.bus="Music"
    owner.add_child(sting)
    tracks.append(sting)
    deck("port")

# Built when first needed. A sea is a few hundred kilobytes, still packed as Vorbis.
func deck(key):
    if decks.has(key):return decks[key]
    var a=AudioStreamPlayer.new()
    a.bus="Music"
    a.volume_db=-80.
    if key=="port":
        a.stream=load("res://art/score/port.ogg")
        a.stream.loop=true
    else:
        var s=AudioStreamSynchronized.new()
        s.stream_count=3
        for i in 3:
            var clip=load("res://art/score/%s.ogg"%SEAS[key.to_int()][i])
            clip.loop=true
            s.set_sync_stream(i,clip)
            s.set_sync_stream_volume(i,-80.)
        a.stream=s
    owner_node.add_child(a)
    tracks.append(a)
    decks[key]=a
    level[key]=0.
    return a

func sound_sting(name_of,g):
    if g.d.music<=0 or not g.d.sound:return
    sting.stream=load("res://art/score/%s.ogg"%name_of)
    sting.stream.loop=false
    sting.volume_db=0.
    sting.play()

func zone_of(g):
    var sea=g.r.get("zone",0)
    for e in g.enemies:
        if e.boss and e.hp>0:sea=e.get("zone",sea)
    return clampi(int(sea),0,SEAS.size()-1)

func update(g,dt):
    var on=g.d.music>0 and g.d.sound
    var calm=g.ui.cover or g.mode in ["home","victory","result"]
    var boss=not calm and (g.reveal!=null or g.enemies.any(func(e):return (e.boss or e.has("fort")) and e.hp>0))
    var chart=foley!=null and foley.on_chart(g)
    # Danger near keeps the drums going for a while after the last shot.
    var close=0
    if not calm:
        for e in g.enemies:
            if e.hp>0 and e.p.distance_to(g.player.p)<11.5:close+=1
    if g.mode=="play":
        if close>=2 or close and g.r.get("streak",0)>0:fight=6.
        else:fight=maxf(0.,fight-dt)
    if calm:fight=0.
    current=0 if calm else (2 if boss else 1)
    var key="port"
    var next=[1.,0.,0.]
    if chart:key="sea%d"%clampi(g.ui.sea_index,0,SEAS.size()-1)
    elif not calm:
        key="sea%d"%zone_of(g)
        if boss:next=[0.,0.,1.]
        elif fight>0.:next=[0.,1.,0.]
    if key!=want:
        want=key
        goal=next
        # A piece that is not yet sounding may start with the right layers at once.
        if key!="port" and level.get(key,0.)<=0.:layers=next.duplicate()
        due=-1.
    if next!=goal:
        if due<0.:due=wait_for_beat(want,current==2 or next[1]>goal[1])
        due-=dt
        if due<=0.:
            goal=next
            due=-1.
    else:due=-1.
    for i in 3:layers[i]=move_toward(layers[i],goal[i],dt*(FADE_UP if goal[i]>layers[i] else FADE_DOWN))
    if on:deck(want)
    var hushed=.0 if sting.playing else 1.
    for id in decks:
        var a=decks[id]
        var up=id==want and on
        level[id]=move_toward(level[id],hushed if up else 0.,dt*(1.1 if up and hushed>0. else .95))
        if level[id]<=0. and not up:
            if a.playing:a.stop()
            continue
        if up and not a.playing:a.play()
        a.volume_db=linear_to_db(maxf(.0001,sin(level[id]*PI*.5)*(.95 if chart else 1.)))
        if id!="port" and id==want:
            for i in 3:a.stream.set_sync_stream_volume(i,linear_to_db(maxf(.0001,sin(layers[i]*PI*.5))))
    results(g)
    mix(g,dt,on)

# Seconds to the next beat (fast) or bar.
func wait_for_beat(key,fast):
    if not decks.has(key) or not decks[key].playing:return 0.
    var row=BEATS.data[key]
    var step=row.beat if fast else row.bar
    return step-fmod(decks[key].get_playback_position()+AudioServer.get_time_since_last_mix(),step)

func results(g):
    var ended=g.mode in ["victory","result"] and not g.ui.cover and g.r.get("kind","")!="demo"
    if not ended:
        if played!="":
            played=""
            sting.stop()
        return
    if played!="":return
    played="win" if g.r.get("won",false) else "lose"
    sound_sting(played,g)

# Music steps back for blasts, entrances and big moments, and goes under water in the pause menu.
func mix(g,dt,on):
    var paused=not g.ui.cover and g.mode in ["pause","cards","branch","confirm","shop"]
    var back=-7. if paused else 0.
    if foley!=null and foley.hold>0.:back=minf(back,-11. if g.mode=="play" else -8.)
    back=minf(back,-6.5*g.powder.dip)
    duck=lerpf(duck,back,1.-exp(-dt*(16. if back<duck else 2.6)))
    var bus=AudioServer.get_bus_index("Music")
    if bus<0:return
    AudioServer.set_bus_volume_db(bus,linear_to_db(maxf(.0001,g.d.music*.01))+duck if on else -80.)
    veil=lerpf(veil,1100. if paused else 20000.,1.-exp(-dt*(7. if paused else 3.)))
    AudioServer.set_bus_effect_enabled(bus,0,veil<15000.)
    if veil<15000.:AudioServer.get_bus_effect(bus,0).cutoff_hz=veil
    AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Ambience"),duck*.35)
