extends "./preview48.gd"
func opening():
    g.d.estate=3
    g.home()
    g.ui.cover=false
    g.ui.fade=0.
    for j in 180:await step(j,[])
    await super.opening()

func boss_event(j,b):
    if j==265:b.phase_at=g.r.time

func outro():
    for j in 240:await step(j,[])
    print("Final scene ",g.mode," finale ",g.finale)
