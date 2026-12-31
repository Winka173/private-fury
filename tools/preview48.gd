extends "./preview47.gd"
func opening():
    prepare(19)
    g.player.hp=2800
    g.player.max=2800
    g.zoom=1.16
    g.player.dir=-.43
    g.steer=Vector2.from_angle(-.43)*.39
    var origin=g.player.p
    var ships=[]
    for k in 7:
        var e=g.spawn([3,2,1,4,5,1,0][k],origin+[Vector2(7.,-6.8),Vector2(11.,1.2),Vector2(-5.,-8.),Vector2(17.,-5.),Vector2(14.,6.),Vector2(-8.,6.),Vector2(4.4,8.)][k])
        e.dir=(origin-e.p).angle()
        e.max=450
        e.hp=450
        e.reload=1.3+.83*k
        ships.append(e)
    for i in 600:
        if i==64:g.unleash(ships[1].p)
        if i==152:g.steer=Vector2.from_angle(.4)*.53
        if i==194:
            g.funnel=5.6
            g.vortex=g.player.p+Vector2(9.,-2.)
            g.r.funnel_age=0.
            g.r.extra_vortex=[g.player.p+Vector2(-7.,-5.),g.r.time+5.7,true,g.r.time]
        if i==315:g.steer=Vector2.from_angle(-.92)*.52
        if i==455:g.steer=Vector2.ZERO
        await step(i,[40,167,327,508])
    g.steer=Vector2.ZERO
    g.wildlife.rain=0.
    seed(362)
