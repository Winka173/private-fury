extends SceneTree
# The first picture a player sees, before the world is loaded.
func _initialize():call_deferred("run")
func run():
    var part=OS.get_environment("SIZE").split("x")
    if part.size()==2:
        root.borderless=true
        root.size=Vector2i(int(part[0]),int(part[1]))
    var title=load("res://fury/launch.tscn").instantiate()
    title.set_block_signals(true)
    root.add_child(title)
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../tmp/title.png"))
    print("TITLE done")
    quit()
