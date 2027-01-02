# What a captain sees on the Living Chart, for the test pilots: how bad place p is at time t.
const Sheet=preload("res://fury/chart.gd")
static func peril(g,p,t):
    if not g.r.has("sheet"):return 0.
    var s=g.r.sheet
    var bad=0.
    for f in s.reefs:
        if t>f.real-.15 and t<f.until and p.distance_to(f.p)<Sheet.STONE*f.size+1.5:bad+=7.
    for w in s.rubs:
        var q=(p-w.p).rotated(-w.dir)
        if absf(q.y)>Sheet.WIDE+.7 or t<w.go-.2 or t>w.end+.1:continue
        bad+=10. if absf(q.x-(t-w.go)*Sheet.WIPE)<2.4 else .5
    for c in s.rings:
        var q=p-c.p
        if t>c.go-.15 and t<c.end+.1 and absf(q.length()-c.radius)<c.half+.4:bad+=10. if absf(angle_difference(Sheet.sweep(c,t),q.angle()))<.5 else .8
    if s.has("fire") and p.distance_to(s.fire.p)>s.fire.radius-1.4:bad+=4.
    return bad
