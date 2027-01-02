extends SceneTree
# Walks every screen and state of the game, photographs it, and audits the layout.
# SIZE=1440x2560 OUT=folder godot --path game -s ../tools/ui_tour.gd -- shots [only=word,word] [en|es|pt-BR|id|ru|th|ja|ko] [notch]
# Audit: buttons inside the safe area, no two buttons overlap, every target at least 88 canvas
# units, no text under 18, no text off screen or on top of other text, no Vietnamese left in another language, no glyph the fonts lack.
const Lang=preload("res://fury/lang.gd")
var g
var ui
var port
var story
var failed=0
var seen=0
var shots=false
var only=[]
var out=""
var stills=[]
var last=""
func _initialize():call_deferred("run")

func roll(n,step=.05):
    for i in n:
        if g.mode=="pause" and not hold_pause:g.phase("play")
        g.clock+=step
        g.age_effects(step)
        g.visuals(step)
        ui.queue_redraw()
        if i>=n-2 or i%6==0:await process_frame

var hold_pause=false
# A ship at a tier, with a level near the stage reached and inside that tier's cap.
func rank(h,tier):
    port.tiers[h]=tier
    port.levels[h]=clampi(story.cleared+(1 if h==port.hull else -8),1,port.level_cap(h))
    port.xp[h]=int(port.level_need(port.levels[h])*.6) if port.levels[h]<port.level_cap(h) else 0

# Shows the account pages without a network: the module is given an address and, if asked, a session.
func cloud_on(session):
    g.cloud.url="https://example.invalid"
    g.cloud.key="k"
    g.cloud.session=session
    g.cloud.waiting=false
    g.cloud.busy=false
    g.cloud.note=""
    g.cloud.choice={}
    g.cloud.dirty=false
    g.cloud.saved_at=0

func fresh(cleared=46,selected=-1):
    if g.mode!="home":g.home()
    ui.reveals.clear()
    if ui.stage.busy():ui.stage.close()
    if g.dock!=port:g.switch_port()
    ui.sheet=""
    ui.msg_until=0.
    story.cleared=cleared
    story.elite.fill(0)
    for tier in 3:
        story.stars[tier].fill(0)
        story.chests[tier].fill(0)
    ui.grade=0
    ui.grade_stop=-1
    ui.star_page=false
    for leaf in ["credits_open","account_open","tongues_open"]:ui.set(leaf,false)
    story.selected=mini(g.Coral.STAGES-1,cleared) if selected<0 else selected
    story.diamonds=16
    port.shop.ships=0
    story.losses=0
    story.feats=[1,20,1]
    story.medals=g.Coral.per_sea()
    for i in 3:story.medals[i]=[33,1,32][i]
    story.daily_day=story.today()
    story.daily_best=2140
    story.daily_wins=8
    ui.signs.learned=0
    story.depth=7 if cleared>=80 else 0
    port.gold=5200
    port.prints=[70,9,31,4,0,0,0,0]
    port.grade=[1,2,0,1,0,0,0,0] if cleared>20 else [0,0,0,0,0,0,0,0]
    port.records=[1,0,0,0] if cleared>5 else [0,0,0,0]
    port.fork=[0,0,0,0]
    port.arrow_grade=1 if cleared>20 else 0
    port.skins=1
    port.skin=0
    for k in ["flags","flag","wakes","wake","prows","prow"]:port.set(k,0)
    port.tiers.fill(1)
    port.preset=[]
    port.cycle.claims=1
    port.cycle.shards=2
    port.cycle.tickets=5
    port.cycle.sail=false
    port.journal.entries.clear()
    if cleared==0:
        port.gold=0
        port.prints=[0,0,0,0,0,0,0,0]
        story.diamonds=0
        story.feats=[0,0,0]
        story.medals.fill(0)
        story.daily_wins=0
        story.daily_best=0
        port.skins=0
        port.hull=0
        port.kits[0]=[0,0,-1]
    else:
        port.hull=5 if cleared>27 else 0
        port.tiers[5]=3 if cleared>27 else 1
        port.kits[5]=[0,3,10] if cleared>40 else [0,3,0]
        port.kits[0]=[0,1,0 if cleared>3 else -1]
        port.extra[5][0]=2
        port.extra[5][1]=1
    for h in port.tiers.size():rank(h,port.tiers[h] if port.tiers[h]>1 else clampi(1+int(cleared/20),1,3) if h==port.hull else 1)
    port.left_handed=false
    g.league.fake=false
    deeds_fresh()
    g.home()
    ui.page=0
    ui.tuning_open=false

# A captain from before the achievements: what the save proves is done, nothing is collected, nothing is announced.
func deeds_fresh():
    port.goals=load("res://fury/goals.gd").new()
    port.goals.load_from(ConfigFile.new(),port)
    port.goals.paid.clear()
    ui.toasts.clear()
    ui.deeds_ready=0
    ui.look_at=-9.

# Half a year at sea: some collected, some waiting, most on their way.
func deeds_mid():
    fresh(46)
    var book=port.goals
    for d in book.DEEDS:book.paid[d[0]]=book.reached(port,d)
    for pair in [["kills",1204],["grazes",512],["loops",88],["salvos",151],["boxes",377],["boarded",64],["rams",203],["calls",41],["treasures",9],["chains",3],["gold",48210],["trips",97],["wins",52],["rough",21],["gifts",12],["jobs",17],["swift",1],["hale",4],["intact",15]]:book.tally[pair[0]]=pair[1]
    for id in ["kills","trips","intact","gifts","gold"]:book.paid[id]=book.reached(port,book.row(id))
    for key in ["sea_icelock","sea_narwhal"]:book.see(key)
    book.news(port)

func deeds_all():
    fresh(100)
    var book=port.goals
    story.elite.fill(1)
    story.medals.fill(4095)
    story.feats=[5,20,3]
    story.depth=23
    story.daily_wins=31
    port.cycle.awoken=32767
    port.cycle.lifetime=80
    port.cycle.sail=true
    port.skins=127
    port.captains=31
    port.records=[1,1,1,1]
    port.shop.ships=(1<<25)-1
    port.grade=[3,3,3,3,0,0,0,0]
    port.arrow_grade=3
    for h in port.HULLS.size():rank(h,5)
    for p in book.lore().PAGES:book.see(p[1])
    for d in book.DEEDS:
        book.paid[d[0]]=d[5].size()
        if book.value(port,d[4])<d[5].back():book.tally[d[4]]=d[5].back()
    book.news(port)

func tale(key):
    var pages=port.goals.lore().PAGES
    for i in pages.size():
        if pages[i][1]==key:press(["shop_tale%d"%i])

func press(keys):
    for key in keys:ui.select_item(key)

func log_rows(n):
    for i in n:
        port.journal.entries.append({"version":1,"stamp":"%02d/12 21:%02d  ·  Ải %d"%[10+i,12+i,20+i],"hull":[5,0,1][i%3],"left":false,"kit":"Đại bác  /  Súng cối  /  Vòi dầu cháy",
            "result":[1,0,1,2][i%4],"duration":180+i*7,"kills":18+i,"grazes":4+i,"loops":2,"boxes":9+i,"first":9,"pickup":14,"boss":-1 if i%2 else 240,"salvos":3,
            "reward":"Đại bác ×9  ·  Súng cối ×4","path":"Êm  ›  Dữ","fps":60,"p95":18,"peak":34,"slow":0,"next":1})

func fight_setup(guns,boss=false,zone=2):
    fresh(10*zone+10 if zone>7 else 80,zone*10+(9 if boss else 4))
    var h={2:0,4:7,6:5}[guns]
    port.hull=h
    rank(h,{2:1,4:3,6:5}[guns])
    port.levels[h]=mini(port.level_cap(h),zone*10+6)
    port.kits[h]=[0,3,10]
    port.extra[h]=[2,1,0,3,0,0,0,9]
    g.home()
    ui.select_item("short")
    for i in 6:g.fight(.05)
    g.r.time=41.
    g.r.next_wave=9999.
    g.enemies.clear()
    for j in 5:
        var e=g.spawn([0,1,4,8,2][j],g.player.p+[Vector2(-4.5,-6),Vector2(4,-7),Vector2(4.5,1),Vector2(-4.5,3),Vector2(0,6.5)][j])
        e.dir=[.4,2.7,-.5,.5,3.][j]
        if j<3:e.hp=e.max*.55
    g.r.start=true
    g.r.boxes=6
    g.r.boost[0]=2

func end_run(won,kind="story",stop=24,guns=6):
    fresh(80 if kind!="story" else stop)
    if kind=="story":port.coral.selected=stop
    if kind=="demo":
        press(["shop_fleet","shop_test"])
    elif kind!="story":g.sail(false,-1,kind)
    else:ui.select_item("short")
    for i in 6:g.fight(.05)
    g.r.time=172.
    g.r.kills=23
    g.r.boxes=11
    g.r.loops=3
    g.r.grazes=7
    g.r.salvos=4
    g.r.gold=214
    g.r.blue=[9,4,3,0,0,0,0,0]
    g.finish(won)
    ui.stage.close()

# A great sea battle some time in, steered by nobody.
func at_war(n,t):
    fresh(90)
    g.sail(false,-1,"armada%d"%n)
    g.r.start=true
    for i in int(t/.05):
        g.player.hp=g.player.max
        g.steer=Vector2.from_angle(i*.02-1.5)
        g.fight(.05)
        g.clock+=.05
        g.age_effects(.05)
        if i%5==0:g.visuals(.05)

# Half way: four seas won, two of them on Elite, a few stages on Nightmare.
func stars_mid(cleared):
    fresh(cleared)
    for tier in 3:
        story.stars[tier].fill(0)
        story.chests[tier].fill(0)
        for i in [cleared,29,6][tier]:story.stars[tier][i]=[7,3,7,5,7,1][i%6] if i>9 else 7
    story.elite.fill(0)
    for i in 29:story.elite[i]=1

func end_tier(stop,kind,won,hull,rescued):
    stars_mid(46)
    if kind=="night":story.stars[2][stop]=0
    story.selected=stop
    g.sail(false,stop,kind)
    for i in 6:g.fight(.05)
    g.r.merge({"time":172.,"kills":23,"boxes":11,"loops":3,"grazes":7,"salvos":4,"gold":214,"blue":[9,4,3,0,0,0,0,0],"revived":rescued},true)
    g.player.hp=roundi(g.player.max*hull)
    if kind=="story":
        story.stars[0][stop]=1
    g.finish(won)
    ui.stage.close()

# A siege with the first parts down already.
func storming(part):
    fresh(60)
    g.sail(false,-1,"fort0")
    g.r.start=true
    g.r.time=50.
    g.r.siege.shown=true
    for i in part+1:
        g.r.siege.wake=0.
        g.r.siege.next=INF
        g.fight(.05)
        if i==part:break
        var wall=g.siege.target_of(g)
        wall.hp=1
        g.hit(wall,20.)
    for i in 70:
        g.r.siege.next=INF
        g.fight(.05)
        g.visuals(.05)
    g.r.siege.wake=0.
    g.fight(.05)
    var wall=g.siege.target_of(g)
    wall.hp=int(wall.max*.6)
    g.r.kills=6
    g.r.gold=130
    g.r.siege.act_at=g.r.time-.5

# The rest after so many rulers.
func breathing(kind,many):
    fresh(90)
    g.sail(false,-1,kind)
    g.r.start=true
    g.fight(.05)
    g.r.rulers.won=many-1
    g.r.rulers.at=many-1
    g.r.boss_at=g.r.time
    g.player.hp=int(g.player.max*.5)
    g.r.gold=210
    g.chase.beaten(g)
    g.chase.rest(g,.3)
    g.r.rulers.waited=2.

func scenes():
    return [
        ["port-new",func():fresh(0),24],
        ["port-mid",func():fresh(46),24],
        ["port-late",func():
            fresh(80)
            port.hull=16
            rank(16,5)
            g.home(),24],
        ["outfit",func():
            fresh()
            press(["shop_outfit"]),30],
        ["outfit-tool",func():
            fresh()
            press(["shop_outfit","shop_pick0"]),30],
        ["outfit-arrow",func():
            fresh()
            press(["shop_outfit","shop_pick3"]),30],
        ["outfit-new",func():
            fresh(1)
            press(["shop_outfit"]),30],
        ["gun-ready",func():
            fresh()
            press(["slot0"]),30],
        ["gun-other",func():
            fresh()
            press(["slot0","shop_gun2"]),30],
        ["gun-short",func():
            fresh()
            press(["slot1","shop_gun3"])
            port.kits[5][1]=3,30],
        ["port-lure",func():
            fresh(4)
            port.prints=[0,0,0,0,0,0,0,0]
            port.gold=0
            port.kits[0][2]=-1,24],
        ["gun-tune",func():
            fresh()
            press(["slot0","shop_drawer","shop_setbarrel1"]),30],
        ["gun-locked",func():
            fresh(5)
            press(["slot0","shop_gun3"]),30],
        ["gun-max",func():
            fresh(66)
            port.grade[0]=3
            press(["slot0"]),30],
        ["unique",func():
            fresh()
            press(["slot2"]),24],
        ["unique-locked",func():
            fresh(5)
            press(["slot2","shop_unique7"]),24],
        ["market",func():
            fresh()
            press(["shop_depot"]),24],
        ["market-sail",func():
            fresh()
            press(["shop_depot","shop_wear0","shop_try3"]),24],
        ["market-poor",func():
            fresh(5)
            story.diamonds=0
            port.gold=40
            press(["shop_depot","shop_gold"]),24],
        ["yard",func():
            fresh(66)
            press(["shop_fleet"]),24],
        ["yard-train",func():
            fresh()
            press(["shop_fleet"]),24],
        ["yard-spare",func():
            fresh()
            port.gold=600
            press(["shop_view1"]),24],
        ["yard-locked",func():
            fresh()
            press(["shop_view16"]),24],
        ["yard-feat",func():
            fresh()
            press(["shop_view6"]),24],
        ["yard-hire",func():
            fresh()
            port.coral.diamonds=900
            press(["shop_view16","shop_hire"]),24],
        ["yard-max",func():
            fresh(80)
            rank(5,5)
            press(["shop_fleet"]),24],
        ["prize-locked",func():
            fresh(46)
            port.coral.diamonds=520
            press(["shop_view20"]),24],
        ["prize-confirm",func():
            fresh(46)
            port.coral.diamonds=520
            press(["shop_view22","shop_hire"]),24],
        ["prize-owned",func():
            fresh(46)
            port.coral.diamonds=900
            press(["shop_view21","shop_hire","shop_hire"])
            rank(21,3),24],
        ["prize-poor",func():
            fresh(12)
            port.coral.diamonds=40
            press(["shop_view22"]),24],
        # The two that gold buys: before their stage, on sale, asked to confirm, and owned.
        ["trade-locked",func():
            fresh(30)
            press(["shop_view23"]),24],
        ["trade-sale",func():
            fresh(46)
            press(["shop_view23"]),24],
        ["trade-confirm",func():
            fresh(46)
            press(["shop_view24","shop_hire"]),24],
        ["trade-poor",func():
            fresh(46)
            port.gold=300
            ui.hire_for=-1
            press(["shop_view24"]),24],
        ["trade-owned",func():
            fresh(46)
            press(["shop_view24","shop_hire","shop_hire"])
            rank(24,3),24],
        ["trade-port",func():
            fresh(80)
            port.gold=9000
            press(["shop_fleet","shop_view23","shop_hire","shop_hire","shop_choose"])
            rank(23,5),24],
        ["roster",func():
            fresh()
            press(["shop_roster"]),16],
        ["roster-v",func():
            fresh(80)
            press(["shop_roster","shop_compare5"]),16],
        ["goals-new",func():
            fresh(1)
            press(["shop_goals"]),16],
        ["goals-claim",func():
            deeds_mid()
            press(["shop_goals"]),16],
        ["goals-way",func():
            deeds_mid()
            press(["shop_goals","shop_allclaim","shop_goals"]),60],
        ["goals-scroll",func():
            deeds_mid()
            press(["shop_goals"])
            ui.roll=1571.,16],
        ["goals-play",func():
            deeds_mid()
            g.league.fake=true
            press(["shop_goals"]),16],
        ["goals-all",func():
            deeds_all()
            press(["shop_goals"]),16],
        ["goals-sail",func():
            deeds_all()
            port.skins=111
            port.goals.paid.album=2
            press(["shop_goals","shop_claim%d"%range(g.dock.goals.DEEDS.size()).filter(func(i):return g.dock.goals.DEEDS[i][0]=="album")[0]]),40],
        ["album-ships",func():
            deeds_mid()
            press(["shop_album","shop_leaf0"]),16],
        ["album-foes",func():
            deeds_mid()
            press(["shop_album","shop_leaf1"]),16],
        ["album-kings",func():
            deeds_all()
            press(["shop_album","shop_leaf2"]),16],
        ["album-guns",func():
            deeds_mid()
            press(["shop_album","shop_leaf3"]),16],
        ["album-events",func():
            deeds_mid()
            press(["shop_album","shop_leaf4"]),16],
        ["album-seas",func():
            deeds_mid()
            press(["shop_album","shop_leaf5"]),16],
        ["album-all",func():
            deeds_all()
            press(["shop_album","shop_leaf4"])
            ui.roll=210.,16],
        ["tale-ship",func():
            deeds_mid()
            tale("ship5"),16],
        ["tale-ship-shut",func():
            deeds_mid()
            tale("ship16"),16],
        ["tale-clock",func():
            fresh(46)
            port.shop.ships=3<<23
            tale("ship23"),16],
        ["tale-market",func():
            fresh(46)
            port.shop.ships=3<<23
            tale("ship24"),16],
        ["tale-foe",func():
            deeds_mid()
            tale("foe_powder"),16],
        ["tale-king",func():
            deeds_mid()
            tale("king1"),16],
        ["tale-king-shut",func():
            deeds_mid()
            tale("king7"),16],
        ["tale-gun",func():
            deeds_mid()
            tale("unique10"),16],
        ["tale-event",func():
            deeds_mid()
            tale("sea_pod"),16],
        ["tale-sea",func():
            deeds_mid()
            tale("water0"),16],
        ["tale-last",func():
            deeds_all()
            tale("king8"),16],
        ["toast-port",func():
            deeds_mid()
            ui.herald(["wins"]),14],
        ["toast-win",func():
            end_run(true)
            ui.toasts.clear()
            ui.herald(["treasures"]),34],
        ["toast-trim",func():
            end_run(true)
            ui.toasts.clear()
            g.dock.goals.told["trim1_5"]=0
            ui.herald([]),34],
        ["trim-dots",func():
            fresh()
            g.dock.goals.told["trim1_5"]=1
            g.dock.goals.told["trim3_4"]=1
            ui.look_at_trims(),16],
        ["trim-dots-depot",func():
            fresh()
            g.dock.goals.told["trim1_5"]=1
            g.dock.goals.told["trim3_4"]=1
            ui.look_at_trims()
            press(["shop_depot"]),16],
        ["trim-dots-shelf",func():
            fresh()
            g.dock.goals.told["trim1_5"]=1
            g.dock.goals.told["trim3_4"]=1
            ui.look_at_trims()
            press(["shop_depot","shop_wear1"]),16],
        ["toast-many",func():
            end_run(true)
            ui.toasts.clear()
            ui.herald(["treasures","kills","wins","boxes"]),34],
        ["ladders",func():
            fresh(80)
            g.league.fake=true
            press(["shop_voyages"]),16],
        ["ladder-day",func():
            end_run(true,"day")
            ui.toasts.clear()
            g.league.fake=true,70],
        ["ladder-deep",func():
            end_run(false,"deep")
            ui.toasts.clear()
            g.league.fake=true,70],
        ["feats",func():
            fresh()
            press(["feats"]),16],
        ["records",func():
            fresh()
            press(["shop_records"]),16],
        ["crowns",func():
            fresh()
            press(["shop_crowns"]),16],
        ["crowns-all",func():
            fresh(90)
            press(["shop_crowns"]),16],
        ["hunts-shut",func():
            fresh(52)
            press(["shop_voyages","shop_hunts"]),16],
        ["hunts",func():
            fresh(90)
            story.hunt_best=[5,402,7,811]
            story.hunt_week=[port.cycle.week,-1]
            press(["shop_voyages","shop_hunts"]),16],
        ["forts-first",func():
            fresh(24)
            press(["shop_voyages","shop_forts"]),16],
        ["forts",func():
            fresh(90)
            story.fort_best=[147,203,0]
            press(["shop_voyages","shop_forts"]),16],
        ["siege-brief",func():
            fresh(60)
            g.sail(false,-1,"fort0"),10],
        ["siege-card",func():
            fresh(60)
            g.sail(false,-1,"fort0")
            g.r.start=true
            for i in 36:
                g.fight(.05)
                g.visuals(.05)
            g.boss_age=1.,4],
        ["siege-act",func():
            storming(0),8],
        ["siege-gate",func():
            storming(4),8],
        ["siege-won",func():
            storming(6)
            g.finish(true)
            g.ending=3.,20],
        ["siege-late",func():
            storming(3)
            g.r.late=true
            g.r.time=240.
            g.finish(false)
            g.ending=3.,20],
        ["fleets-shut",func():
            fresh(8)
            press(["shop_voyages","shop_fleets"]),16],
        ["fleets",func():
            fresh(60)
            story.fleet_best=[187,0,0]
            press(["shop_voyages","shop_fleets"]),16],
        ["fleets-all",func():
            fresh(90)
            story.fleet_best=[187,203,0]
            story.fleet_day=[story.today(),-1,-1]
            press(["shop_voyages","shop_fleets"]),16],
        ["armada-brief",func():
            fresh(60)
            g.sail(false,-1,"armada0"),10],
        ["armada-card",func():
            at_war(0,1.6)
            g.boss_age=1.,4],
        ["armada-thick",func():
            at_war(2,20.),8],
        ["armada-chief",func():
            at_war(1,14.)
            g.r.armada.theirs=2
            g.enemies.resize(4)
            for i in 20:g.fight(.05)
            g.visuals(.05)
            g.boss_age=1.,4],
        ["armada-flag",func():
            at_war(1,14.)
            g.r.armada.theirs=2
            g.enemies.resize(4)
            for i in 120:
                g.player.hp=g.player.max
                g.fight(.05)
                if i%5==0:g.visuals(.05),8],
        ["armada-won",func():
            at_war(0,12.)
            g.armada.call_flagship(g)
            g.finish(true)
            g.ending=3.,20],
        ["armada-broken",func():
            at_war(0,12.)
            g.r.late=true
            g.r.end_title="Hạm đội tan vỡ"
            g.finish(false)
            g.ending=3.,20],
        ["armada-sunk",func():
            at_war(2,12.)
            g.armada.call_flagship(g)
            g.r.armada.flag_hp=.42
            g.finish(false)
            g.ending=3.,20],
        ["hunt-sea",func():
            fresh(90)
            g.sail(false,-1,"hunt10")
            g.r.start=true
            for i in 20:g.fight(.05),8],
        ["hunt-rest",func():
            breathing("hunt10",3),6],
        ["hunt-rest-short",func():
            breathing("hunt5",1),6],
        ["hunt-sunk",func():
            breathing("hunt5",2)
            g.chase.resume(g)
            g.finish(false)
            g.ending=3.,20],
        ["voyages-last",func():
            fresh(90)
            press(["shop_voyages"]),16],
        ["voyages",func():
            fresh()
            press(["shop_voyages"]),16],
        ["voyages-late",func():
            fresh(80)
            press(["shop_voyages"]),16],
        ["orders",func():
            fresh(80)
            press(["shop_orders"]),16],
        ["journal",func():
            fresh()
            log_rows(6)
            press(["journal"]),16],
        ["journal-empty",func():
            fresh()
            press(["journal"]),16],
        ["market",func():
            fresh(46)
            press(["shop_market"]),16],
        ["cabin",func():
            fresh(46)
            port.captain=1
            press(["shop_cabin"]),16],
        ["cabin-new",func():
            fresh(1)
            port.captain=-1
            press(["shop_cabin"]),16],
        ["crew",func():
            fresh(46)
            port.captains=3
            port.captain=1
            port.coral.diamonds=60
            press(["shop_crew"]),16],
        ["crew-ask",func():
            fresh(46)
            port.captains=1
            port.captain=-1
            port.coral.diamonds=60
            press(["shop_crew","shop_mate2"]),16],
        ["sails-more",func():
            fresh()
            port.coral.diamonds=60
            press(["shop_depot","shop_wear0","shop_try6","shop_hoist"]),24],
        ["sails-last",func():
            fresh()
            press(["shop_depot","shop_wear0","shop_try9"]),24],
        ["wear-win",func():
            end_run(true)
            for row in [["flag",7],["wake",3],["prow",3]]:port.set(row[0],row[1]),70],
        ["wear-yard",func():
            fresh()
            for row in [["flag",6],["prow",2]]:port.set(row[0],row[1])
            press(["shop_fleet"]),40],
        ["wear-doors",func():
            fresh()
            port.flag=5
            press(["shop_depot"]),24],
        ["wear-flag",func():
            fresh()
            story.diamonds=60
            port.flag=5
            press(["shop_depot","shop_wear1","shop_try7"]),40],
        ["wear-flag-earned",func():
            fresh()
            port.flag=0
            press(["shop_depot","shop_wear1","shop_try8"]),40],
        ["wear-wake",func():
            fresh()
            port.gold=900
            press(["shop_depot","shop_wear2","shop_try1"]),60],
        ["wear-wake-poor",func():
            fresh()
            story.diamonds=4
            press(["shop_depot","shop_wear2","shop_try3"]),60],
        ["wear-prow",func():
            fresh()
            story.diamonds=60
            press(["shop_depot","shop_wear3","shop_try3","shop_hoist"]),24],
        ["wear-prow-own",func():
            fresh()
            press(["shop_depot","shop_wear3","shop_try4"]),60],
        ["wear-bought",func():
            fresh()
            port.gold=900
            press(["shop_depot","shop_wear1","shop_try1","shop_hoist"]),20],
        ["duty",func():
            fresh(46)
            port.duties.step=3
            port.duties.gift_day=-1
            press(["shop_duty"]),16],
        ["duty-taken",func():
            fresh(46)
            port.duties.gift_day=port.coral.today()
            press(["shop_duty","shop_dtab0"]),16],
        ["duty-day",func():
            fresh(46)
            port.duties.roll(port.coral.today())
            port.duties.done=[port.duties.job(0)[1],4,0]
            port.duties.paid=[0,0,0]
            press(["shop_duty","shop_dtab1"]),16],
        ["duty-week",func():
            fresh(46)
            port.duties.roll(port.coral.today())
            port.duties.week_done=[port.duties.job(0,true)[1],port.duties.job(1,true)[1],1]
            port.duties.week_paid=[1,0,0]
            press(["shop_duty","shop_dtab2"]),16],
        ["market-packs",func():
            fresh(46)
            press(["shop_market","shop_mtab1"]),16],
        ["market-gems",func():
            fresh(46)
            press(["shop_market","shop_mtab2"]),16],
        ["rescue",func():
            fight_setup(4)
            g.market.drill=true
            g.player.hp=0
            g.fight(.05)
            g.market.drill=false,4],
        ["settings",func():
            fresh()
            press(["settings"]),16],
        ["settings-cloud",func():
            fresh()
            cloud_on({})
            press(["settings"]),16],
        ["account",func():
            fresh()
            cloud_on({})
            press(["settings","set_account"]),16],
        ["account-wait",func():
            fresh()
            cloud_on({})
            g.cloud.waiting=true
            press(["settings","set_account"]),16],
        ["account-in",func():
            fresh()
            cloud_on({"refresh":"r","email":"captain@example.com","id":"1"})
            g.cloud.saved_at=1
            press(["settings","set_account"]),16],
        ["account-erase",func():
            fresh()
            cloud_on({"refresh":"r","email":"captain@example.com","id":"1"})
            press(["settings","set_account","set_erase"]),16],
        ["account-choice",func():
            fresh()
            cloud_on({"refresh":"r","email":"captain@example.com","id":"1"})
            g.cloud.choice={"cleared":12,"voyages":40,"text":""}
            press(["settings","set_account"]),16],
        ["settings-languages",func():
            fresh()
            press(["settings","set_tongues"]),16],
        ["settings-plain",func():
            fresh()
            cloud_on({})
            g.cloud.url=""
            press(["settings"]),16],
        ["credits",func():
            fresh()
            press(["settings","set_credits"]),16],
        ["trial-port",func():
            fresh()
            press(["switch"]),16],
        ["chart",func():
            fresh()
            press(["chart"]),24],
        ["chart-last",func():
            fresh(84)
            press(["chart"]),150],
        ["chart-end",func():
            fresh(90)
            press(["chart"]),150],
        ["chart-stars",func():
            stars_mid(46)
            press(["chart","stop37"]),320],
        ["chart-elite",func():
            stars_mid(46)
            press(["chart","stop23","shop_bar1"]),320],
        ["chart-night",func():
            stars_mid(46)
            press(["chart","stop9","shop_bar2"]),320],
        ["chart-night-won",func():
            stars_mid(46)
            press(["chart","stop3","shop_bar2"]),320],
        ["chart-elite-locked",func():
            stars_mid(46)
            press(["chart","stop44","shop_bar1"]),320],
        ["chart-night-locked",func():
            stars_mid(46)
            press(["chart","stop23","shop_bar2"]),320],
        ["chart-chest",func():
            stars_mid(46)
            press(["chart","stop14","shop_stars"]),320],
        ["chart-chest-elite",func():
            stars_mid(46)
            press(["chart","stop14","shop_bar1","shop_stars","shop_unlock"]),320],
        ["chart-chest-done",func():
            stars_mid(46)
            press(["chart","stop4","shop_stars","shop_unlock"]),320],
        ["chart-chest-open",func():
            stars_mid(46)
            press(["chart","stop14","shop_stars","shop_unlock"])
            # It waits until the chart has settled.
            ui.stage.rate=1.
            ui.stage.t=-14.9,320],
        ["tier-sail-elite",func():
            stars_mid(46)
            press(["chart","stop23","shop_bar1","shop_depart"]),16],
        ["tier-sail-night",func():
            stars_mid(46)
            press(["chart","stop4","shop_bar2","shop_depart"]),16],
        ["tier-win",func():end_tier(23,"story",true,.8,false),60],
        ["tier-win-night",func():end_tier(4,"night",true,.3,false),60],
        ["tier-win-opens",func():end_tier(29,"elite",true,.8,true),60],
        ["tier-lost-night",func():end_tier(5,"night",false,0.,true),60],
        ["tier-goals",func():
            stars_mid(46)
            for d in port.goals.DEEDS:port.goals.paid[d[0]]=port.goals.reached(port,d) if d[0] not in ["stars","perfect","night"] else 0
            press(["shop_goals"]),16],
        ["tier-port",func():
            stars_mid(46)
            g.home(),24],
        ["chart-new",func():
            fresh(0)
            press(["chart"]),90],
        ["toast",func():
            fresh()
            press(["shop_store"]),2],
        ["sail-start",func():
            fresh()
            press(["short"]),4],
        ["sail-demo",func():
            fresh()
            press(["shop_fleet","shop_test"]),4],
        ["hud-2",func():fight_setup(2),4],
        ["hud-4",func():fight_setup(4),4],
        ["hud-charge",func():
            fight_setup(4)
            g.r.charge=62.
            for j in g.r.cool.size():g.r.cool[j]=g.r.period[j]*[.7,.3,.5,.1][j%4],4],
        ["hud-6",func():
            fight_setup(6)
            g.r.charge=100.,4],
        ["hud-left",func():
            fight_setup(4)
            port.left_handed=true,4],
        ["hud-notice",func():
            fight_setup(4)
            g.r.time=4.
            g.say("Trái · Đại bác +2  /  2 bản vẽ Đại bác"),2],
        ["hud-order",func():
            # The one line of words: an order to act on.
            fight_setup(4)
            g.say("Sóng lớn  ·  Lái vào khe hở"),4],
        ["hud-fork",func():
            fight_setup(4)
            g.r.time=80.
            g.r.fork=[g.player.p+Vector2(-4,-4),g.player.p+Vector2(4,-5)],3],
        ["hud-boss",func():
            fight_setup(6,true)
            g.r.boss=true
            g.spawn(8,g.player.p+Vector2(5,-6),true)
            g.boss_age=9.
            g.met_boss=g.enemies[-1].id,4],
        ["hud-low",func():
            fight_setup(2)
            g.player.hp=g.player.max*.14,3],
        ["hud-edge",func():
            # Everything a captain can miss: a shot, a charge, a prize, a wreck and the king, all out of view.
            fight_setup(6,true)
            g.enemies.clear()
            var at=[Vector2(-13,-3),Vector2(13,4),Vector2(1,-19),Vector2(12,-9),Vector2(-12,9),Vector2(-3,20),Vector2(13,1)]
            for j in 7:g.spawn(1 if j<6 else 8,g.player.p+at[j],j==6)
            g.boss_age=9.
            g.met_boss=g.enemies[-1].id
            g.enemies[0].merge({"aim_at":g.r.time+.6,"aim_for":1.,"aim_wide":.2,"aim_dir":0.},true)
            g.enemies[1].merge({"shock_at":g.r.time+.3,"strike_dir":PI,"rush_for":1.},true)
            g.enemies[2].bullion=g.r.time+11.
            g.enemies[3].merchant=true
            g.enemies[4].magazine=g.r.time+30.
            g.r.loot.append({"id":7,"p":g.player.p+Vector2(-13,3),"count":1,"dropped":g.r.time,"gun":1,"plans":4,"elite":false,"hold":0.,"rescue":true}),4],
        ["hud-prize",func():
            fight_setup(4)
            g.enemies[0].hp=g.enemies[0].max*.2
            g.enemies[1].bullion=g.r.time+6.
            g.enemies[2].merchant=true
            g.enemies[3].magazine=g.r.time+30.
            g.r.loot.append({"id":7,"p":g.player.p+Vector2(1.5,-9),"count":1,"dropped":g.r.time,"gun":1,"plans":4,"elite":false,"hold":0.,"rescue":true})
            g.r.streak=5
            g.r.last_sink=g.r.time-.6
            for k in 5:g.effect(g.enemies[k%5].p+Vector2(k*.4,0),"hit",str([12,38,124,9,61][k]))
            g.effect(g.player.p,"hit","−18")
            g.effect(g.enemies[4].p,"heal","Lướt đạn"),3],
        ["contract",func():
            fresh(80)
            g.sail(false,-1,"order1"),4],
        ["boss-card",func():
            fight_setup(6,true)
            g.r.boss=true
            g.spawn(8,g.player.p+Vector2(5,-6),true),22],
        ["lesson-loop",func():
            fight_setup(2)
            ui.signs.run_seen=g.r
            ui.signs.lesson=5
            ui.signs.lesson_at=g.clock,8],
        ["lesson-board",func():
            fight_setup(6)
            g.enemies[2].hp=g.enemies[2].max*.2
            ui.signs.run_seen=g.r
            ui.signs.lesson=4
            ui.signs.lesson_at=g.clock,8],
        ["lesson-ram",func():
            fight_setup(4)
            ui.signs.run_seen=g.r
            ui.signs.lesson=2
            ui.signs.lesson_at=g.clock,8],
        ["pause",func():
            fight_setup(4)
            hold_pause=true
            g.phase("pause"),4],
        ["pause-leave",func():
            fight_setup(4)
            hold_pause=true
            g.phase("pause")
            press(["leave"]),4],
        ["pause-settings",func():
            fight_setup(4)
            hold_pause=true
            g.phase("pause")
            press(["settings"]),4],
        ["pause-demo",func():
            fresh()
            press(["shop_fleet","shop_test"])
            for i in 6:g.fight(.05)
            hold_pause=true
            g.phase("pause"),4],
        ["win",func():end_run(true),70],
        ["r-hull",func():
            end_run(true,"story",47)
            press(["continue"]),60],
        ["r-gun",func():
            end_run(true,"story",20)
            press(["continue"]),50],
        ["r-sea",func():
            end_run(true,"story",19)
            press(["continue"])
            while ui.reveals:ui.stage.close(),60],
        ["win-gift",func():end_run(true,"story",47),70],
        ["loss",func():end_run(false),70],
        ["loss-hint",func():
            end_run(false)
            story.losses=3,70],
        ["win-day",func():end_run(true,"day"),70],
        ["win-order",func():end_run(true,"order1"),70],
        ["win-deep",func():end_run(false,"deep"),70],
        ["win-demo",func():end_run(true,"demo"),20],
        ["win-last",func():end_run(true,"story",79),70],
        ["win-end",func():end_run(true,"story",89),70],
        ["win-hundred",func():end_run(true,"story",99),70],
        ["ending-1",func():
            end_run(true,"story",99)
            press(["continue"])
            for i in 0:
                ui.stage.t+=2.
                ui.stage.tap(),70],
        ["ending-2",func():
            end_run(true,"story",99)
            press(["continue"])
            for i in 1:
                ui.stage.t+=2.
                ui.stage.tap(),70],
        ["ending-3",func():
            end_run(true,"story",99)
            press(["continue"])
            for i in 2:
                ui.stage.t+=2.
                ui.stage.tap(),70],
        ["ending-sail",func():
            end_run(true,"story",99)
            press(["continue"])
            for i in 3:
                ui.stage.t+=2.
                ui.stage.tap(),70],
        ["win-bottle",func():end_run(true,"story",109),70],
        ["ending-bottle",func():
            end_run(true,"story",109)
            press(["continue"])
            ui.stage.t+=2.
            ui.stage.tap(),70],
        ["ending-bottle-sail",func():
            end_run(true,"story",109)
            press(["continue"])
            for i in 3:
                ui.stage.t+=2.
                ui.stage.tap(),70],
        ["prelude-bottle",func():
            fresh(100,100)
            # The pages are switched off in tests. This one press is made as a player makes it; the port has no file to save to.
            var kept=port.path
            port.path=""
            ui.preluded=-1
            g.test=false
            press(["short"])
            g.test=true
            port.path=kept
            if not ui.stage.busy() or ui.stage.kind!="ending":
                failed+=1
                print("TOUR the pages before stage 101 do not open")
            ui.stage.t+=2.,70],
        ["chart-bottle",func():
            fresh(105)
            press(["chart"]),150],
        ["tale-collector",func():
            deeds_all()
            tale("king13"),16],
        ["tale-paper",func():
            deeds_all()
            tale("foe_paper"),16],
        ["tale-moth",func():
            deeds_all()
            tale("sea_moth"),16],
        ["tale-bottle-end",func():
            fresh(g.Coral.STAGES)
            tale("end1"),16],
        ["crowns-bottle",func():
            fresh(g.Coral.STAGES)
            press(["shop_crowns"]),16],
        ["port-bottle",func():
            fresh(g.Coral.STAGES),16],
        ["boss-card-collector",func():
            fight_setup(6,true,10)
            g.r.boss=true
            g.spawn(8,g.player.p+Vector2(5,-6),true),22],
        ["hud-bottle",func():fight_setup(6,false,10),4],
        ["win-sheet",func():end_run(true,"story",119),70],
        ["ending-sheet",func():
            end_run(true,"story",119)
            press(["continue"])
            ui.stage.t+=2.
            ui.stage.tap(),70],
        ["ending-sheet-sail",func():
            end_run(true,"story",119)
            press(["continue"])
            for i in 2:
                ui.stage.t+=2.
                ui.stage.tap(),70],
        ["prelude-sheet",func():
            fresh(110,110)
            # The pages are switched off in tests. This one press is made as a player makes it; the port has no file to save to.
            var kept=port.path
            port.path=""
            ui.preluded=-1
            g.test=false
            press(["short"])
            g.test=true
            port.path=kept
            if not ui.stage.busy() or ui.stage.kind!="ending":
                failed+=1
                print("TOUR the pages before stage 111 do not open")
            ui.stage.t+=2.,70],
        ["chart-sheet",func():
            fresh(115)
            press(["chart"]),150],
        ["tale-maker",func():
            deeds_all()
            tale("king15"),16],
        ["tale-squid",func():
            deeds_all()
            tale("foe_squid"),16],
        ["tale-nib",func():
            deeds_all()
            tale("sea_nib"),16],
        ["tale-sheet-end",func():
            fresh(g.Coral.STAGES)
            tale("end2"),16],
        ["crowns-sheet",func():
            fresh(g.Coral.STAGES)
            press(["shop_crowns"]),16],
        ["port-sheet",func():
            fresh(g.Coral.STAGES),16],
        ["boss-card-maker",func():
            fight_setup(6,true,11)
            g.r.boss=true
            g.spawn(8,g.player.p+Vector2(5,-6),true),22],
        ["hud-sheet",func():fight_setup(6,false,11),4],
        ["chart-sky",func():
            fresh(95)
            press(["chart"]),150],
        ["chart-hundred",func():
            fresh(99)
            press(["chart"]),150],
        ["tale-end",func():
            fresh(100)
            tale("end0"),16],
        ["tale-eater",func():
            deeds_all()
            tale("king11"),16],
        ["tale-owl",func():
            deeds_all()
            tale("foe_owl"),16],
        ["crowns-hundred",func():
            fresh(100)
            press(["shop_crowns"]),16],
        ["port-hundred",func():
            fresh(100),16],
        ["boss-card-eater",func():
            fight_setup(6,true,9)
            g.r.boss=true
            g.spawn(8,g.player.p+Vector2(5,-6),true),22],
        ["hud-sky",func():fight_setup(6,false,9),4],
        ["sailing-star",func():
            fresh(90,89)
            press(["short"])
            g.primer.active=true
            g.primer.progress=.7
            g.primer.caption="Chuẩn bị pháo",6],
        ["boss-card-star",func():
            fight_setup(6,true,8)
            g.r.boss=true
            g.spawn(8,g.player.p+Vector2(5,-6),true),22],
        ["port-all",func():
            fresh(90),16],
        ["win-trial",func():
            fresh()
            press(["switch","short"])
            for i in 6:g.fight(.05)
            g.r.time=172.
            g.r.gold=80
            g.r.blue=[3,2,0,0,0,0,0,0]
            g.finish(true),20],
        ["m-gun",func():
            fresh()
            press(["slot0","shop_rank"]),64],
        ["m-ship",func():
            fresh(66)
            press(["shop_fleet","shop_upgrade"]),92],
        ["m-gun-end",func():
            fresh()
            press(["slot0","shop_rank"]),96],
        ["m-ship-end",func():
            fresh(66)
            press(["shop_fleet","shop_upgrade"]),110],
        ["m-ready",func():
            fresh()
            press(["shop_depot","shop_ware1"]),20],
        ["m-gold",func():
            fresh()
            press(["shop_depot","shop_gold"]),24],
        ["m-plans",func():
            fresh()
            press(["shop_depot","shop_print1"]),30],
        ["m-sail",func():
            fresh()
            press(["shop_depot","shop_wear0","shop_try3","shop_hoist","shop_hoist"]),20],
        ["sailing",func():
            fresh(80,29)
            press(["short"])
            g.primer.active=true
            g.primer.progress=.7
            g.primer.caption="Chuẩn bị pháo",6]
    ]

func fault(what):
    failed+=1
    print("  ",last,": ",what)

func audit():
    var area=Rect2(0,ui.roof,ui.bounds.x,ui.bounds.y-ui.roof-ui.sill).grow(1)
    var list=ui.buttons
    for i in list.size():
        var a=list[i][0]
        seen+=1
        if not area.encloses(a):fault("button %s leaves the safe area %s"%[list[i][1],a])
        # Stops on the chart share the water between them and scroll closer when needed.
        if minf(a.size.x,a.size.y)<(60. if str(list[i][1]).begins_with("stop") else 87.5):fault("button %s is small %s"%[list[i][1],a.size])
        for j in i:
            var cut=a.intersection(list[j][0])
            if cut.size.x>2. and cut.size.y>2.:fault("buttons %s and %s overlap by %s"%[list[j][1],list[i][1],cut.size])
    var ink=ui.stage.ink if ui.stage.busy() else ui.ledger
    # Lettering over the water: on the screen, and never on top of anything else.
    for i in ink.size():
        if not ink[i].world:continue
        if not Rect2(Vector2.ZERO,ui.bounds).encloses(ink[i].rect):fault("label '%s' leaves the screen"%ink[i].text)
        for j in ink.size():
            if j==i or ink[j].world and j>i:continue
            var cut=ink[i].rect.intersection(ink[j].rect)
            if cut.size.x>3. and cut.size.y>4.:fault("label '%s' runs into '%s'"%[ink[i].text,ink[j].text])
    for i in ink.size():
        var a=ink[i]
        if a.size<18:fault("text '%s' is %d"%[a.text,a.size])
        if port.lang=="en" and not a.text in Lang.NAMES and plain.search(a.text):fault("no English for '%s'"%a.text)
        if port.lang!="vi" and port.lang!="en":
            # Languages with accents of their own: only letters Vietnamese alone uses.
            if not a.text in Lang.NAMES:
                if viet.search(a.text):fault("no %s for '%s'"%[port.lang,a.text])
                for ch in a.text:
                    if ch!="\n" and not ui.font.has_char(ch.unicode_at(0)) and not ui.serif.has_char(ch.unicode_at(0)):fault("no glyph %04X in '%s'"%[ch.unicode_at(0),a.text])
        if a.world:continue
        if not area.grow(4).encloses(a.rect):fault("text '%s' leaves the screen %s"%[a.text,a.rect])
        for j in i:
            if ink[j].world:continue
            var cut=a.rect.intersection(ink[j].rect)
            if cut.size.x>3. and cut.size.y>4.:fault("text '%s' runs into '%s'"%[ink[j].text,a.text])

var plain=RegEx.create_from_string("[ăâđêôơưàáảãạằắẳẵặầấẩẫậèéẻẽẹềếểễệìíỉĩịòóỏõọồốổỗộờớởỡợùúủũụừứửữựỳýỷỹỵĂÂĐÊÔƠƯÀÁẢÃẠẰẮẲẴẶẦẤẨẪẬÈÉẺẼẸỀẾỂỄỆÌÍỈĨỊÒÓỎÕỌỒỐỔỖỘỜỚỞỠỢÙÚỦŨỤỪỨỬỮỰỲÝỶỸỴ]")

var viet=RegEx.create_from_string("[ăđơưĩũĂĐƠƯĨŨ\\x{1EA0}-\\x{1EF9}]")

func run():
    var args=OS.get_cmdline_user_args()
    shots="shots" in args
    var part=OS.get_environment("SIZE").split("x")
    if part.size()==2:
        root.borderless=true
        root.size=Vector2i(int(part[0]),int(part[1]))
        await process_frame
    for a in args:
        if a.begins_with("only="):only=Array(a.trim_prefix("only=").split(","))
    out=ProjectSettings.globalize_path("res://../tmp/"+(OS.get_environment("OUT") if OS.get_environment("OUT") else "tour")+"/")
    DirAccess.make_dir_recursive_absolute(out)
    seed(902)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    ui=g.ui
    g.switch_port()
    port=g.dock
    port.path=""
    story=port.coral
    port.lang="vi"
    for a in args:
        if a in Lang.CODES:port.lang=a
    g.trial_port.lang=port.lang
    ui.signs.big="big" in args
    if "notch" in args:
        ui.roof=74.
        ui.sill=46.
    var tag=OS.get_environment("SIZE")+("" if port.lang=="vi" else "-"+port.lang)+("-big" if ui.signs.big else "")
    for row in scenes():
        if only and not only.any(func(w):return row[0].begins_with(w)):continue
        last=row[0]
        hold_pause=false
        row[1].call()
        ui.ledger=[]
        await roll(row[2])
        ui.ledger=[]
        ui.queue_redraw()
        await process_frame
        audit()
        if shots:
            await RenderingServer.frame_post_draw
            var pic=root.get_texture().get_image()
            pic.convert(Image.FORMAT_RGB8)
            pic.save_png(out+row[0]+".png")
            var small=pic.duplicate()
            small.resize(int(720.*pic.get_width()/pic.get_height()),720,Image.INTERPOLATE_LANCZOS)
            stills.append(small)
        g.primer.active=false
    ui.ledger=null
    for k in ceili(stills.size()/10.):
        var w=stills[0].get_width()
        var sheet=Image.create(w*5,1440,false,Image.FORMAT_RGB8)
        for i in mini(10,stills.size()-k*10):sheet.blit_rect(stills[k*10+i],Rect2i(0,0,w,720),Vector2i(i%5*w,int(i/5)*720))
        sheet.save_jpg(out+"sheet%d.jpg"%k,.86)
    print("TOUR ",tag," canvas=",ui.bounds," window=",root.size," buttons=",seen," faults=",failed)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    g.queue_free()
    await process_frame
    quit(int(failed>0))
