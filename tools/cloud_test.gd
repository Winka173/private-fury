extends SceneTree
# The cloud save against the real backend, with a throwaway password account in place of Google sign-in.
# CLOUD_URL, CLOUD_KEY, CLOUD_EMAIL and CLOUD_PASSWORD come from the environment; the account is deleted at the end.
var g
var failed=0
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        failed+=1
        push_error("FAIL "+str(label))

func run():
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    var cloud=g.cloud
    cloud.url=OS.get_environment("CLOUD_URL").rstrip("/")
    cloud.key=OS.get_environment("CLOUD_KEY")
    var port=g.story_port
    port.path="user://cloud_test-%d.cfg"%OS.get_process_id()
    check(cloud.enabled(),"address and key given")
    # No pass, no row: the table is closed to strangers.
    var stranger=await cloud.ask(cloud.GET,"/rest/v1/saves?select=user_id")
    check(stranger[0] in [401,403] or (stranger[0]==200 and stranger[1] is Array and stranger[1].is_empty()),"a stranger reads nothing: %s"%str(stranger[0]))
    var enter=await cloud.ask(cloud.POST,"/auth/v1/token?grant_type=password",{"email":OS.get_environment("CLOUD_EMAIL"),"password":OS.get_environment("CLOUD_PASSWORD")})
    check(cloud.keep(enter) and cloud.signed() and cloud.session.id!="","signed in: %s"%str(enter[0]))
    # First meeting: nothing in the cloud, so this phone's save goes up.
    port.coral.cleared=7
    port.voyages=11
    port.gold=4321
    await cloud.meet(true)
    var row=await cloud.pull()
    check(row is Dictionary and cloud.score(row)=={"cleared":7,"voyages":11,"stars":7},"the save reached the cloud: %s"%str(cloud.score(row) if row is Dictionary else row))
    # A second phone that is further along asks before anything is lost, and keeping the phone overwrites the cloud.
    port.coral.cleared=9
    port.voyages=10
    await cloud.meet(true)
    check(not cloud.choice.is_empty(),"two different saves: the player is asked")
    await cloud.keep_here()
    row=await cloud.pull()
    check(cloud.score(row)=={"cleared":9,"voyages":10,"stars":9},"keeping the phone's save overwrites the cloud")
    # A fresh phone takes the cloud save without asking.
    g.story_port=g.Dock.new()
    g.story_port.campaign()
    g.story_port.path="user://cloud_test-%d.cfg"%OS.get_process_id()
    g.dock=g.story_port
    await cloud.meet(true)
    check(g.story_port.coral.cleared==9 and g.story_port.voyages==10 and g.story_port.gold==4321,"a fresh phone takes the cloud save: %d %d %d"%[g.story_port.coral.cleared,g.story_port.voyages,g.story_port.gold])
    # On a phone already signed in the one further along wins, both ways.
    g.story_port.coral.cleared=12
    g.story_port.voyages=14
    await cloud.meet()
    row=await cloud.pull()
    check(cloud.score(row)=={"cleared":12,"voyages":14,"stars":12},"a phone that is ahead saves itself")
    g.story_port.coral.cleared=3
    g.story_port.voyages=4
    await cloud.meet()
    check(g.story_port.coral.cleared==12 and g.story_port.voyages==14,"a phone that is behind takes the cloud")
    # Deleting the account removes the row and the sign-in.
    var pass_old=str(cloud.session.access)
    var who=str(cloud.session.id)
    check(await cloud.erase() and not cloud.signed(),"account deleted")
    var after=await cloud.ask(cloud.GET,"/rest/v1/saves?select=user_id&user_id=eq."+who,null,pass_old)
    check(after[0]!=200 or (after[1] is Array and after[1].is_empty()),"no row is left: %s"%str(after[0]))
    var again=await cloud.ask(cloud.POST,"/auth/v1/token?grant_type=password",{"email":OS.get_environment("CLOUD_EMAIL"),"password":OS.get_environment("CLOUD_PASSWORD")})
    check(again[0]!=200,"the deleted account cannot sign in")
    DirAccess.remove_absolute(ProjectSettings.globalize_path("user://cloud_test-%d.cfg"%OS.get_process_id()))
    print("CLOUD failed=",failed)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit(int(failed>0))
