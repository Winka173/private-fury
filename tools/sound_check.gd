extends SceneTree
# Headless. Every sound the code names exists, every layer is equal, voices stay in their limits,
# and nothing piles up over a long simulated voyage with a boss.
var bad=0
var g
func check(ok,what):
    if not ok:
        bad+=1
        print("SOUND FAIL ",what)
func _initialize():call_deferred("run")
func names():
    var bank=load("res://fury/sounds.gd")
    for key in bank.BANK:
        for i in bank.BANK[key][0]:
            var path="res://art/snd/%s_%d"%[key,i]
            check(ResourceLoader.exists(path+".wav") or ResourceLoader.exists(path+".ogg"),"missing "+path)
        check(not ResourceLoader.exists("res://art/snd/%s_%d.wav"%[key,bank.BANK[key][0]]),"unused variation of "+key)
    for key in bank.OLD:check(bank.BANK.has(bank.OLD[key]),"alias "+key)
    var clips=load("res://powder.gd").CLIPS
    for key in clips:check(bank.BANK.has(clips[key][0]),"role "+key)
    # Read the sources: any literal name given to a sound call must resolve.
    var call_of=RegEx.create_from_string("(?:sound|bank\\.play|play_at|powder\\.at|powder\\.emit|[^a-z_]at|emit)\\((?:g,|self,)?\"([a-z_]+[0-9]*)\"")
    var used=0
    for folder in ["res://","res://fury/"]:
        for f in DirAccess.get_files_at(folder):
            if not f.ends_with(".gd"):continue
            for m in call_of.search_all(FileAccess.get_file_as_string(folder+f)):
                used+=1
                var n=m.get_string(1)
                check(bank.BANK.has(n) or bank.OLD.has(n) or clips.has(n) or n in ["boss","sea","reveal","gun","gem"],f+" asks for "+n)
    return used
func players(node):
    var n=1 if node is AudioStreamPlayer or node is AudioStreamPlayer2D else 0
    for c in node.get_children():n+=players(c)
    return n
func run():
    var used=names()
    for bus in ["Music","Effects","Far","Interface","Ambience"]:check(AudioServer.get_bus_index(bus)>0,"bus "+bus)
    check(AudioServer.get_bus_effect(0,0) is AudioEffectHardLimiter,"limiter on the master")
    var table=load("res://art/score/beats.json").data
    for k in load("res://fury/coral.gd").STAGES/10:
        var a=[]
        for name_of in load("res://score.gd").SEAS[k]:a.append(load("res://art/score/%s.ogg"%name_of).get_length())
        check(a.size()==3 and a.min()>100.,"three full pieces for sea %d"%k)
        check(table.has("sea%d"%k),"beat table of sea %d"%k)
    seed(7)
    g=load("res://fury/main.tscn").instantiate()
    if not "powder" in g:
        print("SOUND FAIL game does not compile")
        quit(1)
        return
    g.test=true
    g.map_seed=902
    g.ui.desktop=false
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=9
    g.dock.coral.selected=9
    g.dock.hull=5
    g.dock.tiers[5]=3
    g.home()
    g.set_meta("loud",true)
    var bank=g.powder.bank
    while bank.waiting:await process_frame
    var first=players(g)
    var most=0
    var most_nodes=first
    for i in 60:await step()
    g.sail(false)
    var layers={}
    for i in 8000:
        if g.mode!="play":break
        g.steer=Vector2.from_angle(g.clock*.35)
        if g.can_salvo():g.unleash()
        g.player.hp=g.player.max
        await step(.05)
        var on=0
        for v in g.powder.voices+bank.pool:on+=int(v.playing)
        most=maxi(most,on)
        layers[g.score.current*10+int(g.score.fight>0.)]=true
        if g.score.current==2 and g.r.time>g.r.limit+15.:
            for e in g.enemies:
                if e.boss:e.hp=minf(e.hp,2.)
    print("SOUND voyage ended in ",g.mode," at ",snappedf(g.r.time,.1)," s, states ",layers.keys())
    for i in 30:await step()
    var made=bank.count
    most_nodes=players(g)
    check(g.score.played in ["win","lose"],"a sting at the end")
    g.home()
    for i in 40:await step()
    check(most<=46,"voice limit, saw %d"%most)
    check(most_nodes<=first+3,"players grew from %d to %d"%[first,most_nodes])
    check(made>150,"only %d sounds"%made)
    # Settings
    g.d.music=0
    for i in 60:await step()
    check(g.score.tracks.all(func(a):return not a.playing),"music slider at zero stops the players")
    g.d.music=100
    g.d.sound=false
    g.apply_settings()
    var before=bank.count
    bank.play("coin")
    g.powder.at(g,"gun0",g.player.p)
    check(bank.count==before and AudioServer.is_bus_mute(0),"mute")
    g.d.sound=true
    g.apply_settings()
    for i in 40:await step()
    bank.sleep(true)
    check(AudioServer.is_bus_mute(0) and g.score.decks.port.stream_paused,"background silence")
    bank.play("coin")
    check(bank.count==before,"no new sound in the background")
    bank.sleep(false)
    check(not AudioServer.is_bus_mute(0) and not g.score.decks.port.stream_paused,"sound returns")
    print("SOUND errors=",bad," calls=",used," played=",made," refused=",bank.refused," most voices=",most," players=",most_nodes)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    bank.hush()
    await create_timer(.2).timeout
    g.queue_free()
    await process_frame
    quit(mini(1,bad))
func step(dt=1./30.):
    Engine.max_fps=0
    g.powder.bank.age+=dt
    g._process(dt)
    await process_frame
