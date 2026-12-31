extends SceneTree
# Fixed broadside range, deterministic port order. Actual volleys and collisions.
var g
var errors=0
var filming=false
func _initialize():call_deferred("run")
func check(ok,msg):
    if not ok:
        errors+=1
        push_error(msg)
func run():
    filming="film" in OS.get_cmdline_user_args()
    root.content_scale_size=Vector2i(1280,720)
    g=load("res://sea.tscn").instantiate()
    g.test=true
    g.map_seed=362
    root.add_child(g)
    g.set_process(false)
    g.d.clear=80
    g.d.intro=true
    g.d.hull=0
    g.d.rank[0]=4
    g.d.music=0
    g.d.quality=3
    g.apply_settings()
    g.ui.hide()
    var overlay=CanvasLayer.new()
    root.add_child(overlay)
    var label=Label.new()
    overlay.add_child(label)
    label.add_theme_font_override("font",load("res://art/BeVietnamPro.ttf"))
    label.add_theme_font_size_override("font_size",21)
    label.add_theme_color_override("font_color",Color("ffe4a9"))
    label.add_theme_color_override("font_outline_color",Color("051626"))
    label.add_theme_constant_override("outline_size",7)
    label.position=Vector2(42,30)
    for rate in ([60] if filming else [30,60,120]):
        for dist in [5,10,14]:
            await probe(rate,dist,label)
    var e=g.enemies[0]
    e.p=g.player.p+Vector2(6.,0.)
    e.bow_cd=0.
    g.archery.volley(g,e,g.player,.016)
    check(g.shots.size()==1 and absf(g.shots[0].v.length()-8.8)<.001,"enemy arrow")
    g.shots.clear()
    e.uncork=1
    e.broad_count=1
    e.reload=2.
    e.next_gun=0.
    g.hostile(e,.016)
    check(g.shots.size()==1 and absf(g.shots[0].v.length()-6.)<.001,"enemy cannon")
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    overlay.queue_free()
    g.queue_free()
    await create_timer(.28).timeout
    print("Velocity QA failures ",errors)
    quit(errors)
func probe(rate,dist,label):
    var dt=1./rate
    seed(726)
    g.start(9)
    g.r.layout=""
    g.r.turn=0.
    g.r.scale=1.
    g.chart()
    g.render_map()
    g.r.start=true
    g.r.sites.clear()
    g.r.loot.clear()
    g.enemies.clear()
    g.player.p=Vector2(-dist*.5,2.)
    g.player.dir=-1.42
    g.zoom=1.44
    var e=g.spawn(4,g.player.p+Vector2(dist,0))
    e.dir=1.65
    e.hp=8500
    e.max=e.hp
    g.clock=2.
    g.r.time=19.
    g.r.bow_cd=0.
    g.visuals(.0)
    var delays=[[],[]]
    var draw=roundi(.4*rate)
    var fire=roundi(137.*rate/60.)
    for j in 4*rate:
        g.clock+=dt
        g.r.time+=dt
        g.age_effects(dt)
        if filming:g.powder.update(g,dt)
        if j==draw or g.r.get("remaining_bows",0)>0:g.archery.volley(g,g.player,e,dt)
        if j==fire:g.battery.plan(g,e,12.,-1)
        else:g.battery.advance(g)
        var prev=g.shots.duplicate()
        g.projectiles(dt)
        for s in prev:
            if s in g.shots:continue
            var arrow=s.has("arrow")
            var speed=17.5 if arrow else 15.5
            check(absf(s.v.length()-speed)<.001,"projectile velocity")
            if s.life==0.:delays[int(arrow)].append(roundi(s.age*1000.))
        if filming:
            label.text="HẢI CHIẾN SAN HÔ    /    5.1                "+["Gần","Vừa","Xa"][[5,10,14].find(dist)]+"   ·   "+str(dist)+"                "+("ĐẠI BÁC     15,5" if j>=2*rate else "CUNG TÊN     17,5")
            g.visuals(dt)
            g.cam.position.x+=dist*.5
            await process_frame
    check(delays[0].size()>=3 and delays[1].size()>=3 and g.shots.is_empty(),"broadside arrivals")
    print(rate," Hz range ",dist," cannon and arrow ms ",delays)
    if not filming:await process_frame
