extends RefCounted
# Compatibility/GLES builds compile a material variant at its first draw.
# Submit the actual pooled effects under a loading curtain, without ticking
# combat, advancing timers, creating enemies or playing their sounds.
var completed=false
var active=false
var progress=0.
var caption=""

func prepare(g):
    if active or g.ui.desktop or DisplayServer.get_name()=="headless":return
    # Shaders warm up once per launch. Boss voyages always get their title card.
    if completed and not g.boss_trip:return
    active=true
    var opened=Time.get_ticks_msec()
    g.ui.reset_touch()
    g.ui.buttons.clear()
    # Present the chart before the first effect. On a cold driver any one
    # of the following draws may wait for shader compilation.
    caption="Mở hải đồ"
    progress=.04
    g.ui.queue_redraw()
    await RenderingServer.frame_post_draw
    await g.get_tree().process_frame
    if completed:
        await linger(g,opened,1500.)
        active=false
        g.ui.queue_redraw()
        return
    var a=g.artillery
    var sets=[
        ["Chuẩn bị đạn", [a.balls,a.trails,g.archery.batch,g.archery.slipstream,a.flight.vapor]],
        ["Chuẩn bị pháo", [a.pyre.pools[0].mm,a.pyre.pools[1].mm]],
        ["Dựng sóng", [a.water.mesh,a.water.mist,g.surface.bed]],
        ["Chuẩn bị khói lửa", [a.impacts,a.pyre.pools[2].mm,a.pyre.pools[3].mm,a.fire.tongues]],
        ["Kiểm tra boong tàu", [g.tides.wreckage.chips,g.tides.wreckage.contact_shadows,a.ejected]]
    ]
    var point=g.to3(g.player.p,1.)
    var total=0
    for group in sets:total+=group[1].size()
    var submitted=0
    for group in sets:
        caption=group[0]
        if submitted==0:
            g.wash.rebuild(g,[[g.player.p,0.,4.],[g.player.p+Vector2.UP,0.,4.]])
            g.wash.trail.show()
        for mm in group[1]:
            submitted+=1
            progress=.05+.95*float(submitted)/total
            g.ui.queue_redraw()
            if mm.visible_instance_count!=0:continue
            mm.set_instance_transform(0,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*.02),point))
            if mm.use_custom_data:mm.set_instance_custom_data(0,Color(.2,.1,.25,.5))
            if mm.use_colors:mm.set_instance_color(0,Color.WHITE)
            mm.visible_instance_count=1
            await RenderingServer.frame_post_draw
            mm.visible_instance_count=0
            if submitted==1:g.wash.trail.hide()
            await g.get_tree().process_frame
    completed=true
    await linger(g,opened,1700.)
    active=false
    g.ui.queue_redraw()

# Hold the card long enough to be seen, never longer.
func linger(g,opened,least):
    while Time.get_ticks_msec()-opened<least:
        progress=maxf(progress,(Time.get_ticks_msec()-opened)/least)
        g.ui.queue_redraw()
        await g.get_tree().process_frame
    progress=1.

