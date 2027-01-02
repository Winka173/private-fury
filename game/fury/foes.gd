extends RefCounted
# The kinds every sea brings besides its own fleet. Each asks one thing of the steering thumb:
#   flyer    a shoal leaps across the bow               ease off or bear away, and let it pass ahead
#   croc     lies like a log, then snaps at what is     swing round to its tail, it turns slowly
#            before its snout
#   miner    crosses ahead and leaves a fence of mines  go round the end, or through a gap
#   volt     lets go a ball of lightning that follows   run straight at first, then turn hard across it
#   whaler   fires a harpoon down a marked lane         cross the lane, or the ship is held for a moment
#   breaker  lays a wall of floes along one side        turn to the other side, never into its wake
#   mortar   lobs three shells along your course        turn off the course, or come in close where it cannot fire
#   spitter  rains lava in a wide ring round itself     go in close to it, or stay far out
#   lantern  only its lamp shows from afar; its beam    sail the way the beam turns, or keep out of reach
#            sweeps round
#   ray      charges the water round itself             break off and run straight out of the ring, then come back
#   siren    draws the ship towards her rocks           point the bow away from her and hold it there
#   eel      dives along a line across the course       thread the gap between two humps
#   angler   hides under a crate that is its lure       leave that crate alone
#   comet    draws a circle round the ship              leave the circle before it closes
#   owl      shuts its eyes, then looks: whatever        let go of the helm and lie still while it looks, or be
#            moves is struck                             out of its sight
#   chime    rings its great bell: the sound runs out    steer for one of the two gaps
#            as a ring
#   paper    strikes the match it has for a mast and     cross its path, or let it pass; any hit sets it alight
#            runs down a line, burning
#   tin      fires a row of shells, one behind the       turn out of the row; then it stands still while its key
#            other, each a step nearer                   is wound
#   squid    throws three blots; where one lands the     keep out of the rings, steer round the puddles
#            sea holds on to a keel for a while
#   kite     draws a wind from itself over the ship and   leave the lane sideways; the wind pushes along it
#            sends three paper darts down it
# They only have hull. Which sea has which: FOES in fury/coral.gd. Models: tools/foes.py and tools/foes_sea.py.
# A new kind is an ordinary enemy of role 0 with "foe" set. combat.gd moves it, steer() says where to.
# New kinds go to the end: the place in the list is the place in both picture sheets and in the lessons.
const KINDS=["miner","whaler","mortar","ray","flyer","croc","volt","breaker","spitter","lantern","siren","eel","angler","comet","owl","chime","paper","tin","squid","kite"]
const NAME={"miner":"Tàu rải mìn","whaler":"Tàu săn cá voi","mortar":"Tàu súng cối","ray":"Cá đuối sét","flyer":"Đàn cá chuồn","croc":"Cá sấu hoang đảo",
    "volt":"Tàu cầu sét","breaker":"Tàu phá băng","spitter":"Cua núi lửa","lantern":"Thuyền đèn ma","siren":"Tiên cá hát","eel":"Lươn vực thẳm","angler":"Cá mồi câu","comet":"Sao chổi con","owl":"Cú trời","chime":"Tàu chuông mây","paper":"Thuyền giấy","tin":"Pháo hạm lên dây","squid":"Mực Tàu","kite":"Thuyền diều"}
# hp is a share of the hull of an ordinary gun ship of the same stage: between a raider (.75) and a large ship (1.55).
# No hull: a creature, drawn by rig() from art/titan_<kind>. from: the first stage it comes in, counted from 0, if that is not
# the first of its sea. wide: its attack takes a lot of water, so only one of these is about at a time.
const KIND={
    "miner":{"hull":"miner_1","size":.60,"hp":.85,"pace":5.,"helm":1.8,"like":"fort_1"},
    "whaler":{"hull":"whaler_1","size":.60,"hp":.95,"pace":3.6,"helm":1.7,"like":"saw_2"},
    "mortar":{"hull":"mortar_1","size":.68,"hp":1.35,"pace":2.3,"helm":1.2,"like":"fort_2","wide":true},
    "ray":{"hull":"","size":.82,"hp":1.1,"pace":4.6,"helm":2.3,"like":""},
    "flyer":{"hull":"","size":1.,"hp":.75,"pace":6.,"helm":3.,"like":"","from":3},
    "croc":{"hull":"","size":.72,"hp":1.,"pace":4.6,"helm":1.45,"like":""},
    "volt":{"hull":"volt_1","size":.62,"hp":1.,"pace":3.6,"helm":1.5,"like":"thunder_2","from":23,"wide":true},
    "breaker":{"hull":"breaker_1","size":.70,"hp":1.45,"pace":3.4,"helm":2.2,"like":"fort_2","from":33},
    "spitter":{"hull":"","size":.74,"hp":1.3,"pace":4.4,"helm":1.8,"like":"","from":43,"wide":true},
    "lantern":{"hull":"lantern_1","size":.64,"hp":.9,"pace":3.8,"helm":1.8,"like":"ghost_1","wide":true},
    "siren":{"hull":"","size":.92,"hp":1.3,"pace":3.4,"helm":1.2,"like":"","from":63,"wide":true},
    "eel":{"hull":"","size":.74,"hp":1.1,"pace":6.,"helm":2.6,"like":"","wide":true},
    "angler":{"hull":"","size":.78,"hp":1.2,"pace":3.2,"helm":1.8,"like":"","from":74},
    "comet":{"hull":"","size":.74,"hp":.9,"pace":6.4,"helm":3.,"like":"","wide":true},
    "owl":{"hull":"","size":.98,"hp":1.1,"pace":4.6,"helm":2.4,"like":"","wide":true},
    "chime":{"hull":"chime_1","size":.68,"hp":1.2,"pace":3.4,"helm":1.4,"like":"fort_2","from":92,"wide":true},
    "paper":{"hull":"paper_1","size":.72,"hp":.74,"pace":6.,"helm":2.6,"like":"wood_1"},
    "tin":{"hull":"tin_1","size":.68,"hp":1.25,"pace":5.2,"helm":1.6,"like":"fort_1","from":102},
    "squid":{"hull":"","size":.84,"hp":1.1,"pace":4.6,"helm":2.2,"like":"","wide":true},
    "kite":{"hull":"kite_1","size":.70,"hp":.95,"pace":5.6,"helm":2.2,"like":"wood_1","from":112,"wide":true}}
# Stern, bow and beam for fury/hulls.gd.
const FORM={"miner":[2.9,2.7,1.34],"whaler":[3.15,3.35,.92],"mortar":[2.68,2.66,1.48],"volt":[2.9,3.1,1.14],"breaker":[2.8,3.4,1.38],"lantern":[3.1,3.1,.86],"chime":[2.85,2.98,1.24],"paper":[2.6,2.6,1.15],"tin":[2.7,2.8,1.26],"kite":[2.7,2.7,1.62]}
const MINE_LIFE=11.
const MINE_ARM=1.1
const MINE_REACH=1.5
const MINE_MOST=12
const LANE=16.
const AIM=1.4
const LANE_HALF=.95
const SHAFT=24.
const RING=5.8
const CHARGE=1.7
const LEAP_AIM=1.25
const LEAP_HALF=1.8
const LEAP_PACE=13.
const BITE=1.25
const BITE_REACH=6.3
const BITE_WIDE=.64
const LOAD=1.1
const ORB_LIFE=6.
const ORB_REACH=1.3
const ORB_PACE=4.5
const ORB_TURN=1.1
const FLOE_LIFE=9.
const FLOE_ARM=.8
const FLOE_REACH=1.35
const FLOE_MOST=10
const SPIT=2.
const SPIT_IN=3.9
const SPIT_OUT=7.4
const WARM=1.25
const SWEEP=3.
const BEAM=7.2
const BEAM_HALF=.62
const BEAM_TURN=.95
const SONG=3.1
const TEETH=4.2
const PULL=2.9
const COIL=1.3
const COIL_PACE=9.
const COIL_STEP=4.3
const COIL_REACH=1.5
const SNAP=.95
const MAW=2.9
const LOOP=3.2
const HALO=5.
const LIDS=1.5
const STARE=1.25
const SIGHT=7.6
const STIR=2.5        # slower than this counts as lying still; half a second after the helm is let go
const TOLL=1.65
const STRIKE_ON=1.25    # the match flares, then it runs
const BURN_PACE=10.5
const BURN_HALF=1.05
const ROW=5            # shells in a row, a beat apart
const ROW_WARN=1.40
const ROW_BEAT=.30
const REWIND=2.9
const SQUIRT=1.35      # a blot in the air
const BLOTS=3
const PUDDLE=5.2       # seconds the ink stays
const DRAW=1.7        # the wind is being drawn
const GALE=3.1         # and blows
const GALE_PUSH=3.3
const GALE_HALF=2.3
const DART_PACE=16.

# --- who comes ----------------------------------------------------------------
# Two waves in five bring one of these, one in five in the first sea. Everything else keeps its old order.
func pick(g):
    var r=g.r
    var zone=clampi(int(r.zone),0,g.Coral.FOES.size()-1)
    var list=g.Coral.FOES[zone].filter(func(k):return r.stop<0 or r.stop>=KIND[k].get("from",0)) if r.kind!="demo" else []
    var beat=r.wave_index%5
    if list.is_empty() or beat!=4 and (beat!=2 or zone==0):return ""
    var turn=int(r.wave_index/5) if zone==0 else int(r.wave_index/5)*2+int(beat==4)
    var kind=list[(turn+maxi(0,r.stop)%10)%list.size()]
    # The stage that shows a kind for the first time opens with it.
    for k in list:
        if r.stop>=0 and KIND[k].get("from",-1)==r.stop and turn<1:kind=k
    var same=0
    var others=0
    for e in g.enemies:
        if e.hp<=0 or not e.has("foe"):continue
        others+=1
        if e.foe==kind:same+=1
        if KIND[kind].has("wide") and KIND[e.foe].has("wide"):same+=2
    return kind if same<2 and others<3 else ""

func send(g,kind,from):
    var e=g.deploy(0,from)
    var spec=KIND[kind]
    e.foe=kind
    e.size=spec.size
    e.pace=spec.pace
    e.helm=spec.helm
    e.max=roundi(e.max*spec.hp)
    e.hp=e.max
    e.next=g.r.time+2.2
    if spec.hull=="":
        e.model="beast_"+kind
        e.surfaced_at=g.r.time
    elif g.r.zone==5:e.ambush_until=g.r.time+2.25
    if not g.r.has("foes_met"):g.r.foes_met=[]
    if kind not in g.r.foes_met:
        g.r.foes_met.append(kind)
        g.say(NAME[kind])
    return e

# --- where it goes --------------------------------------------------------------
func steer(g,e,dir,distance,side,_wish):
    var p=g.player.p
    var course=Vector2.from_angle(g.player.dir)
    match e.foe:
        "miner":
            # To and fro across the bow, drawing a fence of mines. Once passed it overhauls the ship out on the beam, in plain
            # sight, and only then turns across again.
            var way=overhaul(g,e,10.5,5.6)
            if way!=Vector2.ZERO:
                e.erase("tack")
                e.next=maxf(e.next,g.r.time+.6)
                return way
            # Crossing, it keeps its place ahead, so a whole row of mines lies before the bow.
            e.pace=clampf(g.player.v.length()+1.4,KIND.miner.pace,8.)
            var local=(e.p-p).rotated(-g.player.dir)
            var on=clampf((g.player.v.length()+(8.-local.x)*.8)/e.pace,-.3,.88)
            if not e.has("tack") or local.y*e.tack>4.6:e.tack=-1. if local.y>0. else 1.
            return Vector2(on,sqrt(1.-on*on)*e.tack).rotated(g.player.dir)
        "whaler":
            if e.get("aim_until",0.)>g.r.time:return Vector2.from_angle(e.lane_dir)
            return ahead(g,e,5.5,7.6)
        "mortar":
            if e.get("recoil",0.)>g.r.time:return Vector2.from_angle(e.dir)
            return perch(g,e,10.6)
        "ray":
            if e.get("spark_at",0.)>g.r.time:return Vector2.from_angle(e.dir)
            if e.get("spent",0.)>g.r.time:
                e.pace=2.2
                return dir.orthogonal()*side-dir*.55
            e.pace=6.4 if distance>4. else KIND.ray.pace
            return e.p.direction_to(p+g.player.v*.35)
        "flyer":
            if e.get("leap_until",0.)>g.r.time:return Vector2.from_angle(e.lane_dir)
            var local=(e.p-p).rotated(-g.player.dir)
            e.pace=clampf(g.player.v.length()+2.8,KIND.flyer.pace,9.8)
            return p+g.player.v*.6+Vector2(4.5,6.2 if local.y>0. else -6.2).rotated(g.player.dir)-e.p
        "croc":
            if e.get("bite_at",0.)>g.r.time:return Vector2.from_angle(e.bite_dir)
            # After a snap it lies still for a moment with its mouth shut.
            e.pace=.5 if e.get("spent",0.)>g.r.time else KIND.croc.pace
            return dir
        "volt":
            return ahead(g,e,9.,9.)
        "breaker":return skirt(g,e)
        "spitter":
            keep_up(g,e,9.5)
            return dir if distance>6.2 else dir.orthogonal()*side-dir*clampf((5.2-distance)*.6,-.3,.8)
        "lantern":
            if e.get("sweep_until",0.)>g.r.time:return Vector2.from_angle(e.dir)
            return ahead(g,e,4.5,5.6)
        "siren":
            e.pace=KIND.siren.pace if distance>6.5 else .9
            return dir
        "eel":
            if e.get("lane_until",0.)>g.r.time:return Vector2.from_angle(e.lane_dir)
            return ahead(g,e,9.,8.5)
        "angler":return lurk(g,e,dir)
        "comet":
            return ahead(g,e,4.,6.)
        "owl":
            if e.has("stare_at"):return Vector2.from_angle(e.dir)
            return ahead(g,e,4.5,5.4)
        "chime":
            if e.has("toll_at"):return Vector2.from_angle(e.dir)
            return ahead(g,e,5.,7.4)
        "paper":
            if e.get("leap_until",0.)>g.r.time:return Vector2.from_angle(e.lane_dir)
            return ahead(g,e,5.,6.4)
        "tin":
            if e.get("rewind",0.)>g.r.time or e.get("row_until",0.)>g.r.time:return Vector2.from_angle(e.dir)
            return ahead(g,e,6.5,6.8)
        "squid":
            keep_up(g,e,9.5)
            if e.has("squirt_at"):return Vector2.from_angle(e.dir)
            return dir if distance>7. else dir.orthogonal()*side-dir*clampf((6.-distance)*.6,-.3,.9)
        "kite":
            if e.has("gale_at"):return Vector2.from_angle(e.dir)
            return ahead(g,e,6.,7.2)
    return dir

# The ship is faster than most of them. Whoever has dropped this far back may use everything it has.
func keep_up(g,e,far):
    var base=KIND[e.foe].pace
    e.pace=clampf(g.player.v.length()+1.6,base,8.8) if e.p.distance_to(g.player.p)>far else base

# Left behind, it comes up again out on the beam, in plain sight, and only then goes back to its work. Zero: it is ahead.
func overhaul(g,e,far,wide):
    var local=(e.p-g.player.p).rotated(-g.player.dir)
    if local.x>far:e.behind=false
    elif local.x<.5:e.behind=true
    if not e.get("behind",false):return Vector2.ZERO
    e.pace=clampf(g.player.v.length()+2.6,KIND[e.foe].pace,9.6)
    return Vector2(1.,clampf(((wide if local.y>0. else -wide)-local.y)*.2,-.6,.6)).rotated(g.player.dir)

func ahead(g,e,far,reach):
    var way=overhaul(g,e,far,5.2)
    if way!=Vector2.ZERO:return way
    keep_up(g,e,reach+2.)
    # It gives way only slowly, so the ship has it before the bow for a while.
    e.pace=maxf(e.pace,g.player.v.length()*.86)
    return perch(g,e,reach)

# The icebreaker sails the ship's own course, slower, close along one side; then wide round the stern and up the other side.
func skirt(g,e):
    var local=(e.p-g.player.p).rotated(-g.player.dir)
    if not e.has("flank"):
        e.flank=1. if local.y>0. else -1.
        e.around=local.x<4.
    if not e.around and local.x<-5.:
        e.around=true
        e.flank=-e.flank
    elif e.around and local.x>6.6:e.around=false
    e.pace=clampf(g.player.v.length()+2.8,5.,9.8) if e.around else clampf(g.player.v.length()*.5,2.4,3.6)
    var goal=Vector2(local.x+3.,e.flank*(6.8 if local.x<4. else 5.)) if e.around else Vector2(local.x+4.,e.flank*3.9)
    return (goal-local).rotated(g.player.dir)

# The angler: under water to a place ahead, then still below its lure, then up and hunting for a moment.
func lurk(g,e,dir):
    var local=(e.p-g.player.p).rotated(-g.player.dir)
    match e.get("state","show"):
        "swim":
            e.pace=9.6
            # Off to one side: who sails on passes it by, who wants the crate does not.
            return (Vector2(11.,6.2 if local.y>0. else -6.2)-local).rotated(g.player.dir)
        "bait","snap":
            e.pace=.3
            return e.p.direction_to(g.player.p)
    e.pace=KIND.angler.pace
    return dir

# What a tall phone shows round the ship, with a mast's height to spare.
func in_view(gap):return absf(gap.x)<8. and gap.y>-15. and gap.y<14.

# A place to shoot from that the tall screen shows: above or below the ship rather than far out on the beam.
func perch(g,e,reach):
    var off=e.p-g.player.p
    var x=clampf(off.x,-4.2,4.2)
    var goal=g.player.p+g.player.v*.5+Vector2(x,(-1. if off.y<2. else 1.)*sqrt(reach*reach-x*x))
    var way=goal-e.p
    if way.length()>1.6:return way
    return way*.4+Vector2.from_angle(e.dir)

# --- what it does ----------------------------------------------------------------
func tick(g,e):
    if e.hp<=0 or e.ice>0. or e.get("approaching",false) or g.buff("freeze"):return
    var r=g.r
    var gap=e.p-g.player.p
    var away=gap.length()
    # What ran under or over the ship becomes solid again only once it is clear of it. Otherwise it would throw the ship.
    if e.get("fade",0.)>0. and away>3.5 and not (e.has("loop") or maxf(e.get("leap_until",0.),e.get("lane_until",0.))>r.time or e.get("state","show")!="show"):e.fade=0.
    match e.foe:
        "miner":
            var local=gap.rotated(-g.player.dir)
            if e.get("behind",false):return
            # Only ahead of the bow: a mine astern of the ship asks nothing of anyone.
            if r.time<e.next or away>13. or local.x<3.4 or absf(local.y)>6.:return
            e.next=r.time+1.55
            lay(g,e)
        "whaler":
            if e.get("aim_until",0.)>0.:
                if r.time<e.aim_until:return
                e.aim_until=0.
                e.next=r.time+3.4
                loose(g,e)
            elif r.time>=e.next and away<13. and away>3.2:
                # The lane lies where the ship will be if it holds its course.
                var goal=meet(g,e.p,AIM,SHAFT)
                # No shot at a ship that will be out of reach of the line.
                if goal.distance_to(e.p)>LANE-1.5:return
                e.lane_dir=e.p.direction_to(goal).angle()
                e.lane_from=e.p
                e.aim_until=r.time+AIM
                e.wind_up=e.aim_until
                e.still_until=e.aim_until
                g.powder.at(g,"rope",e.p,2.,.8)
        "mortar":
            if r.time<e.next or away>15. or away<6.:return
            e.next=r.time+6.2
            e.recoil=r.time+.8
            e.wind_up=r.time+.3
            var aside=g.player.v.orthogonal().normalized()
            for i in 3:
                var wait=1.75+.45*i
                var at=g.player.p+g.player.v*wait*.86+aside*g.rng.randf_range(-.5,.5)
                g.danger(at,2.,wait,26)
                r.zones[-1].merge({"shell":"shell%d_%d"%[e.id,i],"from":e.p+Vector2.from_angle(e.dir)*e.size*.6})
            g.powder.at(g,"thump",e.p,2.,.8)
            g.effect(e.p+Vector2.from_angle(e.dir)*e.size*.7,"gun")
            g.effects[-1].merge({"axis":Vector2.from_angle(e.dir),"enemy":true,"pitch":.7})
        "ray":
            if e.has("spark_at"):
                if r.time<e.spark_at:return
                e.erase("spark_at")
                e.spent=r.time+2.4
                e.next=r.time+3.4
                discharge(g,e)
            elif r.time>=e.next and away<4.3:
                e.spark_at=r.time+CHARGE
                e.wind_up=e.spark_at
                e.still_until=e.spark_at
                e.spot=e.p
                g.danger(e.p,RING,CHARGE,28)
                r.zones[-1].owner=e.id
                g.powder.at(g,"charge",e.p,0.,1.25)
        "flyer":
            if e.get("leap_until",0.)>r.time:
                if r.time<e.aim_until:return
                if not e.leaping:
                    e.leaping=true
                    e.fade=1.
                    e.pace=LEAP_PACE
                    e.v=Vector2.from_angle(e.lane_dir)*LEAP_PACE
                    g.powder.at(g,"splash",e.p,3.,1.3)
                var axis=Vector2.from_angle(e.lane_dir)
                var run=(r.time-e.aim_until)*LEAP_PACE
                e.p=g.constrain(e.lane_from+axis*run,.6)
                e.dir=e.lane_dir
                var local=(g.player.p-e.lane_from).rotated(-e.lane_dir)
                if not e.leapt and local.x>0. and local.x<e.lane_span and absf(local.x-run)<2.2 and absf(local.y)<LEAP_HALF:
                    e.leapt=true
                    g.damage(12.,g.player.p,Vector2.from_angle(e.lane_dir))
                    g.powder.at(g,"wood",g.player.p,0.,1.3)
            elif e.get("leaping",false):
                e.leaping=false
                e.next=r.time+4.4
                g.effect(e.p,"splash")
            elif r.time>=e.next and away<11. and away>4.:
                var goal=meet(g,e.p,LEAP_AIM,LEAP_PACE)
                var reach=goal.distance_to(e.p)
                # Across the course, not along it, and no longer than the screen is wide.
                if reach>10. or absf(e.p.direction_to(goal).dot(Vector2.from_angle(g.player.dir)))>.86:return
                aim(g,e,goal,LEAP_AIM,reach+4.,LEAP_HALF)
                e.leap_until=e.aim_until+(reach+4.)/LEAP_PACE
                e.leapt=false
                e.leaping=false
                g.powder.at(g,"splash",e.p,0.,1.5)
        "croc":
            if e.has("bite_at"):
                if r.time<e.bite_at:return
                e.erase("bite_at")
                e.spent=r.time+1.2
                e.next=r.time+2.
                e.snapped=r.time
                e.v=Vector2.from_angle(e.bite_dir)*11.
                g.effect(e.p+Vector2.from_angle(e.bite_dir)*2.6,"splash")
                g.powder.at(g,"snap",e.p,4.,.6)
                g.powder.at(g,"splash_big",e.p,-2.)
                var local=(g.player.p-e.bite_from).rotated(-e.bite_dir)
                if local.length()<BITE_REACH and absf(local.angle())<BITE_WIDE:g.damage(24.,g.player.p,Vector2.from_angle(e.bite_dir))
            elif r.time>=e.next and away<8.5:
                # It snaps at where the ship is going, but only at what lies before its snout.
                var to=later(g,BITE)-e.p
                var goal=to.angle()
                if to.length()>BITE_REACH-.4 or absf(angle_difference(e.dir,goal))>1.:return
                e.bite_at=r.time+BITE
                e.bite_dir=goal
                e.bite_from=e.p
                e.wind_up=e.bite_at
                e.still_until=e.bite_at
                g.powder.at(g,"creak",e.p,4.,.7)
        "volt":
            if e.has("load_at"):
                if r.time<e.load_at:return
                e.erase("load_at")
                e.next=r.time+6.6
                if not r.has("orbs"):r.orbs=[]
                r.orb_count=r.get("orb_count",0)+1
                r.orbs.append({"p":e.p+e.p.direction_to(g.player.p)*1.6,"dir":e.p.direction_to(meet(g,e.p,.4,ORB_PACE)).angle(),"born":r.time,"id":e.id,"key":"orb%d"%r.orb_count})
                g.powder.at(g,"thunder",e.p,-5.,1.6)
            elif r.time>=e.next and away<13. and away>6. and not e.get("behind",false):
                e.load_at=r.time+LOAD
                e.wind_up=e.load_at
                g.powder.at(g,"charge",e.p,0.,1.5)
        "breaker":
            if e.get("around",true) or away>12. or r.time<e.next:return
            if not r.has("floes"):r.floes=[]
            if r.floes.size()>=FLOE_MOST:return
            var at=e.p-Vector2.from_angle(e.dir)*e.size*3.2
            if r.floes.any(func(f):return f.p.distance_squared_to(at)<5.6):return
            r.floe_count=r.get("floe_count",0)+1
            r.floes.append({"p":at,"born":r.time,"key":"floe%d"%r.floe_count})
            g.powder.at(g,"snap",at,-3.,.6)
        "spitter":
            if e.has("spit_at"):
                if r.time<e.spit_at:return
                e.erase("spit_at")
                e.next=r.time+4.4
                var reach=g.player.p.distance_to(e.spot)
                for i in 9:g.effect(e.spot+Vector2.from_angle(TAU*i/9.+e.id)*lerpf(SPIT_IN+1.,SPIT_OUT-.8,fposmod(i*.618,1.)),"burst" if i%3==0 else "spout")
                for i in 9:g.effects[-1-i].look="crash"
                g.powder.at(g,"boom",e.spot,-3.,1.1)
                if reach>SPIT_IN and reach<SPIT_OUT:g.damage(26.,g.player.p,e.spot.direction_to(g.player.p))
            elif r.time>=e.next and away<8.:
                e.spit_at=r.time+SPIT
                e.wind_up=e.spit_at
                e.still_until=e.spit_at
                e.spot=e.p
                g.powder.at(g,"thump",e.p,3.,.6)
        "lantern":
            if e.get("sweep_until",0.)>0.:
                if r.time>=e.sweep_until:
                    e.sweep_until=0.
                    e.next=r.time+3.6
                elif r.time>=e.sweep_go and not e.swept:
                    var local=(g.player.p-e.p).rotated(-beam(r,e))
                    if local.x>.5 and local.x<BEAM and absf(local.y)<BEAM_HALF:
                        e.swept=true
                        g.damage(25.,g.player.p,g.player.p.direction_to(e.p).orthogonal())
            elif r.time>=e.next and away<6.8:
                # The beam starts ahead of the ship and comes to meet it. Put about and sail before it, or get out of its reach.
                var to=-gap
                var way=signf(to.cross(g.player.v))
                e.spin=-way if way!=0. else 1.
                e.sweep_from=to.angle()-e.spin*1.9
                e.sweep_go=r.time+WARM
                e.sweep_until=e.sweep_go+SWEEP
                e.still_until=e.sweep_until
                e.wind_up=e.sweep_go
                e.swept=false
                g.powder.at(g,"charge",e.p,-2.,.7)
        "siren":
            if e.has("song_at"):
                if r.time<e.song_at:return
                e.erase("song_at")
                e.next=r.time+4.6
                for i in 6:g.effect(e.p+Vector2.from_angle(TAU*i/6.)*TEETH*.75,"spout")
                g.powder.at(g,"splash_big",e.p,2.)
                if away<TEETH:g.damage(30.,g.player.p,-gap/maxf(.1,away))
            elif r.time>=e.next and away<8.4:
                e.song_at=r.time+SONG
                e.wind_up=e.song_at
                e.still_until=e.song_at
                g.powder.at(g,"dolphin",e.p,5.,.55)
        "eel":
            if e.get("lane_until",0.)>0.:
                if r.time>=e.lane_until:
                    e.lane_until=0.
                    e.next=r.time+3.6
                elif r.time>=e.lane_go:
                    e.fade=1.
                    e.pace=COIL_PACE
                    e.dir=e.lane_dir
                    e.p=g.constrain(e.lane_from+Vector2.from_angle(e.lane_dir)*COIL_PACE*(r.time-e.lane_go),.8)
            elif r.time>=e.next and away<11. and away>3.5:
                var goal=meet(g,e.p,COIL,COIL_PACE)
                var reach=goal.distance_to(e.p)
                if reach>11. or absf(e.p.direction_to(goal).dot(Vector2.from_angle(g.player.dir)))>.9:return
                e.lane_from=e.p
                e.lane_dir=e.p.direction_to(goal).angle()
                e.lane_go=r.time+COIL
                e.still_until=e.lane_go
                e.wind_up=e.lane_go
                e.lane_until=e.lane_go+(reach+COIL_STEP*1.5)/COIL_PACE
                # One hump where the ship will be, the others at even steps before and behind it.
                var at=fposmod(reach,COIL_STEP)
                if at<1.6:at+=COIL_STEP
                e.coil_at=at
                while at<reach+COIL_STEP*1.4:
                    g.danger(e.p+Vector2.from_angle(e.lane_dir)*at,COIL_REACH,COIL+at/COIL_PACE,26)
                    r.zones[-1].owner=e.id
                    at+=COIL_STEP
                g.powder.at(g,"groan",e.p,2.,1.3)
        "angler":trap(g,e,gap,away)
        "owl":
            if e.has("stare_at"):
                if r.time<e.stare_at:return
                if not e.get("looked",false):
                    e.looked=true
                    g.signal_wave(e.p,SIGHT*.8,"ffe27a")
                    g.powder.at(g,"charge",e.p,-2.,1.9)
                if r.time<e.stare_at+STARE:
                    # Only what moves is seen. Once is enough.
                    if e.get("struck",false) or e.spot.distance_to(g.player.p)>SIGHT or g.player.v.length()<STIR or r.time<e.stare_at+.12:return
                    e.struck=true
                    for side in [-.25,.25]:r.links.append([e.p+Vector2.from_angle(e.dir+side)*.9,g.player.p,r.time+.24])
                    g.effect(g.player.p,"burst")
                    g.powder.at(g,"thunder",g.player.p,-5.,1.7)
                    g.damage(25.,g.player.p,e.p.direction_to(g.player.p))
                    return
                for key in ["stare_at","looked","struck"]:e.erase(key)
                e.next=r.time+4.6
            elif r.time>=e.next and away<SIGHT-1.4 and in_view(gap):
                e.stare_at=r.time+LIDS
                e.wind_up=e.stare_at
                e.still_until=e.stare_at+STARE
                e.spot=e.p
                g.powder.at(g,"rope",e.p,-2.,1.5)
        "chime":
            if e.has("toll_at"):
                if r.time<e.toll_at:return
                e.erase("toll_at")
                e.tolled=r.time
                e.next=r.time+4.8
                g.signal_wave(e.p,4.,"ffd6ea")
                g.powder.at(g,"metal",e.p,5.,.42)
            elif r.time>=e.next and away<10. and away>3.4 and in_view(gap):
                e.toll_at=r.time+TOLL
                e.wind_up=e.toll_at
                e.still_until=e.toll_at
                # One of the gaps lies a little to the side of where the ship is going.
                var open=e.p.direction_to(later(g,TOLL+.6)).angle()+(.72 if g.rng.randf()<.5 else -.72)
                var ring=g.kings.ring(g,e.p,open,.46,6.4,TOLL,24.,Color("ffb3dd"))
                ring.owner=e.id
                ring.until=ring.go+2.
                g.powder.at(g,"rope",e.p,2.,.7)
        "paper":
            # Paper burns. The first hit sets it alight, and then it has seconds.
            if e.hp<e.max and not e.has("alight"):
                e.alight=r.time
                e.lick=r.time
                g.powder.at(g,"sail",e.p,0.,1.7)
            if e.has("alight") and r.time>=e.lick:
                e.lick=r.time+.35
                flame(g,e,1.)
                g.hit(e,maxf(1.,e.max*.045))
                if e.hp<=0:return
            if e.get("leap_until",0.)>r.time:
                if r.time<e.aim_until:return
                if not e.leaping:
                    e.leaping=true
                    e.pace=BURN_PACE
                    e.v=Vector2.from_angle(e.lane_dir)*BURN_PACE
                    # It goes through, not against: the fire is the blow, its paper hull is none.
                    e.hull_at=e.leap_until+.2
                    g.powder.at(g,"sail",e.p,1.,1.5)
                var axis=Vector2.from_angle(e.lane_dir)
                var run=(r.time-e.aim_until)*BURN_PACE
                e.p=g.constrain(e.lane_from+axis*run,.6)
                e.dir=e.lane_dir
                if r.time>=e.get("trail_at",0.):
                    e.trail_at=r.time+.16
                    flame(g,e,1.4)
                var local=(g.player.p-e.lane_from).rotated(-e.lane_dir)
                if not e.leapt and local.x>0. and local.x<e.lane_span and absf(local.x-run)<1.9 and absf(local.y)<BURN_HALF+.25:
                    e.leapt=true
                    g.damage(22.,g.player.p,axis)
                    g.effect(g.player.p,"burst")
            elif e.get("leaping",false):
                e.leaping=false
                e.next=r.time+3.8
                e.pace=KIND.paper.pace
                e.alight=e.get("alight",r.time)
                e.lick=e.get("lick",r.time)
            elif r.time>=e.next and away<11. and away>3.6:
                var goal=meet(g,e.p,STRIKE_ON,BURN_PACE)
                var reach=goal.distance_to(e.p)
                if reach>10.5:return
                aim(g,e,goal,STRIKE_ON,reach+4.5,BURN_HALF)
                e.leap_until=e.aim_until+(reach+4.5)/BURN_PACE
                e.leapt=false
                e.leaping=false
                g.powder.at(g,"scrape",e.p,2.,1.9)
        "tin":
            if e.get("rewind",0.)>r.time:
                if r.time>=e.get("click_at",0.):
                    e.click_at=r.time+.24
                    g.powder.at(g,"metal",e.p,-9.,1.9)
                return
            if e.get("row_until",0.)>r.time:
                while e.shot<ROW and r.time>=e.row_at+ROW_BEAT*e.shot:
                    g.effect(e.p+Vector2.from_angle(e.dir)*e.size*2.1,"gun")
                    g.effects[-1].merge({"axis":Vector2.from_angle(e.dir),"enemy":true,"pitch":1.3})
                    e.shot+=1
                return
            if e.has("row_at"):
                # The spring has run down.
                e.erase("row_at")
                e.rewind=r.time+REWIND
                e.still_until=e.rewind
                e.next=e.rewind+1.6
                g.effect(e.p,"heal","Hết cót")
                return
            if r.time>=e.next and away<12. and away>4.5 and in_view(gap):
                var goal=later(g,ROW_WARN+.15+ROW_BEAT*(ROW/2))
                var axis=e.p.direction_to(goal)
                var far=e.p.distance_to(goal)
                e.row_at=r.time+.15
                e.row_until=r.time+.15+ROW_BEAT*ROW+.2
                e.still_until=e.row_until
                e.wind_up=e.row_at
                e.shot=0
                for i in ROW:
                    var wait=ROW_WARN+.15+ROW_BEAT*i
                    g.danger(e.p+axis*(far-5.4+2.7*i),1.55,wait,22)
                    r.zones[-1].merge({"shell":"tin%d_%d"%[e.id,i],"from":e.p+axis*1.4,"owner":e.id})
                g.powder.at(g,"thump",e.p,0.,1.3)
        "squid":
            if e.has("squirt_at"):
                if r.time<e.squirt_at:return
                e.erase("squirt_at")
                e.next=r.time+3.9
                g.effect(e.p,"splash")
                g.powder.at(g,"splash_big",e.p,-6.,1.5)
            elif r.time>=e.next and away<11.5 and in_view(gap):
                # It fills itself up, leans back, and lets go: one blot at the ship, one ahead of it and one beside. The other side is open.
                e.squirt_at=r.time+.55
                e.wind_up=e.squirt_at
                var side=1. if g.rng.randf()<.5 else -1.
                e.still_until=e.squirt_at+.25
                var way=Vector2.from_angle(g.player.v.angle() if g.player.v.length()>1. else g.player.dir)
                for i in BLOTS:
                    var goal=later(g,.55+SQUIRT)+way*[0.,3.2,1.4][i]+way.orthogonal()*[0.,-.5,3.3][i]*side
                    g.danger(goal,1.7,.55+SQUIRT+.14*i,17)
                    r.zones[-1].merge({"blot":true,"from":e.p-Vector2.from_angle(e.dir)*.9*e.size,"fly":SQUIRT,"side":0.,"owner":e.id})
        "kite":
            if e.has("gale_at"):
                var axis=Vector2.from_angle(e.lane_dir)
                if r.time<e.gale_at:return
                if r.time>e.gale_at+GALE:
                    e.erase("gale_at")
                    e.next=r.time+3.4
                    return
                var local=(g.player.p-e.lane_from).rotated(-e.lane_dir)
                for i in 3:
                    var run=(r.time-e.gale_at-.15-.32*i)*DART_PACE
                    if run<0. or run>e.lane_span or e.darts[i]:continue
                    if absf(local.x-run)<1.5 and absf(local.y-dart_off(e,i))<1.3:
                        e.darts[i]=true
                        g.damage(13.,g.player.p,axis)
                        g.effect(g.player.p,"hit")
            elif r.time>=e.next and away<11.5 and away>2.8 and in_view(gap):
                # Where the first dart and the ship will meet, with the wind already under her.
                var flight=away/DART_PACE
                var meet=g.player.p
                for i in 4:
                    meet=later(g,DRAW+.15+flight)+e.p.direction_to(meet)*GALE_PUSH*.7*flight
                    flight=minf(1.,e.p.distance_to(meet)/DART_PACE)
                # Out of reach: it sails on until it has her in front.
                if e.p.distance_to(meet)>17.5:return
                aim(g,e,meet,DRAW,19.,GALE_HALF)
                e.gale_at=e.aim_until
                # The wind itself is one of the sheet: it carries everything that lies in it.
                g.kings.map.desk(g).winds.append({"p":e.p,"dir":e.lane_dir,"span":e.lane_span,"half":GALE_HALF,"born":r.time,"go":e.gale_at,"end":e.gale_at+GALE,"push":GALE_PUSH})
                e.still_until=e.gale_at+GALE*.5
                e.darts=[false,false,false]
                g.powder.at(g,"scrape",e.p,-4.,1.6)
        "comet":
            if e.has("loop"):
                var l=e.loop
                var age=r.time-l.born
                l.p=l.from+l.v*age
                if age>=LOOP:
                    e.erase("loop")
                    e.next=r.time+4.2
                    g.signal_wave(l.p,HALO,"ffe27a")
                    for i in 7:g.effect(l.p+(Vector2.from_angle(TAU*i/6.)*HALO*.6 if i<6 else Vector2.ZERO),"burst" if i%2==0 else "spout")
                    g.powder.at(g,"thunder",l.p,-3.,1.5)
                    if g.player.p.distance_to(l.p)<HALO:g.damage(28.,g.player.p,l.p.direction_to(g.player.p))
                    return
                var turn=l.start+l.spin*TAU*age/LOOP
                e.p=l.p+Vector2.from_angle(turn)*lerpf(l.reach,HALO,smoothstep(0.,.5,age))
                e.dir=turn+l.spin*PI*.5
                e.v=Vector2.from_angle(e.dir)*4.
            elif r.time>=e.next and away<8.6:
                # It rides along with the course the ship holds right now. Whoever changes course sails out of it.
                var from=g.player.p+Vector2.from_angle(g.player.dir)*3.2
                e.loop={"from":from,"p":from,"v":g.player.v*.72,"born":r.time,"start":from.direction_to(e.p).angle(),"reach":clampf(from.distance_to(e.p),2.,9.),"spin":1. if e.id%2 else -1.}
                e.wind_up=r.time+LOOP
                e.fade=1.
                g.powder.at(g,"dash",e.p,4.,.7)

# Where the ship will be when something that waits and then runs this fast gets there.
func meet(g,from,wait,pace):
    var goal=g.player.p
    for i in 3:goal=later(g,wait+from.distance_to(goal)/pace)
    return goal

# The place of the ship after some time, if the helm stays as it is.
func later(g,t):
    return g.player.p+g.player.v.rotated(clampf(g.player.get("yaw",0.)*t*.5,-.9,.9))*t

func aim(g,e,goal,wait,span,half):
    e.lane_dir=e.p.direction_to(goal).angle()
    e.lane_from=e.p
    e.lane_span=span
    e.lane_half=half
    e.aim_until=g.r.time+wait
    e.aim_wait=wait
    e.wind_up=e.aim_until
    e.still_until=e.aim_until

func beam(r,e):return e.sweep_from+e.spin*BEAM_TURN*maxf(0.,r.time-e.sweep_go)
func bait(e):return e.p+Vector2.from_angle(e.dir)*e.size*3.35

func trap(g,e,gap,away):
    var r=g.r
    if not e.has("state"):dive(g,e)
    var local=gap.rotated(-g.player.dir)
    match e.state:
        "swim":
            if away<13. and absf(local.y)>4.6 and absf(local.y)<7.6 and (local.x>9.5 or local.x>6. and r.time>e.since+3.):
                e.state="bait"
                e.since=r.time
                e.dir=gap.angle()+PI
                g.effect(bait(e),"splash")
        "bait":
            # Out of reach behind the ship: it goes ahead again.
            if local.x<-1. and away>7.5 or r.time>e.since+9. and away>7.:dive(g,e)
            elif bait(e).distance_to(g.player.p)<3.7 and r.time>e.since+.5:
                e.state="snap"
                e.since=r.time
                e.spot=bait(e)+(g.player.p+g.player.v*SNAP-bait(e)).limit_length(1.3)
                e.wind_up=r.time+SNAP
                g.powder.at(g,"groan",e.p,4.,.8)
        "snap":
            if r.time<e.since+SNAP:return
            e.state="show"
            e.since=r.time
            g.effect(e.spot,"splash")
            g.effect(e.spot,"spout")
            g.powder.at(g,"snap",e.p,5.,.5)
            g.powder.at(g,"splash_big",e.p,0.)
            if g.player.p.distance_to(e.spot)<MAW:g.damage(32.,g.player.p,e.p.direction_to(g.player.p))
        "show":
            if r.time>e.since+4.5 or local.x<-5. and r.time>e.since+2.:dive(g,e)

func dive(g,e):
    e.state="swim"
    e.since=g.r.time
    e.fade=1.
    g.effect(e.p,"splash")

# How deep it hides, 0 to 1. Whoever is hidden wears no level badge: the badge would point at it.
func hidden(e):return e.get("veil",0.)>.5 or e.get("state","show") in ["swim","bait"]

# --- mines -------------------------------------------------------------------------
func lay(g,e):
    var r=g.r
    if not r.has("mines_laid"):r.mines_laid=[]
    if r.mines_laid.size()>=MINE_MOST:return
    r.mine_count=r.get("mine_count",0)+1
    r.mines_laid.append({"p":e.p-Vector2.from_angle(e.dir)*e.size*3.4,"born":r.time,"key":"laid%d"%r.mine_count})
    g.powder.at(g,"splash",e.p,0.)

func loose(g,e):
    var r=g.r
    if not r.has("shafts"):r.shafts=[]
    r.shaft_count=r.get("shaft_count",0)+1
    r.shafts.append({"from":e.lane_from,"dir":e.lane_dir,"born":r.time,"id":e.id,"far":0.,"held":0.,"key":"shaft%d"%r.shaft_count})
    g.powder.at(g,"bow",e.p,6.,.6)
    g.powder.at(g,"gun2",e.p,-3.)

func discharge(g,e):
    var r=g.r
    for i in 6:
        var way=Vector2.from_angle(TAU*i/6.+e.id)
        r.links.append([e.spot+way*.6,e.spot+way*RING*.96,r.time+.28])
    g.signal_wave(e.spot,RING,"9fe8ff")
    g.powder.at(g,"thunder",e.p,-3.,1.3)

# Once a step, whoever is left: mines in the water, harpoons in the air, rings whose ray is gone.
func sea_tick(g,dt):
    var r=g.r
    var me=g.player.p
    if r.has("mines_laid"):
        for i in range(r.mines_laid.size()-1,-1,-1):
            var m=r.mines_laid[i]
            var age=r.time-m.born
            if age>=MINE_ARM and m.p.distance_squared_to(me)<MINE_REACH*MINE_REACH:
                g.damage(26.,m.p,m.p.direction_to(me))
                g.effect(m.p,"burst")
                g.effect(m.p,"spout")
                g.powder.at(g,"boom",m.p,-4.,1.2)
            elif age<MINE_LIFE:continue
            r.mines_laid.remove_at(i)
    if r.has("shafts"):
        for i in range(r.shafts.size()-1,-1,-1):
            var s=r.shafts[i]
            if s.held>0.:
                if r.time>s.held:r.shafts.remove_at(i)
                continue
            var was=s.far
            s.far=(r.time-s.born)*SHAFT
            var local=(me-s.from).rotated(-s.dir)
            if absf(local.y)<LANE_HALF and local.x>was-.9 and local.x<minf(s.far,LANE)+.9:
                var open=not (g.buff("shield") or g.buff("dodge") or g.buff("hurt") or g.buff("aloft"))
                g.damage(22.,me,Vector2.from_angle(s.dir))
                if open:
                    s.held=r.time+1.5
                    g.grant("slow",1.5)
                    g.effect(me,"heal","Bị móc!")
                    g.powder.at(g,"snap",me,2.)
                    continue
                s.far=LANE+1.
            if s.far>LANE:
                g.effect(s.from+Vector2.from_angle(s.dir)*LANE,"splash")
                r.shafts.remove_at(i)
    if r.has("orbs"):
        for i in range(r.orbs.size()-1,-1,-1):
            var o=r.orbs[i]
            var age=r.time-o.born
            # It follows until a second and a half before it would strike. From there it flies straight on: that is the moment to turn.
            var gap=me-o.p
            var close=maxf(1.5,ORB_PACE-g.player.v.dot(gap.normalized()))
            var left=gap.length()/close
            if not o.has("set") and age>.5 and left<1.3:o.set=r.time
            if not o.has("set"):o.dir=rotate_toward(o.dir,o.p.direction_to(later(g,minf(left,1.6))).angle(),ORB_TURN*dt)
            o.p+=Vector2.from_angle(o.dir)*ORB_PACE*smoothstep(0.,.8,age)*dt
            var struck=age>.7 and o.p.distance_squared_to(me)<ORB_REACH*ORB_REACH
            if struck:g.damage(24.,o.p,Vector2.from_angle(o.dir))
            elif age<ORB_LIFE and g.enemies.any(func(e):return e.id==o.id and e.hp>0):continue
            g.signal_wave(o.p,2.6,"9fe8ff")
            for k in 4:r.links.append([o.p,o.p+Vector2.from_angle(TAU*k/4.+o.dir)*2.2,r.time+.2])
            g.effect(o.p,"burst" if struck else "splash")
            g.powder.at(g,"thunder",o.p,-3. if struck else -9.,1.8)
            r.orbs.remove_at(i)
    if r.has("floes"):
        for i in range(r.floes.size()-1,-1,-1):
            var f=r.floes[i]
            var age=r.time-f.born
            if age>=FLOE_ARM and age<FLOE_LIFE-.4 and f.p.distance_squared_to(me)<FLOE_REACH*FLOE_REACH:
                var open=not (g.buff("shield") or g.buff("dodge") or g.buff("hurt") or g.buff("aloft"))
                g.damage(17.,f.p,f.p.direction_to(me))
                if open:g.grant("slow",1.)
                g.effect(f.p,"spout")
                g.powder.at(g,"snap",f.p,3.,.7)
            elif age<FLOE_LIFE:continue
            r.floes.remove_at(i)
    for e in g.enemies:
        # The song draws the ship in, a little slower than it can sail away.
        if not e.has("song_at") or e.hp<=0 or e.ice>0. or g.buff("freeze") or g.buff("aloft"):continue
        var away=e.p.distance_to(me)
        if away>1. and away<11.:g.player.p=g.navigate(g.player,me.move_toward(e.p,PULL*smoothstep(0.,.5,r.time-e.song_at+SONG)*dt))
    # A bell that went down does not ring any more.
    if r.has("sea"):
        for s in r.sea.rings.duplicate():
            if s.has("owner") and r.time<s.go and not g.enemies.any(func(e):return e.id==s.owner and e.hp>0 and e.ice<=0.):r.sea.rings.erase(s)
    for i in range(r.zones.size()-1,-1,-1):
        if not r.zones[i].has("owner"):continue
        var here=false
        for e in g.enemies:
            if e.id==r.zones[i].owner and e.hp>0 and e.ice<=0.:here=true
        if not here:r.zones.remove_at(i)

# --- what is seen -------------------------------------------------------------------
# Marks on the water. Called by fury/feel.gd while it lays all the others.
func marks(g,feel):
    var r=g.r
    for m in r.get("mines_laid",[]):
        if m.p.distance_squared_to(g.player.p)>700.:continue
        var age=r.time-m.born
        var t=clampf(age/MINE_ARM,0.,1.)
        if t>=1.:t=.62+.16*sin(g.clock*5.+m.born)
        feel.put(m.p,Vector2.RIGHT,Vector2.ONE*MINE_REACH*2.1,Color(0.,t,0.,minf(1.,age*6.)*smoothstep(0.,.8,MINE_LIFE-age)),feel.RED)
    for o in r.get("orbs",[]):
        var age=r.time-o.born
        feel.put(o.p,Vector2.RIGHT,Vector2.ONE*ORB_REACH*2.1,Color(0.,.55+.3*sin(g.clock*9.),0.,minf(1.,age*4.)*smoothstep(0.,.5,ORB_LIFE-age)),feel.RED)
        if o.has("set"):
            var axis=Vector2.from_angle(o.dir)
            feel.put(o.p+axis*3.4,axis,Vector2(6.,ORB_REACH*1.9),Color(2.,1.,2.6,minf(1.,(r.time-o.set)*6.)*.8*smoothstep(0.,.5,ORB_LIFE-age)),feel.RED)
    for f in r.get("floes",[]):
        if f.p.distance_squared_to(g.player.p)>700.:continue
        var age=r.time-f.born
        feel.put(f.p,Vector2.RIGHT,Vector2.ONE*FLOE_REACH*2.1,Color(0.,clampf(age/FLOE_ARM,0.,1.)*.6,0.,minf(1.,age*6.)*smoothstep(0.,.8,FLOE_LIFE-age)),feel.COLD)
    for e in g.enemies:
        if e.hp<=0 or not e.has("foe") or e.p.distance_squared_to(g.player.p)>900.:continue
        match e.foe:
            "kite":
                if not e.has("gale_at"):continue
                var axis=Vector2.from_angle(e.lane_dir)
                var mid=e.lane_from+axis*e.lane_span*.5
                var t=clampf(1.-(e.gale_at-r.time)/DRAW,0.,1.)
                var gone=smoothstep(e.gale_at+GALE,e.gale_at+GALE-.5,r.time)
                feel.put(mid,axis,Vector2(e.lane_span,GALE_HALF*2.1),Color(2.,t,e.lane_span*.45,minf(1.,t*5.)*gone*(1. if t<1. else .55)),feel.RED)
            "whaler","flyer","paper":
                # The lane of a shoal stays until the last fish is through.
                if maxf(e.get("aim_until",0.),e.get("leap_until",0.))<=r.time:continue
                var span=e.get("lane_span",LANE)
                var t=clampf(1.-(e.aim_until-r.time)/({"flyer":LEAP_AIM,"paper":STRIKE_ON}.get(e.foe,AIM)),0.,1.)
                var axis=Vector2.from_angle(e.lane_dir)
                feel.put(e.lane_from+axis*span*.5,axis,Vector2(span,e.get("lane_half",LANE_HALF)*2.1),Color(2.,t,span*.45,minf(1.,t*5.)),feel.RED)
            "croc":
                if not e.has("bite_at"):continue
                var t=1.-(e.bite_at-r.time)/BITE
                feel.put(e.bite_from,Vector2.from_angle(e.bite_dir),Vector2.ONE*BITE_REACH*2.5,Color(1.,t,BITE_WIDE,minf(1.,t*6.)*1.),feel.RED)
            "spitter":
                if not e.has("spit_at"):continue
                var t=1.-(e.spit_at-r.time)/SPIT
                # Red where it will rain, green where it will not.
                var seen=minf(1.,t*6.)
                feel.put(e.spot,Vector2.RIGHT,Vector2.ONE*SPIT_OUT*2.1,Color(5.,t,-1.,seen*.55),Color(feel.RED,.19))
                feel.put(e.spot,Vector2.RIGHT,Vector2.ONE*SPIT_OUT*2.1,Color(5.,1.,-1.,seen*.8),Color(feel.RED,.035))
                feel.put(e.spot,Vector2.RIGHT,Vector2.ONE*SPIT_IN*2.1,Color(3.,0.,0.,seen*.95),feel.MINT)
            "lantern":
                if e.get("sweep_until",0.)<=r.time:continue
                var t=clampf(1.-(e.sweep_go-r.time)/WARM,0.,1.)
                var axis=Vector2.from_angle(beam(r,e))
                feel.put(e.p+axis*BEAM*.5,axis,Vector2(BEAM,BEAM_HALF*2.3),Color(2.,t,BEAM*.4,minf(1.,t*5.)*smoothstep(0.,.3,e.sweep_until-r.time)),feel.RED)
                # Which way it turns.
                for k in 3:
                    var far=axis.rotated(e.spin*(.22+.2*k))
                    feel.put(e.p+far*BEAM*.72,far.rotated(PI*.5)*e.spin,Vector2.ONE*(1.5-.25*k),Color(10.,0.,0.,minf(1.,t*3.)*(.75-.2*k)),feel.RED)
            "siren":
                if not e.has("song_at"):continue
                var t=1.-(e.song_at-r.time)/SONG
                feel.put(e.p,Vector2.RIGHT,Vector2.ONE*TEETH*2.1,Color(0.,t,0.,minf(1.,t*9.)),feel.RED)
                # Rings of song that run inward, the way the ship is drawn.
                for k in 3:
                    var u=fposmod(r.time*.55+k/3.,1.)
                    var reach=lerpf(10.,TEETH,u)
                    feel.put(e.p,Vector2.RIGHT,Vector2.ONE*reach*2.1,Color(5.,1.,-1.,minf(1.,t*6.)*sin(PI*u)*.75),Color(Color("ffb3dd"),.3/reach))
            "eel":
                if e.get("lane_until",0.)<=r.time or not e.has("coil_at"):continue
                var axis=Vector2.from_angle(e.lane_dir)
                var left=minf(1.,(r.time-e.lane_go+COIL)*5.)*smoothstep(0.,.4,e.lane_until-r.time)
                var at=e.coil_at+COIL_STEP*.5
                # Green between the humps.
                while at<(e.lane_until-e.lane_go)*COIL_PACE-COIL_STEP*.4:
                    var across=axis.orthogonal()
                    if across.dot(Vector2.from_angle(g.player.dir))<0.:across=-across
                    feel.put(e.lane_from+axis*at,across,Vector2(2.1,1.5),Color(10.,0.,0.,left*.8),feel.MINT)
                    at+=COIL_STEP
            "angler":
                if e.get("state","")=="bait":feel.put(bait(e),Vector2.RIGHT,Vector2.ONE*(2.5+.25*sin(g.clock*3.)),Color(5.,1.,-1.,.55),Color(Color("57ffd8"),.10))
                elif e.get("state","")=="snap":
                    var t=clampf((r.time-e.since)/SNAP,0.,1.)
                    feel.put(e.spot,Vector2.RIGHT,Vector2.ONE*MAW*2.1,Color(0.,t,0.,minf(1.,t*8.)),feel.RED)
            "owl":
                feel.put(e.p,Vector2.RIGHT,Vector2(4.4,3.)*e.size,Color(9.,0.,float(e.id),.55),Color("1a1440"))
                if not e.has("stare_at"):continue
                var t=clampf(1.-(e.stare_at-r.time)/LIDS,0.,1.)
                var on=minf(1.,t*6.)*smoothstep(0.,.2,e.stare_at+STARE-r.time)
                feel.put(e.spot,Vector2.RIGHT,Vector2.ONE*SIGHT*2.1,Color(0.,t,0.,on*.62),feel.RED)
                # Round the ship: green while it lies still, red while it would be seen.
                if e.spot.distance_to(g.player.p)<SIGHT+.6:feel.put(g.player.p,Vector2.from_angle(g.player.dir),Vector2.ONE*(5.3+.2*sin(g.clock*8.)),Color(3.,0.,0.,on),feel.MINT if g.player.v.length()<STIR else feel.RED)
            "comet":
                if not e.has("loop"):continue
                var l=e.loop
                var t=clampf((r.time-l.born)/LOOP,0.,1.)
                feel.put(l.p,Vector2.RIGHT,Vector2.ONE*HALO*2.1,Color(0.,t,0.,minf(1.,t*8.)*.8),feel.RED)

var murk=null
func draw(g):
    if g.mode not in ["play","pause"] or not g.r.has("fury"):return
    var r=g.r
    for m in r.get("mines_laid",[]):
        if m.p.distance_squared_to(g.player.p)>600.:continue
        var age=r.time-m.born
        var deep=-.9*(1.-smoothstep(0.,.5,age))-1.1*smoothstep(MINE_LIFE-.8,MINE_LIFE,age)
        g.visual_extra(m.key,"foe_mine",m.p,.86,.20+.09*sin(g.clock*2.9+m.born)+deep,g.clock*.5+m.born)
        g.extras[m.key].rotation.x=.22*sin(g.clock*2.1+m.born)
    for s in r.get("shafts",[]):
        var axis=Vector2.from_angle(s.dir)
        var head=g.player.p if s.held>0. else s.from+axis*minf(s.far,LANE)
        var tail=s.from
        for e in g.enemies:
            if e.id==s.id:tail=e.p+Vector2.from_angle(e.dir)*e.size*2.4
        var way=head-tail
        if way.length()<.5:continue
        g.visual_extra(s.key,"foe_harpoon",head,.62,.95,s.dir if s.held<=0. else way.angle())
        var line=s.key+"r"
        g.visual_extra(line,"foe_rope",tail,1.,.98,way.angle())
        g.extras[line].scale=Vector3(way.length(),.085,.085)
    for o in r.get("orbs",[]):
        g.visual_extra(o.key,"foe_orb",o.p,.9+.10*sin(g.clock*17.+o.born),1.05+.14*sin(g.clock*4.),g.clock*3.)
        g.extras[o.key].rotation.x=g.clock*2.3
        if int(g.clock*12.)!=int(o.get("arc",0)):
            o.arc=int(g.clock*12.)
            var way=Vector2.from_angle(g.clock*23.)
            r.links.append([o.p+way*.3,o.p+way*1.25,r.time+.1])
    for f in r.get("floes",[]):
        if f.p.distance_squared_to(g.player.p)>600.:continue
        var age=r.time-f.born
        g.rime.afloat(g,f.key,"ridge",int(f.key.to_int())%4,f.p,1.08,f.born*2.,age,FLOE_LIFE-age)
    for e in g.enemies:
        if e.hp<=0 or not e.has("foe"):continue
        match e.foe:
            "spitter":
                if not e.has("spit_at"):continue
                for i in 7:
                    # The lumps leave the crater one after another and all come down together.
                    var u=clampf(inverse_lerp(e.spit_at-1.05+.05*i,e.spit_at,r.time),0.,1.)
                    if u<=0. or u>=1.:continue
                    var goal=e.spot+Vector2.from_angle(TAU*i/7.+e.id)*lerpf(SPIT_IN+1.,SPIT_OUT-.9,fposmod(i*.618,1.))
                    var high=1.9*(1.-u)+14.*u*(1.-u)
                    molten(g,"lava%d_%d"%[e.id,i],e.spot.lerp(goal,u),.46+.10*(i%3),high,i)
            "tin":
                # The key turns while it sails, races while it shoots, and is wound back while it stands.
                if not g.views.has(e.id):continue
                var wind=e.get("rewind",0.)>r.time
                e.key_turn=e.get("key_turn",0.)+g.get_process_delta_time()*(-7.5*(.5+.5*signf(sin(g.clock*13.))) if wind else (9. if e.get("row_until",0.)>r.time else 1.6))
                var at=e.p-Vector2.from_angle(e.dir)*2.1*e.size
                g.visual_extra("key%d"%e.id,"jar_key",at,e.size*1.05,1.34*e.size+g.views[e.id].node.position.y,e.dir)
                g.extras["key%d"%e.id].rotation.x=e.key_turn
            "kite":
                # The kite stands before the bow on its string; while the wind blows it strains at it.
                if not g.views.has(e.id):continue
                var pull=float(e.has("gale_at") and r.time>e.gale_at)
                var fore=Vector2.from_angle(e.dir+.28*sin(g.clock*1.1+e.id))
                var at=e.p+fore*(1.7+1.3*pull)*e.size
                var high=(4.9+.35*sin(g.clock*2.1+e.id)-.7*pull)*e.size
                g.visual_extra("kite%d"%e.id,"chart_kite",at,e.size*1.15,high,e.dir+.25*sin(g.clock*1.7))
                g.extras["kite%d"%e.id].rotation.z=.42+.10*sin(g.clock*2.6)
                g.extras["kite%d"%e.id].rotation.x=.20*sin(g.clock*2.0+e.id)
                var from=g.to3(e.p+Vector2.from_angle(e.dir)*1.35*e.size,.95*e.size)
                g.kings.sky.bar(g,"string%d"%e.id,from,g.to3(at,high+.1),.035,Color("6b4a2a"))
                if not e.has("gale_at") or r.time<e.gale_at:continue
                for i in 3:
                    var run=(r.time-e.gale_at-.15-.32*i)*DART_PACE
                    if run<0. or run>e.lane_span+2. or e.darts[i]:continue
                    var axis=Vector2.from_angle(e.lane_dir)
                    g.visual_extra("dart%d_%d"%[e.id,i],"jar_plane",e.lane_from+axis*run+axis.orthogonal()*dart_off(e,i),.95,.8+.15*sin(g.clock*8.+i),e.lane_dir)
                    g.extras["dart%d_%d"%[e.id,i]].rotation.x=.3*sin(g.clock*7.+i*2.)
            "paper":
                # The head of the match burns through the whole warning.
                if e.get("aim_until",0.)>r.time and r.time>=e.get("spark_at",0.) and g.views.has(e.id):
                    e.spark_at=r.time+.12
                    g.effect(e.p,"hit")
                    g.effects[-1].merge({"contact":true,"surface":g.battery.OAK,"axis":Vector2.from_angle(randf()*TAU),"h":4.3*e.size})
            "comet":
                if not e.has("loop"):continue
                # The circle as far as it is drawn. What is still open is the way out, though the line itself does no harm.
                var l=e.loop
                var drawn=(r.time-l.born)/LOOP
                for i in 22:
                    if i/22.>drawn:break
                    var at=l.p+Vector2.from_angle(l.start+l.spin*TAU*i/22.)*HALO
                    g.visual_extra("star%d_%d"%[e.id,i],"foe_spark",at,.85+.2*sin(g.clock*8.+i),.45+.08*sin(g.clock*5.+i*1.7),g.clock*2.+i)
            "angler":
                # Under water: the whole fish, pressed against the surface by the light, and its lamp swinging ahead.
                if e.get("state","swim") not in ["swim","bait"]:continue
                var key="murk%d"%e.id
                g.visual_extra(key,"titan_angler",e.p,e.size,.05,e.dir)
                if murk==null:
                    murk=ShaderMaterial.new()
                    murk.shader=preload("res://pyre_murk.gdshader")
                    murk.render_priority=1
                g.extras[key].material_override=murk
                g.extras[key].cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
                murk.set_shader_parameter("clock",g.clock)
                murk.set_shader_parameter("deep",Vector3(.03,.10,.17)*(1.-.45*g.tides.night))
                if e.get("state","swim")=="swim":
                    var nose=Vector2.from_angle(e.dir+.16*sin(g.clock*2.6))*e.size*(3.2+.15*sin(g.clock*4.))
                    var pyre=g.artillery.pyre
                    pyre.light(g.to3(e.p+nose,.14),1.9+.3*sin(g.clock*5.),.06,Color("57ffd8"),.9)
                    pyre.light(g.to3(e.p+nose,.12),4.6,.06,Color("2fd8b8"),.45,pyre.POOL)
            "lantern":
                # From afar only the lamp stands out of the fog. The boat rises as the ship comes near, or as it strikes.
                var near=e.p.distance_to(g.player.p)
                var goal=0. if near<7.2 or e.get("sweep_until",0.)>r.time or g.buff("light") else smoothstep(7.2,8.4,near)
                e.veil=lerpf(e.get("veil",1.),goal,.07)
                if g.views.has(e.id):
                    g.views[e.id].node.position.y-=e.size*2.45*e.veil
                    if e.veil>.4:
                        g.views[e.id].mirror.hide()
                        g.views[e.id].wake.hide()
    for z in r.zones:
        if not z.has("shell") or not z.has("born"):continue
        var u=clampf(inverse_lerp(z.born,z.end,r.time),0.,1.)
        if u<=0. or u>=1.:continue
        g.visual_extra(z.shell,"foe_shell",z.from.lerp(z.p,u),.95,1.1*(1.-u)+11.*u*(1.-u),g.clock*3.)
        g.extras[z.shell].rotation.x=g.clock*6.

# A stone on fire in the air: dark, cracked, hot inside, with flame and smoke behind it.
var ember_skin=null
func molten(g,key,p,size,high,n):
    var shows=g.artillery.pyre.shows
    g.visual_extra(key,"foe_lava",p,size,high,0.)
    var node=g.extras[key]
    if not node.has_meta("lump"):
        node.set_meta("lump",true)
        node.mesh=g.artillery.pyre.lump(1)
        if ember_skin==null:
            ember_skin=shows.rock().duplicate()
            ember_skin.set_shader_parameter("lava",1.)
        node.material_override=ember_skin
    ember_skin.set_shader_parameter("clock",g.clock)
    node.scale=Vector3.ONE*size
    node.rotation=Vector3(g.clock*5.+n,n*1.3,g.clock*4.)
    var was=node.get_meta("was",node.position)
    if g.clock>=node.get_meta("puff",0.) or node.get_meta("puff",0.)-g.clock>1.:
        node.set_meta("puff",g.clock+(.05 if g.d.quality else .11))
        shows.ember_tail(node.position,(node.position-was)*8.,size*1.7)
        node.set_meta("was",node.position)

# --- the creatures ------------------------------------------------------------------
# Glow of the sea round them, glow of their wounds, height in the water, width of the foam, hinge of the jaws or claws
# and how far those open up and down. See rigged.gdshader.
const SKIN={
    "ray":{"aura":Vector3(.30,.62,.95),"seam":Vector3(1.,.85,.3),"up":.42,"foam":2.2},
    "flyer":{"aura":Vector3(.36,.70,.90),"seam":Vector3(1.,.7,.3),"up":.20,"foam":2.6},
    "croc":{"aura":Vector3(.30,.62,.55),"seam":Vector3(1.,.5,.3),"up":.14,"foam":2.6,"hinge":Vector2(1.25,.44),"open":Vector2(.85,.16)},
    "spitter":{"aura":Vector3(.80,.42,.25),"seam":Vector3(1.,.5,.12),"up":.20,"foam":3.,"hinge":Vector2(1.0,.50),"open":Vector2(.62,0.)},
    "siren":{"aura":Vector3(.40,.72,.90),"seam":Vector3(1.,.6,.9),"up":.16,"foam":4.2},
    "eel":{"aura":Vector3(.50,.45,.95),"seam":Vector3(1.,.9,.4),"up":.02,"foam":2.,"hinge":Vector2(3.35,.25),"open":Vector2(0.,.55)},
    "angler":{"aura":Vector3(.45,.35,.80),"seam":Vector3(.4,1.,.85),"up":.05,"foam":3.,"hinge":Vector2(.95,.72),"open":Vector2(.55,.40)},
    "comet":{"aura":Vector3(.60,.60,1.),"seam":Vector3(1.,.9,.5),"up":.45,"foam":2.},
    "owl":{"aura":Vector3(.70,.58,1.),"seam":Vector3(1.,.9,.5),"up":.85,"foam":0.},
    "squid":{"aura":Vector3(.40,.52,.90),"seam":Vector3(.5,.7,1.),"up":.10,"foam":3.,"hinge":Vector2(1.0,.25),"open":Vector2(.95,0.)}}

static func rig(g,head,model):
    var kind=model.trim_prefix("beast_")
    var mat=ShaderMaterial.new()
    mat.shader=preload("res://rigged.gdshader")
    mat.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
    mat.set_shader_parameter("seam",SKIN[kind].seam)
    mat.set_shader_parameter("aura",SKIN[kind].aura)
    head.mesh=g.models.make_mesh(("low_" if kind in ["siren","croc"] and not g.ui.desktop and g.tiers.level<2 else "")+"titan_"+kind)
    head.material_override=mat
    head.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    head.extra_cull_margin=4.
    return {"node":head,"foe":kind,"mat":mat,"beat":0.,"lift":0.,"open":0.,"sway":1.,"glow":0.,"age":0.,"yaw":head.rotation.y,"bank":0.,"deep":0.,"big":false,"stage":0}

# Share of a wind-up that has gone by, 0 when there is none.
static func wound(boat,key,span,now):return clampf(1.-(boat[key]-now)/span,0.,1.) if boat.has(key) else 0.

static func swim(g,boat,body,dt,light,frozen):
    var now=g.r.time
    var node=body.node
    var kind=body.foe
    var size=boat.size
    if frozen:dt=0.
    var ease=1.-exp(-dt*9.)
    var speed=boat.v.length()
    var pitch=0.
    var high=SKIN[kind].up
    body.yaw=-boat.dir
    match kind:
        "ray":
            # One long stroke of the wings, the tail a step behind. She raises both wings while she gathers her charge.
            var load=wound(boat,"spark_at",CHARGE,now)
            var kick=clampf(1.-(now-(boat.get("spent",-9.)-2.4))/.5,0.,1.)
            body.beat+=dt*(3.1+.55*speed)*(1.-.75*load)
            body.lift=lerpf(body.lift,smoothstep(0.,.7,load)-.9*kick,ease)
            body.glow=maxf(load,kick)
            pitch=.05*sin(body.beat*.5)
            high+=.10*sin(body.beat-.8)+.25*body.lift
            if load>.1 and now>=boat.get("arc_at",0.):
                boat.arc_at=now+.27
                var way=Vector2.from_angle(body.beat*7.)
                g.r.links.append([boat.p+way*.5,boat.p+way*(1.2+1.9*load),now+.12])
        "flyer":
            # Fins at the surface, a shiver before the leap, then every fish in its own arc.
            var leap=boat.get("leap_until",0.)>now and now>=boat.get("aim_until",0.)
            var ready=boat.get("leap_until",0.)>now and not leap
            body.beat+=dt*(7.5 if leap else (9. if ready else 2.6+.45*speed))
            body.lift=lerpf(body.lift,1. if leap else (.16 if ready else .05),ease*.9)
            body.glow=0.
        "croc":
            var load=wound(boat,"bite_at",BITE,now)
            var since=now-boat.get("snapped",-9.)
            body.beat+=dt*(1.6+1.1*speed+6.*maxf(0.,1.-since*2.))
            body.sway=.55+.10*speed
            body.open=lerpf(body.open,smoothstep(0.,.55,load),1.-exp(-dt*(9. if load>0. else 34.)))
            high+=.20*smoothstep(.1,.8,load)+.35*maxf(0.,1.-since*2.4)
            pitch=.10*smoothstep(.1,.8,load)-.10*maxf(0.,1.-since*3.)
        "spitter":
            var load=wound(boat,"spit_at",SPIT,now)
            body.beat+=dt*(2.2+speed)
            body.glow=load
            body.open=lerpf(body.open,load*(.85+.15*sin(g.clock*22.))+.10+.10*sin(body.beat),ease)
            # It shivers, squats, and springs up as it spits.
            high+=.05*absf(sin(body.beat*1.6))-.22*smoothstep(.1,.38,load)+.34*smoothstep(.38,.5,load)*(1.-smoothstep(.6,.9,load))
            body.yaw+=.05*sin(g.clock*31.)*load
        "siren":
            var load=wound(boat,"song_at",SONG,now)
            body.beat+=dt*2.
            body.glow=load
            body.yaw=-(g.player.p-boat.p).angle() if body.age==0. else lerp_angle(body.yaw_now,-(g.player.p-boat.p).angle(),1.-exp(-dt*1.2))
            body.yaw_now=body.yaw
            pitch=.03*sin(g.clock*3.)*(.3+load)
        "eel":
            # The humps run down the body as fast as the body runs ahead, so each one stands still over the water.
            var run=boat.get("lane_until",0.)>now
            var go=run and now>=boat.get("lane_go",0.)
            body.beat+=dt*(1.42*speed/size if speed>.5 else 1.6)
            body.lift=lerpf(body.lift,1.15 if go else (.16 if run else .46),ease*.6)
            body.sway=.30 if not go else .05
            body.open=lerpf(body.open,1. if run else .15+.12*sin(g.clock*1.3),ease)
            high+=.18 if not go else .05
        "angler":
            var state=boat.get("state","swim")
            body.beat+=dt*(2.+.8*speed)
            body.sway=.5
            body.deep=lerpf(body.deep,{"swim":4.6,"bait":1.72,"snap":1.35}.get(state,0.),1.-exp(-dt*(16. if state=="show" else 5.)))
            var since=now-boat.get("since",-9.)
            body.open=lerpf(body.open,1. if state=="snap" else (.12+.1*sin(g.clock*2.) if state=="show" else .5),1.-exp(-dt*(26. if state=="show" else 9.)))
            if state=="show":high+=.75*sin(PI*clampf(since*2.2,0.,1.))
            high-=body.deep
        "owl":
            # Slow strokes over the clouds. It folds them half while it looks; the lids are shut before, wide open then.
            var load=wound(boat,"stare_at",LIDS,now)
            var looks=boat.has("stare_at") and now>=boat.stare_at
            body.beat+=dt*(3.4+.35*speed)*(1.-.55*load)
            body.lift=lerpf(body.lift,.34*load,ease*.5)
            body.lid=lerpf(body.get("lid",.55),1.35 if looks else (0. if load>0. else (.55 if fposmod(g.clock+boat.id*.7,3.1)>.16 else .05)),1.-exp(-dt*(30. if looks else 12.)))
            body.glow=1.4 if looks else .2*load
            body.yaw=-(g.player.p-boat.p).angle() if body.age==0. else lerp_angle(body.yaw_now,-(g.player.p-boat.p).angle(),1.-exp(-dt*2.6))
            body.yaw_now=body.yaw
            high+=.16*sin(body.beat-.6)+.25*load
            pitch=.06+.05*sin(body.beat*.5)
        "squid":
            # It pumps: long and slow at rest, and swells before it lets go.
            var load=wound(boat,"squirt_at",.55,now)
            body.beat+=dt*(2.4+.6*speed)
            body.sway=.42
            body.open=lerpf(body.open,load+.22+.16*sin(body.beat*.8),1.-exp(-dt*10.))
            body.glow=load*.5
            high+=.10*sin(body.beat*.8)+.34*load
            pitch=.05*sin(body.beat*.5)+.24*load
        "comet":
            body.beat+=dt*5.
            body.sway=.45
            body.glow=.5+.5*sin(g.clock*6.) if boat.has("loop") else 0.
            high+=.18*sin(g.clock*2.7)
            pitch=.08*sin(g.clock*2.1)
    body.age+=dt
    body.bank=lerpf(body.bank,clampf(boat.get("yaw",0.)*.30,-.42,.42),1.-exp(-dt*5.))
    node.rotation=Vector3(body.bank*(1. if kind in ["ray","comet"] else .35),body.yaw,pitch)
    node.position.y+=size*high
    paint(g,body,light,0.,minf(boat.flash,.16) if g.d.flashes else 0.,g.rime.hold(g,boat))
    if dt>0. and g.clock>=body.get("foam",0.) and body.deep<1.5:
        body.foam=g.clock+.16
        var wide=SKIN[kind].foam*size
        if kind=="ray":
            for side in [-1.,1.]:g.surface.stamp(boat.p+Vector2(-.2,side*1.5).rotated(boat.dir)*size,Vector2.from_angle(boat.dir),wide,1.5*size,4.,.40)
        elif kind=="eel":
            for at in [2.2,0.,-2.2]:g.surface.stamp(boat.p+Vector2.from_angle(boat.dir)*at*size,Vector2.from_angle(boat.dir),wide,1.4*size,4.,.38)
        elif kind=="croc":
            # Foam at the shoulders, and a wake the tail beats from side to side.
            var fast=clampf(speed/4.,.35,1.)
            for side in [-1.,1.]:g.surface.stamp(boat.p+Vector2(.9,side*.85).rotated(boat.dir)*size,Vector2.from_angle(boat.dir+side*.5),wide*.7,.55*size,5.,.55*fast)
            g.surface.stamp(boat.p+Vector2(-3.4,.9*sin(body.beat-2.5)).rotated(boat.dir)*size,Vector2.from_angle(boat.dir),wide*1.1,1.3*size,7.,.80*fast)
        elif kind!="owl" and (kind!="flyer" or body.lift<.5):g.surface.stamp(boat.p,Vector2.from_angle(boat.dir),wide*1.2,wide,5.,.38)

# For a picture: set the drives by hand.
static func pose(g,body,drives):
    body.merge(drives,true)
    paint(g,body,0.,0.,0.,0.)

static func paint(g,body,light,dying,pain,ice):
    var mat=body.mat
    var kind=body.foe
    var look=SKIN[kind]
    var left=1.-dying
    match kind:
        "owl":
            mat.set_shader_parameter("flap",Vector4(.50*left,body.beat,body.lift-.9*dying,1.))
            mat.set_shader_parameter("limb",Vector4(-.34,.30,body.get("lid",.55),0.))
        "ray":mat.set_shader_parameter("flap",Vector4(.62*left,body.beat,body.lift*1.1-1.5*dying,1.))
        "eel":mat.set_shader_parameter("flap",Vector4(body.sway,body.beat,body.lift*left,2.))
        "flyer":mat.set_shader_parameter("flap",Vector4(1.,body.beat,maxf(body.lift,smoothstep(0.,.15,dying))*(1.-smoothstep(.3,.7,dying)),3.))
        "siren":
            mat.set_shader_parameter("flap",Vector4(1.,body.beat,body.glow*left,5.))
            mat.set_shader_parameter("limb",Vector4(-.67,.27,(.10+.16*sin(body.beat*(2.2+2.*body.glow)))*left,0.))
        _:mat.set_shader_parameter("flap",Vector4(body.sway*left*(.34 if kind!="comet" else .22),body.beat,0.,4.))
    if look.has("hinge"):
        var open=maxf(body.open,smoothstep(0.,.25,dying))
        mat.set_shader_parameter("limb",Vector4(look.hinge.x,look.hinge.y,open*look.open.x,open*look.open.y))
    mat.set_shader_parameter("clock",g.clock)
    mat.set_shader_parameter("night",g.tides.night)
    mat.set_shader_parameter("bolt",light)
    mat.set_shader_parameter("charge",body.glow*1.6)
    mat.set_shader_parameter("flash",pain*3.)
    mat.set_shader_parameter("frost",ice)
    mat.set_shader_parameter("fadeout",dying)

# --- the end --------------------------------------------------------------------------
# The wreck or the sinking body is the work of tides.gd and abyss47.gd. This is what each kind adds.
# A creature is thrown up, rolls on its back, lies there for a moment and only then goes down. a: 0 to 1.
const Farewell=preload("res://fury/farewell.gd")
static func founder(body,a):
    Farewell.lie(body,a)

func dart_off(e,i):return [0.,1.25,-1.25][i]*(1. if int(e.id)%2 else -1.)

func flame(g,e,much):
    for k in 2:
        g.effect(e.p+Vector2.from_angle(e.dir)*(k*1.6-.8)*e.size,"hit")
        g.effects[-1].merge({"contact":true,"spit":true,"surface":g.battery.OAK,"axis":Vector2.from_angle(randf()*TAU),"h":(.8+.5*k)*e.size*much})

func fell(g,e):
    match e.foe:
        "paper":
            g.signal_wave(e.p,3.4,"ffb45a")
            g.effect(e.p,"burst")
        "squid":
            g.signal_wave(e.p,4.,"5f7ede")
            g.kings.field(g,e.p,2.3,"ink",4.)
        "kite":
            g.signal_wave(e.p,3.6,"ffe2a8")
            g.powder.at(g,"sail",e.p,1.,1.4)
        "tin":
            g.signal_wave(e.p,4.,"ffe27a")
            g.powder.at(g,"metal",e.p,4.,1.5)
        "volt":
            g.signal_wave(e.p,4.5,"9fe8ff")
            for k in 6:g.r.links.append([e.p,e.p+Vector2.from_angle(TAU*k/6.)*3.4,g.r.time+.3])
            g.powder.at(g,"thunder",e.p,-4.,1.4)
        "spitter":
            g.signal_wave(e.p,4.,"ff8a2a")
        "lantern":g.signal_wave(e.p,4.5,"c0ff8a")
        "siren":g.signal_wave(e.p,4.5,"ffb3dd")
        "owl":
            g.signal_wave(e.p,4.5,"c4b6ff")
        "chime":
            g.signal_wave(e.p,6.,"ffd6ea")
            g.powder.at(g,"metal",e.p,3.,.34)
        "comet":
            g.signal_wave(e.p,6.,"ffe27a")
            g.signal_wave(e.p,3.4,"ff9fd0")
