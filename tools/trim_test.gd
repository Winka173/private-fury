extends SceneTree
# Flags, wakes and prow ornaments: defaults, buying, earning, the save and the cloud copy of it.
const Kit=preload("res://fury/loadout.gd")
const Trim=preload("res://fury/trim.gd")
const Data=preload("res://fury/trim_data.gd")
var failed=0
var done=0
func check(ok,what):
    done+=1
    if ok:return
    failed+=1
    print("FAIL ",what)
func captain(file=""):
    var port=Kit.new()
    port.campaign()
    port.path=file
    if file:port.restore()
    return port
func _initialize():call_deferred("run")
func run():
    var file="user://trim_test-%d.cfg"%OS.get_process_id()
    DirAccess.remove_absolute(file)
    var port=captain(file)
    for kind in 4:
        check(port.get(Kit.WORN[kind])==0 and port.get(Kit.BOUGHT[kind])==0 and port.has_trim(kind,0),"a new save starts plain: %d"%kind)
        check(Trim.SHELF[kind].size()==Trim.ITEMS[kind].size(),"every piece is on the shelf: %d"%kind)
        for n in Trim.ITEMS[kind].size():
            check(n in Trim.SHELF[kind],"on the shelf %d %d"%[kind,n])
            check(n==0 or not port.has_trim(kind,n),"nothing is given away %d %d"%[kind,n])
            check(n==0 or (Trim.price(kind,n)>0)!=(Trim.rule(kind,n).size()>0),"bought or earned, never both %d %d"%[kind,n])
            check(kind==0 or ResourceLoader.exists("res://art/paint/%s.png"%Trim.picture(kind,n)),"has a picture %d %d"%[kind,n])
    # Every piece for sale, once and only once.
    for kind in 4:
        for n in range(1,Trim.ITEMS[kind].size()):
            if Trim.rule(kind,n):
                port.gold=99999
                port.coral.diamonds=999
                check(not port.buy_trim(kind,n) and port.gold==99999 and port.coral.diamonds==999,"an earned piece is not for sale %d %d"%[kind,n])
                continue
            var fee=Trim.price(kind,n)
            var coin=Trim.currency(kind,n)=="coin"
            port.gold=fee-1 if coin else 50
            port.coral.diamonds=7 if coin else fee-1
            var before=[port.gold,port.coral.diamonds,port.get(Kit.BOUGHT[kind])]
            check(not port.buy_trim(kind,n) and before==[port.gold,port.coral.diamonds,port.get(Kit.BOUGHT[kind])],"one short buys nothing %d %d"%[kind,n])
            check(not port.put_trim(kind,n) and port.get(Kit.WORN[kind])!=n,"not worn unpaid %d %d"%[kind,n])
            if coin:port.gold+=1
            else:port.coral.diamonds+=1
            check(port.buy_trim(kind,n) and port.has_trim(kind,n) and (port.gold if coin else port.coral.diamonds)==0,"the price is taken %d %d"%[kind,n])
            port.gold=5000
            port.coral.diamonds=500
            check(not port.buy_trim(kind,n) and port.gold==5000 and port.coral.diamonds==500,"and taken once %d %d"%[kind,n])
    # Earned pieces open from their source, no sooner.
    port=captain()
    port.coral.cleared=9
    check(not port.has_trim(1,5),"crossbones wait for stage 10")
    port.coral.cleared=10
    check(port.has_trim(1,5) and not port.has_trim(3,4),"stage 10 gives the crossbones")
    port.coral.cleared=20
    check(port.has_trim(3,4) and not port.has_trim(2,5),"stage 20 gives the fangs")
    port.coral.cleared=60
    check(port.has_trim(2,5),"stage 60 gives the mist")
    port.goals.add("kings",24)
    check(not port.has_trim(1,8),"24 bosses are not enough")
    port.goals.add("kings")
    check(port.has_trim(1,8),"25 bosses give the crown")
    port.coral.daily_wins=2
    check(not port.has_trim(3,1),"two days are not enough")
    port.coral.daily_wins=3
    check(port.has_trim(3,1),"three days give the lantern")
    check(not port.has_trim(0,1) and not port.has_trim(0,4),"earned sails as before")
    port.coral.depth=5
    port.cycle.sail=true
    check(port.has_trim(0,1) and port.has_trim(0,4),"earned sails open as before")
    # The save.
    DirAccess.remove_absolute(file)
    port=captain(file)
    port.coral.cleared=61
    port.coral.diamonds=100
    port.goals.add("kings",25)
    port.buy_trim(1,7)
    port.buy_trim(3,3)
    for pair in [[1,8],[2,5],[3,3]]:check(port.put_trim(pair[0],pair[1]),"worn %s"%[pair])
    check(port.save()==OK,"saved")
    var back=captain(file)
    check([back.flag,back.wake,back.prow]==[8,5,3] and back.flags==port.flags and back.prows==port.prows and back.has_trim(1,7),"the choice survives the save")
    # The cloud keeps the text of the file: out, and back into an empty phone.
    var text=FileAccess.get_file_as_string(file)
    DirAccess.remove_absolute(file)
    var f=FileAccess.open(file,FileAccess.WRITE)
    f.store_string(text)
    f.close()
    back=captain(file)
    check([back.flag,back.wake,back.prow]==[8,5,3] and back.coral.diamonds==40,"and the cloud text")
    # A save from before all this, and a broken one.
    var old=ConfigFile.new()
    old.load(file)
    for k in ["flags","flag","wakes","wake","prows","prow"]:old.erase_section_key("fleet",k)
    old.set_value("fleet","skins",5)
    old.set_value("fleet","skin",5)
    old.save(file)
    back=captain(file)
    check([back.flag,back.wake,back.prow,back.flags,back.wakes,back.prows]==[0,0,0,0,0,0] and back.skin==5 and back.has_trim(0,5),"an old save loads plain and keeps its sail")
    for pair in [["flag",6],["wake",99],["prow","x"],["flags",-4]]:old.set_value("fleet",pair[0],pair[1])
    old.save(file)
    back=captain(file)
    check(back.flag==0 and back.wake==0 and back.prow==0 and back.flags==0,"what is not owned is not worn: %s"%[[back.flag,back.wake,back.prow,back.flags]])
    DirAccess.remove_absolute(file)
    # A place on every ship at every tier.
    check(Data.STAFF.size()==Kit.HULLS.size() and Data.PROW.size()==Kit.HULLS.size(),"every ship has its places")
    for i in Data.STAFF.size():check(Data.STAFF[i].size()==5 and Data.PROW[i].size()==5,"five tiers %d"%i)
    await page()
    print("TRIM failed=",failed," of ",done)
    quit(1 if failed else 0)

# A piece that is earned is announced once, outside the fight, and carries a red dot until it has been on the shelf.
func told(g):
    var port=g.dock
    port.goals.told.clear()
    port.coral.cleared=9
    g.home()
    check(port.goals.new_trims(port).is_empty(),"nothing earned, nothing said")
    g.ui.toasts.clear()
    port.coral.cleared=10
    g.ui.herald(port.goals.news(port))
    check(g.ui.toasts.count("trim1_5")==1,"the crossbones are announced: %s"%[g.ui.toasts])
    g.ui.herald(port.goals.news(port))
    check(g.ui.toasts.count("trim1_5")==1,"and only once")
    check(port.goals.unseen_trims(port).map(func(row):return row[2])==["trim1_5"],"the dot is on")
    # The save keeps both, and an old save starts quietly.
    var file=ConfigFile.new()
    port.goals.save_to(file)
    var copy=load("res://fury/goals.gd").new()
    copy.load_from(file,port)
    check(copy.told.get("trim1_5",-1)==1 and copy.new_trims(port).is_empty(),"kept in the save")
    var old=load("res://fury/goals.gd").new()
    old.load_from(ConfigFile.new(),port)
    check(old.new_trims(port).is_empty() and old.unseen_trims(port).is_empty(),"what was earned long ago is not news")
    # Three looks at the right shelf put it out, the wrong shelf does not.
    for row in [["shop_wear0",1],["shop_wear1",2]]:
        g.ui.select_item("shop_depot")
        g.ui.select_item(row[0])
        for i in 4:
            g.clock+=1.
            g.ui.look_at_trims()
        check(port.goals.told["trim1_5"]==row[1],"the dot after %s"%row[0])
    g.ui.sheet=""
    g.ui.toasts.clear()
    # Not one toast over a fight.
    g.ui.toasts.append("trim1_5")
    g.sail(false)
    g.ui.toast_at=-9.
    g.ui.toast_draw()
    check(g.ui.toasts.size()==1 and g.ui.toast_at<0.,"never over a fight")
    g.ui.toasts.clear()
    g.home()

# Through the real page: try, ask, buy, wear, sail.
func page():
    var g=load("res://fury/main.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    var port=g.dock
    port.path=""
    told(g)
    port.coral.cleared=12
    port.coral.selected=12
    port.coral.diamonds=40
    g.home()
    for key in ["shop_depot","shop_wear1","shop_try7"]:g.ui.select_item(key)
    g.visuals(.05)
    var node=g.views[g.player.id].node
    check(g.ui.worn(1)==7 and port.flag==0 and node.get_node("Cloth").visible,"tried on before it is bought")
    g.ui.select_item("shop_hoist")
    check(port.coral.diamonds==40 and not port.has_trim(1,7),"one tap only asks")
    g.ui.select_item("shop_try6")
    g.ui.select_item("shop_try7")
    g.ui.select_item("shop_hoist")
    check(port.coral.diamonds==40,"another piece in between asks again")
    g.ui.select_item("shop_hoist")
    check(port.coral.diamonds==10 and port.flag==7,"the second tap buys and wears it")
    g.ui.stage.close()
    g.ui.select_item("shop_hoist")
    check(port.coral.diamonds==10,"no second bill")
    g.ui.stage.close()
    g.ui.select_item("shop_wear3")
    g.ui.select_item("shop_try3")
    g.ui.select_item("shop_hoist")
    check(port.coral.diamonds==10 and port.prow==0,"too poor for the mermaid")
    g.ui.select_item("back")
    check(g.ui.sheet=="depot" and g.ui.worn(3)==0,"back to the treasury, the ship as it was")
    g.ui.sheet=""
    port.wake=3
    g.sail(false)
    g.visuals(.05)
    node=g.views[g.player.id].node
    check(node.get_node("Cloth").visible and g.surface.dye==3,"worn in a fight")
    for e in g.views.values():check(e.id==g.player.id or not e.node.has_node("Cloth"),"no enemy wears it")
    g.home()
    g.sail(false,-1,"day")
    g.visuals(.05)
    check(g.surface.dye==0,"a borrowed ship stays plain")
    g.home()
    g.queue_free()
