extends SceneTree
# The three tiers of a stage: what opens when, what a voyage on each pays, the stars, the chests, the save.
# Then a simulated captain with a top ship sails Nightmare to the end. One line: GRADES failed=N.
# "rules" leaves the voyages out. STOPS=89,49 sails those stages only. HULL=n picks the ship. RUNS=n sails each so often; without it a stage has
# ten tries and the first win is enough. KIND=story or elite sails another tier.
const Coral=preload("res://fury/coral.gd")
const STEP=.05
var g
var port
var story
var failed=0
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        failed+=1
        push_error("FAIL "+str(label))

func clean():
    g.home()
    port.coral=Coral.new()
    story=port.coral
    port.gold=0
    port.goals=load("res://fury/goals.gd").new()
    port.goals.load_from(ConfigFile.new(),port)
    g.ui.grade=0
    g.ui.grade_stop=-1
    g.ui.star_page=false

# A voyage that ends at once, with this share of the hull left.
func voyage(kind,stop,won,hull=1.,rescued=false):
    g.home()
    if kind=="story":story.selected=stop
    g.sail(Coral.is_boss(stop),stop,kind)
    if g.mode!="play" or g.r.kind!=kind:return false
    g.r.start=true
    for i in 3:g.fight(STEP)
    g.r.revived=rescued
    g.player.hp=roundi(g.player.max*hull)
    g.finish(won)
    g.ui.stage.close()
    return true

func opening():
    clean()
    check(story.grade_open(0,0) and not story.grade_open(1,0) and not story.grade_open(2,0),"a new save opens only the first tier")
    check(story.all_stars()==0,"a new save has no stars")
    for kind in ["elite","night"]:check(not voyage(kind,0,true),"%s is shut on a new save"%kind)
    story.cleared=9
    check(not story.can_sail(1,0) and not voyage("elite",0,true),"Elite is shut at nine stages of ten")
    story.cleared=10
    check(story.can_sail(1,0) and story.can_sail(1,9) and not story.can_sail(1,10),"ten stages open Elite in that sea only")
    check(not story.can_sail(2,0),"Nightmare still shut")
    for i in 9:story.elite[i]=1
    check(not story.grade_open(2,0) and not voyage("night",0,true),"nine Elite wins do not open Nightmare")
    check(voyage("elite",9,true) and story.grade_open(2,0) and not story.grade_open(2,1),"the tenth does, in that sea only")
    check(voyage("night",0,true) and story.won_at(2,0),"Nightmare can be sailed and won")
    for stop in [-1,g.Coral.STAGES,999]:check(not story.can_sail(1,stop) and not story.can_sail(2,stop),"no stage %d"%stop)

func old_save():
    var f=ConfigFile.new()
    var flags=[]
    for i in 90:flags.append(int(i in [0,2,9,33]))
    for pair in [["cleared",35],["selected",34],["diamonds",77],["crowns",5],["depth",3],["medals",[5,1,2,0,0,0,0,0,0]],["elite",flags],["feats",[5,20,3]]]:f.set_value("coral",pair[0],pair[1])
    var was=Coral.new()
    was.restore(f)
    check(was.cleared==35 and was.diamonds==77 and was.elite.slice(0,90)==flags and was.elite.size()==g.Coral.STAGES and was.depth==3 and was.medals[0]==5,"an old save loses nothing")
    check(was.won_at(1,0) and was.won_at(1,33) and not was.won_at(1,1),"old elite wins are Elite wins")
    check(was.can_sail(1,33) and not was.can_sail(1,34),"an elite stage won before its sea was finished stays open")
    check(was.star_count(0,34)==1 and was.star_count(0,35)==0 and was.star_count(1,9)==1 and was.all_stars()==39,"a win from before is one star: %d"%was.all_stars())
    check(was.sea_stars(0,0)==10 and was.chest_ready(0,0,0) and not was.chest_ready(0,0,1),"and fills the first chest")
    check(g.cloud.score({"cleared":35,"voyages":9,"text":f.encode_to_text()})=={"cleared":35,"voyages":9,"stars":39},"an old cloud row is counted with its elite wins")
    check(g.cloud.score({"cleared":12,"voyages":40,"text":""}).stars==12,"a cloud row without text still counts")
    # Rubbish in the file does no harm.
    f.set_value("coral","stars",[[9,"x",-1],7])
    f.set_value("coral","chests","no")
    was=Coral.new()
    was.restore(f)
    check(was.stars.size()==3 and was.stars[0].size()==g.Coral.STAGES and was.chests[2].size()==g.Coral.STAGES/10 and was.stars[0].min()>=0 and was.stars[0].max()<=7,"a damaged list is read safely")

func levels():
    clean()
    story.cleared=g.Coral.STAGES
    story.elite.fill(1)
    var hull=[]
    for kind in Coral.GRADE_RUN:
        g.home()
        g.sail(false,24,kind)
        check(g.r.level_foe==25+[0,15,30][Coral.grade_of(kind)],"%s meets level %d"%[kind,g.r.level_foe])
        # The night rules and nothing of them elsewhere: a crate mends, a crowned ship comes once.
        g.r.start=true
        g.fight(STEP)
        g.player.hp=int(g.player.max*.5)
        var before=g.player.hp
        g.r.loot=[{"id":7,"p":g.player.p,"count":1,"dropped":g.r.time,"gun":0,"plans":4,"rescue":true}]
        g.salvage(STEP)
        check(g.r.boxes==1,"the crate is taken on "+kind)
        check((g.player.hp>before)==(kind!="night"),"crates and the hull on %s: %d to %d"%[kind,before,g.player.hp])
        var crowned=[]
        for leg in [1,2]:
            var n=0
            g.r.stage=leg
            g.r.time=20. if leg==1 else 100.
            for i in 4:
                g.enemies.clear()
                g.r.next_wave=0.
                g.r.prize_at=INF
                g.schedule()
                n+=g.enemies.filter(func(e):return e.role==8).size()
            crowned.append(n)
        check(crowned==([1,1] if kind=="night" else [0,1]),"crowned ships on %s: %s"%[kind,crowned])
        var foe=g.spawn(0,g.player.p+Vector2(9,0))
        hull.append(foe.max)
    check(hull[0]<hull[1] and hull[1]<hull[2],"enemy hulls climb: %s"%[hull])
    g.home()
    g.sail(true,89,"night")
    check(g.level_foe()==120,"stage 90 on Nightmare is level 120")
    g.home()
    g.sail(true,g.Coral.STAGES-1,"night")
    check(g.level_foe()==g.Coral.STAGES+30,"the last stage on Nightmare is thirty levels up")
    for kind in ["deep","order0","day"]:
        g.home()
        g.sail(false,-1,kind)
        if g.mode=="play":check(not g.r.has("star_now") and Coral.grade_of(g.r.kind)==0,"%s has no tier"%kind)

func star_rules():
    clean()
    story.cleared=20
    for case in [[false,1.,false,0],[true,.3,true,1],[true,.49,true,1],[true,.8,true,3],[true,.3,false,5],[true,1.,false,7]]:
        story.stars[0][4]=0
        voyage("story",4,case[0],case[1],case[2])
        check(g.r.star_now==case[3],"stars %d for %s"%[g.r.star_now,case])
    check(story.star_count(0,4)==3,"three stars kept")
    voyage("story",4,true,.1,true)
    check(story.star_count(0,4)==3,"a worse voyage takes no star")
    voyage("story",4,false)
    check(story.star_count(0,4)==3,"a lost voyage takes no star")
    check(story.star_count(1,4)==0 and story.star_count(2,4)==0,"each tier has its own stars")
    story.stars[0][5]=0
    voyage("story",5,true,.3,false)
    voyage("story",5,true,.9,true)
    check(story.stars[0][5]==7,"stars of two voyages add up")
    check(story.cleared==20,"a replay moves no progress")
    # A first win of the chart gives its star and still goes on as it always did.
    voyage("story",20,true,1.,false)
    check(story.cleared==21 and story.star_count(0,20)==3,"a new stage is won with three stars")

func prizes():
    clean()
    story.cleared=g.Coral.STAGES
    var before=story.diamonds
    for row in [["elite",3,2],["elite",9,6],["elite",84,6],["elite",94,6],["elite",99,6],["elite",104,6],["elite",109,6],["elite",114,6],["elite",119,6]]:
        voyage(row[0],row[1],true)
        check(story.diamonds==before+row[2],"%s stage %d pays %d"%[row[0],row[1]+1,story.diamonds-before])
        voyage(row[0],row[1],true)
        check(story.diamonds==before+row[2],"and only once")
        before=story.diamonds
    story.elite.fill(1)
    for row in [["night",3,3],["night",89,8]]:
        voyage(row[0],row[1],false)
        check(story.diamonds==before,"a lost voyage pays no diamonds")
        voyage(row[0],row[1],true)
        check(story.diamonds==before+row[2],"%s stage %d pays %d"%[row[0],row[1]+1,story.diamonds-before])
        voyage(row[0],row[1],true)
        check(story.diamonds==before+row[2],"and only once")
        before=story.diamonds
    # Chests: each once, each at its own count.
    clean()
    story.cleared=10
    g.home()
    g.ui.select_item("chart")
    g.ui.select_item("stop3")
    g.ui.select_item("shop_stars")
    g.ui.select_item("shop_unlock")
    check(port.gold==300 and story.diamonds==0,"ten stars pay 300 gold")
    g.ui.select_item("shop_unlock")
    check(port.gold==300,"once")
    for i in 10:story.stars[0][i]=7
    g.ui.select_item("shop_unlock")
    check(port.gold==300 and story.diamonds==6 and story.chests[0][0]==7,"thirty stars open the other two together")
    g.ui.select_item("shop_unlock")
    check(story.diamonds==6,"once as well")
    var total=[0,0]
    for tier in Coral.CHEST:
        for prize in tier:total[prize[0]]+=prize[1]*g.Coral.STAGES/10
    print("GRADES first wins pay %d and %d diamonds, all chests %d gold and %d diamonds"%[range(g.Coral.STAGES).reduce(func(a,i):return a+Coral.grade_gems(1,i),0),range(g.Coral.STAGES).reduce(func(a,i):return a+Coral.grade_gems(2,i),0),total[0],total[1]])

func keeping():
    clean()
    story.cleared=30
    story.elite[2]=1
    story.stars[0][4]=7
    story.stars[1][2]=3
    story.stars[2][1]=5
    story.chests[0][1]=3
    story.chests[2][0]=1
    port.path="user://grades_test_%d.cfg"%OS.get_process_id()
    check(port.save()==OK,"save")
    var kept=[story.stars.duplicate(true),story.chests.duplicate(true),story.elite.duplicate()]
    port.restore()
    check([port.coral.stars,port.coral.chests,port.coral.elite]==kept,"the save keeps tiers, stars and chests")
    var text=FileAccess.get_file_as_string(port.path)
    var mine=g.cloud.mine()
    var row={"cleared":mine.cleared,"voyages":mine.voyages,"stars":mine.stars,"text":text}
    check(JSON.parse_string(JSON.stringify(row)).text==text and g.cloud.score(JSON.parse_string(JSON.stringify(row)))==mine,"the cloud row carries the stars: %s"%mine)
    var own=port
    port.coral.stars[0][4]=0
    check(g.cloud.adopt(row),"the cloud save is taken")
    check([g.story_port.coral.stars,g.story_port.coral.chests,g.story_port.coral.elite]==kept,"and holds the same tiers, stars and chests")
    DirAccess.remove_absolute(ProjectSettings.globalize_path(own.path))
    port=g.story_port
    port.path=""
    story=port.coral

# The chart: tabs, the voyage it starts, where it opens afterwards, and the way back.
func chart():
    clean()
    story.cleared=12
    g.home()
    var ui=g.ui
    ui.select_item("chart")
    check(ui.grade==0,"the chart opens on the first tier")
    ui.select_item("stop4")
    ui.select_item("shop_bar2")
    ui.select_item("shop_depart")
    check(g.mode=="home","a shut tier does not sail")
    ui.select_item("shop_bar1")
    ui.select_item("shop_depart")
    check(g.mode=="play" and g.r.kind=="elite" and g.r.stop==4,"Elite sails from the chart")
    g.r.start=true
    g.fight(STEP)
    g.finish(true)
    ui.stage.close()
    ui.select_item("onward")
    check(g.mode=="play" and g.r.kind=="elite" and g.r.stop==5,"on to the next stage of the same tier")
    g.home()
    ui.select_item("chart")
    check(ui.grade==1 and ui.preview_stop==5 and ui.sea_index==0,"the chart comes back to that tier")
    ui.select_item("shop_stars")
    g.action("back")
    check(ui.sheet=="chart" and not ui.star_page,"back closes the chests first")
    g.action("back")
    check(ui.sheet=="","then the chart")
    ui.select_item("short")
    check(g.r.kind=="story" and g.r.stop==story.selected,"the port still sails the first tier")
    g.home()

# ---- a captain who leaves whatever is marked on the water, and picks up crates on a quiet moment
func screen(angle):
    var v=Vector2.from_angle(angle)
    return Vector2(v.x,v.y*sin(deg_to_rad(g.PITCH))).normalized()

func threat(p,t):
    var bad=0.
    var r=g.r
    for z in r.zones:
        if absf(z.end-t)<.14 and p.distance_to(z.p)<z.radius+.5:bad+=10.
        elif z.end>t and z.end<t+1.2 and p.distance_to(z.p)<z.radius+.5:bad+=.7
    for s in r.get("shades",[]):
        if p.distance_to(s.p+s.v*(t-r.time))<5.4:bad+=2.
    for m in r.get("mines_laid",[]):
        if m.p.distance_to(p)<g.foes.MINE_REACH+.7:bad+=5.
    if r.has("sea"):
        for s in r.sea.lanes:
            var q=(p-s.p).rotated(-s.dir)
            var hit=q.length()<s.span and absf(q.angle())<s.wide+.08 if s.has("wide") else q.x>-.5 and q.x<s.span+.5 and absf(q.y)<s.half+.5
            if hit and absf(s.end-t)<.14:bad+=10.
            elif hit and s.end>t and s.end<t+1.2:bad+=.7
        for s in r.sea.rings:
            if t>=s.go and absf(p.distance_to(s.p)-g.kings.reach_of(s,t))<.8 and not g.kings.in_gap(s,(p-s.p).angle()):bad+=8.
        for s in r.sea.walls:
            var q=(p-g.kings.wall_at(s,t)).rotated(-s.dir)
            if absf(q.y-s.gap)>s.open-.3 and q.x<8. and q.x>-1.:bad+=1.2 if absf(q.x)>.9 or t<s.go else 10.
        for f in r.sea.fields:
            if f.kind in ["fire","floe"] and p.distance_to(f.p)<f.radius+.4:bad+=3.
    if r.has("beam") and t<r.beam.until and p.distance_to(r.beam.p)<4.:bad+=3.
    bad+=preload("res://../tools/chart_eye.gd").peril(g,p,t)
    for e in g.enemies:
        if e.hp<=0:continue
        if e.has("shock_at") or e.rush>0.:
            var q=(p-e.p).rotated(-(e.strike_dir if e.has("strike_dir") else e.dir))
            if q.x>-1. and q.x<13. and absf(q.y)<e.size*2.3+1.4:bad+=5.
        if e.get("aim_until",0.)>r.time and e.has("lane_from"):
            var q=(p-e.lane_from).rotated(-e.lane_dir)
            if absf(t-e.aim_until-.3)<.4 and absf(q.y)<g.foes.LANE_HALF+.6 and q.x>0. and q.x<14.:bad+=5.
        if e.get("aim_at",0.)>r.time and absf(angle_difference(e.aim_dir,(p-e.p).angle()))<e.aim_wide+.12 and p.distance_to(e.p)<12.:bad+=2.
        var near=p.distance_to(e.p+e.v*(t-r.time))
        if near<e.size*2.3+2.:bad+=4.
        elif e.get("foe","")=="ray" and near<5.6:bad+=3.
        elif e.has("stare_at") and e.spot.distance_to(p)<g.foes.SIGHT and t>e.stare_at:bad+=3.
    for shot in g.shots:
        if not shot.good and p.distance_to(shot.p+shot.v*(t-r.time))<1.4:bad+=5.
    return bad

# The skill is the only thing a captain holds back: for a crowd, for a ruler close by, or for a hull that is going.
func worth_it():
    var near=0
    for e in g.enemies:
        if e.hp>0 and e.p.distance_to(g.player.p)<10.:near+=3 if e.boss else 1
    return near>=3 or near>0 and g.player.hp<g.player.max*.35

func helm():
    var me=g.player
    var quarry=null
    for e in g.enemies:
        if e.hp>0 and (quarry==null or (e.boss and not quarry.boss) or e.boss==quarry.boss and e.p.distance_to(me.p)<quarry.p.distance_to(me.p)):quarry=e
    var want=me.dir
    var box=null
    # Crates no longer make the guns stronger, and on Nightmare they mend nothing: only what lies on the way is worth fetching.
    for b in g.r.loot:
        if b.p.distance_to(me.p)<(5. if g.r.kind=="night" else 11.) and (box==null or b.p.distance_to(me.p)<box.p.distance_to(me.p)):box=b
    if box!=null and not g.r.boss:want=(box.p-me.p).angle()
    elif quarry!=null:
        var away=me.p-quarry.p
        var side=away.orthogonal().normalized()
        if side.dot(Vector2.from_angle(me.dir))<0.:side=-side
        want=(side+away.normalized()*(1. if away.length()<6.4 else (-.9 if away.length()>8.4 else 0.))).angle()
    var best=me.dir
    var low=INF
    for k in 16:
        var goal=want+k*TAU/16.
        var p=me.p
        var a=me.dir
        var cost=absf(angle_difference(goal,want))*.5
        # A bottle that tips: the bow belongs to the coming crest.
        if g.r.has("tilt") and not g.r.tilt.seen.has(0) and g.r.tilt.hit-g.r.time<1.9:cost+=maxf(0.,absf(angle_difference(goal,g.r.tilt.dir+PI))-.7)*9.
        for j in 10:
            a=rotate_toward(a,goal,me.turn_rate*1.5*.17)
            p+=Vector2.from_angle(a)*maxf(4.6,me.v.length())*.17
            cost+=threat(p,g.r.time+(j+1)*.17)*(1.-.05*j)
        if cost<low:
            low=cost
            best=goal
    return best

func proof(stop,hull,kind="night"):
    g.home()
    port.hull=hull
    port.tiers[hull]=5
    port.levels[hull]=80
    # The mirror sends a shell back every four seconds: what hard turns and close shaves used to do for a careful captain.
    port.kits[hull]=[0,3,4]
    port.extra[hull]=[0,1,0,3,1,1,1,9]
    port.grade.fill(3)
    port.arrow_grade=3
    port.prints.fill(0)
    # The free captain, who adds a tenth to the hull, and a weapon awakened by the weekly hunt.
    port.captains|=1
    port.captain=0
    port.cycle.awoken=32767
    g.sail(Coral.is_boss(stop),stop,kind)
    check(g.r.level_foe==stop+1+Coral.GRADE_LEVEL[Coral.grade_of(kind)] and g.r.level_me==80,"a level 80 ship against level %d"%g.r.level_foe)
    g.r.start=true
    var low=1.
    for i in int(560./STEP):
        if i%3==0:g.steer=screen(helm())
        if g.can_salvo() and worth_it():g.unleash()
        g.clock+=STEP
        g.fight(STEP)
        g.age_effects(STEP)
        low=minf(low,g.player.hp/float(g.player.max))
        if g.mode!="play":break
    var won=g.mode=="result" and g.r.won
    print("GRADES stage %d %s level %d %s in %3.0f s, lowest hull %d%%, sunk %d, crates %d"%[stop+1,kind,g.r.level_foe,"won " if won else "LOST",g.r.time,roundi(low*100),g.r.kills,g.r.boxes])
    return won

func run():
    seed(5)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=77
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    port=g.dock
    port.path=""
    story=port.coral
    opening()
    old_save()
    levels()
    star_rules()
    prizes()
    keeping()
    chart()
    if not "rules" in OS.get_cmdline_user_args():
        clean()
        story.cleared=g.Coral.STAGES
        story.elite.fill(1)
        var stops=Array(OS.get_environment("STOPS").split(",",false)).map(func(s):return int(s)) if OS.get_environment("STOPS") else [119,109,99,89,59,88]
        var hull=int(OS.get_environment("HULL")) if OS.get_environment("HULL") else 16
        var tries=int(OS.get_environment("RUNS")) if OS.get_environment("RUNS") else 10
        for stop in stops:
            var won=0
            for i in tries:
                seed(100+i)
                g.map_seed=77+13*i
                won+=int(proof(stop,hull,OS.get_environment("KIND") if OS.get_environment("KIND") else "night"))
                if won and not OS.get_environment("RUNS"):break
            check(won>0,"stage %d is not beaten on Nightmare"%(stop+1))
    print("GRADES failed=%d"%failed)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit(int(failed>0))
