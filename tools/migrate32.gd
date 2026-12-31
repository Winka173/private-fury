extends SceneTree
# Run against the extracted old projects first, then against 3.2 using the same temporary path.
func _initialize():
    var args=OS.get_cmdline_user_args()
    var g=load("res://combat.gd").new()
    var path=args[2].path_join("ship_compat_"+args[1])
    if not args[1].is_valid_int():quit(2);return
    g.book.path=path
    if args[0]=="write":
        g.d=g.book.d
        g.d.intro=true
        g.d.gold=8765
        g.d.clear=52
        g.d.hull=0
        g.d.rank[0]=4
        g.begin(28)
        g.r.gold=419
        g.r.time=100.
        g.r.start=true
        g.player.p=Vector2(3.5,2.)
        g.phase("pause")
        print("Created temporary fixture ",args[1])
    else:
        g.book.restore()
        g.d=g.book.d
        if g.book.pending.is_empty():
            push_error("No fixture")
            quit(2)
            return
        g.resume_run()
        var ok=g.d.gold==8765 and g.d.clear==52 and g.d.rank[0]==4 and g.r.gold==419 and g.mode=="pause" and g.r.n==28 and g.player.p==Vector2(3.5,2.) and g.d.music==60 and g.d.keys[0]==KEY_W and g.r.has("track")
        g.d.keys[0]=KEY_I
        g.d.music=40
        g.phase("play")
        g.steer=Vector2.RIGHT
        for j in 10:g.fight(.05)
        g.phase("pause")
        var book=g.Book.new()
        book.path=path
        book.restore()
        ok=ok and book.pending.time>100. and book.d.keys[0]==KEY_I and book.d.music==40
        print("Upgrade ",args[1]," OK ",ok)
        if not ok:quit(1);return
    g.free()
    quit()

